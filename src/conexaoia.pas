unit conexaoia;
{$mode objfpc}{$H+}
interface
uses SysUtils,aiimageproviders;
function TestarIA(K:TAIImageProviderKind; const Endpoint,Token:string):string;
function PrepararIA(K:TAIImageProviderKind; const Endpoint,Token:string; out URL,H,Chave:string):string;
implementation
{$ifdef windows}
uses ComObj,ActiveX,Variants;
{$endif}
function PrepararIA(K:TAIImageProviderKind; const Endpoint,Token:string; out URL,H,Chave:string):string;
const
  Hosts:array[TAIImageProviderKind] of string=('https://api.openai.com','','https://generativelanguage.googleapis.com','https://api.stability.ai','https://api.bfl.ai','','','https://huggingface.co');
  Rotas:array[TAIImageProviderKind] of string=('/v1/models','/v1/models','/v1beta/models','/v1/user/account','/v1/credits','/system_stats','/sdapi/v1/sd-models','/api/whoami-v2');
var U,Host:string; I:Integer;
begin
  URL:=''; H:=''; Chave:='';
  U:=Trim(Endpoint);
  I:=Pos('://',U);
  if I<2 then Exit('URL inválida.');
  I:=I+3;
  while (I<=Length(U)) and (U[I]<>'/') do Inc(I);
  Host:=LowerCase(Copy(U,1,I-1));
  if ((Pos('http://',Host)<>1) and (Pos('https://',Host)<>1)) or
     (Pos('@',Host)>0) or (Pos('?',Host)>0) or (Pos('#',Host)>0) or
     (Pos(#92,Host)>0) or (Pos(' ',Host)>0) or (Pos(#13,U)>0) or (Pos(#10,U)>0) then Exit('Endereço inválido.');
  if (K=imgHuggingFace) and ((Host='https://api-inference.huggingface.co') or
    (Host='https://router.huggingface.co')) then Host:=Hosts[K];
  H:='Authorization'; Chave:='';
  if Hosts[K]<>'' then
  begin
    if Host<>Hosts[K] then Exit('Servidor personalizado. Nenhuma chave enviada.');
    if Trim(Token)='' then Exit('Informe a chave para testar a conta.');
    if (Pos(#10,Token)>0) or (Pos(#13,Token)>0) then Exit('Chave inválida.');
    Chave:='Bearer '+Token;
    if K=imgGemini then begin H:='x-goog-api-key';Chave:=Token end;
    if K=imgBlackForestLabs then begin H:='x-key';Chave:=Token end;
  end;
  URL:=Host+Rotas[K];
  Result:='';
end;
function TestarIA(K:TAIImageProviderKind; const Endpoint,Token:string):string;
{$ifdef windows}
var Req:OleVariant; URL,H,Chave:string; C:Integer; HR:LongInt;
{$endif}
begin
  Result:='Teste de conexão disponível no Windows.';
  {$ifdef windows}
  Result:=PrepararIA(K,Endpoint,Token,URL,H,Chave);
  if Result<>'' then Exit;
  HR:=CoInitialize(nil);
  try
    try
      Req:=CreateOleObject('WinHttp.WinHttpRequest.5.1');
      Req.Open('GET',URL,False);
      Req.Option[6]:=False;
      Req.SetAutoLogonPolicy(2);
      Req.SetTimeouts(2500,3500,3500,6000);
      if Chave<>'' then Req.SetRequestHeader(H,Chave);
      Req.Send;
      C:=Req.Status;
      case C of
        200..299:
          if Pos('json',LowerCase(string(Req.GetResponseHeader('Content-Type'))))>0 then
            Result:='Serviço respondeu em '+URL+'. Não houve geração de imagens nem confirmação do modelo.'
          else Result:='Resposta sem JSON. Confira a rota do serviço.';
        401,403: Result:='Acesso recusado. Confira chave e permissões.';
        404: Result:='Rota de diagnóstico não encontrada.';
        429: Result:='Limite de solicitações atingido.';
        else Result:='HTTP '+IntToStr(C);
      end;
    except
      Result:='Falha ao consultar o serviço. Confira rede, TLS e endereço.';
    end;
  finally
    Req:=Unassigned;
    if HR>=0 then CoUninitialize;
  end;
  {$endif}
end;
end.
