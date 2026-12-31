unit main;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, Menus, StdCtrls,
  ExtCtrls, ComCtrls, Buttons, setmain, dmbase, registro, config, gondola, import,
  maladireta, etqlab, pix, pixpos58, pulseira, etiquetasmedicas, etfarm,
  etiquetasnovas, etiquetaspimaco, inicio, qrmidia, mercadolivre, notarecibo, calendario,
  certificado, sobre, uIdioma, editormodelos;

const
  versao = '0142';

type

  { TfrmMain }

  TfrmMain = class(TForm)
    Image1: TImage;
    Image2: TImage;
    Image3: TImage;
    Image4: TImage;
    Image5: TImage;
    Image6: TImage;
    Image7: TImage;
    Image8: TImage;
    imgMalaDireta: TImage;
    imgZebra: TImage;
    Label1: TLabel;
    Label10: TLabel;
    Label11: TLabel;
    Label12: TLabel;
    Label13: TLabel;
    Label14: TLabel;
    Label15: TLabel;
    Label16: TLabel;
    Label17: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    lbVersion: TLabel;
    MainMenu1: TMainMenu;
    miDespachoMedico: TMenuItem;
    miExameMedico: TMenuItem;
    miCadFarm: TMenuItem;
    miPulseira: TMenuItem;
    miImport: TMenuItem;
    miconfig: TMenuItem;
    misetup: TMenuItem;
    miexit: TMenuItem;
    PageControl1: TPageControl;
    PageControl2: TPageControl;
    PageControl3: TPageControl;
    PageControl4: TPageControl;
    Panel1: TPanel;
    Panel2: TPanel;
    StatusBar1: TStatusBar;
    TabSheet1: TTabSheet;
    TabSheet10: TTabSheet;
    TabSheet2: TTabSheet;
    TabSheet3: TTabSheet;
    TabSheet4: TTabSheet;
    TabSheet5: TTabSheet;
    TabSheet6: TTabSheet;
    TabSheet7: TTabSheet;
    TabSheet8: TTabSheet;
    TabSheet9: TTabSheet;
    tsPrinter: TTabSheet;
    tbSobre: TTabSheet;
    tbThermal: TTabSheet;
    tbZebra: TTabSheet;
    tsHospitalSupply: TTabSheet;
    LabelPulseira: TLabel;
    LabelPulseiraInfo: TLabel;
    btnPulseiraZebra: TBitBtn;
    btnCadFarm: TBitBtn;
    LabelDespacho: TLabel;
    imgDespachoMedico: TImage;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure Image1Click(Sender: TObject);
    procedure Image2Click(Sender: TObject);
    procedure Image4Click(Sender: TObject);
    procedure imgDespachoMedicoClick(Sender: TObject);
    procedure Image5Click(Sender: TObject);
    procedure Image7Click(Sender: TObject);
    procedure imgMalaDiretaClick(Sender: TObject);
    procedure imgProductsClick(Sender: TObject);
    procedure imgZebraClick(Sender: TObject);
    procedure miexitClick(Sender: TObject);
    procedure miDespachoMedicoClick(Sender: TObject);
    procedure miExameMedicoClick(Sender: TObject);
    procedure miCadFarmClick(Sender: TObject);
    procedure miPulseiraClick(Sender: TObject);
    procedure miImportClick(Sender: TObject);
    procedure misetupClick(Sender: TObject);
  private
    FInicio: TInicio;
    tbThermal40: TTabSheet;
    FpnlIdioma: TPanel;
    FlblIdiomaTopo: TLabel;
    FcbIdiomaTopo: TComboBox;
    FlblBancoTopo: TLabel;
    FlblVersaoTopo: TLabel;
    FMenuIdioma: TMenuItem;
    FMenuEditarModelos: TMenuItem;
    FMenuCadastros: TMenuItem;
    FMenuAjuda: TMenuItem;
    FMenuSobreNos: TMenuItem;
    FAtualizandoIdioma: Boolean;
    procedure AbrirModeloInicio(Sender: TObject);
    procedure AlternarInicio(Sender: TObject);
    procedure ConfigurarMenuEAbasPorImpressora;
    procedure AbrirSetorialTag(Sender: TObject);
    procedure AbrirPimacoTag(Sender: TObject);
    procedure SelecionarAbaImpressoraClick(Sender: TObject);
    procedure ConfigurarMenuCadastros;
    procedure AbrirGerenciadorTabelasClick(Sender: TObject);
    procedure AbrirCadastroTag(Sender: TObject);
    procedure ConstruirBarraIdiomaTopo;
    procedure IdiomaTopoChange(Sender: TObject);
    procedure MenuIdiomaClick(Sender: TObject);
    procedure MenuEditarModelosClick(Sender: TObject);
    procedure MenuSobreNosClick(Sender: TObject);
    procedure AtualizarCaptionsMenuCadastros;
  public
    aplicacao : string;
    procedure AplicarIdioma(const ACodigo: string; TrocarBanco: Boolean = True);
    procedure Config(IA: Boolean = False);
    procedure ConfigurarIA(Sender: TObject);
    procedure PesquisaMalaDireta();
    procedure PesquisaEtqLaboratorio();
    procedure PIXBRAZIL();
    procedure AbrirEtiquetaSetorial(AModo: TModoImpressoraEtiqueta; AModelo: TModeloEtiquetaSetorial);
    procedure AbrirEtiquetaPimaco(AFinalidade: TFinalidadePimaco; AModelo: TModeloPimaco = pmA4255);
  end;

var
  frmMain: TfrmMain;

implementation

{$R *.lfm}

uses
  tabelafinalidade, crudfinalidade;

{ TfrmMain }

procedure TfrmMain.AbrirEtiquetaSetorial(AModo: TModoImpressoraEtiqueta;
  AModelo: TModeloEtiquetaSetorial);
var
  Janela: TfrmEtiquetasSetoriais;
begin
  Janela := TfrmEtiquetasSetoriais.CreateSetorial(Self, AModo, AModelo);
  try
    Janela.ShowModal;
  finally
    Janela.Free;
  end;
end;

procedure TfrmMain.AbrirEtiquetaPimaco(AFinalidade: TFinalidadePimaco;
  AModelo: TModeloPimaco);
var
  Janela: TfrmEtiquetasPimaco;
begin
  Janela := TfrmEtiquetasPimaco.CreateComFinalidade(Self, AFinalidade, AModelo);
  try
    Janela.ShowModal;
  finally
    Janela.Free;
  end;
end;

procedure TfrmMain.AbrirSetorialTag(Sender: TObject);
var
  Cod, ModoInt, ModeloInt: Integer;
begin
  Cod := TComponent(Sender).Tag;
  ModoInt := Cod div 100;
  ModeloInt := Cod mod 100;
  AbrirEtiquetaSetorial(TModoImpressoraEtiqueta(ModoInt), TModeloEtiquetaSetorial(ModeloInt));
end;

procedure TfrmMain.AbrirPimacoTag(Sender: TObject);
var
  Cod, FinInt, ModInt: Integer;
begin
  Cod := TComponent(Sender).Tag;
  FinInt := Cod div 100;
  ModInt := Cod mod 100;
  AbrirEtiquetaPimaco(TFinalidadePimaco(FinInt), TModeloPimaco(ModInt));
end;

procedure TfrmMain.SelecionarAbaImpressoraClick(Sender: TObject);
begin
  if Assigned(FInicio) then
  begin
    FInicio.SelecionarImpressora(TComponent(Sender).Tag - 1);
    FInicio.Visible := True;
    Panel1.Visible := False;
    Panel2.Visible := False;
    Exit;
  end;
  case TComponent(Sender).Tag of
    1: PageControl1.ActivePage := tbZebra;
    2: PageControl1.ActivePage := tbThermal;
    3: if Assigned(tbThermal40) then PageControl1.ActivePage := tbThermal40;
    4: PageControl1.ActivePage := tsPrinter;
  end;
end;

procedure TfrmMain.ConfigurarMenuCadastros;
var
  MenuCadastros, MenuGrupo, Item: TMenuItem;
  Tabelas: TTabelasFinalidade;
  G, I: Integer;

  function NovoItem(Pai: TMenuItem; const Titulo: string; Evento: TNotifyEvent): TMenuItem;
  begin
    Result := TMenuItem.Create(Self);
    Result.Caption := Titulo;
    Result.OnClick := Evento;
    Pai.Add(Result);
  end;

begin
  { Menu Cadastros: ponto único para gerenciar as tabelas de apoio das etiquetas }
  MenuCadastros := TMenuItem.Create(Self);
  MenuCadastros.Caption := 'Cadastros';
  FMenuCadastros := MenuCadastros;

  Item := NovoItem(MenuCadastros, 'Gerenciar todas as tabelas...', @AbrirGerenciadorTabelasClick);
  Item.Tag := -1;
  Item.ShortCut := Menus.ShortCut(Ord('T'), [ssCtrl]);
  Item := NovoItem(MenuCadastros, '-', nil);
  Item.Tag := -2;

  Tabelas := ListarTodasTabelasFinalidade;
  for G := Low(GRUPOS_TABELA_FINALIDADE) to High(GRUPOS_TABELA_FINALIDADE) do
  begin
    MenuGrupo := nil;
    for I := 0 to High(Tabelas) do
    begin
      if GrupoTabelaFinalidade(Tabelas[I]) <> GRUPOS_TABELA_FINALIDADE[G] then
        Continue;
      if MenuGrupo = nil then
      begin
        MenuGrupo := NovoItem(MenuCadastros, GRUPOS_TABELA_FINALIDADE[G], nil);
        MenuGrupo.Tag := -100 - G;
      end;
      Item := NovoItem(MenuGrupo, Tabelas[I].Titulo + '...', @AbrirCadastroTag);
      Item.Tag := I;
    end;
  end;

  Item := NovoItem(MenuCadastros, '-', nil);
  Item.Tag := -2;
  Item := NovoItem(MenuCadastros, 'Importar / Exportar CSV...', @AbrirGerenciadorTabelasClick);
  Item.Tag := -3;

  { Fica logo depois de "Impressoras" e antes de "Ferramentas" }
  MainMenu1.Items.Insert(2, MenuCadastros);
end;

procedure TfrmMain.AbrirGerenciadorTabelasClick(Sender: TObject);
begin
  AbrirGerenciadorTabelas(Self);
end;

procedure TfrmMain.AbrirCadastroTag(Sender: TObject);
var
  Tabelas: TTabelasFinalidade;
  Idx: Integer;
begin
  Tabelas := ListarTodasTabelasFinalidade;
  Idx := TComponent(Sender).Tag;
  if (Idx >= 0) and (Idx <= High(Tabelas)) then
    AbrirGerenciarRegistros(Self, Tabelas[Idx].Chave);
end;

procedure TfrmMain.AbrirModeloInicio(Sender: TObject);
var
  Codigo: Integer;
  QR: TfrmQRMidia;
  ML: TfrmMercadoLivre;
begin
  Codigo := TComponent(Sender).Tag;
  case Codigo of
    1000:
      begin
        QR := TfrmQRMidia.CreateParaImpressora(Self, FInicio.TipoImpressora);
        try QR.ShowModal; finally QR.Free; end;
      end;
    1006: AbrirPix58(Self);
    1007: PIXBRAZIL();
    1001: miPulseiraClick(Sender);
    1002:
      begin
        ML := TfrmMercadoLivre.CreateParaImpressora(Self, FInicio.TipoImpressora);
        try ML.ShowModal; finally ML.Free; end;
      end;
    1003:
      begin
        TfrmNotaRecibo.Create(Application).Show;
      end;
    1004:
      begin
        TfrmCalendario.Create(Application).Show;
      end;
    1005:
      begin
        if FInicio.TipoImpressora <> 3 then
          raise Exception.Create('Selecione a impressora de folhas A4 para certificados.');
        TfrmCertificado.Create(Application).Show;
      end;
  else
    if FInicio.TipoImpressora = 3 then
      AbrirEtiquetaPimaco(TFinalidadePimaco(Codigo div 100), TModeloPimaco(Codigo mod 100))
    else
      AbrirEtiquetaSetorial(TModoImpressoraEtiqueta(FInicio.TipoImpressora), TModeloEtiquetaSetorial(Codigo));
  end;
end;

procedure TfrmMain.AlternarInicio(Sender: TObject);
begin
  FInicio.Visible := not FInicio.Visible;
  Panel1.Visible := not FInicio.Visible;
  Panel2.Visible := not FInicio.Visible;
end;

procedure TfrmMain.ConfigurarMenuEAbasPorImpressora;
  function AddItemSetorial(Pai: TMenuItem; const Titulo: string;
    AModo: TModoImpressoraEtiqueta; AModelo: TModeloEtiquetaSetorial): TMenuItem;
  begin
    Result := TMenuItem.Create(Self);
    Result.Caption := Titulo;
    Result.Tag := Ord(AModo) * 100 + Ord(AModelo);
    Result.OnClick := @AbrirSetorialTag;
    Pai.Add(Result);
  end;

  function AddItemPimaco(Pai: TMenuItem; const Titulo: string;
    AFinalidade: TFinalidadePimaco; AModelo: TModeloPimaco): TMenuItem;
  begin
    Result := TMenuItem.Create(Self);
    Result.Caption := Titulo;
    Result.Tag := Ord(AFinalidade) * 100 + Ord(AModelo);
    Result.OnClick := @AbrirPimacoTag;
    Pai.Add(Result);
  end;

  procedure CriarBotaoSetorial(ParentCtrl: TWinControl; const Titulo: string;
    X, Y, W, H: Integer; AModo: TModoImpressoraEtiqueta; AModelo: TModeloEtiquetaSetorial);
  var
    B: TBitBtn;
  begin
    B := TBitBtn.Create(Self);
    B.Parent := ParentCtrl;
    B.Caption := Titulo;
    B.SetBounds(X, Y, W, H);
    B.Tag := Ord(AModo) * 100 + Ord(AModelo);
    B.OnClick := @AbrirSetorialTag;
  end;

  procedure CriarBotaoPimaco(ParentCtrl: TWinControl; const Titulo: string;
    X, Y, W, H: Integer; AFinalidade: TFinalidadePimaco; AModelo: TModeloPimaco);
  var
    B: TBitBtn;
  begin
    B := TBitBtn.Create(Self);
    B.Parent := ParentCtrl;
    B.Caption := Titulo;
    B.SetBounds(X, Y, W, H);
    B.Tag := Ord(AFinalidade) * 100 + Ord(AModelo);
    B.OnClick := @AbrirPimacoTag;
  end;

  procedure PopularMenuImpressora(MenuImp: TMenuItem; AModo: TModoImpressoraEtiqueta);
  begin
    if ModeloCompativelComImpressora(AModo, msSupGondolaKg) then
      AddItemSetorial(MenuImp, 'Supermercado: Gôndola Preço + Kg/Litro', AModo, msSupGondolaKg);
    if ModeloCompativelComImpressora(AModo, msSupBalancaPadaria) then
      AddItemSetorial(MenuImp, 'Supermercado: Balança Padaria/Açougue (EAN-13)', AModo, msSupBalancaPadaria);
    if ModeloCompativelComImpressora(AModo, msSupValidadeANVISA) then
      AddItemSetorial(MenuImp, 'Supermercado/Saúde: Validade ANVISA RDC 216', AModo, msSupValidadeANVISA);
    if ModeloCompativelComImpressora(AModo, msLabTuboColeta) then
      AddItemSetorial(MenuImp, 'Laboratório: Tubo de Coleta / Vacutainer', AModo, msLabTuboColeta);
    if ModeloCompativelComImpressora(AModo, msLabLaminaBiopsia) then
      AddItemSetorial(MenuImp, 'Laboratório: Lâmina de Biópsia / Citologia', AModo, msLabLaminaBiopsia);
    if ModeloCompativelComImpressora(AModo, msLabBolsaSangue) then
      AddItemSetorial(MenuImp, 'Laboratório: Bolsa de Sangue / Hemoterapia', AModo, msLabBolsaSangue);
    if ModeloCompativelComImpressora(AModo, msLabTransporteBio) then
      AddItemSetorial(MenuImp, 'Laboratório: Transporte Biológico UN 3373', AModo, msLabTransporteBio);
    if ModeloCompativelComImpressora(AModo, msMedAvulsoPosologia) then
      AddItemSetorial(MenuImp, 'Farmácia: Medicamento Avulso / Posologia', AModo, msMedAvulsoPosologia);
    if ModeloCompativelComImpressora(AModo, msMedFracionamento) then
      AddItemSetorial(MenuImp, 'Farmácia Hospitalar: Dose Unitária / Fracionamento', AModo, msMedFracionamento);
    if ModeloCompativelComImpressora(AModo, msMedSoroInfusao) then
      AddItemSetorial(MenuImp, 'Hospitalar: Rótulo de Soro / Infusão EV', AModo, msMedSoroInfusao);
    if ModeloCompativelComImpressora(AModo, msEnvioDespachoVolumes) then
      AddItemSetorial(MenuImp, 'Logística: Envio e Despacho de Produtos (Volumes)', AModo, msEnvioDespachoVolumes);
    if ModeloCompativelComImpressora(AModo, msEnvioML150x100) then
      AddItemSetorial(MenuImp, 'Logística: Etiqueta Tipo ML (150 x 100 mm)', AModo, msEnvioML150x100);
    if ModeloCompativelComImpressora(AModo, msRibbonPatrimonio) then
      AddItemSetorial(MenuImp, 'Ribbon / Zebra: Patrimônio e Ativo Fixo (50 x 25 mm)', AModo, msRibbonPatrimonio);
    if ModeloCompativelComImpressora(AModo, msPadraoSMS) then
      AddItemSetorial(MenuImp, 'Zebra / Rolo: Etiqueta Padrão SMS (50 x 30 mm · 3 mm entre etiquetas)', AModo, msPadraoSMS);
    if ModeloCompativelComImpressora(AModo, msTerm80ComandaPedido) then
      AddItemSetorial(MenuImp, 'Térmica 80 col: Comanda / Pedido de Cozinha e Balcão', AModo, msTerm80ComandaPedido);
    if ModeloCompativelComImpressora(AModo, msTerm80SenhaAtendimento) then
      AddItemSetorial(MenuImp, 'Térmica 80 col: Senha / Ficha de Atendimento', AModo, msTerm80SenhaAtendimento);
    if ModeloCompativelComImpressora(AModo, msTerm55SacolaDelivery) then
      AddItemSetorial(MenuImp, 'Térmica 55/58 mm: Sacola / Delivery Compacta', AModo, msTerm55SacolaDelivery);
    if ModeloCompativelComImpressora(AModo, msTerm55PrecoCorredor) then
      AddItemSetorial(MenuImp, 'Térmica 55/58 mm: Preço Rápido de Corredor', AModo, msTerm55PrecoCorredor);
    if ModeloCompativelComImpressora(AModo, msTerm55ComandaCompacta) then
      AddItemSetorial(MenuImp, 'Térmica 55/58 mm: Comanda Resumida Portátil', AModo, msTerm55ComandaCompacta);
    if ModeloCompativelComImpressora(AModo, msTerm55SenhaPortatil) then
      AddItemSetorial(MenuImp, 'Térmica 55/58 mm: Senha / Ticket Portátil', AModo, msTerm55SenhaPortatil);
    if ModeloCompativelComImpressora(AModo, msCrachaVisitanteHosp) then
      AddItemSetorial(MenuImp, 'Crachá: Visitante / Acompanhante Hospitalar', AModo, msCrachaVisitanteHosp);
    if ModeloCompativelComImpressora(AModo, msCrachaFuncionario) then
      AddItemSetorial(MenuImp, 'Crachá: Funcionário / Operador c/ Foto IA', AModo, msCrachaFuncionario);
  end;

var
  miZebraMenu, miTerm80Menu, miTerm40Menu, miLaserPimacoMenu: TMenuItem;
  pnlAtalhosImp: TGroupBox;
  BImp: TBitBtn;
  LInfo40: TLabel;
begin
  Caption := 'Etiquetas Maurinsoft — Supermercados, Varejo, Hospitais e Laboratórios (v' + versao + ')';

  // Renomeia as abas principais por tipo de impressora
  tbSobre.Caption := 'Sobre';
  tbZebra.Caption := '1. Zebra / Ribbon';
  tbThermal.Caption := '2. Térmica 80 Col (80mm)';
  tsPrinter.Caption := '4. Convencional (Papel A4)';

  // Cria a 3ª aba de impressora: Térmica 55/58 mm (40-55 Colunas)
  tbThermal40 := TTabSheet.Create(PageControl1);
  tbThermal40.PageControl := PageControl1;
  tbThermal40.Caption := '3. Térmica 55/58 mm';

  LInfo40 := TLabel.Create(Self);
  LInfo40.Parent := tbThermal40;
  LInfo40.Font.Style := [fsBold];
  LInfo40.SetBounds(16, 14, 520, 20);
  LInfo40.Caption := 'Impressora Térmica 55 / 58 mm (40–55 Colunas / Portátil)';

  CriarBotaoSetorial(tbThermal40, 'Supermercado: Preço Rápido / Gôndola 58mm', 16, 44, 245, 36, miTermica40Col, msSupGondolaKg);
  CriarBotaoSetorial(tbThermal40, 'Supermercado: Padaria/Açougue EAN-13 58mm', 275, 44, 245, 36, miTermica40Col, msSupBalancaPadaria);
  CriarBotaoSetorial(tbThermal40, 'Validade ANVISA RDC 216 (40 Colunas)', 16, 88, 245, 36, miTermica40Col, msSupValidadeANVISA);
  CriarBotaoSetorial(tbThermal40, 'Farmácia: Medicamento Avulso / Posologia', 275, 88, 245, 36, miTermica40Col, msMedAvulsoPosologia);
  CriarBotaoSetorial(tbThermal40, 'Hospital: Dose Unitária / Beira-Leito', 16, 132, 245, 36, miTermica40Col, msMedFracionamento);
  CriarBotaoSetorial(tbThermal40, 'Hospital: Rótulo de Soro / Infusão 58mm', 275, 132, 245, 36, miTermica40Col, msMedSoroInfusao);
  CriarBotaoSetorial(tbThermal40, 'Laboratório: Amostra / Coleta Portátil', 16, 176, 245, 36, miTermica40Col, msLabTuboColeta);
  CriarBotaoSetorial(tbThermal40, 'Logística: Etiqueta Sacola / Despacho 58mm', 275, 176, 245, 36, miTermica40Col, msEnvioDespachoVolumes);
  CriarBotaoSetorial(tbThermal40, 'Portaria: Crachá Visitante / Acompanhante', 16, 220, 245, 36, miTermica40Col, msCrachaVisitanteHosp);
  CriarBotaoSetorial(tbThermal40, 'Crachá Funcionário / Operador 58mm', 275, 220, 245, 36, miTermica40Col, msCrachaFuncionario);
  CriarBotaoSetorial(tbThermal40, 'Delivery / Sacola Compacta 55mm', 16, 264, 245, 36, miTermica40Col, msTerm55SacolaDelivery);
  CriarBotaoSetorial(tbThermal40, 'Preço Rápido de Corredor 55mm', 275, 264, 245, 36, miTermica40Col, msTerm55PrecoCorredor);

  // Adiciona os novos botões nas sub-abas de 1. Zebra (tbZebra)
  TabSheet7.Caption := 'Supermercado / Varejo';
  TabSheet8.Caption := 'Laboratório';
  tsHospitalSupply.Caption := 'Hospital & Farmácia';
  TabSheet9.Caption := 'Despacho & Crachás';

  CriarBotaoSetorial(TabSheet7, 'Gôndola Preço + Kg/Litro (100x35)', 250, 24, 260, 36, miZebraRolo, msSupGondolaKg);
  CriarBotaoSetorial(TabSheet7, 'Balança Padaria/Açougue EAN-13 (60x40)', 250, 68, 260, 36, miZebraRolo, msSupBalancaPadaria);
  CriarBotaoSetorial(TabSheet7, 'Validade ANVISA RDC 216 (50x30)', 250, 112, 260, 36, miZebraRolo, msSupValidadeANVISA);

  CriarBotaoSetorial(TabSheet8, 'Tubo de Coleta / Vacutainer', 250, 200, 260, 34, miZebraRolo, msLabTuboColeta);
  CriarBotaoSetorial(TabSheet8, 'Lâmina Biópsia / Patologia (25x15)', 250, 240, 260, 34, miZebraRolo, msLabLaminaBiopsia);
  CriarBotaoSetorial(TabSheet8, 'Bolsa de Sangue / Hemoterapia (100x70)', 250, 280, 260, 34, miZebraRolo, msLabBolsaSangue);
  CriarBotaoSetorial(TabSheet8, 'Transporte Biológico UN 3373 (100x100)', 250, 320, 260, 34, miZebraRolo, msLabTransporteBio);

  CriarBotaoSetorial(tsHospitalSupply, 'Medicamento Avulso / Posologia (60x40)', 20, 140, 245, 36, miZebraRolo, msMedAvulsoPosologia);
  CriarBotaoSetorial(tsHospitalSupply, 'Dose Unitária / Fracionamento (40x30)', 275, 140, 245, 36, miZebraRolo, msMedFracionamento);
  CriarBotaoSetorial(tsHospitalSupply, 'Rótulo de Soro / Infusão EV (80x50)', 20, 184, 245, 36, miZebraRolo, msMedSoroInfusao);
  CriarBotaoSetorial(tsHospitalSupply, 'Crachá Visitante / Acompanhante (80x50)', 275, 184, 245, 36, miZebraRolo, msCrachaVisitanteHosp);

  CriarBotaoSetorial(TabSheet9, 'Despacho Produtos Multi-Volumes (100x150)', 250, 24, 265, 36, miZebraRolo, msEnvioDespachoVolumes);
  CriarBotaoSetorial(TabSheet9, 'Crachá Visitante / Acompanhante (80x50)', 250, 68, 265, 36, miZebraRolo, msCrachaVisitanteHosp);
  CriarBotaoSetorial(TabSheet9, 'Crachá Funcionário c/ Foto IA (54x86)', 250, 112, 265, 36, miZebraRolo, msCrachaFuncionario);
  CriarBotaoSetorial(TabSheet9, 'Etiqueta Tipo ML (150 x 100 mm)', 250, 156, 265, 36, miZebraRolo, msEnvioML150x100);
  CriarBotaoSetorial(TabSheet9, 'Patrimônio / Ativo Fixo Ribbon (50x25)', 250, 200, 265, 36, miZebraRolo, msRibbonPatrimonio);
  CriarBotaoSetorial(TabSheet9, 'Etiqueta Padrão SMS (50x30 · 3mm)', 250, 244, 265, 36, miZebraRolo, msPadraoSMS);

  // Adiciona os novos botões nas sub-abas de 2. Térmica 80 Colunas (tbThermal)
  TabSheet5.Caption := 'Supermercado 80 Col';
  TabSheet4.Caption := 'Saúde & Lab 80 Col';
  TabSheet6.Caption := 'Despacho & Crachás 80 Col';

  CriarBotaoSetorial(TabSheet5, 'Gôndola / Promoção 80 Colunas', 20, 24, 245, 36, miTermica80Col, msSupGondolaKg);
  CriarBotaoSetorial(TabSheet5, 'Comanda / Balança Padaria EAN-13', 275, 24, 245, 36, miTermica80Col, msSupBalancaPadaria);
  CriarBotaoSetorial(TabSheet5, 'Validade ANVISA RDC 216 (80mm)', 20, 68, 245, 36, miTermica80Col, msSupValidadeANVISA);
  CriarBotaoSetorial(TabSheet5, 'Comanda / Pedido Cozinha 80mm', 275, 68, 245, 36, miTermica80Col, msTerm80ComandaPedido);

  CriarBotaoSetorial(TabSheet4, 'Medicamento Avulso / Posologia 80mm', 248, 86, 260, 34, miTermica80Col, msMedAvulsoPosologia);
  CriarBotaoSetorial(TabSheet4, 'Dose Unitária / Fracionamento 80mm', 248, 126, 260, 34, miTermica80Col, msMedFracionamento);
  CriarBotaoSetorial(TabSheet4, 'Rótulo de Soro / Infusão EV 80mm', 248, 166, 260, 34, miTermica80Col, msMedSoroInfusao);
  CriarBotaoSetorial(TabSheet4, 'Tubo / Comprovante Exame Lab 80mm', 248, 206, 260, 34, miTermica80Col, msLabTuboColeta);

  CriarBotaoSetorial(TabSheet6, 'Despacho / Expedição 80 Colunas', 20, 24, 245, 36, miTermica80Col, msEnvioDespachoVolumes);
  CriarBotaoSetorial(TabSheet6, 'Crachá Visitante / Acompanhante 80mm', 20, 68, 245, 36, miTermica80Col, msCrachaVisitanteHosp);
  CriarBotaoSetorial(TabSheet6, 'Crachá Funcionário / Operador 80mm', 275, 68, 245, 36, miTermica80Col, msCrachaFuncionario);
  CriarBotaoSetorial(TabSheet6, 'Resumo de envio ML em bobina 80 mm', 20, 112, 245, 36, miTermica80Col, msEnvioML150x100);
  CriarBotaoSetorial(TabSheet6, 'Senha / Ficha de Atendimento 80mm', 275, 112, 245, 36, miTermica80Col, msTerm80SenhaAtendimento);

  // Adiciona os novos botões nas sub-abas de 4. Laser / Jato de Tinta - Pimaco (tsPrinter)
  TabSheet1.Caption := 'Supermercado (Pimaco/A4)';
  TabSheet10.Caption := 'Saúde & Lab (Pimaco)';
  TabSheet3.Caption := 'Despacho (Pimaco)';
  TabSheet2.Caption := 'Crachás (Pimaco)';

  Image6.Cursor := crHandPoint;
  Image6.OnClick := @AbrirPimacoTag;
  Image6.Tag := Ord(fpSupermercado) * 100 + Ord(pmCartazA4);

  CriarBotaoPimaco(TabSheet1, 'Pimaco A4255 (27/folha) - Gôndola/Preço', 210, 40, 300, 36, fpSupermercado, pmA4255);
  CriarBotaoPimaco(TabSheet1, 'Pimaco A4251 (65/folha) - Código Barras EAN', 210, 84, 300, 36, fpSupermercado, pmA4251);
  CriarBotaoPimaco(TabSheet1, 'Pimaco Carta 6180 (30/folha) - Preços', 210, 128, 300, 36, fpSupermercado, pmCarta6180);
  CriarBotaoPimaco(TabSheet1, 'Pimaco A4255 - Validade ANVISA RDC 216', 210, 172, 300, 36, fpValidadeANVISA, pmA4255);
  CriarBotaoPimaco(TabSheet1, 'Cartaz de Oferta Supermercado A4 Inteiro', 210, 216, 300, 36, fpSupermercado, pmCartazA4);

  CriarBotaoPimaco(TabSheet10, 'Pimaco A4248 (96/folha) - Lâminas / Micro-tubos', 20, 24, 480, 36, fpLaboratorio, pmA4248);
  CriarBotaoPimaco(TabSheet10, 'Pimaco A4251 (65/folha) - Tubos de Coleta Lab', 20, 68, 480, 36, fpLaboratorio, pmA4251);
  CriarBotaoPimaco(TabSheet10, 'Pimaco A4260 (21/folha) - Medicamento Avulso / Posologia', 20, 112, 480, 36, fpMedicamento, pmA4260);
  CriarBotaoPimaco(TabSheet10, 'Pimaco A4262 (14/folha) - Rótulo Soro / Farmácia Hospitalar', 20, 156, 480, 36, fpMedicamento, pmA4262);

  CriarBotaoPimaco(TabSheet3, 'Pimaco A4268 (4/folha) - Despacho e Envio de Produtos', 180, 24, 330, 38, fpDespacho, pmA4268);
  CriarBotaoPimaco(TabSheet3, 'Pimaco A4260 (21/folha) - Mala Direta / Endereçamento', 180, 72, 330, 38, fpDespacho, pmA4260);
  CriarBotaoPimaco(TabSheet3, 'Pimaco Carta 6182 (14/folha) - Expedição / Envelopes', 180, 120, 330, 38, fpDespacho, pmCarta6182);
  CriarBotaoPimaco(TabSheet3, 'Folha A4 - Etiqueta Tipo ML (2/folha · 150x100mm)', 180, 168, 330, 38, fpDespacho, pmA4ML150x100);
  CriarBotaoPimaco(TabSheet3, 'Folha A4 Inteira - Aviso / Identificação de Setor', 180, 216, 330, 38, fpAvisoA4, pmCartazA4);

  CriarBotaoPimaco(TabSheet2, 'Pimaco A4263 (10/folha) - Crachá Visitante / Acompanhante', 20, 24, 480, 40, fpCracha, pmA4263);
  CriarBotaoPimaco(TabSheet2, 'Pimaco A4263 (10/folha) - Crachá Funcionário c/ Foto IA', 20, 74, 480, 40, fpCracha, pmA4263);

  // Painel rápido no topo de Panel1 para alternar entre as 4 impressoras
  pnlAtalhosImp := TGroupBox.Create(Self);
  pnlAtalhosImp.Parent := Panel1;
  pnlAtalhosImp.Caption := 'Selecionar Tipo de Impressora';
  pnlAtalhosImp.SetBounds(8, 412, 290, 115);

  BImp := TBitBtn.Create(Self);
  BImp.Parent := pnlAtalhosImp;
  BImp.Caption := '1. Zebra (Rolo)';
  BImp.Tag := 1;
  BImp.SetBounds(8, 6, 132, 38);
  BImp.OnClick := @SelecionarAbaImpressoraClick;

  BImp := TBitBtn.Create(Self);
  BImp.Parent := pnlAtalhosImp;
  BImp.Caption := '2. Térmica 80 Col';
  BImp.Tag := 2;
  BImp.SetBounds(148, 6, 132, 38);
  BImp.OnClick := @SelecionarAbaImpressoraClick;

  BImp := TBitBtn.Create(Self);
  BImp.Parent := pnlAtalhosImp;
  BImp.Caption := '3. Maquininha 40c';
  BImp.Tag := 3;
  BImp.SetBounds(8, 50, 132, 38);
  BImp.OnClick := @SelecionarAbaImpressoraClick;

  BImp := TBitBtn.Create(Self);
  BImp.Parent := pnlAtalhosImp;
  BImp.Caption := '4. Laser / Pimaco';
  BImp.Tag := 4;
  BImp.SetBounds(148, 50, 132, 38);
  BImp.OnClick := @SelecionarAbaImpressoraClick;

  // Menus no topo separados pelas 4 impressoras
  miZebraMenu := TMenuItem.Create(Self);
  miZebraMenu.Caption := '1. Zebra / Ribbon (Rolo)';
  PopularMenuImpressora(miZebraMenu, miZebraRolo);
  MainMenu1.Items.Insert(1, miZebraMenu);

  miTerm80Menu := TMenuItem.Create(Self);
  miTerm80Menu.Caption := '2. Térmica 80 Colunas (PDV)';
  PopularMenuImpressora(miTerm80Menu, miTermica80Col);
  MainMenu1.Items.Insert(2, miTerm80Menu);

  miTerm40Menu := TMenuItem.Create(Self);
  miTerm40Menu.Caption := '3. Térmica 55 / 58 mm (40–55 Col)';
  PopularMenuImpressora(miTerm40Menu, miTermica40Col);
  MainMenu1.Items.Insert(3, miTerm40Menu);

  miLaserPimacoMenu := TMenuItem.Create(Self);
  miLaserPimacoMenu.Caption := '4. Convencional (Exclusivo Papel A4 / Carta)';
  AddItemPimaco(miLaserPimacoMenu, 'Folha A4 — Etiqueta Tipo ML (2/folha · 150 x 100 mm)', fpDespacho, pmA4ML150x100);
  AddItemPimaco(miLaserPimacoMenu, 'Folha A4 — Aviso / Identificação de Caixa e Setor', fpAvisoA4, pmCartazA4);
  AddItemPimaco(miLaserPimacoMenu, 'Pimaco A4255 (27/folha) — Supermercado / Gôndola', fpSupermercado, pmA4255);
  AddItemPimaco(miLaserPimacoMenu, 'Pimaco A4251 (65/folha) — Preço / Código EAN-13', fpSupermercado, pmA4251);
  AddItemPimaco(miLaserPimacoMenu, 'Pimaco A4255 (27/folha) — Validade ANVISA RDC 216', fpValidadeANVISA, pmA4255);
  AddItemPimaco(miLaserPimacoMenu, 'Cartaz de Oferta Supermercado A4 (Folha Inteira)', fpSupermercado, pmCartazA4);
  AddItemPimaco(miLaserPimacoMenu, 'Pimaco A4248 (96/folha) — Lâminas / Micro-tubos Lab', fpLaboratorio, pmA4248);
  AddItemPimaco(miLaserPimacoMenu, 'Pimaco A4251 (65/folha) — Tubos de Coleta Laboratorial', fpLaboratorio, pmA4251);
  AddItemPimaco(miLaserPimacoMenu, 'Pimaco A4260 (21/folha) — Medicamento Avulso / Posologia', fpMedicamento, pmA4260);
  AddItemPimaco(miLaserPimacoMenu, 'Pimaco A4262 (14/folha) — Rótulo de Soro / Infusão', fpMedicamento, pmA4262);
  AddItemPimaco(miLaserPimacoMenu, 'Pimaco A4268 (4/folha) — Envio e Despacho de Produtos', fpDespacho, pmA4268);
  AddItemPimaco(miLaserPimacoMenu, 'Pimaco A4263 (10/folha) — Crachá Visitante / Funcionário c/ Foto', fpCracha, pmA4263);
  AddItemPimaco(miLaserPimacoMenu, 'Pimaco Carta 6180 (30/folha) — Uso Geral 3 Colunas', fpSupermercado, pmCarta6180);
  MainMenu1.Items.Insert(4, miLaserPimacoMenu);
end;

procedure TfrmMain.miDespachoMedicoClick(Sender: TObject);
var Janela: TfrmEtiquetasMedicas;
begin
  Janela := TfrmEtiquetasMedicas.CreateModelo(Self, emDespacho);
  try Janela.ShowModal; finally Janela.Free; end;
end;

procedure TfrmMain.miExameMedicoClick(Sender: TObject);
var Janela: TfrmEtiquetasMedicas;
begin
  Janela := TfrmEtiquetasMedicas.CreateModelo(Self, emExame);
  try Janela.ShowModal; finally Janela.Free; end;
end;

procedure TfrmMain.miCadFarmClick(Sender: TObject);
var Janela: Tfrmetfarm;
begin
  Janela := Tfrmetfarm.Create(Self);
  try Janela.ShowModal; finally Janela.Free; end;
end;

procedure TfrmMain.miPulseiraClick(Sender: TObject);
var Janela: TfrmPulseira;
begin
  Janela := TfrmPulseira.Create(Self);
  try Janela.ShowModal; finally Janela.Free; end;
end;

procedure TfrmMain.FormCreate(Sender: TObject);
var
  MenuLayout, MenuImpressoras, MenuFerramentas, Item, Atalho: TMenuItem;
  I: Integer;
begin
  aplicacao := Application.ExeName;
  FSetMain := TSetMain.create();
  fdmBase := TdmBase.create(self);
  fdmBase.opendb();
  StatusBar1.Panels[0].Text:= FSetMain.db;
  StatusBar1.Panels[1].Text:= FSetMain.SQLLITEDLL;
  PageControl1.ActivePage := tbZebra;

  left := FSetMain.posx;
  top := FSetMain.posy;
  frmRegistrar := TfrmRegistrar.Create(self);
  frmRegistrar.Identifica();
  lbVersion.Caption:= versao;

  // Garantir eventos e interatividade na aba Zebra > Laboratory Supply
  Image4.Enabled := True;
  Image4.Cursor := crHandPoint;
  Image4.OnClick := @Image4Click;
  Image4.BringToFront;
  Label14.Cursor := crHandPoint;
  Label14.OnClick := @Image4Click;

  if Assigned(imgDespachoMedico) then
  begin
    imgDespachoMedico.Enabled := True;
    imgDespachoMedico.Cursor := crHandPoint;
    imgDespachoMedico.OnClick := @imgDespachoMedicoClick;
    imgDespachoMedico.BringToFront;
  end;
  if Assigned(LabelDespacho) then
  begin
    LabelDespacho.Cursor := crHandPoint;
    LabelDespacho.OnClick := @imgDespachoMedicoClick;
  end;

  ConfigurarMenuEAbasPorImpressora;
  MenuImpressoras := TMenuItem.Create(Self);
  MenuImpressoras.Caption := 'Impressoras';
  for I := 1 to 4 do
  begin
    Item := MainMenu1.Items[1];
    MainMenu1.Items.Remove(Item);
    MenuImpressoras.Add(Item);
    Atalho := TMenuItem.Create(Self);
    Atalho.Caption := 'Ver modelos no início';
    Atalho.Tag := I;
    Atalho.OnClick := @SelecionarAbaImpressoraClick;
    Item.Insert(0, Atalho);
  end;
  MainMenu1.Items.Insert(1, MenuImpressoras);
  MenuFerramentas := TMenuItem.Create(Self);
  MenuFerramentas.Caption := 'Ferramentas';
  Item := TMenuItem.Create(Self);
  Item.Caption := 'Configurar IA...';
  Item.OnClick := @ConfigurarIA;
  MenuFerramentas.Add(Item);
  MainMenu1.Items.Remove(miCadFarm);
  MenuFerramentas.Add(miCadFarm);
  MainMenu1.Items.Remove(miPulseira);
  MenuFerramentas.Add(miPulseira);
  MainMenu1.Items.Remove(miDespachoMedico);
  MenuFerramentas.Add(miDespachoMedico);
  MainMenu1.Items.Remove(miExameMedico);
  MenuFerramentas.Add(miExameMedico);
  MainMenu1.Items.Insert(2, MenuFerramentas);
  ConfigurarMenuCadastros;
  Panel1.Visible := False;
  Panel2.Visible := False;
  Constraints.MinWidth := 760;
  Constraints.MinHeight := 600;
  Width := 1120;
  Height := 820;
  if Width > Screen.WorkAreaWidth then Width := Screen.WorkAreaWidth;
  if Height > Screen.WorkAreaHeight then Height := Screen.WorkAreaHeight;
  FInicio := TInicio.Create(Self);
  FInicio.AoAbrirModelo := @AbrirModeloInicio;
  FInicio.Parent := Self;
  FInicio.Align := alClient;
  FInicio.SelecionarImpressora(0);
  ConstruirBarraIdiomaTopo;
  FMenuEditarModelos := TMenuItem.Create(Self);
  FMenuEditarModelos.Caption := 'Editar Modelos...';
  FMenuEditarModelos.OnClick := @MenuEditarModelosClick;
  miconfig.Add(FMenuEditarModelos);

  MenuLayout := TMenuItem.Create(Self);
  MenuLayout.Caption := 'Alternar início / tela clássica';
  MenuLayout.OnClick := @AlternarInicio;
  miconfig.Add(MenuLayout);

  FMenuIdioma := TMenuItem.Create(Self);
  FMenuIdioma.Caption := 'Idioma';
  for I := Low(IDIOMAS_SUPORTADOS) to High(IDIOMAS_SUPORTADOS) do
  begin
    Item := TMenuItem.Create(Self);
    Item.Caption := IDIOMAS_SUPORTADOS[I].NomeNativo;
    Item.Tag := -999;
    Item.RadioItem := True;
    Item.HelpContext := 9000 + I;
    Item.OnClick := @MenuIdiomaClick;
    FMenuIdioma.Add(Item);
  end;
  miconfig.Add(FMenuIdioma);

  miconfig.Caption := 'Configurações';
  misetup.Caption := 'Preferências';
  miImport.Caption := 'Importar dados (telas clássicas)';
  miexit.Caption := 'Sair';

  FMenuAjuda := TMenuItem.Create(Self);
  FMenuAjuda.Caption := 'Ajuda';
  FMenuSobreNos := TMenuItem.Create(Self);
  FMenuSobreNos.Caption := 'Sobre nós...';
  FMenuSobreNos.OnClick := @MenuSobreNosClick;
  FMenuAjuda.Add(FMenuSobreNos);
  MainMenu1.Items.Insert(MainMenu1.Items.IndexOf(miexit), FMenuAjuda);

  AplicarIdioma(FSetMain.Idioma, False);
end;

procedure TfrmMain.ConstruirBarraIdiomaTopo;
var
  I: Integer;
begin
  FpnlIdioma := TPanel.Create(Self);
  FpnlIdioma.Parent := Self;
  FpnlIdioma.Align := alTop;
  FpnlIdioma.Height := 38;
  FpnlIdioma.BevelOuter := bvNone;
  FpnlIdioma.Color := $F3EEE8;
  FpnlIdioma.Font.Name := 'Segoe UI';
  FpnlIdioma.Font.Size := 9;

  FlblIdiomaTopo := TLabel.Create(Self);
  FlblIdiomaTopo.Parent := FpnlIdioma;
  FlblIdiomaTopo.Left := 14;
  FlblIdiomaTopo.Top := 10;
  FlblIdiomaTopo.Font.Style := [fsBold];
  FlblIdiomaTopo.Font.Color := $392B21;
  FlblIdiomaTopo.Caption := 'Idioma:';

  FcbIdiomaTopo := TComboBox.Create(Self);
  FcbIdiomaTopo.Parent := FpnlIdioma;
  FcbIdiomaTopo.Tag := -999;
  FcbIdiomaTopo.Style := csDropDownList;
  FcbIdiomaTopo.Left := 118;
  FcbIdiomaTopo.Top := 6;
  FcbIdiomaTopo.Width := 200;
  for I := Low(IDIOMAS_SUPORTADOS) to High(IDIOMAS_SUPORTADOS) do
    FcbIdiomaTopo.Items.Add(IDIOMAS_SUPORTADOS[I].NomeNativo);
  FcbIdiomaTopo.ItemIndex := IndiceIdiomaAtual;
  FcbIdiomaTopo.OnChange := @IdiomaTopoChange;

  FlblBancoTopo := TLabel.Create(Self);
  FlblBancoTopo.Parent := FpnlIdioma;
  FlblBancoTopo.Left := 334;
  FlblBancoTopo.Top := 10;
  FlblBancoTopo.Font.Color := $796B60;
  FlblBancoTopo.Tag := -999;

  FlblVersaoTopo := TLabel.Create(Self);
  FlblVersaoTopo.Parent := FpnlIdioma;
  FlblVersaoTopo.Align := alRight;
  FlblVersaoTopo.Alignment := taRightJustify;
  FlblVersaoTopo.Layout := tlCenter;
  FlblVersaoTopo.BorderSpacing.Right := 14;
  FlblVersaoTopo.Font.Style := [fsBold];
  FlblVersaoTopo.Font.Color := $C66A26;
  FlblVersaoTopo.Tag := -999;
  FlblVersaoTopo.Caption := 'v' + versao;
end;

procedure TfrmMain.IdiomaTopoChange(Sender: TObject);
var
  Idx: Integer;
begin
  if FAtualizandoIdioma then
    Exit;
  Idx := FcbIdiomaTopo.ItemIndex;
  if (Idx >= Low(IDIOMAS_SUPORTADOS)) and (Idx <= High(IDIOMAS_SUPORTADOS)) then
    AplicarIdioma(IDIOMAS_SUPORTADOS[Idx].Codigo, True);
end;

procedure TfrmMain.MenuIdiomaClick(Sender: TObject);
var
  Idx: Integer;
begin
  Idx := TMenuItem(Sender).HelpContext - 9000;
  if (Idx >= Low(IDIOMAS_SUPORTADOS)) and (Idx <= High(IDIOMAS_SUPORTADOS)) then
    AplicarIdioma(IDIOMAS_SUPORTADOS[Idx].Codigo, True);
end;

procedure TfrmMain.MenuEditarModelosClick(Sender: TObject);
begin
  AbrirEditorModelos(Self);
end;

procedure TfrmMain.MenuSobreNosClick(Sender: TObject);
var
  Janela: TfrmSobre;
begin
  Janela := TfrmSobre.CreateSobre(Self, versao);
  try
    Janela.ShowModal;
  finally
    Janela.Free;
  end;
end;

procedure TfrmMain.AtualizarCaptionsMenuCadastros;
var
  Tabelas: TTabelasFinalidade;
  I, J, G: Integer;
  Grp, Sub: TMenuItem;
begin
  if not Assigned(FMenuCadastros) then
    Exit;
  FMenuCadastros.Caption := Tr('Cadastros');
  Tabelas := ListarTodasTabelasFinalidade;
  for I := 0 to FMenuCadastros.Count - 1 do
  begin
    Grp := FMenuCadastros.Items[I];
    if Grp.Tag = -1 then
      Grp.Caption := Tr('Gerenciar todas as tabelas...')
    else if Grp.Tag = -3 then
      Grp.Caption := Tr('Importar / Exportar CSV...')
    else if Grp.Tag <= -100 then
    begin
      G := -(Grp.Tag + 100);
      if (G >= Low(GRUPOS_TABELA_FINALIDADE)) and (G <= High(GRUPOS_TABELA_FINALIDADE)) then
        Grp.Caption := Tr(GRUPOS_TABELA_FINALIDADE[G]);
      for J := 0 to Grp.Count - 1 do
      begin
        Sub := Grp.Items[J];
        if (Sub.Tag >= 0) and (Sub.Tag <= High(Tabelas)) then
          Sub.Caption := Tr(Tabelas[Sub.Tag].Titulo) + '...';
      end;
    end;
  end;
end;

procedure TfrmMain.AplicarIdioma(const ACodigo: string; TrocarBanco: Boolean = True);
var
  Cod, AntCod: string;
  I: Integer;
  TrocarCustom: Boolean;
begin
  if FAtualizandoIdioma then
    Exit;
  FAtualizandoIdioma := True;
  try
    AntCod := FSetMain.Idioma;
    Cod := NormalizarCodigoIdioma(ACodigo);
    DefinirIdioma(Cod);
    FSetMain.Idioma := Cod;

    if TrocarBanco and Assigned(fdmBase) and (Cod <> AntCod) then
    begin
      if EhBancoPadraoIdioma(FSetMain.db) then
        fdmBase.TrocarBancoParaIdioma(Cod, False)
      else
      begin
        TrocarCustom := MessageDlg(
          Tr('Confirme a troca do idioma do banco de dados para o novo idioma selecionado?'),
          mtConfirmation, [mbYes, mbNo], 0) = mrYes;
        if TrocarCustom then
          fdmBase.TrocarBancoParaIdioma(Cod, True);
      end;
    end;

    FSetMain.SalvaContexto(False);

    StatusBar1.Panels[0].Text := FSetMain.db;
    StatusBar1.Panels[1].Text := FSetMain.SQLLITEDLL;

    if Assigned(FcbIdiomaTopo) then
    begin
      FcbIdiomaTopo.ItemIndex := IndiceIdiomaAtual;
      FlblIdiomaTopo.Caption := Tr('Idioma:');
      FcbIdiomaTopo.Left := FlblIdiomaTopo.Left + FlblIdiomaTopo.Width + 10;
      FlblBancoTopo.Left := FcbIdiomaTopo.Left + FcbIdiomaTopo.Width + 16;
      FlblBancoTopo.Caption := Tr('Banco do idioma:') + ' ' + ExtractFileName(FSetMain.db);
    end;

    if Assigned(FMenuIdioma) then
    begin
      FMenuIdioma.Caption := Tr('Idioma');
      for I := 0 to FMenuIdioma.Count - 1 do
        FMenuIdioma.Items[I].Checked := (I = IndiceIdiomaAtual);
    end;

    TraduzirFormulario(Self);
    AtualizarCaptionsMenuCadastros;
    Caption := Tr('Etiquetas Maurinsoft — Supermercados, Varejo, Hospitais e Laboratórios') + ' (v' + versao + ')';
    lbVersion.Caption := versao;

    if Assigned(FInicio) then
      FInicio.AtualizarIdioma;
  finally
    FAtualizandoIdioma := False;
  end;
end;

procedure TfrmMain.FormDestroy(Sender: TObject);
begin
  frmRegistrar.free;
  fdmBase.closedb();
  fdmBase.free();
  FSetMain.posx := left ;
  FSetMain.posy := top;
  FSetMain.SalvaContexto(false);
  FSetMain.free;
end;

procedure TfrmMain.Image1Click(Sender: TObject);
begin
  Image2Click(Sender);
end;

procedure TfrmMain.Image2Click(Sender: TObject);
begin
  frmgondola := tfrmgondola.create(self);
  frmgondola.showmodal();
  frmgondola.Free;
end;

procedure TfrmMain.Image4Click(Sender: TObject);
begin
  miExameMedicoClick(Sender);
end;

procedure TfrmMain.imgDespachoMedicoClick(Sender: TObject);
begin
  miDespachoMedicoClick(Sender);
end;

procedure TfrmMain.Image5Click(Sender: TObject);
begin
  PesquisaEtqLaboratorio();
end;

procedure TfrmMain.Image7Click(Sender: TObject);
begin
  PIXBRAZIL();
end;

procedure TfrmMain.imgMalaDiretaClick(Sender: TObject);
begin
  PesquisaMalaDireta();
end;

procedure TfrmMain.imgProductsClick(Sender: TObject);
begin
  Image2Click(Sender);
end;

procedure TfrmMain.imgZebraClick(Sender: TObject);
begin
  PageControl1.ActivePage := tbZebra;
end;

procedure TfrmMain.miexitClick(Sender: TObject);
begin
  close;
end;

procedure TfrmMain.miImportClick(Sender: TObject);
begin
  frmImport := tfrmimport.create(self);
  frmImport.showmodal();
  frmImport.free;
  frmImport := nil;
end;

procedure TfrmMain.misetupClick(Sender: TObject);
begin
  config();
end;

procedure TfrmMain.ConfigurarIA(Sender: TObject);
begin
  Config(True);
end;

procedure TfrmMain.Config(IA: Boolean);
var
  IdiomaAntes: string;
begin
  IdiomaAntes := FSetMain.Idioma;
  frmconfig := Tfrmconfig.create(self);
  frmconfig.AbrirNaIA := IA;
  frmconfig.showmodal();
  frmconfig.free;
  frmconfig := nil;
  if FSetMain.Idioma <> IdiomaAntes then
    AplicarIdioma(FSetMain.Idioma, False)
  else
  begin
    StatusBar1.Panels[0].Text := FSetMain.db;
    StatusBar1.Panels[1].Text := FSetMain.SQLLITEDLL;
    if Assigned(FlblBancoTopo) then
      FlblBancoTopo.Caption := Tr('Banco do idioma:') + ' ' + ExtractFileName(FSetMain.db);
  end;
end;

procedure TfrmMain.PesquisaMalaDireta();
begin
  frmmaladireta := tfrmmaladireta.create(self);
  frmmaladireta.showmodal();
  frmmaladireta.Free;
  frmmaladireta := nil;
end;

procedure TfrmMain.PesquisaEtqLaboratorio();
begin
  frmetqlab := Tfrmetqlab.create(self);
  frmetqlab.showmodal();
  frmetqlab.free;
  frmetqlab := nil;
end;

procedure TfrmMain.PIXBRAZIL();
begin
  frmPIX := TfrmPIX.create(self);
  try
    if Assigned(FInicio) then frmPIX.SelecionarPapel(FInicio.TipoImpressora);
    frmPIX.ShowModal;
  finally
    FreeAndNil(frmPIX);
  end;
end;

end.
