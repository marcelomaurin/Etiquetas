unit leitorxlsx;
{$mode objfpc}{$H+}
interface
uses Classes, SysUtils;
procedure LerXLSX(const Nome: string; Linhas:TStrings; MaxColunas:Integer);
implementation
uses enviosarquivo, zipper, DOM, XMLRead;

function Documento(const Nome, Parte:string):TXMLDocument;
var Arq:TArquivoEnvio; Buffer:TMemoryStream; Dados:RawByteString;
begin
  Result:=nil;
  Arq:=TArquivoEnvio.Create;
  Buffer:=TMemoryStream.Create;
  try
    Arq.LerParteXLSX(Nome,Parte,Buffer);
    if Buffer.Size>16*1024*1024 then raise Exception.Create('XML maior que 16 MB.');
    SetString(Dados,PAnsiChar(Buffer.Memory),Buffer.Size);
    if (Pos('<!DOCTYPE',Dados)>0) or (Pos('<!ENTITY',Dados)>0) or (Pos(#0,Dados)>0) then
      raise Exception.Create('XML não permitido.');
    Buffer.Position:=0;
    ReadXMLFile(Result,Buffer);
  finally
    Buffer.Free;
    Arq.Free;
  end;
end;

function Coluna(const Ref:string):Integer;
var C:Char;
begin
  Result:=0;
  for C in Ref do
  begin
    if not (C in ['A'..'Z']) then Break;
    Result:=Result*26+Ord(C)-64;
    if Result>16384 then raise Exception.Create('Coluna inválida.');
  end;
  Dec(Result);
end;

procedure LerXLSX(const Nome: string; Linhas:TStrings; MaxColunas:Integer);
var
  D:TXMLDocument;
  Z:TUnZipper;
  Lista, Campos:TStringList;
  I,Idx,Col:Integer;
  TemLista,TemFolha:Boolean;
  R,C,V:TDOMNode;
  Valor,Tipo,Ref:string;
begin
  TemLista:=False;
  TemFolha:=False;
  Z:=TUnZipper.Create;
  try
    Z.FileName:=Nome;
    Z.Examine;
    if Z.Entries.Count>2000 then raise Exception.Create('Planilha com excesso de entradas.');
    for I:=0 to Z.Entries.Count-1 do
      case Z.Entries[I].ArchiveFileName of
        'xl/sharedStrings.xml': TemLista:=True;
        'xl/worksheets/sheet1.xml': TemFolha:=True;
        'xl/worksheets/sheet2.xml': raise Exception.Create('Importe uma planilha com uma única aba.');
      end;
  finally Z.Free; end;
  if not TemFolha then raise Exception.Create('Primeira planilha ausente.');
  Lista:=TStringList.Create;
  Campos:=TStringList.Create;
  try
    Linhas.Clear;
    Campos.StrictDelimiter:=True;
    Campos.Delimiter:=';';
    if TemLista then
    begin
      D:=Documento(Nome,'xl/sharedStrings.xml');
      try
        R:=D.DocumentElement.FirstChild;
        while R<>nil do
        begin
          if R.NodeName='si' then Lista.Add(UTF8Encode(R.TextContent));
          R:=R.NextSibling;
        end;
      finally D.Free; end;
    end;
    D:=Documento(Nome,'xl/worksheets/sheet1.xml');
    try
      R:=D.DocumentElement.FindNode('sheetData');
      if R=nil then raise Exception.Create('Planilha sem dados.');
      R:=R.FirstChild;
      while R<>nil do
      begin
        if R.NodeName='row' then
        begin
          Campos.Clear;
          C:=R.FirstChild;
          while C<>nil do
          begin
            if C.NodeName='c' then
            begin
              Ref:=UTF8Encode(TDOMElement(C).GetAttribute('r'));
              Col:=Coluna(Ref);
              Tipo:=UTF8Encode(TDOMElement(C).GetAttribute('t'));
              if Assigned(C.FindNode('f')) or (Tipo='e') then
                raise Exception.Create('Use valores sem fórmulas ou erros na célula '+Ref);
              if Tipo='inlineStr' then V:=C.FindNode('is') else V:=C.FindNode('v');
              if V<>nil then
              begin
                Valor:=UTF8Encode(V.TextContent);
                if Tipo='s' then
                begin
                  Idx:=StrToIntDef(Valor,-1);
                  if (Idx<0) or (Idx>=Lista.Count) then raise Exception.Create('Texto ausente em '+Ref);
                  Valor:=Lista[Idx];
                end;
                if (Pos(#10,Valor)>0) or (Pos(#13,Valor)>0) then
                  raise Exception.Create('Remova a quebra de linha em '+Ref);
                if (Col<0) or (Col>=MaxColunas) then
                  raise Exception.Create('Coluna fora do modelo em '+Ref);
                while Campos.Count<=Col do Campos.Add('');
                Campos[Col]:=Valor;
              end;
            end;
            C:=C.NextSibling;
          end;
          if Campos.Count>0 then Linhas.Add(Campos.DelimitedText);
          if Linhas.Count>50001 then raise Exception.Create('Limite de 50 mil registros.');
        end;
        R:=R.NextSibling;
      end;
    finally D.Free; end;
  finally
    Lista.Free;
    Campos.Free;
  end;
end;
end.
