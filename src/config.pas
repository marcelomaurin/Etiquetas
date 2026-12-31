unit config;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, EditBtn,
  Buttons, ComCtrls, ExtCtrls, setmain, fileutil,
  PrintersDlgs, uIdioma, ailistserialdevices, aiimagemodelcatalog,
  aiimageproviders, aiunifiedimage, editormodelos;

type

  { Tfrmconfig }

  Tfrmconfig = class(TForm)
    btDelete: TBitBtn;
    btDelete1: TBitBtn;
    btSave: TBitBtn;
    edDB: TFileNameEdit;
    edDLL: TFileNameEdit;
    edEndereco1: TEdit;
    edSerial: TEdit;
    edPessoa: TEdit;
    edPessoa1: TEdit;
    edEndereco2: TEdit;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    PageControl1: TPageControl;
    Panel1: TPanel;
    PrinterSetupDialog1: TPrinterSetupDialog;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    tsconn: TTabSheet;
    tsLocation: TTabSheet;
    procedure btDelete1Click(Sender: TObject);
    procedure btDeleteClick(Sender: TObject);
    procedure btSaveClick(Sender: TObject);
    procedure btSalvarClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    FlblIdioma: TLabel;
    FcbIdioma: TComboBox;
    // Controles de porta serial em TabSheet1
    FSerialList: TAIListSerialDevices;
    FcbSerial: TComboBox;
    FbtnAtualizarSerial: TButton;
    FlblInfoSerial: TLabel;
    // Controles da aba IA de Imagem
    FtsIAImagem: TTabSheet;
    FlblIAProvedor: TLabel;
    FcbIAProvedor: TComboBox;
    FlblIAQualidade: TLabel;
    FcbIAQualidade: TComboBox;
    FlblIADimensao: TLabel;
    FcbIADimensao: TComboBox;
    FlblIAModelo: TLabel;
    FcbIAModelo: TComboBox;
    FlblIAUrl: TLabel;
    FedIAUrl: TEdit;
    FbtnIAResetUrl: TButton;
    FlblIAToken: TLabel;
    FedIAToken: TEdit;
    FchkIAMostrarToken: TCheckBox;
    FbtnIAValidar: TButton;
    FlblIAInfo: TLabel;
    FUltimaUrlCatalogo, FProvedorAtual: string;
    FModelosSessao, FUrlsSessao, FChavesSessao: array[TAIImageProviderKind] of string;
    // Controles da aba Modelos de Etiquetas
    FtsModelos: TTabSheet;
    FbtnAbrirEditorModelos: TButton;
    FlblInfoModelos: TLabel;
    procedure TesteConexaoClick(Sender:TObject);
    procedure CatalogoClick(Sender: TObject);
    procedure GarantirAbaModelos;
    procedure btnAbrirEditorModelosClick(Sender: TObject);
    procedure GarantirControleIdioma;
    procedure GarantirControlesSerial;
    procedure GarantirAbaIAImagem;
    procedure AtualizarPortasSeriais(const APortaSelecionada: string);
    procedure AtualizarInfoSerial;
    procedure PopularModelosPorProvedor(const AProvedor, AModeloPreferido: string;
      AAtualizarUrlSePadrao: Boolean);
    function ObterUrlPadrao(const AProvedor, AModelo: string): string;
    procedure AtualizarInfoIAImagem;
    procedure CarregarConfigIAImagem;
    procedure ParseDimensaoIA(const ATexto: string; out AW, AH: Integer);
    procedure cbSerialChange(Sender: TObject);
    procedure btnAtualizarSerialClick(Sender: TObject);
    procedure cbIAProvedorChange(Sender: TObject);
    procedure cbIAModeloChange(Sender: TObject);
    procedure btnIAResetUrlClick(Sender: TObject);
    procedure chkIAMostrarTokenClick(Sender: TObject);
    procedure btnIAValidarClick(Sender: TObject);
  public
    AbrirNaIA: Boolean;
    procedure CreateDB(local: String; destino : String);
    procedure DropDB(destino: string);

  end;

var
  frmconfig: Tfrmconfig;

implementation

uses imagemia, dmbase, conexaoia, aillmmodelcatalog, aisoundmodelcatalog, aivideomodelcatalog;

{$R *.lfm}

{ Tfrmconfig }

procedure Tfrmconfig.GarantirControleIdioma;
var
  I: Integer;
begin
  if Assigned(FcbIdioma) then
    Exit;

  FlblIdioma := TLabel.Create(Self);
  FlblIdioma.Parent := tsLocation;
  FlblIdioma.Left := 8;
  FlblIdioma.Top := 160;
  FlblIdioma.Caption := 'Idioma do aplicativo';

  FcbIdioma := TComboBox.Create(Self);
  FcbIdioma.Parent := tsLocation;
  FcbIdioma.Tag := -999;
  FcbIdioma.Style := csDropDownList;
  FcbIdioma.Left := 8;
  FcbIdioma.Top := 180;
  FcbIdioma.Width := 240;
  for I := Low(IDIOMAS_SUPORTADOS) to High(IDIOMAS_SUPORTADOS) do
    FcbIdioma.Items.Add(IDIOMAS_SUPORTADOS[I].NomeNativo);
end;

procedure Tfrmconfig.GarantirControlesSerial;
begin
  if not Assigned(FSerialList) then
  begin
    FSerialList := TAIListSerialDevices.Create(Self);
    FSerialList.OnlyAvailable := True;
    FSerialList.IncludeSystemPorts := True;
    FSerialList.IncludeUSBSerial := True;
    FSerialList.IncludeBluetooth := True;
    FSerialList.ProbeOpenable := False;
  end;

  if Assigned(FcbSerial) then
    Exit;

  Label7.Caption := 'Porta Serial:';
  edSerial.Visible := False;

  FcbSerial := TComboBox.Create(Self);
  FcbSerial.Parent := TabSheet1;
  FcbSerial.Tag := -999;
  FcbSerial.Style := csDropDown;
  FcbSerial.Left := 11;
  FcbSerial.Top := 34;
  FcbSerial.Width := 230;
  FcbSerial.OnChange := @cbSerialChange;
  FcbSerial.OnSelect := @cbSerialChange;

  FbtnAtualizarSerial := TButton.Create(Self);
  FbtnAtualizarSerial.Parent := TabSheet1;
  FbtnAtualizarSerial.Left := 249;
  FbtnAtualizarSerial.Top := 33;
  FbtnAtualizarSerial.Width := 110;
  FbtnAtualizarSerial.Height := 25;
  FbtnAtualizarSerial.Caption := 'Atualizar';
  FbtnAtualizarSerial.OnClick := @btnAtualizarSerialClick;

  FlblInfoSerial := TLabel.Create(Self);
  FlblInfoSerial.Parent := TabSheet1;
  FlblInfoSerial.Tag := -999;
  FlblInfoSerial.AutoSize := False;
  FlblInfoSerial.WordWrap := True;
  FlblInfoSerial.Left := 11;
  FlblInfoSerial.Top := 68;
  FlblInfoSerial.Width := 475;
  FlblInfoSerial.Height := 48;
end;

procedure Tfrmconfig.AtualizarInfoSerial;
var
  Porta: string;
  Dev: TAIListSerialDeviceItem;
begin
  if (not Assigned(FlblInfoSerial)) or (not Assigned(FcbSerial)) then
    Exit;

  Porta := Trim(FcbSerial.Text);
  if Assigned(FSerialList) and (Porta <> '') then
  begin
    Dev := FSerialList.FindByDeviceName(Porta);
    if Assigned(Dev) then
    begin
      if Trim(Dev.Description) <> '' then
        FlblInfoSerial.Caption := Dev.DisplayName + ' — ' + Dev.Description
      else
        FlblInfoSerial.Caption := Dev.DisplayName;
      Exit;
    end;
  end;

  if Assigned(FSerialList) and (FSerialList.Count > 0) then
    FlblInfoSerial.Caption := TrFmt('%d porta(s) serial(is) detectada(s).', [FSerialList.Count])
  else
    FlblInfoSerial.Caption := Tr('Nenhuma porta serial detectada. Você pode digitar manualmente (ex: COM3).');
end;

procedure Tfrmconfig.AtualizarPortasSeriais(const APortaSelecionada: string);
var
  Alvo: string;
  Idx: Integer;
begin
  GarantirControlesSerial;
  Alvo := Trim(APortaSelecionada);
  FSerialList.Refresh;
  FSerialList.GetDeviceNames(FcbSerial.Items, True);

  if (Alvo <> '') and (FcbSerial.Items.IndexOf(Alvo) < 0) then
    FcbSerial.Items.Add(Alvo);

  Idx := FcbSerial.Items.IndexOf(Alvo);
  if Idx >= 0 then
    FcbSerial.ItemIndex := Idx;
  FcbSerial.Text := Alvo;
  edSerial.Text := Alvo;
  AtualizarInfoSerial;
end;

procedure Tfrmconfig.cbSerialChange(Sender: TObject);
begin
  if Assigned(FcbSerial) then
    edSerial.Text := Trim(FcbSerial.Text);
  AtualizarInfoSerial;
end;

procedure Tfrmconfig.btnAtualizarSerialClick(Sender: TObject);
var
  Atual: string;
begin
  Atual := '';
  if Assigned(FcbSerial) then
    Atual := FcbSerial.Text;
  AtualizarPortasSeriais(Atual);
end;

procedure Tfrmconfig.GarantirAbaModelos;
begin
  if Assigned(FtsModelos) then
    Exit;

  FtsModelos := TTabSheet.Create(Self);
  FtsModelos.PageControl := PageControl1;
  FtsModelos.Caption := 'Modelos de Etiquetas';

  FlblInfoModelos := TLabel.Create(Self);
  FlblInfoModelos.Parent := FtsModelos;
  FlblInfoModelos.AutoSize := False;
  FlblInfoModelos.WordWrap := True;
  FlblInfoModelos.SetBounds(16, 20, 480, 96);
  FlblInfoModelos.Caption :=
    'Edite modelos de etiquetas já cadastrados ou crie novos modelos personalizados.' + sLineBreak +
    'Configure comprimento, altura, margem (gap/marca preta) entre etiquetas,' + sLineBreak +
    'detecção de fim de etiqueta e opção de picote/corte da impressora.';

  FbtnAbrirEditorModelos := TButton.Create(Self);
  FbtnAbrirEditorModelos.Parent := FtsModelos;
  FbtnAbrirEditorModelos.Caption := 'Editar Modelos de Etiquetas...';
  FbtnAbrirEditorModelos.SetBounds(16, 128, 240, 34);
  FbtnAbrirEditorModelos.OnClick := @btnAbrirEditorModelosClick;
end;

procedure Tfrmconfig.btnAbrirEditorModelosClick(Sender: TObject);
begin
  AbrirEditorModelos(Self);
end;

procedure Tfrmconfig.GarantirAbaIAImagem;
begin
  if Assigned(FtsIAImagem) then
    Exit;

  FtsIAImagem := TTabSheet.Create(Self);
  FtsIAImagem.PageControl := PageControl1;
  FtsIAImagem.Name := 'ConfigImagemIA';
  FtsIAImagem.Caption := 'IA de Imagem';

  FlblIAProvedor := TLabel.Create(Self);
  FlblIAProvedor.Parent := FtsIAImagem;
  FlblIAProvedor.Left := 10;
  FlblIAProvedor.Top := 10;
  FlblIAProvedor.Caption := 'Provedor:';

  FcbIAProvedor := TComboBox.Create(Self);
  FcbIAProvedor.Parent := FtsIAImagem;
  FcbIAProvedor.Name := 'ProvedorImagem';
  FcbIAProvedor.Tag := -999;
  FcbIAProvedor.Style := csDropDownList;
  FcbIAProvedor.Left := 10;
  FcbIAProvedor.Top := 28;
  FcbIAProvedor.Width := 220;
  FcbIAProvedor.OnChange := @cbIAProvedorChange;
  ProvedoresImagem(FcbIAProvedor.Items);
  with TButton.Create(Self) do
  begin
    Parent := FtsIAImagem;
    SetBounds(182, 214, 182, 26);
    Caption := 'Catálogo de provedores';
    OnClick := @CatalogoClick;
  end;

  with TButton.Create(Self) do
  begin
    Parent:=FtsIAImagem;
    SetBounds(366,214,126,26);
    Caption:='Testar conexão';
    OnClick:=@TesteConexaoClick;
  end;
  FlblIAQualidade := TLabel.Create(Self);
  FlblIAQualidade.Parent := FtsIAImagem;
  FlblIAQualidade.Left := 244;
  FlblIAQualidade.Top := 10;
  FlblIAQualidade.Caption := 'Qualidade:';

  FcbIAQualidade := TComboBox.Create(Self);
  FcbIAQualidade.Parent := FtsIAImagem;
  FcbIAQualidade.Tag := -999;
  FcbIAQualidade.Style := csDropDown;
  FcbIAQualidade.Left := 244;
  FcbIAQualidade.Top := 28;
  FcbIAQualidade.Width := 115;
  FcbIAQualidade.Items.Add('standard');
  FcbIAQualidade.Items.Add('hd');
  FcbIAQualidade.Items.Add('high');
  FcbIAQualidade.Items.Add('medium');
  FcbIAQualidade.Items.Add('low');
  FcbIAQualidade.Items.Add('auto');

  FlblIADimensao := TLabel.Create(Self);
  FlblIADimensao.Parent := FtsIAImagem;
  FlblIADimensao.Left := 372;
  FlblIADimensao.Top := 10;
  FlblIADimensao.Caption := 'Dimensão:';

  FcbIADimensao := TComboBox.Create(Self);
  FcbIADimensao.Parent := FtsIAImagem;
  FcbIADimensao.Tag := -999;
  FcbIADimensao.Style := csDropDown;
  FcbIADimensao.Left := 372;
  FcbIADimensao.Top := 28;
  FcbIADimensao.Width := 120;
  FcbIADimensao.Items.Add('1024x1024');
  FcbIADimensao.Items.Add('1024x1536');
  FcbIADimensao.Items.Add('1536x1024');
  FcbIADimensao.Items.Add('512x512');
  FcbIADimensao.Items.Add('256x256');

  FlblIAModelo := TLabel.Create(Self);
  FlblIAModelo.Parent := FtsIAImagem;
  FlblIAModelo.Left := 10;
  FlblIAModelo.Top := 60;
  FlblIAModelo.Caption := 'Modelo (selecione ou digite):';

  FcbIAModelo := TComboBox.Create(Self);
  FcbIAModelo.Parent := FtsIAImagem;
  FcbIAModelo.Tag := -999;
  FcbIAModelo.Style := csDropDown;
  FcbIAModelo.Left := 10;
  FcbIAModelo.Top := 78;
  FcbIAModelo.Width := 482;
  FcbIAModelo.OnChange := @cbIAModeloChange;
  FcbIAModelo.OnSelect := @cbIAModeloChange;

  FlblIAUrl := TLabel.Create(Self);
  FlblIAUrl.Parent := FtsIAImagem;
  FlblIAUrl.Left := 10;
  FlblIAUrl.Top := 110;
  FlblIAUrl.Caption := 'URL / Endpoint:';

  FedIAUrl := TEdit.Create(Self);
  FedIAUrl.Parent := FtsIAImagem;
  FedIAUrl.Tag := -999;
  FedIAUrl.Left := 10;
  FedIAUrl.Top := 128;
  FedIAUrl.Width := 372;

  FbtnIAResetUrl := TButton.Create(Self);
  FbtnIAResetUrl.Parent := FtsIAImagem;
  FbtnIAResetUrl.Left := 390;
  FbtnIAResetUrl.Top := 127;
  FbtnIAResetUrl.Width := 102;
  FbtnIAResetUrl.Height := 25;
  FbtnIAResetUrl.Caption := 'URL Padrão';
  FbtnIAResetUrl.OnClick := @btnIAResetUrlClick;

  FlblIAToken := TLabel.Create(Self);
  FlblIAToken.Parent := FtsIAImagem;
  FlblIAToken.Left := 10;
  FlblIAToken.Top := 160;
  FlblIAToken.Caption := 'Token / Chave API:';

  FedIAToken := TEdit.Create(Self);
  FedIAToken.Parent := FtsIAImagem;
  FedIAToken.Tag := -999;
  FedIAToken.Left := 10;
  FedIAToken.Top := 178;
  FedIAToken.Width := 332;
  FedIAToken.PasswordChar := '*';

  FchkIAMostrarToken := TCheckBox.Create(Self);
  FchkIAMostrarToken.Parent := FtsIAImagem;
  FchkIAMostrarToken.Left := 352;
  FchkIAMostrarToken.Top := 180;
  FchkIAMostrarToken.Width := 142;
  FchkIAMostrarToken.Caption := 'Mostrar token';
  FchkIAMostrarToken.OnClick := @chkIAMostrarTokenClick;

  FbtnIAValidar := TButton.Create(Self);
  FbtnIAValidar.Parent := FtsIAImagem;
  FbtnIAValidar.Left := 10;
  FbtnIAValidar.Top := 214;
  FbtnIAValidar.Width := 170;
  FbtnIAValidar.Height := 26;
  FbtnIAValidar.Caption := 'Validar configuração';
  FbtnIAValidar.OnClick := @btnIAValidarClick;

  FlblIAInfo := TLabel.Create(Self);
  FlblIAInfo.Parent := FtsIAImagem;
  FlblIAInfo.Tag := -999;
  FlblIAInfo.AutoSize := False;
  FlblIAInfo.WordWrap := True;
  FlblIAInfo.Left := 10;
  FlblIAInfo.Top := 248;
  FlblIAInfo.Width := 482;
  FlblIAInfo.Height := 46;
end;

procedure Tfrmconfig.TesteConexaoClick(Sender:TObject);
var K:TAIImageProviderKind; S:string;
begin
  K:=TAIImageProviderFactory.KindFromName(FcbIAProvedor.Text);
  if not ProvedorValido(FcbIAProvedor.Text) then
  begin ShowMessage('Escolha um provedor reconhecido.');Exit end;
  Screen.Cursor:=crHourGlass;
  try
    S:=TestarIA(K,FedIAUrl.Text,Trim(FedIAToken.Text));
  finally Screen.Cursor:=crDefault end;
  ShowMessage(S);
end;

procedure Tfrmconfig.CatalogoClick(Sender: TObject);
var D: TForm; L: TListBox; P, M: TStringList; I, J: Integer; Grupo: string;
begin
  D := TForm.CreateNew(Self);
  P := TStringList.Create;
  M := TStringList.Create;
  try
    D.Caption := 'Catálogo CHATGPT • modelos sugeridos por componente';
    D.Position := poScreenCenter;
    D.SetBounds(0,0,690,490);
    L := TListBox.Create(D);
    L.Parent := D;
    L.Align := alClient;
    L.ScrollWidth := 1200;
    for I := 0 to 3 do
    begin
      case I of
        0: begin Grupo := 'Imagem'; ProvedoresImagem(P); end;
        1: begin Grupo := 'Texto'; GetAILLMProviders(P); end;
        2: begin Grupo := 'Voz e áudio'; GetAISoundProviders(P); end;
        3: begin Grupo := 'Vídeo'; GetAIVideoProviders(P); end;
      end;
      P.Sort;
      L.Items.Add(Format('%s (%d)',[Grupo,P.Count]));
      for J := 0 to P.Count-1 do
      begin
        case I of
          0: ModelosImagem(P[J],M);
          1: GetAILLMModelsForProvider(P[J],M);
          2: GetAISoundModelsForProvider(P[J],M);
          3: GetAIVideoModelsForProvider(P[J],M);
        end;
        L.Items.Add('    ' + P[J] + '   •   ' + IntToStr(M.Count) + ' modelo(s)');
        L.Items.AddStrings(M);
      end;
      L.Items.Add('');
    end;
    D.ShowModal;
  finally
    M.Free;
    P.Free;
    D.Free;
  end;
end;

function Tfrmconfig.ObterUrlPadrao(const AProvedor, AModelo: string): string;
var
  Info: TAIImageModelInfo;
  Kind: TAIImageProviderKind;
  Prov: IAIImageProvider;
begin
  Result := '';
  if PerfilLocal(AProvedor) then Exit(URLPerfil(AProvedor));
  if FindAIImageModel(AProvedor, AModelo, Info) then
    Exit(Info.DefaultEndpoint);

  if FindAIImageModel(AProvedor, ModeloPerfil(AProvedor), Info) then
    Exit(Info.DefaultEndpoint);

  Kind := TAIImageProviderFactory.KindFromName(AProvedor);
  Prov := TAIImageProviderFactory.CreateProvider(Kind);
  if Assigned(Prov) then
    Result := Prov.GetDefaultEndpoint;
end;

procedure Tfrmconfig.AtualizarInfoIAImagem;
var
  Provedor, Modelo: string;
  Info: TAIImageModelInfo;
  Flags: string;
begin
  if not Assigned(FlblIAInfo) then
    Exit;

  Provedor := Trim(FcbIAProvedor.Text);
  Modelo := Trim(FcbIAModelo.Text);
  if FindAIImageModel(Provedor, Modelo, Info) then
  begin
    Flags := '';
    if Info.RequiresAPIKey then
      Flags := Tr('Requer Token/API Key')
    else
      Flags := Tr('Servidor local / sem API Key obrigatória');

    if Info.IsLegacy then Flags := 'Legado • ' + Flags;
    if Info.RunsOnCPUWithoutGPU then
      Flags := Flags + ' | CPU OK';

    FlblIAInfo.Caption := Format('%s (%dx%d) — %s',
      [Info.FriendlyName, Info.DefaultWidth, Info.DefaultHeight, Flags]);
  end
  else if Modelo <> '' then
    FlblIAInfo.Caption := TrFmt('Modelo personalizado "%s" no provedor %s.', [Modelo, Provedor])
  else
    FlblIAInfo.Caption := Tr('Selecione um modelo da lista ou digite o identificador desejado.');
end;

procedure Tfrmconfig.PopularModelosPorProvedor(const AProvedor,
  AModeloPreferido: string; AAtualizarUrlSePadrao: Boolean);
var
  AlvoModelo, UrlPadrao, UrlAtual: string;
  Idx: Integer;
begin
  if not Assigned(FcbIAModelo) then
    Exit;

  ModelosImagem(AProvedor, FcbIAModelo.Items);

  AlvoModelo := Trim(AModeloPreferido);
  if AlvoModelo = '' then
    AlvoModelo := ModeloPerfil(AProvedor);

  if (AlvoModelo <> '') and (FcbIAModelo.Items.IndexOf(AlvoModelo) < 0) then
    FcbIAModelo.Items.Add(AlvoModelo);

  Idx := FcbIAModelo.Items.IndexOf(AlvoModelo);
  if Idx >= 0 then
    FcbIAModelo.ItemIndex := Idx;
  FcbIAModelo.Text := AlvoModelo;

  UrlPadrao := ObterUrlPadrao(AProvedor, AlvoModelo);
  if Assigned(FedIAUrl) then
  begin
    UrlAtual := Trim(FedIAUrl.Text);
    if AAtualizarUrlSePadrao and ((UrlAtual = '') or SameText(UrlAtual, FUltimaUrlCatalogo)) then
      FedIAUrl.Text := UrlPadrao;
  end;
  FUltimaUrlCatalogo := UrlPadrao;
  AtualizarInfoIAImagem;
end;

procedure Tfrmconfig.CarregarConfigIAImagem;
var
  Idx, W, H: Integer;
  K: TAIImageProviderKind;
  Provedor, DimTxt: string;
begin
  GarantirAbaIAImagem;

  for K:=Low(TAIImageProviderKind) to High(TAIImageProviderKind) do
  begin
    FChavesSessao[K] := '';
    FUrlsSessao[K] := '';
    FModelosSessao[K] := '';
  end;
  ProvedoresImagem(FcbIAProvedor.Items);
  Provedor := Trim(FSetMain.IAImageProvider);
  if Provedor = '' then
    Provedor := 'OpenAI';

  Idx := FcbIAProvedor.Items.IndexOf(Provedor);
  if Idx < 0 then
  begin
    if SameText(Provedor, 'BFL') or SameText(Provedor,'Black Forest Labs') then
      Idx := FcbIAProvedor.Items.IndexOf('BlackForestLabs')
    else if SameText(Provedor, 'Forge') or SameText(Provedor,'A1111') then
      Idx := FcbIAProvedor.Items.IndexOf('Automatic1111')
    else
      Idx := FcbIAProvedor.Items.Add(Provedor);
  end;
  FProvedorAtual := FcbIAProvedor.Items[Idx];
  if (Idx >= 0) and (Idx < FcbIAProvedor.Items.Count) then
    FcbIAProvedor.ItemIndex := Idx;

  FUltimaUrlCatalogo := ObterUrlPadrao(FcbIAProvedor.Text, FSetMain.IAImageModel);
  if Trim(FSetMain.IAImageEndpoint) <> '' then
    FedIAUrl.Text := Trim(FSetMain.IAImageEndpoint)
  else
    FedIAUrl.Text := FUltimaUrlCatalogo;

  PopularModelosPorProvedor(FcbIAProvedor.Text, FSetMain.IAImageModel, False);

  if SameText(FedIAUrl.Text,'https://api.bfl.ml/v1/flux-pro-1.1') and
     SameText(FProvedorAtual,'BlackForestLabs') then FedIAUrl.Text := FUltimaUrlCatalogo;
  FedIAToken.Text := FSetMain.IAImageToken;
  FchkIAMostrarToken.Checked := False;
  if FSetMain.IAImageQuality <> '' then
    FcbIAQualidade.Text := FSetMain.IAImageQuality
  else
    FcbIAQualidade.Text := 'standard';

  W := FSetMain.IAImageWidth;
  H := FSetMain.IAImageHeight;
  if W <= 0 then W := 1024;
  if H <= 0 then H := 1024;
  DimTxt := Format('%dx%d', [W, H]);
  if FcbIADimensao.Items.IndexOf(DimTxt) < 0 then
    FcbIADimensao.Items.Add(DimTxt);
  FcbIADimensao.Text := DimTxt;
end;

procedure Tfrmconfig.ParseDimensaoIA(const ATexto: string; out AW, AH: Integer);
var
  S: string;
  P: Integer;
begin
  AW := 1024;
  AH := 1024;
  S := LowerCase(Trim(ATexto));
  P := Pos('x', S);
  if P > 1 then
  begin
    AW := StrToIntDef(Trim(Copy(S, 1, P - 1)), 1024);
    AH := StrToIntDef(Trim(Copy(S, P + 1, MaxInt)), 1024);
  end;
  if AW <= 0 then AW := 1024;
  if AH <= 0 then AH := 1024;
end;

procedure Tfrmconfig.cbIAProvedorChange(Sender: TObject);
var K: TAIImageProviderKind;
begin
  if not Assigned(FedIAToken) or SameText(FProvedorAtual,FcbIAProvedor.Text) then Exit;
  K := TAIImageProviderFactory.KindFromName(FProvedorAtual);
  if SameText(AIImageProviderKindName(K), FProvedorAtual) then
  begin
    FChavesSessao[K] := FedIAToken.Text;
    FUrlsSessao[K] := FedIAUrl.Text;
    FModelosSessao[K] := FcbIAModelo.Text;
  end;
  FProvedorAtual := FcbIAProvedor.Text;
  K := TAIImageProviderFactory.KindFromName(FProvedorAtual);
  FchkIAMostrarToken.Checked := False;
  FedIAToken.Clear;
  FedIAUrl.Clear;
  if PerfilLocal(FProvedorAtual) then
    PopularModelosPorProvedor(FProvedorAtual, ModeloPerfil(FProvedorAtual), True)
  else if SameText(AIImageProviderKindName(K), FProvedorAtual) then
  begin
    PopularModelosPorProvedor(FProvedorAtual, FModelosSessao[K], True);
    if FUrlsSessao[K] <> '' then FedIAUrl.Text := FUrlsSessao[K];
    FedIAToken.Text := FChavesSessao[K];
  end
  else
  begin
    PopularModelosPorProvedor(FProvedorAtual, FSetMain.IAImageModel, False);
    FedIAUrl.Text := FSetMain.IAImageEndpoint;
    FedIAToken.Text := FSetMain.IAImageToken;
  end;
end;

procedure Tfrmconfig.cbIAModeloChange(Sender: TObject);
var
  UrlPadrao, UrlAtual: string;
begin
  if (not Assigned(FcbIAProvedor)) or (not Assigned(FcbIAModelo)) then
    Exit;

  UrlPadrao := ObterUrlPadrao(FcbIAProvedor.Text, FcbIAModelo.Text);
  if Assigned(FedIAUrl) and (UrlPadrao <> '') then
  begin
    UrlAtual := Trim(FedIAUrl.Text);
    if (UrlAtual = '') or SameText(UrlAtual, FUltimaUrlCatalogo) then
      FedIAUrl.Text := UrlPadrao;
    FUltimaUrlCatalogo := UrlPadrao;
  end;
  AtualizarInfoIAImagem;
end;

procedure Tfrmconfig.btnIAResetUrlClick(Sender: TObject);
var
  UrlPadrao: string;
begin
  if (not Assigned(FcbIAProvedor)) or (not Assigned(FcbIAModelo)) or (not Assigned(FedIAUrl)) then
    Exit;
  UrlPadrao := ObterUrlPadrao(FcbIAProvedor.Text, FcbIAModelo.Text);
  FedIAUrl.Text := UrlPadrao;
  FUltimaUrlCatalogo := UrlPadrao;
end;

procedure Tfrmconfig.chkIAMostrarTokenClick(Sender: TObject);
begin
  if Assigned(FedIAToken) and Assigned(FchkIAMostrarToken) then
  begin
    if FchkIAMostrarToken.Checked then
      FedIAToken.PasswordChar := #0
    else
      FedIAToken.PasswordChar := '*';
  end;
end;

procedure Tfrmconfig.btnIAValidarClick(Sender: TObject);
var
  Img: TAIUnifiedImage;
  Info: TAIImageModelInfo;
  W, H: Integer;
begin
  ParseDimensaoIA(FcbIADimensao.Text, W, H);
  Img := TAIUnifiedImage.Create(nil);
  try
    Img.ProviderKind := TAIImageProviderFactory.KindFromName(FcbIAProvedor.Text);
    if not ProvedorValido(FcbIAProvedor.Text) then
    begin
      ShowMessage('Provedor antigo ou desconhecido. Escolha um provedor disponível.');
      Exit;
    end;
    Img.Model := Trim(FcbIAModelo.Text);
    Img.Endpoint := Trim(FedIAUrl.Text);
    Img.Token := Trim(FedIAToken.Text);
    Img.Quality := Trim(FcbIAQualidade.Text);
    Img.Width := W;
    Img.Height := H;

    if Img.Model = '' then
    begin
      ShowMessage(Tr('Informe ou selecione um modelo de IA de Imagem.'));
      Exit;
    end;

    if (Pos('http://', LowerCase(Img.Endpoint)) <> 1) and
       (Pos('https://', LowerCase(Img.Endpoint)) <> 1) then
    begin
      ShowMessage(Tr('A URL / Endpoint deve começar com http:// ou https://.'));
      Exit;
    end;

    if (Img.ProviderKind in [imgOpenAI,imgGemini,imgStability,imgBlackForestLabs,imgHuggingFace])
       and (Img.Token = '') then
    begin
      ShowMessage(TrFmt('O provedor %s exige Token / Chave API.', [FcbIAProvedor.Text]));
      Exit;
    end;

    ShowMessage(TrFmt('Campos conferidos (%s / %s). Conexão e chave não foram testadas.',
      [AIImageProviderKindName(Img.ProviderKind), Img.Model]));
  finally
    Img.Free;
  end;
end;

procedure Tfrmconfig.FormShow(Sender: TObject);
begin
  if Width < 560 then
    Width := 560;
  if Height < 420 then
    Height := 420;
  GarantirControleIdioma;
  GarantirControlesSerial;
  GarantirAbaIAImagem;
  GarantirAbaModelos;
  // Carrega os valores dos campos a partir do FSetMain
  edDLL.Text     := FSetMain.SQLLITEDLL;
  edDB.Text      := FSetMain.db;
  edPessoa.Text  := FSetMain.EMPRESA;    // Novo: EMPRESA
  edEndereco1.Text := FSetMain.ENDERECO1;  // Novo: ENDERECO1
  edEndereco2.Text := FSetMain.ENDERECO2;  // Novo: ENDERECO2
  AtualizarPortasSeriais(FSetMain.SerialPrinter);
  CarregarConfigIAImagem;
  FcbIdioma.ItemIndex := IndiceIdiomaAtual;
  TraduzirFormulario(Self);
  AtualizarInfoSerial;
  AtualizarInfoIAImagem;
  if AbrirNaIA then PageControl1.ActivePage := FtsIAImagem;
end;

procedure Tfrmconfig.CreateDB(local: String; destino: String);
var
  DirDestino, Origem, NomeArq: string;
begin
  DirDestino := ExtractFilePath(destino);
  if (DirDestino <> '') and (not DirectoryExists(DirDestino)) then
    ForceDirectories(DirDestino);

  if (FSetMain.Idioma <> '') and (FSetMain.Idioma <> 'pt') then
    NomeArq := 'etiqueta_' + FSetMain.Idioma + '.db'
  else
    NomeArq := 'etiqueta.db';

  Origem := IncludeTrailingPathDelimiter(local) + NomeArq;
  if not FileExists(Origem) then
    Origem := IncludeTrailingPathDelimiter(local) + 'etiqueta.db';

  if FileExists(Origem) then
    CopyFile(Origem, destino)
  else if Assigned(fdmBase) then
    fdmBase.EnsureLocalDatabase(destino, FSetMain.Idioma);
end;

procedure Tfrmconfig.DropDB(destino: string);
begin
  if(FileExists(destino)) then
  begin
    DeleteFile(destino);
    showmessage(Tr('Database deleted'));
  end
  else
  begin
    showmessage(Tr('Database not exist!'));
  end;
end;

procedure Tfrmconfig.btSalvarClick(Sender: TObject);
begin


end;

procedure Tfrmconfig.btSaveClick(Sender: TObject);
var
  NovoIdioma: string;
  W, H: Integer;
begin
  NovoIdioma := FSetMain.Idioma;
  if Assigned(FcbIdioma) and (FcbIdioma.ItemIndex >= Low(IDIOMAS_SUPORTADOS)) and
     (FcbIdioma.ItemIndex <= High(IDIOMAS_SUPORTADOS)) then
    NovoIdioma := IDIOMAS_SUPORTADOS[FcbIdioma.ItemIndex].Codigo;

  if NovoIdioma <> FSetMain.Idioma then
  begin
    FSetMain.Idioma := NovoIdioma;
    DefinirIdioma(NovoIdioma);
    if EhBancoPadraoIdioma(edDB.Text) then
      edDB.Text := BancoLocalPadrao(NovoIdioma);
  end;

  if Trim(edDB.Text) = '' then
    edDB.Text := BancoLocalPadrao(FSetMain.Idioma);

  if not FileExists(edDB.text) then
    CreateDB(IncludeTrailingPathDelimiter(ExtractFilePath(application.exename)) + 'db' + PathDelim, edDB.text);

  FSetMain.SQLLITEDLL:= edDLL.Text;
  FSetMain.db         := edDB.Text;
  FSetMain.EMPRESA    := edPessoa.Text;    // Novo: EMPRESA
  FSetMain.ENDERECO1  := edEndereco1.Text; // Novo: ENDERECO1
  FSetMain.ENDERECO2  := edEndereco2.Text; // Novo: ENDERECO2
  if Assigned(FcbSerial) then
    FSetMain.SerialPrinter := Trim(FcbSerial.Text)
  else
    FSetMain.SerialPrinter := Trim(edSerial.Text);

  if Assigned(FcbIAProvedor) then
    FSetMain.IAImageProvider := Trim(FcbIAProvedor.Text);
  if Assigned(FcbIAModelo) then
    FSetMain.IAImageModel := Trim(FcbIAModelo.Text);
  if Assigned(FedIAUrl) then
    FSetMain.IAImageEndpoint := Trim(FedIAUrl.Text);
  if Assigned(FedIAToken) then
    FSetMain.IAImageToken := Trim(FedIAToken.Text);
  if Assigned(FcbIAQualidade) and (Trim(FcbIAQualidade.Text) <> '') then
    FSetMain.IAImageQuality := Trim(FcbIAQualidade.Text);
  if Assigned(FcbIADimensao) then
  begin
    ParseDimensaoIA(FcbIADimensao.Text, W, H);
    FSetMain.IAImageWidth := W;
    FSetMain.IAImageHeight := H;
  end;

  FSetMain.SalvaContexto(false);
  if Assigned(fdmBase) then
    fdmBase.opendb();
  close;
end;

procedure Tfrmconfig.btDeleteClick(Sender: TObject);
begin
  if FileExists(edDB.text) then
  begin
   {$IFDEF WINDOWS}
      DropDB(edDB.text);
   {$ENDIF}
   {$IFDEF LINUX}
      DropDB(edDB.text);
   {$ENDIF}
  end
   else
  begin
    showmessage(Tr('Database not exist!'));
  end;

end;

procedure Tfrmconfig.btDelete1Click(Sender: TObject);
begin
  PrinterSetupDialog1.Execute;
end;

end.

