unit pixbrcode;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses SysUtils;
function ValorPix(const Texto:string):string;
function CRC16Pix(const S:string):string;
function PixProdutoBR(const Chave,Nome,Cidade,Preco,TxID:string):string;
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
var K,N,M,V,T:string;
begin
  V:=ValorPix(Preco);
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
    '520400005303986'+Campo('54',V)+'5802BR'+Campo('59',N)+Campo('60',M)+
    Campo('62',Campo('05',T))+'6304';
  Result:=Result+CRC16Pix(Result);
end;
end.
