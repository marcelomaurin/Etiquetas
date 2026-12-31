unit imagemia;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses Classes, SysUtils, ExtDlgs, aiimageproviders;
{$ifdef windows}
function SalvarRetornoIA(const Json,Destino:string):Boolean;
{$endif}
function EscolherImagem(D:TOpenPictureDialog):Boolean;
procedure ProvedoresImagem(L:TStrings);
procedure ModelosImagem(const P:string; L:TStrings);
function PerfilLocal(const P:string):Boolean;
function ProvedorValido(const P:string):Boolean;
function URLPerfil(const P:string):string;
function ModeloPerfil(const P:string):string;
function GerarArquivoIA(const Provedor,Modelo,Endpoint,Token,Qualidade,Descricao,Destino:string;
  W,H:Integer):Boolean;

implementation
uses {$ifdef windows}ComObj, ActiveX, Variants, fpjson, jsonparser, base64,{$endif}
  Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls, URIParser,
  aiunifiedimage, aiimagemodelcatalog, setmain, conexaoia;

function PerfilLocal(const P:string):Boolean;
begin
  Result:=SameText(P,'LocalAI') or SameText(P,'vLLM-Omni');
end;

function ProvedorValido(const P:string):Boolean;
begin
  Result:=PerfilLocal(P) or SameText(P,AIImageProviderKindName(TAIImageProviderFactory.KindFromName(P)));
end;

procedure ProvedoresImagem(L:TStrings);
var K:TAIImageProviderKind;
begin
  L.Clear;
  for K:=Low(K) to High(K) do L.Add(AIImageProviderKindName(K));
  L.Add('LocalAI');
  L.Add('vLLM-Omni');
end;

function URLPerfil(const P:string):string;
begin
  if SameText(P,'LocalAI') then Exit('http://127.0.0.1:8080/v1/images/generations');
  if SameText(P,'vLLM-Omni') then Exit('http://127.0.0.1:8091/v1/images/generations');
  Result:='';
end;

function ModeloPerfil(const P:string):string;
begin
  if SameText(P,'LocalAI') then Exit('stablediffusion');
  if SameText(P,'vLLM-Omni') then Exit('Tongyi-MAI/Z-Image-Turbo');
  Result:=GetAIImageDefaultModel(P);
end;

procedure ModelosImagem(const P:string; L:TStrings);
begin
  L.Clear;
  if PerfilLocal(P) then L.Add(ModeloPerfil(P))
  else GetAIImageModelsForProvider(P,L,False);
end;

{$ifdef windows}
function SalvarRetornoIA(const Json,Destino:string):Boolean;
var Dados,Imagem:TJSONData; Bytes:RawByteString; F:TFileStream;
begin
  Result:=False;
  Dados:=GetJSON(Json);
  try
    Imagem:=Dados.FindPath('data[0].b64_json');
    if (Imagem=nil) or (Length(Imagem.AsString)>45000000) then Exit;
    Bytes:=DecodeStringBase64(Imagem.AsString);
    if Length(Bytes)<8 then Exit;
    F:=TFileStream.Create(Destino,fmCreate);
    try F.WriteBuffer(Bytes[1],Length(Bytes)) finally F.Free end;
    Result:=True;
  finally Dados.Free end;
end;

{ Usa o TLS do Windows e impede o reenvio da chave em redirecionamentos. }
function GerarWindows(const Modelo,Endpoint,Token,Qualidade,Descricao,Destino:string;
  W,H:Integer; Oficial:Boolean):Boolean;
var R:OleVariant; HR,Status:LongInt; Obj:TJSONObject;
    Body:WideString; URL,Q:string;
begin
  Result:=False;
  URL:=Endpoint;
  if Pos('/images/generations',LowerCase(URL))=0 then
    URL:=ExcludeTrailingPathDelimiter(URL)+'/v1/images/generations';
  Obj:=TJSONObject.Create;
  try
    Obj.Add('prompt',Descricao);
    Obj.Add('model',Modelo);
    Obj.Add('size',Format('%dx%d',[W,H]));
    Obj.Add('n',1);
    if not Oficial or (Pos('dall-e',LowerCase(Modelo))=1) then
      Obj.Add('response_format','b64_json')
    else begin
      Q:=LowerCase(Qualidade);
      if Q='hd' then Q:='high';
      if (Q<>'high') and (Q<>'medium') and (Q<>'low') then Q:='auto';
      Obj.Add('quality',Q);
    end;
    Body:=UTF8Decode(Obj.AsJSON);
  finally Obj.Free end;
  HR:=CoInitialize(nil);
  try
    try
      R:=CreateOleObject('WinHttp.WinHttpRequest.5.1');
      R.Open('POST',WideString(URL),False);
      R.Option[6]:=False;
      R.SetAutoLogonPolicy(2);
      R.SetTimeouts(5000,15000,30000,180000);
      R.SetRequestHeader('Content-Type','application/json; charset=utf-8');
      if Token<>'' then R.SetRequestHeader('Authorization','Bearer '+Token);
      R.Send(Body);
      Status:=R.Status;
      if (Status<200) or (Status>=300) then Exit;
      Result:=SalvarRetornoIA(UTF8Encode(WideString(R.ResponseText)),Destino);
    except
      Result:=False;
    end;
  finally
    R:=Unassigned;
    if HR>=0 then CoUninitialize;
  end;
end;
{$endif}

function GerarArquivoIA(const Provedor,Modelo,Endpoint,Token,Qualidade,Descricao,Destino:string;
  W,H:Integer):Boolean;
var G:TAIUnifiedImage; K:TAIImageProviderKind; U:TURI; S,A,B,C:string;
begin
  if not ProvedorValido(Provedor) or (Trim(Modelo)='') or (Trim(Descricao)='') then
    raise Exception.Create('Confira provedor, modelo e descrição.');
  U:=ParseURI(Endpoint);
  if (U.Host='') or (U.UserName<>'') or (U.Password<>'') or
    ((LowerCase(U.Protocol)<>'https') and (LowerCase(U.Protocol)<>'http')) or
    (Pos('?',Endpoint)>0) or (Pos('#',Endpoint)>0) or (Pos(#10,Token)>0) or (Pos(#13,Token)>0) then
    raise Exception.Create('Endereço ou chave inválida.');
  if (Token<>'') and SameText(U.Protocol,'http') and not
    (SameText(U.Host,'localhost') or (U.Host='127.0.0.1') or (U.Host='::1')) then
    raise Exception.Create('Use HTTPS para enviar uma chave a outro computador.');
  K:=TAIImageProviderFactory.KindFromName(Provedor);
  if K in [imgOpenAI,imgGemini,imgStability,imgBlackForestLabs,imgHuggingFace] then
  begin
    S:=PrepararIA(K,Endpoint,Token,A,B,C);
    if S<>'' then raise Exception.Create(S);
  end;
  {$ifdef windows}
  if K in [imgOpenAI,imgOpenAICompatible] then
    Exit(GerarWindows(Modelo,Endpoint,Token,Qualidade,Descricao,Destino,W,H,K=imgOpenAI));
  {$endif}
  G:=TAIUnifiedImage.Create(nil);
  try
    G.ProviderKind:=K;
    G.Model:=Modelo;
    G.Endpoint:=Endpoint;
    G.Token:=Token;
    G.Width:=W;
    G.Height:=H;
    G.Quality:=Qualidade;
    try
      Result:=G.GenerateToFile(Descricao,Destino) and FileExists(Destino);
    except
      Result:=False;
    end;
  finally G.Free end;
end;

type
  TGeracao=class(TThread)
    Provedor,Modelo,URL,Token,Qualidade,Descricao,Arquivo,Erro:string;
    W,H:Integer;
    procedure Execute; override;
    destructor Destroy; override;
  end;
  TSeletor=class(TForm)
  private
    Texto:TMemo;
    Foto:TImage;
    Gerar,Usar,Abrir:TButton;
    Aviso:TLabel;
    Tempo:TTimer;
    Trabalho:TGeracao;
    Caminho:string;
    procedure Montar;
    procedure Criar(Sender:TObject);
    procedure Conferir(Sender:TObject);
    procedure Fechando(Sender:TObject; var Pode:Boolean);
  end;

procedure TGeracao.Execute;
begin
  try
    if not GerarArquivoIA(Provedor,Modelo,URL,Token,Qualidade,Descricao,Arquivo,W,H) then
      Erro:='Falha na geração. Confira conexão, modelo, chave e permissões no provedor.';
  except on E:Exception do Erro:=E.Message end;
  Token:='';
end;

destructor TGeracao.Destroy;
begin
  if (Arquivo<>'') and FileExists(Arquivo) then DeleteFile(Arquivo);
  inherited Destroy;
end;

procedure TSeletor.Fechando(Sender:TObject; var Pode:Boolean);
begin
  Pode:=Trabalho=nil;
  if not Pode then Aviso.Caption:='Aguarde o fim da solicitação em andamento.';
end;

function ServidorImagem(const Endpoint:string):string;
begin
  try Result:=ParseURI(Endpoint).Host except Result:='' end;
  if Result='' then Result:='não configurado';
end;

procedure TSeletor.Montar;
  function Botao(const S:string; X,Y,W,MR:Integer):TButton;
  begin
    Result:=TButton.Create(Self);
    Result.Parent:=Self;
    Result.Caption:=S;
    Result.SetBounds(X,Y,W,36);
    Result.ModalResult:=MR;
  end;
var L:TLabel;
begin
  BorderStyle:=bsDialog;
  Position:=poScreenCenter;
  ClientWidth:=678;
  ClientHeight:=394;
  Caption:='Escolher imagem';
  OnCloseQuery:=@Fechando;
  Abrir:=Botao('Abrir arquivo do computador',16,14,322,mrOk);
  Abrir.Default:=True;
  Abrir.Name:='ArquivoLocal';
  L:=TLabel.Create(Self); L.Parent:=Self;
  L.SetBounds(16,68,322,22); L.Caption:='Descreva a imagem que deseja criar';
  Texto:=TMemo.Create(Self); Texto.Parent:=Self;
  Texto.SetBounds(16,96,322,105); Texto.ScrollBars:=ssVertical;
  Texto.MaxLength:=3000;
  Gerar:=Botao('Criar imagem por IA',16,213,322,mrNone);
  Gerar.Name:='GerarIA';
  Texto.Name:='PromptIA';
  Gerar.OnClick:=@Criar;
  Aviso:=TLabel.Create(Self); Aviso.Parent:=Self;
  Aviso.AutoSize:=False; Aviso.WordWrap:=True;
  Aviso.SetBounds(16,260,322,122);
  Gerar.Enabled:=Assigned(FSetMain);
  if Gerar.Enabled then
    Aviso.Caption:=FSetMain.IAImageProvider+' / '+FSetMain.IAImageModel+LineEnding+
      'Servidor '+ServidorImagem(FSetMain.IAImageEndpoint)+LineEnding+
      'Só a descrição será enviada ao provedor. Pode haver cobrança. Ajuste em Ferramentas > Configurar IA.'
  else Aviso.Caption:='Configure a IA no menu Ferramentas.';
  Foto:=TImage.Create(Self); Foto.Parent:=Self;
  Foto.SetBounds(354,14,308,308); Foto.Proportional:=True; Foto.Stretch:=True; Foto.Center:=True;
  Usar:=Botao('Usar imagem',354,342,168,mrYes);
  Usar.Name:='AplicarIA';
  Usar.Enabled:=False;
  Botao('Cancelar',532,342,130,mrCancel).Cancel:=True;
  Tempo:=TTimer.Create(Self); Tempo.Enabled:=False;
  Tempo.Interval:=150; Tempo.OnTimer:=@Conferir;
end;

procedure TSeletor.Criar(Sender:TObject);
var Id:TGUID; Dir:string;
begin
  if (Trim(Texto.Text)='') or (Trabalho<>nil) then begin Texto.SetFocus; Exit end;
  Dir:=GetAppConfigDir(False)+'imagens-ia'+PathDelim;
  if not ForceDirectories(Dir) or (CreateGUID(Id)<>0) then
    raise Exception.Create('Não foi possível preparar a pasta de imagens.');
  Caminho:=Dir+Copy(GUIDToString(Id),2,36)+'.png';
  Usar.Enabled:=False;
  Foto.Picture.Clear;
  Trabalho:=TGeracao.Create(True);
  Trabalho.FreeOnTerminate:=False;
  Trabalho.Provedor:=FSetMain.IAImageProvider;
  Trabalho.Modelo:=FSetMain.IAImageModel;
  Trabalho.URL:=FSetMain.IAImageEndpoint;
  Trabalho.Token:=FSetMain.IAImageToken;
  Trabalho.Qualidade:=FSetMain.IAImageQuality;
  Trabalho.W:=FSetMain.IAImageWidth;
  Trabalho.H:=FSetMain.IAImageHeight;
  Trabalho.Descricao:=Trim(Texto.Text);
  Trabalho.Arquivo:=Caminho+'.tmp.png';
  Gerar.Enabled:=False; Abrir.Enabled:=False; Texto.Enabled:=False;
  Aviso.Caption:='Gerando com '+Trabalho.Provedor+'...';
  Trabalho.Start;
  Tempo.Enabled:=True;
end;

procedure TSeletor.Conferir(Sender:TObject);
var F:TFileStream;
begin
  if (Trabalho=nil) or not Trabalho.Finished then Exit;
  Tempo.Enabled:=False;
  try
    Trabalho.WaitFor;
    if Trabalho.Erro<>'' then begin Aviso.Caption:=Trabalho.Erro; Exit end;
    try
      F:=TFileStream.Create(Trabalho.Arquivo,fmOpenRead or fmShareDenyWrite);
      try
        if (F.Size<8) or (F.Size>32*1024*1024) then raise Exception.Create('Tamanho inválido');
        Foto.Picture.LoadFromStream(F);
      finally F.Free end;
      Usar.Enabled:=Assigned(Foto.Picture.Graphic) and not Foto.Picture.Graphic.Empty;
      Aviso.Caption:='Confira a prévia. Para salvar no perfil local e aplicar, clique em Usar imagem.';
    except
      Aviso.Caption:='O provedor não retornou uma imagem válida em formato compatível.';
    end;
  finally
    FreeAndNil(Trabalho);
    Gerar.Enabled:=True; Abrir.Enabled:=True; Texto.Enabled:=True;
  end;
end;

function EscolherImagem(D:TOpenPictureDialog):Boolean;
var Jan:TSeletor; PNG:TPortableNetworkGraphic;
begin
  Result:=False;
  Jan:=TSeletor.CreateNew(nil);
  try
    Jan.Montar;
    case Jan.ShowModal of
      mrOk: Result:=D.Execute;
      mrYes: begin
        PNG:=TPortableNetworkGraphic.Create;
        try
          PNG.Assign(Jan.Foto.Picture.Graphic);
          PNG.SaveToFile(Jan.Caminho);
          D.FileName:=Jan.Caminho;
          Result:=True;
        finally PNG.Free end;
      end;
    end;
  finally Jan.Free end;
end;
end.
