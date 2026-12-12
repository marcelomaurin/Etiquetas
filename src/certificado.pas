unit certificado;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, StrUtils, Math, Types, DB, Grids, Forms, Controls, Graphics, Dialogs,
  LCLType, LCLIntf, StdCtrls, ExtCtrls, ComCtrls, Spin, Buttons, ExtDlgs,
  LazUTF8, fpjson, jsonparser, ZDataset, ZConnection,
  dmbase, recibohtml, qrdesenho, uIdioma;

type
  TTipoElemCert = (tecTexto, tecLinha, tecSelo, tecImagem, tecQR, tecCaixa,
    tecMoldura, tecCantoneira, tecFaixa, tecEstrelas, tecMarcaDagua);

  TCertElemento = record
    Id: Integer;
    Tipo: TTipoElemCert;
    Rotulo: string;
    Texto: string;
    X, Y, W, H: Integer;
    FonteNome: string;
    FonteTam: Integer;
    Negrito: Boolean;
    Italico: Boolean;
    Sublinhado: Boolean;
    Alinhamento: TAlignment;
    CorTexto: TColor;
    CorFundo: TColor;
    CorBorda: TColor;
    EspessuraBorda: Integer;
    FundoTransparente: Boolean;
    EstiloExtra: Integer;
    ImagemPath: string;
    ImagemStretch: Boolean;
    ImagemTransparente: Boolean;
    Visivel: Boolean;
    Opacidade: Integer;       // 10..100 (%)
    Bloqueado: Boolean;       // Trava de camada
    EfeitoSombra: Boolean;    // Drop Shadow
    SombraCor: TColor;
    SombraDist: Integer;      // 1..30 px
    EfeitoContorno: Boolean;  // Stroke
    Efeito3D: Boolean;        // Relevo / Extrusão 3D
    EfeitoBrilho: Boolean;    // Outer Glow / Glass
    EfeitoDegrade: Boolean;   // Gradient Overlay / Fill
  end;

  TCertElementoArray = array of TCertElemento;

  TCertificadoDoc = record
    Id: Int64;
    Nome: string;
    Orientacao: string; // 'H' = Horizontal (Paisagem), 'V' = Vertical (Retrato)
    Tema: Integer;      // 0..5
    CorFundo: TColor;
    CorPrimaria: TColor;
    CorSecundaria: TColor;
    CorTexto: TColor;
    BordaEstilo: Integer; // 0=Sem borda, 1=Simples, 2=Dupla, 3=Cantoneiras
    BordaEspessura: Integer;
    ImagemFundo: string;
    UrlValidacao: string;
    VersoHabilitado: Boolean;
    VersoCorFundo: TColor;
    VersoBordaEstilo: Integer;
    VersoImagemFundo: string;
    VersoElementos: TCertElementoArray;
    Elementos: TCertElementoArray;
    DtCad: string;
  end;

  TCertLoteItem = record
    Id: Int64;
    CertificadoId: Int64;
    Marcado: Boolean;
    Nome: string;
    Documento: string;
    Curso: string;
    CargaHoraria: string;
    DataConclusao: string;
    HashSha256: string;
    UrlValidacao: string;
    DtCad: string;
  end;

  { TCertCanvas: área interativa WYSIWYG com arrastar e redimensionar }
  TCertCanvas = class(TCustomControl)
  private
    FOwnerForm: TObject;
    FBuffer: TBitmap;
    FArrastando: Boolean;
    FAlcaAtiva: Integer; // -1=mover corpo, 0..7=alças de redimensionamento
    FInicioMouse: TPoint;
    FInicioRect: TRect;
    FEscala: Double;
    function PontoParaCanvas(P: TPoint): TPoint;
    function CanvasParaTela(R: TRect): TRect;
    function AlcaEmPonto(const R: TRect; P: TPoint): Integer;
    procedure DesenharAlcas(ACanvas: TCanvas; const R: TRect);
  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure DblClick; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure DragOver(Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean); override;
  public
    procedure DragDrop(Source: TObject; X, Y: Integer); override;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure AtualizarBuffer;
    property Escala: Double read FEscala write FEscala;
  end;

  { TfrmCertificado }
  TfrmCertificado = class(TForm)
  private
    FCert: TCertificadoDoc;
    FLote: array of TCertLoteItem;
    FLoteSelId: Int64;
    FSelecionadoIdx: Integer;
    FEditandoVerso: Boolean;
    FAtualizandoUI: Boolean;
    FProximoElemId: Integer;

    { Barra superior }
    FPainelTopo: TPanel;
    FComboCerts: TComboBox;
    FBtnNovo: TButton;
    FBtnSalvar: TButton;
    FBtnRenomear: TButton;
    FBtnDuplicar: TButton;
    FBtnExcluir: TButton;
    FComboOrientacao: TComboBox;
    FComboFace: TComboBox;
    FComboZoom: TComboBox;
    FBtnPreviaA4: TButton;
    FBtnImprimirA4: TButton;
    FBtnExportarPNG: TButton;

    { Abas das 3 etapas }
    FPaginas: TPageControl;
    FTabEtapa1: TTabSheet;
    FTabEtapa2: TTabSheet;
    FTabEtapa3: TTabSheet;

    { Etapa 1: Editor visual }
    FPainelEsq: TPanel;
    FPageEsq: TPageControl;
    FTabEsqElem: TTabSheet;
    FTabEsqTemas: TTabSheet;
    FTabEsqCamadas: TTabSheet;
    FLstCamadas: TListBox;
    FBtnCamadaUp: TButton;
    FBtnCamadaDown: TButton;
    FBtnCamadaVis: TButton;
    FBtnCamadaLock: TButton;
    FBtnCamadaDup: TButton;
    FBtnCamadaDel: TButton;
    FScrollCentro: TScrollBox;
    FCanvas: TCertCanvas;
    FPainelDir: TScrollBox;
    FPnlPropsElem: TPanel;
    FPnlAparenciaFace: TPanel;
    FPnlGrpIdent: TPanel;
    FPnlGrpTexto: TPanel;
    FPnlGrpFonte: TPanel;
    FPnlGrpImagem: TPanel;
    FPnlGrpCorTexto: TPanel;
    FPnlGrpCorFundo: TPanel;
    FPnlGrpBorda: TPanel;
    FPnlGrpEstilo: TPanel;
    FPnlGrpPos: TPanel;
    FPnlGrpFx: TPanel;
    FLblSelInfo: TLabel;
    FEdtRotulo: TEdit;
    FMemoTexto: TMemo;
    FComboFonte: TComboBox;
    FSpinFonteTam: TSpinEdit;
    FBtnNegrito: TSpeedButton;
    FBtnItalico: TSpeedButton;
    FBtnSubl: TSpeedButton;
    FBtnAlinEsq: TSpeedButton;
    FBtnAlinCen: TSpeedButton;
    FBtnAlinDir: TSpeedButton;
    FCorTextoBtn: TColorButton;
    FCorFundoElemBtn: TColorButton;
    FChkTransparente: TCheckBox;
    FCorBordaElemBtn: TColorButton;
    FSpinBordaElem: TSpinEdit;
    FComboEstiloExtra: TComboBox;
    FBtnEscolherImg: TButton;
    FChkImgStretch: TCheckBox;
    FChkImgTransp: TCheckBox;
    FSpinX: TSpinEdit;
    FSpinY: TSpinEdit;
    FSpinW: TSpinEdit;
    FSpinH: TSpinEdit;
    FSpinOpacidade: TSpinEdit;
    FChkBloqueado: TCheckBox;
    FChkEfeitoSombra: TCheckBox;
    FSombraCorBtn: TColorButton;
    FSpinSombraDist: TSpinEdit;
    FChkEfeitoContorno: TCheckBox;
    FChkEfeito3D: TCheckBox;
    FChkEfeitoBrilho: TCheckBox;
    FChkEfeitoDegrade: TCheckBox;
    FComboTema: TComboBox;
    FCorFundoCertBtn: TColorButton;
    FCorPrimariaBtn: TColorButton;
    FCorSecundariaBtn: TColorButton;
    FComboBordaEstilo: TComboBox;
    FSpinBordaEsp: TSpinEdit;
    FBtnEscolherFundo: TButton;
    FBtnLimparFundo: TButton;
    FLblFundoInfo: TLabel;
    FBtnEtapa1Avancar: TButton;

    { Etapa 2: Dados em lote }
    FEdtUrlBase: TEdit;
    FGridLote: TStringGrid;
    FEdtLoteNome: TEdit;
    FEdtLoteDoc: TEdit;
    FEdtLoteCurso: TEdit;
    FEdtLoteCarga: TEdit;
    FEdtLoteData: TEdit;
    FEdtLoteHash: TEdit;
    FEdtLoteUrl: TEdit;
    FMemoLoteRapido: TMemo;
    FLblLoteResumo: TLabel;
    FBtnEtapa2Voltar: TButton;
    FBtnEtapa2Avancar: TButton;

    { Etapa 3: Impressão em lote e validação }
    FLblEtapa3Resumo: TLabel;
    FChkApenasMarcados: TCheckBox;
    FComboModoFrenteVerso: TComboBox;
    FLblPastaValidacao: TLabel;
    FBtnEtapa3Voltar: TButton;

    FOldResize: TNotifyEvent;
    function Conexao: TZConnection;
    procedure ConstruirInterface;
    procedure ConstruirBarraTopo;
    procedure ConstruirEtapa1;
    procedure ConstruirEtapa2;
    procedure ConstruirEtapa3;
    procedure ConstruirPainelEsquerda(AParent: TWinControl);
    procedure ConstruirCentro(AParent: TWinControl);
    procedure ConstruirPainelDireita(AParent: TWinControl);
    procedure FormResizeHandler(Sender: TObject);
    procedure AjustarZoomCanvas;
    procedure DimensoesDoc(out LargPx, AltPx: Integer);
    function OrientacaoPaisagem: Boolean;

    { Acesso uniforme aos elementos da face ativa (Frente ou Verso) }
    function QtdElementosAtivos: Integer;
    function ObterElementoAtivo(Idx: Integer): TCertElemento;
    procedure DefinirElementoAtivo(Idx: Integer; const E: TCertElemento);
    procedure AdicionarElementoAtivo(const E: TCertElemento);
    procedure RemoverElementoAtivo(Idx: Integer);
    procedure TrocarElementosAtivos(Idx1, Idx2: Integer);
    procedure CriarVersoPadraoSeVazio;

    { Persistência }
    procedure GarantirCertificadosIniciais;
    procedure CarregarListaCerts(SelecionarId: Int64 = 0);
    procedure CarregarCertPorId(CertId: Int64);
    procedure SalvarCertAtual;
    function SerializarArrayJSON(const ArrSrc: TCertElementoArray): string;
    procedure DeserializarArrayJSON(const JsonStr: string; var ArrDst: TCertElementoArray);

    { Lote e Hash SHA-256 }
    procedure CarregarLote;
    procedure PopularGridLote;
    procedure PreencherFormLote(const Item: TCertLoteItem);
    procedure LimparFormLote;
    function CalcularHashRegistro(const Item: TCertLoteItem): string;
    function MontarUrlValidacao(const TemplateUrl, HashStr: string): string;
    procedure AtualizarHashesLote;
    function SubstituirPlaceholders(const Texto: string; const Item: TCertLoteItem): string;
    function ObterItensParaImpressao: specialize TArray<TCertLoteItem>;
    procedure AtualizarResumoEtapa3;

    { Edição e seleção }
    procedure SelecionarElemento(Idx: Integer);
    procedure SincronizarInspetor;
    procedure ReorganizarGruposInspetor;
    procedure SincronizarListaCamadas;
    procedure SincronizarAparenciaFace;
    procedure AtualizarVisual;
    function NovoElementoBase(Tipo: TTipoElemCert; const Rotulo, Texto: string;
      X, Y, W, H: Integer): TCertElemento;
    procedure AplicarTemaPadrao(TemaIdx: Integer; RecriarElementos: Boolean);

    { Eventos Etapa 1 }
    procedure ComboCertsChange(Sender: TObject);
    procedure BtnNovoClick(Sender: TObject);
    procedure BtnSalvarClick(Sender: TObject);
    procedure BtnRenomearClick(Sender: TObject);
    procedure BtnDuplicarClick(Sender: TObject);
    procedure BtnExcluirClick(Sender: TObject);
    procedure ComboOrientacaoChange(Sender: TObject);
    procedure ComboFaceChange(Sender: TObject);
    procedure ComboZoomChange(Sender: TObject);
    procedure BtnPreviaA4Click(Sender: TObject);
    procedure BtnImprimirA4Click(Sender: TObject);
    procedure BtnExportarPNGClick(Sender: TObject);
    procedure BtnAddElementoClick(Sender: TObject);
    procedure BtnElemPaletteMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure AdicionarElementoPorIndice(Idx, DropX, DropY: Integer; UsarPosicao: Boolean);
    procedure BtnAplicarTemaClick(Sender: TObject);
    procedure LstCamadasClick(Sender: TObject);
    procedure BtnCamadaUpClick(Sender: TObject);
    procedure BtnCamadaDownClick(Sender: TObject);
    procedure BtnCamadaVisClick(Sender: TObject);
    procedure BtnCamadaLockClick(Sender: TObject);
    procedure BtnCamadaDupClick(Sender: TObject);
    procedure BtnCamadaDelClick(Sender: TObject);
    procedure PropElemChange(Sender: TObject);
    procedure PropElemCorChange(Sender: TObject);
    procedure BtnEscolherImgClick(Sender: TObject);
    procedure PropCertChange(Sender: TObject);
    procedure PropCertCorChange(Sender: TObject);
    procedure BtnEscolherFundoClick(Sender: TObject);
    procedure BtnLimparFundoClick(Sender: TObject);
    procedure BtnInserirTagClick(Sender: TObject);

    { Eventos Etapa 2 & 3 }
    procedure PaginasChange(Sender: TObject);
    procedure BtnIrEtapaClick(Sender: TObject);
    procedure GridLoteSelectCell(Sender: TObject; aCol, aRow: Integer; var CanSelect: Boolean);
    procedure GridLoteMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BtnLoteNovoClick(Sender: TObject);
    procedure BtnLoteSalvarClick(Sender: TObject);
    procedure BtnLoteExcluirClick(Sender: TObject);
    procedure BtnLoteAdicionarRapidoClick(Sender: TObject);
    procedure BtnLoteImportarCSVClick(Sender: TObject);
    procedure BtnLoteBaixarModeloCSVClick(Sender: TObject);
    procedure BtnLoteExportarCSVClick(Sender: TObject);
    procedure BtnLoteMarcarTodosClick(Sender: TObject);
    procedure BtnLoteDesmarcarTodosClick(Sender: TObject);
    procedure BtnLoteLimparClick(Sender: TObject);
    procedure BtnLoteGerarHashesClick(Sender: TObject);
    procedure BtnGerarValidacaoClick(Sender: TObject);
    procedure BtnPreviaLoteClick(Sender: TObject);
    procedure BtnImprimirLoteClick(Sender: TObject);
    procedure BtnExportarLotePNGClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function RenderizarBitmap(EmVerso: Boolean = False; const ItemLote: PChar = nil): TBitmap;
    function RenderizarBitmapParaItem(EmVerso: Boolean; const Item: TCertLoteItem; UsarItem: Boolean): TBitmap;
  end;

function SHA256Hex(const S: RawByteString): string;

implementation

const
  A4_LARG_H = 1754;
  A4_ALT_H  = 1240;
  A4_LARG_V = 1240;
  A4_ALT_V  = 1754;

{ Implementação padrão FIPS 180-4 SHA-256 em Pascal puro }
function SHA256Hex(const S: RawByteString): string;
const
  K: array[0..63] of Cardinal = (
    $428a2f98, $71374491, $b5c0fbcf, $e9b5dba5, $3956c25b, $59f111f1, $923f82a4, $ab1c5ed5,
    $d807aa98, $12835b01, $243185be, $550c7dc3, $72be5d74, $80deb1fe, $9bdc06a7, $c19bf174,
    $e49b69c1, $efbe4786, $0fc19dc6, $240ca1cc, $2de92c6f, $4a7484aa, $5cb0a9dc, $76f988da,
    $983e5152, $a831c66d, $b00327c8, $bf597fc7, $c6e00bf3, $d5a79147, $06ca6351, $14292967,
    $27b70a85, $2e1b2138, $4d2c6dfc, $53380d13, $650a7354, $766a0abb, $81c2c92e, $92722c85,
    $a2bfe8a1, $a81a664b, $c24b8b70, $c76c51a3, $d192e819, $d6990624, $f40e3585, $106aa070,
    $19a4c116, $1e376c08, $2748774c, $34b0bcb5, $391c0cb3, $4ed8aa4a, $5b9cca4f, $682e6ff3,
    $748f82ee, $78a5636f, $84c87814, $8cc70208, $90befffa, $a4506ceb, $bef9a3f7, $c67178f2
  );
  function ROR32(V: Cardinal; N: Byte): Cardinal; inline;
  begin
    Result := (V shr N) or (V shl (32 - N));
  end;
var
  H: array[0..7] of Cardinal;
  W: array[0..63] of Cardinal;
  Msg: array of Byte;
  OrigLen, NewLen, I, Chunk, J: NativeInt;
  BitLen: QWord;
  A, B, C, D, E, F, G, HH, S0, S1, Ch, Maj, Temp1, Temp2: Cardinal;
begin
  H[0] := $6a09e667; H[1] := $bb67ae85; H[2] := $3c6ef372; H[3] := $a54ff53a;
  H[4] := $510e527f; H[5] := $9b05688c; H[6] := $1f83d9ab; H[7] := $5be0cd19;

  OrigLen := Length(S);
  NewLen := OrigLen + 1 + 8;
  while (NewLen mod 64) <> 0 do Inc(NewLen);
  SetLength(Msg, NewLen);
  FillChar(Msg[0], NewLen, 0);
  if OrigLen > 0 then
    Move(S[1], Msg[0], OrigLen);
  Msg[OrigLen] := $80;

  BitLen := QWord(OrigLen) * 8;
  for I := 0 to 7 do
    Msg[NewLen - 1 - I] := Byte((BitLen shr (I * 8)) and $FF);

  Chunk := 0;
  while Chunk < NewLen do
  begin
    for J := 0 to 15 do
      W[J] := (Cardinal(Msg[Chunk + J * 4]) shl 24) or
              (Cardinal(Msg[Chunk + J * 4 + 1]) shl 16) or
              (Cardinal(Msg[Chunk + J * 4 + 2]) shl 8) or
              Cardinal(Msg[Chunk + J * 4 + 3]);
    for J := 16 to 63 do
    begin
      S0 := ROR32(W[J - 15], 7) xor ROR32(W[J - 15], 18) xor (W[J - 15] shr 3);
      S1 := ROR32(W[J - 2], 17) xor ROR32(W[J - 2], 19) xor (W[J - 2] shr 10);
      W[J] := Cardinal(QWord(W[J - 16]) + S0 + W[J - 7] + S1);
    end;

    A := H[0]; B := H[1]; C := H[2]; D := H[3];
    E := H[4]; F := H[5]; G := H[6]; HH := H[7];

    for J := 0 to 63 do
    begin
      S1 := ROR32(E, 6) xor ROR32(E, 11) xor ROR32(E, 25);
      Ch := (E and F) xor ((not E) and G);
      Temp1 := Cardinal(QWord(HH) + S1 + Ch + K[J] + W[J]);
      S0 := ROR32(A, 2) xor ROR32(A, 13) xor ROR32(A, 22);
      Maj := (A and B) xor (A and C) xor (B and C);
      Temp2 := Cardinal(QWord(S0) + Maj);

      HH := G; G := F; F := E;
      E := Cardinal(QWord(D) + Temp1);
      D := C; C := B; B := A;
      A := Cardinal(QWord(Temp1) + Temp2);
    end;

    H[0] := Cardinal(QWord(H[0]) + A);
    H[1] := Cardinal(QWord(H[1]) + B);
    H[2] := Cardinal(QWord(H[2]) + C);
    H[3] := Cardinal(QWord(H[3]) + D);
    H[4] := Cardinal(QWord(H[4]) + E);
    H[5] := Cardinal(QWord(H[5]) + F);
    H[6] := Cardinal(QWord(H[6]) + G);
    H[7] := Cardinal(QWord(H[7]) + HH);
    Inc(Chunk, 64);
  end;

  Result := '';
  for I := 0 to 7 do
    Result := Result + LowerCase(IntToHex(H[I], 8));
end;

function ColorToHex(C: TColor): string;
var
  RGBVal: LongInt;
begin
  RGBVal := ColorToRGB(C);
  Result := Format('#%.2x%.2x%.2x', [Red(RGBVal), Green(RGBVal), Blue(RGBVal)]);
end;

function HexToColor(const S: string; Padrao: TColor): TColor;
var
  H: string;
  R, G, B: Integer;
begin
  Result := Padrao;
  H := Trim(S);
  if (Length(H) = 7) and (H[1] = '#') then
  begin
    if TryStrToInt('$' + Copy(H, 2, 2), R) and
       TryStrToInt('$' + Copy(H, 4, 2), G) and
       TryStrToInt('$' + Copy(H, 6, 2), B) then
      Result := RGBToColor(R, G, B);
  end;
end;

function MisturarCor(C1, C2: TColor; Fator: Double): TColor;
var
  RGB1, RGB2: LongInt;
  R, G, B: Byte;
begin
  RGB1 := ColorToRGB(C1);
  RGB2 := ColorToRGB(C2);
  R := EnsureRange(Round(Red(RGB1) * (1 - Fator) + Red(RGB2) * Fator), 0, 255);
  G := EnsureRange(Round(Green(RGB1) * (1 - Fator) + Green(RGB2) * Fator), 0, 255);
  B := EnsureRange(Round(Blue(RGB1) * (1 - Fator) + Blue(RGB2) * Fator), 0, 255);
  Result := RGBToColor(R, G, B);
end;

function JsonEscape(const S: string): string;
begin
  Result := StringReplace(S, '\', '\\', [rfReplaceAll]);
  Result := StringReplace(Result, '"', '\"', [rfReplaceAll]);
  Result := StringReplace(Result, #13, '\r', [rfReplaceAll]);
  Result := StringReplace(Result, #10, '\n', [rfReplaceAll]);
  Result := StringReplace(Result, #9, '\t', [rfReplaceAll]);
end;

procedure DesenharEstrela(ACanvas: TCanvas; CX, CY, RaioExt, RaioInt: Integer; Cor: TColor);
var
  Pts: array[0..9] of TPoint;
  I: Integer;
  Ang: Double;
  R: Integer;
begin
  for I := 0 to 9 do
  begin
    Ang := -Pi / 2 + I * Pi / 5;
    if (I mod 2) = 0 then R := RaioExt else R := RaioInt;
    Pts[I] := Point(CX + Round(Cos(Ang) * R), CY + Round(Sin(Ang) * R));
  end;
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := Cor;
  ACanvas.Pen.Color := Cor;
  ACanvas.Pen.Width := 1;
  ACanvas.Polygon(Pts);
end;

procedure DesenharSelo(ACanvas: TCanvas; const R: TRect; Estilo: Integer;
  CorPrimaria, CorSecundaria: TColor);
var
  CX, CY, Raio, I, N: Integer;
  PtsSelo: array of TPoint;
  PtsFita1, PtsFita2: array[0..3] of TPoint;
  Ang: Double;
  Rad: Integer;
  CorOuro, CorOuroEsc, CorFita: TColor;
begin
  CX := (R.Left + R.Right) div 2;
  CY := (R.Top + R.Bottom) div 2;
  Raio := Min(R.Right - R.Left, R.Bottom - R.Top) * 38 div 100;
  if Raio < 12 then Exit;

  if Estilo = 2 then
  begin
    DesenharEstrela(ACanvas, CX, CY - Raio div 4, Raio div 2, Raio div 5, CorPrimaria);
    DesenharEstrela(ACanvas, CX - Round(Raio * 0.72), CY - Raio div 10, Round(Raio * 0.34), Round(Raio * 0.14), CorPrimaria);
    DesenharEstrela(ACanvas, CX + Round(Raio * 0.72), CY - Raio div 10, Round(Raio * 0.34), Round(Raio * 0.14), CorPrimaria);
    DesenharEstrela(ACanvas, CX - Round(Raio * 1.32), CY + Raio div 8, Round(Raio * 0.24), Round(Raio * 0.10), CorPrimaria);
    DesenharEstrela(ACanvas, CX + Round(Raio * 1.32), CY + Raio div 8, Round(Raio * 0.24), Round(Raio * 0.10), CorPrimaria);
    Exit;
  end;

  CorOuro := CorSecundaria;
  CorOuroEsc := MisturarCor(CorSecundaria, clBlack, 0.25);
  case Estilo of
    1: CorFita := CorPrimaria;
    3: CorFita := $00222299;
  else
    CorFita := CorPrimaria;
  end;

  CY := CY - Raio div 5;
  PtsFita1[0] := Point(CX - Raio div 3, CY + Raio div 2);
  PtsFita1[1] := Point(CX - Raio div 10, CY + Raio div 2);
  PtsFita1[2] := Point(CX - Raio div 3, CY + Round(Raio * 1.55));
  PtsFita1[3] := Point(CX - Round(Raio * 0.72), CY + Round(Raio * 1.35));

  PtsFita2[0] := Point(CX + Raio div 10, CY + Raio div 2);
  PtsFita2[1] := Point(CX + Raio div 3, CY + Raio div 2);
  PtsFita2[2] := Point(CX + Round(Raio * 0.72), CY + Round(Raio * 1.35));
  PtsFita2[3] := Point(CX + Raio div 3, CY + Round(Raio * 1.55));

  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := CorFita;
  ACanvas.Pen.Color := CorOuro;
  ACanvas.Pen.Width := Max(2, Raio div 24);
  ACanvas.Polygon(PtsFita1);
  ACanvas.Polygon(PtsFita2);

  N := 48;
  SetLength(PtsSelo, N);
  for I := 0 to N - 1 do
  begin
    Ang := I * 2 * Pi / N;
    if (I mod 2) = 0 then Rad := Raio else Rad := Round(Raio * 0.89);
    PtsSelo[I] := Point(CX + Round(Cos(Ang) * Rad), CY + Round(Sin(Ang) * Rad));
  end;
  ACanvas.Brush.Color := CorOuro;
  ACanvas.Pen.Color := CorOuroEsc;
  ACanvas.Pen.Width := Max(1, Raio div 30);
  ACanvas.Polygon(PtsSelo);

  if Estilo = 1 then
    ACanvas.Brush.Color := CorPrimaria
  else if Estilo = 3 then
    ACanvas.Brush.Color := $00222299
  else
    ACanvas.Brush.Color := CorOuroEsc;
  ACanvas.Pen.Color := MisturarCor(CorOuro, clWhite, 0.45);
  ACanvas.Pen.Width := Max(2, Raio div 22);
  Rad := Round(Raio * 0.72);
  ACanvas.Ellipse(CX - Rad, CY - Rad, CX + Rad, CY + Rad);

  DesenharEstrela(ACanvas, CX, CY, Round(Raio * 0.42), Round(Raio * 0.18),
    MisturarCor(CorOuro, clWhite, 0.35));
end;

procedure DesenharTemaFundo(ACanvas: TCanvas; Larg, Alt: Integer;
  const Doc: TCertificadoDoc; EmVerso: Boolean);
var
  M, Esp, C, BordaEst: Integer;
  Pts: array of TPoint;
  Pic: TPicture;
  TemImgFundo: Boolean;
  ImgPath: string;
  CorFundoAtu: TColor;
begin
  if EmVerso then
  begin
    CorFundoAtu := Doc.VersoCorFundo;
    ImgPath := Doc.VersoImagemFundo;
    BordaEst := Doc.VersoBordaEstilo;
  end
  else
  begin
    CorFundoAtu := Doc.CorFundo;
    ImgPath := Doc.ImagemFundo;
    BordaEst := Doc.BordaEstilo;
  end;

  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := CorFundoAtu;
  ACanvas.FillRect(0, 0, Larg, Alt);

  Esp := Max(1, Doc.BordaEspessura);
  TemImgFundo := (Trim(ImgPath) <> '') and FileExists(ImgPath);

  if TemImgFundo then
  begin
    Pic := TPicture.Create;
    try
      try
        Pic.LoadFromFile(ImgPath);
        ACanvas.StretchDraw(Rect(0, 0, Larg, Alt), Pic.Graphic);
      except
        TemImgFundo := False;
      end;
    finally
      Pic.Free;
    end;
  end;

  if (not TemImgFundo) and (not EmVerso) then
  case Doc.Tema of
    0:
      begin
        ACanvas.Brush.Color := Doc.CorPrimaria;
        ACanvas.Pen.Style := psClear;
        ACanvas.FillRect(0, Alt - Round(Alt * 0.055), Larg, Alt);
        C := Round(Min(Larg, Alt) * 0.22);
        SetLength(Pts, 3);
        Pts[0] := Point(0, 0); Pts[1] := Point(C, 0); Pts[2] := Point(0, C);
        ACanvas.Polygon(Pts);
        Pts[0] := Point(Larg, 0); Pts[1] := Point(Larg - C, 0); Pts[2] := Point(Larg, C);
        ACanvas.Polygon(Pts);
        ACanvas.Pen.Style := psSolid;
      end;
    1:
      begin
        ACanvas.Pen.Style := psClear;
        ACanvas.Brush.Color := Doc.CorPrimaria;
        SetLength(Pts, 3);
        Pts[0] := Point(0, 0); Pts[1] := Point(Round(Larg * 0.30), 0); Pts[2] := Point(0, Round(Alt * 0.33));
        ACanvas.Polygon(Pts);
        ACanvas.Brush.Color := Doc.CorSecundaria;
        SetLength(Pts, 4);
        Pts[0] := Point(Round(Larg * 0.20), 0); Pts[1] := Point(Round(Larg * 0.26), 0);
        Pts[2] := Point(0, Round(Alt * 0.28)); Pts[3] := Point(0, Round(Alt * 0.22));
        ACanvas.Polygon(Pts);
        ACanvas.Brush.Color := Doc.CorPrimaria;
        SetLength(Pts, 3);
        Pts[0] := Point(Larg, Alt); Pts[1] := Point(Larg - Round(Larg * 0.30), Alt); Pts[2] := Point(Larg, Alt - Round(Alt * 0.33));
        ACanvas.Polygon(Pts);
        ACanvas.Brush.Color := Doc.CorSecundaria;
        SetLength(Pts, 4);
        Pts[0] := Point(Larg - Round(Larg * 0.20), Alt); Pts[1] := Point(Larg - Round(Larg * 0.26), Alt);
        Pts[2] := Point(Larg, Alt - Round(Alt * 0.28)); Pts[3] := Point(Larg, Alt - Round(Alt * 0.22));
        ACanvas.Polygon(Pts);
        ACanvas.Pen.Style := psSolid;
      end;
    2:
      begin
        M := Round(Min(Larg, Alt) * 0.045);
        ACanvas.Brush.Style := bsClear;
        ACanvas.Pen.Color := Doc.CorSecundaria;
        ACanvas.Pen.Width := Esp * 2;
        ACanvas.Rectangle(M, M, Larg - M, Alt - M);
        ACanvas.Pen.Width := Max(2, Esp);
        ACanvas.Rectangle(M + 18, M + 18, Larg - M - 18, Alt - M - 18);
        C := 42;
        ACanvas.Brush.Style := bsSolid;
        ACanvas.Brush.Color := Doc.CorSecundaria;
        ACanvas.FillRect(M, M, M + C, M + C);
        ACanvas.FillRect(Larg - M - C, M, Larg - M, M + C);
        ACanvas.FillRect(M, Alt - M - C, M + C, Alt - M);
        ACanvas.FillRect(Larg - M - C, Alt - M - C, Larg - M, Alt - M);
      end;
    3:
      begin
        ACanvas.Pen.Style := psClear;
        ACanvas.Brush.Color := Doc.CorPrimaria;
        SetLength(Pts, 3);
        Pts[0] := Point(0, 0); Pts[1] := Point(Round(Larg * 0.24), 0); Pts[2] := Point(0, Round(Alt * 0.30));
        ACanvas.Polygon(Pts);
        ACanvas.Brush.Color := Doc.CorSecundaria;
        SetLength(Pts, 4);
        Pts[0] := Point(Round(Larg * 0.16), 0); Pts[1] := Point(Round(Larg * 0.21), 0);
        Pts[2] := Point(0, Round(Alt * 0.25)); Pts[3] := Point(0, Round(Alt * 0.19));
        ACanvas.Polygon(Pts);
        ACanvas.Brush.Color := Doc.CorPrimaria;
        SetLength(Pts, 5);
        Pts[0] := Point(Round(Larg * 0.84), 0); Pts[1] := Point(Round(Larg * 0.93), 0);
        Pts[2] := Point(Round(Larg * 0.93), Round(Alt * 0.23));
        Pts[3] := Point(Round(Larg * 0.885), Round(Alt * 0.18));
        Pts[4] := Point(Round(Larg * 0.84), Round(Alt * 0.23));
        ACanvas.Polygon(Pts);
        ACanvas.Pen.Style := psSolid;
      end;
    4:
      begin
        ACanvas.Pen.Style := psClear;
        ACanvas.Brush.Color := Doc.CorPrimaria;
        SetLength(Pts, 3);
        Pts[0] := Point(Round(Larg * 0.65), 0); Pts[1] := Point(Larg, 0); Pts[2] := Point(Larg, Round(Alt * 0.36));
        ACanvas.Polygon(Pts);
        ACanvas.Brush.Color := Doc.CorSecundaria;
        SetLength(Pts, 3);
        Pts[0] := Point(Round(Larg * 0.78), 0); Pts[1] := Point(Larg, 0); Pts[2] := Point(Larg, Round(Alt * 0.24));
        ACanvas.Polygon(Pts);
        ACanvas.Brush.Color := Doc.CorSecundaria;
        SetLength(Pts, 3);
        Pts[0] := Point(0, Round(Alt * 0.62)); Pts[1] := Point(0, Alt); Pts[2] := Point(Round(Larg * 0.36), Alt);
        ACanvas.Polygon(Pts);
        ACanvas.Brush.Color := Doc.CorPrimaria;
        SetLength(Pts, 3);
        Pts[0] := Point(0, Round(Alt * 0.76)); Pts[1] := Point(0, Alt); Pts[2] := Point(Round(Larg * 0.24), Alt);
        ACanvas.Polygon(Pts);
        ACanvas.Pen.Style := psSolid;
      end;
    6:
      begin
        { Menção Honrosa Azul Saúde: arcos curvos sup. direito e inf. esquerdo }
        ACanvas.Brush.Style := bsClear;
        ACanvas.Pen.Color := Doc.CorSecundaria;
        ACanvas.Pen.Width := Round(Min(Larg, Alt) * 0.032);
        C := Round(Min(Larg, Alt) * 0.24);
        ACanvas.Arc(Larg - C, -C, Larg + C, C, Larg - C, 0, Larg, C);
        ACanvas.Arc(-C, Alt - C, C, Alt + C, 0, Alt - C, C, Alt);

        ACanvas.Pen.Color := Doc.CorPrimaria;
        ACanvas.Pen.Width := Round(Min(Larg, Alt) * 0.016);
        C := Round(Min(Larg, Alt) * 0.14);
        ACanvas.Arc(-C, Alt - C, C, Alt + C, 0, Alt - C, C, Alt);
      end;
    7:
      begin
        { Padrão Capacitação: moldura com faixas diagonais alternadas azul e vermelha }
        ACanvas.Pen.Style := psClear;
        C := 26; // espessura da faixa
        M := 56; // passo entre blocos
        { Topo e Base }
        Esp := 0;
        while Esp < Larg do
        begin
          if ((Esp div M) mod 2) = 0 then
            ACanvas.Brush.Color := Doc.CorSecundaria
          else
            ACanvas.Brush.Color := Doc.CorPrimaria;
          SetLength(Pts, 4);
          Pts[0] := Point(Esp + 14, 0);
          Pts[1] := Point(Esp + 44, 0);
          Pts[2] := Point(Esp + 30, C);
          Pts[3] := Point(Esp, C);
          ACanvas.Polygon(Pts);

          Pts[0] := Point(Esp + 14, Alt - C);
          Pts[1] := Point(Esp + 44, Alt - C);
          Pts[2] := Point(Esp + 30, Alt);
          Pts[3] := Point(Esp, Alt);
          ACanvas.Polygon(Pts);
          Inc(Esp, M);
        end;
        { Esquerda e Direita }
        Esp := C + 10;
        while Esp < Alt - C do
        begin
          if ((Esp div M) mod 2) = 0 then
            ACanvas.Brush.Color := Doc.CorPrimaria
          else
            ACanvas.Brush.Color := Doc.CorSecundaria;
          SetLength(Pts, 4);
          Pts[0] := Point(0, Esp);
          Pts[1] := Point(C, Esp + 14);
          Pts[2] := Point(C, Esp + 44);
          Pts[3] := Point(0, Esp + 30);
          ACanvas.Polygon(Pts);

          Pts[0] := Point(Larg - C, Esp);
          Pts[1] := Point(Larg, Esp + 14);
          Pts[2] := Point(Larg, Esp + 44);
          Pts[3] := Point(Larg - C, Esp + 30);
          ACanvas.Polygon(Pts);
          Inc(Esp, M);
        end;
        ACanvas.Pen.Style := psSolid;
      end;
  end;

  M := Round(Min(Larg, Alt) * 0.032);
  ACanvas.Brush.Style := bsClear;
  case BordaEst of
    1:
      begin
        ACanvas.Pen.Color := Doc.CorSecundaria;
        ACanvas.Pen.Width := Esp;
        ACanvas.Rectangle(M, M, Larg - M, Alt - M);
      end;
    2:
      begin
        ACanvas.Pen.Color := Doc.CorSecundaria;
        ACanvas.Pen.Width := Esp;
        ACanvas.Rectangle(M, M, Larg - M, Alt - M);
        ACanvas.Pen.Width := Max(1, Esp div 2);
        ACanvas.Rectangle(M + 14, M + 14, Larg - M - 14, Alt - M - 14);
      end;
    3:
      begin
        C := Round(Min(Larg, Alt) * 0.16);
        ACanvas.Pen.Color := Doc.CorSecundaria;
        ACanvas.Pen.Width := Esp + 2;
        ACanvas.MoveTo(M, M + C); ACanvas.LineTo(M, M); ACanvas.LineTo(M + C, M);
        ACanvas.MoveTo(Larg - M - C, M); ACanvas.LineTo(Larg - M, M); ACanvas.LineTo(Larg - M, M + C);
        ACanvas.MoveTo(M, Alt - M - C); ACanvas.LineTo(M, Alt - M); ACanvas.LineTo(M + C, Alt - M);
        ACanvas.MoveTo(Larg - M - C, Alt - M); ACanvas.LineTo(Larg - M, Alt - M); ACanvas.LineTo(Larg - M, Alt - M - C);
      end;
  end;
end;

procedure DesenharTextoComEfeitos(ACanvas: TCanvas; const RTxt: TRect; const S: string;
  Flags: Cardinal; const E: TCertElemento; const Doc: TCertificadoDoc);
var
  RPass: TRect;
  K, Steps, D: Integer;
  CorSombra, Cor3D, CorBrilho: TColor;
begin
  if Trim(S) = '' then Exit;
  ACanvas.Brush.Style := bsClear;

  if E.EfeitoSombra then
  begin
    CorSombra := MisturarCor(E.SombraCor, Doc.CorFundo, 0.35);
    ACanvas.Font.Color := CorSombra;
    RPass := RTxt;
    Types.OffsetRect(RPass, Max(1, E.SombraDist), Max(1, E.SombraDist));
    DrawText(ACanvas.Handle, PChar(S), Length(S), RPass, Flags);
  end;

  if E.EfeitoBrilho then
  begin
    CorBrilho := MisturarCor(E.CorBorda, clWhite, 0.45);
    ACanvas.Font.Color := CorBrilho;
    for K := -2 to 2 do
      if K <> 0 then
      begin
        RPass := RTxt; Types.OffsetRect(RPass, K, 0);
        DrawText(ACanvas.Handle, PChar(S), Length(S), RPass, Flags);
        RPass := RTxt; Types.OffsetRect(RPass, 0, K);
        DrawText(ACanvas.Handle, PChar(S), Length(S), RPass, Flags);
      end;
  end;

  if E.Efeito3D then
  begin
    Steps := EnsureRange(E.SombraDist, 3, 16);
    Cor3D := MisturarCor(E.CorTexto, clBlack, 0.48);
    ACanvas.Font.Color := Cor3D;
    for K := Steps downto 1 do
    begin
      RPass := RTxt;
      Types.OffsetRect(RPass, K, K);
      DrawText(ACanvas.Handle, PChar(S), Length(S), RPass, Flags);
    end;
    ACanvas.Font.Color := MisturarCor(E.CorTexto, clWhite, 0.55);
    RPass := RTxt;
    Types.OffsetRect(RPass, -1, -1);
    DrawText(ACanvas.Handle, PChar(S), Length(S), RPass, Flags);
  end;

  if E.EfeitoContorno then
  begin
    D := Max(1, Min(5, E.EspessuraBorda));
    if E.EspessuraBorda = 0 then D := 2;
    ACanvas.Font.Color := E.CorBorda;
    for K := -1 to 1 do
      for Steps := -1 to 1 do
        if (K <> 0) or (Steps <> 0) then
        begin
          RPass := RTxt;
          Types.OffsetRect(RPass, K * D, Steps * D);
          DrawText(ACanvas.Handle, PChar(S), Length(S), RPass, Flags);
        end;
  end;

  ACanvas.Font.Color := E.CorTexto;
  RPass := RTxt;
  DrawText(ACanvas.Handle, PChar(S), Length(S), RPass, Flags);
end;

procedure DesenharElementoCore(ACanvas: TCanvas; const E: TCertElemento;
  const Doc: TCertificadoDoc; const TextoRender: string);
var
  R, RTxt, RSombra: TRect;
  Flags: Cardinal;
  Pic: TPicture;
  QR: TQRCodeImpressao;
  Estilos: TFontStyles;
  S: string;
begin
  R := Rect(E.X, E.Y, E.X + E.W, E.Y + E.H);

  if E.EfeitoSombra and ((not E.FundoTransparente) or (E.Tipo in [tecCaixa, tecImagem, tecQR, tecFaixa])) then
  begin
    RSombra := R;
    Types.OffsetRect(RSombra, Max(1, E.SombraDist), Max(1, E.SombraDist));
    ACanvas.Brush.Style := bsSolid;
    ACanvas.Brush.Color := MisturarCor(E.SombraCor, Doc.CorFundo, 0.45);
    ACanvas.Pen.Style := psClear;
    ACanvas.FillRect(RSombra);
    ACanvas.Pen.Style := psSolid;
  end;

  if (not E.FundoTransparente) and (E.CorFundo <> clNone) then
  begin
    if E.EfeitoDegrade then
      ACanvas.GradientFill(R, E.CorFundo, E.CorBorda, gdVertical)
    else
    begin
      ACanvas.Brush.Style := bsSolid;
      ACanvas.Brush.Color := E.CorFundo;
      ACanvas.Pen.Style := psClear;
      ACanvas.FillRect(R);
      ACanvas.Pen.Style := psSolid;
    end;
    if E.EfeitoBrilho then
    begin
      ACanvas.Brush.Style := bsSolid;
      ACanvas.Brush.Color := MisturarCor(E.CorFundo, clWhite, 0.35);
      ACanvas.Pen.Style := psClear;
      ACanvas.FillRect(R.Left + 2, R.Top + 2, R.Right - 2, R.Top + (R.Bottom - R.Top) * 2 div 5);
      ACanvas.Pen.Style := psSolid;
    end;
    if E.Efeito3D then
    begin
      ACanvas.Pen.Width := 3;
      ACanvas.Pen.Color := MisturarCor(E.CorFundo, clWhite, 0.55);
      ACanvas.MoveTo(R.Left, R.Bottom); ACanvas.LineTo(R.Left, R.Top); ACanvas.LineTo(R.Right, R.Top);
      ACanvas.Pen.Color := MisturarCor(E.CorFundo, clBlack, 0.40);
      ACanvas.MoveTo(R.Right, R.Top); ACanvas.LineTo(R.Right, R.Bottom); ACanvas.LineTo(R.Left, R.Bottom);
    end;
  end;

  if ((E.EspessuraBorda > 0) or E.EfeitoContorno) and (E.CorBorda <> clNone) and
     not (E.Tipo in [tecLinha, tecMoldura, tecCantoneira, tecEstrelas, tecMarcaDagua, tecTexto]) then
  begin
    ACanvas.Brush.Style := bsClear;
    ACanvas.Pen.Color := E.CorBorda;
    ACanvas.Pen.Width := Max(2, E.EspessuraBorda);
    ACanvas.Rectangle(R);
  end;

  case E.Tipo of
    tecTexto, tecCaixa:
      begin
        if Trim(TextoRender) = '' then Exit;
        ACanvas.Brush.Style := bsClear;
        ACanvas.Font.Name := E.FonteNome;
        ACanvas.Font.Size := Max(6, E.FonteTam);
        Estilos := [];
        if E.Negrito then Include(Estilos, fsBold);
        if E.Italico then Include(Estilos, fsItalic);
        if E.Sublinhado then Include(Estilos, fsUnderline);
        ACanvas.Font.Style := Estilos;

        RTxt := Rect(R.Left + 8, R.Top + 4, R.Right - 8, R.Bottom - 4);
        Flags := DT_WORDBREAK or DT_NOPREFIX;
        case E.Alinhamento of
          taCenter: Flags := Flags or DT_CENTER;
          taRightJustify: Flags := Flags or DT_RIGHT;
        else
          Flags := Flags or DT_LEFT;
        end;
        S := TextoRender;
        DesenharTextoComEfeitos(ACanvas, RTxt, S, Flags, E, Doc);
      end;

    tecLinha:
      begin
        ACanvas.Pen.Color := E.CorTexto;
        ACanvas.Pen.Width := Max(1, E.EspessuraBorda);
        ACanvas.MoveTo(R.Left, (R.Top + R.Bottom) div 2);
        ACanvas.LineTo(R.Right, (R.Top + R.Bottom) div 2);
        if E.EstiloExtra = 1 then
        begin
          ACanvas.Pen.Width := Max(1, E.EspessuraBorda div 2);
          ACanvas.MoveTo(R.Left, (R.Top + R.Bottom) div 2 + 8);
          ACanvas.LineTo(R.Right, (R.Top + R.Bottom) div 2 + 8);
        end;
      end;

    tecSelo:
      begin
        DesenharSelo(ACanvas, R, E.EstiloExtra, Doc.CorPrimaria, Doc.CorSecundaria);
      end;

    tecImagem:
      begin
        if (E.ImagemPath <> '') and FileExists(E.ImagemPath) then
        begin
          Pic := TPicture.Create;
          try
            try
              Pic.LoadFromFile(E.ImagemPath);
              if E.ImagemTransparente and (Pic.Graphic <> nil) then
              begin
                Pic.Graphic.Transparent := True;
                if Pic.Graphic is TBitmap then
                begin
                  TBitmap(Pic.Graphic).TransparentMode := tmFixed;
                  TBitmap(Pic.Graphic).TransparentColor := clWhite;
                end;
              end;
              if E.ImagemStretch or (Pic.Width <= 0) or (Pic.Height <= 0) then
                ACanvas.StretchDraw(R, Pic.Graphic)
              else
              begin
                // Ajuste proporcional centralizado dentro de R
                if (Pic.Width / Pic.Height) > ((R.Right - R.Left) / Max(1, R.Bottom - R.Top)) then
                begin
                  RTxt.Left := R.Left;
                  RTxt.Right := R.Right;
                  RTxt.Top := R.Top + ((R.Bottom - R.Top) - Round((R.Right - R.Left) * Pic.Height / Pic.Width)) div 2;
                  RTxt.Bottom := RTxt.Top + Round((R.Right - R.Left) * Pic.Height / Pic.Width);
                end
                else
                begin
                  RTxt.Top := R.Top;
                  RTxt.Bottom := R.Bottom;
                  RTxt.Left := R.Left + ((R.Right - R.Left) - Round((R.Bottom - R.Top) * Pic.Width / Pic.Height)) div 2;
                  RTxt.Right := RTxt.Left + Round((R.Bottom - R.Top) * Pic.Width / Pic.Height);
                end;
                ACanvas.StretchDraw(RTxt, Pic.Graphic);
              end;
            except
            end;
          finally
            Pic.Free;
          end;
        end
        else
        begin
          ACanvas.Brush.Style := bsSolid;
          ACanvas.Brush.Color := $00ECE8E1;
          ACanvas.Pen.Color := $00A0A0A0;
          ACanvas.Pen.Width := 2;
          ACanvas.Rectangle(R);
          ACanvas.Font.Name := 'Segoe UI';
          ACanvas.Font.Size := 16;
          ACanvas.Font.Color := $00606060;
          ACanvas.Brush.Style := bsClear;
          S := Tr('Imagem / Logo');
          RTxt := R;
          DrawText(ACanvas.Handle, PChar(S), Length(S), RTxt, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
        end;
      end;

    tecQR:
      begin
        S := Trim(TextoRender);
        if S = '' then S := 'https://meusite.com.br';
        QR := TQRCodeImpressao.Create(nil);
        try
          QR.Text := S;
          try
            QR.DesenharLegivel(ACanvas, R);
          except
            ACanvas.Brush.Style := bsSolid;
            ACanvas.Brush.Color := clWhite;
            ACanvas.Rectangle(R);
          end;
        finally
          QR.Free;
        end;
      end;

    tecMoldura:
      begin
        ACanvas.Brush.Style := bsClear;
        if E.CorBorda <> clNone then
          ACanvas.Pen.Color := E.CorBorda
        else
          ACanvas.Pen.Color := Doc.CorPrimaria;
        ACanvas.Pen.Width := Max(2, E.EspessuraBorda);
        if E.EstiloExtra = 3 then
          ACanvas.Pen.Style := psDash
        else
          ACanvas.Pen.Style := psSolid;
        ACanvas.Rectangle(R);
        ACanvas.Pen.Style := psSolid;
        if E.EstiloExtra = 1 then
        begin
          ACanvas.Pen.Width := Max(1, E.EspessuraBorda div 2);
          ACanvas.Rectangle(Rect(R.Left + 14, R.Top + 14, R.Right - 14, R.Bottom - 14));
        end
        else if E.EstiloExtra = 2 then
        begin
          ACanvas.Brush.Style := bsSolid;
          ACanvas.Brush.Color := E.CorTexto;
          ACanvas.Pen.Style := psClear;
          ACanvas.FillRect(R.Left, R.Top, R.Left + 26, R.Top + 26);
          ACanvas.FillRect(R.Right - 26, R.Top, R.Right, R.Top + 26);
          ACanvas.FillRect(R.Left, R.Bottom - 26, R.Left + 26, R.Bottom);
          ACanvas.FillRect(R.Right - 26, R.Bottom - 26, R.Right, R.Bottom);
          ACanvas.Pen.Style := psSolid;
        end;
      end;

    tecCantoneira:
      begin
        ACanvas.Pen.Style := psClear;
        ACanvas.Brush.Style := bsSolid;
        ACanvas.Brush.Color := E.CorTexto;
        case E.EstiloExtra of
          1: // Triângulo Sup. Esquerdo
            begin
              ACanvas.Polygon([Point(R.Left, R.Top), Point(R.Right, R.Top), Point(R.Left, R.Bottom)]);
              ACanvas.Brush.Color := E.CorBorda;
              ACanvas.Polygon([Point(R.Left, R.Top), Point(R.Left + (R.Right - R.Left) div 2, R.Top),
                Point(R.Left, R.Top + (R.Bottom - R.Top) div 2)]);
            end;
          2: // Triângulo Sup. Direito
            begin
              ACanvas.Polygon([Point(R.Left, R.Top), Point(R.Right, R.Top), Point(R.Right, R.Bottom)]);
              ACanvas.Brush.Color := E.CorBorda;
              ACanvas.Polygon([Point(R.Right - (R.Right - R.Left) div 2, R.Top), Point(R.Right, R.Top),
                Point(R.Right, R.Top + (R.Bottom - R.Top) div 2)]);
            end;
          3: // Triângulo Inf. Esquerdo
            begin
              ACanvas.Polygon([Point(R.Left, R.Top), Point(R.Left, R.Bottom), Point(R.Right, R.Bottom)]);
              ACanvas.Brush.Color := E.CorBorda;
              ACanvas.Polygon([Point(R.Left, R.Bottom - (R.Bottom - R.Top) div 2), Point(R.Left, R.Bottom),
                Point(R.Left + (R.Right - R.Left) div 2, R.Bottom)]);
            end;
          4: // Triângulo Inf. Direito
            begin
              ACanvas.Polygon([Point(R.Right, R.Top), Point(R.Right, R.Bottom), Point(R.Left, R.Bottom)]);
              ACanvas.Brush.Color := E.CorBorda;
              ACanvas.Polygon([Point(R.Right, R.Bottom - (R.Bottom - R.Top) div 2), Point(R.Right, R.Bottom),
                Point(R.Right - (R.Right - R.Left) div 2, R.Bottom)]);
            end;
        else
          begin // 0: Canto L Clássico
            ACanvas.FillRect(R.Left, R.Top, R.Right, R.Top + Max(6, (R.Bottom - R.Top) div 7));
            ACanvas.FillRect(R.Left, R.Top, R.Left + Max(6, (R.Right - R.Left) div 7), R.Bottom);
            ACanvas.Brush.Color := E.CorBorda;
            ACanvas.FillRect(R.Left + 14, R.Top + 14, R.Right - 10, R.Top + 20);
            ACanvas.FillRect(R.Left + 14, R.Top + 14, R.Left + 20, R.Bottom - 10);
          end;
        end;
        ACanvas.Pen.Style := psSolid;
      end;

    tecFaixa:
      begin
        ACanvas.Pen.Style := psClear;
        ACanvas.Brush.Style := bsSolid;
        if E.CorFundo <> clNone then
          ACanvas.Brush.Color := E.CorFundo
        else
          ACanvas.Brush.Color := Doc.CorPrimaria;
        if E.EstiloExtra = 1 then
        begin
          // Marcador vertical com corte em V embaixo
          ACanvas.Polygon([
            Point(R.Left, R.Top),
            Point(R.Right, R.Top),
            Point(R.Right, R.Bottom),
            Point((R.Left + R.Right) div 2, R.Bottom - Max(16, (R.Bottom - R.Top) div 5)),
            Point(R.Left, R.Bottom)
          ]);
        end
        else if E.EstiloExtra >= 2 then
        begin
          // Faixa arredondada
          ACanvas.RoundRect(R.Left, R.Top, R.Right, R.Bottom, 24, 24);
        end
        else
        begin
          // Faixa horizontal com pontas em V
          ACanvas.Polygon([
            Point(R.Left, R.Top),
            Point(R.Right, R.Top),
            Point(R.Right - Max(16, (R.Bottom - R.Top) div 3), (R.Top + R.Bottom) div 2),
            Point(R.Right, R.Bottom),
            Point(R.Left, R.Bottom),
            Point(R.Left + Max(16, (R.Bottom - R.Top) div 3), (R.Top + R.Bottom) div 2)
          ]);
        end;
        ACanvas.Pen.Style := psSolid;
        if Trim(TextoRender) <> '' then
        begin
          ACanvas.Brush.Style := bsClear;
          ACanvas.Font.Name := E.FonteNome;
          ACanvas.Font.Size := Max(6, E.FonteTam);
          ACanvas.Font.Color := E.CorTexto;
          Estilos := [];
          if E.Negrito then Include(Estilos, fsBold);
          if E.Italico then Include(Estilos, fsItalic);
          if E.Sublinhado then Include(Estilos, fsUnderline);
          ACanvas.Font.Style := Estilos;
          RTxt := Rect(R.Left + 16, R.Top + 4, R.Right - 16, R.Bottom - 4);
          S := TextoRender;
          DrawText(ACanvas.Handle, PChar(S), Length(S), RTxt,
            DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
        end;
      end;

    tecEstrelas:
      begin
        if E.EstiloExtra = 1 then
        begin
          // 3 estrelas em linha
          DesenharEstrela(ACanvas, (R.Left + R.Right) div 2 - (R.Right - R.Left) div 4, (R.Top + R.Bottom) div 2,
            Min(R.Right - R.Left, R.Bottom - R.Top) div 3, Min(R.Right - R.Left, R.Bottom - R.Top) div 7, E.CorTexto);
          DesenharEstrela(ACanvas, (R.Left + R.Right) div 2, (R.Top + R.Bottom) div 2,
            Min(R.Right - R.Left, R.Bottom - R.Top) * 2 div 5, Min(R.Right - R.Left, R.Bottom - R.Top) div 6, E.CorTexto);
          DesenharEstrela(ACanvas, (R.Left + R.Right) div 2 + (R.Right - R.Left) div 4, (R.Top + R.Bottom) div 2,
            Min(R.Right - R.Left, R.Bottom - R.Top) div 3, Min(R.Right - R.Left, R.Bottom - R.Top) div 7, E.CorTexto);
        end
        else if E.EstiloExtra >= 2 then
        begin
          // 1 estrela central
          DesenharEstrela(ACanvas, (R.Left + R.Right) div 2, (R.Top + R.Bottom) div 2,
            Min(R.Right - R.Left, R.Bottom - R.Top) * 2 div 5, Min(R.Right - R.Left, R.Bottom - R.Top) div 6, E.CorTexto);
        end
        else
        begin
          // 5 estrelas em arco
          DesenharEstrela(ACanvas, (R.Left + R.Right) div 2, (R.Top + R.Bottom) div 2 - (R.Bottom - R.Top) div 10,
            Min(R.Right - R.Left, R.Bottom - R.Top) div 3, Min(R.Right - R.Left, R.Bottom - R.Top) div 8, E.CorTexto);
          DesenharEstrela(ACanvas, (R.Left + R.Right) div 2 - (R.Right - R.Left) div 5, (R.Top + R.Bottom) div 2,
            Min(R.Right - R.Left, R.Bottom - R.Top) div 4, Min(R.Right - R.Left, R.Bottom - R.Top) div 10, E.CorTexto);
          DesenharEstrela(ACanvas, (R.Left + R.Right) div 2 + (R.Right - R.Left) div 5, (R.Top + R.Bottom) div 2,
            Min(R.Right - R.Left, R.Bottom - R.Top) div 4, Min(R.Right - R.Left, R.Bottom - R.Top) div 10, E.CorTexto);
          DesenharEstrela(ACanvas, (R.Left + R.Right) div 2 - (R.Right - R.Left) * 38 div 100, (R.Top + R.Bottom) div 2 + (R.Bottom - R.Top) div 10,
            Min(R.Right - R.Left, R.Bottom - R.Top) div 5, Min(R.Right - R.Left, R.Bottom - R.Top) div 12, E.CorTexto);
          DesenharEstrela(ACanvas, (R.Left + R.Right) div 2 + (R.Right - R.Left) * 38 div 100, (R.Top + R.Bottom) div 2 + (R.Bottom - R.Top) div 10,
            Min(R.Right - R.Left, R.Bottom - R.Top) div 5, Min(R.Right - R.Left, R.Bottom - R.Top) div 12, E.CorTexto);
        end;
      end;

    tecMarcaDagua:
      begin
        if Trim(TextoRender) <> '' then
        begin
          ACanvas.Brush.Style := bsClear;
          ACanvas.Font.Name := E.FonteNome;
          ACanvas.Font.Size := Max(12, E.FonteTam);
          ACanvas.Font.Color := E.CorTexto;
          Estilos := [];
          if E.Negrito then Include(Estilos, fsBold);
          if E.Italico then Include(Estilos, fsItalic);
          ACanvas.Font.Style := Estilos;
          RTxt := R;
          S := TextoRender;
          DesenharTextoComEfeitos(ACanvas, RTxt, S,
            DT_CENTER or DT_VCENTER or DT_WORDBREAK or DT_NOPREFIX, E, Doc);
        end;
      end;
  end;
end;

procedure DesenharElemento(ACanvas: TCanvas; const E: TCertElemento;
  const Doc: TCertificadoDoc; const TextoRender: string);
var
  BmpBase, BmpFx: TBitmap;
  ELoc: TCertElemento;
  RBuf: TRect;
  Marg, W, H, Row, Col, Alpha, InvAlpha: Integer;
  PBase, PFx: PByte;
begin
  if not E.Visivel then Exit;
  if E.Opacidade >= 100 then
  begin
    DesenharElementoCore(ACanvas, E, Doc, TextoRender);
    Exit;
  end;

  Marg := 24;
  RBuf := Rect(Max(0, E.X - Marg), Max(0, E.Y - Marg), E.X + E.W + Marg, E.Y + E.H + Marg);
  W := RBuf.Right - RBuf.Left;
  H := RBuf.Bottom - RBuf.Top;
  if (W <= 0) or (H <= 0) then Exit;

  BmpBase := TBitmap.Create;
  BmpFx := TBitmap.Create;
  try
    BmpBase.PixelFormat := pf32bit;
    BmpBase.SetSize(W, H);
    BmpBase.Canvas.CopyRect(Rect(0, 0, W, H), ACanvas, RBuf);

    BmpFx.PixelFormat := pf32bit;
    BmpFx.SetSize(W, H);
    BmpFx.Canvas.Draw(0, 0, BmpBase);

    ELoc := E;
    ELoc.X := E.X - RBuf.Left;
    ELoc.Y := E.Y - RBuf.Top;
    DesenharElementoCore(BmpFx.Canvas, ELoc, Doc, TextoRender);

    Alpha := EnsureRange(E.Opacidade, 10, 100) * 255 div 100;
    InvAlpha := 255 - Alpha;
    BmpBase.BeginUpdate;
    BmpFx.BeginUpdate;
    try
      for Row := 0 to H - 1 do
      begin
        PBase := BmpBase.ScanLine[Row];
        PFx := BmpFx.ScanLine[Row];
        for Col := 0 to W * 4 - 1 do
        begin
          PBase^ := Byte((Integer(PBase^) * InvAlpha + Integer(PFx^) * Alpha) div 255);
          Inc(PBase);
          Inc(PFx);
        end;
      end;
    finally
      BmpFx.EndUpdate;
      BmpBase.EndUpdate;
    end;

    ACanvas.Draw(RBuf.Left, RBuf.Top, BmpBase);
  finally
    BmpFx.Free;
    BmpBase.Free;
  end;
end;

{ TCertCanvas }

constructor TCertCanvas.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FOwnerForm := AOwner;
  TabStop := True;
  DoubleBuffered := True;
  FBuffer := TBitmap.Create;
  FEscala := 0.5;
  FAlcaAtiva := -1;
end;

destructor TCertCanvas.Destroy;
begin
  FBuffer.Free;
  inherited Destroy;
end;

function TCertCanvas.PontoParaCanvas(P: TPoint): TPoint;
begin
  if FEscala <= 0.01 then FEscala := 0.5;
  Result.X := Round(P.X / FEscala);
  Result.Y := Round(P.Y / FEscala);
end;

function TCertCanvas.CanvasParaTela(R: TRect): TRect;
begin
  Result.Left := Round(R.Left * FEscala);
  Result.Top := Round(R.Top * FEscala);
  Result.Right := Round(R.Right * FEscala);
  Result.Bottom := Round(R.Bottom * FEscala);
end;

function TCertCanvas.AlcaEmPonto(const R: TRect; P: TPoint): Integer;
var
  Alcas: array[0..7] of TPoint;
  I, MX, MY: Integer;
begin
  Result := -1;
  MX := (R.Left + R.Right) div 2;
  MY := (R.Top + R.Bottom) div 2;
  Alcas[0] := Point(R.Left, R.Top);
  Alcas[1] := Point(MX, R.Top);
  Alcas[2] := Point(R.Right, R.Top);
  Alcas[3] := Point(R.Right, MY);
  Alcas[4] := Point(R.Right, R.Bottom);
  Alcas[5] := Point(MX, R.Bottom);
  Alcas[6] := Point(R.Left, R.Bottom);
  Alcas[7] := Point(R.Left, MY);
  for I := 0 to 7 do
    if (Abs(P.X - Alcas[I].X) <= 6) and (Abs(P.Y - Alcas[I].Y) <= 6) then
      Exit(I);
end;

procedure TCertCanvas.DesenharAlcas(ACanvas: TCanvas; const R: TRect);
var
  Alcas: array[0..7] of TPoint;
  I, MX, MY: Integer;
begin
  ACanvas.Brush.Style := bsClear;
  ACanvas.Pen.Color := $00D77800;
  ACanvas.Pen.Style := psDash;
  ACanvas.Pen.Width := 1;
  ACanvas.Rectangle(R);

  MX := (R.Left + R.Right) div 2;
  MY := (R.Top + R.Bottom) div 2;
  Alcas[0] := Point(R.Left, R.Top);
  Alcas[1] := Point(MX, R.Top);
  Alcas[2] := Point(R.Right, R.Top);
  Alcas[3] := Point(R.Right, MY);
  Alcas[4] := Point(R.Right, R.Bottom);
  Alcas[5] := Point(MX, R.Bottom);
  Alcas[6] := Point(R.Left, R.Bottom);
  Alcas[7] := Point(R.Left, MY);

  ACanvas.Pen.Style := psSolid;
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := clWhite;
  ACanvas.Pen.Color := $00D77800;
  for I := 0 to 7 do
    ACanvas.Rectangle(Alcas[I].X - 4, Alcas[I].Y - 4, Alcas[I].X + 5, Alcas[I].Y + 5);
end;

procedure TCertCanvas.AtualizarBuffer;
var
  Frm: TfrmCertificado;
  Bmp: TBitmap;
begin
  if not (FOwnerForm is TfrmCertificado) then Exit;
  Frm := TfrmCertificado(FOwnerForm);
  Bmp := Frm.RenderizarBitmap(Frm.FEditandoVerso);
  try
    FBuffer.Assign(Bmp);
  finally
    Bmp.Free;
  end;
  Invalidate;
end;

procedure TCertCanvas.Paint;
var
  Frm: TfrmCertificado;
  RSel: TRect;
  E: TCertElemento;
begin
  inherited Paint;
  if FBuffer.Width > 0 then
    Canvas.StretchDraw(Rect(0, 0, Width, Height), FBuffer);

  if FOwnerForm is TfrmCertificado then
  begin
    Frm := TfrmCertificado(FOwnerForm);
    if (Frm.FSelecionadoIdx >= 0) and (Frm.FSelecionadoIdx < Frm.QtdElementosAtivos) then
    begin
      E := Frm.ObterElementoAtivo(Frm.FSelecionadoIdx);
      RSel := CanvasParaTela(Rect(E.X, E.Y, E.X + E.W, E.Y + E.H));
      DesenharAlcas(Canvas, RSel);
    end;
  end;
end;

procedure TCertCanvas.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Frm: TfrmCertificado;
  I, Alca: Integer;
  PCanvas: TPoint;
  RSel: TRect;
  E: TCertElemento;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if CanFocus then SetFocus;
  if (Button <> mbLeft) or not (FOwnerForm is TfrmCertificado) then Exit;

  Frm := TfrmCertificado(FOwnerForm);
  PCanvas := PontoParaCanvas(Point(X, Y));

  if (Frm.FSelecionadoIdx >= 0) and (Frm.FSelecionadoIdx < Frm.QtdElementosAtivos) then
  begin
    E := Frm.ObterElementoAtivo(Frm.FSelecionadoIdx);
    if not E.Bloqueado then
    begin
      RSel := CanvasParaTela(Rect(E.X, E.Y, E.X + E.W, E.Y + E.H));
      Alca := AlcaEmPonto(RSel, Point(X, Y));
      if Alca >= 0 then
      begin
        FArrastando := True;
        FAlcaAtiva := Alca;
        FInicioMouse := PCanvas;
        FInicioRect := Rect(E.X, E.Y, E.X + E.W, E.Y + E.H);
        Exit;
      end;
    end;
  end;

  for I := Frm.QtdElementosAtivos - 1 downto 0 do
  begin
    E := Frm.ObterElementoAtivo(I);
    if E.Visivel and PtInRect(Rect(E.X - 8, E.Y - 8, E.X + E.W + 8, E.Y + E.H + 8), PCanvas) then
    begin
      Frm.SelecionarElemento(I);
      if not E.Bloqueado then
      begin
        FArrastando := True;
        FAlcaAtiva := -1;
        FInicioMouse := PCanvas;
        FInicioRect := Rect(E.X, E.Y, E.X + E.W, E.Y + E.H);
      end;
      Exit;
    end;
  end;

  Frm.SelecionarElemento(-1);
end;

procedure TCertCanvas.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  Frm: TfrmCertificado;
  PCanvas: TPoint;
  DX, DY: Integer;
  R: TRect;
  E: TCertElemento;
begin
  inherited MouseMove(Shift, X, Y);
  if not (FOwnerForm is TfrmCertificado) then Exit;
  Frm := TfrmCertificado(FOwnerForm);

  if not FArrastando then
  begin
    if (Frm.FSelecionadoIdx >= 0) and (Frm.FSelecionadoIdx < Frm.QtdElementosAtivos) then
    begin
      E := Frm.ObterElementoAtivo(Frm.FSelecionadoIdx);
      R := CanvasParaTela(Rect(E.X, E.Y, E.X + E.W, E.Y + E.H));
      case AlcaEmPonto(R, Point(X, Y)) of
        0, 4: Cursor := crSizeNWSE;
        2, 6: Cursor := crSizeNESW;
        1, 5: Cursor := crSizeNS;
        3, 7: Cursor := crSizeWE;
      else
        Cursor := crDefault;
      end;
    end
    else
      Cursor := crDefault;
    Exit;
  end;

  if (Frm.FSelecionadoIdx < 0) or (Frm.FSelecionadoIdx >= Frm.QtdElementosAtivos) then Exit;
  PCanvas := PontoParaCanvas(Point(X, Y));
  DX := PCanvas.X - FInicioMouse.X;
  DY := PCanvas.Y - FInicioMouse.Y;
  R := FInicioRect;

  case FAlcaAtiva of
    -1: Types.OffsetRect(R, DX, DY);
    0: begin R.Left := Min(R.Left + DX, R.Right - 30); R.Top := Min(R.Top + DY, R.Bottom - 20); end;
    1: R.Top := Min(R.Top + DY, R.Bottom - 20);
    2: begin R.Right := Max(R.Right + DX, R.Left + 30); R.Top := Min(R.Top + DY, R.Bottom - 20); end;
    3: R.Right := Max(R.Right + DX, R.Left + 30);
    4: begin R.Right := Max(R.Right + DX, R.Left + 30); R.Bottom := Max(R.Bottom + DY, R.Top + 20); end;
    5: R.Bottom := Max(R.Bottom + DY, R.Top + 20);
    6: begin R.Left := Min(R.Left + DX, R.Right - 30); R.Bottom := Max(R.Bottom + DY, R.Top + 20); end;
    7: R.Left := Min(R.Left + DX, R.Right - 30);
  end;

  E := Frm.ObterElementoAtivo(Frm.FSelecionadoIdx);
  E.X := R.Left; E.Y := R.Top;
  E.W := R.Right - R.Left; E.H := R.Bottom - R.Top;
  Frm.DefinirElementoAtivo(Frm.FSelecionadoIdx, E);
  AtualizarBuffer;
  Frm.SincronizarInspetor;
end;

procedure TCertCanvas.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  FArrastando := False;
  FAlcaAtiva := -1;
end;

procedure TCertCanvas.DblClick;
var
  Frm: TfrmCertificado;
begin
  inherited DblClick;
  if not (FOwnerForm is TfrmCertificado) then Exit;
  Frm := TfrmCertificado(FOwnerForm);
  if (Frm.FSelecionadoIdx >= 0) and Frm.FMemoTexto.CanFocus then
  begin
    Frm.FMemoTexto.SetFocus;
    Frm.FMemoTexto.SelectAll;
  end;
end;

procedure TCertCanvas.KeyDown(var Key: Word; Shift: TShiftState);
var
  Frm: TfrmCertificado;
  Passo: Integer;
  E: TCertElemento;
begin
  inherited KeyDown(Key, Shift);
  if not (FOwnerForm is TfrmCertificado) then Exit;
  Frm := TfrmCertificado(FOwnerForm);
  if (Frm.FSelecionadoIdx < 0) or (Frm.FSelecionadoIdx >= Frm.QtdElementosAtivos) then Exit;

  if ssShift in Shift then Passo := 15 else Passo := 3;
  E := Frm.ObterElementoAtivo(Frm.FSelecionadoIdx);
  case Key of
    VK_LEFT:  Dec(E.X, Passo);
    VK_RIGHT: Inc(E.X, Passo);
    VK_UP:    Dec(E.Y, Passo);
    VK_DOWN:  Inc(E.Y, Passo);
    VK_DELETE:
      begin
        Frm.BtnCamadaDelClick(nil);
        Key := 0;
        Exit;
      end;
  else
    Exit;
  end;
  Key := 0;
  Frm.DefinirElementoAtivo(Frm.FSelecionadoIdx, E);
  AtualizarBuffer;
  Frm.SincronizarInspetor;
end;

procedure TCertCanvas.DragOver(Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
begin
  inherited DragOver(Source, X, Y, State, Accept);
  Accept := (Source is TComponent) and (Pos('ElemAdd_', TComponent(Source).Name) = 1);
end;

procedure TCertCanvas.DragDrop(Source: TObject; X, Y: Integer);
var
  Frm: TfrmCertificado;
  PCanvas: TPoint;
begin
  inherited DragDrop(Source, X, Y);
  if not (FOwnerForm is TfrmCertificado) then Exit;
  if not ((Source is TComponent) and (Pos('ElemAdd_', TComponent(Source).Name) = 1)) then Exit;
  Frm := TfrmCertificado(FOwnerForm);
  PCanvas := PontoParaCanvas(Point(X, Y));
  Frm.AdicionarElementoPorIndice(TComponent(Source).Tag, PCanvas.X, PCanvas.Y, True);
end;

{ TfrmCertificado }

constructor TfrmCertificado.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := Tr('Certificados — Modelo, Lote e Validação SHA-256');
  Width := 1340;
  Height := 840;
  Position := poScreenCenter;
  Font.Name := 'Segoe UI';
  Font.Size := 9;

  FSelecionadoIdx := -1;
  FEditandoVerso := False;
  FProximoElemId := 1;

  ConstruirInterface;
  GarantirCertificadosIniciais;
  CarregarListaCerts;
  FOldResize := OnResize;
  OnResize := @FormResizeHandler;
  AjustarZoomCanvas;
end;

destructor TfrmCertificado.Destroy;
begin
  inherited Destroy;
end;

function TfrmCertificado.Conexao: TZConnection;
begin
  if Assigned(fdmBase) then
  begin
    if not fdmBase.zcon.Connected then
      fdmBase.opendb;
    Result := fdmBase.zcon;
  end
  else
    Result := nil;
end;

procedure TfrmCertificado.DimensoesDoc(out LargPx, AltPx: Integer);
begin
  if OrientacaoPaisagem then
  begin
    LargPx := A4_LARG_H;
    AltPx := A4_ALT_H;
  end
  else
  begin
    LargPx := A4_LARG_V;
    AltPx := A4_ALT_V;
  end;
end;

function TfrmCertificado.OrientacaoPaisagem: Boolean;
begin
  Result := not SameText(FCert.Orientacao, 'V');
end;

function TfrmCertificado.QtdElementosAtivos: Integer;
begin
  if FEditandoVerso then
    Result := Length(FCert.VersoElementos)
  else
    Result := Length(FCert.Elementos);
end;

function TfrmCertificado.ObterElementoAtivo(Idx: Integer): TCertElemento;
begin
  if FEditandoVerso then
    Result := FCert.VersoElementos[Idx]
  else
    Result := FCert.Elementos[Idx];
end;

procedure TfrmCertificado.DefinirElementoAtivo(Idx: Integer; const E: TCertElemento);
begin
  if FEditandoVerso then
    FCert.VersoElementos[Idx] := E
  else
    FCert.Elementos[Idx] := E;
end;

procedure TfrmCertificado.AdicionarElementoAtivo(const E: TCertElemento);
var
  N: Integer;
begin
  if FEditandoVerso then
  begin
    N := Length(FCert.VersoElementos);
    SetLength(FCert.VersoElementos, N + 1);
    FCert.VersoElementos[N] := E;
  end
  else
  begin
    N := Length(FCert.Elementos);
    SetLength(FCert.Elementos, N + 1);
    FCert.Elementos[N] := E;
  end;
  FSelecionadoIdx := N;
end;

procedure TfrmCertificado.RemoverElementoAtivo(Idx: Integer);
var
  J: Integer;
begin
  if FEditandoVerso then
  begin
    for J := Idx to High(FCert.VersoElementos) - 1 do
      FCert.VersoElementos[J] := FCert.VersoElementos[J + 1];
    SetLength(FCert.VersoElementos, Length(FCert.VersoElementos) - 1);
  end
  else
  begin
    for J := Idx to High(FCert.Elementos) - 1 do
      FCert.Elementos[J] := FCert.Elementos[J + 1];
    SetLength(FCert.Elementos, Length(FCert.Elementos) - 1);
  end;
end;

procedure TfrmCertificado.TrocarElementosAtivos(Idx1, Idx2: Integer);
var
  Tmp: TCertElemento;
begin
  if FEditandoVerso then
  begin
    Tmp := FCert.VersoElementos[Idx1];
    FCert.VersoElementos[Idx1] := FCert.VersoElementos[Idx2];
    FCert.VersoElementos[Idx2] := Tmp;
  end
  else
  begin
    Tmp := FCert.Elementos[Idx1];
    FCert.Elementos[Idx1] := FCert.Elementos[Idx2];
    FCert.Elementos[Idx2] := Tmp;
  end;
end;

procedure TfrmCertificado.ConstruirInterface;
begin
  ConstruirBarraTopo;

  FPaginas := TPageControl.Create(Self);
  FPaginas.Parent := Self;
  FPaginas.Align := alClient;
  FPaginas.OnChange := @PaginasChange;

  FTabEtapa1 := TTabSheet.Create(FPaginas);
  FTabEtapa1.PageControl := FPaginas;
  FTabEtapa1.Caption := Tr('1. Modelo e Customização (Frente / Verso)');

  FTabEtapa2 := TTabSheet.Create(FPaginas);
  FTabEtapa2.PageControl := FPaginas;
  FTabEtapa2.Caption := Tr('2. Registro dos Dados em Lote');

  FTabEtapa3 := TTabSheet.Create(FPaginas);
  FTabEtapa3.PageControl := FPaginas;
  FTabEtapa3.Caption := Tr('3. Impressão em Lote & Validação SHA-256');

  ConstruirEtapa1;
  ConstruirEtapa2;
  ConstruirEtapa3;
end;

procedure TfrmCertificado.ConstruirBarraTopo;
var
  Lbl: TLabel;
begin
  FPainelTopo := TPanel.Create(Self);
  FPainelTopo.Parent := Self;
  FPainelTopo.Align := alTop;
  FPainelTopo.Height := 52;
  FPainelTopo.BevelOuter := bvNone;
  FPainelTopo.Color := $00F4F4F4;

  Lbl := TLabel.Create(FPainelTopo);
  Lbl.Parent := FPainelTopo;
  Lbl.Left := 10; Lbl.Top := 17;
  Lbl.Caption := Tr('Modelo:');
  Lbl.Font.Style := [fsBold];

  FComboCerts := TComboBox.Create(FPainelTopo);
  FComboCerts.Parent := FPainelTopo;
  FComboCerts.Left := 64; FComboCerts.Top := 13; FComboCerts.Width := 200;
  FComboCerts.Style := csDropDownList;
  FComboCerts.OnChange := @ComboCertsChange;

  FBtnNovo := TButton.Create(FPainelTopo);
  FBtnNovo.Parent := FPainelTopo;
  FBtnNovo.Left := 268; FBtnNovo.Top := 11; FBtnNovo.Width := 56; FBtnNovo.Height := 28;
  FBtnNovo.Caption := Tr('Novo');
  FBtnNovo.OnClick := @BtnNovoClick;

  FBtnSalvar := TButton.Create(FPainelTopo);
  FBtnSalvar.Parent := FPainelTopo;
  FBtnSalvar.Left := 328; FBtnSalvar.Top := 11; FBtnSalvar.Width := 62; FBtnSalvar.Height := 28;
  FBtnSalvar.Caption := Tr('Salvar');
  FBtnSalvar.OnClick := @BtnSalvarClick;

  FBtnRenomear := TButton.Create(FPainelTopo);
  FBtnRenomear.Parent := FPainelTopo;
  FBtnRenomear.Left := 394; FBtnRenomear.Top := 11; FBtnRenomear.Width := 74; FBtnRenomear.Height := 28;
  FBtnRenomear.Caption := Tr('Renomear');
  FBtnRenomear.OnClick := @BtnRenomearClick;

  FBtnDuplicar := TButton.Create(FPainelTopo);
  FBtnDuplicar.Parent := FPainelTopo;
  FBtnDuplicar.Left := 472; FBtnDuplicar.Top := 11; FBtnDuplicar.Width := 66; FBtnDuplicar.Height := 28;
  FBtnDuplicar.Caption := Tr('Duplicar');
  FBtnDuplicar.OnClick := @BtnDuplicarClick;

  FBtnExcluir := TButton.Create(FPainelTopo);
  FBtnExcluir.Parent := FPainelTopo;
  FBtnExcluir.Left := 542; FBtnExcluir.Top := 11; FBtnExcluir.Width := 60; FBtnExcluir.Height := 28;
  FBtnExcluir.Caption := Tr('Excluir');
  FBtnExcluir.OnClick := @BtnExcluirClick;

  FComboOrientacao := TComboBox.Create(FPainelTopo);
  FComboOrientacao.Parent := FPainelTopo;
  FComboOrientacao.Left := 610; FComboOrientacao.Top := 13; FComboOrientacao.Width := 138;
  FComboOrientacao.Style := csDropDownList;
  FComboOrientacao.Items.Add(Tr('Horizontal (Paisagem)'));
  FComboOrientacao.Items.Add(Tr('Vertical (Retrato)'));
  FComboOrientacao.ItemIndex := 0;
  FComboOrientacao.OnChange := @ComboOrientacaoChange;

  FComboFace := TComboBox.Create(FPainelTopo);
  FComboFace.Parent := FPainelTopo;
  FComboFace.Left := 754; FComboFace.Top := 13; FComboFace.Width := 132;
  FComboFace.Style := csDropDownList;
  FComboFace.Items.Add(Tr('Editando: Frente'));
  FComboFace.Items.Add(Tr('Editando: Verso'));
  FComboFace.ItemIndex := 0;
  FComboFace.OnChange := @ComboFaceChange;

  FComboZoom := TComboBox.Create(FPainelTopo);
  FComboZoom.Parent := FPainelTopo;
  FComboZoom.Left := 892; FComboZoom.Top := 13; FComboZoom.Width := 80;
  FComboZoom.Style := csDropDownList;
  FComboZoom.Items.Add(Tr('Ajustar'));
  FComboZoom.Items.Add('40%');
  FComboZoom.Items.Add('55%');
  FComboZoom.Items.Add('75%');
  FComboZoom.Items.Add('100%');
  FComboZoom.ItemIndex := 0;
  FComboZoom.OnChange := @ComboZoomChange;

  FBtnPreviaA4 := TButton.Create(FPainelTopo);
  FBtnPreviaA4.Parent := FPainelTopo;
  FBtnPreviaA4.Left := 980; FBtnPreviaA4.Top := 11; FBtnPreviaA4.Width := 94; FBtnPreviaA4.Height := 28;
  FBtnPreviaA4.Caption := Tr('Prévia A4');
  FBtnPreviaA4.OnClick := @BtnPreviaA4Click;

  FBtnImprimirA4 := TButton.Create(FPainelTopo);
  FBtnImprimirA4.Parent := FPainelTopo;
  FBtnImprimirA4.Left := 1078; FBtnImprimirA4.Top := 11; FBtnImprimirA4.Width := 96; FBtnImprimirA4.Height := 28;
  FBtnImprimirA4.Caption := Tr('Imprimir A4');
  FBtnImprimirA4.OnClick := @BtnImprimirA4Click;

  FBtnExportarPNG := TButton.Create(FPainelTopo);
  FBtnExportarPNG.Parent := FPainelTopo;
  FBtnExportarPNG.Left := 1178; FBtnExportarPNG.Top := 11; FBtnExportarPNG.Width := 106; FBtnExportarPNG.Height := 28;
  FBtnExportarPNG.Caption := Tr('Exportar PNG');
  FBtnExportarPNG.OnClick := @BtnExportarPNGClick;
end;

procedure TfrmCertificado.ConstruirEtapa1;
var
  Rodape: TPanel;
begin
  Rodape := TPanel.Create(FTabEtapa1);
  Rodape.Parent := FTabEtapa1;
  Rodape.Align := alBottom;
  Rodape.Height := 42;
  Rodape.BevelOuter := bvNone;
  Rodape.Color := $00EFEFEF;

  FBtnEtapa1Avancar := TButton.Create(Rodape);
  FBtnEtapa1Avancar.Parent := Rodape;
  FBtnEtapa1Avancar.Align := alRight;
  FBtnEtapa1Avancar.Width := 320;
  FBtnEtapa1Avancar.BorderSpacing.Around := 6;
  FBtnEtapa1Avancar.Caption := Tr('Avançar → Etapa 2: Registro dos Dados em Lote');
  FBtnEtapa1Avancar.Tag := 1;
  FBtnEtapa1Avancar.OnClick := @BtnIrEtapaClick;

  ConstruirPainelEsquerda(FTabEtapa1);
  ConstruirPainelDireita(FTabEtapa1);
  ConstruirCentro(FTabEtapa1);
end;

function CriarIconePaleta(Idx: Integer): TBitmap;
var
  C: TCanvas;
  R: TRect;
begin
  Result := TBitmap.Create;
  Result.SetSize(32, 32);
  C := Result.Canvas;
  C.Brush.Style := bsSolid;
  C.Brush.Color := clFuchsia;
  C.FillRect(0, 0, 32, 32);
  Result.Transparent := True;
  Result.TransparentColor := clFuchsia;

  R := Rect(3, 3, 29, 29);
  case Idx of
    0: // Título / Texto
      begin
        C.Font.Name := 'Georgia'; C.Font.Size := 16; C.Font.Style := [fsBold];
        C.Font.Color := $007A3B12; C.Brush.Style := bsClear;
        DrawText(C.Handle, 'T', 1, R, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
        C.Pen.Color := $004BA2C9; C.Pen.Width := 2;
        C.MoveTo(6, 27); C.LineTo(26, 27);
      end;
    1: // Nome Destaque
      begin
        C.Font.Name := 'Segoe Script'; C.Font.Size := 13; C.Font.Style := [fsBold, fsItalic];
        C.Font.Color := $004C2B1A; C.Brush.Style := bsClear;
        DrawText(C.Handle, 'Aa', 2, R, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
      end;
    2: // Curso / Carga Horária
      begin
        C.Pen.Color := $004C2B1A; C.Pen.Width := 2;
        C.MoveTo(5, 8); C.LineTo(27, 8);
        C.MoveTo(5, 15); C.LineTo(27, 15);
        C.Pen.Color := $004BA2C9;
        C.MoveTo(5, 22); C.LineTo(20, 22);
      end;
    3: // Data / Local
      begin
        C.Brush.Style := bsSolid; C.Brush.Color := clWhite;
        C.Pen.Color := $004C2B1A; C.Pen.Width := 2;
        C.Rectangle(4, 6, 28, 28);
        C.Brush.Color := $002244AA;
        C.FillRect(4, 6, 28, 12);
        C.Font.Name := 'Segoe UI'; C.Font.Size := 8; C.Font.Style := [fsBold];
        C.Font.Color := $004C2B1A; C.Brush.Style := bsClear;
        R := Rect(4, 12, 28, 28);
        DrawText(C.Handle, '12', 2, R, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
      end;
    4: // Linha / Assinatura
      begin
        C.Pen.Color := $002B2B2B; C.Pen.Width := 2;
        C.MoveTo(4, 22); C.LineTo(28, 22);
        C.Pen.Color := $008B4513;
        C.MoveTo(8, 16); C.LineTo(14, 10); C.LineTo(18, 15); C.LineTo(24, 9);
      end;
    5: // Selo / Medalha
      begin
        C.Brush.Style := bsSolid; C.Brush.Color := $004C2B1A; C.Pen.Color := $004BA2C9; C.Pen.Width := 1;
        C.Polygon([Point(11, 18), Point(8, 29), Point(14, 26)]);
        C.Polygon([Point(21, 18), Point(24, 29), Point(18, 26)]);
        C.Brush.Color := $004BA2C9; C.Pen.Color := $002B6A88; C.Pen.Width := 2;
        C.Ellipse(7, 4, 25, 22);
      end;
    6: // Imagem / Logo
      begin
        C.Brush.Style := bsSolid; C.Brush.Color := $00F4EFE6;
        C.Pen.Color := $005A5A5A; C.Pen.Width := 2;
        C.Rectangle(4, 5, 28, 27);
        C.Brush.Color := $004BA2C9; C.Pen.Style := psClear;
        C.Ellipse(19, 8, 24, 13);
        C.Brush.Color := $004C7A34;
        C.Polygon([Point(6, 25), Point(13, 15), Point(20, 25)]);
        C.Brush.Color := $003A6024;
        C.Polygon([Point(14, 25), Point(21, 17), Point(26, 25)]);
      end;
    7: // Caixa / Destaque
      begin
        C.Brush.Style := bsSolid; C.Brush.Color := $004C2B1A;
        C.Pen.Color := $004BA2C9; C.Pen.Width := 2;
        C.Rectangle(4, 8, 28, 24);
        C.Pen.Color := clWhite;
        C.MoveTo(9, 16); C.LineTo(23, 16);
      end;
    8: // QR Code
      begin
        C.Brush.Style := bsSolid; C.Brush.Color := clWhite;
        C.Pen.Color := clBlack; C.Pen.Width := 1;
        C.Rectangle(4, 4, 28, 28);
        C.Brush.Color := clBlack;
        C.FillRect(6, 6, 13, 13); C.FillRect(19, 6, 26, 13); C.FillRect(6, 19, 13, 26);
        C.FillRect(16, 16, 20, 20); C.FillRect(22, 22, 26, 26);
      end;
    9: // Moldura / Borda (Camada)
      begin
        C.Brush.Style := bsClear;
        C.Pen.Color := $004C2B1A; C.Pen.Width := 2;
        C.Rectangle(4, 4, 28, 28);
        C.Pen.Color := $004BA2C9; C.Pen.Width := 1;
        C.Rectangle(8, 8, 24, 24);
      end;
    10: // Ornamento de Canto (Camada)
      begin
        C.Pen.Style := psClear; C.Brush.Style := bsSolid;
        C.Brush.Color := $004C2B1A;
        C.Polygon([Point(4, 4), Point(26, 4), Point(4, 26)]);
        C.Brush.Color := $004BA2C9;
        C.Polygon([Point(4, 4), Point(16, 4), Point(4, 16)]);
      end;
    11: // Faixa / Ribbon (Camada)
      begin
        C.Pen.Style := psClear; C.Brush.Style := bsSolid;
        C.Brush.Color := $008B2323;
        C.Polygon([Point(4, 9), Point(28, 9), Point(23, 16), Point(28, 23), Point(4, 23), Point(9, 16)]);
      end;
    12: // Estrelas / Emblema (Camada)
      begin
        DesenharEstrela(C, 16, 13, 7, 3, $004BA2C9);
        DesenharEstrela(C, 7, 20, 4, 2, $004C2B1A);
        DesenharEstrela(C, 25, 20, 4, 2, $004C2B1A);
      end;
    13: // Marca d'Água (Camada)
      begin
        C.Font.Name := 'Arial'; C.Font.Size := 13; C.Font.Style := [fsBold];
        C.Font.Color := $00A8A8A8; C.Brush.Style := bsClear;
        DrawText(C.Handle, 'WM', 2, R, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
      end;
    14: // Texto 3D (Efeito fx)
      begin
        C.Font.Name := 'Arial'; C.Font.Size := 12; C.Font.Style := [fsBold];
        C.Brush.Style := bsClear;
        C.Font.Color := $004C2B1A;
        Types.OffsetRect(R, 2, 2);
        DrawText(C.Handle, '3D', 2, R, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
        C.Font.Color := $004BA2C9;
        Types.OffsetRect(R, -2, -2);
        DrawText(C.Handle, '3D', 2, R, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
      end;
  else // 15: Caixa Degradê (Efeito fx)
    begin
      C.GradientFill(Rect(4, 7, 28, 25), $004C2B1A, $004BA2C9, gdVertical);
      C.Brush.Style := bsClear; C.Pen.Color := $002B2B2B; C.Pen.Width := 1;
      C.Rectangle(4, 7, 28, 25);
    end;
  end;
end;

procedure TfrmCertificado.ConstruirPainelEsquerda(AParent: TWinControl);
const
  BotoesAdd: array[0..15] of string = (
    'Título / Texto',
    'Nome Destaque',
    'Curso / Carga Horária',
    'Data / Local',
    'Linha / Assinatura',
    'Selo / Medalha',
    'Imagem / Logo',
    'Caixa / Destaque',
    'QR Code (Validação)',
    'Moldura / Borda (Camada)',
    'Ornamento de Canto (Camada)',
    'Faixa / Ribbon (Camada)',
    'Estrelas / Emblema (Camada)',
    'Marca d''Água (Camada)',
    'Texto 3D (Efeito fx)',
    'Caixa Degradê (Efeito fx)'
  );
  NomesTemas: array[0..7] of string = (
    'Clássico Marinho & Ouro',
    'Moderno Ondas & Ouro',
    'Pergaminho Clássico',
    'Executivo Faixa & Selo',
    'Elegante Bordô & Grafite',
    'Minimalista Limpo',
    'Menção Honrosa (Azul Saúde)',
    'Padrão Capacitação'
  );
var
  Lbl: TLabel;
  Btn: TButton;
  Spd: TSpeedButton;
  Bmp: TBitmap;
  ScrollElem, ScrollTemas: TScrollBox;
  PnlCamBotoes: TPanel;
  I, Y, Col: Integer;
begin
  FPainelEsq := TPanel.Create(AParent);
  FPainelEsq.Parent := AParent;
  FPainelEsq.Align := alLeft;
  FPainelEsq.Width := 252;
  FPainelEsq.BevelOuter := bvNone;
  FPainelEsq.Color := $00F9F9F9;

  FPageEsq := TPageControl.Create(FPainelEsq);
  FPageEsq.Parent := FPainelEsq;
  FPageEsq.Align := alClient;

  FTabEsqElem := TTabSheet.Create(FPageEsq);
  FTabEsqElem.PageControl := FPageEsq;
  FTabEsqElem.Caption := Tr('Elementos');

  FTabEsqTemas := TTabSheet.Create(FPageEsq);
  FTabEsqTemas.PageControl := FPageEsq;
  FTabEsqTemas.Caption := Tr('Temas');

  FTabEsqCamadas := TTabSheet.Create(FPageEsq);
  FTabEsqCamadas.PageControl := FPageEsq;
  FTabEsqCamadas.Caption := Tr('Camadas');

  { --- Aba 1: Elementos (ícones com Hint; clique ou arraste para o certificado) --- }
  ScrollElem := TScrollBox.Create(FTabEsqElem);
  ScrollElem.Parent := FTabEsqElem;
  ScrollElem.Align := alClient;
  ScrollElem.BorderStyle := bsNone;
  ScrollElem.Color := $00F9F9F9;

  Y := 8;
  Lbl := TLabel.Create(ScrollElem);
  Lbl.Parent := ScrollElem;
  Lbl.AutoSize := False;
  Lbl.Left := 8; Lbl.Top := Y; Lbl.Width := 224; Lbl.Height := 30;
  Lbl.WordWrap := True;
  Lbl.ShowAccelChar := False;
  Lbl.Caption := Tr('Clique ou arraste um ícone para o certificado:');
  Lbl.Font.Color := $00555555;
  Lbl.Font.Size := 8;
  Inc(Y, 34);

  Lbl := TLabel.Create(ScrollElem);
  Lbl.Parent := ScrollElem;
  Lbl.Left := 8; Lbl.Top := Y;
  Lbl.ShowAccelChar := False;
  Lbl.Caption := Tr('Conteúdo & Dados');
  Lbl.Font.Style := [fsBold];
  Inc(Y, 22);

  Col := 0;
  for I := 0 to High(BotoesAdd) do
  begin
    if I = 9 then
    begin
      if Col > 0 then Inc(Y, 54);
      Inc(Y, 8);
      Lbl := TLabel.Create(ScrollElem);
      Lbl.Parent := ScrollElem;
      Lbl.Left := 8; Lbl.Top := Y;
      Lbl.ShowAccelChar := False;
      Lbl.Caption := Tr('Camadas & Decoração');
      Lbl.Font.Style := [fsBold];
      Inc(Y, 22);
      Col := 0;
    end;
    Spd := TSpeedButton.Create(ScrollElem);
    Spd.Parent := ScrollElem;
    Spd.Name := Format('ElemAdd_%d', [I]);
    Spd.Left := 10 + Col * 74;
    Spd.Top := Y;
    Spd.Width := 68;
    Spd.Height := 48;
    Spd.Caption := '';
    Spd.Hint := Tr(BotoesAdd[I]);
    Spd.ShowHint := True;
    Spd.Tag := I;
    Spd.Cursor := crHandPoint;
    Bmp := CriarIconePaleta(I);
    try
      Spd.Glyph.Assign(Bmp);
    finally
      Bmp.Free;
    end;
    Spd.OnClick := @BtnAddElementoClick;
    Spd.OnMouseDown := @BtnElemPaletteMouseDown;
    Inc(Col);
    if Col >= 3 then
    begin
      Col := 0;
      Inc(Y, 54);
    end;
  end;

  { --- Aba 2: Temas Prontos --- }
  ScrollTemas := TScrollBox.Create(FTabEsqTemas);
  ScrollTemas.Parent := FTabEsqTemas;
  ScrollTemas.Align := alClient;
  ScrollTemas.BorderStyle := bsNone;
  ScrollTemas.Color := $00F9F9F9;

  Y := 10;
  Lbl := TLabel.Create(ScrollTemas);
  Lbl.Parent := ScrollTemas;
  Lbl.Left := 8; Lbl.Top := Y;
  Lbl.Caption := Tr('Temas Prontos (Frente)');
  Lbl.Font.Style := [fsBold];
  Inc(Y, 22);

  for I := 0 to High(NomesTemas) do
  begin
    Btn := TButton.Create(ScrollTemas);
    Btn.Parent := ScrollTemas;
    Btn.Left := 8; Btn.Top := Y; Btn.Width := 214; Btn.Height := 26;
    Btn.Caption := Tr(NomesTemas[I]);
    Btn.Tag := I;
    Btn.OnClick := @BtnAplicarTemaClick;
    Inc(Y, 30);
  end;

  { --- Aba 3: Camadas --- }
  Lbl := TLabel.Create(FTabEsqCamadas);
  Lbl.Parent := FTabEsqCamadas;
  Lbl.Align := alTop;
  Lbl.BorderSpacing.Around := 8;
  Lbl.Caption := Tr('Camadas (Itens na Face)');
  Lbl.Font.Style := [fsBold];

  PnlCamBotoes := TPanel.Create(FTabEsqCamadas);
  PnlCamBotoes.Parent := FTabEsqCamadas;
  PnlCamBotoes.Align := alBottom;
  PnlCamBotoes.Height := 34;
  PnlCamBotoes.BevelOuter := bvNone;

  FBtnCamadaUp := TButton.Create(PnlCamBotoes);
  FBtnCamadaUp.Parent := PnlCamBotoes;
  FBtnCamadaUp.Left := 4; FBtnCamadaUp.Top := 4; FBtnCamadaUp.Width := 32; FBtnCamadaUp.Height := 25;
  FBtnCamadaUp.Caption := '↑';
  FBtnCamadaUp.OnClick := @BtnCamadaUpClick;

  FBtnCamadaDown := TButton.Create(PnlCamBotoes);
  FBtnCamadaDown.Parent := PnlCamBotoes;
  FBtnCamadaDown.Left := 38; FBtnCamadaDown.Top := 4; FBtnCamadaDown.Width := 32; FBtnCamadaDown.Height := 25;
  FBtnCamadaDown.Caption := '↓';
  FBtnCamadaDown.OnClick := @BtnCamadaDownClick;

  FBtnCamadaVis := TButton.Create(PnlCamBotoes);
  FBtnCamadaVis.Parent := PnlCamBotoes;
  FBtnCamadaVis.Left := 72; FBtnCamadaVis.Top := 4; FBtnCamadaVis.Width := 40; FBtnCamadaVis.Height := 25;
  FBtnCamadaVis.Caption := Tr('Vis.');
  FBtnCamadaVis.OnClick := @BtnCamadaVisClick;

  FBtnCamadaLock := TButton.Create(PnlCamBotoes);
  FBtnCamadaLock.Parent := PnlCamBotoes;
  FBtnCamadaLock.Left := 114; FBtnCamadaLock.Top := 4; FBtnCamadaLock.Width := 46; FBtnCamadaLock.Height := 25;
  FBtnCamadaLock.Caption := Tr('Trav.');
  FBtnCamadaLock.OnClick := @BtnCamadaLockClick;

  FBtnCamadaDup := TButton.Create(PnlCamBotoes);
  FBtnCamadaDup.Parent := PnlCamBotoes;
  FBtnCamadaDup.Left := 162; FBtnCamadaDup.Top := 4; FBtnCamadaDup.Width := 40; FBtnCamadaDup.Height := 25;
  FBtnCamadaDup.Caption := Tr('Dup.');
  FBtnCamadaDup.OnClick := @BtnCamadaDupClick;

  FBtnCamadaDel := TButton.Create(PnlCamBotoes);
  FBtnCamadaDel.Parent := PnlCamBotoes;
  FBtnCamadaDel.Left := 204; FBtnCamadaDel.Top := 4; FBtnCamadaDel.Width := 38; FBtnCamadaDel.Height := 25;
  FBtnCamadaDel.Caption := Tr('Del');
  FBtnCamadaDel.OnClick := @BtnCamadaDelClick;

  FLstCamadas := TListBox.Create(FTabEsqCamadas);
  FLstCamadas.Parent := FTabEsqCamadas;
  FLstCamadas.Align := alClient;
  FLstCamadas.BorderSpacing.Left := 6;
  FLstCamadas.BorderSpacing.Right := 6;
  FLstCamadas.OnClick := @LstCamadasClick;
end;

procedure TfrmCertificado.ConstruirCentro(AParent: TWinControl);
begin
  FScrollCentro := TScrollBox.Create(AParent);
  FScrollCentro.Parent := AParent;
  FScrollCentro.Align := alClient;
  FScrollCentro.Color := $00D6D6D6;

  FCanvas := TCertCanvas.Create(Self);
  FCanvas.Parent := FScrollCentro;
  FCanvas.Left := 24;
  FCanvas.Top := 20;
end;

procedure TfrmCertificado.ConstruirPainelDireita(AParent: TWinControl);
const
  TagsLote: array[0..5] of string = ('[nome]', '[documento]', '[curso]', '[carga_horaria]', '[data]', '[url]');
var
  Lbl: TLabel;
  Btn: TButton;
  I, Y, XTag: Integer;
  function NovoGrupo(Alt: Integer): TPanel;
  begin
    Result := TPanel.Create(FPnlPropsElem);
    Result.Parent := FPnlPropsElem;
    Result.Left := 0;
    Result.Top := 0;
    Result.Width := 288;
    Result.Height := Alt;
    Result.BevelOuter := bvNone;
    Result.Color := $00F9F9F9;
  end;
begin
  FPainelDir := TScrollBox.Create(AParent);
  FPainelDir.Parent := AParent;
  FPainelDir.Align := alRight;
  FPainelDir.Width := 315;
  FPainelDir.Color := $00F9F9F9;

  Lbl := TLabel.Create(FPainelDir);
  Lbl.Parent := FPainelDir;
  Lbl.Left := 12; Lbl.Top := 10;
  Lbl.Caption := Tr('Elemento Selecionado');
  Lbl.Font.Style := [fsBold];
  Lbl.Font.Color := $008B4513;

  FLblSelInfo := TLabel.Create(FPainelDir);
  FLblSelInfo.Parent := FPainelDir;
  FLblSelInfo.Left := 12; FLblSelInfo.Top := 32;
  FLblSelInfo.Caption := Tr('Clique em um item no certificado para editar.');
  FLblSelInfo.Font.Color := $00666666;

  FPnlPropsElem := TPanel.Create(FPainelDir);
  FPnlPropsElem.Parent := FPainelDir;
  FPnlPropsElem.Left := 8; FPnlPropsElem.Top := 54;
  FPnlPropsElem.Width := 288; FPnlPropsElem.Height := 616;
  FPnlPropsElem.BevelOuter := bvNone;
  FPnlPropsElem.Color := $00F9F9F9;

  { Grupo 1: Identificação }
  FPnlGrpIdent := NovoGrupo(28);
  Lbl := TLabel.Create(FPnlGrpIdent);
  Lbl.Parent := FPnlGrpIdent; Lbl.Left := 4; Lbl.Top := 4;
  Lbl.Caption := Tr('Identificação:');
  FEdtRotulo := TEdit.Create(FPnlGrpIdent);
  FEdtRotulo.Parent := FPnlGrpIdent;
  FEdtRotulo.Left := 88; FEdtRotulo.Top := 0; FEdtRotulo.Width := 192;
  FEdtRotulo.OnChange := @PropElemChange;

  { Grupo 2: Texto & Tags }
  FPnlGrpTexto := NovoGrupo(112);
  Lbl := TLabel.Create(FPnlGrpTexto);
  Lbl.Parent := FPnlGrpTexto; Lbl.Left := 4; Lbl.Top := 2;
  Lbl.Caption := Tr('Conteúdo / Texto (suporta tags de lote):');
  FMemoTexto := TMemo.Create(FPnlGrpTexto);
  FMemoTexto.Parent := FPnlGrpTexto;
  FMemoTexto.Left := 4; FMemoTexto.Top := 20; FMemoTexto.Width := 276; FMemoTexto.Height := 62;
  FMemoTexto.ScrollBars := ssVertical;
  FMemoTexto.OnChange := @PropElemChange;

  XTag := 4;
  for I := 0 to High(TagsLote) do
  begin
    Btn := TButton.Create(FPnlGrpTexto);
    Btn.Parent := FPnlGrpTexto;
    Btn.Left := XTag; Btn.Top := 86;
    Btn.Width := IfThen(Length(TagsLote[I]) > 8, 66, 42);
    Btn.Height := 20;
    Btn.Caption := TagsLote[I];
    Btn.Font.Size := 7;
    Btn.OnClick := @BtnInserirTagClick;
    Inc(XTag, Btn.Width + 3);
    if XTag > 235 then Break;
  end;

  { Grupo 3: Fonte & Alinhamento }
  FPnlGrpFonte := NovoGrupo(82);
  Lbl := TLabel.Create(FPnlGrpFonte);
  Lbl.Parent := FPnlGrpFonte; Lbl.Left := 4; Lbl.Top := 2;
  Lbl.Caption := Tr('Fonte:');
  FComboFonte := TComboBox.Create(FPnlGrpFonte);
  FComboFonte.Parent := FPnlGrpFonte;
  FComboFonte.Left := 4; FComboFonte.Top := 20; FComboFonte.Width := 184;
  FComboFonte.Items.AddStrings([
    'Georgia', 'Times New Roman', 'Segoe UI', 'Segoe Script',
    'Brush Script MT', 'Lucida Calligraphy', 'Palatino Linotype',
    'Calibri', 'Arial', 'Verdana', 'Tahoma'
  ]);
  FComboFonte.OnChange := @PropElemChange;

  FSpinFonteTam := TSpinEdit.Create(FPnlGrpFonte);
  FSpinFonteTam.Parent := FPnlGrpFonte;
  FSpinFonteTam.Left := 194; FSpinFonteTam.Top := 20; FSpinFonteTam.Width := 86;
  FSpinFonteTam.MinValue := 8; FSpinFonteTam.MaxValue := 180; FSpinFonteTam.Value := 28;
  FSpinFonteTam.OnChange := @PropElemChange;

  FBtnNegrito := TSpeedButton.Create(FPnlGrpFonte);
  FBtnNegrito.Parent := FPnlGrpFonte;
  FBtnNegrito.Left := 4; FBtnNegrito.Top := 50; FBtnNegrito.Width := 34; FBtnNegrito.Height := 26;
  FBtnNegrito.Caption := 'B'; FBtnNegrito.Font.Style := [fsBold];
  FBtnNegrito.AllowAllUp := True; FBtnNegrito.GroupIndex := 1;
  FBtnNegrito.OnClick := @PropElemChange;

  FBtnItalico := TSpeedButton.Create(FPnlGrpFonte);
  FBtnItalico.Parent := FPnlGrpFonte;
  FBtnItalico.Left := 42; FBtnItalico.Top := 50; FBtnItalico.Width := 34; FBtnItalico.Height := 26;
  FBtnItalico.Caption := 'I'; FBtnItalico.Font.Style := [fsItalic];
  FBtnItalico.AllowAllUp := True; FBtnItalico.GroupIndex := 2;
  FBtnItalico.OnClick := @PropElemChange;

  FBtnSubl := TSpeedButton.Create(FPnlGrpFonte);
  FBtnSubl.Parent := FPnlGrpFonte;
  FBtnSubl.Left := 80; FBtnSubl.Top := 50; FBtnSubl.Width := 34; FBtnSubl.Height := 26;
  FBtnSubl.Caption := 'U'; FBtnSubl.Font.Style := [fsUnderline];
  FBtnSubl.AllowAllUp := True; FBtnSubl.GroupIndex := 3;
  FBtnSubl.OnClick := @PropElemChange;

  FBtnAlinEsq := TSpeedButton.Create(FPnlGrpFonte);
  FBtnAlinEsq.Parent := FPnlGrpFonte;
  FBtnAlinEsq.Left := 130; FBtnAlinEsq.Top := 50; FBtnAlinEsq.Width := 46; FBtnAlinEsq.Height := 26;
  FBtnAlinEsq.Caption := Tr('Esq'); FBtnAlinEsq.GroupIndex := 4;
  FBtnAlinEsq.OnClick := @PropElemChange;

  FBtnAlinCen := TSpeedButton.Create(FPnlGrpFonte);
  FBtnAlinCen.Parent := FPnlGrpFonte;
  FBtnAlinCen.Left := 180; FBtnAlinCen.Top := 50; FBtnAlinCen.Width := 48; FBtnAlinCen.Height := 26;
  FBtnAlinCen.Caption := Tr('Cen'); FBtnAlinCen.GroupIndex := 4; FBtnAlinCen.Down := True;
  FBtnAlinCen.OnClick := @PropElemChange;

  FBtnAlinDir := TSpeedButton.Create(FPnlGrpFonte);
  FBtnAlinDir.Parent := FPnlGrpFonte;
  FBtnAlinDir.Left := 232; FBtnAlinDir.Top := 50; FBtnAlinDir.Width := 46; FBtnAlinDir.Height := 26;
  FBtnAlinDir.Caption := Tr('Dir'); FBtnAlinDir.GroupIndex := 4;
  FBtnAlinDir.OnClick := @PropElemChange;

  { Grupo 4: Imagem }
  FPnlGrpImagem := NovoGrupo(86);
  FBtnEscolherImg := TButton.Create(FPnlGrpImagem);
  FBtnEscolherImg.Parent := FPnlGrpImagem;
  FBtnEscolherImg.Left := 4; FBtnEscolherImg.Top := 2; FBtnEscolherImg.Width := 276; FBtnEscolherImg.Height := 28;
  FBtnEscolherImg.Caption := Tr('Carregar Imagem / Logo...');
  FBtnEscolherImg.OnClick := @BtnEscolherImgClick;

  FChkImgStretch := TCheckBox.Create(FPnlGrpImagem);
  FChkImgStretch.Parent := FPnlGrpImagem;
  FChkImgStretch.Left := 4; FChkImgStretch.Top := 36;
  FChkImgStretch.Caption := Tr('Stretch (ajustar ao tamanho)');
  FChkImgStretch.Checked := True;
  FChkImgStretch.OnChange := @PropElemChange;

  FChkImgTransp := TCheckBox.Create(FPnlGrpImagem);
  FChkImgTransp.Parent := FPnlGrpImagem;
  FChkImgTransp.Left := 4; FChkImgTransp.Top := 60;
  FChkImgTransp.Caption := Tr('Transparente (recortar fundo branco)');
  FChkImgTransp.Checked := False;
  FChkImgTransp.OnChange := @PropElemChange;

  { Grupo 5: Cor Principal / Texto }
  FPnlGrpCorTexto := NovoGrupo(30);
  Lbl := TLabel.Create(FPnlGrpCorTexto);
  Lbl.Parent := FPnlGrpCorTexto; Lbl.Left := 4; Lbl.Top := 5;
  Lbl.Caption := Tr('Cor Principal / Texto:');
  FCorTextoBtn := TColorButton.Create(FPnlGrpCorTexto);
  FCorTextoBtn.Parent := FPnlGrpCorTexto;
  FCorTextoBtn.Left := 146; FCorTextoBtn.Top := 1; FCorTextoBtn.Width := 68; FCorTextoBtn.Height := 24;
  FCorTextoBtn.OnColorChanged := @PropElemCorChange;

  { Grupo 6: Cor de Fundo & Transparência }
  FPnlGrpCorFundo := NovoGrupo(32);
  Lbl := TLabel.Create(FPnlGrpCorFundo);
  Lbl.Parent := FPnlGrpCorFundo; Lbl.Left := 4; Lbl.Top := 5;
  Lbl.Caption := Tr('Fundo:');
  FCorFundoElemBtn := TColorButton.Create(FPnlGrpCorFundo);
  FCorFundoElemBtn.Parent := FPnlGrpCorFundo;
  FCorFundoElemBtn.Left := 54; FCorFundoElemBtn.Top := 1; FCorFundoElemBtn.Width := 58; FCorFundoElemBtn.Height := 24;
  FCorFundoElemBtn.OnColorChanged := @PropElemCorChange;

  FChkTransparente := TCheckBox.Create(FPnlGrpCorFundo);
  FChkTransparente.Parent := FPnlGrpCorFundo;
  FChkTransparente.Left := 124; FChkTransparente.Top := 4;
  FChkTransparente.Caption := Tr('Fundo transparente');
  FChkTransparente.Checked := True;
  FChkTransparente.OnChange := @PropElemChange;

  { Grupo 7: Borda }
  FPnlGrpBorda := NovoGrupo(32);
  Lbl := TLabel.Create(FPnlGrpBorda);
  Lbl.Parent := FPnlGrpBorda; Lbl.Left := 4; Lbl.Top := 5;
  Lbl.Caption := Tr('Cor Borda:');
  FCorBordaElemBtn := TColorButton.Create(FPnlGrpBorda);
  FCorBordaElemBtn.Parent := FPnlGrpBorda;
  FCorBordaElemBtn.Left := 72; FCorBordaElemBtn.Top := 1; FCorBordaElemBtn.Width := 60; FCorBordaElemBtn.Height := 24;
  FCorBordaElemBtn.OnColorChanged := @PropElemCorChange;

  Lbl := TLabel.Create(FPnlGrpBorda);
  Lbl.Parent := FPnlGrpBorda; Lbl.Left := 142; Lbl.Top := 5;
  Lbl.Caption := Tr('Esp. Borda:');
  FSpinBordaElem := TSpinEdit.Create(FPnlGrpBorda);
  FSpinBordaElem.Parent := FPnlGrpBorda;
  FSpinBordaElem.Left := 214; FSpinBordaElem.Top := 1; FSpinBordaElem.Width := 66;
  FSpinBordaElem.MinValue := 0; FSpinBordaElem.MaxValue := 30;
  FSpinBordaElem.OnChange := @PropElemChange;

  { Grupo 8: Estilo Extra }
  FPnlGrpEstilo := NovoGrupo(32);
  Lbl := TLabel.Create(FPnlGrpEstilo);
  Lbl.Parent := FPnlGrpEstilo; Lbl.Left := 4; Lbl.Top := 5;
  Lbl.Caption := Tr('Estilo:');
  FComboEstiloExtra := TComboBox.Create(FPnlGrpEstilo);
  FComboEstiloExtra.Parent := FPnlGrpEstilo;
  FComboEstiloExtra.Left := 62; FComboEstiloExtra.Top := 1; FComboEstiloExtra.Width := 218;
  FComboEstiloExtra.Style := csDropDownList;
  FComboEstiloExtra.OnChange := @PropElemChange;

  { Grupo 9: Posição & Tamanho }
  FPnlGrpPos := NovoGrupo(66);
  Lbl := TLabel.Create(FPnlGrpPos);
  Lbl.Parent := FPnlGrpPos; Lbl.Left := 4; Lbl.Top := 6;
  Lbl.Caption := 'X:';
  FSpinX := TSpinEdit.Create(FPnlGrpPos);
  FSpinX.Parent := FPnlGrpPos;
  FSpinX.Left := 24; FSpinX.Top := 2; FSpinX.Width := 105;
  FSpinX.MinValue := -200; FSpinX.MaxValue := 2000; FSpinX.OnChange := @PropElemChange;

  Lbl := TLabel.Create(FPnlGrpPos);
  Lbl.Parent := FPnlGrpPos; Lbl.Left := 142; Lbl.Top := 6;
  Lbl.Caption := 'Y:';
  FSpinY := TSpinEdit.Create(FPnlGrpPos);
  FSpinY.Parent := FPnlGrpPos;
  FSpinY.Left := 162; FSpinY.Top := 2; FSpinY.Width := 118;
  FSpinY.MinValue := -200; FSpinY.MaxValue := 2000; FSpinY.OnChange := @PropElemChange;

  Lbl := TLabel.Create(FPnlGrpPos);
  Lbl.Parent := FPnlGrpPos; Lbl.Left := 4; Lbl.Top := 38;
  Lbl.Caption := Tr('L:');
  FSpinW := TSpinEdit.Create(FPnlGrpPos);
  FSpinW.Parent := FPnlGrpPos;
  FSpinW.Left := 24; FSpinW.Top := 34; FSpinW.Width := 105;
  FSpinW.MinValue := 20; FSpinW.MaxValue := 2000; FSpinW.OnChange := @PropElemChange;

  Lbl := TLabel.Create(FPnlGrpPos);
  Lbl.Parent := FPnlGrpPos; Lbl.Left := 142; Lbl.Top := 38;
  Lbl.Caption := Tr('A:');
  FSpinH := TSpinEdit.Create(FPnlGrpPos);
  FSpinH.Parent := FPnlGrpPos;
  FSpinH.Left := 162; FSpinH.Top := 34; FSpinH.Width := 118;
  FSpinH.MinValue := 10; FSpinH.MaxValue := 2000; FSpinH.OnChange := @PropElemChange;

  { Grupo 10: Camada & Efeitos (fx) }
  FPnlGrpFx := NovoGrupo(144);
  Lbl := TLabel.Create(FPnlGrpFx);
  Lbl.Parent := FPnlGrpFx; Lbl.Left := 4; Lbl.Top := 4;
  Lbl.Caption := Tr('Camada & Efeitos (fx):');
  Lbl.Font.Style := [fsBold];

  Lbl := TLabel.Create(FPnlGrpFx);
  Lbl.Parent := FPnlGrpFx; Lbl.Left := 4; Lbl.Top := 28;
  Lbl.Caption := Tr('Translúcido (%):');
  FSpinOpacidade := TSpinEdit.Create(FPnlGrpFx);
  FSpinOpacidade.Parent := FPnlGrpFx;
  FSpinOpacidade.Left := 100; FSpinOpacidade.Top := 24; FSpinOpacidade.Width := 60;
  FSpinOpacidade.MinValue := 10; FSpinOpacidade.MaxValue := 100; FSpinOpacidade.Increment := 10;
  FSpinOpacidade.Value := 100;
  FSpinOpacidade.OnChange := @PropElemChange;

  FChkBloqueado := TCheckBox.Create(FPnlGrpFx);
  FChkBloqueado.Parent := FPnlGrpFx;
  FChkBloqueado.Left := 170; FChkBloqueado.Top := 26;
  FChkBloqueado.Caption := Tr('Travar camada');
  FChkBloqueado.OnChange := @PropElemChange;

  FChkEfeitoSombra := TCheckBox.Create(FPnlGrpFx);
  FChkEfeitoSombra.Parent := FPnlGrpFx;
  FChkEfeitoSombra.Left := 4; FChkEfeitoSombra.Top := 56;
  FChkEfeitoSombra.Caption := Tr('Sombra (Drop Shadow)');
  FChkEfeitoSombra.OnChange := @PropElemChange;

  FSombraCorBtn := TColorButton.Create(FPnlGrpFx);
  FSombraCorBtn.Parent := FPnlGrpFx;
  FSombraCorBtn.Left := 162; FSombraCorBtn.Top := 53; FSombraCorBtn.Width := 46; FSombraCorBtn.Height := 23;
  FSombraCorBtn.OnColorChanged := @PropElemCorChange;

  FSpinSombraDist := TSpinEdit.Create(FPnlGrpFx);
  FSpinSombraDist.Parent := FPnlGrpFx;
  FSpinSombraDist.Left := 214; FSpinSombraDist.Top := 53; FSpinSombraDist.Width := 66;
  FSpinSombraDist.MinValue := 1; FSpinSombraDist.MaxValue := 30; FSpinSombraDist.Value := 6;
  FSpinSombraDist.OnChange := @PropElemChange;

  FChkEfeito3D := TCheckBox.Create(FPnlGrpFx);
  FChkEfeito3D.Parent := FPnlGrpFx;
  FChkEfeito3D.Left := 4; FChkEfeito3D.Top := 86;
  FChkEfeito3D.Caption := Tr('Relevo / Texto 3D');
  FChkEfeito3D.OnChange := @PropElemChange;

  FChkEfeitoContorno := TCheckBox.Create(FPnlGrpFx);
  FChkEfeitoContorno.Parent := FPnlGrpFx;
  FChkEfeitoContorno.Left := 146; FChkEfeitoContorno.Top := 86;
  FChkEfeitoContorno.Caption := Tr('Contorno (Stroke)');
  FChkEfeitoContorno.OnChange := @PropElemChange;

  FChkEfeitoBrilho := TCheckBox.Create(FPnlGrpFx);
  FChkEfeitoBrilho.Parent := FPnlGrpFx;
  FChkEfeitoBrilho.Left := 4; FChkEfeitoBrilho.Top := 114;
  FChkEfeitoBrilho.Caption := Tr('Brilho / Glass');
  FChkEfeitoBrilho.OnChange := @PropElemChange;

  FChkEfeitoDegrade := TCheckBox.Create(FPnlGrpFx);
  FChkEfeitoDegrade.Parent := FPnlGrpFx;
  FChkEfeitoDegrade.Left := 146; FChkEfeitoDegrade.Top := 114;
  FChkEfeitoDegrade.Caption := Tr('Degradê (Gradient)');
  FChkEfeitoDegrade.OnChange := @PropElemChange;

  { Painel inferior: Aparência da Face Atual }
  FPnlAparenciaFace := TPanel.Create(FPainelDir);
  FPnlAparenciaFace.Parent := FPainelDir;
  FPnlAparenciaFace.Left := 8; FPnlAparenciaFace.Top := 680;
  FPnlAparenciaFace.Width := 288; FPnlAparenciaFace.Height := 240;
  FPnlAparenciaFace.BevelOuter := bvNone;
  FPnlAparenciaFace.Color := $00F9F9F9;

  Y := 4;
  Lbl := TLabel.Create(FPnlAparenciaFace);
  Lbl.Parent := FPnlAparenciaFace; Lbl.Left := 4; Lbl.Top := Y;
  Lbl.Caption := Tr('Aparência da Face Atual');
  Lbl.Font.Style := [fsBold];
  Lbl.Font.Color := $008B4513;
  Inc(Y, 22);

  Lbl := TLabel.Create(FPnlAparenciaFace);
  Lbl.Parent := FPnlAparenciaFace; Lbl.Left := 4; Lbl.Top := Y + 4;
  Lbl.Caption := Tr('Tema:');
  FComboTema := TComboBox.Create(FPnlAparenciaFace);
  FComboTema.Parent := FPnlAparenciaFace;
  FComboTema.Left := 72; FComboTema.Top := Y; FComboTema.Width := 212;
  FComboTema.Style := csDropDownList;
  FComboTema.Items.Add(Tr('Clássico Marinho & Ouro'));
  FComboTema.Items.Add(Tr('Moderno Ondas & Ouro'));
  FComboTema.Items.Add(Tr('Pergaminho Clássico'));
  FComboTema.Items.Add(Tr('Executivo Faixa & Selo'));
  FComboTema.Items.Add(Tr('Elegante Bordô & Grafite'));
  FComboTema.Items.Add(Tr('Minimalista Limpo'));
  FComboTema.Items.Add(Tr('Menção Honrosa (Azul Saúde)'));
  FComboTema.Items.Add(Tr('Padrão Capacitação'));
  FComboTema.OnChange := @PropCertChange;
  Inc(Y, 32);

  Lbl := TLabel.Create(FPnlAparenciaFace);
  Lbl.Parent := FPnlAparenciaFace; Lbl.Left := 4; Lbl.Top := Y + 4;
  Lbl.Caption := Tr('Fundo:');
  FCorFundoCertBtn := TColorButton.Create(FPnlAparenciaFace);
  FCorFundoCertBtn.Parent := FPnlAparenciaFace;
  FCorFundoCertBtn.Left := 72; FCorFundoCertBtn.Top := Y; FCorFundoCertBtn.Width := 60; FCorFundoCertBtn.Height := 24;
  FCorFundoCertBtn.OnColorChanged := @PropCertCorChange;

  Lbl := TLabel.Create(FPnlAparenciaFace);
  Lbl.Parent := FPnlAparenciaFace; Lbl.Left := 142; Lbl.Top := Y + 4;
  Lbl.Caption := Tr('Primária:');
  FCorPrimariaBtn := TColorButton.Create(FPnlAparenciaFace);
  FCorPrimariaBtn.Parent := FPnlAparenciaFace;
  FCorPrimariaBtn.Left := 207; FCorPrimariaBtn.Top := Y; FCorPrimariaBtn.Width := 77; FCorPrimariaBtn.Height := 24;
  FCorPrimariaBtn.OnColorChanged := @PropCertCorChange;
  Inc(Y, 32);

  Lbl := TLabel.Create(FPnlAparenciaFace);
  Lbl.Parent := FPnlAparenciaFace; Lbl.Left := 4; Lbl.Top := Y + 4;
  Lbl.Caption := Tr('Ouro/Dest:');
  FCorSecundariaBtn := TColorButton.Create(FPnlAparenciaFace);
  FCorSecundariaBtn.Parent := FPnlAparenciaFace;
  FCorSecundariaBtn.Left := 72; FCorSecundariaBtn.Top := Y; FCorSecundariaBtn.Width := 60; FCorSecundariaBtn.Height := 24;
  FCorSecundariaBtn.OnColorChanged := @PropCertCorChange;

  Lbl := TLabel.Create(FPnlAparenciaFace);
  Lbl.Parent := FPnlAparenciaFace; Lbl.Left := 142; Lbl.Top := Y + 4;
  Lbl.Caption := Tr('Esp. Borda:');
  FSpinBordaEsp := TSpinEdit.Create(FPnlAparenciaFace);
  FSpinBordaEsp.Parent := FPnlAparenciaFace;
  FSpinBordaEsp.Left := 217; FSpinBordaEsp.Top := Y; FSpinBordaEsp.Width := 67;
  FSpinBordaEsp.MinValue := 1; FSpinBordaEsp.MaxValue := 20; FSpinBordaEsp.Value := 4;
  FSpinBordaEsp.OnChange := @PropCertChange;
  Inc(Y, 32);

  Lbl := TLabel.Create(FPnlAparenciaFace);
  Lbl.Parent := FPnlAparenciaFace; Lbl.Left := 4; Lbl.Top := Y + 4;
  Lbl.Caption := Tr('Borda:');
  FComboBordaEstilo := TComboBox.Create(FPnlAparenciaFace);
  FComboBordaEstilo.Parent := FPnlAparenciaFace;
  FComboBordaEstilo.Left := 72; FComboBordaEstilo.Top := Y; FComboBordaEstilo.Width := 212;
  FComboBordaEstilo.Style := csDropDownList;
  FComboBordaEstilo.Items.Add(Tr('Sem borda'));
  FComboBordaEstilo.Items.Add(Tr('Simples'));
  FComboBordaEstilo.Items.Add(Tr('Dupla'));
  FComboBordaEstilo.Items.Add(Tr('Cantoneiras'));
  FComboBordaEstilo.OnChange := @PropCertChange;
  Inc(Y, 34);

  FBtnEscolherFundo := TButton.Create(FPnlAparenciaFace);
  FBtnEscolherFundo.Parent := FPnlAparenciaFace;
  FBtnEscolherFundo.Left := 4; FBtnEscolherFundo.Top := Y;
  FBtnEscolherFundo.Width := 165; FBtnEscolherFundo.Height := 26;
  FBtnEscolherFundo.Caption := Tr('Pano de Fundo...');
  FBtnEscolherFundo.OnClick := @BtnEscolherFundoClick;

  FBtnLimparFundo := TButton.Create(FPnlAparenciaFace);
  FBtnLimparFundo.Parent := FPnlAparenciaFace;
  FBtnLimparFundo.Left := 176; FBtnLimparFundo.Top := Y;
  FBtnLimparFundo.Width := 108; FBtnLimparFundo.Height := 26;
  FBtnLimparFundo.Caption := Tr('Limpar Fundo');
  FBtnLimparFundo.OnClick := @BtnLimparFundoClick;
  Inc(Y, 30);

  FLblFundoInfo := TLabel.Create(FPnlAparenciaFace);
  FLblFundoInfo.Parent := FPnlAparenciaFace;
  FLblFundoInfo.Left := 4; FLblFundoInfo.Top := Y;
  FLblFundoInfo.Caption := Tr('Fundo: Tema padrão');
  FLblFundoInfo.Font.Color := $00666666;
end;

procedure TfrmCertificado.ConstruirEtapa2;
var
  Topo, Rodape, PnlDir, PnlEsq: TPanel;
  Lbl: TLabel;
  Btn: TButton;
  Y: Integer;
begin
  Topo := TPanel.Create(FTabEtapa2);
  Topo.Parent := FTabEtapa2;
  Topo.Align := alTop;
  Topo.Height := 84;
  Topo.BevelOuter := bvNone;
  Topo.Color := $00F6F6F6;

  Lbl := TLabel.Create(Topo);
  Lbl.Parent := Topo; Lbl.Left := 12; Lbl.Top := 14;
  Lbl.Caption := Tr('Site de Validação (use [link] ou [hash] para o SHA-256):');
  Lbl.Font.Style := [fsBold];

  FEdtUrlBase := TEdit.Create(Topo);
  FEdtUrlBase.Parent := Topo;
  FEdtUrlBase.Left := 380; FEdtUrlBase.Top := 10; FEdtUrlBase.Width := 420;
  FEdtUrlBase.Text := 'https://meusite.com.br?certificado=[link]';

  Btn := TButton.Create(Topo);
  Btn.Parent := Topo;
  Btn.Left := 810; Btn.Top := 8; Btn.Width := 210; Btn.Height := 28;
  Btn.Caption := Tr('Gerar / Atualizar Hashes SHA-256');
  Btn.OnClick := @BtnLoteGerarHashesClick;

  Btn := TButton.Create(Topo);
  Btn.Parent := Topo;
  Btn.Left := 12; Btn.Top := 46; Btn.Width := 152; Btn.Height := 28;
  Btn.Caption := Tr('Upload / Importar CSV...');
  Btn.OnClick := @BtnLoteImportarCSVClick;

  Btn := TButton.Create(Topo);
  Btn.Parent := Topo;
  Btn.Left := 170; Btn.Top := 46; Btn.Width := 148; Btn.Height := 28;
  Btn.Caption := Tr('Baixar Modelo CSV...');
  Btn.OnClick := @BtnLoteBaixarModeloCSVClick;

  Btn := TButton.Create(Topo);
  Btn.Parent := Topo;
  Btn.Left := 324; Btn.Top := 46; Btn.Width := 112; Btn.Height := 28;
  Btn.Caption := Tr('Exportar CSV...');
  Btn.OnClick := @BtnLoteExportarCSVClick;

  Btn := TButton.Create(Topo);
  Btn.Parent := Topo;
  Btn.Left := 442; Btn.Top := 46; Btn.Width := 106; Btn.Height := 28;
  Btn.Caption := Tr('Marcar Todos');
  Btn.OnClick := @BtnLoteMarcarTodosClick;

  Btn := TButton.Create(Topo);
  Btn.Parent := Topo;
  Btn.Left := 554; Btn.Top := 46; Btn.Width := 118; Btn.Height := 28;
  Btn.Caption := Tr('Desmarcar Todos');
  Btn.OnClick := @BtnLoteDesmarcarTodosClick;

  Btn := TButton.Create(Topo);
  Btn.Parent := Topo;
  Btn.Left := 678; Btn.Top := 46; Btn.Width := 98; Btn.Height := 28;
  Btn.Caption := Tr('Limpar Lote');
  Btn.OnClick := @BtnLoteLimparClick;

  FLblLoteResumo := TLabel.Create(Topo);
  FLblLoteResumo.Parent := Topo;
  FLblLoteResumo.Left := 790; FLblLoteResumo.Top := 52;
  FLblLoteResumo.Caption := '0 registros';
  FLblLoteResumo.Font.Style := [fsBold];

  Rodape := TPanel.Create(FTabEtapa2);
  Rodape.Parent := FTabEtapa2;
  Rodape.Align := alBottom;
  Rodape.Height := 42;
  Rodape.BevelOuter := bvNone;
  Rodape.Color := $00EFEFEF;

  FBtnEtapa2Voltar := TButton.Create(Rodape);
  FBtnEtapa2Voltar.Parent := Rodape;
  FBtnEtapa2Voltar.Align := alLeft;
  FBtnEtapa2Voltar.Width := 280;
  FBtnEtapa2Voltar.BorderSpacing.Around := 6;
  FBtnEtapa2Voltar.Caption := Tr('← Voltar para Etapa 1: Modelo');
  FBtnEtapa2Voltar.Tag := 0;
  FBtnEtapa2Voltar.OnClick := @BtnIrEtapaClick;

  FBtnEtapa2Avancar := TButton.Create(Rodape);
  FBtnEtapa2Avancar.Parent := Rodape;
  FBtnEtapa2Avancar.Align := alRight;
  FBtnEtapa2Avancar.Width := 340;
  FBtnEtapa2Avancar.BorderSpacing.Around := 6;
  FBtnEtapa2Avancar.Caption := Tr('Avançar → Etapa 3: Impressão e Validação');
  FBtnEtapa2Avancar.Tag := 2;
  FBtnEtapa2Avancar.OnClick := @BtnIrEtapaClick;

  PnlDir := TPanel.Create(FTabEtapa2);
  PnlDir.Parent := FTabEtapa2;
  PnlDir.Align := alRight;
  PnlDir.Width := 380;
  PnlDir.BevelOuter := bvNone;
  PnlDir.Color := $00F9F9F9;

  Y := 12;
  Lbl := TLabel.Create(PnlDir);
  Lbl.Parent := PnlDir; Lbl.Left := 12; Lbl.Top := Y;
  Lbl.Caption := Tr('Registro Individual');
  Lbl.Font.Style := [fsBold];
  Inc(Y, 24);

  Lbl := TLabel.Create(PnlDir); Lbl.Parent := PnlDir; Lbl.Left := 12; Lbl.Top := Y + 4; Lbl.Caption := Tr('Nome:');
  FEdtLoteNome := TEdit.Create(PnlDir); FEdtLoteNome.Parent := PnlDir;
  FEdtLoteNome.Left := 110; FEdtLoteNome.Top := Y; FEdtLoteNome.Width := 254;
  Inc(Y, 30);

  Lbl := TLabel.Create(PnlDir); Lbl.Parent := PnlDir; Lbl.Left := 12; Lbl.Top := Y + 4; Lbl.Caption := Tr('CPF / Doc.:');
  FEdtLoteDoc := TEdit.Create(PnlDir); FEdtLoteDoc.Parent := PnlDir;
  FEdtLoteDoc.Left := 110; FEdtLoteDoc.Top := Y; FEdtLoteDoc.Width := 254;
  Inc(Y, 30);

  Lbl := TLabel.Create(PnlDir); Lbl.Parent := PnlDir; Lbl.Left := 12; Lbl.Top := Y + 4; Lbl.Caption := Tr('Curso / Evento:');
  FEdtLoteCurso := TEdit.Create(PnlDir); FEdtLoteCurso.Parent := PnlDir;
  FEdtLoteCurso.Left := 110; FEdtLoteCurso.Top := Y; FEdtLoteCurso.Width := 254;
  Inc(Y, 30);

  Lbl := TLabel.Create(PnlDir); Lbl.Parent := PnlDir; Lbl.Left := 12; Lbl.Top := Y + 4; Lbl.Caption := Tr('Carga Horária:');
  FEdtLoteCarga := TEdit.Create(PnlDir); FEdtLoteCarga.Parent := PnlDir;
  FEdtLoteCarga.Left := 110; FEdtLoteCarga.Top := Y; FEdtLoteCarga.Width := 110;

  Lbl := TLabel.Create(PnlDir); Lbl.Parent := PnlDir; Lbl.Left := 228; Lbl.Top := Y + 4; Lbl.Caption := Tr('Data:');
  FEdtLoteData := TEdit.Create(PnlDir); FEdtLoteData.Parent := PnlDir;
  FEdtLoteData.Left := 264; FEdtLoteData.Top := Y; FEdtLoteData.Width := 100;
  Inc(Y, 32);

  Lbl := TLabel.Create(PnlDir); Lbl.Parent := PnlDir; Lbl.Left := 12; Lbl.Top := Y + 4; Lbl.Caption := 'SHA-256:';
  FEdtLoteHash := TEdit.Create(PnlDir); FEdtLoteHash.Parent := PnlDir;
  FEdtLoteHash.Left := 110; FEdtLoteHash.Top := Y; FEdtLoteHash.Width := 254;
  FEdtLoteHash.ReadOnly := True; FEdtLoteHash.Color := $00EFEFEF;
  Inc(Y, 30);

  Lbl := TLabel.Create(PnlDir); Lbl.Parent := PnlDir; Lbl.Left := 12; Lbl.Top := Y + 4; Lbl.Caption := Tr('Link QR:');
  FEdtLoteUrl := TEdit.Create(PnlDir); FEdtLoteUrl.Parent := PnlDir;
  FEdtLoteUrl.Left := 110; FEdtLoteUrl.Top := Y; FEdtLoteUrl.Width := 254;
  FEdtLoteUrl.ReadOnly := True; FEdtLoteUrl.Color := $00EFEFEF;
  Inc(Y, 36);

  Btn := TButton.Create(PnlDir); Btn.Parent := PnlDir;
  Btn.Left := 12; Btn.Top := Y; Btn.Width := 110; Btn.Height := 28;
  Btn.Caption := Tr('Novo'); Btn.OnClick := @BtnLoteNovoClick;

  Btn := TButton.Create(PnlDir); Btn.Parent := PnlDir;
  Btn.Left := 130; Btn.Top := Y; Btn.Width := 114; Btn.Height := 28;
  Btn.Caption := Tr('Salvar'); Btn.OnClick := @BtnLoteSalvarClick;

  Btn := TButton.Create(PnlDir); Btn.Parent := PnlDir;
  Btn.Left := 252; Btn.Top := Y; Btn.Width := 112; Btn.Height := 28;
  Btn.Caption := Tr('Excluir'); Btn.OnClick := @BtnLoteExcluirClick;
  Inc(Y, 44);

  Lbl := TLabel.Create(PnlDir); Lbl.Parent := PnlDir; Lbl.Left := 12; Lbl.Top := Y;
  Lbl.Caption := Tr('Adicionar Vários Nomes em Lote (1 por linha):');
  Lbl.Font.Style := [fsBold];
  Inc(Y, 20);

  FMemoLoteRapido := TMemo.Create(PnlDir);
  FMemoLoteRapido.Parent := PnlDir;
  FMemoLoteRapido.Left := 12; FMemoLoteRapido.Top := Y;
  FMemoLoteRapido.Width := 352; FMemoLoteRapido.Height := 160;
  FMemoLoteRapido.ScrollBars := ssVertical;
  Inc(Y, 168);

  Btn := TButton.Create(PnlDir); Btn.Parent := PnlDir;
  Btn.Left := 12; Btn.Top := Y; Btn.Width := 352; Btn.Height := 30;
  Btn.Caption := Tr('+ Adicionar Lista e Gerar Hashes SHA-256');
  Btn.OnClick := @BtnLoteAdicionarRapidoClick;

  PnlEsq := TPanel.Create(FTabEtapa2);
  PnlEsq.Parent := FTabEtapa2;
  PnlEsq.Align := alClient;
  PnlEsq.BevelOuter := bvNone;

  FGridLote := TStringGrid.Create(PnlEsq);
  FGridLote.Parent := PnlEsq;
  FGridLote.Align := alClient;
  FGridLote.Options := FGridLote.Options + [goRowSelect, goColSizing];
  FGridLote.FixedCols := 0;
  FGridLote.ColCount := 8;
  FGridLote.Cells[0, 0] := '[x]';
  FGridLote.Cells[1, 0] := 'ID';
  FGridLote.Cells[2, 0] := Tr('Nome');
  FGridLote.Cells[3, 0] := Tr('Documento');
  FGridLote.Cells[4, 0] := Tr('Curso');
  FGridLote.Cells[5, 0] := Tr('Carga');
  FGridLote.Cells[6, 0] := Tr('Data');
  FGridLote.Cells[7, 0] := Tr('Hash SHA-256');
  FGridLote.ColWidths[0] := 36;
  FGridLote.ColWidths[1] := 45;
  FGridLote.ColWidths[2] := 200;
  FGridLote.ColWidths[3] := 110;
  FGridLote.ColWidths[4] := 170;
  FGridLote.ColWidths[5] := 70;
  FGridLote.ColWidths[6] := 85;
  FGridLote.ColWidths[7] := 180;
  FGridLote.OnSelectCell := @GridLoteSelectCell;
  FGridLote.OnMouseDown := @GridLoteMouseDown;
end;

procedure TfrmCertificado.ConstruirEtapa3;
var
  Pnl, Rodape: TPanel;
  Lbl: TLabel;
  Btn: TButton;
  Y: Integer;
begin
  Rodape := TPanel.Create(FTabEtapa3);
  Rodape.Parent := FTabEtapa3;
  Rodape.Align := alBottom;
  Rodape.Height := 42;
  Rodape.BevelOuter := bvNone;
  Rodape.Color := $00EFEFEF;

  FBtnEtapa3Voltar := TButton.Create(Rodape);
  FBtnEtapa3Voltar.Parent := Rodape;
  FBtnEtapa3Voltar.Align := alLeft;
  FBtnEtapa3Voltar.Width := 320;
  FBtnEtapa3Voltar.BorderSpacing.Around := 6;
  FBtnEtapa3Voltar.Caption := Tr('← Voltar para Etapa 2: Dados em Lote');
  FBtnEtapa3Voltar.Tag := 1;
  FBtnEtapa3Voltar.OnClick := @BtnIrEtapaClick;

  Pnl := TPanel.Create(FTabEtapa3);
  Pnl.Parent := FTabEtapa3;
  Pnl.Align := alClient;
  Pnl.BevelOuter := bvNone;
  Pnl.Color := clWhite;

  Y := 24;
  Lbl := TLabel.Create(Pnl); Lbl.Parent := Pnl; Lbl.Left := 28; Lbl.Top := Y;
  Lbl.Caption := Tr('Etapa 3 — Impressão em Lote (Frente e Verso) e Arquivos de Validação SHA-256');
  Lbl.Font.Size := 13; Lbl.Font.Style := [fsBold];
  Inc(Y, 36);

  FLblEtapa3Resumo := TLabel.Create(Pnl);
  FLblEtapa3Resumo.Parent := Pnl;
  FLblEtapa3Resumo.Left := 28; FLblEtapa3Resumo.Top := Y;
  FLblEtapa3Resumo.Font.Size := 10;
  Inc(Y, 64);

  FChkApenasMarcados := TCheckBox.Create(Pnl);
  FChkApenasMarcados.Parent := Pnl;
  FChkApenasMarcados.Left := 28; FChkApenasMarcados.Top := Y;
  FChkApenasMarcados.Caption := Tr('Imprimir / exportar apenas os registros marcados na Etapa 2');
  FChkApenasMarcados.Checked := True;
  Inc(Y, 34);

  Lbl := TLabel.Create(Pnl); Lbl.Parent := Pnl; Lbl.Left := 28; Lbl.Top := Y + 4;
  Lbl.Caption := Tr('Frente e Verso do Certificado / Diploma:');
  Lbl.Font.Style := [fsBold];

  FComboModoFrenteVerso := TComboBox.Create(Pnl);
  FComboModoFrenteVerso.Parent := Pnl;
  FComboModoFrenteVerso.Left := 290; FComboModoFrenteVerso.Top := Y; FComboModoFrenteVerso.Width := 420;
  FComboModoFrenteVerso.Style := csDropDownList;
  FComboModoFrenteVerso.Items.Add(Tr('Frente e Verso intercalados (Frente 1, Verso 1, Frente 2, Verso 2...)'));
  FComboModoFrenteVerso.Items.Add(Tr('Frente e Verso separados (Todas Frentes, depois todos Versos)'));
  FComboModoFrenteVerso.Items.Add(Tr('Somente Frente'));
  FComboModoFrenteVerso.Items.Add(Tr('Somente Verso (Hash + QR Code de Validação)'));
  FComboModoFrenteVerso.ItemIndex := 0;
  Inc(Y, 48);

  Btn := TButton.Create(Pnl); Btn.Parent := Pnl;
  Btn.Left := 28; Btn.Top := Y; Btn.Width := 220; Btn.Height := 38;
  Btn.Caption := Tr('Prévia em Lote (A4 Report)');
  Btn.OnClick := @BtnPreviaLoteClick;

  Btn := TButton.Create(Pnl); Btn.Parent := Pnl;
  Btn.Left := 262; Btn.Top := Y; Btn.Width := 220; Btn.Height := 38;
  Btn.Caption := Tr('Imprimir Lote (A4)');
  Btn.OnClick := @BtnImprimirLoteClick;

  Btn := TButton.Create(Pnl); Btn.Parent := Pnl;
  Btn.Left := 496; Btn.Top := Y; Btn.Width := 220; Btn.Height := 38;
  Btn.Caption := Tr('Exportar Lote em PNG...');
  Btn.OnClick := @BtnExportarLotePNGClick;
  Inc(Y, 58);

  Lbl := TLabel.Create(Pnl); Lbl.Parent := Pnl; Lbl.Left := 28; Lbl.Top := Y;
  Lbl.Caption := Tr('Arquivos de Validação Online (Hash SHA-256 + JSON + index.html + CSV)');
  Lbl.Font.Size := 11; Lbl.Font.Style := [fsBold];
  Inc(Y, 26);

  Btn := TButton.Create(Pnl); Btn.Parent := Pnl;
  Btn.Left := 28; Btn.Top := Y; Btn.Width := 340; Btn.Height := 36;
  Btn.Caption := Tr('Gerar Arquivos de Validação SHA-256 em Pasta...');
  Btn.OnClick := @BtnGerarValidacaoClick;
  Inc(Y, 44);

  FLblPastaValidacao := TLabel.Create(Pnl);
  FLblPastaValidacao.Parent := Pnl;
  FLblPastaValidacao.Left := 28; FLblPastaValidacao.Top := Y;
  FLblPastaValidacao.Caption := Tr('Gera <hash>.json, index.html (leitor de ?certificado=<hash>) e validacao_lote.csv para publicar no seu site.');
  FLblPastaValidacao.Font.Color := $00555555;
end;

procedure TfrmCertificado.FormResizeHandler(Sender: TObject);
begin
  if Assigned(FOldResize) then FOldResize(Sender);
  AjustarZoomCanvas;
end;

procedure TfrmCertificado.AjustarZoomCanvas;
var
  LargPx, AltPx, DispW, DispH: Integer;
  Esc: Double;
begin
  DimensoesDoc(LargPx, AltPx);
  case FComboZoom.ItemIndex of
    1: Esc := 0.40;
    2: Esc := 0.55;
    3: Esc := 0.75;
    4: Esc := 1.00;
  else
    begin
      DispW := Max(300, FScrollCentro.ClientWidth - 48);
      DispH := Max(240, FScrollCentro.ClientHeight - 40);
      Esc := Min(DispW / LargPx, DispH / AltPx);
      Esc := Max(0.25, Min(1.2, Esc));
    end;
  end;
  FCanvas.Escala := Esc;
  FCanvas.Width := Round(LargPx * Esc);
  FCanvas.Height := Round(AltPx * Esc);
  FCanvas.Invalidate;
end;

function TfrmCertificado.NovoElementoBase(Tipo: TTipoElemCert; const Rotulo, Texto: string;
  X, Y, W, H: Integer): TCertElemento;
begin
  Result.Id := FProximoElemId;
  Inc(FProximoElemId);
  Result.Tipo := Tipo;
  Result.Rotulo := Rotulo;
  Result.Texto := Texto;
  Result.X := X;
  Result.Y := Y;
  Result.W := W;
  Result.H := H;
  Result.FonteNome := 'Georgia';
  Result.FonteTam := 28;
  Result.Negrito := False;
  Result.Italico := False;
  Result.Sublinhado := False;
  Result.Alinhamento := taCenter;
  Result.CorTexto := FCert.CorTexto;
  Result.CorFundo := clWhite;
  Result.CorBorda := FCert.CorSecundaria;
  Result.EspessuraBorda := 0;
  Result.FundoTransparente := True;
  Result.EstiloExtra := 0;
  Result.ImagemPath := '';
  Result.ImagemStretch := True;
  Result.ImagemTransparente := False;
  Result.Visivel := True;
  Result.Opacidade := 100;
  Result.Bloqueado := False;
  Result.EfeitoSombra := False;
  Result.SombraCor := $00404040;
  Result.SombraDist := 6;
  Result.EfeitoContorno := False;
  Result.Efeito3D := False;
  Result.EfeitoBrilho := False;
  Result.EfeitoDegrade := False;
end;

procedure TfrmCertificado.CriarVersoPadraoSeVazio;
var
  E: TCertElemento;
  Larg, Alt: Integer;
  N: Integer;
  procedure AddVerso(const El: TCertElemento);
  begin
    N := Length(FCert.VersoElementos);
    SetLength(FCert.VersoElementos, N + 1);
    FCert.VersoElementos[N] := El;
  end;
begin
  if Length(FCert.VersoElementos) > 0 then Exit;
  DimensoesDoc(Larg, Alt);

  E := NovoElementoBase(tecTexto, 'Título Verso', 'REGISTRO E VALIDAÇÃO DO CERTIFICADO',
    160, 110, Larg - 320, 75);
  E.FonteNome := 'Georgia'; E.FonteTam := 34; E.Negrito := True; E.CorTexto := FCert.CorPrimaria;
  AddVerso(E);

  E := NovoElementoBase(tecLinha, 'Linha Verso Topo', '', 160, 195, Larg - 320, 16);
  E.CorTexto := FCert.CorSecundaria; E.EspessuraBorda := 3;
  AddVerso(E);

  E := NovoElementoBase(tecTexto, 'Dados do Registro',
    'Titular: [nome]' + LineEnding +
    'Documento: [documento]' + LineEnding +
    'Curso / Evento: [curso]' + LineEnding +
    'Carga Horária: [carga_horaria]   |   Conclusão: [data]',
    160, 240, Larg - 320, 220);
  E.FonteNome := 'Segoe UI'; E.FonteTam := 24; E.Alinhamento := taLeftJustify; E.CorTexto := FCert.CorTexto;
  AddVerso(E);

  E := NovoElementoBase(tecTexto, 'Hash SHA-256',
    'Código de Autenticidade (SHA-256):' + LineEnding + '[hash]',
    160, 500, Larg - 520, 140);
  E.FonteNome := 'Segoe UI'; E.FonteTam := 18; E.Alinhamento := taLeftJustify; E.CorTexto := FCert.CorTexto;
  AddVerso(E);

  E := NovoElementoBase(tecQR, 'QR Code Validação', '[url]',
    Larg - 390, 480, 230, 230);
  AddVerso(E);

  E := NovoElementoBase(tecTexto, 'Link de Validação',
    'Valide a autenticidade deste documento em:' + LineEnding + '[url]',
    160, 660, Larg - 520, 95);
  E.FonteNome := 'Segoe UI'; E.FonteTam := 18; E.Alinhamento := taLeftJustify; E.CorTexto := FCert.CorPrimaria;
  AddVerso(E);

  E := NovoElementoBase(tecLinha, 'Linha Secretaria', '', Larg div 2 - 220, Alt - 210, 440, 16);
  E.CorTexto := FCert.CorTexto; E.EspessuraBorda := 2;
  AddVerso(E);

  E := NovoElementoBase(tecTexto, 'Secretaria / Registro',
    'Secretaria Acadêmica / Registro de Certificados',
    Larg div 2 - 260, Alt - 185, 520, 65);
  E.FonteNome := 'Segoe UI'; E.FonteTam := 20; E.CorTexto := FCert.CorTexto;
  AddVerso(E);
end;

procedure TfrmCertificado.AplicarTemaPadrao(TemaIdx: Integer; RecriarElementos: Boolean);
var
  E: TCertElemento;
  Larg, Alt: Integer;
  procedure AddFrente(const El: TCertElemento);
  var
    N: Integer;
  begin
    N := Length(FCert.Elementos);
    SetLength(FCert.Elementos, N + 1);
    FCert.Elementos[N] := El;
  end;
begin
  FCert.Tema := TemaIdx;
  FCert.Orientacao := 'H';
  if Trim(FCert.UrlValidacao) = '' then
    FCert.UrlValidacao := 'https://meusite.com.br?certificado=[link]';
  FCert.VersoHabilitado := True;
  FCert.VersoCorFundo := clWhite;
  FCert.VersoBordaEstilo := 1;
  DimensoesDoc(Larg, Alt);

  case TemaIdx of
    0: begin
         FCert.CorFundo := $00F1F8FB;
         FCert.CorPrimaria := $004C2B1A;
         FCert.CorSecundaria := $004BA2C9;
         FCert.CorTexto := $002B2B2B;
         FCert.BordaEstilo := 1;
         FCert.BordaEspessura := 5;
       end;
    1: begin
         FCert.CorFundo := clWhite;
         FCert.CorPrimaria := $004B2A14;
         FCert.CorSecundaria := $003EA3D4;
         FCert.CorTexto := $00222222;
         FCert.BordaEstilo := 3;
         FCert.BordaEspessura := 6;
       end;
    2: begin
         FCert.CorFundo := $00E2EFF6;
         FCert.CorPrimaria := $002D4B6E;
         FCert.CorSecundaria := $005594B8;
         FCert.CorTexto := $00222222;
         FCert.BordaEstilo := 2;
         FCert.BordaEspessura := 4;
       end;
    3: begin
         FCert.CorFundo := clWhite;
         FCert.CorPrimaria := $005B2E17;
         FCert.CorSecundaria := $004AA4D1;
         FCert.CorTexto := $00242424;
         FCert.BordaEstilo := 3;
         FCert.BordaEspessura := 4;
       end;
    4: begin
         FCert.CorFundo := $00F2F7FA;
         FCert.CorPrimaria := $002D227E;
         FCert.CorSecundaria := $004A3D36;
         FCert.CorTexto := $00222222;
         FCert.BordaEstilo := 1;
         FCert.BordaEspessura := 3;
       end;
    6: begin
         FCert.CorFundo := clWhite;
         FCert.CorPrimaria := $007A4B1D;
         FCert.CorSecundaria := $00D8A86A;
         FCert.CorTexto := $002B2B2B;
         FCert.BordaEstilo := 1;
         FCert.BordaEspessura := 2;
       end;
    7: begin
         FCert.CorFundo := $00EBF6FC;
         FCert.CorPrimaria := $00B87314;
         FCert.CorSecundaria := $002C2CD6;
         FCert.CorTexto := $00222222;
         FCert.BordaEstilo := 0;
         FCert.BordaEspessura := 3;
       end;
  else
    begin
      FCert.CorFundo := clWhite;
      FCert.CorPrimaria := $004C2B1A;
      FCert.CorSecundaria := $004BA2C9;
      FCert.CorTexto := $00222222;
      FCert.BordaEstilo := 2;
      FCert.BordaEspessura := 4;
    end;
  end;

  if not RecriarElementos then Exit;

  SetLength(FCert.Elementos, 0);
  FProximoElemId := 1;

  if TemaIdx = 0 then
  begin
    E := NovoElementoBase(tecSelo, 'Estrelas Topo', '', Larg div 2 - 120, 75, 240, 100);
    E.EstiloExtra := 2;
    AddFrente(E);
  end
  else
  begin
    E := NovoElementoBase(tecSelo, 'Selo Medalha', '', Larg div 2 - 95, Alt - 310, 190, 210);
    E.EstiloExtra := IfThen(TemaIdx = 4, 3, 0);
    AddFrente(E);
  end;

  if TemaIdx = 6 then
    E := NovoElementoBase(tecTexto, 'Título', 'Menção Honrosa', 200, 170, Larg - 400, 130)
  else
    E := NovoElementoBase(tecTexto, 'Título', 'CERTIFICADO', 200, 180, Larg - 400, 120);
  if TemaIdx in [3, 6] then E.FonteNome := 'Segoe Script' else E.FonteNome := 'Georgia';
  E.FonteTam := 72; E.Negrito := True; E.CorTexto := FCert.CorPrimaria;
  AddFrente(E);

  E := NovoElementoBase(tecTexto, 'Subtítulo', 'DE CONCLUSÃO DE CURSO', 250, 300, Larg - 500, 65);
  E.FonteNome := 'Georgia'; E.FonteTam := 30; E.CorTexto := FCert.CorPrimaria;
  AddFrente(E);

  E := NovoElementoBase(tecTexto, 'Curso / Tema', '[curso]', 220, 385, Larg - 440, 80);
  E.FonteNome := 'Segoe UI'; E.FonteTam := 28; E.Negrito := True; E.CorTexto := FCert.CorTexto;
  AddFrente(E);

  E := NovoElementoBase(tecTexto, 'Nome do Aluno', '[nome]', 220, 495, Larg - 440, 120);
  E.FonteNome := 'Segoe Script'; E.FonteTam := 54; E.Italico := True; E.CorTexto := FCert.CorTexto;
  AddFrente(E);

  E := NovoElementoBase(tecLinha, 'Linha Nome', '', Larg div 2 - 360, 620, 720, 20);
  E.CorTexto := FCert.CorPrimaria; E.EspessuraBorda := 3;
  AddFrente(E);

  E := NovoElementoBase(tecTexto, 'Texto Principal',
    'Certificamos que [nome] (Doc.: [documento]) concluiu com êxito [curso], com carga horária total de [carga_horaria], em [data].',
    240, 660, Larg - 480, 145);
  E.FonteNome := 'Segoe UI'; E.FonteTam := 24; E.CorTexto := FCert.CorTexto;
  AddFrente(E);

  E := NovoElementoBase(tecLinha, 'Linha Assinatura 1', '', 210, Alt - 220, 360, 18);
  E.CorTexto := FCert.CorTexto; E.EspessuraBorda := 2;
  AddFrente(E);

  E := NovoElementoBase(tecTexto, 'Assinatura 1', 'Diretor Executivo' + LineEnding + 'Instituição de Ensino',
    210, Alt - 196, 360, 85);
  E.FonteNome := 'Segoe UI'; E.FonteTam := 20; E.CorTexto := FCert.CorTexto;
  AddFrente(E);

  E := NovoElementoBase(tecLinha, 'Linha Assinatura 2', '', Larg - 570, Alt - 220, 360, 18);
  E.CorTexto := FCert.CorTexto; E.EspessuraBorda := 2;
  AddFrente(E);

  E := NovoElementoBase(tecTexto, 'Assinatura 2', 'Coordenação Pedagógica' + LineEnding + 'Data: [data]',
    Larg - 570, Alt - 196, 360, 85);
  E.FonteNome := 'Segoe UI'; E.FonteTam := 20; E.CorTexto := FCert.CorTexto;
  AddFrente(E);

  SetLength(FCert.VersoElementos, 0);
  CriarVersoPadraoSeVazio;
  FSelecionadoIdx := 0;
end;

function TfrmCertificado.SerializarArrayJSON(const ArrSrc: TCertElementoArray): string;
var
  Arr: TJSONArray;
  Obj: TJSONObject;
  I: Integer;
begin
  Arr := TJSONArray.Create;
  try
    for I := 0 to High(ArrSrc) do
    begin
      Obj := TJSONObject.Create;
      with ArrSrc[I] do
      begin
        Obj.Add('id', Id);
        Obj.Add('tipo', Ord(Tipo));
        Obj.Add('rotulo', Rotulo);
        Obj.Add('texto', Texto);
        Obj.Add('x', X);
        Obj.Add('y', Y);
        Obj.Add('w', W);
        Obj.Add('h', H);
        Obj.Add('fonte_nome', FonteNome);
        Obj.Add('fonte_tam', FonteTam);
        Obj.Add('negrito', Negrito);
        Obj.Add('italico', Italico);
        Obj.Add('sublinhado', Sublinhado);
        Obj.Add('alinhamento', Ord(Alinhamento));
        Obj.Add('cor_texto', ColorToHex(CorTexto));
        Obj.Add('cor_fundo', ColorToHex(CorFundo));
        Obj.Add('cor_borda', ColorToHex(CorBorda));
        Obj.Add('esp_borda', EspessuraBorda);
        Obj.Add('transparente', FundoTransparente);
        Obj.Add('estilo_extra', EstiloExtra);
        Obj.Add('imagem_path', ImagemPath);
        Obj.Add('img_stretch', ImagemStretch);
        Obj.Add('img_transp', ImagemTransparente);
        Obj.Add('visivel', Visivel);
        Obj.Add('opacidade', Opacidade);
        Obj.Add('bloqueado', Bloqueado);
        Obj.Add('fx_sombra', EfeitoSombra);
        Obj.Add('fx_sombra_cor', ColorToHex(SombraCor));
        Obj.Add('fx_sombra_dist', SombraDist);
        Obj.Add('fx_contorno', EfeitoContorno);
        Obj.Add('fx_3d', Efeito3D);
        Obj.Add('fx_brilho', EfeitoBrilho);
        Obj.Add('fx_degrade', EfeitoDegrade);
      end;
      Arr.Add(Obj);
    end;
    Result := Arr.AsJSON;
  finally
    Arr.Free;
  end;
end;

procedure TfrmCertificado.DeserializarArrayJSON(const JsonStr: string; var ArrDst: TCertElementoArray);
var
  Data: TJSONData;
  Arr: TJSONArray;
  Obj: TJSONObject;
  I: Integer;
  E: TCertElemento;
begin
  SetLength(ArrDst, 0);
  if Trim(JsonStr) = '' then Exit;

  Data := nil;
  try
    Data := GetJSON(JsonStr);
    if not (Data is TJSONArray) then Exit;
    Arr := TJSONArray(Data);
    SetLength(ArrDst, Arr.Count);
    for I := 0 to Arr.Count - 1 do
    begin
      Obj := Arr.Objects[I];
      E := NovoElementoBase(TTipoElemCert(Obj.Get('tipo', 0)),
        Obj.Get('rotulo', 'Item'), Obj.Get('texto', ''),
        Obj.Get('x', 100), Obj.Get('y', 100), Obj.Get('w', 300), Obj.Get('h', 80));
      E.Id := Obj.Get('id', I + 1);
      if E.Id >= FProximoElemId then FProximoElemId := E.Id + 1;
      E.FonteNome := Obj.Get('fonte_nome', 'Georgia');
      E.FonteTam := Obj.Get('fonte_tam', 28);
      E.Negrito := Obj.Get('negrito', False);
      E.Italico := Obj.Get('italico', False);
      E.Sublinhado := Obj.Get('sublinhado', False);
      E.Alinhamento := TAlignment(EnsureRange(Obj.Get('alinhamento', 2), 0, 2));
      E.CorTexto := HexToColor(Obj.Get('cor_texto', '#2B2B2B'), clBlack);
      E.CorFundo := HexToColor(Obj.Get('cor_fundo', '#FFFFFF'), clWhite);
      E.CorBorda := HexToColor(Obj.Get('cor_borda', '#C9A24B'), clGray);
      E.EspessuraBorda := Obj.Get('esp_borda', 0);
      E.FundoTransparente := Obj.Get('transparente', True);
      E.EstiloExtra := Obj.Get('estilo_extra', 0);
      E.ImagemPath := Obj.Get('imagem_path', '');
      E.ImagemStretch := Obj.Get('img_stretch', True);
      E.ImagemTransparente := Obj.Get('img_transp', False);
      E.Visivel := Obj.Get('visivel', True);
      E.Opacidade := EnsureRange(Obj.Get('opacidade', 100), 10, 100);
      E.Bloqueado := Obj.Get('bloqueado', False);
      E.EfeitoSombra := Obj.Get('fx_sombra', False);
      E.SombraCor := HexToColor(Obj.Get('fx_sombra_cor', '#404040'), $00404040);
      E.SombraDist := EnsureRange(Obj.Get('fx_sombra_dist', 6), 1, 30);
      E.EfeitoContorno := Obj.Get('fx_contorno', False);
      E.Efeito3D := Obj.Get('fx_3d', False);
      E.EfeitoBrilho := Obj.Get('fx_brilho', False);
      E.EfeitoDegrade := Obj.Get('fx_degrade', False);
      ArrDst[I] := E;
    end;
  finally
    Data.Free;
  end;
end;

procedure TfrmCertificado.GarantirCertificadosIniciais;
var
  Conn: TZConnection;
  Q: TZQuery;
  Qtd, T: Integer;
  Nomes: array[0..2] of string = (
    'Certificado Clássico (Marinho & Ouro)',
    'Certificado Moderno (Ondas & Medalha)',
    'Certificado Executivo (Faixa & Selo)'
  );
  Temas: array[0..2] of Integer = (0, 1, 3);
begin
  Conn := Conexao;
  if not Assigned(Conn) then Exit;

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := 'SELECT COUNT(*) AS qtd FROM certificados';
    Q.Open;
    Qtd := Q.FieldByName('qtd').AsInteger;
    Q.Close;
    if Qtd > 0 then Exit;

    for T := 0 to 2 do
    begin
      AplicarTemaPadrao(Temas[T], True);
      Q.SQL.Text :=
        'INSERT INTO certificados (nome, orientacao, tema, cor_fundo, cor_primaria, cor_secundaria, ' +
        'cor_texto, borda_estilo, borda_espessura, imagem_fundo, url_validacao, verso_habilitado, ' +
        'verso_cor_fundo, verso_borda_estilo, verso_imagem_fundo, verso_elementos_json, elementos_json, dtcad) ' +
        'VALUES (:nome, :ori, :tema, :cf, :cp, :cs, :ct, :be, :besp, :imgf, :urlv, :vh, :vcf, :vbe, :vimg, :vjson, :json, :dt)';
      Q.ParamByName('nome').AsString := Nomes[T];
      Q.ParamByName('ori').AsString := FCert.Orientacao;
      Q.ParamByName('tema').AsInteger := FCert.Tema;
      Q.ParamByName('cf').AsString := ColorToHex(FCert.CorFundo);
      Q.ParamByName('cp').AsString := ColorToHex(FCert.CorPrimaria);
      Q.ParamByName('cs').AsString := ColorToHex(FCert.CorSecundaria);
      Q.ParamByName('ct').AsString := ColorToHex(FCert.CorTexto);
      Q.ParamByName('be').AsInteger := FCert.BordaEstilo;
      Q.ParamByName('besp').AsInteger := FCert.BordaEspessura;
      Q.ParamByName('imgf').AsString := FCert.ImagemFundo;
      Q.ParamByName('urlv').AsString := FCert.UrlValidacao;
      Q.ParamByName('vh').AsInteger := 1;
      Q.ParamByName('vcf').AsString := ColorToHex(FCert.VersoCorFundo);
      Q.ParamByName('vbe').AsInteger := FCert.VersoBordaEstilo;
      Q.ParamByName('vimg').AsString := FCert.VersoImagemFundo;
      Q.ParamByName('vjson').AsString := SerializarArrayJSON(FCert.VersoElementos);
      Q.ParamByName('json').AsString := SerializarArrayJSON(FCert.Elementos);
      Q.ParamByName('dt').AsString := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now);
      Q.ExecSQL;
    end;
  finally
    Q.Free;
  end;
end;

procedure TfrmCertificado.CarregarListaCerts(SelecionarId: Int64 = 0);
var
  Conn: TZConnection;
  Q: TZQuery;
  Idx, SelIdx: Integer;
begin
  Conn := Conexao;
  if not Assigned(Conn) then Exit;

  FAtualizandoUI := True;
  try
    FComboCerts.Items.Clear;
    SelIdx := 0;
    Q := TZQuery.Create(nil);
    try
      Q.Connection := Conn;
      Q.SQL.Text := 'SELECT id, nome FROM certificados ORDER BY nome, id';
      Q.Open;
      while not Q.EOF do
      begin
        Idx := FComboCerts.Items.AddObject(Q.FieldByName('nome').AsString,
          TObject(PtrInt(Q.FieldByName('id').AsLargeInt)));
        if (SelecionarId > 0) and (Q.FieldByName('id').AsLargeInt = SelecionarId) then
          SelIdx := Idx;
        Q.Next;
      end;
    finally
      Q.Free;
    end;
    if FComboCerts.Items.Count > 0 then
    begin
      FComboCerts.ItemIndex := SelIdx;
      CarregarCertPorId(PtrInt(FComboCerts.Items.Objects[SelIdx]));
    end;
  finally
    FAtualizandoUI := False;
  end;
end;

procedure TfrmCertificado.CarregarCertPorId(CertId: Int64);
var
  Conn: TZConnection;
  Q: TZQuery;
begin
  Conn := Conexao;
  if not Assigned(Conn) then Exit;

  FProximoElemId := 1;
  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := 'SELECT * FROM certificados WHERE id = :id';
    Q.ParamByName('id').AsLargeInt := CertId;
    Q.Open;
    if Q.EOF then Exit;

    FCert.Id := Q.FieldByName('id').AsLargeInt;
    FCert.Nome := Q.FieldByName('nome').AsString;
    FCert.Orientacao := UpperCase(Trim(Q.FieldByName('orientacao').AsString));
    if FCert.Orientacao <> 'V' then FCert.Orientacao := 'H';
    FCert.Tema := Q.FieldByName('tema').AsInteger;
    FCert.CorFundo := HexToColor(Q.FieldByName('cor_fundo').AsString, $00F1F8FB);
    FCert.CorPrimaria := HexToColor(Q.FieldByName('cor_primaria').AsString, $004C2B1A);
    FCert.CorSecundaria := HexToColor(Q.FieldByName('cor_secundaria').AsString, $004BA2C9);
    FCert.CorTexto := HexToColor(Q.FieldByName('cor_texto').AsString, $002B2B2B);
    FCert.BordaEstilo := Q.FieldByName('borda_estilo').AsInteger;
    FCert.BordaEspessura := Q.FieldByName('borda_espessura').AsInteger;
    if Q.FindField('imagem_fundo') <> nil then
      FCert.ImagemFundo := Trim(Q.FieldByName('imagem_fundo').AsString)
    else
      FCert.ImagemFundo := '';
    if Q.FindField('url_validacao') <> nil then
      FCert.UrlValidacao := Trim(Q.FieldByName('url_validacao').AsString)
    else
      FCert.UrlValidacao := '';
    if FCert.UrlValidacao = '' then
      FCert.UrlValidacao := 'https://meusite.com.br?certificado=[link]';
    if Q.FindField('verso_habilitado') <> nil then
      FCert.VersoHabilitado := Q.FieldByName('verso_habilitado').AsInteger <> 0
    else
      FCert.VersoHabilitado := True;
    if Q.FindField('verso_cor_fundo') <> nil then
      FCert.VersoCorFundo := HexToColor(Q.FieldByName('verso_cor_fundo').AsString, clWhite)
    else
      FCert.VersoCorFundo := clWhite;
    if Q.FindField('verso_borda_estilo') <> nil then
      FCert.VersoBordaEstilo := Q.FieldByName('verso_borda_estilo').AsInteger
    else
      FCert.VersoBordaEstilo := 1;
    if Q.FindField('verso_imagem_fundo') <> nil then
      FCert.VersoImagemFundo := Trim(Q.FieldByName('verso_imagem_fundo').AsString)
    else
      FCert.VersoImagemFundo := '';

    FCert.DtCad := Q.FieldByName('dtcad').AsString;
    DeserializarArrayJSON(Q.FieldByName('elementos_json').AsString, FCert.Elementos);
    if Q.FindField('verso_elementos_json') <> nil then
      DeserializarArrayJSON(Q.FieldByName('verso_elementos_json').AsString, FCert.VersoElementos)
    else
      SetLength(FCert.VersoElementos, 0);
  finally
    Q.Free;
  end;

  CriarVersoPadraoSeVazio;

  FAtualizandoUI := True;
  try
    Caption := FCert.Nome + ' — ' + Tr('Certificados (Frente, Verso, Lote e SHA-256)');
    FComboOrientacao.ItemIndex := IfThen(OrientacaoPaisagem, 0, 1);
    FEdtUrlBase.Text := FCert.UrlValidacao;
  finally
    FAtualizandoUI := False;
  end;

  SincronizarAparenciaFace;
  if QtdElementosAtivos > 0 then FSelecionadoIdx := 0 else FSelecionadoIdx := -1;
  AjustarZoomCanvas;
  SincronizarListaCamadas;
  SincronizarInspetor;
  AtualizarVisual;
  CarregarLote;
end;

procedure TfrmCertificado.SincronizarAparenciaFace;
begin
  FAtualizandoUI := True;
  try
    FComboTema.Enabled := not FEditandoVerso;
    FComboTema.ItemIndex := EnsureRange(FCert.Tema, 0, FComboTema.Items.Count - 1);
    FCorPrimariaBtn.ButtonColor := FCert.CorPrimaria;
    FCorSecundariaBtn.ButtonColor := FCert.CorSecundaria;
    FSpinBordaEsp.Value := EnsureRange(FCert.BordaEspessura, 1, 20);
    if FEditandoVerso then
    begin
      FCorFundoCertBtn.ButtonColor := FCert.VersoCorFundo;
      FComboBordaEstilo.ItemIndex := EnsureRange(FCert.VersoBordaEstilo, 0, FComboBordaEstilo.Items.Count - 1);
      if FCert.VersoImagemFundo <> '' then
        FLblFundoInfo.Caption := Tr('Fundo (Verso): ') + ExtractFileName(FCert.VersoImagemFundo)
      else
        FLblFundoInfo.Caption := Tr('Fundo (Verso): Sólido');
    end
    else
    begin
      FCorFundoCertBtn.ButtonColor := FCert.CorFundo;
      FComboBordaEstilo.ItemIndex := EnsureRange(FCert.BordaEstilo, 0, FComboBordaEstilo.Items.Count - 1);
      if FCert.ImagemFundo <> '' then
        FLblFundoInfo.Caption := Tr('Fundo: ') + ExtractFileName(FCert.ImagemFundo)
      else
        FLblFundoInfo.Caption := Tr('Fundo: Tema padrão');
    end;
  finally
    FAtualizandoUI := False;
  end;
end;

procedure TfrmCertificado.SalvarCertAtual;
var
  Conn: TZConnection;
  Q: TZQuery;
begin
  if FCert.Id <= 0 then Exit;
  Conn := Conexao;
  if not Assigned(Conn) then Exit;

  if Trim(FEdtUrlBase.Text) <> '' then
    FCert.UrlValidacao := Trim(FEdtUrlBase.Text);

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text :=
      'UPDATE certificados SET nome = :nome, orientacao = :ori, tema = :tema, ' +
      'cor_fundo = :cf, cor_primaria = :cp, cor_secundaria = :cs, cor_texto = :ct, ' +
      'borda_estilo = :be, borda_espessura = :besp, imagem_fundo = :imgf, ' +
      'url_validacao = :urlv, verso_habilitado = :vh, verso_cor_fundo = :vcf, ' +
      'verso_borda_estilo = :vbe, verso_imagem_fundo = :vimg, ' +
      'verso_elementos_json = :vjson, elementos_json = :json WHERE id = :id';
    Q.ParamByName('nome').AsString := FCert.Nome;
    Q.ParamByName('ori').AsString := FCert.Orientacao;
    Q.ParamByName('tema').AsInteger := FCert.Tema;
    Q.ParamByName('cf').AsString := ColorToHex(FCert.CorFundo);
    Q.ParamByName('cp').AsString := ColorToHex(FCert.CorPrimaria);
    Q.ParamByName('cs').AsString := ColorToHex(FCert.CorSecundaria);
    Q.ParamByName('ct').AsString := ColorToHex(FCert.CorTexto);
    Q.ParamByName('be').AsInteger := FCert.BordaEstilo;
    Q.ParamByName('besp').AsInteger := FCert.BordaEspessura;
    Q.ParamByName('imgf').AsString := FCert.ImagemFundo;
    Q.ParamByName('urlv').AsString := FCert.UrlValidacao;
    Q.ParamByName('vh').AsInteger := IfThen(FCert.VersoHabilitado, 1, 0);
    Q.ParamByName('vcf').AsString := ColorToHex(FCert.VersoCorFundo);
    Q.ParamByName('vbe').AsInteger := FCert.VersoBordaEstilo;
    Q.ParamByName('vimg').AsString := FCert.VersoImagemFundo;
    Q.ParamByName('vjson').AsString := SerializarArrayJSON(FCert.VersoElementos);
    Q.ParamByName('json').AsString := SerializarArrayJSON(FCert.Elementos);
    Q.ParamByName('id').AsLargeInt := FCert.Id;
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

function TfrmCertificado.SubstituirPlaceholders(const Texto: string; const Item: TCertLoteItem): string;
var
  UrlFinal, HashAtu: string;
begin
  Result := Texto;
  HashAtu := Item.HashSha256;
  if HashAtu = '' then
    HashAtu := CalcularHashRegistro(Item);
  UrlFinal := Item.UrlValidacao;
  if UrlFinal = '' then
    UrlFinal := MontarUrlValidacao(FEdtUrlBase.Text, HashAtu);

  Result := StringReplace(Result, '[nome]', Item.Nome, [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '[documento]', Item.Documento, [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '[cpf]', Item.Documento, [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '[curso]', Item.Curso, [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '[carga_horaria]', Item.CargaHoraria, [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '[data]', Item.DataConclusao, [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '[hash]', HashAtu, [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '[url]', UrlFinal, [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '[link]', UrlFinal, [rfReplaceAll, rfIgnoreCase]);
end;

function TfrmCertificado.RenderizarBitmap(EmVerso: Boolean = False; const ItemLote: PChar = nil): TBitmap;
var
  Dummy: TCertLoteItem;
begin
  FillChar(Dummy, SizeOf(Dummy), 0);
  Result := RenderizarBitmapParaItem(EmVerso, Dummy, False);
end;

function TfrmCertificado.RenderizarBitmapParaItem(EmVerso: Boolean;
  const Item: TCertLoteItem; UsarItem: Boolean): TBitmap;
var
  LargPx, AltPx, I, Qtd: Integer;
  E: TCertElemento;
  Txt: string;
  PreviewItem: TCertLoteItem;
begin
  DimensoesDoc(LargPx, AltPx);
  Result := TBitmap.Create;
  Result.PixelFormat := pf24bit;
  Result.SetSize(LargPx, AltPx);

  if not UsarItem then
  begin
    if Length(FLote) > 0 then
      PreviewItem := FLote[0]
    else
    begin
      PreviewItem.Nome := 'Nome Completo do Participante';
      PreviewItem.Documento := '000.000.000-00';
      PreviewItem.Curso := 'Excelência Profissional e Liderança';
      PreviewItem.CargaHoraria := '40 horas';
      PreviewItem.DataConclusao := FormatDateTime('dd/mm/yyyy', Date);
      PreviewItem.HashSha256 := SHA256Hex('EXEMPLO|' + FCert.Nome);
      PreviewItem.UrlValidacao := MontarUrlValidacao(FEdtUrlBase.Text, PreviewItem.HashSha256);
    end;
  end
  else
    PreviewItem := Item;

  DesenharTemaFundo(Result.Canvas, LargPx, AltPx, FCert, EmVerso);

  if EmVerso then
    Qtd := Length(FCert.VersoElementos)
  else
    Qtd := Length(FCert.Elementos);

  for I := 0 to Qtd - 1 do
  begin
    if EmVerso then E := FCert.VersoElementos[I] else E := FCert.Elementos[I];
    Txt := SubstituirPlaceholders(E.Texto, PreviewItem);
    DesenharElemento(Result.Canvas, E, FCert, Txt);
  end;
end;

procedure TfrmCertificado.AtualizarVisual;
begin
  FCanvas.AtualizarBuffer;
end;

procedure TfrmCertificado.SelecionarElemento(Idx: Integer);
begin
  if (Idx < -1) or (Idx >= QtdElementosAtivos) then Idx := -1;
  FSelecionadoIdx := Idx;
  if (Idx >= 0) and (Idx < FLstCamadas.Items.Count) then
    FLstCamadas.ItemIndex := Idx
  else
    FLstCamadas.ItemIndex := -1;
  SincronizarInspetor;
  FCanvas.Invalidate;
end;

procedure TfrmCertificado.SincronizarListaCamadas;
var
  I: Integer;
  E: TCertElemento;
  Sufixo: string;
begin
  FAtualizandoUI := True;
  try
    FLstCamadas.Items.Clear;
    for I := 0 to QtdElementosAtivos - 1 do
    begin
      E := ObterElementoAtivo(I);
      Sufixo := '';
      if E.EfeitoSombra or E.Efeito3D or E.EfeitoContorno or E.EfeitoBrilho or E.EfeitoDegrade then
        Sufixo := Sufixo + ' [fx]';
      if E.Opacidade < 100 then
        Sufixo := Sufixo + Format(' %d%%', [E.Opacidade]);
      if E.Bloqueado then
        Sufixo := Sufixo + ' [' + Tr('Tranc.') + ']';
      if not E.Visivel then
        Sufixo := Sufixo + ' (' + Tr('Oculto') + ')';
      FLstCamadas.Items.Add(Format('%d. %s%s', [I + 1, E.Rotulo, Sufixo]));
    end;
    if (FSelecionadoIdx >= 0) and (FSelecionadoIdx < FLstCamadas.Items.Count) then
      FLstCamadas.ItemIndex := FSelecionadoIdx;
  finally
    FAtualizandoUI := False;
  end;
end;

procedure TfrmCertificado.ReorganizarGruposInspetor;
var
  Grupos: array[0..9] of TPanel;
  I, Y: Integer;
begin
  if not FPnlPropsElem.Visible then
  begin
    FPnlAparenciaFace.Top := FLblSelInfo.Top + FLblSelInfo.Height + 12;
    Exit;
  end;
  Grupos[0] := FPnlGrpIdent;
  Grupos[1] := FPnlGrpTexto;
  Grupos[2] := FPnlGrpFonte;
  Grupos[3] := FPnlGrpImagem;
  Grupos[4] := FPnlGrpCorTexto;
  Grupos[5] := FPnlGrpCorFundo;
  Grupos[6] := FPnlGrpBorda;
  Grupos[7] := FPnlGrpEstilo;
  Grupos[8] := FPnlGrpPos;
  Grupos[9] := FPnlGrpFx;

  Y := 0;
  for I := 0 to High(Grupos) do
  begin
    if Grupos[I].Visible then
    begin
      Grupos[I].Top := Y;
      Inc(Y, Grupos[I].Height + 2);
    end;
  end;
  FPnlPropsElem.Height := Max(24, Y);
  FPnlAparenciaFace.Top := FPnlPropsElem.Top + FPnlPropsElem.Height + 12;
end;

procedure TfrmCertificado.SincronizarInspetor;
var
  E: TCertElemento;
  TemSel: Boolean;
begin
  TemSel := (FSelecionadoIdx >= 0) and (FSelecionadoIdx < QtdElementosAtivos);
  FPnlPropsElem.Visible := TemSel;
  FPnlPropsElem.Enabled := TemSel;
  if not TemSel then
  begin
    FLblSelInfo.Caption := Tr('Clique em um item no certificado para editar.');
    ReorganizarGruposInspetor;
    Exit;
  end;

  E := ObterElementoAtivo(FSelecionadoIdx);
  FLblSelInfo.Caption := Format(Tr('Editando: %s'), [E.Rotulo]);
  FAtualizandoUI := True;
  try
    { Visibilidade contextual por tipo de elemento }
    FPnlGrpIdent.Visible := True;
    FPnlGrpTexto.Visible := E.Tipo in [tecTexto, tecCaixa, tecQR, tecFaixa, tecMarcaDagua];
    FPnlGrpFonte.Visible := E.Tipo in [tecTexto, tecCaixa, tecFaixa, tecMarcaDagua];
    FPnlGrpImagem.Visible := E.Tipo = tecImagem;
    FPnlGrpCorTexto.Visible := E.Tipo in [tecTexto, tecLinha, tecCaixa, tecMoldura, tecCantoneira, tecFaixa, tecEstrelas, tecMarcaDagua];
    FPnlGrpCorFundo.Visible := E.Tipo in [tecTexto, tecCaixa, tecFaixa];
    FPnlGrpBorda.Visible := E.Tipo in [tecTexto, tecLinha, tecCaixa, tecImagem, tecQR, tecMoldura, tecCantoneira];
    FPnlGrpEstilo.Visible := E.Tipo in [tecLinha, tecSelo, tecMoldura, tecCantoneira, tecFaixa, tecEstrelas];
    FPnlGrpPos.Visible := True;
    FPnlGrpFx.Visible := True;

    { Visibilidade dos efeitos fx conforme o tipo }
    FChkEfeitoSombra.Visible := E.Tipo in [tecTexto, tecCaixa, tecImagem, tecQR, tecFaixa, tecSelo];
    FSombraCorBtn.Visible := FChkEfeitoSombra.Visible;
    FSpinSombraDist.Visible := FChkEfeitoSombra.Visible;
    FChkEfeito3D.Visible := E.Tipo in [tecTexto, tecCaixa, tecFaixa, tecMarcaDagua];
    FChkEfeitoContorno.Visible := E.Tipo in [tecTexto, tecMarcaDagua];
    FChkEfeitoBrilho.Visible := E.Tipo in [tecTexto, tecCaixa, tecFaixa];
    FChkEfeitoDegrade.Visible := E.Tipo in [tecTexto, tecCaixa, tecFaixa];

    { Opções de estilo específicas do tipo }
    FComboEstiloExtra.Items.Clear;
    case E.Tipo of
      tecLinha:
        begin
          FComboEstiloExtra.Items.Add(Tr('0 - Linha Simples'));
          FComboEstiloExtra.Items.Add(Tr('1 - Linha Dupla'));
        end;
      tecSelo:
        begin
          FComboEstiloExtra.Items.Add(Tr('0 - Medalha Ouro'));
          FComboEstiloExtra.Items.Add(Tr('1 - Roseta Azul/Ouro'));
          FComboEstiloExtra.Items.Add(Tr('2 - 5 Estrelas'));
          FComboEstiloExtra.Items.Add(Tr('3 - Selo Bordô/Ouro'));
        end;
      tecMoldura:
        begin
          FComboEstiloExtra.Items.Add(Tr('0 - Moldura Simples'));
          FComboEstiloExtra.Items.Add(Tr('1 - Moldura Dupla'));
          FComboEstiloExtra.Items.Add(Tr('2 - Cantos Destacados'));
          FComboEstiloExtra.Items.Add(Tr('3 - Moldura Tracejada'));
        end;
      tecCantoneira:
        begin
          FComboEstiloExtra.Items.Add(Tr('0 - Canto L Clássico'));
          FComboEstiloExtra.Items.Add(Tr('1 - Triângulo Sup. Esq.'));
          FComboEstiloExtra.Items.Add(Tr('2 - Triângulo Sup. Dir.'));
          FComboEstiloExtra.Items.Add(Tr('3 - Triângulo Inf. Esq.'));
          FComboEstiloExtra.Items.Add(Tr('4 - Triângulo Inf. Dir.'));
        end;
      tecFaixa:
        begin
          FComboEstiloExtra.Items.Add(Tr('0 - Faixa Horizontal (V)'));
          FComboEstiloExtra.Items.Add(Tr('1 - Marcador Vertical'));
          FComboEstiloExtra.Items.Add(Tr('2 - Faixa Arredondada'));
        end;
      tecEstrelas:
        begin
          FComboEstiloExtra.Items.Add(Tr('0 - 5 Estrelas em Arco'));
          FComboEstiloExtra.Items.Add(Tr('1 - 3 Estrelas'));
          FComboEstiloExtra.Items.Add(Tr('2 - 1 Estrela Central'));
        end;
    end;

    FEdtRotulo.Text := E.Rotulo;
    FMemoTexto.Lines.Text := E.Texto;
    FComboFonte.Text := E.FonteNome;
    FSpinFonteTam.Value := EnsureRange(E.FonteTam, 8, 180);
    FBtnNegrito.Down := E.Negrito;
    FBtnItalico.Down := E.Italico;
    FBtnSubl.Down := E.Sublinhado;
    FBtnAlinEsq.Down := E.Alinhamento = taLeftJustify;
    FBtnAlinCen.Down := E.Alinhamento = taCenter;
    FBtnAlinDir.Down := E.Alinhamento = taRightJustify;
    FChkImgStretch.Checked := E.ImagemStretch;
    FChkImgTransp.Checked := E.ImagemTransparente;
    FCorTextoBtn.ButtonColor := E.CorTexto;
    FCorFundoElemBtn.ButtonColor := E.CorFundo;
    FChkTransparente.Checked := E.FundoTransparente;
    FCorBordaElemBtn.ButtonColor := E.CorBorda;
    FSpinBordaElem.Value := EnsureRange(E.EspessuraBorda, 0, 30);
    if FComboEstiloExtra.Items.Count > 0 then
      FComboEstiloExtra.ItemIndex := EnsureRange(E.EstiloExtra, 0, FComboEstiloExtra.Items.Count - 1)
    else
      FComboEstiloExtra.ItemIndex := -1;
    FSpinX.Value := E.X;
    FSpinY.Value := E.Y;
    FSpinW.Value := E.W;
    FSpinH.Value := E.H;
    FSpinOpacidade.Value := EnsureRange(E.Opacidade, 10, 100);
    FChkBloqueado.Checked := E.Bloqueado;
    FChkEfeitoSombra.Checked := E.EfeitoSombra;
    FSombraCorBtn.ButtonColor := E.SombraCor;
    FSpinSombraDist.Value := EnsureRange(E.SombraDist, 1, 30);
    FChkEfeito3D.Checked := E.Efeito3D;
    FChkEfeitoContorno.Checked := E.EfeitoContorno;
    FChkEfeitoBrilho.Checked := E.EfeitoBrilho;
    FChkEfeitoDegrade.Checked := E.EfeitoDegrade;
  finally
    FAtualizandoUI := False;
  end;
  ReorganizarGruposInspetor;
end;

procedure TfrmCertificado.PropElemChange(Sender: TObject);
var
  E: TCertElemento;
begin
  if FAtualizandoUI or (FSelecionadoIdx < 0) or (FSelecionadoIdx >= QtdElementosAtivos) then Exit;
  E := ObterElementoAtivo(FSelecionadoIdx);
  E.Rotulo := FEdtRotulo.Text;
  E.Texto := FMemoTexto.Lines.Text;
  if Trim(FComboFonte.Text) <> '' then E.FonteNome := FComboFonte.Text;
  E.FonteTam := FSpinFonteTam.Value;
  E.Negrito := FBtnNegrito.Down;
  E.Italico := FBtnItalico.Down;
  E.Sublinhado := FBtnSubl.Down;
  if FBtnAlinEsq.Down then E.Alinhamento := taLeftJustify
  else if FBtnAlinDir.Down then E.Alinhamento := taRightJustify
  else E.Alinhamento := taCenter;
  E.FundoTransparente := FChkTransparente.Checked;
  E.ImagemStretch := FChkImgStretch.Checked;
  E.ImagemTransparente := FChkImgTransp.Checked;
  E.EspessuraBorda := FSpinBordaElem.Value;
  if FComboEstiloExtra.ItemIndex >= 0 then
    E.EstiloExtra := FComboEstiloExtra.ItemIndex;
  E.X := FSpinX.Value;
  E.Y := FSpinY.Value;
  E.W := FSpinW.Value;
  E.H := FSpinH.Value;
  E.Opacidade := FSpinOpacidade.Value;
  E.Bloqueado := FChkBloqueado.Checked;
  E.EfeitoSombra := FChkEfeitoSombra.Checked;
  E.SombraDist := FSpinSombraDist.Value;
  E.Efeito3D := FChkEfeito3D.Checked;
  E.EfeitoContorno := FChkEfeitoContorno.Checked;
  E.EfeitoBrilho := FChkEfeitoBrilho.Checked;
  E.EfeitoDegrade := FChkEfeitoDegrade.Checked;
  DefinirElementoAtivo(FSelecionadoIdx, E);
  SincronizarListaCamadas;
  AtualizarVisual;
end;

procedure TfrmCertificado.PropElemCorChange(Sender: TObject);
var
  E: TCertElemento;
begin
  if FAtualizandoUI or (FSelecionadoIdx < 0) or (FSelecionadoIdx >= QtdElementosAtivos) then Exit;
  E := ObterElementoAtivo(FSelecionadoIdx);
  E.CorTexto := FCorTextoBtn.ButtonColor;
  E.CorFundo := FCorFundoElemBtn.ButtonColor;
  E.CorBorda := FCorBordaElemBtn.ButtonColor;
  E.SombraCor := FSombraCorBtn.ButtonColor;
  DefinirElementoAtivo(FSelecionadoIdx, E);
  AtualizarVisual;
end;

procedure TfrmCertificado.BtnEscolherImgClick(Sender: TObject);
var
  Dlg: TOpenPictureDialog;
  E: TCertElemento;
begin
  if (FSelecionadoIdx < 0) or (FSelecionadoIdx >= QtdElementosAtivos) then Exit;
  Dlg := TOpenPictureDialog.Create(Self);
  try
    Dlg.Title := Tr('Selecionar imagem / logotipo');
    if Dlg.Execute then
    begin
      E := ObterElementoAtivo(FSelecionadoIdx);
      E.ImagemPath := Dlg.FileName;
      DefinirElementoAtivo(FSelecionadoIdx, E);
      AtualizarVisual;
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TfrmCertificado.BtnInserirTagClick(Sender: TObject);
var
  TagStr: string;
begin
  if (FSelecionadoIdx < 0) or not (Sender is TButton) then Exit;
  TagStr := TButton(Sender).Caption;
  FMemoTexto.SelText := TagStr;
  PropElemChange(FMemoTexto);
end;

procedure TfrmCertificado.PropCertChange(Sender: TObject);
begin
  if FAtualizandoUI then Exit;
  if (Sender = FComboTema) and (not FEditandoVerso) then
  begin
    AplicarTemaPadrao(FComboTema.ItemIndex, False);
    SincronizarAparenciaFace;
  end
  else
  begin
    if FEditandoVerso then
      FCert.VersoBordaEstilo := FComboBordaEstilo.ItemIndex
    else
      FCert.BordaEstilo := FComboBordaEstilo.ItemIndex;
    FCert.BordaEspessura := FSpinBordaEsp.Value;
  end;
  AtualizarVisual;
end;

procedure TfrmCertificado.PropCertCorChange(Sender: TObject);
begin
  if FAtualizandoUI then Exit;
  if FEditandoVerso then
    FCert.VersoCorFundo := FCorFundoCertBtn.ButtonColor
  else
    FCert.CorFundo := FCorFundoCertBtn.ButtonColor;
  FCert.CorPrimaria := FCorPrimariaBtn.ButtonColor;
  FCert.CorSecundaria := FCorSecundariaBtn.ButtonColor;
  AtualizarVisual;
end;

procedure TfrmCertificado.BtnEscolherFundoClick(Sender: TObject);
var
  Dlg: TOpenPictureDialog;
begin
  Dlg := TOpenPictureDialog.Create(Self);
  try
    Dlg.Title := Tr('Selecionar pano de fundo customizado');
    if Dlg.Execute then
    begin
      if FEditandoVerso then
      begin
        FCert.VersoImagemFundo := Dlg.FileName;
        FLblFundoInfo.Caption := Tr('Fundo (Verso): ') + ExtractFileName(FCert.VersoImagemFundo);
      end
      else
      begin
        FCert.ImagemFundo := Dlg.FileName;
        FLblFundoInfo.Caption := Tr('Fundo: ') + ExtractFileName(FCert.ImagemFundo);
      end;
      AtualizarVisual;
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TfrmCertificado.BtnLimparFundoClick(Sender: TObject);
begin
  if FEditandoVerso then
  begin
    FCert.VersoImagemFundo := '';
    FLblFundoInfo.Caption := Tr('Fundo (Verso): Sólido');
  end
  else
  begin
    FCert.ImagemFundo := '';
    FLblFundoInfo.Caption := Tr('Fundo: Tema padrão');
  end;
  AtualizarVisual;
end;

procedure TfrmCertificado.BtnElemPaletteMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and (Sender is TControl) then
    TControl(Sender).BeginDrag(False, 6);
end;

procedure TfrmCertificado.AdicionarElementoPorIndice(Idx, DropX, DropY: Integer; UsarPosicao: Boolean);
var
  E: TCertElemento;
  Larg, Alt, I: Integer;
  EnviarParaFundo: Boolean;
begin
  DimensoesDoc(Larg, Alt);
  EnviarParaFundo := False;
  case Idx of
    0: begin
         E := NovoElementoBase(tecTexto, 'Novo Texto', 'Texto personalizado do certificado',
           Larg div 2 - 300, Alt div 2 - 40, 600, 90);
         E.FonteTam := 28;
       end;
    1: begin
         E := NovoElementoBase(tecTexto, 'Nome Destaque', '[nome]',
           Larg div 2 - 350, Alt div 2 - 60, 700, 110);
         E.FonteNome := 'Segoe Script'; E.FonteTam := 52; E.Italico := True;
       end;
    2: begin
         E := NovoElementoBase(tecTexto, 'Curso / Carga Horária', '[curso] — [carga_horaria]',
           Larg div 2 - 340, Alt div 2 - 40, 680, 75);
         E.FonteTam := 24; E.Negrito := True; E.CorTexto := FCert.CorPrimaria;
       end;
    3: begin
         E := NovoElementoBase(tecTexto, 'Data / Local', 'Emitido em [data]',
           Larg div 2 - 220, Alt - 160, 440, 60);
         E.FonteTam := 20;
       end;
    4: begin
         E := NovoElementoBase(tecLinha, 'Linha / Assinatura', '',
           Larg div 2 - 200, Alt - 220, 400, 20);
         E.EspessuraBorda := 2;
       end;
    5: begin
         E := NovoElementoBase(tecSelo, 'Selo Dourado', '',
           Larg div 2 - 90, Alt - 300, 180, 200);
         E.EstiloExtra := 0;
       end;
    6: begin
         E := NovoElementoBase(tecImagem, 'Logo / Imagem', '',
           140, 120, 220, 160);
       end;
    7: begin
         E := NovoElementoBase(tecCaixa, 'Caixa / Destaque', 'DESTAQUE',
           Larg div 2 - 220, 140, 440, 70);
         E.FundoTransparente := False;
         E.CorFundo := FCert.CorPrimaria;
         E.CorTexto := clWhite;
         E.Negrito := True;
       end;
    8: begin
         E := NovoElementoBase(tecQR, 'QR Code Validação', '[url]',
           Larg - 290, Alt - 290, 200, 200);
       end;
    9: begin
         E := NovoElementoBase(tecMoldura, 'Moldura (Camada)', '',
           70, 70, Larg - 140, Alt - 140);
         E.CorBorda := FCert.CorSecundaria;
         E.CorTexto := FCert.CorPrimaria;
         E.EspessuraBorda := 6;
         E.EstiloExtra := 1;
       end;
    10: begin
          E := NovoElementoBase(tecCantoneira, 'Ornamento de Canto', '',
            40, 40, 220, 220);
          E.CorTexto := FCert.CorPrimaria;
          E.CorBorda := FCert.CorSecundaria;
          E.EstiloExtra := 1;
        end;
    11: begin
          E := NovoElementoBase(tecFaixa, 'Faixa / Ribbon', 'CERTIFICADO OFICIAL',
            Larg div 2 - 280, 90, 560, 72);
          E.CorFundo := FCert.CorPrimaria;
          E.CorTexto := clWhite;
          E.FonteTam := 22;
          E.Negrito := True;
          E.EstiloExtra := 0;
        end;
    12: begin
          E := NovoElementoBase(tecEstrelas, 'Estrelas / Emblema', '',
            Larg div 2 - 140, 70, 280, 95);
          E.CorTexto := FCert.CorSecundaria;
          E.EstiloExtra := 0;
        end;
    13: begin
          E := NovoElementoBase(tecMarcaDagua, 'Marca d''Água (Camada)', 'CERTIFICADO',
            Larg div 2 - 480, Alt div 2 - 120, 960, 240);
          E.FonteTam := 72;
          E.Negrito := True;
          E.CorTexto := $00EAE6DF;
          E.Opacidade := 35;
          EnviarParaFundo := True;
        end;
    14: begin
          E := NovoElementoBase(tecTexto, 'Texto 3D (fx)', 'HONRA AO MÉRITO',
            Larg div 2 - 360, 170, 720, 120);
          E.FonteNome := 'Arial';
          E.FonteTam := 46;
          E.Negrito := True;
          E.CorTexto := FCert.CorSecundaria;
          E.CorBorda := FCert.CorPrimaria;
          E.Efeito3D := True;
          E.EfeitoSombra := True;
          E.SombraDist := 8;
        end;
  else
    begin
      E := NovoElementoBase(tecCaixa, 'Caixa Degradê (fx)', 'DESTAQUE ESPECIAL',
        Larg div 2 - 260, 140, 520, 82);
      E.FundoTransparente := False;
      E.CorFundo := FCert.CorPrimaria;
      E.CorBorda := FCert.CorSecundaria;
      E.CorTexto := clWhite;
      E.Negrito := True;
      E.EfeitoDegrade := True;
      E.EfeitoSombra := True;
      E.EfeitoBrilho := True;
      E.SombraDist := 8;
    end;
  end;

  if UsarPosicao then
  begin
    if E.Tipo = tecMoldura then
    begin
      E.W := Min(E.W, 600);
      E.H := Min(E.H, 420);
    end;
    E.X := EnsureRange(DropX - (E.W div 2), 0, Max(0, Larg - E.W));
    E.Y := EnsureRange(DropY - (E.H div 2), 0, Max(0, Alt - E.H));
  end;

  AdicionarElementoAtivo(E);
  if EnviarParaFundo and (FSelecionadoIdx > 0) then
  begin
    for I := FSelecionadoIdx downto 1 do
      TrocarElementosAtivos(I, I - 1);
    FSelecionadoIdx := 0;
  end;
  SincronizarListaCamadas;
  SincronizarInspetor;
  AtualizarVisual;
end;

procedure TfrmCertificado.BtnAddElementoClick(Sender: TObject);
begin
  AdicionarElementoPorIndice(TComponent(Sender).Tag, -1, -1, False);
end;

procedure TfrmCertificado.BtnAplicarTemaClick(Sender: TObject);
var
  TemaIdx: Integer;
begin
  TemaIdx := TComponent(Sender).Tag;
  if MessageDlg(Tr('Aplicar Tema'),
    Tr('Deseja aplicar este tema na Frente do certificado (recriando os blocos padrão com as tags [nome], [curso], [data])?'),
    mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;

  FEditandoVerso := False;
  FComboFace.ItemIndex := 0;
  AplicarTemaPadrao(TemaIdx, True);
  SincronizarAparenciaFace;
  SincronizarListaCamadas;
  SincronizarInspetor;
  AtualizarVisual;
end;

procedure TfrmCertificado.LstCamadasClick(Sender: TObject);
begin
  if not FAtualizandoUI then
    SelecionarElemento(FLstCamadas.ItemIndex);
end;

procedure TfrmCertificado.BtnCamadaUpClick(Sender: TObject);
begin
  if FSelecionadoIdx <= 0 then Exit;
  TrocarElementosAtivos(FSelecionadoIdx, FSelecionadoIdx - 1);
  Dec(FSelecionadoIdx);
  SincronizarListaCamadas;
  AtualizarVisual;
end;

procedure TfrmCertificado.BtnCamadaDownClick(Sender: TObject);
begin
  if (FSelecionadoIdx < 0) or (FSelecionadoIdx >= QtdElementosAtivos - 1) then Exit;
  TrocarElementosAtivos(FSelecionadoIdx, FSelecionadoIdx + 1);
  Inc(FSelecionadoIdx);
  SincronizarListaCamadas;
  AtualizarVisual;
end;

procedure TfrmCertificado.BtnCamadaVisClick(Sender: TObject);
var
  E: TCertElemento;
begin
  if (FSelecionadoIdx < 0) or (FSelecionadoIdx >= QtdElementosAtivos) then Exit;
  E := ObterElementoAtivo(FSelecionadoIdx);
  E.Visivel := not E.Visivel;
  DefinirElementoAtivo(FSelecionadoIdx, E);
  SincronizarListaCamadas;
  AtualizarVisual;
end;

procedure TfrmCertificado.BtnCamadaLockClick(Sender: TObject);
var
  E: TCertElemento;
begin
  if (FSelecionadoIdx < 0) or (FSelecionadoIdx >= QtdElementosAtivos) then Exit;
  E := ObterElementoAtivo(FSelecionadoIdx);
  E.Bloqueado := not E.Bloqueado;
  DefinirElementoAtivo(FSelecionadoIdx, E);
  SincronizarListaCamadas;
  SincronizarInspetor;
end;

procedure TfrmCertificado.BtnCamadaDupClick(Sender: TObject);
var
  E: TCertElemento;
begin
  if (FSelecionadoIdx < 0) or (FSelecionadoIdx >= QtdElementosAtivos) then Exit;
  E := ObterElementoAtivo(FSelecionadoIdx);
  E.Id := FProximoElemId;
  Inc(FProximoElemId);
  E.Rotulo := E.Rotulo + ' (cópia)';
  Inc(E.X, 30);
  Inc(E.Y, 30);
  AdicionarElementoAtivo(E);
  SincronizarListaCamadas;
  SincronizarInspetor;
  AtualizarVisual;
end;

procedure TfrmCertificado.BtnCamadaDelClick(Sender: TObject);
begin
  if (FSelecionadoIdx < 0) or (FSelecionadoIdx >= QtdElementosAtivos) then Exit;
  RemoverElementoAtivo(FSelecionadoIdx);
  if QtdElementosAtivos = 0 then FSelecionadoIdx := -1
  else if FSelecionadoIdx >= QtdElementosAtivos then FSelecionadoIdx := QtdElementosAtivos - 1;
  SincronizarListaCamadas;
  SincronizarInspetor;
  AtualizarVisual;
end;

procedure TfrmCertificado.ComboCertsChange(Sender: TObject);
begin
  if FAtualizandoUI or (FComboCerts.ItemIndex < 0) then Exit;
  CarregarCertPorId(PtrInt(FComboCerts.Items.Objects[FComboCerts.ItemIndex]));
end;

procedure TfrmCertificado.BtnNovoClick(Sender: TObject);
var
  Nome: string;
  Conn: TZConnection;
  Q: TZQuery;
  NovoId: Int64;
begin
  Nome := Trim(InputBox(Tr('Novo Certificado'), Tr('Nome do certificado:'), Tr('Novo Certificado')));
  if Nome = '' then Exit;
  Conn := Conexao;
  if not Assigned(Conn) then Exit;

  AplicarTemaPadrao(0, True);
  FCert.Nome := Nome;

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text :=
      'INSERT INTO certificados (nome, orientacao, tema, cor_fundo, cor_primaria, cor_secundaria, ' +
      'cor_texto, borda_estilo, borda_espessura, imagem_fundo, url_validacao, verso_habilitado, ' +
      'verso_cor_fundo, verso_borda_estilo, verso_imagem_fundo, verso_elementos_json, elementos_json, dtcad) ' +
      'VALUES (:nome, :ori, :tema, :cf, :cp, :cs, :ct, :be, :besp, :imgf, :urlv, :vh, :vcf, :vbe, :vimg, :vjson, :json, :dt)';
    Q.ParamByName('nome').AsString := FCert.Nome;
    Q.ParamByName('ori').AsString := FCert.Orientacao;
    Q.ParamByName('tema').AsInteger := FCert.Tema;
    Q.ParamByName('cf').AsString := ColorToHex(FCert.CorFundo);
    Q.ParamByName('cp').AsString := ColorToHex(FCert.CorPrimaria);
    Q.ParamByName('cs').AsString := ColorToHex(FCert.CorSecundaria);
    Q.ParamByName('ct').AsString := ColorToHex(FCert.CorTexto);
    Q.ParamByName('be').AsInteger := FCert.BordaEstilo;
    Q.ParamByName('besp').AsInteger := FCert.BordaEspessura;
    Q.ParamByName('imgf').AsString := FCert.ImagemFundo;
    Q.ParamByName('urlv').AsString := FCert.UrlValidacao;
    Q.ParamByName('vh').AsInteger := 1;
    Q.ParamByName('vcf').AsString := ColorToHex(FCert.VersoCorFundo);
    Q.ParamByName('vbe').AsInteger := FCert.VersoBordaEstilo;
    Q.ParamByName('vimg').AsString := FCert.VersoImagemFundo;
    Q.ParamByName('vjson').AsString := SerializarArrayJSON(FCert.VersoElementos);
    Q.ParamByName('json').AsString := SerializarArrayJSON(FCert.Elementos);
    Q.ParamByName('dt').AsString := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now);
    Q.ExecSQL;

    Q.SQL.Text := 'SELECT last_insert_rowid() AS id';
    Q.Open;
    NovoId := Q.FieldByName('id').AsLargeInt;
  finally
    Q.Free;
  end;
  CarregarListaCerts(NovoId);
end;

procedure TfrmCertificado.BtnSalvarClick(Sender: TObject);
begin
  SalvarCertAtual;
  ShowMessage(Tr('Modelo (Frente e Verso) salvo com sucesso.'));
end;

procedure TfrmCertificado.BtnRenomearClick(Sender: TObject);
var
  NovoNome: string;
begin
  if FCert.Id <= 0 then Exit;
  NovoNome := Trim(InputBox(Tr('Renomear Certificado'), Tr('Novo nome:'), FCert.Nome));
  if (NovoNome = '') or (NovoNome = FCert.Nome) then Exit;
  FCert.Nome := NovoNome;
  SalvarCertAtual;
  CarregarListaCerts(FCert.Id);
end;

procedure TfrmCertificado.BtnDuplicarClick(Sender: TObject);
var
  NovoNome: string;
  Conn: TZConnection;
  Q: TZQuery;
  NovoId: Int64;
begin
  if FCert.Id <= 0 then Exit;
  NovoNome := Trim(InputBox(Tr('Duplicar Certificado'), Tr('Nome da cópia:'), FCert.Nome + ' (Cópia)'));
  if NovoNome = '' then Exit;
  Conn := Conexao;
  if not Assigned(Conn) then Exit;

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text :=
      'INSERT INTO certificados (nome, orientacao, tema, cor_fundo, cor_primaria, cor_secundaria, ' +
      'cor_texto, borda_estilo, borda_espessura, imagem_fundo, url_validacao, verso_habilitado, ' +
      'verso_cor_fundo, verso_borda_estilo, verso_imagem_fundo, verso_elementos_json, elementos_json, dtcad) ' +
      'VALUES (:nome, :ori, :tema, :cf, :cp, :cs, :ct, :be, :besp, :imgf, :urlv, :vh, :vcf, :vbe, :vimg, :vjson, :json, :dt)';
    Q.ParamByName('nome').AsString := NovoNome;
    Q.ParamByName('ori').AsString := FCert.Orientacao;
    Q.ParamByName('tema').AsInteger := FCert.Tema;
    Q.ParamByName('cf').AsString := ColorToHex(FCert.CorFundo);
    Q.ParamByName('cp').AsString := ColorToHex(FCert.CorPrimaria);
    Q.ParamByName('cs').AsString := ColorToHex(FCert.CorSecundaria);
    Q.ParamByName('ct').AsString := ColorToHex(FCert.CorTexto);
    Q.ParamByName('be').AsInteger := FCert.BordaEstilo;
    Q.ParamByName('besp').AsInteger := FCert.BordaEspessura;
    Q.ParamByName('imgf').AsString := FCert.ImagemFundo;
    Q.ParamByName('urlv').AsString := FCert.UrlValidacao;
    Q.ParamByName('vh').AsInteger := IfThen(FCert.VersoHabilitado, 1, 0);
    Q.ParamByName('vcf').AsString := ColorToHex(FCert.VersoCorFundo);
    Q.ParamByName('vbe').AsInteger := FCert.VersoBordaEstilo;
    Q.ParamByName('vimg').AsString := FCert.VersoImagemFundo;
    Q.ParamByName('vjson').AsString := SerializarArrayJSON(FCert.VersoElementos);
    Q.ParamByName('json').AsString := SerializarArrayJSON(FCert.Elementos);
    Q.ParamByName('dt').AsString := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now);
    Q.ExecSQL;

    Q.SQL.Text := 'SELECT last_insert_rowid() AS id';
    Q.Open;
    NovoId := Q.FieldByName('id').AsLargeInt;
  finally
    Q.Free;
  end;
  CarregarListaCerts(NovoId);
end;

procedure TfrmCertificado.BtnExcluirClick(Sender: TObject);
var
  Conn: TZConnection;
  Q: TZQuery;
begin
  if (FCert.Id <= 0) or (FComboCerts.Items.Count <= 1) then
  begin
    ShowMessage(Tr('Mantenha pelo menos um certificado cadastrado.'));
    Exit;
  end;
  if MessageDlg(Tr('Excluir Certificado'),
    Format(Tr('Deseja excluir "%s"?'), [FCert.Nome]), mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;

  Conn := Conexao;
  if not Assigned(Conn) then Exit;
  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := 'DELETE FROM certificados_lote WHERE certificado_id = :id';
    Q.ParamByName('id').AsLargeInt := FCert.Id;
    Q.ExecSQL;

    Q.SQL.Text := 'DELETE FROM certificados WHERE id = :id';
    Q.ParamByName('id').AsLargeInt := FCert.Id;
    Q.ExecSQL;
  finally
    Q.Free;
  end;
  CarregarListaCerts;
end;

procedure TfrmCertificado.ComboOrientacaoChange(Sender: TObject);
begin
  if FAtualizandoUI then Exit;
  if FComboOrientacao.ItemIndex = 1 then FCert.Orientacao := 'V' else FCert.Orientacao := 'H';
  AjustarZoomCanvas;
  AtualizarVisual;
end;

procedure TfrmCertificado.ComboFaceChange(Sender: TObject);
begin
  if FAtualizandoUI then Exit;
  FEditandoVerso := FComboFace.ItemIndex = 1;
  if FEditandoVerso then CriarVersoPadraoSeVazio;
  if QtdElementosAtivos > 0 then FSelecionadoIdx := 0 else FSelecionadoIdx := -1;
  SincronizarAparenciaFace;
  SincronizarListaCamadas;
  SincronizarInspetor;
  AtualizarVisual;
end;

procedure TfrmCertificado.ComboZoomChange(Sender: TObject);
begin
  AjustarZoomCanvas;
end;

procedure TfrmCertificado.BtnPreviaA4Click(Sender: TObject);
var
  Paginas: TFPList;
begin
  Paginas := TFPList.Create;
  try
    Paginas.Add(RenderizarBitmap(FEditandoVerso));
    ImprimirPaginasFortes(Self, Paginas, FCert.Nome, True, OrientacaoPaisagem);
  finally
    LiberarPaginasBitmap(Paginas);
  end;
end;

procedure TfrmCertificado.BtnImprimirA4Click(Sender: TObject);
var
  Paginas: TFPList;
begin
  Paginas := TFPList.Create;
  try
    Paginas.Add(RenderizarBitmap(FEditandoVerso));
    ImprimirPaginasFortes(Self, Paginas, FCert.Nome, False, OrientacaoPaisagem);
  finally
    LiberarPaginasBitmap(Paginas);
  end;
end;

procedure TfrmCertificado.BtnExportarPNGClick(Sender: TObject);
var
  Dlg: TSavePictureDialog;
  Bmp: TBitmap;
  Png: TPortableNetworkGraphic;
begin
  Dlg := TSavePictureDialog.Create(Self);
  try
    Dlg.Title := Tr('Exportar Certificado como PNG');
    Dlg.DefaultExt := 'png';
    Dlg.Filter := 'PNG (*.png)|*.png';
    Dlg.FileName := FCert.Nome + IfThen(FEditandoVerso, '_verso', '_frente') + '.png';
    if not Dlg.Execute then Exit;

    Bmp := RenderizarBitmap(FEditandoVerso);
    Png := TPortableNetworkGraphic.Create;
    try
      Png.Assign(Bmp);
      Png.SaveToFile(Dlg.FileName);
      ShowMessage(Tr('Imagem exportada com sucesso!'));
    finally
      Png.Free;
      Bmp.Free;
    end;
  finally
    Dlg.Free;
  end;
end;

{ =================== ETAPA 2: DADOS EM LOTE & SHA-256 =================== }

function TfrmCertificado.CalcularHashRegistro(const Item: TCertLoteItem): string;
var
  Base: string;
begin
  Base := Format('%d|%s|%s|%s|%s|%s', [
    FCert.Id, Trim(Item.Nome), Trim(Item.Documento),
    Trim(Item.Curso), Trim(Item.CargaHoraria), Trim(Item.DataConclusao)
  ]);
  Result := SHA256Hex(UTF8Encode(Base));
end;

function TfrmCertificado.MontarUrlValidacao(const TemplateUrl, HashStr: string): string;
var
  Tpl: string;
begin
  Tpl := Trim(TemplateUrl);
  if Tpl = '' then Tpl := 'https://meusite.com.br?certificado=[link]';
  if (Pos('[link]', LowerCase(Tpl)) > 0) or (Pos('[hash]', LowerCase(Tpl)) > 0) then
  begin
    Result := StringReplace(Tpl, '[link]', HashStr, [rfReplaceAll, rfIgnoreCase]);
    Result := StringReplace(Result, '[hash]', HashStr, [rfReplaceAll, rfIgnoreCase]);
  end
  else
    Result := Tpl + HashStr;
end;

procedure TfrmCertificado.CarregarLote;
var
  Conn: TZConnection;
  Q: TZQuery;
  N: Integer;
  Item: TCertLoteItem;
begin
  SetLength(FLote, 0);
  Conn := Conexao;
  if (not Assigned(Conn)) or (FCert.Id <= 0) then Exit;

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := 'SELECT * FROM certificados_lote WHERE certificado_id = :cid ORDER BY id';
    Q.ParamByName('cid').AsLargeInt := FCert.Id;
    Q.Open;
    while not Q.EOF do
    begin
      Item.Id := Q.FieldByName('id').AsLargeInt;
      Item.CertificadoId := Q.FieldByName('certificado_id').AsLargeInt;
      Item.Marcado := Q.FieldByName('marcado').AsInteger <> 0;
      Item.Nome := Q.FieldByName('nome').AsString;
      Item.Documento := Q.FieldByName('documento').AsString;
      Item.Curso := Q.FieldByName('curso').AsString;
      Item.CargaHoraria := Q.FieldByName('carga_horaria').AsString;
      Item.DataConclusao := Q.FieldByName('data_conclusao').AsString;
      Item.HashSha256 := Q.FieldByName('hash_sha256').AsString;
      Item.UrlValidacao := Q.FieldByName('url_validacao').AsString;
      Item.DtCad := Q.FieldByName('dtcad').AsString;
      N := Length(FLote);
      SetLength(FLote, N + 1);
      FLote[N] := Item;
      Q.Next;
    end;
  finally
    Q.Free;
  end;

  PopularGridLote;
  if Length(FLote) > 0 then
    PreencherFormLote(FLote[0])
  else
    LimparFormLote;
  AtualizarResumoEtapa3;
end;

procedure TfrmCertificado.PopularGridLote;
var
  I, Marcados: Integer;
begin
  FGridLote.RowCount := Max(2, Length(FLote) + 1);
  if Length(FLote) = 0 then
  begin
    for I := 0 to 7 do FGridLote.Cells[I, 1] := '';
    FLblLoteResumo.Caption := Tr('0 registros');
    Exit;
  end;

  Marcados := 0;
  for I := 0 to High(FLote) do
  begin
    if FLote[I].Marcado then Inc(Marcados);
    FGridLote.Cells[0, I + 1] := IfThen(FLote[I].Marcado, '[X]', '[ ]');
    FGridLote.Cells[1, I + 1] := IntToStr(FLote[I].Id);
    FGridLote.Cells[2, I + 1] := FLote[I].Nome;
    FGridLote.Cells[3, I + 1] := FLote[I].Documento;
    FGridLote.Cells[4, I + 1] := FLote[I].Curso;
    FGridLote.Cells[5, I + 1] := FLote[I].CargaHoraria;
    FGridLote.Cells[6, I + 1] := FLote[I].DataConclusao;
    if FLote[I].HashSha256 <> '' then
      FGridLote.Cells[7, I + 1] := Copy(FLote[I].HashSha256, 1, 20) + '...'
    else
      FGridLote.Cells[7, I + 1] := '';
  end;
  FLblLoteResumo.Caption := Format(Tr('%d registro(s) · %d marcado(s)'), [Length(FLote), Marcados]);
end;

procedure TfrmCertificado.PreencherFormLote(const Item: TCertLoteItem);
begin
  FLoteSelId := Item.Id;
  FEdtLoteNome.Text := Item.Nome;
  FEdtLoteDoc.Text := Item.Documento;
  FEdtLoteCurso.Text := Item.Curso;
  FEdtLoteCarga.Text := Item.CargaHoraria;
  FEdtLoteData.Text := Item.DataConclusao;
  FEdtLoteHash.Text := Item.HashSha256;
  FEdtLoteUrl.Text := Item.UrlValidacao;
end;

procedure TfrmCertificado.LimparFormLote;
begin
  FLoteSelId := 0;
  FEdtLoteNome.Text := '';
  FEdtLoteDoc.Text := '';
  FEdtLoteCurso.Text := FCert.Nome;
  FEdtLoteCarga.Text := '40 horas';
  FEdtLoteData.Text := FormatDateTime('dd/mm/yyyy', Date);
  FEdtLoteHash.Text := '';
  FEdtLoteUrl.Text := '';
end;

procedure TfrmCertificado.GridLoteSelectCell(Sender: TObject; aCol, aRow: Integer;
  var CanSelect: Boolean);
var
  Idx: Integer;
begin
  Idx := aRow - 1;
  if (Idx >= 0) and (Idx <= High(FLote)) then
    PreencherFormLote(FLote[Idx]);
end;

procedure TfrmCertificado.GridLoteMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  ACol, ARow, Idx: Integer;
  Conn: TZConnection;
  Q: TZQuery;
begin
  FGridLote.MouseToCell(X, Y, ACol, ARow);
  Idx := ARow - 1;
  if (ACol = 0) and (Idx >= 0) and (Idx <= High(FLote)) then
  begin
    FLote[Idx].Marcado := not FLote[Idx].Marcado;
    Conn := Conexao;
    if Assigned(Conn) then
    begin
      Q := TZQuery.Create(nil);
      try
        Q.Connection := Conn;
        Q.SQL.Text := 'UPDATE certificados_lote SET marcado = :m WHERE id = :id';
        Q.ParamByName('m').AsInteger := IfThen(FLote[Idx].Marcado, 1, 0);
        Q.ParamByName('id').AsLargeInt := FLote[Idx].Id;
        Q.ExecSQL;
      finally
        Q.Free;
      end;
    end;
    PopularGridLote;
    AtualizarResumoEtapa3;
  end;
end;

procedure TfrmCertificado.BtnLoteNovoClick(Sender: TObject);
begin
  LimparFormLote;
  if FEdtLoteNome.CanFocus then FEdtLoteNome.SetFocus;
end;

procedure TfrmCertificado.BtnLoteSalvarClick(Sender: TObject);
var
  Conn: TZConnection;
  Q: TZQuery;
  Item: TCertLoteItem;
begin
  if Trim(FEdtLoteNome.Text) = '' then
  begin
    ShowMessage(Tr('Informe o nome do participante.'));
    Exit;
  end;
  Conn := Conexao;
  if not Assigned(Conn) then Exit;

  Item.Id := FLoteSelId;
  Item.CertificadoId := FCert.Id;
  Item.Marcado := True;
  Item.Nome := Trim(FEdtLoteNome.Text);
  Item.Documento := Trim(FEdtLoteDoc.Text);
  Item.Curso := Trim(FEdtLoteCurso.Text);
  Item.CargaHoraria := Trim(FEdtLoteCarga.Text);
  Item.DataConclusao := Trim(FEdtLoteData.Text);
  Item.HashSha256 := CalcularHashRegistro(Item);
  Item.UrlValidacao := MontarUrlValidacao(FEdtUrlBase.Text, Item.HashSha256);

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    if FLoteSelId > 0 then
    begin
      Q.SQL.Text :=
        'UPDATE certificados_lote SET nome = :n, documento = :d, curso = :c, ' +
        'carga_horaria = :ch, data_conclusao = :dt, hash_sha256 = :h, url_validacao = :u ' +
        'WHERE id = :id';
      Q.ParamByName('id').AsLargeInt := FLoteSelId;
    end
    else
    begin
      Q.SQL.Text :=
        'INSERT INTO certificados_lote (certificado_id, marcado, nome, documento, curso, ' +
        'carga_horaria, data_conclusao, hash_sha256, url_validacao, dtcad) ' +
        'VALUES (:cid, 1, :n, :d, :c, :ch, :dt, :h, :u, :dc)';
      Q.ParamByName('cid').AsLargeInt := FCert.Id;
      Q.ParamByName('dc').AsString := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now);
    end;
    Q.ParamByName('n').AsString := Item.Nome;
    Q.ParamByName('d').AsString := Item.Documento;
    Q.ParamByName('c').AsString := Item.Curso;
    Q.ParamByName('ch').AsString := Item.CargaHoraria;
    Q.ParamByName('dt').AsString := Item.DataConclusao;
    Q.ParamByName('h').AsString := Item.HashSha256;
    Q.ParamByName('u').AsString := Item.UrlValidacao;
    Q.ExecSQL;
  finally
    Q.Free;
  end;

  CarregarLote;
end;

procedure TfrmCertificado.BtnLoteExcluirClick(Sender: TObject);
var
  Conn: TZConnection;
  Q: TZQuery;
begin
  if FLoteSelId <= 0 then Exit;
  Conn := Conexao;
  if not Assigned(Conn) then Exit;

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := 'DELETE FROM certificados_lote WHERE id = :id';
    Q.ParamByName('id').AsLargeInt := FLoteSelId;
    Q.ExecSQL;
  finally
    Q.Free;
  end;
  CarregarLote;
end;

procedure TfrmCertificado.BtnLoteAdicionarRapidoClick(Sender: TObject);
var
  I, Adic: Integer;
  Linha: string;
  Conn: TZConnection;
  Q: TZQuery;
  Item: TCertLoteItem;
begin
  Conn := Conexao;
  if (not Assigned(Conn)) or (FCert.Id <= 0) then Exit;

  Adic := 0;
  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    for I := 0 to FMemoLoteRapido.Lines.Count - 1 do
    begin
      Linha := Trim(FMemoLoteRapido.Lines[I]);
      if Linha = '' then Continue;

      Item.CertificadoId := FCert.Id;
      Item.Nome := Linha;
      Item.Documento := Trim(FEdtLoteDoc.Text);
      Item.Curso := IfThen(Trim(FEdtLoteCurso.Text) <> '', Trim(FEdtLoteCurso.Text), FCert.Nome);
      Item.CargaHoraria := IfThen(Trim(FEdtLoteCarga.Text) <> '', Trim(FEdtLoteCarga.Text), '40 horas');
      Item.DataConclusao := IfThen(Trim(FEdtLoteData.Text) <> '', Trim(FEdtLoteData.Text), FormatDateTime('dd/mm/yyyy', Date));
      Item.HashSha256 := CalcularHashRegistro(Item);
      Item.UrlValidacao := MontarUrlValidacao(FEdtUrlBase.Text, Item.HashSha256);

      Q.SQL.Text :=
        'INSERT INTO certificados_lote (certificado_id, marcado, nome, documento, curso, ' +
        'carga_horaria, data_conclusao, hash_sha256, url_validacao, dtcad) ' +
        'VALUES (:cid, 1, :n, :d, :c, :ch, :dt, :h, :u, :dc)';
      Q.ParamByName('cid').AsLargeInt := FCert.Id;
      Q.ParamByName('n').AsString := Item.Nome;
      Q.ParamByName('d').AsString := Item.Documento;
      Q.ParamByName('c').AsString := Item.Curso;
      Q.ParamByName('ch').AsString := Item.CargaHoraria;
      Q.ParamByName('dt').AsString := Item.DataConclusao;
      Q.ParamByName('h').AsString := Item.HashSha256;
      Q.ParamByName('u').AsString := Item.UrlValidacao;
      Q.ParamByName('dc').AsString := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now);
      Q.ExecSQL;
      Inc(Adic);
    end;
  finally
    Q.Free;
  end;

  FMemoLoteRapido.Clear;
  CarregarLote;
  if Adic > 0 then
    ShowMessage(Format(Tr('%d registro(s) adicionados com hash SHA-256 gerado.'), [Adic]));
end;

procedure TfrmCertificado.BtnLoteImportarCSVClick(Sender: TObject);
var
  Dlg: TOpenDialog;
  SL, Partes: TStringList;
  I, Adic: Integer;
  Linha: string;
  Delim: Char;
  Conn: TZConnection;
  Q: TZQuery;
  Item: TCertLoteItem;
begin
  Dlg := TOpenDialog.Create(Self);
  try
    Dlg.Title := Tr('Importar lista de certificados (CSV ou TXT)');
    Dlg.Filter := 'CSV / TXT (*.csv;*.txt)|*.csv;*.txt|Todos (*.*)|*.*';
    if not Dlg.Execute then Exit;

    Conn := Conexao;
    if not Assigned(Conn) then Exit;

    SL := TStringList.Create;
    Partes := TStringList.Create;
    Q := TZQuery.Create(nil);
    try
      SL.LoadFromFile(Dlg.FileName);
      Q.Connection := Conn;
      Adic := 0;
      for I := 0 to SL.Count - 1 do
      begin
        Linha := Trim(SL[I]);
        if (I = 0) and (Copy(Linha, 1, 3) = #$EF#$BB#$BF) then
          Delete(Linha, 1, 3);
        Linha := Trim(Linha);
        if Linha = '' then Continue;
        if (I = 0) and (Pos('nome', LowerCase(Linha)) = 1) then Continue;

        if Pos(';', Linha) > 0 then Delim := ';' else Delim := ',';
        Partes.Clear;
        Partes.Delimiter := Delim;
        Partes.StrictDelimiter := True;
        Partes.DelimitedText := Linha;

        if Partes.Count = 0 then Continue;
        Item.Nome := Trim(Partes[0]);
        if Item.Nome = '' then Continue;
        if Partes.Count > 1 then Item.Documento := Trim(Partes[1]) else Item.Documento := '';
        if Partes.Count > 2 then Item.Curso := Trim(Partes[2]) else Item.Curso := FCert.Nome;
        if Partes.Count > 3 then Item.CargaHoraria := Trim(Partes[3]) else Item.CargaHoraria := '40 horas';
        if Partes.Count > 4 then Item.DataConclusao := Trim(Partes[4]) else Item.DataConclusao := FormatDateTime('dd/mm/yyyy', Date);

        Item.HashSha256 := CalcularHashRegistro(Item);
        Item.UrlValidacao := MontarUrlValidacao(FEdtUrlBase.Text, Item.HashSha256);

        Q.SQL.Text :=
          'INSERT INTO certificados_lote (certificado_id, marcado, nome, documento, curso, ' +
          'carga_horaria, data_conclusao, hash_sha256, url_validacao, dtcad) ' +
          'VALUES (:cid, 1, :n, :d, :c, :ch, :dt, :h, :u, :dc)';
        Q.ParamByName('cid').AsLargeInt := FCert.Id;
        Q.ParamByName('n').AsString := Item.Nome;
        Q.ParamByName('d').AsString := Item.Documento;
        Q.ParamByName('c').AsString := Item.Curso;
        Q.ParamByName('ch').AsString := Item.CargaHoraria;
        Q.ParamByName('dt').AsString := Item.DataConclusao;
        Q.ParamByName('h').AsString := Item.HashSha256;
        Q.ParamByName('u').AsString := Item.UrlValidacao;
        Q.ParamByName('dc').AsString := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now);
        Q.ExecSQL;
        Inc(Adic);
      end;
      CarregarLote;
      ShowMessage(Format(Tr('%d registro(s) importado(s) com sucesso.'), [Adic]));
    finally
      Q.Free;
      Partes.Free;
      SL.Free;
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TfrmCertificado.BtnLoteBaixarModeloCSVClick(Sender: TObject);
var
  Dlg: TSaveDialog;
  SL: TStringList;
begin
  Dlg := TSaveDialog.Create(Self);
  try
    Dlg.Title := Tr('Salvar modelo de planilha CSV');
    Dlg.DefaultExt := 'csv';
    Dlg.Filter := 'CSV (*.csv)|*.csv';
    Dlg.FileName := 'modelo_certificados_lote.csv';
    if not Dlg.Execute then Exit;

    SL := TStringList.Create;
    try
      SL.Add('nome;documento;curso;carga_horaria;data_conclusao');
      SL.Add('Maria da Silva;123.456.789-00;' + FCert.Nome + ';40 horas;' + FormatDateTime('dd/mm/yyyy', Date));
      SL.Add('João Pereira;987.654.321-11;' + FCert.Nome + ';40 horas;' + FormatDateTime('dd/mm/yyyy', Date));
      SL.SaveToFile(Dlg.FileName);
      ShowMessage(Format(Tr('Modelo CSV salvo em:%s%s'), [LineEnding, Dlg.FileName]));
    finally
      SL.Free;
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TfrmCertificado.BtnLoteExportarCSVClick(Sender: TObject);
var
  Dlg: TSaveDialog;
  SL: TStringList;
  I: Integer;
begin
  if Length(FLote) = 0 then Exit;
  Dlg := TSaveDialog.Create(Self);
  try
    Dlg.DefaultExt := 'csv';
    Dlg.Filter := 'CSV (*.csv)|*.csv';
    Dlg.FileName := FCert.Nome + '_lote.csv';
    if not Dlg.Execute then Exit;

    SL := TStringList.Create;
    try
      SL.Add('nome;documento;curso;carga_horaria;data_conclusao;hash_sha256;url_validacao');
      for I := 0 to High(FLote) do
        SL.Add(Format('%s;%s;%s;%s;%s;%s;%s', [
          FLote[I].Nome, FLote[I].Documento, FLote[I].Curso,
          FLote[I].CargaHoraria, FLote[I].DataConclusao,
          FLote[I].HashSha256, FLote[I].UrlValidacao
        ]));
      SL.SaveToFile(Dlg.FileName);
      ShowMessage(Tr('CSV exportado com sucesso!'));
    finally
      SL.Free;
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TfrmCertificado.BtnLoteMarcarTodosClick(Sender: TObject);
var
  Conn: TZConnection;
  Q: TZQuery;
begin
  Conn := Conexao;
  if not Assigned(Conn) then Exit;
  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := 'UPDATE certificados_lote SET marcado = 1 WHERE certificado_id = :cid';
    Q.ParamByName('cid').AsLargeInt := FCert.Id;
    Q.ExecSQL;
  finally
    Q.Free;
  end;
  CarregarLote;
end;

procedure TfrmCertificado.BtnLoteDesmarcarTodosClick(Sender: TObject);
var
  Conn: TZConnection;
  Q: TZQuery;
begin
  Conn := Conexao;
  if not Assigned(Conn) then Exit;
  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := 'UPDATE certificados_lote SET marcado = 0 WHERE certificado_id = :cid';
    Q.ParamByName('cid').AsLargeInt := FCert.Id;
    Q.ExecSQL;
  finally
    Q.Free;
  end;
  CarregarLote;
end;

procedure TfrmCertificado.BtnLoteLimparClick(Sender: TObject);
var
  Conn: TZConnection;
  Q: TZQuery;
begin
  if MessageDlg(Tr('Limpar Lote'), Tr('Deseja remover todos os registros deste lote?'),
    mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
  Conn := Conexao;
  if not Assigned(Conn) then Exit;
  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := 'DELETE FROM certificados_lote WHERE certificado_id = :cid';
    Q.ParamByName('cid').AsLargeInt := FCert.Id;
    Q.ExecSQL;
  finally
    Q.Free;
  end;
  CarregarLote;
end;

procedure TfrmCertificado.AtualizarHashesLote;
var
  Conn: TZConnection;
  Q: TZQuery;
  I: Integer;
begin
  Conn := Conexao;
  if not Assigned(Conn) then Exit;
  FCert.UrlValidacao := Trim(FEdtUrlBase.Text);
  SalvarCertAtual;

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    for I := 0 to High(FLote) do
    begin
      FLote[I].HashSha256 := CalcularHashRegistro(FLote[I]);
      FLote[I].UrlValidacao := MontarUrlValidacao(FEdtUrlBase.Text, FLote[I].HashSha256);
      Q.SQL.Text := 'UPDATE certificados_lote SET hash_sha256 = :h, url_validacao = :u WHERE id = :id';
      Q.ParamByName('h').AsString := FLote[I].HashSha256;
      Q.ParamByName('u').AsString := FLote[I].UrlValidacao;
      Q.ParamByName('id').AsLargeInt := FLote[I].Id;
      Q.ExecSQL;
    end;
  finally
    Q.Free;
  end;
  PopularGridLote;
  if Length(FLote) > 0 then PreencherFormLote(FLote[0]);
  AtualizarResumoEtapa3;
end;

procedure TfrmCertificado.BtnLoteGerarHashesClick(Sender: TObject);
begin
  AtualizarHashesLote;
  ShowMessage(Format(Tr('Hashes SHA-256 e links de validação atualizados para %d registro(s).'), [Length(FLote)]));
end;

{ =================== ETAPA 3: IMPRESSÃO EM LOTE & VALIDAÇÃO =================== }

procedure TfrmCertificado.PaginasChange(Sender: TObject);
begin
  if FPaginas.ActivePage = FTabEtapa2 then
    CarregarLote
  else if FPaginas.ActivePage = FTabEtapa3 then
    AtualizarResumoEtapa3;
end;

procedure TfrmCertificado.BtnIrEtapaClick(Sender: TObject);
var
  Idx: Integer;
begin
  Idx := TComponent(Sender).Tag;
  if (Idx >= 0) and (Idx < FPaginas.PageCount) then
  begin
    FPaginas.ActivePageIndex := Idx;
    PaginasChange(nil);
  end;
end;

procedure TfrmCertificado.AtualizarResumoEtapa3;
var
  I, Marcados: Integer;
begin
  Marcados := 0;
  for I := 0 to High(FLote) do
    if FLote[I].Marcado then Inc(Marcados);

  FLblEtapa3Resumo.Caption := Format(
    Tr('Modelo ativo: %s  |  Total no lote: %d  |  Marcados: %d') + LineEnding +
    Tr('Site de validação: %s'),
    [FCert.Nome, Length(FLote), Marcados, FEdtUrlBase.Text]);
end;

function TfrmCertificado.ObterItensParaImpressao: specialize TArray<TCertLoteItem>;
var
  I, N: Integer;
begin
  SetLength(Result, 0);
  for I := 0 to High(FLote) do
  begin
    if FChkApenasMarcados.Checked and (not FLote[I].Marcado) then
      Continue;
    N := Length(Result);
    SetLength(Result, N + 1);
    Result[N] := FLote[I];
  end;
end;

procedure TfrmCertificado.BtnGerarValidacaoClick(Sender: TObject);
var
  Dlg: TSelectDirectoryDialog;
  Pasta: string;
  Lista: specialize TArray<TCertLoteItem>;
  I: Integer;
  SLJson, SLCsv, SLHtml: TStringList;
begin
  AtualizarHashesLote;
  Lista := ObterItensParaImpressao;
  if Length(Lista) = 0 then
  begin
    ShowMessage(Tr('Nenhum registro selecionado na Etapa 2.'));
    Exit;
  end;

  Dlg := TSelectDirectoryDialog.Create(Self);
  try
    Dlg.Title := Tr('Escolha a pasta para salvar os arquivos de validação SHA-256');
    if not Dlg.Execute then Exit;
    Pasta := IncludeTrailingPathDelimiter(Dlg.FileName);
  finally
    Dlg.Free;
  end;

  SLJson := TStringList.Create;
  SLCsv := TStringList.Create;
  SLHtml := TStringList.Create;
  try
    SLCsv.Add('nome;documento;curso;carga_horaria;data_conclusao;hash_sha256;url_validacao');
    for I := 0 to High(Lista) do
    begin
      SLJson.Clear;
      SLJson.Add('{');
      SLJson.Add('  "certificado": "' + JsonEscape(FCert.Nome) + '",');
      SLJson.Add('  "nome": "' + JsonEscape(Lista[I].Nome) + '",');
      SLJson.Add('  "documento": "' + JsonEscape(Lista[I].Documento) + '",');
      SLJson.Add('  "curso": "' + JsonEscape(Lista[I].Curso) + '",');
      SLJson.Add('  "carga_horaria": "' + JsonEscape(Lista[I].CargaHoraria) + '",');
      SLJson.Add('  "data_conclusao": "' + JsonEscape(Lista[I].DataConclusao) + '",');
      SLJson.Add('  "hash_sha256": "' + Lista[I].HashSha256 + '",');
      SLJson.Add('  "url_validacao": "' + JsonEscape(Lista[I].UrlValidacao) + '",');
      SLJson.Add('  "valido": true');
      SLJson.Add('}');
      SLJson.SaveToFile(Pasta + Lista[I].HashSha256 + '.json');

      SLCsv.Add(Format('%s;%s;%s;%s;%s;%s;%s', [
        Lista[I].Nome, Lista[I].Documento, Lista[I].Curso,
        Lista[I].CargaHoraria, Lista[I].DataConclusao,
        Lista[I].HashSha256, Lista[I].UrlValidacao
      ]));
    end;
    SLCsv.SaveToFile(Pasta + 'validacao_lote.csv');

    SLHtml.Add('<!DOCTYPE html><html lang="pt-BR"><head><meta charset="utf-8">');
    SLHtml.Add('<title>Validação de Certificados</title>');
    SLHtml.Add('<style>body{font-family:Segoe UI,Arial,sans-serif;max-width:720px;margin:40px auto;padding:20px;background:#f5f6f8;}' +
      '.card{background:#fff;border-radius:8px;padding:24px;box-shadow:0 2px 10px rgba(0,0,0,.08);}' +
      '.ok{color:#15652c;font-weight:bold;} .err{color:#b00020;font-weight:bold;}</style></head><body>');
    SLHtml.Add('<div class="card"><h2>Validação de Certificado (SHA-256)</h2><div id="res">Carregando...</div></div>');
    SLHtml.Add('<script>');
    SLHtml.Add('const p = new URLSearchParams(location.search); const h = (p.get("certificado") || "").trim();');
    SLHtml.Add('const el = document.getElementById("res");');
    SLHtml.Add('if(!h){ el.innerHTML = "<p>Informe o parâmetro ?certificado=HASH na URL.</p>"; } else {');
    SLHtml.Add('  fetch(h + ".json").then(r => { if(!r.ok) throw new Error(); return r.json(); })');
    SLHtml.Add('  .then(d => { el.innerHTML = `<p class="ok">CERTIFICADO AUTÊNTICO</p><p><b>Nome:</b> ${d.nome}</p><p><b>Documento:</b> ${d.documento}</p><p><b>Curso:</b> ${d.curso}</p><p><b>Carga Horária:</b> ${d.carga_horaria}</p><p><b>Conclusão:</b> ${d.data_conclusao}</p><p><b>Hash SHA-256:</b> <code>${d.hash_sha256}</code></p>`; })');
    SLHtml.Add('  .catch(() => { el.innerHTML = "<p class=\"err\">Certificado não encontrado.</p>"; });');
    SLHtml.Add('}');
    SLHtml.Add('</script></body></html>');
    SLHtml.SaveToFile(Pasta + 'index.html');

    ShowMessage(Format(Tr('%d arquivo(s) .json, validacao_lote.csv e index.html gerados em:%s%s'),
      [Length(Lista), LineEnding, Pasta]));
  finally
    SLHtml.Free;
    SLCsv.Free;
    SLJson.Free;
  end;
end;

procedure TfrmCertificado.BtnPreviaLoteClick(Sender: TObject);
var
  Lista: specialize TArray<TCertLoteItem>;
  Paginas: TFPList;
  I, Modo: Integer;
begin
  AtualizarHashesLote;
  Lista := ObterItensParaImpressao;
  if Length(Lista) = 0 then
  begin
    ShowMessage(Tr('Nenhum registro selecionado na Etapa 2.'));
    Exit;
  end;

  Modo := FComboModoFrenteVerso.ItemIndex;
  Paginas := TFPList.Create;
  try
    if Modo = 0 then
    begin
      for I := 0 to High(Lista) do
      begin
        Paginas.Add(RenderizarBitmapParaItem(False, Lista[I], True));
        Paginas.Add(RenderizarBitmapParaItem(True, Lista[I], True));
      end;
    end
    else if Modo = 1 then
    begin
      for I := 0 to High(Lista) do
        Paginas.Add(RenderizarBitmapParaItem(False, Lista[I], True));
      for I := 0 to High(Lista) do
        Paginas.Add(RenderizarBitmapParaItem(True, Lista[I], True));
    end
    else if Modo = 2 then
    begin
      for I := 0 to High(Lista) do
        Paginas.Add(RenderizarBitmapParaItem(False, Lista[I], True));
    end
    else
    begin
      for I := 0 to High(Lista) do
        Paginas.Add(RenderizarBitmapParaItem(True, Lista[I], True));
    end;

    ImprimirPaginasFortes(Self, Paginas, FCert.Nome + ' (Lote)', True, OrientacaoPaisagem);
  finally
    LiberarPaginasBitmap(Paginas);
  end;
end;

procedure TfrmCertificado.BtnImprimirLoteClick(Sender: TObject);
var
  Lista: specialize TArray<TCertLoteItem>;
  Paginas: TFPList;
  I, Modo: Integer;
begin
  AtualizarHashesLote;
  Lista := ObterItensParaImpressao;
  if Length(Lista) = 0 then
  begin
    ShowMessage(Tr('Nenhum registro selecionado na Etapa 2.'));
    Exit;
  end;

  Modo := FComboModoFrenteVerso.ItemIndex;
  Paginas := TFPList.Create;
  try
    if Modo = 0 then
    begin
      for I := 0 to High(Lista) do
      begin
        Paginas.Add(RenderizarBitmapParaItem(False, Lista[I], True));
        Paginas.Add(RenderizarBitmapParaItem(True, Lista[I], True));
      end;
    end
    else if Modo = 1 then
    begin
      for I := 0 to High(Lista) do
        Paginas.Add(RenderizarBitmapParaItem(False, Lista[I], True));
      for I := 0 to High(Lista) do
        Paginas.Add(RenderizarBitmapParaItem(True, Lista[I], True));
    end
    else if Modo = 2 then
    begin
      for I := 0 to High(Lista) do
        Paginas.Add(RenderizarBitmapParaItem(False, Lista[I], True));
    end
    else
    begin
      for I := 0 to High(Lista) do
        Paginas.Add(RenderizarBitmapParaItem(True, Lista[I], True));
    end;

    ImprimirPaginasFortes(Self, Paginas, FCert.Nome + ' (Lote)', False, OrientacaoPaisagem);
  finally
    LiberarPaginasBitmap(Paginas);
  end;
end;

procedure TfrmCertificado.BtnExportarLotePNGClick(Sender: TObject);
var
  Dlg: TSelectDirectoryDialog;
  Pasta, BaseNome: string;
  Lista: specialize TArray<TCertLoteItem>;
  I, Modo: Integer;
  Bmp: TBitmap;
  Png: TPortableNetworkGraphic;
  procedure SalvarFace(EmVerso: Boolean; const Sufixo: string);
  begin
    Bmp := RenderizarBitmapParaItem(EmVerso, Lista[I], True);
    Png := TPortableNetworkGraphic.Create;
    try
      Png.Assign(Bmp);
      Png.SaveToFile(Pasta + BaseNome + Sufixo + '.png');
    finally
      Png.Free;
      Bmp.Free;
    end;
  end;
begin
  AtualizarHashesLote;
  Lista := ObterItensParaImpressao;
  if Length(Lista) = 0 then
  begin
    ShowMessage(Tr('Nenhum registro selecionado na Etapa 2.'));
    Exit;
  end;

  Dlg := TSelectDirectoryDialog.Create(Self);
  try
    Dlg.Title := Tr('Escolha a pasta para exportar os certificados em PNG');
    if not Dlg.Execute then Exit;
    Pasta := IncludeTrailingPathDelimiter(Dlg.FileName);
  finally
    Dlg.Free;
  end;

  Modo := FComboModoFrenteVerso.ItemIndex;
  for I := 0 to High(Lista) do
  begin
    BaseNome := Format('%.3d_%s', [I + 1, StringReplace(Lista[I].Nome, ' ', '_', [rfReplaceAll])]);
    if Modo in [0, 1, 2] then SalvarFace(False, '_frente');
    if Modo in [0, 1, 3] then SalvarFace(True, '_verso');
  end;
  ShowMessage(Format(Tr('%d certificado(s) exportado(s) em PNG com sucesso!'), [Length(Lista)]));
end;

end.
