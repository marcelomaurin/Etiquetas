program testar_conexao;
{$mode objfpc}{$H+}{$C+}
uses SysUtils,aiimageproviders,conexaoia;
var U,S,URL,H,C:string; K:TAIImageProviderKind;
begin
 if ParamCount=0 then
 begin
   for K:=Low(K) to High(K) do
   begin
     U:=TAIImageProviderFactory.CreateProvider(K).GetDefaultEndpoint;
     S:=PrepararIA(K,U,'teste',URL,H,C);
     writeln(AIImageProviderKindName(K),' ',URL,' ',S);
     Assert(S='');
     Assert(URL<>'');
     if K in [imgComfyUI,imgAutomatic1111,imgOpenAICompatible] then Assert(C='')
     else begin
       Assert(C<>'');
       Assert(PrepararIA(K,'https://exemplo.invalid','teste',URL,H,C)<>'');
       Assert(C='');
     end;
   end;
   Assert(PrepararIA(imgOpenAI,'https://api.openai.com','teste'+#10,URL,H,C)<>'');
   Assert(C='');
   Halt(0);
 end;
 U:='http://127.0.0.1:'+ParamStr(1);
 for K:=Low(K) to High(K) do
 begin
   S:=TestarIA(K,U,'simulado');
   writeln(AIImageProviderKindName(K),' ',S);
   if K in [imgComfyUI,imgAutomatic1111,imgOpenAICompatible] then
     Assert(Pos('respondeu em',S)>0)
   else Assert(Pos('Nenhuma chave enviada',S)>0);
 end;
end.
