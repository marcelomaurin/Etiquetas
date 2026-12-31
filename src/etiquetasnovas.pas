unit etiquetasnovas;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, Forms, Controls, StdCtrls, ExtCtrls, ComCtrls, Grids,
  Spin, Graphics, Dialogs, ExtDlgs, Printers, PrintersDlgs, LCLType,
  RLReport, RLBarcode, RLConsts, RLUtils, RLTypes, ubarcodes,
  setmain, aiposprinter, imp_generico, imp_elginl42dt, aiserial, imagefilters,
  tabelafinalidade, crudfinalidade, wizardimpressao, saidaimpressora, uIdioma,
  modelosetiqueta, gestorimpressao, filalocal, fpjson;

type
  TModoImpressoraEtiqueta = (
    miZebraRolo,     // Impressora tipo Zebra / Rolo Adesivo (ZPL/EPL ou Driver Windows)
    miTermica80Col,  // Impressora Térmica Comum 80 Colunas (Bobina 80mm PDV)
    miTermica40Col   // Impressora Térmica 40 Colunas / 58mm (Tipo Maquininha de Cartão)
  );

  TModeloEtiquetaSetorial = (
    msLabTuboColeta,        // 0: Laboratório - Tubo de Coleta / Vacutainer (30x15 ou 51x25 mm)
    msLabLaminaBiopsia,     // 1: Laboratório - Lâmina de Biópsia / Citologia (25x15 mm)
    msLabBolsaSangue,       // 2: Laboratório - Bolsa de Sangue / Hemocomponentes (100x70 mm)
    msLabTransporteBio,     // 3: Laboratório - Transporte Biológico UN 3373 (100x100 mm)
    msMedAvulsoPosologia,   // 4: Farmácia - Medicamento Avulso / Posologia (60x40 mm)
    msMedFracionamento,     // 5: Farmácia Hospitalar - Dose Unitária / Fracionamento (40x30 mm)
    msMedSoroInfusao,       // 6: Hospital - Rótulo de Soro / Infusão Endovenosa (80x50 mm)
    msSupGondolaKg,         // 7: Supermercado - Gôndola com Preço/Kg e Oferta (100x35 mm)
    msSupBalancaPadaria,    // 8: Supermercado - Balança Padaria/Açougue/Frios EAN-13 (60x40 mm)
    msSupValidadeANVISA,    // 9: Supermercado/Saúde - Validade ANVISA RDC 216 (50x30 mm)
    msEnvioDespachoVolumes, // 10: Logística - Envio e Despacho de Produtos (100x150 mm)
    msCrachaVisitanteHosp,  // 11: Hospital - Crachá Visitante / Acompanhante (80x50 mm)
    msCrachaFuncionario,    // 12: Varejo/Saúde - Crachá Funcionário / Operador c/ Foto (54x86 mm)
    msEnvioML150x100,       // 13: Logística/E-commerce - Etiqueta Tipo ML (150x100 mm)
    msRibbonPatrimonio,     // 14: Exclusiva Ribbon/Zebra - Patrimônio / Ativo Fixo (50x25 mm)
    msTerm80ComandaPedido,  // 15: Exclusiva Térmica 80 col - Comanda / Pedido Cozinha/Balcão
    msTerm80SenhaAtendimento,//16: Exclusiva Térmica 80 col - Senha / Ficha de Atendimento
    msTerm55SacolaDelivery, // 17: Exclusiva Térmica 55/58 mm - Sacola / Delivery Compacta
    msTerm55PrecoCorredor,  // 18: Exclusiva Térmica 55/58 mm - Preço Rápido de Corredor
    msTerm55ComandaCompacta,// 19: Exclusiva Térmica 55/58 mm - Comanda Resumida Portátil
    msTerm55SenhaPortatil,  // 20: Exclusiva Térmica 55/58 mm - Senha / Ticket Portátil
    msPadraoSMS             // 21: Exclusiva Zebra / Rolo - Etiqueta Padrão SMS (50x30 mm, gap 3 mm)
  );

  TCamposSetoriais = array[0..7] of string;
  TCamposSetoriaisArray = array of TCamposSetoriais;

  { TfrmEtiquetasSetoriais }

  TfrmEtiquetasSetoriais = class(TForm)
  private
    FPlano: TPlanoLote;
    FEnviando: Boolean;
    seSequencia: TSpinEdit;
    procedure HistoricoClick(Sender:TObject);
    procedure ExecutarLote(const Retomar:string='');
    procedure FilaClick(Sender:TObject);
    procedure EstadoClick(Sender:TObject);
    function ValidarDestino:Boolean;
  private
    FModo: TModoImpressoraEtiqueta;
    FModelo: TModeloEtiquetaSetorial;
    FModeloCustomAtivo: Boolean;
    FModeloCustomConfig: TModeloEtiquetaConfig;
    FModelosCustom: TListaModelosEtiqueta;
    FSpec: TTabelaFinalidade;
    FSpecValido: Boolean;
    FLinhas: TListaLinhasTabela;
    FMarcados: array of Boolean;
    FIdEdicao: string;

    { Cabeçalho e Rodapé do Wizard }
    pnlTopo: TPanel;
    lblPassoTitulo: TLabel;
    lblPassoSub: TLabel;
    lblIndicador: TLabel;
    pnlRodape: TPanel;
    btnVoltar: TButton;
    btnAvancar: TButton;
    btnPreviaGrafica: TButton;
    btnImprimirGrafico: TButton;
    btnImprimirPOS: TButton;
    btnFechar: TButton;

    { Páginas do Wizard }
    pcWizard: TPageControl;
    tsPasso1: TTabSheet;
    tsPasso2: TTabSheet;
    tsPasso3: TTabSheet;

    { Passo 1: Impressora e Tamanho/Modelo }
    cbModoImpressora: TComboBox;
    cbModeloEtiqueta: TComboBox;
    lblTamanhoTubo: TLabel;
    cbTamanhoTubo, cbMetodo, cbBobina: TComboBox;
    lblDimensao: TLabel;
    lblModoResumo: TLabel;
    pnlSaida: TPainelSaidaImpressora;   // protocolo + campos do TAIPOSPrinter
    seCopias: TSpinEdit;

    { Passo 2: Campos + CRUD + Seleção de Itens }
    pnlCrudTopo: TPanel;
    lblCampo: array[0..7] of TLabel;
    edCampo: array[0..7] of TEdit;
    btnGerarEANBalanca: TButton;
    btnFotoCracha: TButton;
    chkFotoPB: TCheckBox;
    FCaminhoFoto: string;
    pnlCrudBotoes: TPanel;
    btnCrudNovo: TButton;
    btnCrudSalvar: TButton;
    btnCrudExcluir: TButton;
    btnCrudCancelar: TButton;
    btnCrudAtualizar: TButton;
    btnCrudImportar: TButton;
    btnCrudExportar: TButton;
    pnlCrudGrade: TPanel;
    edFiltroCrud: TEdit;
    btnBuscarCrud: TButton;
    btnMarcarTodos: TButton;
    btnDesmarcarTodos: TButton;
    lblContagemCrud: TLabel;
    FGrid: TStringGrid;
    lblModoEmissao: TLabel;

    { Passo 3: Preview e Impressão }
    lblResumoPrevia: TLabel;
    mmoPrevia: TMemo;

    procedure AtualizarWizardUI;
    procedure CarregarTabelaCrud;
    procedure RenderizarGradeCrud;
    procedure AtualizarContagemCrud;
    procedure AlternarMarcacaoCrud(RowIdx: Integer);
    procedure CarregarLinhaParaEdicao(RowIdx: Integer);
    procedure MontarLoteImpressao(out Itens: TCamposSetoriaisArray;
      out Fotos: TStringArray);
    procedure AtualizarResumoPrevia;

    procedure VoltarClick(Sender: TObject);
    procedure AvancarClick(Sender: TObject);
    procedure FecharClick(Sender: TObject);
    procedure CrudNovoClick(Sender: TObject);
    procedure CrudSalvarClick(Sender: TObject);
    procedure CrudExcluirClick(Sender: TObject);
    procedure CrudCancelarClick(Sender: TObject);
    procedure CrudAtualizarClick(Sender: TObject);
    procedure CrudImportarClick(Sender: TObject);
    procedure CrudExportarClick(Sender: TObject);
    procedure BuscarCrudClick(Sender: TObject);
    procedure FiltroCrudKeyPress(Sender: TObject; var Key: Char);
    procedure MarcarTodosCrudClick(Sender: TObject);
    procedure DesmarcarTodosCrudClick(Sender: TObject);
    procedure GridCrudMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure GridCrudDblClick(Sender: TObject);
    procedure GridCrudKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);

        procedure ImprimirItemGrafico(AModelo: TModeloEtiquetaSetorial;
      const C: TCamposSetoriais; const Foto: string; ApenasPrevia: Boolean);
    function ImprimirLoteWindowsMM(const Itens: TCamposSetoriaisArray): string;
    procedure ImprimirLotePOS(AModelo: TModeloEtiquetaSetorial;
      Modo: TModoImpressoraEtiqueta; const Itens: array of TCamposSetoriais);
    procedure ObterValoresBanco(out Valores: TStringArray);
    procedure PopularModelosCompativeis(AModo: TModoImpressoraEtiqueta; ModeloAlvo: TModeloEtiquetaSetorial);
    procedure AtualizarInterface(Sender: TObject);
    procedure SelecionarProtocoloPadrao(AModo: TModoImpressoraEtiqueta);
    procedure GerarEANBalancaClick(Sender: TObject);
    procedure SelecionarFotoClick(Sender: TObject);
    procedure PreviaGraficaClick(Sender: TObject);
    procedure ImprimirGraficoClick(Sender: TObject);
    procedure ImprimirPOSClick(Sender: TObject);
  public
    constructor CreateSetorial(AOwner: TComponent;
      AModo: TModoImpressoraEtiqueta; AModelo: TModeloEtiquetaSetorial);
  end;

function ModeloCompativelComImpressora(AModo: TModoImpressoraEtiqueta;
  AModelo: TModeloEtiquetaSetorial): Boolean;
function ModeloUsaCrudLista(AModelo: TModeloEtiquetaSetorial): Boolean;
function CalcularEAN13Balanca(const CodigoPLU: string; ValorOuPeso: Double): string;
function CriarRelatorioSetorial(AOwner: TComponent;
  AModo: TModoImpressoraEtiqueta; AModelo: TModeloEtiquetaSetorial;
  const C: TCamposSetoriais; const CaminhoFoto: string = '';
  FotoPB: Boolean = True; LarguraCustom: Double = 0;
  AlturaCustom: Double = 0; MargemEntreCustom: Double = 0;
  const CabecalhoCustom: string = ''): TRLReport;

implementation

uses imagemia;

{$IFDEF WINDOWS}
const
  GDI_PHYSICALWIDTH   = 110;
  GDI_PHYSICALHEIGHT  = 111;
  GDI_PHYSICALOFFSETX = 112;
  GDI_PHYSICALOFFSETY = 113;

{ Declarada aqui para não trazer a unit Windows (conflita com TBitmap/Rect da LCL). }
function GdiGetDeviceCaps(DC: HDC; Index: LongInt): LongInt; stdcall;
  external 'gdi32.dll' name 'GetDeviceCaps';
{$ENDIF}

const
  NomesModelosSetoriais: array[TModeloEtiquetaSetorial] of string = (
    'Laboratório: Tubo de Coleta / Vacutainer (30 x 15 mm / 51 x 25 mm)',
    'Laboratório: Lâmina de Biópsia / Patologia / Citologia (25 x 15 mm)',
    'Laboratório / Hemoterapia: Bolsa de Sangue / Hemocomponentes (100 x 70 mm)',
    'Laboratório: Transporte Material Biológico UN 3373 (100 x 100 mm)',
    'Farmácia: Medicamento Avulso / Posologia / Receituário (60 x 40 mm)',
    'Farmácia Hospitalar: Unitarização / Dose Unitária (40 x 30 mm)',
    'Hospitalar: Rótulo de Soro / Infusão Endovenosa (80 x 50 mm)',
    'Supermercado: Gôndola Preço + Preço por Kg/Litro / Oferta (100 x 35 mm)',
    'Supermercado: Balança Padaria / Açougue / Frios EAN-13 (60 x 40 mm)',
    'Supermercado & Saúde: Controle de Validade ANVISA RDC 216 (50 x 30 mm)',
    'Logística & Varejo: Envio e Despacho de Produtos (100 x 150 mm)',
    'Hospitalar: Crachá de Visitante / Acompanhante (80 x 50 mm)',
    'Varejo & Saúde: Crachá de Funcionário / Operador c/ Foto (54 x 86 mm)',
    'Logística & E-commerce: Etiqueta Tipo ML (150 x 100 mm)',
    'Ribbon / Zebra: Patrimônio e Ativo Fixo (50 x 25 mm)',
    'Térmica 80 col: Comanda / Pedido de Cozinha e Balcão (80 mm)',
    'Térmica 80 col: Senha / Ficha de Atendimento (80 mm)',
    'Térmica 55/58 mm: Sacola / Delivery Compacta (55 mm)',
    'Térmica 55/58 mm: Preço Rápido de Corredor (55 mm)',
    'Térmica 55/58 mm: Comanda Resumida Portátil (55 mm)',
    'Térmica 55/58 mm: Senha / Ticket Portátil (55 mm)',
    'Zebra / Rolo: Etiqueta Padrão SMS (50 x 30 mm · 3 mm entre etiquetas)'
  );

function ModeloCompativelComImpressora(AModo: TModoImpressoraEtiqueta;
  AModelo: TModeloEtiquetaSetorial): Boolean;
begin
  case AModo of
    miZebraRolo:
      Result := not (AModelo in [msTerm80ComandaPedido, msTerm80SenhaAtendimento,
        msTerm55SacolaDelivery, msTerm55PrecoCorredor,
        msTerm55ComandaCompacta, msTerm55SenhaPortatil]);
    miTermica80Col:
      Result := not (AModelo in [msLabLaminaBiopsia, msLabBolsaSangue,
        msLabTransporteBio, msRibbonPatrimonio, msTerm55SacolaDelivery, msTerm55PrecoCorredor,
        msTerm55ComandaCompacta, msTerm55SenhaPortatil]);
    miTermica40Col:
      Result := not (AModelo in [msLabLaminaBiopsia, msLabBolsaSangue,
        msLabTransporteBio, msEnvioML150x100, msRibbonPatrimonio,
        msTerm80ComandaPedido, msTerm80SenhaAtendimento]);
  else
    Result := False;
  end;
end;

function ExigeRibbon(Modelo: TModeloEtiquetaSetorial): Boolean;
begin
  Result := Modelo in [msLabLaminaBiopsia, msLabBolsaSangue, msLabTransporteBio, msRibbonPatrimonio];
end;

function MM(V: Double): Integer;
begin
  Result := Round(V * ScreenPPI / 25.4);
end;

function ModeloUsaCrudLista(AModelo: TModeloEtiquetaSetorial): Boolean;
begin
  case AModelo of
    msLabTuboColeta,
    msLabLaminaBiopsia,
    msLabBolsaSangue,
    msLabTransporteBio,
    msMedFracionamento,
    msCrachaVisitanteHosp:
      Result := False; // Emissão 1 a 1: preenche o item na tela e gera a etiqueta diretamente
    msMedAvulsoPosologia,
    msMedSoroInfusao,
    msSupGondolaKg,
    msSupBalancaPadaria,
    msSupValidadeANVISA,
    msEnvioDespachoVolumes,
    msCrachaFuncionario:
      Result := True;  // Cadastro CRUD / lista de múltiplos itens
  else
    Result := True;
  end;
end;

function CalcularEAN13Balanca(const CodigoPLU: string; ValorOuPeso: Double): string;
var
  PLU, ValorInt, Base12: string;
  I, Soma, Digito, PesoMult: Integer;
begin
  PLU := Trim(CodigoPLU);
  while Length(PLU) < 5 do PLU := '0' + PLU;
  if Length(PLU) > 5 then PLU := Copy(PLU, 1, 5);
  ValorInt := Format('%.5d', [Round(Abs(ValorOuPeso) * 100) mod 100000]);
  Base12 := '2' + PLU + ValorInt;
  Soma := 0;
  for I := 1 to 12 do
  begin
    if (I mod 2) = 0 then PesoMult := 3 else PesoMult := 1;
    Soma := Soma + StrToIntDef(Base12[I], 0) * PesoMult;
  end;
  Digito := (10 - (Soma mod 10)) mod 10;
  Result := Base12 + IntToStr(Digito);
end;

procedure DimensoesPapelSetorial(AModo: TModoImpressoraEtiqueta;
  AModelo: TModeloEtiquetaSetorial; out W, H: Double);
begin
  if AModelo = msPadraoSMS then
  begin
    W := 50.0;
    H := 30.0;
    Exit;
  end;
  case AModo of
    miTermica80Col:
    begin
      W := 80.0;
      case AModelo of
        msEnvioDespachoVolumes, msEnvioML150x100, msLabTransporteBio: H := 110.0;
        msMedSoroInfusao, msLabBolsaSangue: H := 75.0;
        else H := 55.0;
      end;
    end;
    miTermica40Col:
    begin
      W := 58.0;
      case AModelo of
        msEnvioDespachoVolumes, msEnvioML150x100, msLabTransporteBio: H := 85.0;
        else H := 45.0;
      end;
    end;
    else // miZebraRolo
    begin
      case AModelo of
        msLabTuboColeta:        begin W := 51.0;  H := 25.0;  end;
        msLabLaminaBiopsia:     begin W := 25.0;  H := 15.0;  end;
        msLabBolsaSangue:       begin W := 100.0; H := 70.0;  end;
        msLabTransporteBio:     begin W := 100.0; H := 100.0; end;
        msMedAvulsoPosologia:   begin W := 60.0;  H := 40.0;  end;
        msMedFracionamento:     begin W := 40.0;  H := 30.0;  end;
        msMedSoroInfusao:       begin W := 80.0;  H := 50.0;  end;
        msSupGondolaKg:         begin W := 100.0; H := 35.0;  end;
        msSupBalancaPadaria:    begin W := 60.0;  H := 40.0;  end;
        msSupValidadeANVISA:    begin W := 50.0;  H := 30.0;  end;
        msEnvioDespachoVolumes: begin W := 100.0; H := 150.0; end;
        msCrachaVisitanteHosp:  begin W := 80.0;  H := 50.0;  end;
        msCrachaFuncionario:    begin W := 54.0;  H := 86.0;  end;
        msEnvioML150x100:       begin W := 150.0; H := 100.0; end;
        msRibbonPatrimonio:     begin W := 50.0;  H := 25.0;  end;
        msPadraoSMS:            begin W := 50.0;  H := 30.0;  end;
        else                    begin W := 80.0;  H := 50.0;  end;
      end;
    end;
  end;
end;

function CriarRelatorioSetorial(AOwner: TComponent;
  AModo: TModoImpressoraEtiqueta; AModelo: TModeloEtiquetaSetorial;
  const C: TCamposSetoriais; const CaminhoFoto: string;
  FotoPB: Boolean; LarguraCustom: Double;
  AlturaCustom: Double; MargemEntreCustom: Double;
  const CabecalhoCustom: string): TRLReport;
var
  W, H, YPos, Passo, AltBarra, MargemBot, AreaDisp, MaxTextY: Double;
  FTitle, FBody, LinhasAtivas, K: Integer;
  Borda: TRLDraw;
  Img: TRLImage;
  ImgIn, ImgOut: TImage;
  FiltroCinza: TGrayscaleFilter;
  FiltroContraste: TBrightnessContrastFilter;
  Cabecalho: string;

  procedure AddLinha(const Txt: string; X, Y, MaxW: Double; Tam: Integer;
    Bold: Boolean = False; Center: Boolean = False);
  var
    L: TRLLabel;
  begin
    if Trim(Txt) = '' then Exit;
    L := TRLLabel.Create(Result);
    L.Parent := Result;
    L.Font.Name := 'Arial';
    L.Font.Size := Tam;
    L.Font.Color := clBlack;
    if Bold then L.Font.Style := [fsBold];
    L.AutoSize := False;
    L.Left := MM(X);
    L.Top := MM(Y);
    L.Width := MM(MaxW);
    L.Height := MM(Tam * 0.46 + 1.5);
    if Center then L.Alignment := taCenter;
    L.Caption := Trim(Txt);
  end;

  procedure AddBarras(const Codigo: string; X, Y, MaxW, Alt: Double);
  var
    B: TRLBarcode;
    J: Integer;
    ParNum: Boolean;
  begin
    if Trim(Codigo) = '' then Exit;
    for J := 1 to Length(Codigo) do
      if not (Codigo[J] in ['A'..'Z', 'a'..'z', '0'..'9', '-', '.', '/']) then
        Exit;
    B := TRLBarcode.Create(Result);
    B.Parent := Result;
    ParNum := (Length(Codigo) mod 2 = 0);
    for J := 1 to Length(Codigo) do
      ParNum := ParNum and (Codigo[J] in ['0'..'9']);
    if ParNum then B.BarcodeType := bcCode128C else B.BarcodeType := bcCode128B;
    B.Module := 1;
    B.ShowText := boNone;
    B.Caption := Trim(Codigo);
    B.Left := MM(X);
    B.Top := MM(Y);
    B.Height := MM(Alt);
    if B.Width > MM(MaxW) then
      B.Width := MM(MaxW);
  end;

begin
  if Trim(C[0]) = '' then
    raise Exception.Create('Preencha ao menos o primeiro campo obrigatório da etiqueta.');

  DimensoesPapelSetorial(AModo, AModelo, W, H);
  if (LarguraCustom > 0) and (AlturaCustom > 0) then
  begin
    W := LarguraCustom;
    H := AlturaCustom;
  end;
  MargemBot := Max(0.0, MargemEntreCustom);
  Result := TRLReport.Create(AOwner);
  try
    Result.PageSetup.PaperSize := fpCustom;
    Result.PageSetup.Orientation := poPortrait;
    Result.PageSetup.PaperWidth := W;
    Result.PageSetup.PaperHeight := H + MargemBot;
    Result.Margins.LeftMargin := 0;
    Result.Margins.TopMargin := 0;
    Result.Margins.RightMargin := 0;
    Result.Margins.BottomMargin := MargemBot;
    Result.PrintDialog := True;

    if (AModelo = msLabLaminaBiopsia) and (AModo = miZebraRolo) then
    begin
      AddLinha(C[0], 1.0, 0.8, W - 2.0, 6, True);
      AddLinha(C[1], 1.0, 3.6, W - 2.0, 5, False);
      AddLinha(C[2], 1.0, 6.2, W - 2.0, 5, False);
      if Trim(C[7]) <> '' then
      begin
        AddBarras(C[7], 1.0, 8.6, W - 2.0, 4.0);
        AddLinha(C[7], 1.0, 12.8, W - 2.0, 5, False);
      end;
      Exit;
    end;

    if (AModelo = msCrachaFuncionario) and (AModo = miZebraRolo) then
    begin
      Borda := TRLDraw.Create(Result);
      Borda.Parent := Result;
      Borda.DrawKind := dkRectangle;
      Borda.SetBounds(MM(1.5), MM(1.5), MM(W - 3.0), MM(H - 3.0));
      AddLinha(C[0], 3.0, 3.5, W - 6.0, 8, True, True);
      if (CaminhoFoto <> '') and FileExists(CaminhoFoto) then
      begin
        Img := TRLImage.Create(Result);
        Img.Parent := Result;
        Img.Stretch := True;
        Img.SetBounds(MM((W - 24.0) / 2), MM(10.0), MM(24.0), MM(30.0));
        ImgIn := TImage.Create(nil);
        ImgOut := TImage.Create(nil);
        FiltroCinza := TGrayscaleFilter.Create(nil);
        FiltroContraste := TBrightnessContrastFilter.Create(nil);
        try
          ImgIn.Picture.LoadFromFile(CaminhoFoto);
          if FotoPB then
          begin
            FiltroCinza.InputImage := ImgIn;
            FiltroCinza.OutputImage := ImgOut;
            FiltroCinza.Apply;
            FiltroContraste.InputImage := ImgOut;
            FiltroContraste.OutputImage := ImgOut;
            FiltroContraste.Contrast := 1.25;
            FiltroContraste.Apply;
            Img.Picture.Assign(ImgOut.Picture);
          end
          else
            Img.Picture.Assign(ImgIn.Picture);
        finally
          FiltroContraste.Free;
          FiltroCinza.Free;
          ImgOut.Free;
          ImgIn.Free;
        end;
      end;
      AddLinha(C[1], 3.0, 42.0, W - 6.0, 10, True, True);
      AddLinha(C[2], 3.0, 48.0, W - 6.0, 8, True, True);
      AddLinha(C[3], 3.0, 53.5, W - 6.0, 7, False, True);
      AddLinha(C[4], 3.0, 58.5, W - 6.0, 7, False, True);
      if Trim(C[7]) <> '' then
      begin
        AddBarras(C[7], 5.0, 65.0, W - 10.0, 12.0);
        AddLinha(C[7], 3.0, 78.5, W - 6.0, 7, False, True);
      end;
      Exit;
    end;

    if (AModelo = msEnvioML150x100) and (AModo = miZebraRolo) then
    begin
      Borda := TRLDraw.Create(Result);
      Borda.Parent := Result;
      Borda.DrawKind := dkRectangle;
      Borda.SetBounds(MM(2.0), MM(2.0), MM(W - 4.0), MM(H - 4.0));

      AddLinha('ETIQUETA DE ENVIO · TIPO ML (150 x 100 mm)', 5.0, 4.5, 92.0, 10, True);
      AddLinha(C[5], 98.0, 4.5, 47.0, 9, True, True);

      Borda := TRLDraw.Create(Result);
      Borda.Parent := Result;
      Borda.DrawKind := dkRectangle;
      Borda.SetBounds(MM(2.0), MM(13.0), MM(W - 4.0), MM(0.5));

      AddLinha('DESTINATÁRIO', 5.0, 15.5, 88.0, 8, True);
      AddLinha(C[0], 5.0, 20.5, 88.0, 11, True);
      AddLinha(C[1], 5.0, 28.0, 88.0, 9, False);
      AddLinha(C[2], 5.0, 35.0, 88.0, 9, True);

      Borda := TRLDraw.Create(Result);
      Borda.Parent := Result;
      Borda.DrawKind := dkRectangle;
      Borda.SetBounds(MM(96.0), MM(15.0), MM(49.0), MM(46.0));
      AddLinha('ROTA / SERVIÇO', 98.0, 17.5, 45.0, 8, True, True);
      AddLinha(C[5], 98.0, 24.5, 45.0, 10, True, True);
      AddLinha(C[4], 98.0, 37.0, 45.0, 8, False, True);

      Borda := TRLDraw.Create(Result);
      Borda.Parent := Result;
      Borda.DrawKind := dkRectangle;
      Borda.SetBounds(MM(2.0), MM(43.5), MM(94.0), MM(0.5));

      AddLinha('REMETENTE', 5.0, 45.5, 88.0, 7, True);
      AddLinha(C[3], 5.0, 49.5, 88.0, 9, False);
      AddLinha(C[6], 5.0, 56.5, 88.0, 8, False);

      if Trim(C[7]) <> '' then
      begin
        AddBarras(C[7], 8.0, 66.0, W - 16.0, 20.0);
        AddLinha(C[7], 5.0, 88.0, W - 10.0, 10, True, True);
      end;
      Exit;
    end;

    case AModelo of
      msLabTuboColeta:        Cabecalho := 'LABORATÓRIO - AMOSTRA / TUBO';
      msLabLaminaBiopsia:     Cabecalho := 'PATOLOGIA / BIÓPSIA';
      msLabBolsaSangue:       Cabecalho := 'HEMOTERAPIA - BOLSA DE SANGUE';
      msLabTransporteBio:     Cabecalho := 'SUBSTÂNCIA BIOLÓGICA CAT. B - UN 3373';
      msMedAvulsoPosologia:   Cabecalho := 'FARMÁCIA - ORIENTAÇÃO E POSOLOGIA';
      msMedFracionamento:     Cabecalho := 'DOSE UNITÁRIA / FRACIONAMENTO';
      msMedSoroInfusao:       Cabecalho := 'CONTROLE DE SORO / INFUSÃO EV';
      msSupGondolaKg:         Cabecalho := 'OFERTA / PREÇO DE GÔNDOLA';
      msSupBalancaPadaria:    Cabecalho := 'PADARIA / AÇOUGUE / PERECÍVEIS';
      msSupValidadeANVISA:    Cabecalho := 'VALIDADE ANVISA RDC 216';
      msEnvioDespachoVolumes: Cabecalho := 'EXPEDIÇÃO E DESPACHO DE PRODUTOS';
      msCrachaVisitanteHosp:  Cabecalho := 'CONTROLE DE ACESSO / VISITANTE';
      msCrachaFuncionario:    Cabecalho := 'IDENTIFICAÇÃO FUNCIONAL';
      msEnvioML150x100:       Cabecalho := 'ETIQUETA DE ENVIO - TIPO ML (150 x 100 mm)';
      msRibbonPatrimonio:     Cabecalho := 'PATRIMÔNIO / ATIVO FIXO';
      msTerm80ComandaPedido:  Cabecalho := 'COMANDA / PEDIDO (80 mm)';
      msTerm80SenhaAtendimento: Cabecalho := 'SENHA DE ATENDIMENTO (80 mm)';
      msTerm55SacolaDelivery: Cabecalho := 'ENTREGA / DELIVERY (55 mm)';
      msTerm55PrecoCorredor:  Cabecalho := 'PREÇO RÁPIDO (55 mm)';
      msTerm55ComandaCompacta: Cabecalho := 'COMANDA PORTÁTIL (55 mm)';
      msTerm55SenhaPortatil:  Cabecalho := 'SENHA / TICKET (55 mm)';
      msPadraoSMS:            Cabecalho := 'AMOSTRA / TUBO - PADRÃO SMS';
    end;
    if Trim(CabecalhoCustom) <> '' then
      Cabecalho := Trim(CabecalhoCustom);

    if H <= 32.0 then
    begin
      FTitle := 7;
      FBody := 6;
      AltBarra := 5.5;
    end
    else if H <= 55.0 then
    begin
      FTitle := 8;
      FBody := 7;
      AltBarra := 8.5;
    end
    else
    begin
      FTitle := 10;
      FBody := 9;
      AltBarra := 13.0;
    end;

    LinhasAtivas := 2; // Cabecalho + C[0]
    for K := 1 to 6 do
      if Trim(C[K]) <> '' then Inc(LinhasAtivas);

    AreaDisp := H - 3.0;
    MaxTextY := H - 1.5;
    if Trim(C[7]) <> '' then
    begin
      AreaDisp := AreaDisp - (AltBarra + 4.0);
      MaxTextY := H - AltBarra - 4.2;
    end;
    Passo := Max(2.4, Min(6.5, AreaDisp / Max(1, LinhasAtivas)));

    YPos := 1.5;
    AddLinha(Cabecalho, 2.5, YPos, W - 5.0, FTitle, True, (AModo <> miZebraRolo));
    YPos := YPos + Passo;
    if YPos + Passo <= MaxTextY + 0.8 then
    begin
      AddLinha(C[0], 2.5, YPos, W - 5.0, FTitle + 1, True);
      YPos := YPos + Passo;
    end;
    for K := 1 to 6 do
    begin
      if (Trim(C[K]) <> '') and (YPos + Passo <= MaxTextY + 0.5) then
      begin
        AddLinha(C[K], 2.5, YPos, W - 5.0, FBody, K in [2, 5]);
        YPos := YPos + Passo;
      end;
    end;

    if Trim(C[7]) <> '' then
    begin
      YPos := Max(YPos + 0.3, H - AltBarra - 3.8);
      AddBarras(C[7], 2.5, YPos, W - 5.0, AltBarra);
      AddLinha(C[7], 2.5, YPos + AltBarra + 0.3, W - 5.0, FBody, False, True);
    end;
  except
    Result.Free;
    raise;
  end;
end;

{ TfrmEtiquetasSetoriais }

constructor TfrmEtiquetasSetoriais.CreateSetorial(AOwner: TComponent;
  AModo: TModoImpressoraEtiqueta; AModelo: TModeloEtiquetaSetorial);
var
  I: Integer;
  L: TLabel;
begin
  inherited CreateNew(AOwner);
  FModo := AModo;
  FModelo := AModelo;
  FIdEdicao := '';
  Caption := 'Emissão de Etiquetas — Assistente em 3 Etapas';
  Position := poScreenCenter;
  BorderStyle := bsDialog;
  ClientWidth := 920;
  ClientHeight := 640;

  { Cabeçalho do Wizard }
  pnlTopo := TPanel.Create(Self);
  pnlTopo.Parent := Self;
  pnlTopo.Align := alTop;
  pnlTopo.Height := 62;
  pnlTopo.BevelOuter := bvLowered;
  pnlTopo.Color := $00F4EFEA;

  lblPassoTitulo := TLabel.Create(Self);
  lblPassoTitulo.Parent := pnlTopo;
  lblPassoTitulo.Font.Size := 12;
  lblPassoTitulo.Font.Style := [fsBold];
  lblPassoTitulo.SetBounds(16, 8, 760, 22);

  lblPassoSub := TLabel.Create(Self);
  lblPassoSub.Parent := pnlTopo;
  lblPassoSub.Font.Color := clGrayText;
  lblPassoSub.SetBounds(16, 34, 760, 18);

  lblIndicador := TLabel.Create(Self);
  lblIndicador.Parent := pnlTopo;
  lblIndicador.Font.Size := 11;
  lblIndicador.Font.Style := [fsBold];
  lblIndicador.Font.Color := clNavy;
  lblIndicador.Alignment := Classes.taRightJustify;
  lblIndicador.AutoSize := False;
  lblIndicador.SetBounds(800, 18, 100, 24);

  { Rodapé do Wizard }
  pnlRodape := TPanel.Create(Self);
  pnlRodape.Parent := Self;
  pnlRodape.Align := alBottom;
  pnlRodape.Height := 52;
  pnlRodape.BevelOuter := bvRaised;

  btnVoltar := TButton.Create(Self);
  btnVoltar.Parent := pnlRodape;
  btnVoltar.Caption := '< Voltar';
  btnVoltar.SetBounds(16, 11, 100, 30);
  btnVoltar.OnClick := @VoltarClick;

  btnAvancar := TButton.Create(Self);
  btnAvancar.Parent := pnlRodape;
  btnAvancar.Caption := 'Avançar >';
  btnAvancar.SetBounds(124, 11, 110, 30);
  btnAvancar.OnClick := @AvancarClick;

  btnPreviaGrafica := TButton.Create(Self);
  btnPreviaGrafica.Parent := pnlRodape;
  btnPreviaGrafica.Caption := 'Pré-visualizar (FortesReport)';
  btnPreviaGrafica.SetBounds(124, 11, 195, 30);
  btnPreviaGrafica.OnClick := @PreviaGraficaClick;

  btnImprimirGrafico := TButton.Create(Self);
  btnImprimirGrafico.Parent := pnlRodape;
  btnImprimirGrafico.Caption := 'Imprimir Gráfico (Windows)';
  btnImprimirGrafico.SetBounds(327, 11, 185, 30);
  btnImprimirGrafico.OnClick := @ImprimirGraficoClick;

  btnImprimirPOS := TButton.Create(Self);
  btnImprimirPOS.Parent := pnlRodape;
  btnImprimirPOS.Caption := 'Imprimir Direto (POS / ZPL)';
  btnImprimirPOS.SetBounds(520, 11, 185, 30);
  btnImprimirPOS.OnClick := @ImprimirPOSClick;

  btnFechar := TButton.Create(Self);
  btnFechar.Parent := pnlRodape;
  btnFechar.Caption := 'Fechar';
  btnFechar.SetBounds(808, 11, 96, 30);
  btnFechar.OnClick := @FecharClick;

  { PageControl do Wizard }
  pcWizard := TPageControl.Create(Self);
  pcWizard.Parent := Self;
  pcWizard.Align := alClient;
  pcWizard.ShowTabs := False;

  tsPasso1 := TTabSheet.Create(pcWizard);
  tsPasso1.PageControl := pcWizard;
  tsPasso1.Caption := 'Passo 1';

  tsPasso2 := TTabSheet.Create(pcWizard);
  tsPasso2.PageControl := pcWizard;
  tsPasso2.Caption := 'Passo 2';

  tsPasso3 := TTabSheet.Create(pcWizard);
  tsPasso3.PageControl := pcWizard;
  tsPasso3.Caption := 'Passo 3';

  { ================= PASSO 1: Impressora e Tamanho ================= }
  L := TLabel.Create(Self);
  L.Parent := tsPasso1;
  L.Caption := '1. Tipo de Impressora:';
  L.Font.Size := 10;
  L.Font.Style := [fsBold];
  L.SetBounds(28, 28, 380, 20);

  cbModoImpressora := TComboBox.Create(Self);
  cbModoImpressora.Parent := tsPasso1;
  cbModoImpressora.Style := csDropDownList;
  cbModoImpressora.SetBounds(28, 52, 410, 28);
  cbModoImpressora.Items.Add('Rolo adesivo (transferência ou térmica direta)');
  cbModoImpressora.Items.Add('Impressora Térmica 80 Colunas (Bobina 80mm)');
  cbModoImpressora.Items.Add('Impressora Térmica 55 / 58 mm (40–55 col · Portátil)');
  cbModoImpressora.ItemIndex := Ord(AModo);
  cbModoImpressora.OnChange := @AtualizarInterface;

  L := TLabel.Create(Self);
  L.Parent := tsPasso1;
  L.Caption := '2. Modelo e Tamanho da Etiqueta:';
  L.Font.Size := 10;
  L.Font.Style := [fsBold];
  L.SetBounds(464, 28, 420, 20);

  cbModeloEtiqueta := TComboBox.Create(Self);
  cbModeloEtiqueta.Parent := tsPasso1;
  cbModeloEtiqueta.Style := csDropDownList;
  cbModeloEtiqueta.SetBounds(464, 52, 420, 28);
  PopularModelosCompativeis(AModo, AModelo);
  cbModeloEtiqueta.OnChange := @AtualizarInterface;

  lblDimensao := TLabel.Create(Self);
  lblDimensao.Parent := tsPasso1;
  lblDimensao.Font.Style := [fsBold];
  lblDimensao.SetBounds(28, 102, 856, 20);

  lblModoResumo := TLabel.Create(Self);
  lblModoResumo.Parent := tsPasso1;
  lblModoResumo.Font.Color := clNavy;
  lblModoResumo.SetBounds(28, 128, 856, 20);

  L := TLabel.Create(Self);
  L.Parent := tsPasso1;
  L.Caption := '3. Configurações de Saída e Cópias:';
  L.Font.Size := 10;
  L.Font.Style := [fsBold];
  L.SetBounds(28, 178, 400, 20);

  { Protocolo primeiro; o painel mostra só os campos do protocolo escolhido. }
  pnlSaida := TPainelSaidaImpressora.Create(Self);
  pnlSaida.Parent := tsPasso1;
  pnlSaida.Left := 28;
  pnlSaida.Top := 210;
  SelecionarProtocoloPadrao(AModo);

  { Cópias sempre visível, em linha própria (não depende do protocolo). }
  L := TLabel.Create(Self);
  L.Parent := tsPasso1;
  L.Caption := 'Cópias / Volumes por item:';
  L.SetBounds(28, 276, 200, 18);
  seCopias := TSpinEdit.Create(Self);
  seCopias.Parent := tsPasso1;
  seCopias.MinValue := 1;
  seCopias.MaxValue := 500;
  seCopias.Value := 1;
  seCopias.SetBounds(28, 298, 100, 26);
  L := TLabel.Create(Self);
  L.Parent := tsPasso1;
  L.SetBounds(225,276,210,20);
  L.Caption := 'Número inicial para {SEQ}';
  seSequencia := TSpinEdit.Create(Self);
  seSequencia.Parent := tsPasso1;
  seSequencia.SetBounds(225,298,175,26);
  seSequencia.MinValue := 0;
  seSequencia.MaxValue := 999999999;
  seSequencia.Value := 1;
  with TButton.Create(Self) do
  begin
    Parent := tsPasso1;
    SetBounds(464,345,260,28);
    Caption := 'Exportar histórico do lote (Excel)';
    OnClick := @HistoricoClick;
  end;
  L := TLabel.Create(Self);
  L.Parent := tsPasso1;
  L.SetBounds(28,388,830,22);
  L.Caption := 'Para numerar por etiqueta, use {SEQ} no texto ou código de barras. Exemplo: PAT-{SEQ}.';

  lblTamanhoTubo := TLabel.Create(Self);
  lblTamanhoTubo.Parent := tsPasso1;
  lblTamanhoTubo.Caption := 'Tamanho da etiqueta (Tubo de Coleta):';
  lblTamanhoTubo.Font.Style := [fsBold];
  lblTamanhoTubo.SetBounds(464, 276, 420, 18);

  cbTamanhoTubo := TComboBox.Create(Self);
  cbTamanhoTubo.Parent := tsPasso1;
  cbTamanhoTubo.Style := csDropDownList;
  cbTamanhoTubo.SetBounds(464, 298, 420, 28);
  cbTamanhoTubo.Items.Add('Padrão Vacutainer (51 x 25 mm)');
  cbTamanhoTubo.Items.Add('Padrão SMS (50 x 30 mm · 3 mm entre etiquetas)');
  cbTamanhoTubo.ItemIndex := 0;
  cbTamanhoTubo.OnChange := @AtualizarInterface;

  cbMetodo := TComboBox.Create(Self);
  cbMetodo.Parent := tsPasso1;
  cbMetodo.Style := csDropDownList;
  cbMetodo.SetBounds(28, 345, 410, 28);
  cbMetodo.Items.Add('Selecione o método da impressora de rolo');
  cbMetodo.Items.Add('Transferência térmica com ribbon instalado');
  cbMetodo.Items.Add('Térmica direta sem ribbon');
  cbMetodo.ItemIndex := 0;
  cbBobina := TComboBox.Create(Self);
  cbBobina.Parent := tsPasso1;
  cbBobina.Style := csDropDownList;
  cbBobina.SetBounds(28, 345, 410, 28);
  cbBobina.Items.Add('Bobina de 58 mm');
  cbBobina.Items.Add('Bobina de 55 mm');
  cbBobina.ItemIndex := 0;
  cbBobina.OnChange := @AtualizarInterface;
  with TButton.Create(Self) do
  begin
    Parent:=tsPasso1;
    Caption:='Diagnosticar impressora';
    SetBounds(28,425,235,32);
    OnClick:=@EstadoClick;
  end;
  with TButton.Create(Self) do
  begin
    Parent:=tsPasso1;
    Caption:='Lotes pendentes / retomar';
    {$ifndef windows}Visible:=False;{$endif}
    SetBounds(280,425,260,32);
    OnClick:=@FilaClick;
  end;

  { ================= PASSO 2: CRUD + Seleção de Itens ================= }
  pnlCrudTopo := TPanel.Create(Self);
  pnlCrudTopo.Parent := tsPasso2;
  pnlCrudTopo.Align := alTop;
  pnlCrudTopo.Height := 252;
  pnlCrudTopo.BevelOuter := bvNone;

  for I := 0 to 7 do
  begin
    lblCampo[I] := TLabel.Create(Self);
    lblCampo[I].Parent := pnlCrudTopo;
    lblCampo[I].SetBounds(14 + (I div 4) * 326, 8 + (I mod 4) * 52, 314, 16);
    edCampo[I] := TEdit.Create(Self);
    edCampo[I].Parent := pnlCrudTopo;
    edCampo[I].SetBounds(14 + (I div 4) * 326, 26 + (I mod 4) * 52, 314, 24);
  end;

  btnGerarEANBalanca := TButton.Create(Self);
  btnGerarEANBalanca.Parent := pnlCrudTopo;
  btnGerarEANBalanca.Caption := 'Calcular EAN-13 Balança (Prefixo 2)';
  btnGerarEANBalanca.SetBounds(14, 218, 240, 26);
  btnGerarEANBalanca.OnClick := @GerarEANBalancaClick;

  btnFotoCracha := TButton.Create(Self);
  btnFotoCracha.Parent := pnlCrudTopo;
  btnFotoCracha.Caption := 'Carregar Foto 3x4...';
  btnFotoCracha.SetBounds(264, 218, 160, 26);
  btnFotoCracha.OnClick := @SelecionarFotoClick;

  chkFotoPB := TCheckBox.Create(Self);
  chkFotoPB.Parent := pnlCrudTopo;
  chkFotoPB.Caption := 'Foto P&B térmica';
  chkFotoPB.Checked := True;
  chkFotoPB.SetBounds(434, 221, 140, 20);

  pnlCrudBotoes := TPanel.Create(Self);
  pnlCrudBotoes.Parent := pnlCrudTopo;
  pnlCrudBotoes.SetBounds(668, 8, 232, 236);
  pnlCrudBotoes.BevelOuter := bvLowered;

  btnCrudNovo := TButton.Create(Self);
  btnCrudNovo.Parent := pnlCrudBotoes;
  btnCrudNovo.Caption := 'Novo';
  btnCrudNovo.SetBounds(12, 10, 208, 30);
  btnCrudNovo.OnClick := @CrudNovoClick;

  btnCrudSalvar := TButton.Create(Self);
  btnCrudSalvar.Parent := pnlCrudBotoes;
  btnCrudSalvar.Caption := 'Salvar';
  btnCrudSalvar.SetBounds(12, 46, 208, 30);
  btnCrudSalvar.OnClick := @CrudSalvarClick;

  btnCrudExcluir := TButton.Create(Self);
  btnCrudExcluir.Parent := pnlCrudBotoes;
  btnCrudExcluir.Caption := 'Excluir';
  btnCrudExcluir.SetBounds(12, 82, 208, 30);
  btnCrudExcluir.OnClick := @CrudExcluirClick;

  btnCrudCancelar := TButton.Create(Self);
  btnCrudCancelar.Parent := pnlCrudBotoes;
  btnCrudCancelar.Caption := 'Cancelar';
  btnCrudCancelar.SetBounds(12, 118, 208, 30);
  btnCrudCancelar.OnClick := @CrudCancelarClick;

  btnCrudAtualizar := TButton.Create(Self);
  btnCrudAtualizar.Parent := pnlCrudBotoes;
  btnCrudAtualizar.Caption := 'Atualizar Lista';
  btnCrudAtualizar.SetBounds(12, 154, 208, 30);
  btnCrudAtualizar.OnClick := @CrudAtualizarClick;

  btnCrudImportar := TButton.Create(Self);
  btnCrudImportar.Parent := pnlCrudBotoes;
  btnCrudImportar.Caption := 'CSV / XLSX';
  btnCrudImportar.SetBounds(12, 194, 100, 28);
  btnCrudImportar.OnClick := @CrudImportarClick;

  btnCrudExportar := TButton.Create(Self);
  btnCrudExportar.Parent := pnlCrudBotoes;
  btnCrudExportar.Caption := 'Exportar CSV';
  btnCrudExportar.SetBounds(120, 194, 100, 28);
  btnCrudExportar.OnClick := @CrudExportarClick;

  pnlCrudGrade := TPanel.Create(Self);
  pnlCrudGrade.Parent := tsPasso2;
  pnlCrudGrade.Align := alClient;
  pnlCrudGrade.BevelOuter := bvNone;

  L := TLabel.Create(Self);
  L.Parent := pnlCrudGrade;
  L.Caption := 'Filtrar / Selecionar itens para impressão (clique em [X] para marcar, duplo clique para alterar):';
  L.Font.Style := [fsBold];
  L.SetBounds(14, 4, 620, 18);

  edFiltroCrud := TEdit.Create(Self);
  edFiltroCrud.Parent := pnlCrudGrade;
  edFiltroCrud.SetBounds(14, 24, 250, 24);
  edFiltroCrud.TextHint := 'Pesquisar (Enter)';
  edFiltroCrud.OnKeyPress := @FiltroCrudKeyPress;

  btnBuscarCrud := TButton.Create(Self);
  btnBuscarCrud.Parent := pnlCrudGrade;
  btnBuscarCrud.Caption := 'Buscar';
  btnBuscarCrud.SetBounds(270, 23, 74, 26);
  btnBuscarCrud.OnClick := @BuscarCrudClick;

  btnMarcarTodos := TButton.Create(Self);
  btnMarcarTodos.Parent := pnlCrudGrade;
  btnMarcarTodos.Caption := 'Marcar Todos';
  btnMarcarTodos.SetBounds(354, 23, 104, 26);
  btnMarcarTodos.OnClick := @MarcarTodosCrudClick;

  btnDesmarcarTodos := TButton.Create(Self);
  btnDesmarcarTodos.Parent := pnlCrudGrade;
  btnDesmarcarTodos.Caption := 'Desmarcar Todos';
  btnDesmarcarTodos.SetBounds(464, 23, 118, 26);
  btnDesmarcarTodos.OnClick := @DesmarcarTodosCrudClick;

  lblContagemCrud := TLabel.Create(Self);
  lblContagemCrud.Parent := pnlCrudGrade;
  lblContagemCrud.Font.Style := [fsBold];
  lblContagemCrud.Font.Color := clNavy;
  lblContagemCrud.SetBounds(592, 27, 308, 18);

  FGrid := TStringGrid.Create(Self);
  FGrid.Parent := pnlCrudGrade;
  FGrid.SetBounds(14, 54, 886, 200);
  FGrid.Anchors := [akLeft, akTop, akRight, akBottom];
  FGrid.Options := [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRowSelect, goColSizing];
  FGrid.FixedCols := 0;
  FGrid.FixedRows := 1;
  FGrid.OnMouseDown := @GridCrudMouseDown;
  FGrid.OnDblClick := @GridCrudDblClick;
  FGrid.OnKeyDown := @GridCrudKeyDown;

  lblModoEmissao := TLabel.Create(Self);
  lblModoEmissao.Parent := tsPasso2;
  lblModoEmissao.Font.Size := 10;
  lblModoEmissao.Font.Style := [fsBold];
  lblModoEmissao.Font.Color := clNavy;
  lblModoEmissao.Caption := 'Modo 1 a 1: preencha os campos acima e clique em "Avançar >" para pré-visualizar e imprimir.';
  lblModoEmissao.SetBounds(14, 276, 880, 24);
  lblModoEmissao.Visible := False;

  { ================= PASSO 3: Preview e Impressão ================= }
  lblResumoPrevia := TLabel.Create(Self);
  lblResumoPrevia.Parent := tsPasso3;
  lblResumoPrevia.Font.Style := [fsBold];
  lblResumoPrevia.SetBounds(16, 12, 880, 20);
  lblResumoPrevia.Caption := 'Pré-visualização dos dados que serão impressos:';

  mmoPrevia := TMemo.Create(Self);
  mmoPrevia.Parent := tsPasso3;
  mmoPrevia.SetBounds(16, 38, 880, 466);
  mmoPrevia.Anchors := [akLeft, akTop, akRight, akBottom];
  mmoPrevia.ReadOnly := True;
  mmoPrevia.ScrollBars := ssBoth;
  mmoPrevia.Font.Name := 'Consolas';
  mmoPrevia.Font.Size := 10;

  pcWizard.ActivePageIndex := 0;
  AtualizarInterface(nil);
  AtualizarWizardUI;
  if IdiomaAtual <> 'pt' then
    TraduzirFormulario(Self);
end;

procedure TfrmEtiquetasSetoriais.ObterValoresBanco(out Valores: TStringArray);
var
  I, Total: Integer;
begin
  if FModelo = msCrachaFuncionario then
    Total := 9
  else
    Total := 8;
  SetLength(Valores, Total);
  for I := 0 to 7 do
    Valores[I] := Trim(edCampo[I].Text);
  if FModelo = msCrachaFuncionario then
    Valores[8] := FCaminhoFoto;
end;

procedure TfrmEtiquetasSetoriais.PopularModelosCompativeis(
  AModo: TModoImpressoraEtiqueta; ModeloAlvo: TModeloEtiquetaSetorial);
var
  M: TModeloEtiquetaSetorial;
  Idx, AlvoIdx, I: Integer;
  Todos: TListaModelosEtiqueta;
  NomeExibicao: string;
  Cfg: TModeloEtiquetaConfig;
begin
  Todos := ListarModelosEtiqueta(GConexaoFinalidade, True);
  SetLength(FModelosCustom, 0);
  cbModeloEtiqueta.Items.BeginUpdate;
  try
    cbModeloEtiqueta.Items.Clear;
    AlvoIdx := 0;
    for M := Low(TModeloEtiquetaSetorial) to High(TModeloEtiquetaSetorial) do
    begin
      if ModeloCompativelComImpressora(AModo, M) then
      begin
        NomeExibicao := NomesModelosSetoriais[M];
        for I := 0 to High(Todos) do
          if SameText(Todos[I].Codigo, 'setorial_' + IntToStr(Ord(M))) then
          begin
            NomeExibicao := Todos[I].Nome;
            Break;
          end;
        Idx := cbModeloEtiqueta.Items.AddObject(NomeExibicao, TObject(PtrInt(Ord(M))));
        if M = ModeloAlvo then
          AlvoIdx := Idx;
      end;
    end;
    for I := 0 to High(Todos) do
    begin
      Cfg := Todos[I];
      if (not Cfg.Sistema) and ((Cfg.TipoImpressora = 3) or (Cfg.TipoImpressora = Ord(AModo))) then
      begin
        Idx := Length(FModelosCustom);
        SetLength(FModelosCustom, Idx + 1);
        FModelosCustom[Idx] := Cfg;
        cbModeloEtiqueta.Items.AddObject(
          Format('%s (%.0fx%.0f mm)', [Cfg.Nome, Cfg.LarguraMM, Cfg.AlturaMM]),
          TObject(PtrInt(1000 + Idx)));
      end;
    end;
    if cbModeloEtiqueta.Items.Count > 0 then
      cbModeloEtiqueta.ItemIndex := AlvoIdx;
  finally
    cbModeloEtiqueta.Items.EndUpdate;
  end;
end;

procedure TfrmEtiquetasSetoriais.SelecionarProtocoloPadrao(AModo: TModoImpressoraEtiqueta);
begin
  if not Assigned(pnlSaida) then Exit;
  { Sugestão inicial; o usuário pode trocar o protocolo no combo. }
  case AModo of
    miZebraRolo: pnlSaida.DefinirProtocolos([ppNative, ppZpl, ppEpl, ppTspl]);
  else
    pnlSaida.DefinirProtocolos([ppNative, ppEscPos]);
  end;
end;

procedure TfrmEtiquetasSetoriais.AtualizarInterface(Sender: TObject);
var
  W, H: Double;
  UsaCrud: Boolean;
  ObjVal: PtrInt;
  DetFimTxt: string;
begin
  FModo := TModoImpressoraEtiqueta(cbModoImpressora.ItemIndex);
  cbMetodo.Visible := FModo = miZebraRolo;
  cbBobina.Visible := FModo = miTermica40Col;
  if Sender = cbModoImpressora then
  begin
    cbMetodo.ItemIndex := 0;
    PopularModelosCompativeis(FModo, FModelo);
    SelecionarProtocoloPadrao(FModo);
  end;
  FModeloCustomAtivo := False;
  FModeloCustomConfig := Default(TModeloEtiquetaConfig);
  if (cbModeloEtiqueta.ItemIndex >= 0) and (cbModeloEtiqueta.ItemIndex < cbModeloEtiqueta.Items.Count) then
  begin
    ObjVal := PtrInt(cbModeloEtiqueta.Items.Objects[cbModeloEtiqueta.ItemIndex]);
    if ObjVal >= 1000 then
    begin
      FModeloCustomAtivo := True;
      FModeloCustomConfig := FModelosCustom[ObjVal - 1000];
      FModelo := msPadraoSMS;
    end
    else
    begin
      FModelo := TModeloEtiquetaSetorial(ObjVal);
      ObterModeloEtiquetaPorCodigo(GConexaoFinalidade, 'setorial_' + IntToStr(Ord(FModelo)), FModeloCustomConfig);
      { O cadastro compartilhado descreve o rolo. Usar a variante da bobina. }
      if (FModo <> miZebraRolo) and (FModeloCustomConfig.TipoImpressora = 3)
        and (FModelo <> msPadraoSMS) then
      begin
        DimensoesPapelSetorial(FModo, FModelo, W, H);
        FModeloCustomConfig.LarguraMM := W;
        FModeloCustomConfig.AlturaMM := H;
        FModeloCustomConfig.TipoMargem := tmeContinuo;
        FModeloCustomConfig.MargemEntreEtiquetasMM := 0;
        FModeloCustomConfig.DeteccaoFimEtiqueta := False;
      end;
    end;
  end;
  if (FModo = miTermica40Col) and (cbBobina.ItemIndex = 1) and
     (not FModeloCustomAtivo) and (FModeloCustomConfig.TipoImpressora in [2,3]) and
     (FModeloCustomConfig.LarguraMM = 58) then FModeloCustomConfig.LarguraMM := 55;
  if (FModo = miTermica40Col) and not FModeloCustomAtivo and
     (FModelo in [msTerm55SacolaDelivery, msTerm55PrecoCorredor,
       msTerm55ComandaCompacta, msTerm55SenhaPortatil]) then
  begin
    if cbBobina.ItemIndex = 0 then
      FModeloCustomConfig.Cabecalho := StringReplace(FModeloCustomConfig.Cabecalho,
        '(55 mm)', '(58 mm)', [rfReplaceAll])
    else
      FModeloCustomConfig.Cabecalho := StringReplace(FModeloCustomConfig.Cabecalho,
        '(58 mm)', '(55 mm)', [rfReplaceAll]);
  end;
  lblTamanhoTubo.Visible := (FModo = miZebraRolo) and (not FModeloCustomAtivo) and (FModelo = msLabTuboColeta);
  cbTamanhoTubo.Visible := lblTamanhoTubo.Visible;
  if not lblTamanhoTubo.Visible then cbTamanhoTubo.ItemIndex := 0;
  DimensoesPapelSetorial(FModo, FModelo, W, H);
  if FModeloCustomConfig.Id > 0 then
  begin
    W := FModeloCustomConfig.LarguraMM;
    H := FModeloCustomConfig.AlturaMM;
  end;
  if (not FModeloCustomAtivo) and (FModelo = msLabTuboColeta) and (cbTamanhoTubo.ItemIndex = 1) then
  begin
    W := 50.0;
    H := 30.0;
  end;
  if FModeloCustomConfig.Id > 0 then
  begin
    if FModeloCustomConfig.DeteccaoFimEtiqueta then DetFimTxt := 'Sim' else DetFimTxt := 'Não';
    lblDimensao.Caption := Format(
      'Dimensão: %.1f x %.1f mm | Margem: %.1f mm (%s) | Fim etq: %s | Picote: %s',
      [W, H, FModeloCustomConfig.MargemEntreEtiquetasMM,
       NomeTipoMargem(FModeloCustomConfig.TipoMargem), DetFimTxt,
       NomeModoPicote(FModeloCustomConfig.ModoPicote)]);
  end
  else if (FModelo = msPadraoSMS) or ((FModelo = msLabTuboColeta) and (cbTamanhoTubo.ItemIndex = 1)) then
    lblDimensao.Caption := Format('Dimensão configurada: %.1f x %.1f mm (gap 3 mm entre etiquetas) | Motor: FortesReport + TAIPOSPrinter', [W, H])
  else
    lblDimensao.Caption := Format('Dimensão configurada: %.1f x %.1f mm | Motor: FortesReport + TAIPOSPrinter', [W, H]);

  btnGerarEANBalanca.Visible := (FModelo = msSupBalancaPadaria);
  btnFotoCracha.Visible := (FModelo in [msCrachaVisitanteHosp, msCrachaFuncionario]);
  chkFotoPB.Visible := btnFotoCracha.Visible;

  UsaCrud := ModeloUsaCrudLista(FModelo);
  FIdEdicao := '';
  if UsaCrud then
  begin
    FSpecValido := ObterTabelaFinalidade(ChaveTabelaSetorial(Ord(FModelo)), FSpec);
    lblModoResumo.Caption := 'Modo: CRUD / Lista de múltiplos itens (Passo 2 terá cadastro, alteração e seleção para impressão).';
  end
  else
  begin
    FSpecValido := False;
    lblModoResumo.Caption := 'Modo: Emissão 1 a 1 (preenchimento direto do item no Passo 2, sem lista CRUD).';
  end;

  pnlCrudBotoes.Visible := UsaCrud;
  pnlCrudGrade.Visible := UsaCrud;
  lblModoEmissao.Visible := not UsaCrud;

  if UsaCrud then
    CarregarTabelaCrud;

  case FModelo of
    msLabTuboColeta:
    begin
      lblCampo[0].Caption := 'Nome do Paciente *';
      lblCampo[1].Caption := 'Data de Nascimento / Idade / Sexo';
      lblCampo[2].Caption := 'Exame / Material (ex.: Hemograma - Sangue EDTA) *';
      lblCampo[3].Caption := 'Tubo / Tampa e Bancada (ex.: Tampa Roxa - Hematologia)';
      lblCampo[4].Caption := 'Data e Hora da Coleta';
      lblCampo[5].Caption := 'Unidade / Leito / Origem';
      lblCampo[6].Caption := 'Observação Clínica (Jejum / Urgência)';
      lblCampo[7].Caption := 'Nº da Amostra / Código de Barras *';
      edCampo[0].Text := 'JOÃO CARLOS MENDES';
      edCampo[1].Text := 'DN: 14/05/1982 (44a) - M';
      edCampo[2].Text := 'HEMOGRAMA + GLICEMIA';
      edCampo[3].Text := 'TUBO EDTA ROXO - BANCADA 01';
      edCampo[4].Text := FormatDateTime('dd/mm/yyyy hh:nn', Now);
      edCampo[5].Text := 'UTI ADULTO - LEITO 04';
      edCampo[6].Text := 'ROTINA / URGENTE';
      edCampo[7].Text := '2026111401';
    end;
    msLabLaminaBiopsia:
    begin
      lblCampo[0].Caption := 'Nº do Bloco / Lâmina *';
      lblCampo[1].Caption := 'Iniciais do Paciente + Prontuário *';
      lblCampo[2].Caption := 'Topografia / Peça Anatômica (ex.: Antro Gástrico)';
      lblCampo[3].Caption := 'Coloração (ex.: H&E / Giemsa)';
      lblCampo[4].Caption := 'Data do Processamento';
      lblCampo[5].Caption := 'Patologista Responsável';
      lblCampo[6].Caption := 'Fragmento / Corte (ex.: Corte 1/3)';
      lblCampo[7].Caption := 'Código Compacto da Lâmina (Barras) *';
      edCampo[0].Text := 'AP-26-04912';
      edCampo[1].Text := 'M.A.S. #9921';
      edCampo[2].Text := 'BIÓPSIA GÁSTRICA (H&E)';
      edCampo[3].Text := 'H&E';
      edCampo[4].Text := FormatDateTime('dd/mm/yyyy', Now);
      edCampo[5].Text := 'DR. ROBERTO';
      edCampo[6].Text := 'CORTE 1/2';
      edCampo[7].Text := '26049121';
    end;
    msLabBolsaSangue:
    begin
      lblCampo[0].Caption := 'Grupo Sanguíneo ABO / Fator Rh em Destaque *';
      lblCampo[1].Caption := 'Hemocomponente (ex.: Concentrado de Hemácias) *';
      lblCampo[2].Caption := 'Volume (ml) e Anticoagulante (CPDA-1 / SAG-M)';
      lblCampo[3].Caption := 'Data da Coleta e Data de Validade *';
      lblCampo[4].Caption := 'Sorologia / Testes Imuno-hematológicos';
      lblCampo[5].Caption := 'Paciente Receptor / Prova Cruzada (se reservada)';
      lblCampo[6].Caption := 'Temperatura de Conservação (ex.: 2°C a 6°C)';
      lblCampo[7].Caption := 'Nº da Bolsa / ISBT (Código de Barras) *';
      edCampo[0].Text := 'TIPO: O POSITIVO (O Rh+)';
      edCampo[1].Text := 'CONCENTRADO DE HEMÁCIAS DESLEUCOCITADO';
      edCampo[2].Text := 'Volume: 310 ml | Solução SAG-M';
      edCampo[3].Text := 'Coleta: 10/11/2026 | Validade: 22/12/2026';
      edCampo[4].Text := 'SOROLOGIA NÃO REAGENTE - LIBERADA';
      edCampo[5].Text := 'RESERVA: CENTRO CIRÚRGICO SALA 02';
      edCampo[6].Text := 'CONSERVAR ENTRE 2°C E 6°C';
      edCampo[7].Text := 'BS2026008914';
    end;
    msLabTransporteBio:
    begin
      lblCampo[0].Caption := 'Classificação ONU / ANVISA *';
      lblCampo[1].Caption := 'Laboratório / Unidade Remetente *';
      lblCampo[2].Caption := 'Laboratório Central / Destinatário *';
      lblCampo[3].Caption := 'Faixa de Temperatura Exigida *';
      lblCampo[4].Caption := 'Quantidade e Tipo de Amostras no Malote';
      lblCampo[5].Caption := 'Responsável pelo Envio e Data/Hora';
      lblCampo[6].Caption := 'Telefone de Emergência 24h';
      lblCampo[7].Caption := 'Código do Malote / Lacre (Código de Barras) *';
      edCampo[0].Text := 'UN 3373 - SUBSTÂNCIA BIOLÓGICA CATEGORIA B';
      edCampo[1].Text := 'POSTO DE COLETA UNIDADE NORTE';
      edCampo[2].Text := 'LABORATÓRIO CENTRAL DE ANÁLISES CLÍNICAS';
      edCampo[3].Text := 'REFRIGERADO: 2°C A 8°C (GELO RECICLÁVEL)';
      edCampo[4].Text := '24 TUBOS (SORO / EDTA / CITRATO)';
      edCampo[5].Text := 'Envio: ' + FormatDateTime('dd/mm/yyyy hh:nn', Now);
      edCampo[6].Text := 'EMERGÊNCIA: 0800-770-3373';
      edCampo[7].Text := 'MAL2026111409';
    end;
    msMedAvulsoPosologia:
    begin
      lblCampo[0].Caption := 'Medicamento + Concentração *';
      lblCampo[1].Caption := 'Nome do Paciente';
      lblCampo[2].Caption := 'Posologia / Instrução de Uso *';
      lblCampo[3].Caption := 'Horários Sugeridos da Medicação';
      lblCampo[4].Caption := 'Lote e Data de Validade';
      lblCampo[5].Caption := 'Advertências / Conservação';
      lblCampo[6].Caption := 'Farmacêutico Responsável (CRF)';
      lblCampo[7].Caption := 'Código de Barras / EAN do Medicamento';
      edCampo[0].Text := 'DIPIRONA MONOIDRATADA 500MG';
      edCampo[1].Text := 'Paciente: ANA PAULA RIBEIRO';
      edCampo[2].Text := 'Tomar 01 comprimido de 6 em 6 horas se dor ou febre';
      edCampo[3].Text := 'Horários: 06:00 - 12:00 - 18:00 - 00:00';
      edCampo[4].Text := 'Lote: DP9021 | Validade: 08/2028';
      edCampo[5].Text := 'Conservar em temp. ambiente (15°C a 30°C)';
      edCampo[6].Text := 'Farm. Resp.: Dra. Camila - CRF/SP 44512';
      edCampo[7].Text := '7891058001234';
    end;
    msMedFracionamento:
    begin
      lblCampo[0].Caption := 'Princípio Ativo (DCB) + Dose *';
      lblCampo[1].Caption := 'Forma Farmacêutica e Via (ex.: Comp. - Via Oral) *';
      lblCampo[2].Caption := 'Lote Original e Fabricante *';
      lblCampo[3].Caption := 'Validade após Fracionamento *';
      lblCampo[4].Caption := 'Classificação / Alerta (ex.: ALTA VIGILÂNCIA - MAV)';
      lblCampo[5].Caption := 'Farmácia / Responsável pela Unitarização';
      lblCampo[6].Caption := 'Registro MS / ANVISA';
      lblCampo[7].Caption := 'Código Unitário de Rastreabilidade (Barras) *';
      edCampo[0].Text := 'CLORIDRATO DE TRAMADOL 50MG';
      edCampo[1].Text := 'CÁPSULA - VIA ORAL';
      edCampo[2].Text := 'Lote: TR4410 - Lab. Genérico';
      edCampo[3].Text := 'Val. Frac.: 05/2027';
      edCampo[4].Text := 'ALERTA: MEDICAMENTO CONTROLADO';
      edCampo[5].Text := 'FARMÁCIA HOSPITALAR CENTRAL';
      edCampo[6].Text := 'MS: 1.0235.0881';
      edCampo[7].Text := '000501234599';
    end;
    msMedSoroInfusao:
    begin
      lblCampo[0].Caption := 'Nome do Paciente + Prontuário *';
      lblCampo[1].Caption := 'Unidade / Quarto / Leito *';
      lblCampo[2].Caption := 'Solução Base (ex.: Soro Fisiológico 0,9% 500ml) *';
      lblCampo[3].Caption := 'Aditivos / Medicamentos Diluídos';
      lblCampo[4].Caption := 'Velocidade de Infusão / Gotejamento (ml/h ou gts/min) *';
      lblCampo[5].Caption := 'Início e Término Previsto da Infusão';
      lblCampo[6].Caption := 'Preparado por (COREN) / Prescritor (CRM)';
      lblCampo[7].Caption := 'Código da Prescrição / Checagem Beira-Leito *';
      edCampo[0].Text := 'PACIENTE: JOSÉ ROBERTO ALMEIDA (#45901)';
      edCampo[1].Text := 'INTERNAÇÃO 3º ANDAR - QUARTO 312 - LEITO A';
      edCampo[2].Text := 'SORO FISIOLÓGICO 0,9% - 500 ML';
      edCampo[3].Text := '+ KCl 19,1% (10ml) + NaCl 20% (10ml)';
      edCampo[4].Text := 'VAZÃO: 62,5 ml/h (Bomba de Infusão - 8 horas)';
      edCampo[5].Text := 'Início: 14:00h  |  Término: 22:00h';
      edCampo[6].Text := 'Enf. Marcos (COREN 192831)';
      edCampo[7].Text := 'PRESC20269912';
    end;
    msSupGondolaKg:
    begin
      lblCampo[0].Caption := 'Descrição do Produto na Gôndola *';
      lblCampo[1].Caption := 'Marca / Categoria / Embalagem';
      lblCampo[2].Caption := 'Preço de Venda em Destaque *';
      lblCampo[3].Caption := 'Preço por Quilo / Litro / 100g (Lei de Precificação) *';
      lblCampo[4].Caption := 'Preço Atacado / Clube (Opcional)';
      lblCampo[5].Caption := 'Código Interno (PLU) e Data';
      lblCampo[6].Caption := 'Corredor / Prateleira / Fornecedor';
      lblCampo[7].Caption := 'Código de Barras EAN-13 *';
      edCampo[0].Text := 'AZEITE DE OLIVA EXTRA VIRGEM 500ML';
      edCampo[1].Text := 'Importado - Acidez máx. 0,5%';
      edCampo[2].Text := 'POR: R$ 34,90';
      edCampo[3].Text := 'Preço por Litro: R$ 69,80 / L';
      edCampo[4].Text := 'Leve 3+ un. por R$ 32,90 cada';
      edCampo[5].Text := 'PLU: 04512 | ' + FormatDateTime('dd/mm/yyyy', Now);
      edCampo[6].Text := 'CORREDOR 04 - MERCEARIA';
      edCampo[7].Text := '7894900011517';
    end;
    msSupBalancaPadaria:
    begin
      lblCampo[0].Caption := 'Produto (Padaria / Açougue / Frios / Hortifruti) *';
      lblCampo[1].Caption := 'Código PLU (5 dígitos p/ EAN de Balança) *';
      lblCampo[2].Caption := 'Peso Líquido (kg) e Preço por Kg';
      lblCampo[3].Caption := 'Valor Total a Pagar (R$) *';
      lblCampo[4].Caption := 'Data de Embalagem e Data de Validade *';
      lblCampo[5].Caption := 'Ingredientes / Alergênicos Obrigatórios';
      lblCampo[6].Caption := 'Conservação (ex.: Manter resfriado até 7°C)';
      lblCampo[7].Caption := 'Código EAN-13 de Balança (Prefixo 2) *';
      edCampo[0].Text := 'PÃO FRANCÊS / QUEIJO PRATO FATIADO';
      edCampo[1].Text := '00145';
      edCampo[2].Text := 'Peso: 0,350 kg   x   R$ 49,90/kg';
      edCampo[3].Text := 'TOTAL: R$ 17,47';
      edCampo[4].Text := 'Emb.: ' + FormatDateTime('dd/mm/yyyy', Now) + ' | Val.: ' + FormatDateTime('dd/mm/yyyy', Now + 5);
      edCampo[5].Text := 'ALÉRGICOS: CONTÉM DERIVADOS DE LEITE E TRIGO. CONTÉM GLÚTEN.';
      edCampo[6].Text := 'Manter resfriado de 2°C a 8°C';
      edCampo[7].Text := CalcularEAN13Balanca('00145', 17.47);
    end;
    msSupValidadeANVISA:
    begin
      lblCampo[0].Caption := 'Alimento / Insumo Manipulado ou Aberto *';
      lblCampo[1].Caption := 'Data e Hora da Abertura / Manipulação *';
      lblCampo[2].Caption := 'Data e Hora Limite de Validade *';
      lblCampo[3].Caption := 'Método de Conservação (Refrigerado / Congelado / Ambiente) *';
      lblCampo[4].Caption := 'Setor (Padaria, Rotisseria, Nutrição Hospitalar)';
      lblCampo[5].Caption := 'Responsável pela Manipulação *';
      lblCampo[6].Caption := 'Lote Original / SIF';
      lblCampo[7].Caption := 'Código de Controle Interno (Barras)';
      edCampo[0].Text := 'MOLHO DE TOMATE ARTESANAL (ABERTO)';
      edCampo[1].Text := 'Abertura: ' + FormatDateTime('dd/mm/yyyy hh:nn', Now);
      edCampo[2].Text := 'VALIDADE: ' + FormatDateTime('dd/mm/yyyy hh:nn', Now + 3);
      edCampo[3].Text := 'REFRIGERADO ATÉ 4°C (RDC 216 ANVISA)';
      edCampo[4].Text := 'COZINHA CENTRAL / PADARIA';
      edCampo[5].Text := 'Resp.: FERNANDA LIMA';
      edCampo[6].Text := 'Lote Orig.: L202699';
      edCampo[7].Text := 'VAL20261117';
    end;
    msEnvioDespachoVolumes:
    begin
      lblCampo[0].Caption := 'Destinatário / Cliente / Filial *';
      lblCampo[1].Caption := 'Endereço Completo de Entrega *';
      lblCampo[2].Caption := 'Bairro, Cidade / UF e CEP *';
      lblCampo[3].Caption := 'Remetente / Centro de Distribuição *';
      lblCampo[4].Caption := 'Nota Fiscal, Pedido e Transportadora / Rota';
      lblCampo[5].Caption := 'Volume Atual / Total de Volumes *';
      lblCampo[6].Caption := 'Cuidados no Transporte (Frágil / Termolábil / Perecível)';
      lblCampo[7].Caption := 'Código da Remessa / Chave NF (Código de Barras) *';
      edCampo[0].Text := 'DEST.: SUPERMERCADO & FARMÁCIA CENTRAL LTDA';
      edCampo[1].Text := 'AV. BRASIL, 2500 - GALPÃO 03 - DISTRITO INDUSTRIAL';
      edCampo[2].Text := 'CEP: 14000-000 - RIBEIRÃO PRETO / SP';
      edCampo[3].Text := 'REM.: ' + FSetMain.EMPRESA;
      edCampo[4].Text := 'NF: 0098412 | Pedido: #77410 | Rota: Expresso Sul';
      edCampo[5].Text := 'VOLUME: 1/1';
      edCampo[6].Text := 'ATENÇÃO: CARGA FRÁGIL - NÃO EMPILHAR MAIS DE 4 CAIXAS';
      edCampo[7].Text := 'REM20260098412';
    end;
    msCrachaVisitanteHosp:
    begin
      lblCampo[0].Caption := 'Tipo de Credencial * (VISITANTE / ACOMPANHANTE / PRESTADOR)';
      lblCampo[1].Caption := 'Nome Completo do Visitante / Acompanhante *';
      lblCampo[2].Caption := 'Documento (CPF / RG) e Telefone';
      lblCampo[3].Caption := 'Paciente Visitado *';
      lblCampo[4].Caption := 'Unidade / Ala / Quarto / Leito Autorizado *';
      lblCampo[5].Caption := 'Data e Hora de Entrada / Validade';
      lblCampo[6].Caption := 'Portaria / Recepcionista';
      lblCampo[7].Caption := 'Código da Credencial para Baixa na Saída (Barras) *';
      edCampo[0].Text := 'ACOMPANHANTE HOSPITALAR';
      edCampo[1].Text := 'LUCIA HELENA DE OLIVEIRA';
      edCampo[2].Text := 'RG: 22.333.444-5';
      edCampo[3].Text := 'Paciente: PEDRO HENRIQUE DE OLIVEIRA';
      edCampo[4].Text := 'ALA PEDIÁTRICA - QUARTO 205 - LEITO 01';
      edCampo[5].Text := 'Entrada: ' + FormatDateTime('dd/mm/yyyy hh:nn', Now);
      edCampo[6].Text := 'Portaria Principal - Turno Diurno';
      edCampo[7].Text := 'ACOMP20262051';
    end;
    msCrachaFuncionario:
    begin
      lblCampo[0].Caption := 'Nome da Empresa / Hospital / Supermercado *';
      lblCampo[1].Caption := 'Nome de Guerra (em destaque no Crachá) *';
      lblCampo[2].Caption := 'Cargo / Função *';
      lblCampo[3].Caption := 'Nome Completo do Colaborador';
      lblCampo[4].Caption := 'Setor / Matrícula / Registro Profissional (CRM/COREN/CRF)';
      lblCampo[5].Caption := 'Tipo Sanguíneo / Admissão';
      lblCampo[6].Caption := 'Nível de Acesso';
      lblCampo[7].Caption := 'Matrícula / Crachá PDV (Código de Barras) *';
      edCampo[0].Text := 'REDE SAÚDE & SUPERMERCADOS';
      edCampo[1].Text := 'DR. RAFAEL / OPERADOR 01';
      edCampo[2].Text := 'FARMACÊUTICO / SUPERVISOR';
      edCampo[3].Text := 'Rafael Augusto Martins';
      edCampo[4].Text := 'Matrícula: 004821 | Setor: Atendimento';
      edCampo[5].Text := 'Admissão: 01/02/2024';
      edCampo[6].Text := 'ACESSO AUTORIZADO';
      edCampo[7].Text := 'MAT004821';
    end;
    msEnvioML150x100:
    begin
      lblCampo[0].Caption := 'Destinatário / Comprador *';
      lblCampo[1].Caption := 'Endereço Completo (Rua, Nº, Complemento) *';
      lblCampo[2].Caption := 'Bairro, Cidade / UF e CEP *';
      lblCampo[3].Caption := 'Remetente / Loja *';
      lblCampo[4].Caption := 'Venda / Pedido / NF / Volume';
      lblCampo[5].Caption := 'Transportadora / Modalidade / Rota';
      lblCampo[6].Caption := 'Observação / Conteúdo';
      lblCampo[7].Caption := 'Código de Rastreio / Etiqueta (Barras) *';
      edCampo[0].Text := 'CARLOS EDUARDO SILVA';
      edCampo[1].Text := 'RUA DAS FLORES, 450 - SALA 12';
      edCampo[2].Text := 'CENTRO - SÃO PAULO / SP - CEP: 01001-000';
      if FSetMain.EMPRESA <> '' then
        edCampo[3].Text := FSetMain.EMPRESA
      else
        edCampo[3].Text := 'LOJA MODELO E-COMMERCE';
      edCampo[4].Text := 'Venda #200000918273 | NF: 004512 | Vol: 1/1';
      edCampo[5].Text := 'ENVIO RÁPIDO · ROTA SP-04';
      edCampo[6].Text := 'Conteúdo: Mercadoria Comercial';
      edCampo[7].Text := 'ML4829103948BR';
    end;
    msRibbonPatrimonio:
    begin
      lblCampo[0].Caption := 'Empresa / Instituição *';
      lblCampo[1].Caption := 'Descrição do Bem / Equipamento *';
      lblCampo[2].Caption := 'Setor / Localização';
      lblCampo[3].Caption := 'Responsável / Centro de Custo';
      lblCampo[4].Caption := 'Nº Série / Nota Fiscal';
      lblCampo[5].Caption := 'Data de Aquisição / Tombamento';
      lblCampo[6].Caption := 'Observação / Garantia';
      lblCampo[7].Caption := 'Nº do Patrimônio (Barras) *';
      if FSetMain.EMPRESA <> '' then
        edCampo[0].Text := FSetMain.EMPRESA
      else
        edCampo[0].Text := 'EMPRESA / ATIVO IMOBILIZADO';
      edCampo[1].Text := 'NOTEBOOK CORPORATIVO I7 16GB';
      edCampo[2].Text := 'TECNOLOGIA DA INFORMAÇÃO';
      edCampo[3].Text := 'CC 104 - INFRAESTRUTURA';
      edCampo[4].Text := 'SN: BR992014X | NF 1102';
      edCampo[5].Text := FormatDateTime('dd/mm/yyyy', Now);
      edCampo[6].Text := 'RIBBON RESINA - NÃO REMOVER';
      edCampo[7].Text := 'PAT001492';
    end;
    msTerm80ComandaPedido:
    begin
      lblCampo[0].Caption := 'Nº do Pedido / Mesa / Comanda *';
      lblCampo[1].Caption := 'Cliente / Atendente';
      lblCampo[2].Caption := 'Itens / Quantidades *';
      lblCampo[3].Caption := 'Adicionais / Observações de Preparo';
      lblCampo[4].Caption := 'Setor (Cozinha / Copa / Balcão)';
      lblCampo[5].Caption := 'Data e Hora do Pedido';
      lblCampo[6].Caption := 'Consumo Local / Viagem / Entrega';
      lblCampo[7].Caption := 'Código da Comanda (Barras)';
      edCampo[0].Text := 'COMANDA #048 - MESA 12';
      edCampo[1].Text := 'Cliente: MARIANA | Garçom: Lucas';
      edCampo[2].Text := '2x X-SALADA ARTESANAL + 1x SUCO LARANJA';
      edCampo[3].Text := 'OBS: SEM CEBOLA / GELO E LIMÃO';
      edCampo[4].Text := 'COZINHA QUENTE';
      edCampo[5].Text := FormatDateTime('dd/mm/yyyy hh:nn', Now);
      edCampo[6].Text := 'CONSUMO NO LOCAL';
      edCampo[7].Text := 'CMD00048';
    end;
    msTerm80SenhaAtendimento:
    begin
      lblCampo[0].Caption := 'Estabelecimento / Unidade *';
      lblCampo[1].Caption := 'Tipo de Atendimento *';
      lblCampo[2].Caption := 'Número da Senha *';
      lblCampo[3].Caption := 'Setor / Guichê';
      lblCampo[4].Caption := 'Data e Hora da Emissão';
      lblCampo[5].Caption := 'Observação / Fila';
      lblCampo[6].Caption := 'Orientação ao Usuário';
      lblCampo[7].Caption := 'Código de Chamada (Barras)';
      edCampo[0].Text := 'ATENDIMENTO AO CLIENTE / RECEPÇÃO';
      edCampo[1].Text := 'ATENDIMENTO PREFERENCIAL';
      edCampo[2].Text := 'SENHA: P-014';
      edCampo[3].Text := 'GUICHÊ 01 A 04 - TRIAGEM';
      edCampo[4].Text := FormatDateTime('dd/mm/yyyy hh:nn', Now);
      edCampo[5].Text := 'Aguarde ser chamado no painel';
      edCampo[6].Text := 'Tenha seu documento em mãos';
      edCampo[7].Text := 'SENHAP014';
    end;
    msTerm55SacolaDelivery:
    begin
      lblCampo[0].Caption := 'Loja / Restaurante *';
      lblCampo[1].Caption := 'Nome do Cliente *';
      lblCampo[2].Caption := 'Endereço / Referência *';
      lblCampo[3].Caption := 'Telefone / WhatsApp';
      lblCampo[4].Caption := 'Pedido / Volumes';
      lblCampo[5].Caption := 'Pagamento / Troco';
      lblCampo[6].Caption := 'Observação de Entrega';
      lblCampo[7].Caption := 'Código do Pedido (Barras)';
      edCampo[0].Text := 'DELIVERY EXPRESSO';
      edCampo[1].Text := 'CLIENTE: BRUNO OLIVEIRA';
      edCampo[2].Text := 'RUA SETE DE SETEMBRO, 89 - AP 21';
      edCampo[3].Text := 'FONE: (16) 99999-0000';
      edCampo[4].Text := 'PEDIDO #908 | SACOLA 1/1';
      edCampo[5].Text := 'PAGO ONLINE - NÃO COBRAR';
      edCampo[6].Text := 'ENTREGAR NA PORTARIA';
      edCampo[7].Text := 'DEL00908';
    end;
    msTerm55PrecoCorredor:
    begin
      lblCampo[0].Caption := 'Descrição Curta do Produto *';
      lblCampo[1].Caption := 'Unidade / Embalagem';
      lblCampo[2].Caption := 'Preço de Venda *';
      lblCampo[3].Caption := 'Preço Promocional / Clube';
      lblCampo[4].Caption := 'Validade da Oferta';
      lblCampo[5].Caption := 'Corredor / Seção';
      lblCampo[6].Caption := 'Código Interno / PLU';
      lblCampo[7].Caption := 'Código de Barras *';
      edCampo[0].Text := 'ARROZ TIPO 1 5KG';
      edCampo[1].Text := 'PACOTE 5 KG';
      edCampo[2].Text := 'R$ 26,90';
      edCampo[3].Text := 'CLUBE: R$ 23,90';
      edCampo[4].Text := 'OFERTA HOJE';
      edCampo[5].Text := 'CORREDOR 02';
      edCampo[6].Text := 'PLU 01204';
      edCampo[7].Text := '7891234500120';
    end;
    msTerm55ComandaCompacta:
    begin
      lblCampo[0].Caption := 'Nº da Comanda / Mesa *';
      lblCampo[1].Caption := 'Cliente';
      lblCampo[2].Caption := 'Itens / Observação *';
      lblCampo[3].Caption := 'Atendente';
      lblCampo[4].Caption := 'Data e Hora';
      lblCampo[5].Caption := 'Total / Status';
      lblCampo[6].Caption := 'Balcão / Mesa';
      lblCampo[7].Caption := 'Código da Comanda (Barras)';
      edCampo[0].Text := 'MESA 05 · #112';
      edCampo[1].Text := 'Cliente: Paulo';
      edCampo[2].Text := '1x Café Expresso + 2x Pão de Queijo';
      edCampo[3].Text := 'Atend.: Carla';
      edCampo[4].Text := FormatDateTime('dd/mm hh:nn', Now);
      edCampo[5].Text := 'TOTAL: R$ 18,50';
      edCampo[6].Text := 'BALCÃO';
      edCampo[7].Text := 'M05112';
    end;
    msTerm55SenhaPortatil:
    begin
      lblCampo[0].Caption := 'Unidade / Evento *';
      lblCampo[1].Caption := 'Senha / Ticket *';
      lblCampo[2].Caption := 'Categoria';
      lblCampo[3].Caption := 'Setor / Sala';
      lblCampo[4].Caption := 'Data e Hora';
      lblCampo[5].Caption := 'Observação';
      lblCampo[6].Caption := 'Validade';
      lblCampo[7].Caption := 'Código do Ticket (Barras)';
      edCampo[0].Text := 'PORTARIA / RECEPÇÃO';
      edCampo[1].Text := 'TICKET Nº 042';
      edCampo[2].Text := 'ATENDIMENTO GERAL';
      edCampo[3].Text := 'SALA 02';
      edCampo[4].Text := FormatDateTime('dd/mm/yyyy hh:nn', Now);
      edCampo[5].Text := 'Apresentar na entrada';
      edCampo[6].Text := 'Válido hoje';
      edCampo[7].Text := 'TCK0042';
    end;
    msPadraoSMS:
    begin
      lblCampo[0].Caption := 'Nome do Paciente *';
      lblCampo[1].Caption := 'Data de Nascimento / Idade / Sexo';
      lblCampo[2].Caption := 'Exame / Material (ex.: Hemograma - Sangue EDTA) *';
      lblCampo[3].Caption := 'Tubo / Tampa e Bancada (ex.: Tampa Roxa - Hematologia)';
      lblCampo[4].Caption := 'Data e Hora da Coleta';
      lblCampo[5].Caption := 'Unidade / Leito / Origem';
      lblCampo[6].Caption := 'Observação Clínica (Jejum / Urgência)';
      lblCampo[7].Caption := 'Nº da Amostra / Código de Barras *';
      edCampo[0].Text := 'JOÃO CARLOS MENDES';
      edCampo[1].Text := 'DN: 14/05/1982 (44a) - M';
      edCampo[2].Text := 'HEMOGRAMA + GLICEMIA';
      edCampo[3].Text := 'TUBO EDTA ROXO - BANCADA 01';
      edCampo[4].Text := FormatDateTime('dd/mm/yyyy hh:nn', Now);
      edCampo[5].Text := 'UTI ADULTO - LEITO 04';
      edCampo[6].Text := 'PADRÃO SMS 50x30 (GAP 3mm)';
      edCampo[7].Text := '2026111401';
    end;
  end;
end;

procedure TfrmEtiquetasSetoriais.GerarEANBalancaClick(Sender: TObject);
var
  ValorTexto: string;
  ValorNum: Double;
begin
  ValorTexto := StringReplace(edCampo[3].Text, 'TOTAL:', '', [rfReplaceAll, rfIgnoreCase]);
  ValorTexto := StringReplace(ValorTexto, 'R$', '', [rfReplaceAll, rfIgnoreCase]);
  ValorTexto := StringReplace(Trim(ValorTexto), ',', '.', [rfReplaceAll]);
  ValorNum := StrToFloatDef(ValorTexto, 10.00);
  edCampo[7].Text := CalcularEAN13Balanca(edCampo[1].Text, ValorNum);
  ShowMessage('Código EAN-13 de Balança calculado com dígito verificador: ' + edCampo[7].Text);
end;

procedure TfrmEtiquetasSetoriais.SelecionarFotoClick(Sender: TObject);
var
  Dlg: TOpenPictureDialog;
begin
  Dlg := TOpenPictureDialog.Create(Self);
  try
    if EscolherImagem(Dlg) then
    begin
      FCaminhoFoto := Dlg.FileName;
      ShowMessage('Foto selecionada para o crachá: ' + ExtractFileName(FCaminhoFoto));
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TfrmEtiquetasSetoriais.ImprimirItemGrafico(AModelo: TModeloEtiquetaSetorial;
  const C: TCamposSetoriais; const Foto: string; ApenasPrevia: Boolean);
var
  R: TRLReport;
  WC, HC, MC: Double;
  CabC: string;
begin
  WC := 0;
  HC := 0;
  MC := 0;
  CabC := '';
  if FModeloCustomConfig.Id > 0 then
  begin
    WC := FModeloCustomConfig.LarguraMM;
    HC := FModeloCustomConfig.AlturaMM;
    MC := FModeloCustomConfig.MargemEntreEtiquetasMM;
    CabC := FModeloCustomConfig.Cabecalho;
  end;
  if (not FModeloCustomAtivo) and (AModelo = msLabTuboColeta) and (cbTamanhoTubo.ItemIndex = 1) then
  begin
    WC := 50.0;
    HC := 30.0;
    MC := 3.0;
  end;
  R := CriarRelatorioSetorial(Self, FModo, AModelo, C, Foto, chkFotoPB.Checked, WC, HC, MC, CabC);
  try
    R.PrintDialog := False;
    if ApenasPrevia then
      R.PreviewModal
    else
      R.Print;
  finally
    R.Free;
  end;
end;

function ComandosRolo(Protocolo: TPrinterProtocol; const Cfg: TModeloEtiquetaConfig;
  const Dados: TCamposSetoriais; Primeiro: Boolean; DPI: Integer = 203): string;
var
  D: TIMP_ELGINL42DT;
  K: Integer;
  Inicio, Titulo: string;
  FS: TFormatSettings;

  function Campo(const Valor: string): string;
  var Ch: Char;
  begin
    Result := Trim(Valor);
    for Ch in Result do
      if (Ord(Ch) < 32) or ((Protocolo = ppZpl) and (Ch in ['^','~'])) or
         ((Protocolo <> ppZpl) and (Ch = '"')) then
        raise Exception.Create('Campo incompatível com o protocolo direto. Use o driver Windows.');
  end;

begin
  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';
  D := TIMP_ELGINL42DT.Create;
  try
    D.Protocol := Protocolo;
    Inicio := D.InitPrint;
    { OpenConnection já enviou o início da primeira etiqueta. }
    if Primeiro then Result := '' else Result := Inicio;
    if Protocolo = ppTspl then
    begin
      Result := 'SIZE ' + FloatToStr(Cfg.LarguraMM, FS) + ' mm,' +
        FloatToStr(Cfg.AlturaMM, FS) + ' mm'#13#10;
      case Cfg.TipoMargem of
        tmeMarcaPreta: Result := Result + 'BLINE ' + FloatToStr(Cfg.MargemEntreEtiquetasMM, FS) + ' mm,0 mm';
        tmeGap: Result := Result + 'GAP ' + FloatToStr(Cfg.MargemEntreEtiquetasMM, FS) + ' mm,0 mm';
        else Result := Result + 'GAP 0,0';
      end;
      Result := Result + #13#10'CLS'#13#10;
    end;
    if Protocolo = ppZpl then
    begin
      Inicio := GerarComandoSetupZPL(Cfg,DPI);
      Result := Result + Copy(Inicio, 4, Length(Inicio)-6);
    end;
    Titulo := Trim(Cfg.Cabecalho);
    if Titulo = '' then Titulo := Cfg.Nome;
    Result := Result + D.LineText(Campo(Titulo));
    for K := 0 to 6 do
      if Trim(Dados[K]) <> '' then Result := Result + D.LineText(Campo(Dados[K]));
    if Trim(Dados[7]) <> '' then
      Result := Result + D.Barra1D(Campo(Dados[7]), 65, 2, 2);
    { Nestes protocolos Guilhotina fecha o formato mesmo sem corte físico. }
    Result := Result + D.Guilhotina;
  finally
    D.Free;
  end;
end;

procedure TfrmEtiquetasSetoriais.ImprimirLotePOS(AModelo: TModeloEtiquetaSetorial;
  Modo: TModoImpressoraEtiqueta; const Itens: array of TCamposSetoriais);
var
  PosPrinter: TAIPOSPrinter;
  I, J, TotalVol: Integer;
  LinhaVol: string;
  Cfg: TModeloEtiquetaConfig;

  procedure Conferir(Ok: Boolean);
  begin
    if not Ok then
      raise Exception.CreateFmt('Falha no item %d de %d. Confira a fila antes de repetir. %s',
        [I+1, TotalVol, PosPrinter.LastError]);
  end;

begin
  TotalVol := Length(Itens);
  if TotalVol = 0 then Exit;

  PosPrinter := TAIPOSPrinter.Create(Self);
  try
    case Modo of
      miZebraRolo:
      begin
        PosPrinter.PrinterModel := pmElginL42DT;
        PosPrinter.Protocol := ppZpl;
      end;
      miTermica80Col:
      begin
        PosPrinter.PrinterModel := pmElginI9;
        PosPrinter.Protocol := ppEscPos;
      end;
      miTermica40Col:
      begin
        PosPrinter.PrinterModel := pmQR203;
        PosPrinter.Protocol := ppEscPos;
      end;
    end;

    { Protocolo e parâmetros vêm do Passo 1 (painel de saída): serial, rede
      ou Padrão Windows (ppNative, impressora instalada escolhida). }
    if not pnlSaida.Validar then raise Exception.Create('Confira os dados de conexão.');
    pnlSaida.ConfigurarPOS(PosPrinter);

    Cfg := FModeloCustomConfig;
    if Cfg.Id <= 0 then
    begin
      DimensoesPapelSetorial(Modo, AModelo, Cfg.LarguraMM, Cfg.AlturaMM);
      Cfg.Nome := NomesModelosSetoriais[AModelo];
    end;
    if (not FModeloCustomAtivo) and (AModelo = msLabTuboColeta) and
      (cbTamanhoTubo.ItemIndex = 1) then
    begin
      Cfg.LarguraMM := 50;
      Cfg.AlturaMM := 30;
    end;
    if Modo = miZebraRolo then
      for I := 0 to TotalVol - 1 do
        ComandosRolo(PosPrinter.Protocol, Cfg, Itens[I], I = 0, FPlano.DPI)
    else
      for I:=0 to TotalVol-1 do
        for J:=0 to 7 do
          if (Pos(#27,Itens[I][J])>0) or (Pos(#29,Itens[I][J])>0) or (Pos(#0,Itens[I][J])>0) then
            raise Exception.Create('Campo contém controle ESC/POS inválido.');
    if not PosPrinter.OpenConnection then
    begin
      raise Exception.Create('Conexão indisponível. ' + PosPrinter.LastError);
    end;

    try
      I := 0;
      Conferir(PosPrinter.LastError = '');
      for I := 0 to TotalVol - 1 do
      begin
        if Modo = miZebraRolo then
        begin
          Conferir(PosPrinter.SendRawString(ComandosRolo(PosPrinter.Protocol,
            Cfg, Itens[I], I = 0, FPlano.DPI)));
          Continue;
        end;
        Conferir(PosPrinter.AlignCenter);
        Conferir(PosPrinter.SetBold(True));
        if Trim(Cfg.Cabecalho) <> '' then
          Conferir(PosPrinter.PrintTextLine(Cfg.Cabecalho))
        else
          Conferir(PosPrinter.PrintTextLine(NomesModelosSetoriais[AModelo]));
        Conferir(PosPrinter.SetBold(False));
        Conferir(PosPrinter.AlignLeft);
        for J := 0 to 6 do
        begin
          if Trim(Itens[I][J]) <> '' then
          begin
            if (AModelo = msEnvioDespachoVolumes) and (J = 5) and (TotalVol > 1) then
            begin
              LinhaVol := Trim(Itens[I][J]);
              Conferir(PosPrinter.SetBold(True));
              Conferir(PosPrinter.PrintTextLine(LinhaVol));
              Conferir(PosPrinter.SetBold(False));
            end
            else
              Conferir(PosPrinter.PrintTextLine(Trim(Itens[I][J])));
          end;
        end;
        if Trim(Itens[I][7]) <> '' then
        begin
          Conferir(PosPrinter.AlignCenter);
          Conferir(PosPrinter.PrintBarcode(Trim(Itens[I][7]), 65, 2, 2));
        end;
        Conferir(PosPrinter.PrintTextLine(''));
        if FModeloCustomConfig.Id > 0 then
        begin
          case FModeloCustomConfig.ModoPicote of
            mpPicotePorEtiqueta: Conferir(PosPrinter.CutPaper);
            mpPicoteFinalLote:   if I = TotalVol - 1 then Conferir(PosPrinter.CutPaper);
          end;
        end;
      end;
    finally
      PosPrinter.CloseConnection;
    end;

  finally
    PosPrinter.Free;
  end;
end;

procedure TfrmEtiquetasSetoriais.AtualizarWizardUI;
var
  Passo: Integer;
begin
  Passo := pcWizard.ActivePageIndex;
  lblIndicador.Caption := Format('%d / 3', [Passo + 1]);
  btnVoltar.Enabled := Passo > 0;
  btnAvancar.Visible := Passo < 2;
  btnPreviaGrafica.Visible := Passo = 2;
  btnImprimirGrafico.Visible := (Passo = 2) and (pnlSaida.Protocolo = ppNative);
  btnImprimirPOS.Visible := (Passo = 2) and (pnlSaida.Protocolo <> ppNative);

  case Passo of
    0:
    begin
      lblPassoTitulo.Caption := 'Passo 1 de 3 — Impressora e Tamanho da Etiqueta';
      lblPassoSub.Caption := 'Selecione o tipo de impressora, o modelo/tamanho da etiqueta e a quantidade de cópias.';
    end;
    1:
    begin
      lblPassoTitulo.Caption := 'Passo 2 de 3 — Dados, Cadastro (CRUD) e Seleção de Itens';
      if ModeloUsaCrudLista(FModelo) then
        lblPassoSub.Caption := 'Cadastre, altere ou exclua registros e marque [X] os itens que serão impressos.'
      else
        lblPassoSub.Caption := 'Emissão 1 a 1: preencha os campos do item para gerar a etiqueta.';
    end;
    2:
    begin
      lblPassoTitulo.Caption := 'Passo 3 de 3 — Pré-visualização e Impressão';
      lblPassoSub.Caption := 'Confira os dados do lote e escolha pré-visualizar no FortesReport ou imprimir.';
      AtualizarResumoPrevia;
    end;
  end;
end;

procedure TfrmEtiquetasSetoriais.VoltarClick(Sender: TObject);
begin
  if pcWizard.ActivePageIndex > 0 then
  begin
    pcWizard.ActivePageIndex := pcWizard.ActivePageIndex - 1;
    AtualizarWizardUI;
  end;
end;

function TfrmEtiquetasSetoriais.ValidarDestino:Boolean;
begin
  Result:=False;
  if (FModo = miZebraRolo) then
  begin
    if cbMetodo.ItemIndex < 1 then
    begin
      ShowMessage('Informe se a impressora usa ribbon ou térmica direta.');
      Exit;
    end;
    if ExigeRibbon(FModelo) and (cbMetodo.ItemIndex <> 1) then
    begin
      ShowMessage('Este modelo exige transferência térmica com ribbon instalado.');
      Exit;
    end;
  end;
  if (((FModo = miTermica40Col) and (FModeloCustomConfig.LarguraMM > 58 - 3 * cbBobina.ItemIndex)) or
      ((FModo = miTermica80Col) and (FModeloCustomConfig.LarguraMM > 80))) then
  begin
    ShowMessage('Modelo mais largo que a bobina selecionada. Escolha outro modelo.');
    Exit;
  end;
  if not pnlSaida.Validar then
    Exit;

  Result:=True;
end;

procedure TfrmEtiquetasSetoriais.AvancarClick(Sender: TObject);
var
  I, Marcados: Integer;
begin
  if (pcWizard.ActivePageIndex=0) and not ValidarDestino then Exit;
  if pcWizard.ActivePageIndex = 1 then
  begin
    if ModeloUsaCrudLista(FModelo) then
    begin
      Marcados := 0;
      for I := 0 to High(FMarcados) do
        if FMarcados[I] then Inc(Marcados);
      if Marcados = 0 then
      begin
        if MessageDlg('Nenhum item marcado',
          'Nenhum item está marcado com [X] na grade.' + sLineBreak +
          'Deseja avançar usando os dados preenchidos nos campos acima?',
          mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
          Exit;
      end;
    end;
  end;

  if pcWizard.ActivePageIndex < 2 then
  begin
    pcWizard.ActivePageIndex := pcWizard.ActivePageIndex + 1;
    AtualizarWizardUI;
  end;
end;

procedure TfrmEtiquetasSetoriais.FecharClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmEtiquetasSetoriais.CarregarTabelaCrud;
begin
  SetLength(FLinhas, 0);
  SetLength(FMarcados, 0);
  if FSpecValido and (GConexaoFinalidade <> nil) and GConexaoFinalidade.Connected then
    FLinhas := CarregarRegistrosTabela(GConexaoFinalidade, FSpec, Trim(edFiltroCrud.Text));
  SetLength(FMarcados, Length(FLinhas));
  RenderizarGradeCrud;
end;

procedure TfrmEtiquetasSetoriais.RenderizarGradeCrud;
var
  I, J, ColsTotal: Integer;
begin
  ColsTotal := 2 + Length(FSpec.Campos);
  FGrid.ColCount := Max(2, ColsTotal);
  FGrid.RowCount := Max(2, Length(FLinhas) + 1);
  FGrid.Cells[0, 0] := 'Imp.';
  FGrid.ColWidths[0] := 42;
  FGrid.Cells[1, 0] := 'ID';
  FGrid.ColWidths[1] := 48;
  for J := 0 to High(FSpec.Campos) do
  begin
    FGrid.Cells[2 + J, 0] := FSpec.Campos[J].Rotulo;
    FGrid.ColWidths[2 + J] := 130;
  end;

  if Length(FLinhas) = 0 then
  begin
    for J := 0 to FGrid.ColCount - 1 do
      FGrid.Cells[J, 1] := '';
    FGrid.Cells[2, 1] := '(Nenhum registro na tabela)';
    AtualizarContagemCrud;
    Exit;
  end;

  for I := 0 to High(FLinhas) do
  begin
    if FMarcados[I] then
      FGrid.Cells[0, I + 1] := '[X]'
    else
      FGrid.Cells[0, I + 1] := '[ ]';
    FGrid.Cells[1, I + 1] := FLinhas[I].Id;
    for J := 0 to High(FSpec.Campos) do
    begin
      if J <= High(FLinhas[I].Valores) then
        FGrid.Cells[2 + J, I + 1] := FLinhas[I].Valores[J]
      else
        FGrid.Cells[2 + J, I + 1] := '';
    end;
  end;
  AtualizarContagemCrud;
end;

procedure TfrmEtiquetasSetoriais.AtualizarContagemCrud;
var
  I, Marcados: Integer;
begin
  Marcados := 0;
  for I := 0 to High(FMarcados) do
    if FMarcados[I] then Inc(Marcados);
  lblContagemCrud.Caption := Format('%d registro(s) | %d marcado(s) p/ imprimir',
    [Length(FLinhas), Marcados]);
end;

procedure TfrmEtiquetasSetoriais.AlternarMarcacaoCrud(RowIdx: Integer);
begin
  if (RowIdx < 0) or (RowIdx > High(FMarcados)) then Exit;
  FMarcados[RowIdx] := not FMarcados[RowIdx];
  if FMarcados[RowIdx] then
    FGrid.Cells[0, RowIdx + 1] := '[X]'
  else
    FGrid.Cells[0, RowIdx + 1] := '[ ]';
  AtualizarContagemCrud;
end;

procedure TfrmEtiquetasSetoriais.CarregarLinhaParaEdicao(RowIdx: Integer);
var
  J: Integer;
begin
  if (RowIdx < 0) or (RowIdx > High(FLinhas)) then Exit;
  FIdEdicao := FLinhas[RowIdx].Id;
  for J := 0 to 7 do
  begin
    if J <= High(FLinhas[RowIdx].Valores) then
      edCampo[J].Text := FLinhas[RowIdx].Valores[J]
    else
      edCampo[J].Text := '';
  end;
  if (FModelo = msCrachaFuncionario) and (Length(FLinhas[RowIdx].Valores) > 8) then
    FCaminhoFoto := FLinhas[RowIdx].Valores[8];
end;

procedure TfrmEtiquetasSetoriais.CrudNovoClick(Sender: TObject);
var
  I: Integer;
begin
  FIdEdicao := '';
  for I := 0 to 7 do
    edCampo[I].Text := '';
  FCaminhoFoto := '';
  if edCampo[0].CanFocus then
    edCampo[0].SetFocus;
end;

procedure TfrmEtiquetasSetoriais.CrudSalvarClick(Sender: TObject);
var
  Valores: TStringArray;
  Msg: string;
begin
  if (not FSpecValido) or (GConexaoFinalidade = nil) or (not GConexaoFinalidade.Connected) then
  begin
    MessageDlg('Banco de Dados', 'Banco de dados não conectado.', mtWarning, [mbOK], 0);
    Exit;
  end;
  ObterValoresBanco(Valores);
  try
    if FIdEdicao <> '' then
    begin
      AtualizarRegistroTabela(GConexaoFinalidade, FSpec, FIdEdicao, Valores);
      Msg := 'registro #' + FIdEdicao + ' atualizado';
    end
    else
      Msg := 'registro #' + IntToStr(InserirRegistroTabela(GConexaoFinalidade, FSpec, Valores)) + ' incluído';
    FIdEdicao := '';
    CarregarTabelaCrud;
    { Confirmação discreta, sem janela a cada gravação }
    lblContagemCrud.Caption := lblContagemCrud.Caption + ' | ' + Msg + ' às ' + FormatDateTime('hh:nn', Now);
  except
    on E: Exception do
      MessageDlg('Erro ao salvar', E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TfrmEtiquetasSetoriais.CrudExcluirClick(Sender: TObject);
var
  RowIdx: Integer;
  IdAlvo: string;
begin
  RowIdx := FGrid.Row - 1;
  if (RowIdx < 0) or (RowIdx > High(FLinhas)) then
  begin
    MessageDlg('Excluir', 'Selecione um registro na grade.', mtInformation, [mbOK], 0);
    Exit;
  end;
  IdAlvo := FLinhas[RowIdx].Id;
  if MessageDlg('Confirmar Exclusão', 'Excluir o registro #' + IdAlvo + '?',
    mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
  try
    ExcluirRegistroTabela(GConexaoFinalidade, FSpec, IdAlvo);
    if FIdEdicao = IdAlvo then FIdEdicao := '';
    CarregarTabelaCrud;
  except
    on E: Exception do
      MessageDlg('Erro ao excluir', E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TfrmEtiquetasSetoriais.CrudCancelarClick(Sender: TObject);
begin
  FIdEdicao := '';
  AtualizarInterface(nil);
end;

procedure TfrmEtiquetasSetoriais.CrudAtualizarClick(Sender: TObject);
begin
  CarregarTabelaCrud;
end;

procedure TfrmEtiquetasSetoriais.CrudImportarClick(Sender: TObject);
begin
  if ExecutarImportarCSVDialog(Self, FSpec) then
    CarregarTabelaCrud;
end;

procedure TfrmEtiquetasSetoriais.CrudExportarClick(Sender: TObject);
begin
  ExecutarExportarCSVDialog(Self, FSpec);
end;

procedure TfrmEtiquetasSetoriais.BuscarCrudClick(Sender: TObject);
begin
  CarregarTabelaCrud;
end;

procedure TfrmEtiquetasSetoriais.FiltroCrudKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    CarregarTabelaCrud;
  end;
end;

procedure TfrmEtiquetasSetoriais.MarcarTodosCrudClick(Sender: TObject);
var
  I: Integer;
begin
  for I := 0 to High(FMarcados) do
  begin
    FMarcados[I] := True;
    FGrid.Cells[0, I + 1] := '[X]';
  end;
  AtualizarContagemCrud;
end;

procedure TfrmEtiquetasSetoriais.DesmarcarTodosCrudClick(Sender: TObject);
var
  I: Integer;
begin
  for I := 0 to High(FMarcados) do
  begin
    FMarcados[I] := False;
    FGrid.Cells[0, I + 1] := '[ ]';
  end;
  AtualizarContagemCrud;
end;

procedure TfrmEtiquetasSetoriais.GridCrudMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ACol, ARow: Integer;
begin
  FGrid.MouseToCell(X, Y, ACol, ARow);
  if (ARow >= 1) and (ACol = 0) then
    AlternarMarcacaoCrud(ARow - 1);
end;

procedure TfrmEtiquetasSetoriais.GridCrudDblClick(Sender: TObject);
begin
  if FGrid.Row >= 1 then
    CarregarLinhaParaEdicao(FGrid.Row - 1);
end;

procedure TfrmEtiquetasSetoriais.GridCrudKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_SPACE) and (FGrid.Row >= 1) then
  begin
    AlternarMarcacaoCrud(FGrid.Row - 1);
    Key := 0;
  end
  else if (Key = VK_RETURN) and (FGrid.Row >= 1) then
  begin
    CarregarLinhaParaEdicao(FGrid.Row - 1);
    Key := 0;
  end;
end;

procedure TfrmEtiquetasSetoriais.MontarLoteImpressao(
  out Itens: TCamposSetoriaisArray; out Fotos: TStringArray);
var
  I, J, K, Copias, Total, Idx: Integer;
  C: TCamposSetoriais;
  TemMarcado: Boolean;
begin
  Copias := Max(1, seCopias.Value);
  TemMarcado := False;
  if ModeloUsaCrudLista(FModelo) then
    for I := 0 to High(FMarcados) do
      if FMarcados[I] then
      begin
        TemMarcado := True;
        Break;
      end;

  if TemMarcado then
  begin
    Total := 0;
    for I := 0 to High(FMarcados) do
      if FMarcados[I] then Inc(Total, Copias);
    SetLength(Itens, Total);
    SetLength(Fotos, Total);
    Idx := 0;
    for I := 0 to High(FLinhas) do
    begin
      if not FMarcados[I] then Continue;
      for K := 0 to Copias - 1 do
      begin
        for J := 0 to 7 do
          if J <= High(FLinhas[I].Valores) then
            Itens[Idx][J] := Trim(FLinhas[I].Valores[J])
          else
            Itens[Idx][J] := '';
        if (FModelo = msEnvioDespachoVolumes) and (Copias > 1) then
          Itens[Idx][5] := Format('VOLUME: %d/%d (Lote de %d volumes)', [K + 1, Copias, Copias]);
        if (FModelo = msCrachaFuncionario) and (Length(FLinhas[I].Valores) > 8) and (FLinhas[I].Valores[8] <> '') then
          Fotos[Idx] := FLinhas[I].Valores[8]
        else
          Fotos[Idx] := FCaminhoFoto;
        Inc(Idx);
      end;
    end;
  end
  else
  begin
    for J := 0 to 7 do
      C[J] := Trim(edCampo[J].Text);
    SetLength(Itens, Copias);
    SetLength(Fotos, Copias);
    for K := 0 to Copias - 1 do
    begin
      Itens[K] := C;
      if (FModelo = msEnvioDespachoVolumes) and (Copias > 1) then
        Itens[K][5] := Format('VOLUME: %d/%d (Lote de %d volumes)', [K + 1, Copias, Copias]);
      Fotos[K] := FCaminhoFoto;
    end;
  end;
  for I:=0 to High(Itens) do
    for J:=0 to 7 do
      if Pos('{SEQ}',Itens[I][J])>0 then
        Itens[I][J] := StringReplace(Itens[I][J],'{SEQ}',IntToStr(Int64(seSequencia.Value)+I),[rfReplaceAll]);
end;

procedure TfrmEtiquetasSetoriais.AtualizarResumoPrevia;
var
  Itens: TCamposSetoriaisArray;
  Fotos: TStringArray;
  I, J, Limite: Integer;
  W, H: Double;
begin
  MontarLoteImpressao(Itens, Fotos);
  DimensoesPapelSetorial(FModo, FModelo, W, H);
  if FModeloCustomConfig.Id > 0 then
  begin
    W := FModeloCustomConfig.LarguraMM;
    H := FModeloCustomConfig.AlturaMM;
  end;
  if cbTamanhoTubo.Visible and (cbTamanhoTubo.ItemIndex = 1) then
  begin
    W := 50;
    H := 30;
  end;
  mmoPrevia.Lines.BeginUpdate;
  try
    mmoPrevia.Lines.Clear;
    mmoPrevia.Lines.Add('====================================================================');
    mmoPrevia.Lines.Add('IMPRESSORA : ' + cbModoImpressora.Text);
    if FModo = miZebraRolo then mmoPrevia.Lines.Add(cbMetodo.Text);
    if FModo = miTermica40Col then mmoPrevia.Lines.Add(cbBobina.Text);
    mmoPrevia.Lines.Add('SAÍDA      : ' + pnlSaida.Descricao);
    mmoPrevia.Lines.Add('MODELO     : ' + cbModeloEtiqueta.Text);
    mmoPrevia.Lines.Add(Format('DIMENSÃO   : %.1f x %.1f mm', [W, H]));
    mmoPrevia.Lines.Add(Format('CÓPIAS/ITEM: %d | TOTAL DE ETIQUETAS: %d', [seCopias.Value, Length(Itens)]));
    mmoPrevia.Lines.Add('====================================================================');
    mmoPrevia.Lines.Add('');
    Limite := Min(High(Itens), 49);
    for I := 0 to Limite do
    begin
      mmoPrevia.Lines.Add(Format('--- Etiqueta #%d ---', [I + 1]));
      for J := 0 to 7 do
        if Trim(Itens[I][J]) <> '' then
          mmoPrevia.Lines.Add('  ' + lblCampo[J].Caption + ': ' + Itens[I][J]);
      if (FModelo in [msCrachaVisitanteHosp, msCrachaFuncionario]) and (Fotos[I] <> '') then
        mmoPrevia.Lines.Add('  Foto: ' + ExtractFileName(Fotos[I]));
      mmoPrevia.Lines.Add('');
    end;
    if Length(Itens) > 50 then
      mmoPrevia.Lines.Add(Format('... e mais %d etiqueta(s) no lote.', [Length(Itens) - 50]));
  finally
    mmoPrevia.Lines.EndUpdate;
  end;
end;

procedure TfrmEtiquetasSetoriais.PreviaGraficaClick(Sender: TObject);
var
  Itens: TCamposSetoriaisArray;
  Fotos: TStringArray;
begin
  MontarLoteImpressao(Itens, Fotos);
  if Length(Itens) = 0 then Exit;
  ImprimirItemGrafico(FModelo, Itens[0], Fotos[0], True);
end;

{ Impressão de lote pelo driver do Windows.
  O tamanho do papel do driver é substituído pelo tamanho da etiqueta do modelo
  (DMPAPER_USER) e cada etiqueta vai numa página própria, para que o driver avance
  exatamente uma etiqueta por página. Antes, o lote era empilhado dentro do papel
  que estivesse configurado no Windows (ex.: 100x150 mm ou A4), o que fazia a
  impressora pular etiquetas e desposicionar o conteúdo.
  Retorna um aviso quando o driver não aceita o tamanho personalizado. }
function TfrmEtiquetasSetoriais.ImprimirLoteWindowsMM(const Itens: TCamposSetoriaisArray): string;
var
  W, H, MargemMM, PapelHMM, AreaDispMM, PassoMM, AltBarraMM, MaxTextYMM, YCurMM: Double;
  Cabecalho, PapelAnterior: string;
  XDPI, YDPI, LabelWpx, DrawWpx, MargXpx, XBase: Integer;
  YOffset, I, K, LinhasAtivas, FontTitlePx, FontBodyPx: Integer;
  BarTopPx, BarBotPx, TextWpx, TxtXpx: Integer;
  FisWpx, FisHpx, OffXpx, OffYpx: Integer;
  PapelAlterado: Boolean;
  BC: TBarcodeC128;

  function PX(MMVal: Double; DPI: Integer): Integer;
  begin
    Result := Round(MMVal * DPI / 25.4);
  end;

  function PxParaMM(Px, DPI: Integer): Double;
  begin
    Result := Px * 25.4 / Max(1, DPI);
  end;

  { Força no driver o papel com o tamanho exato da etiqueta do modelo. }
  function AplicarPapelDoModelo(LarguraMM, AlturaMM: Double): Boolean;
  var
    PR: TPaperRect;
  begin
    Result := False;
    try
      Printer.Orientation := Printers.poPortrait;
      PR.PhysicalRect := Rect(0, 0, PX(LarguraMM, Max(72, Printer.XDPI)),
        PX(AlturaMM, Max(72, Printer.YDPI)));
      PR.WorkRect := PR.PhysicalRect;
      Printer.PaperSize.PaperRect := PR;
      Result := True;
    except
      Result := False;
    end;
  end;

  procedure DrawTextoLinha(const Txt: string; Xpx, Ypx, MaxWpx, FontPx: Integer; Bold, Center: Boolean);
  var
    S: string;
    TW: Integer;
  begin
    S := Trim(Txt);
    if S = '' then Exit;
    Printer.Canvas.Font.Name := 'Arial';
    Printer.Canvas.Font.Height := -Max(8, FontPx);
    Printer.Canvas.Font.Color := clBlack;
    if Bold then
      Printer.Canvas.Font.Style := [fsBold]
    else
      Printer.Canvas.Font.Style := [];
    while (Abs(Printer.Canvas.Font.Height) > Max(8, Round(FontPx * 0.6))) and
      (Printer.Canvas.TextWidth(S) > MaxWpx) do
      Printer.Canvas.Font.Height := Printer.Canvas.Font.Height + 1;
    if Printer.Canvas.TextWidth(S) > MaxWpx then
      raise Exception.CreateFmt('Texto excede a largura do item %d. Revise o modelo.', [I+FPlano.Inicio]);
    if Center then
    begin
      TW := Printer.Canvas.TextWidth(S);
      Printer.Canvas.TextOut(Xpx + Max(0, (MaxWpx - TW) div 2), Ypx, S);
    end
    else
      Printer.Canvas.TextOut(Xpx, Ypx, S);
  end;

begin
  Result := '';
  if Length(Itens) = 0 then Exit;

  DimensoesPapelSetorial(FModo, FModelo, W, H);
  MargemMM := 0.0;
  Cabecalho := '';
  if FModeloCustomConfig.Id > 0 then
  begin
    W := FModeloCustomConfig.LarguraMM;
    H := FModeloCustomConfig.AlturaMM;
    MargemMM := FModeloCustomConfig.MargemEntreEtiquetasMM;
    Cabecalho := Trim(FModeloCustomConfig.Cabecalho);
  end;
  if (not FModeloCustomAtivo) and (FModelo = msLabTuboColeta) and (cbTamanhoTubo.ItemIndex = 1) then
  begin
    W := 50.0;
    H := 30.0;
    MargemMM := 3.0;
  end;
  if Cabecalho = '' then
  begin
    case FModelo of
      msLabTuboColeta:        Cabecalho := 'LABORATÓRIO - AMOSTRA / TUBO';
      msLabLaminaBiopsia:     Cabecalho := 'LABORATÓRIO - LÂMINA';
      msLabBolsaSangue:       Cabecalho := 'HEMOTERAPIA - BOLSA DE SANGUE';
      msLabTransporteBio:     Cabecalho := 'TRANSPORTE BIOLÓGICO UN 3373';
      msMedAvulsoPosologia:   Cabecalho := 'FARMÁCIA - ORIENTAÇÃO E POSOLOGIA';
      msMedFracionamento:     Cabecalho := 'DOSE UNITÁRIA / FRACIONAMENTO';
      msMedSoroInfusao:       Cabecalho := 'CONTROLE DE SORO / INFUSÃO EV';
      msSupGondolaKg:         Cabecalho := 'OFERTA / PREÇO DE GÔNDOLA';
      msSupBalancaPadaria:    Cabecalho := 'PADARIA / AÇOUGUE / PERECÍVEIS';
      msSupValidadeANVISA:    Cabecalho := 'VALIDADE ANVISA RDC 216';
      msEnvioDespachoVolumes: Cabecalho := 'EXPEDIÇÃO E DESPACHO DE PRODUTOS';
      msCrachaVisitanteHosp:  Cabecalho := 'CONTROLE DE ACESSO / VISITANTE';
      msCrachaFuncionario:    Cabecalho := 'IDENTIFICAÇÃO FUNCIONAL';
      msEnvioML150x100:       Cabecalho := 'ETIQUETA DE ENVIO - TIPO ML';
      msRibbonPatrimonio:     Cabecalho := 'PATRIMÔNIO / ATIVO FIXO';
      msPadraoSMS:            Cabecalho := 'AMOSTRA / TUBO - PADRÃO SMS';
    else
      Cabecalho := 'ETIQUETA';
    end;
  end;

  { Altura da página = altura da etiqueta. Com gap ou marca preta o sensor da
    impressora sincroniza o espaço entre etiquetas (igual ao ^LL do ZPL); em papel
    contínuo o espaço entre etiquetas faz parte da página. }
  PapelHMM := H;
  if (FModeloCustomConfig.Id > 0) and (FModeloCustomConfig.TipoMargem = tmeContinuo) then
    PapelHMM := H + MargemMM;

  PapelAnterior := '';
  try
    PapelAnterior := Printer.PaperSize.PaperName;
  except
    PapelAnterior := '';
  end;
  PapelAlterado := AplicarPapelDoModelo(W, PapelHMM);

  XDPI := Max(72, Printer.XDPI);
  YDPI := Max(72, Printer.YDPI);
  LabelWpx := PX(W, XDPI);
  DrawWpx := LabelWpx;
  MargXpx := PX(2.0, XDPI);
  TextWpx := Max(20, DrawWpx - (MargXpx * 2));
  OffXpx := 0;
  OffYpx := 0;

  if H <= 32.0 then AltBarraMM := 5.5
  else if H <= 55.0 then AltBarraMM := 8.0
  else AltBarraMM := 12.0;

  BC := TBarcodeC128.Create(nil);
  try
    Printer.Title := 'Etiquetas (' + FormatFloat('0.#', W) + 'x' + FormatFloat('0.#', H) + ' mm)';
    Printer.BeginDoc;
    try
      { Confere o papel que o driver realmente usou e a margem física não
        imprimível, para desenhar a partir da borda real da etiqueta. }
      {$IFDEF WINDOWS}
      FisWpx := GdiGetDeviceCaps(Printer.Canvas.Handle, GDI_PHYSICALWIDTH);
      FisHpx := GdiGetDeviceCaps(Printer.Canvas.Handle, GDI_PHYSICALHEIGHT);
      OffXpx := Max(0, GdiGetDeviceCaps(Printer.Canvas.Handle, GDI_PHYSICALOFFSETX));
      OffYpx := Max(0, GdiGetDeviceCaps(Printer.Canvas.Handle, GDI_PHYSICALOFFSETY));
      if (FisWpx > 0) and (FisHpx > 0) and
         ((Abs(PxParaMM(FisWpx, XDPI) - W) > 2.0) or (Abs(PxParaMM(FisHpx, YDPI) - PapelHMM) > 2.0)) then
        Result := Format('O driver da impressora não aceitou o tamanho do modelo (%s x %s mm) ' +
          'e usou %s x %s mm. Cadastre esse tamanho de papel nas preferências da impressora ' +
          '(Painel de Controle > Impressoras > Preferências de impressão > Papel/Estoque).',
          [FormatFloat('0.#', W), FormatFloat('0.#', PapelHMM),
           FormatFloat('0.#', PxParaMM(FisWpx, XDPI)), FormatFloat('0.#', PxParaMM(FisHpx, YDPI))]);
      {$ENDIF}
      if Result <> '' then raise Exception.Create(Result);
      XBase := -OffXpx + PX(FPlano.X10 / 10, XDPI);

      for I := 0 to High(Itens) do
      begin
        { Uma etiqueta por página: o driver avança exatamente uma etiqueta. }
        if I > 0 then
          Printer.NewPage;
        YOffset := -OffYpx + PX(FPlano.Y10 / 10, YDPI);

        LinhasAtivas := 2;
        for K := 1 to 6 do
          if Trim(Itens[I][K]) <> '' then Inc(LinhasAtivas);

        AreaDispMM := H - 2.2;
        MaxTextYMM := H - 1.2;
        if Trim(Itens[I][7]) <> '' then
        begin
          AreaDispMM := AreaDispMM - (AltBarraMM + 3.8);
          MaxTextYMM := H - AltBarraMM - 4.0;
        end;
        PassoMM := Max(2.2, Min(6.0, AreaDispMM / Max(1, LinhasAtivas)));
        FontTitlePx := PX(PassoMM * 0.78, YDPI);
        FontBodyPx := PX(PassoMM * 0.70, YDPI);

        YCurMM := 1.2;
        DrawTextoLinha(Cabecalho, XBase + MargXpx, YOffset + PX(YCurMM, YDPI), TextWpx, FontTitlePx, True, (FModo <> miZebraRolo));
        YCurMM := YCurMM + PassoMM;
        if YCurMM + PassoMM > MaxTextYMM + 0.6 then
          raise Exception.CreateFmt('Sem espaço para o campo principal no item %d.',[I+FPlano.Inicio]);
        if YCurMM + PassoMM <= MaxTextYMM + 0.6 then
        begin
          DrawTextoLinha(Itens[I][0], XBase + MargXpx, YOffset + PX(YCurMM, YDPI), TextWpx, FontTitlePx + 2, True, False);
          YCurMM := YCurMM + PassoMM;
        end;
        for K := 1 to 6 do
        begin
          if Trim(Itens[I][K]) <> '' then
          begin
            if YCurMM + PassoMM > MaxTextYMM + 0.4 then
              raise Exception.CreateFmt('Altura insuficiente no item %d. Revise o modelo.', [I+FPlano.Inicio]);
          end;
          if Trim(Itens[I][K]) <> '' then
          begin
            DrawTextoLinha(Itens[I][K], XBase + MargXpx, YOffset + PX(YCurMM, YDPI), TextWpx, FontBodyPx, K in [2, 5], False);
            YCurMM := YCurMM + PassoMM;
          end;
        end;

        if Trim(Itens[I][7]) <> '' then
        begin
          BarTopPx := YOffset + PX(Max(YCurMM + 0.3, H - AltBarraMM - 3.6), YDPI);
          BarBotPx := BarTopPx + PX(AltBarraMM, YDPI);
          BC.Text := Trim(Itens[I][7]);
          BC.PaintOnCanvas(Printer.Canvas, Rect(XBase + MargXpx, BarTopPx, XBase + DrawWpx - MargXpx, BarBotPx));
          TxtXpx := BarBotPx + PX(0.4, YDPI);
          DrawTextoLinha(Itens[I][7], XBase + MargXpx, TxtXpx, TextWpx, FontBodyPx, False, True);
        end;

      end;
      Printer.EndDoc;
    except
      on E: Exception do
      begin
        if Printer.Printing then Printer.Abort;
        raise;
      end;
    end;
  finally
    BC.Free;
    { Devolve ao driver o papel que estava selecionado antes do lote. }
    if PapelAlterado and (PapelAnterior <> '') then
      try
        Printer.PaperSize.PaperName := PapelAnterior;
      except
        { mantém o papel atual se o driver recusar }
      end;
  end;
end;

procedure TfrmEtiquetasSetoriais.HistoricoClick(Sender:TObject);
begin
  try
    ExportarHistorico;
  except
    on E:Exception do ShowMessage(E.Message);
  end;
end;

procedure TfrmEtiquetasSetoriais.EstadoClick(Sender:TObject);
var S:string;
begin
  if pnlSaida.Protocolo=ppNative then ConsultarFila(pnlSaida.ImpressoraWindows,S)
  else if pnlSaida.Validar then S:='Parâmetros válidos. A saída direta não fornece estado de sensores pelo driver.'
  else Exit;
  ShowMessage(pnlSaida.Descricao+sLineBreak+S);
end;

procedure TfrmEtiquetasSetoriais.FilaClick(Sender:TObject);
var D:TForm; L:TListBox; Arq:TStringList; R:TSearchRec; J:TJSONObject;
    N,Info:string; Acao:Integer; Guarda:TFileStream;
begin
  if FEnviando then Exit;
  Arq:=TStringList.Create;
  D:=TForm.CreateNew(Self);
  try
    D.Caption:='Fila local • selecione o mesmo modelo e destino no passo 1';
    D.Position:=poScreenCenter;
    D.ClientWidth:=810;
    D.ClientHeight:=355;
    L:=TListBox.Create(D);
    L.Parent:=D;
    L.SetBounds(12,12,786,278);
    L.ScrollWidth:=1800;
    if FindFirst(PastaFila+'*.lote',faAnyFile,R)=0 then
    try
      repeat
        N:=PastaFila+R.Name;
        try
          J:=Recuperar(N);
          try
            Info:=J.Strings['titulo']+' | '+J.Strings['destino']+
              Format(' | %d a %d',[J.Integers['prox'],J.Integers['fim']]);
            if J.Integers['incerto']>0 then Info:=Info+' | conferir fila';
          finally J.Free end;
        except Info:='Falha de leitura. Confira a conta do Windows.' end;
        Arq.Add(N);
        L.Items.Add(Copy(R.Name,1,15)+' | '+Info);
      until FindNext(R)<>0;
    finally FindClose(R) end;
    if Arq.Count=0 then begin ShowMessage('Nenhum lote pendente.');Exit end;
    L.ItemIndex:=0;
    with TButton.Create(D) do begin Parent:=D;SetBounds(12,303,180,32);Caption:='Retomar';ModalResult:=mrOK end;
    with TButton.Create(D) do begin Parent:=D;SetBounds(204,303,180,32);Caption:='Descartar pendência';ModalResult:=mrIgnore end;
    with TButton.Create(D) do begin Parent:=D;SetBounds(615,303,180,32);Caption:='Fechar';Cancel:=True;ModalResult:=mrCancel end;
    Acao:=D.ShowModal;
    if L.ItemIndex<0 then Exit;
    N:=Arq[L.ItemIndex];
    if Acao=mrOK then
    begin
      if ValidarDestino then ExecutarLote(N);
    end
    else if (Acao=mrIgnore) and (MessageDlg('Descartar somente a cópia local? Trabalhos da impressora não serão cancelados.',
      mtConfirmation,[mbYes,mbNo],0)=mrYes) then
    begin
      try
        Guarda:=TFileStream.Create(N+'.lock',fmCreate or fmShareExclusive);
        try
          if not SysUtils.DeleteFile(N) then ShowMessage('Não foi possível apagar o arquivo local.');
        finally Guarda.Free; SysUtils.DeleteFile(N+'.lock') end;
      except on E:Exception do ShowMessage('Lote em uso ou indisponível.') end;
    end;
  finally D.Free; Arq.Free end;
end;

procedure TfrmEtiquetasSetoriais.ExecutarLote(const Retomar:string);
var
  Itens, Parte: TCamposSetoriaisArray;
  Fotos: TStringArray;
  A, B, I, Enviados: Integer;
  W,H: Double;
  TemFoto: Boolean;
  J:TJSONObject;
  Rows,Row:TJSONArray;
  K,Base,Escolha:Integer;
  Nome,Estado,Perfil:string;
  Lock:TFileStream;
begin
  if FEnviando then Exit;
  FEnviando := True;
  Lock:=nil;
  J:=nil;
  Nome:='';
  try
    try
      Perfil:=Format('%d/%d/%d/%d/%d/%d/%d/%s/%s/%s/%d/%d/%d/%d/%d',
        [Ord(FModo),Ord(FModelo),FModeloCustomConfig.Id,IfThen(FModo=miZebraRolo,cbMetodo.ItemIndex,0),
         IfThen(FModo=miTermica40Col,cbBobina.ItemIndex,0),cbTamanhoTubo.ItemIndex,Ord(pnlSaida.Protocolo),
         FModeloCustomConfig.Codigo,FModeloCustomConfig.Cabecalho,pnlSaida.Descricao,
         Round(FModeloCustomConfig.LarguraMM*100),Round(FModeloCustomConfig.AlturaMM*100),
         Round(FModeloCustomConfig.MargemEntreEtiquetasMM*100),Ord(FModeloCustomConfig.TipoMargem),
         Ord(FModeloCustomConfig.ModoPicote)]);
      Perfil:=Perfil+'/'+IntToStr(Ord(FModeloCustomConfig.DeteccaoFimEtiqueta));
      if Retomar='' then
      begin
      MontarLoteImpressao(Itens,Fotos);
      if Length(Itens)>1000000 then raise Exception.Create('Divida a impressão em lotes menores.');
      if Length(Itens)=0 then Exit;
      DimensoesPapelSetorial(FModo,FModelo,W,H);
      if FModeloCustomConfig.Id>0 then
        H := FModeloCustomConfig.AlturaMM + FModeloCustomConfig.MargemEntreEtiquetasMM;
      if (FModelo=msLabTuboColeta) and (cbTamanhoTubo.ItemIndex=1) then H:=33;
      if not ConfirmarLote(pnlSaida.Descricao,pnlSaida.Protocolo,Length(Itens),H,
        (FModo=miZebraRolo) and (cbMetodo.ItemIndex=1),FPlano) then Exit;
      Base:=FPlano.Inicio;
      J:=TJSONObject.Create;
      J.Add('perfil',Perfil);
      J.Add('titulo',cbModeloEtiqueta.Text);
      J.Add('destino',pnlSaida.Descricao);
      J.Add('base',Base); J.Add('prox',Base); J.Add('fim',FPlano.Fim);
      J.Add('bloco',FPlano.Bloco); J.Add('dpi',FPlano.DPI);
      J.Add('x',FPlano.X10); J.Add('y',FPlano.Y10); J.Add('incerto',0);
      J.Add('pb',chkFotoPB.Checked);
      Rows:=TJSONArray.Create;
      J.Add('dados',Rows);
      for I:=Base-1 to FPlano.Fim-1 do
      begin
        Row:=TJSONArray.Create;
        Rows.Add(Row);
        for K:=0 to 7 do Row.Add(Itens[I][K]);
        Row.Add(Fotos[I]);
      end;
      {$ifdef windows}Nome:=NovoArquivo;{$endif}
      end
      else
      begin
        Nome:=Retomar;
        Lock:=TFileStream.Create(Nome+'.lock',fmCreate or fmShareExclusive);
        J:=Recuperar(Nome);
        if J.Strings['perfil']<>Perfil then
          raise Exception.Create('Escolha o modelo, método, mídia e saída originais. Se o cadastro mudou, refaça o lote.');
        Base:=J.Integers['base'];
        FPlano.Inicio:=J.Integers['prox']; FPlano.Fim:=J.Integers['fim'];
        FPlano.Bloco:=J.Integers['bloco']; FPlano.DPI:=J.Integers['dpi'];
        FPlano.X10:=J.Integers['x']; FPlano.Y10:=J.Integers['y'];
        Rows:=J.Arrays['dados'];
        if (Base<1) or (FPlano.Inicio<Base) or (FPlano.Fim>1000000) or
           (FPlano.Fim-Base+1<>Rows.Count) or (FPlano.Bloco<1) then
          raise Exception.Create('Intervalo da fila inválido.');
        if FPlano.Inicio>FPlano.Fim then
          raise Exception.Create('Lote já enviado. Descarte a pendência local.');
        if J.Integers['incerto']>0 then
        begin
          Escolha:=MessageDlg('Confira a saída antes de continuar',
            Format('O bloco %d a %d pode ter saído parcialmente. Sim = reenviar o bloco. Não = marcar o bloco como enviado. Cancelar = não alterar.',
              [FPlano.Inicio,J.Integers['incerto']]),mtWarning,[mbYes,mbNo,mbCancel],0);
          if not (Escolha in [mrYes,mrNo]) then Exit;
          if Escolha=mrNo then
          begin
            FPlano.Inicio:=J.Integers['incerto']+1;
            J.Integers['prox']:=FPlano.Inicio;
            J.Integers['incerto']:=0;
            if Assigned(Lock) then Persistir(Nome,J);
            if FPlano.Inicio>FPlano.Fim then begin SysUtils.DeleteFile(Nome);Exit end;
          end;
        end;
        if MessageDlg(Format('Retomar os itens %d a %d em %s?',[FPlano.Inicio,FPlano.Fim,pnlSaida.Descricao]),
          mtConfirmation,[mbYes,mbNo],0)<>mrYes then Exit;
        SetLength(Itens,FPlano.Fim);
        SetLength(Fotos,FPlano.Fim);
        for I:=Base to FPlano.Fim do
        begin
          Row:=Rows.Arrays[I-Base];
          for K:=0 to 7 do Itens[I-1][K]:=Row.Strings[K];
          Fotos[I-1]:=Row.Strings[8];
        end;
        chkFotoPB.Checked:=J.Booleans['pb'];
      end;
      TemFoto := False;
      for I:=FPlano.Inicio-1 to FPlano.Fim-1 do
      begin
        if Trim(Itens[I][0])='' then raise Exception.CreateFmt('Primeiro campo vazio no item %d.',[I+1]);
        if (FModelo in [msCrachaFuncionario,msCrachaVisitanteHosp]) and (Fotos[I]<>'') then
        begin
          TemFoto := True;
          if not FileExists(Fotos[I]) then raise Exception.CreateFmt('Foto ausente no item %d.',[I+1]);
        end;
      end;
      if TemFoto and (pnlSaida.Protocolo<>ppNative) then
        raise Exception.Create('Use o driver Windows para crachá com foto.');
      if TemFoto and ((FPlano.X10<>0) or (FPlano.Y10<>0)) then
        raise Exception.Create('Para o relatório com foto, zere os ajustes X e Y e calibre pelo driver.');
      if Retomar='' then
      begin
        {$ifdef windows}
        Lock:=TFileStream.Create(Nome+'.lock',fmCreate or fmShareExclusive);
        if Assigned(Lock) then Persistir(Nome,J);
        {$endif}
      end;
      A := FPlano.Inicio;
      Enviados := 0;
      while A<=FPlano.Fim do
      begin
        B := A + Min(FPlano.Bloco,FPlano.Fim-A+1)-1;
        if (Enviados>0) and (MessageDlg('Lote pausado',
          Format('%d enviado(s). Continuar do item %d ao %d?',[Enviados,A,B]),
          mtConfirmation,[mbYes,mbNo],0)<>mrYes) then Exit;
        if (pnlSaida.Protocolo=ppNative) and not pnlSaida.AplicarImpressoraWindows then
          raise Exception.Create('Impressora indisponível. Confira a fila selecionada.');
        {$ifdef windows}
        if (pnlSaida.Protocolo=ppNative) and not ConsultarFila(pnlSaida.ImpressoraWindows,Estado) then
          raise Exception.Create('Envio suspenso. '+Estado+'. Lote disponível no passo 1.');
        {$endif}
        Parte := Copy(Itens,A-1,B-A+1);
        J.Integers['incerto']:=B;
        if Assigned(Lock) then Persistir(Nome,J);
        FPlano.Inicio := A;
        try
          if pnlSaida.Protocolo<>ppNative then ImprimirLotePOS(FModelo,FModo,Parte)
          else if TemFoto then
          begin
            for I:=A-1 to B-1 do ImprimirItemGrafico(FModelo,Itens[I],Fotos[I],False);
          end
          else ImprimirLoteWindowsMM(Parte);
        except
          on E:Exception do
          begin
            RegistrarBloco(A,B,pnlSaida.Protocolo,False);
            raise Exception.CreateFmt('Bloco %d a %d interrompido. Confira a fila antes de repetir. %s',[A,B,E.Message]);
          end;
        end;
        J.Integers['prox']:=B+1;
        J.Integers['incerto']:=0;
        if Assigned(Lock) then Persistir(Nome,J);
        RegistrarBloco(A,B,pnlSaida.Protocolo,True);
        Inc(Enviados,Length(Parte));
        A := B+1;
      end;
      if Assigned(Lock) and not SysUtils.DeleteFile(Nome) then ShowMessage('Lote enviado. Remova a cópia local pela fila.');
      ShowMessage(Format('%d etiqueta(s) enviada(s).',[Enviados]));
    except
      on E:Exception do MessageDlg('Impressão',E.Message,mtError,[mbOK],0);
    end;
  finally
    J.Free;
    if Assigned(Lock) then begin Lock.Free; SysUtils.DeleteFile(Nome+'.lock') end;
    FEnviando := False;
  end;
end;

procedure TfrmEtiquetasSetoriais.ImprimirGraficoClick(Sender: TObject);
begin
  ExecutarLote;
end;

procedure TfrmEtiquetasSetoriais.ImprimirPOSClick(Sender: TObject);
begin
  ExecutarLote;
end;

end.
