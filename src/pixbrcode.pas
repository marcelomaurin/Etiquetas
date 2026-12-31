unit pixbrcode;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses SysUtils;
function ValorPix(const Texto:string):string;
function CRC16Pix(const S:string):string;
function PixProdutoBR(const Chave,Nome,Cidade,Preco,TxID:string):string;
function PixEstaticoBR(const Chave,Nome,Cidade,Preco,TxID:string):string;
procedure LerPixEstatico(const Codigo:string; out Chave,Nome,Cidade,Valor:string);
implementation
uses RegExpr;
function Corresponde(const Padrao,S:string):boolean;
var R:TRegExpr;
begin
  R:=TRegExpr.Create;
  try R.Expression:=Padrao; Result:=R.Exec(S) and (R.MatchLen[0]=Length(S));
  finally R.Free end;
end;

function ValorPix(const Texto:string):string;
var S,F:string; I:Integer;
begin
  S:=Trim(Texto);
  if Copy(S,1,2)='R$' then S:=Trim(Copy(S,3,MaxInt));
  if Corresponde('^[0-9]{1,3}(\.[0-9]{3})+,[0-9]{2}$',S) then
    S:=StringReplace(S,'.','',[rfReplaceAll]);
  if not Corresponde('^[0-9]{1,10}([,.][0-9]{1,2})?$',S) then
    raise Exception.Create('Informe o preço positivo em reais, por exemplo 26,90.');
  S:=StringReplace(S,',','.',[]);
  I:=Pos('.',S);
  F:='00';
  if I>0 then begin F:=Copy(Copy(S,I+1,2)+'0',1,2); SetLength(S,I-1) end;
  Result:=IntToStr(StrToInt64(S))+'.'+F;
  if Result='0.00' then raise Exception.Create('O preço do produto deve ser maior que zero.');
end;

function CRC16Pix(const S:string):string;
var C:Word; I,J:Integer;
begin
  C:=$FFFF;
  for I:=1 to Length(S) do begin
    C:=C xor (Ord(S[I]) shl 8);
    for J:=1 to 8 do
      if C and $8000<>0 then C:=((C shl 1) xor $1021) and $FFFF
      else C:=(C shl 1) and $FFFF;
  end;
  Result:=IntToHex(C,4);
end;

function Campo(const ID,S:string):string;
begin
  if (S='') or (Length(S)>99) then raise Exception.Create('Tamanho inválido no campo Pix '+ID);
  Result:=ID+Format('%.2d',[Length(S)])+S;
end;

function PixProdutoBR(const Chave,Nome,Cidade,Preco,TxID:string):string;
begin
  Result:=PixEstaticoBR(Chave,Nome,Cidade,ValorPix(Preco),TxID);
end;

function PixEstaticoBR(const Chave,Nome,Cidade,Preco,TxID:string):string;
var K,N,M,V,T:string;
begin
  V:='';
  if Preco<>'' then V:=Campo('54',ValorPix(Preco));
  K:=Trim(Chave); N:=Trim(Nome); M:=Trim(Cidade); T:=Trim(TxID);
  if (Length(K)>77) or not (
    Corresponde('^([0-9]{11}|[0-9]{14}|\+[1-9][0-9]{1,14})$',K) or
    Corresponde('^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',K) or
    Corresponde('^[a-z0-9_+%-]+(\.[a-z0-9_+%-]+)*@[a-z0-9-]+(\.[a-z0-9-]+)+$',K))
    then raise Exception.Create('Use a chave cadastrada no banco. CPF/CNPJ sem máscara, telefone com +55, e-mail ou chave aleatória em minúsculas.');
  if not Corresponde('^[A-Za-z0-9 .&/-]{1,25}$',N) then
    raise Exception.Create('Informe o recebedor sem acentos, até 25 caracteres.');
  if not Corresponde('^[A-Za-z0-9 .-]{1,15}$',M) then
    raise Exception.Create('Informe a cidade sem acentos, até 15 caracteres.');
  if T='' then T:='***'
  else if not Corresponde('^[a-zA-Z0-9]{1,25}$',T) then
    raise Exception.Create('Use até 25 letras e números para o identificador ou deixe em branco.');
  Result:='000201'+Campo('26',Campo('00','br.gov.bcb.pix')+Campo('01',K))+
    '520400005303986'+V+'5802BR'+Campo('59',N)+Campo('60',M)+
    Campo('62',Campo('05',T))+'6304';
  Result:=Result+CRC16Pix(Result);
end;
type TCamposBR = array[0..99] of string;

procedure LerTLV(const S:string; out Campos:TCamposBR);
var I,N,Id:Integer;
begin
  Campos:=Default(TCamposBR);
  I:=1;
  while I<=Length(S) do
  begin
    if not Corresponde('^[0-9]{4}$',Copy(S,I,4)) then
      raise Exception.Create('Cabeçalho BR Code inválido.');
    Id:=StrToInt(Copy(S,I,2));
    N:=StrToInt(Copy(S,I+2,2));
    Inc(I,4);
    if (N=0) or (I+N-1>Length(S)) or (Campos[Id]<>'') then
      raise Exception.Create('Campo Pix truncado ou duplicado.');
    Campos[Id]:=Copy(S,I,N);
    Inc(I,N);
  end;
end;

procedure LerPixEstatico(const Codigo:string; out Chave,Nome,Cidade,Valor:string);
var C,A,D:TCamposBR; I,Conta:Integer;
begin
  if (Length(Codigo)<12) or (Length(Codigo)>512) or
    (Copy(Codigo,1,6)<>'000201') or (Copy(Codigo,Length(Codigo)-7,4)<>'6304') or
    (CRC16Pix(Copy(Codigo,1,Length(Codigo)-4))<>UpperCase(Copy(Codigo,Length(Codigo)-3,4))) then
    raise Exception.Create('Pix Copia e Cola incompleto ou CRC inválido.');
  LerTLV(Codigo,C);
  if ((C[1]<>'') and (C[1]<>'11')) or (C[52]<>'0000') or (C[53]<>'986') or
     (C[58]<>'BR') or (C[55]<>'') or (C[56]<>'') or (C[57]<>'') then
    raise Exception.Create('Use um QR Pix estático de pagamento em reais.');
  Conta:=-1;
  for I:=26 to 51 do
    if C[I]<>'' then begin
      if Conta<>-1 then raise Exception.Create('Mais de uma conta no QR.');
      Conta:=I;
    end;
  if Conta=-1 then raise Exception.Create('Conta Pix ausente.');
  LerTLV(C[Conta],A);
  if (LowerCase(A[0])<>'br.gov.bcb.pix') or (A[1]='') or (A[25]<>'') or (A[3]<>'') then
    raise Exception.Create('Use uma chave Pix estática de pagamento.');
  LerTLV(C[62],D);
  if (D[5]<>'***') and not Corresponde('^[A-Za-z0-9]{1,25}$',D[5]) then
    raise Exception.Create('Identificador Pix inválido.');
  if (C[54]<>'') and not Corresponde('^[0-9]{1,10}\.[0-9]{2}$',C[54]) then
    raise Exception.Create('Valor Pix inválido.');
  Chave:=A[1]; Nome:=C[59]; Cidade:=C[60]; Valor:=C[54];
  PixEstaticoBR(Chave,Nome,Cidade,Valor,'');
end;
end.
