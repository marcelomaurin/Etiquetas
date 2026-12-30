program testar_xlsx;
{$mode objfpc}{$H+}{$C+}
uses Classes, SysUtils, leitorxlsx;
var L:TStringList;
begin
 L:=TStringList.Create;
 try
   LerXLSX(ParamStr(1),L,3);
   Assert(L.Count=2);
   if L[0]='data;primeira' then Assert(L[1]='2026-12-30;3')
   else Assert(L[1]='00017;;"A;B"',L[1]);
   writeln('OK ',L[1]);
 finally L.Free end;
end.
