unit filalocal;
{$mode objfpc}{$H+}
interface
uses SysUtils, Classes, fpjson, jsonparser;
function PastaFila: string;
function NovoArquivo: string;
procedure Persistir(const Caminho:string; J:TJSONObject);
function Recuperar(const Caminho:string):TJSONObject;
function Proteger(const Texto:string):string;
function AbrirProtegido(const Texto:string):string;
function ConsultarFila(const Nome:string; out Estado:string):Boolean;
function FalhasFila(Mascara:Cardinal):string;
implementation
uses base64 {$ifdef windows}, Windows, WinSpool {$endif};
{$ifdef windows}
type
  TBloco = record
    N: DWORD;
    P: PByte;
  end;
function CryptProtectData(var Entrada:TBloco; Descricao:PWideChar; Entropia,Reserva,Prompt:Pointer;
  Flags:DWORD; var Saida:TBloco):LongBool; stdcall; external 'crypt32.dll';
function CryptUnprotectData(var Entrada:TBloco; Descricao,Entropia,Reserva,Prompt:Pointer;
  Flags:DWORD; var Saida:TBloco):LongBool; stdcall; external 'crypt32.dll';
{$endif}
function Transformar(const S:string; Cifrar:Boolean):string;
{$ifdef windows}
var E,R:TBloco; Ok:Boolean;
{$endif}
begin
  Result:='';
  if S='' then Exit;
  {$ifdef windows}
  E.N:=Length(S);
  E.P:=PByte(PChar(S));
  R:=Default(TBloco);
  if Cifrar then Ok:=CryptProtectData(E,nil,nil,nil,nil,1,R)
  else Ok:=CryptUnprotectData(E,nil,nil,nil,nil,1,R);
  if not Ok then raise Exception.Create('O Windows não conseguiu proteger ou recuperar os dados neste perfil.');
  try
    SetString(Result,PChar(R.P),R.N);
  finally
    LocalFree(HLOCAL(R.P));
  end;
  {$else}
  raise Exception.Create('Proteção local disponível no Windows.');
  {$endif}
end;
function Proteger(const Texto:string):string;
begin
  if Texto='' then Exit('');
  Result:='dpapi1:'+EncodeStringBase64(Transformar(Texto,True));
end;
function AbrirProtegido(const Texto:string):string;
begin
  if Copy(Texto,1,7)<>'dpapi1:' then Exit(Texto);
  Result:=Transformar(DecodeStringBase64(Copy(Texto,8,MaxInt)),False);
end;
function PastaFila:string;
begin
  Result:=IncludeTrailingPathDelimiter(GetAppConfigDir(False))+'fila'+PathDelim;
  if not ForceDirectories(Result) then raise Exception.Create('Falha ao criar fila local.');
end;
function NovoArquivo:string;
var G:TGUID;
begin
  if CreateGUID(G)<>0 then raise Exception.Create('Falha ao identificar lote.');
  Result:=PastaFila+FormatDateTime('yyyymmdd-hhnnss',Now)+'-'+GUIDToString(G)+'.lote';
end;
procedure Persistir(const Caminho:string; J:TJSONObject);
var F:TFileStream; B,Temp:string;
begin
  B:=Proteger(J.AsJSON);
  if Length(B)>67108864 then raise Exception.Create('Divida o lote em intervalos menores.');
  Temp:=Caminho+'.tmp';
  try
    F:=TFileStream.Create(Temp,fmCreate);
    try
      F.WriteBuffer(B[1],Length(B));
      {$ifdef windows}
      if not FlushFileBuffers(F.Handle) then RaiseLastOSError;
      {$endif}
    finally F.Free end;
    {$ifdef windows}
    if not MoveFileExW(PWideChar(UTF8Decode(Temp)),PWideChar(UTF8Decode(Caminho)),
      MOVEFILE_REPLACE_EXISTING or $8) then RaiseLastOSError;
    {$endif}
  finally
    if FileExists(Temp) then SysUtils.DeleteFile(Temp);
  end;
end;
function Recuperar(const Caminho:string):TJSONObject;
var F:TFileStream; B:string; D:TJSONData;
begin
  F:=TFileStream.Create(Caminho,fmOpenRead or fmShareDenyWrite);
  try
    if (F.Size<8) or (F.Size>67108864) then raise Exception.Create('Tamanho inválido na fila.');
    SetLength(B,F.Size);
    F.ReadBuffer(B[1],Length(B));
  finally F.Free end;
  if Copy(B,1,7)<>'dpapi1:' then raise Exception.Create('Arquivo de fila inválido.');
  D:=GetJSON(AbrirProtegido(B),False);
  if not (D is TJSONObject) then
  begin
    D.Free;
    raise Exception.Create('Formato de fila inválido.');
  end;
  Result:=TJSONObject(D);
end;
function FalhasFila(Mascara:Cardinal):string;
  procedure Flag(Bit:Cardinal; const Nome:string);
  begin
    if (Mascara and Bit)=0 then Exit;
    if Result<>'' then Result:=Result+', ';
    Result:=Result+Nome;
  end;
begin
  Result:='';
  Flag(1,'fila pausada');
  Flag(2,'erro informado pelo driver');
  Flag(4,'exclusão pendente');
  Flag(8,'papel preso');
  Flag($10,'sem papel');
  Flag($20,'alimentação manual');
  Flag($40,'problema no papel');
  Flag($80,'offline');
  Flag($800,'bandeja de saída cheia');
  Flag($1000,'indisponível');
  Flag($80000,'falha de página');
  Flag($40000,'sem toner');
  Flag($100000,'intervenção necessária');
  Flag($200000,'memória insuficiente');
  Flag($400000,'tampa aberta');
end;
function ConsultarFila(const Nome:string; out Estado:string):Boolean;
{$ifdef windows}
var H:THandle; M,N:DWORD; Buf:array of Byte; Info:PPRINTER_INFO_2W;
{$endif}
begin
  Result:=False;
  Estado:='Consulta de fila disponível somente no Windows.';
  {$ifdef windows}
  if Trim(Nome)='' then begin Estado:='Escolha uma fila do Windows.'; Exit end;
  if not OpenPrinterW(PWideChar(UTF8Decode(Nome)),@H,nil) then
  begin Estado:='Não foi possível abrir a fila. '+SysErrorMessage(GetLastError); Exit end;
  try
    M:=0;
    N:=0;
    GetPrinterW(H,6,nil,0,@N);
    if (N<SizeOf(M)) or (N>1048576) then
    begin Estado:='Estado indisponível. '+SysErrorMessage(GetLastError); Exit end;
    SetLength(Buf,N);
    if not GetPrinterW(H,6,@Buf[0],Length(Buf),@N) then
    begin Estado:='Estado indisponível. '+SysErrorMessage(GetLastError); Exit end;
    Move(Buf[0],M,SizeOf(M));
    Estado:=FalhasFila(M);
    Result:=Estado='';
    if Result then Estado:='Sem falha indicada pelo driver. Isso não confirma papel, ribbon ou conexão física.';
    N:=0;
    GetPrinterW(H,2,nil,0,@N);
    if (N>=SizeOf(PRINTER_INFO_2W)) and (N<1048576) then
    begin
      SetLength(Buf,N);
      if GetPrinterW(H,2,@Buf[0],Length(Buf),@N) then
      begin
        Info:=PPRINTER_INFO_2W(@Buf[0]);
        Estado:=Estado+sLineBreak+'Trabalhos na fila: '+IntToStr(Info^.cJobs);
        if Info^.pPortName<>nil then Estado:=Estado+sLineBreak+'Porta: '+UTF8Encode(UnicodeString(Info^.pPortName));
        if Info^.pDriverName<>nil then Estado:=Estado+sLineBreak+'Driver: '+UTF8Encode(UnicodeString(Info^.pDriverName));
      end;
    end;
  finally ClosePrinter(H) end;
  {$endif}
end;
end.
