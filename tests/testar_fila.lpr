program testar_fila;
{$mode objfpc}{$H+}{$C+}
uses SysUtils, Classes, fpjson, filalocal;
var J:TJSONObject; N,S:string; F:TFileStream;
begin
 SetMultiByteConversionCodePage(CP_UTF8);
 Assert(FalhasFila(0)='');
 Assert(Pos('papel',FalhasFila($10))>0);
 Assert(Pos('tampa',FalhasFila($400000))>0);
 Assert(Pos('offline',FalhasFila($90))>0);
 writeln('POS-58 ',ConsultarFila('POS-58',S),' ',S);
 N:=ExpandFileName('work'+PathDelim+'fila-fixture.lote');
 J:=TJSONObject.Create;
 try
   J.Add('item','ação-007'); J.Add('inicio',2);
   Persistir(N,J);
   J.Integers['inicio']:=4;
   Persistir(N,J);
 finally J.Free end;
 try
   J:=Recuperar(N);
   try writeln(J.AsJSON);Assert(J.Strings['item']='ação-007'); Assert(J.Integers['inicio']=4);
   finally J.Free end;
   F:=TFileStream.Create(N,fmOpenRead);
   try SetLength(S,F.Size); F.ReadBuffer(S[1],F.Size); Assert(Pos('ação-007',S)=0);
   finally F.Free end;
 finally DeleteFile(N) end;
 Assert(AbrirProtegido(Proteger('exemplo'))='exemplo');
 writeln('OK fila e protecao local');
end.
