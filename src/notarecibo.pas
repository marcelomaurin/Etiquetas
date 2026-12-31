unit notarecibo;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, DB, Forms, Controls, Graphics, Dialogs, LCLType,
  StdCtrls, ExtCtrls, ComCtrls, Grids, ExtDlgs, Spin, LazUTF8,
  ZDataset, ZConnection, dmbase, recibohtml, uIdioma;

type
  TModeloResumo = record
    Id: Int64;
    Nome: string;
    RotulosResumo: string;
    QtdDados: Integer;
    DtCad: string;
  end;

  TDadosNotaArray = array of TDadoNota;

  { TfrmNotaRecibo }
  TfrmNotaRecibo = class(TForm)
  private
    FModeloAtual: TModeloNota;
    FModelosLista: array of TModeloResumo;
    FDados: array of TDadoNota;
    FRegistroSelecionadoId: Int64;
    FCarregando: Boolean;

    { Topo - Gerenciador de Modelos }
    FPainelTopo: TPanel;
    FComboModelos: TComboBox;
    FLblOrientacao: TLabel;
    FComboOrientacao: TComboBox;
    FBtnNovoModelo: TButton;
    FBtnSalvarModelo: TButton;
    FBtnRenomearModelo: TButton;
    FBtnExcluirModelo: TButton;
    FBtnNovaJanela: TButton;
    FBtnPreviaA4: TButton;
    FBtnImprimirA4: TButton;

    { Abas }
    FPaginas: TPageControl;
    FTabModelos: TTabSheet;
    FTabEditor: TTabSheet;
    FTabMascara: TTabSheet;
    FTabDados: TTabSheet;

    { Aba 0 - Lista de Modelos }
    FPainelModelosTopo: TPanel;
    FEdtBuscaModelos: TEdit;
    FBtnNovoModeloAba0: TButton;
    FBtnEditarModeloAba0: TButton;
    FBtnSelecionarDadosAba0: TButton;
    FBtnRenomearAba0: TButton;
    FBtnExcluirAba0: TButton;
    FBtnModelosPadraoAba0: TButton;
    FGridModelos: TStringGrid;

    { Aba Editor Visual }
    FPainelBarraHtml: TPanel;
    FPainelTags: TScrollBox;
    FFlowTags: TFlowPanel;
    FSplitEditor: TSplitter;
    FEditorHtml: TMemo;
    FPainelPrevia: TPanel;
    FLblInfoPrevia: TLabel;
    FScrollPrevia: TScrollBox;
    FImgPrevia: TImage;

    { Aba Máscara 20 Rótulos }
    FScrollMascara: TScrollBox;
    FEditsRotulos: array[1..20] of TEdit;
    FBtnSalvarMascara: TButton;

    { Aba Dados CRUD }
    FPainelDadosTopo: TFlowPanel;
    FPainelLista: TPanel;
    FBarraBusca: TPanel;
    FLblBuscaDados: TLabel;
    FBtnMarcarTodos: TButton;
    FBtnDesmarcarTodos: TButton;
    FPainelForm: TPanel;
    FPainelFormTopo: TPanel;
    FPainelFormRodape: TPanel;
    FLblSubStatusDado: TLabel;
    FBtnSalvarForm: TButton;
    FBtnCancelarForm: TButton;
    FStatusDados: TStatusBar;
    FMarcados: array of Int64;
    FDadoAlterado: Boolean;
    FRegistroDtCad: string;
    FTotalDados: Integer;
    FEdtBuscaDados: TEdit;
    FBtnNovoDado: TButton;
    FBtnSalvarDado: TButton;
    FBtnExcluirDado: TButton;
    FBtnImprimirSel: TButton;
    FBtnImprimirTodos: TButton;
    FBtnDuplicarDado: TButton;
    FBtnCancelarDado: TButton;
    FBtnExcluirTodosDados: TButton;
    FBtnExportarCsv: TButton;
    FBtnImportarCsv: TButton;
    FGridDados: TStringGrid;
    FSplitDados: TSplitter;
    FScrollCamposDados: TScrollBox;
    FLblsCamposDados: array[1..20] of TLabel;
    FEditsCamposDados: array[1..20] of TEdit;
    FLblStatusDado: TLabel;

    function Conexao: TZConnection;
    procedure GarantirModeloInicial;
    procedure ConstruirInterface;
    procedure ConstruirBarraTopo;
    procedure ConstruirAbaModelos;
    procedure ConstruirAbaEditor;
    procedure ConstruirAbaMascara;
    procedure ConstruirAbaDados;

    procedure PopularGridModelos(const Filtro: string = '');
    procedure SelecionarModeloDaLinhaGrid(RowIdx: Integer);
    procedure CarregarListaModelos(SelecionarId: Int64 = 0);
    procedure CarregarModelo(NotaId: Int64);
    procedure SalvarModeloAtual;
    procedure CriarNovoModelo;
    procedure RenomearModeloAtual;
    procedure ExcluirModeloAtual;

    procedure AtualizarBotoesTags;
    procedure AtualizarCamposMascara;
    procedure AtualizarColunasECamposDados;
    procedure CarregarDadosModelo(const Filtro: string = ''; SelecionarId: Int64 = 0);
    function ContarDadosModelo: Integer;
    function ExcluirDadosDoModelo(Conn: TZConnection): Integer;
    procedure InserirDado(Conn: TZConnection; const Valores: array of string);
    function ValidarModeloParaDados: Boolean;
    procedure ExportarDadosCsv;
    procedure ImportarDadosCsv;
    procedure ImportarModelosPadrao;
    procedure BtnModelosPadraoClick(Sender: TObject);
    procedure AtualizarEstadoDados;
    function EstaMarcado(Id: Int64): Boolean;
    procedure DefinirMarca(Id: Int64; Marcar: Boolean);
    procedure MarcarVisiveis(Marcar: Boolean);
    function ConfirmarDescartarAlteracoes: Boolean;
    function ObterDadosMarcados: TDadosNotaArray;
    procedure ImprimirListaDados(const Lista: TDadosNotaArray; const Titulo: string);
    procedure LimparFormularioDado;
    procedure PreencherFormularioDado(const D: TDadoNota);
    function ObterDadoAtualOuVazio: TDadoNota;

    procedure EnvolverSelecaoHtml(const TagAbre, TagFecha: string);
    procedure InserirNoCursorHtml(const Texto: string);
    procedure InserirTagImagemDialog;
    function OrientacaoPaisagem: Boolean;
    procedure DimensoesPaginaAtual(out LargPx, AltPx: Integer);
    procedure AtualizarPrevia;

    { Eventos }
    procedure ComboModelosChange(Sender: TObject);
    procedure ComboOrientacaoChange(Sender: TObject);
    procedure BtnNovoModeloClick(Sender: TObject);
    procedure BtnSalvarModeloClick(Sender: TObject);
    procedure BtnRenomearModeloClick(Sender: TObject);
    procedure BtnExcluirModeloClick(Sender: TObject);
    procedure BtnNovaJanelaClick(Sender: TObject);
    procedure BtnPreviaA4Click(Sender: TObject);
    procedure BtnImprimirA4Click(Sender: TObject);
    procedure BtnTagHtmlClick(Sender: TObject);
    procedure BtnCampoRotuloClick(Sender: TObject);
    procedure EditorHtmlChange(Sender: TObject);
    procedure BtnSalvarMascaraClick(Sender: TObject);
    procedure EdtBuscaDadosChange(Sender: TObject);
    procedure GridDadosSelectCell(Sender: TObject; aCol, aRow: Integer; var CanSelect: Boolean);
    procedure BtnNovoDadoClick(Sender: TObject);
    procedure BtnSalvarDadoClick(Sender: TObject);
    procedure BtnExcluirDadoClick(Sender: TObject);
    procedure BtnImprimirTodosClick(Sender: TObject);
    procedure BtnDuplicarDadoClick(Sender: TObject);
    procedure BtnCancelarDadoClick(Sender: TObject);
    procedure BtnExcluirTodosDadosClick(Sender: TObject);
    procedure BtnExportarCsvClick(Sender: TObject);
    procedure BtnImportarCsvClick(Sender: TObject);
    procedure BtnMarcarTodosClick(Sender: TObject);
    procedure BtnDesmarcarTodosClick(Sender: TObject);
    procedure BtnImprimirMarcadosClick(Sender: TObject);
    procedure EditCampoDadoChange(Sender: TObject);
    procedure GridDadosDrawCell(Sender: TObject; aCol, aRow: Integer; aRect: TRect; aState: TGridDrawState);
    procedure GridDadosMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure TabDadosKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure EdtBuscaModelosChange(Sender: TObject);
    procedure GridModelosSelectCell(Sender: TObject; aCol, aRow: Integer; var CanSelect: Boolean);
    procedure GridModelosDblClick(Sender: TObject);
    procedure BtnEditarModeloAba0Click(Sender: TObject);
    procedure BtnSelecionarDadosAba0Click(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    constructor CreateComModelo(AOwner: TComponent; NotaId: Int64);
  end;

implementation

uses imagemia;

const
  { 150 DPI A4: 1240 x 1754 px (boa qualidade e rápida prévia/impressão) }
  A4_LARGURA_PX = 1240;
  A4_ALTURA_PX  = 1754;
  A4_MARGEM_PX  = 85;
  A4_FONTE_PX   = 24;

function AgoraISO: string;
begin
  Result := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now);
end;

constructor TfrmNotaRecibo.Create(AOwner: TComponent);
begin
  CreateComModelo(AOwner, 0);
end;

constructor TfrmNotaRecibo.CreateComModelo(AOwner: TComponent; NotaId: Int64);
begin
  inherited CreateNew(AOwner);
  Caption := 'Gerador de Recibos e Modelos (Convencional A4)';
  Width := 1160;
  Height := 760;
  Position := poScreenCenter;
  Font.Name := 'Segoe UI';
  Font.Size := 9;

  ConstruirInterface;
  GarantirModeloInicial;
  CarregarListaModelos(NotaId);
end;

function TfrmNotaRecibo.Conexao: TZConnection;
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

procedure TfrmNotaRecibo.GarantirModeloInicial;
var
  Q: TZQuery;
  Conn: TZConnection;
  Qtd: Integer;

  function ExisteModelo(const NomeModelo: string): Boolean;
  begin
    Q.SQL.Text := 'SELECT COUNT(*) AS qtd FROM nota WHERE nome = :n';
    Q.ParamByName('n').AsString := NomeModelo;
    Q.Open;
    Result := Q.FieldByName('qtd').AsInteger > 0;
    Q.Close;
  end;

  procedure InserirExemplo(const NomeModelo, Html: string;
    const Rotulos, Valores: array of string);
  var
    SQLN, SQLV, SQLD, SQLDV: string;
    I: Integer;
    NotaId: Int64;
  begin
    if ExisteModelo(NomeModelo) then
      Exit;

    SQLN := 'INSERT INTO nota (nome, texto, dtcad';
    SQLV := ' VALUES (:nome, :texto, :dt';
    for I := 0 to High(Rotulos) do
    begin
      SQLN := SQLN + Format(', rotulo%.2d', [I + 1]);
      SQLV := SQLV + Format(', :r%d', [I + 1]);
    end;
    Q.SQL.Text := SQLN + ')' + SQLV + ')';
    Q.ParamByName('nome').AsString := NomeModelo;
    Q.ParamByName('texto').AsString := Html;
    Q.ParamByName('dt').AsString := AgoraISO;
    for I := 0 to High(Rotulos) do
      Q.ParamByName('r' + IntToStr(I + 1)).AsString := Rotulos[I];
    Q.ExecSQL;

    Q.SQL.Text := 'SELECT last_insert_rowid() AS id';
    Q.Open;
    NotaId := Q.FieldByName('id').AsLargeInt;
    Q.Close;

    SQLD := 'INSERT INTO nota_dados (nota_id, dtcad';
    SQLDV := ' VALUES (:nid, :dt';
    for I := 0 to High(Valores) do
    begin
      SQLD := SQLD + Format(', coluna%.2d', [I + 1]);
      SQLDV := SQLDV + Format(', :c%d', [I + 1]);
    end;
    Q.SQL.Text := SQLD + ')' + SQLDV + ')';
    Q.ParamByName('nid').AsLargeInt := NotaId;
    Q.ParamByName('dt').AsString := AgoraISO;
    for I := 0 to High(Valores) do
      Q.ParamByName('c' + IntToStr(I + 1)).AsString := Valores[I];
    Q.ExecSQL;
  end;

begin
  Conn := Conexao;
  if not Assigned(Conn) then Exit;

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := 'SELECT COUNT(*) AS qtd FROM nota';
    Q.Open;
    Qtd := Q.FieldByName('qtd').AsInteger;
    Q.Close;

    if Qtd = 0 then
    begin
      InserirExemplo('Recibo Padrão',
        '<center><h1>RECIBO DE PAGAMENTO</h1></center>' + LineEnding +
        '<hr/>' + LineEnding +
        '<p>Recebi(emos) de <b>[Cliente]</b>, inscrito(a) no CPF/CNPJ <b>[Documento]</b>, ' +
        'a importância de <b>R$ [Valor]</b>.</p>' + LineEnding +
        '<p>Referente a: <i>[Referente]</i>.</p>' + LineEnding +
        '<br/>' + LineEnding +
        '<right>[Cidade], [Data]</right>' + LineEnding +
        '<br/><br/>' + LineEnding +
        '<center>________________________________________<br/><b>[Emitente]</b></center>',
        ['Cliente', 'Documento', 'Valor', 'Referente', 'Cidade', 'Data', 'Emitente'],
        ['João da Silva', '123.456.789-00', '250,00', 'Prestação de serviços de manutenção',
         'São Paulo', FormatDateTime('dd/mm/yyyy', Date), 'Empresa Exemplo Ltda']);
    end;

    if Qtd <= 1 then
    begin
      InserirExemplo('Atestado Médico',
        '<center><h1>ATESTADO MÉDICO</h1><h3>[Clinica]</h3></center>' + LineEnding +
        '<hr/>' + LineEnding +
        '<p>Atesto para os devidos fins que o(a) paciente <b>[Paciente]</b>, portador(a) do documento ' +
        '<b>[Documento]</b>, esteve sob cuidados médicos em <b>[Data]</b>, no período de ' +
        '<b>[HoraInicio]</b> às <b>[HoraFim]</b>.</p>' + LineEnding +
        '<p>Necessita de <b>[DiasAfastamento]</b> dia(s) de afastamento de suas atividades.</p>' + LineEnding +
        '<p>CID-10 (opcional): <b>[CID]</b></p>' + LineEnding +
        '<br/>' + LineEnding +
        '<right>[Cidade], [Data]</right>' + LineEnding +
        '<br/><br/><br/>' + LineEnding +
        '<center>________________________________________<br/><b>[Medico]</b><br/>CRM: [CRM]</center>',
        ['Clinica', 'Paciente', 'Documento', 'Data', 'HoraInicio', 'HoraFim',
         'DiasAfastamento', 'CID', 'Cidade', 'Medico', 'CRM'],
        ['Clínica Saúde Integral', 'Maria Oliveira Santos', 'RG 12.345.678-9',
         FormatDateTime('dd/mm/yyyy', Date), '09:00', '10:30', '2', 'J00',
         'São Paulo', 'Dr. Carlos Alberto Mendes', 'CRM/SP 123456']);

      InserirExemplo('Receita de Remédios',
        '<center><h1>RECEITUÁRIO MÉDICO</h1><h3>[Clinica]</h3></center>' + LineEnding +
        '<hr/>' + LineEnding +
        '<p><b>Paciente:</b> [Paciente]</p>' + LineEnding +
        '<br/>' + LineEnding +
        '<p><b>Uso Oral:</b></p>' + LineEnding +
        '<ul>' + LineEnding +
        '<li><b>[Medicamento1]</b><br/><i>[Posologia1]</i></li>' + LineEnding +
        '<li><b>[Medicamento2]</b><br/><i>[Posologia2]</i></li>' + LineEnding +
        '</ul>' + LineEnding +
        '<p><b>Observações:</b> [Observacoes]</p>' + LineEnding +
        '<br/>' + LineEnding +
        '<right>[Cidade], [Data]</right>' + LineEnding +
        '<br/><br/><br/>' + LineEnding +
        '<center>________________________________________<br/><b>[Medico]</b><br/>CRM: [CRM]</center>',
        ['Clinica', 'Paciente', 'Medicamento1', 'Posologia1', 'Medicamento2',
         'Posologia2', 'Observacoes', 'Cidade', 'Data', 'Medico', 'CRM'],
        ['Clínica Saúde Integral', 'Maria Oliveira Santos',
         'Amoxicilina 500 mg (1 caixa)', 'Tomar 1 cápsula de 8 em 8 horas por 7 dias.',
         'Dipirona Sódica 500 mg (1 caixa)', 'Tomar 1 comprimido de 6 em 6 horas se houver dor ou febre.',
         'Manter hidratação e retornar após 7 dias se persistirem os sintomas.',
         'São Paulo', FormatDateTime('dd/mm/yyyy', Date),
         'Dr. Carlos Alberto Mendes', 'CRM/SP 123456']);
    end;
    if Qtd <= 3 then
    begin
      InserirExemplo('Ordem de Serviço (OS)',
        '<center><h1>ORDEM DE SERVIÇO Nº [NumeroOS]</h1><h3>[Empresa]</h3></center>' + LineEnding +
        '<hr/>' + LineEnding +
        '<p><b>Cliente:</b> [Cliente] · <b>Telefone:</b> [Telefone]</p>' + LineEnding +
        '<p><b>Equipamento / Item:</b> [Equipamento]</p>' + LineEnding +
        '<p><b>Defeito Relatado:</b> [Defeito]</p>' + LineEnding +
        '<p><b>Serviço Executado:</b> [Servico]</p>' + LineEnding +
        '<p><b>Valor Total:</b> R$ [Valor] · <b>Garantia:</b> [Garantia]</p>' + LineEnding +
        '<br/>' + LineEnding +
        '<right>[Cidade], [Data]</right>' + LineEnding +
        '<br/><br/>' + LineEnding +
        '<center>________________________________________<br/><b>[Responsavel]</b></center>',
        ['Empresa', 'NumeroOS', 'Cliente', 'Telefone', 'Equipamento',
         'Defeito', 'Servico', 'Valor', 'Garantia', 'Cidade', 'Data', 'Responsavel'],
        ['TecnoFix Assistência Técnica', '2026-0042', 'Carlos Eduardo Lima',
         '(11) 98765-4321', 'Notebook Dell Inspiron 15',
         'Não liga ao conectar o carregador.',
         'Troca do conector DC Jack e limpeza interna.',
         '320,00', '90 dias', 'São Paulo', FormatDateTime('dd/mm/yyyy', Date),
         'Marcelo Técnica Ltda']);

      InserirExemplo('Orçamento Comercial',
        '<center><h1>ORÇAMENTO COMERCIAL</h1><h3>[Empresa]</h3></center>' + LineEnding +
        '<hr/>' + LineEnding +
        '<p><b>Cliente:</b> [Cliente] · <b>Contato:</b> [Contato]</p>' + LineEnding +
        '<p><b>Itens / Serviços:</b></p>' + LineEnding +
        '<ul>' + LineEnding +
        '<li>[Item1]</li>' + LineEnding +
        '<li>[Item2]</li>' + LineEnding +
        '</ul>' + LineEnding +
        '<p><b>Valor Total:</b> R$ [Total] · <b>Condições:</b> [Condicoes]</p>' + LineEnding +
        '<p><i>Validade desta proposta: [Validade]</i></p>' + LineEnding +
        '<br/>' + LineEnding +
        '<right>[Cidade], [Data]</right>' + LineEnding +
        '<br/><br/>' + LineEnding +
        '<center>________________________________________<br/><b>[Vendedor]</b></center>',
        ['Empresa', 'Cliente', 'Contato', 'Item1', 'Item2',
         'Total', 'Condicoes', 'Validade', 'Cidade', 'Data', 'Vendedor'],
        ['Comercial Horizonte Ltda', 'Mercado Boa Vista', '(11) 3344-5566',
         '10x Rolos de Etiqueta Térmica 100x50 mm — R$ 450,00',
         '2x Ribbons Cera 110x74 m — R$ 70,00',
         '520,00', 'PIX ou Boleto 15 dias', '10 dias corridos',
         'São Paulo', FormatDateTime('dd/mm/yyyy', Date), 'Ana Paula · Vendas']);

      InserirExemplo('Declaração de Comparecimento',
        '<center><h1>DECLARAÇÃO DE COMPARECIMENTO</h1><h3>[Clinica]</h3></center>' + LineEnding +
        '<hr/>' + LineEnding +
        '<p>Declaramos para os devidos fins que <b>[Nome]</b>, portador(a) do documento ' +
        '<b>[Documento]</b>, compareceu a esta unidade no dia <b>[Data]</b>, no horário ' +
        'das <b>[HoraEntrada]</b> às <b>[HoraSaida]</b>, na condição de <b>[Condicao]</b>.</p>' + LineEnding +
        '<br/>' + LineEnding +
        '<right>[Cidade], [Data]</right>' + LineEnding +
        '<br/><br/><br/>' + LineEnding +
        '<center>________________________________________<br/><b>[Responsavel]</b></center>',
        ['Clinica', 'Nome', 'Documento', 'Data', 'HoraEntrada',
         'HoraSaida', 'Condicao', 'Cidade', 'Responsavel'],
        ['Clínica Saúde Integral', 'Fernanda Costa', 'CPF 234.567.890-11',
         FormatDateTime('dd/mm/yyyy', Date), '14:00', '15:20',
         'Paciente em consulta', 'São Paulo', 'Recepção / Dr. Carlos Mendes']);

      InserirExemplo('Comprovante de Entrega',
        '<center><h1>COMPROVANTE DE ENTREGA</h1></center>' + LineEnding +
        '<hr/>' + LineEnding +
        '<p><b>Pedido / NF:</b> [Pedido] · <b>Volumes:</b> [Volumes]</p>' + LineEnding +
        '<p><b>Remetente:</b> [Remetente]</p>' + LineEnding +
        '<p><b>Destinatário:</b> [Destinatario]</p>' + LineEnding +
        '<p><b>Endereço:</b> [Endereco]</p>' + LineEnding +
        '<p><b>Observações:</b> [Observacoes]</p>' + LineEnding +
        '<hr/>' + LineEnding +
        '<p>Recebido em <b>[DataHora]</b> por: <b>[Recebedor]</b> (Doc: [DocumentoRecebedor])</p>' + LineEnding +
        '<br/><br/>' + LineEnding +
        '<center>________________________________________<br/>Assinatura do Recebedor</center>',
        ['Pedido', 'Volumes', 'Remetente', 'Destinatario', 'Endereco',
         'Observacoes', 'DataHora', 'Recebedor', 'DocumentoRecebedor'],
        ['PED-9081', '3 caixas', 'Distribuidora Central Ltda', 'Loja Centro Sul',
         'Av. Paulista, 1000 - Bela Vista, São Paulo/SP',
         'Entregar na doca B', FormatDateTime('dd/mm/yyyy hh:nn', Now),
         'Marcos Antônio', 'RG 45.678.901-2']);

      InserirExemplo('Recibo de Aluguel',
        '<center><h1>RECIBO DE ALUGUEL</h1></center>' + LineEnding +
        '<hr/>' + LineEnding +
        '<p>Recebi de <b>[Locatario]</b> (CPF/CNPJ: [DocLocatario]) a importância total de ' +
        '<b>R$ [Total]</b>, referente à locação do imóvel situado em <b>[Imovel]</b>, ' +
        'competência <b>[Competencia]</b>.</p>' + LineEnding +
        '<ul>' + LineEnding +
        '<li>Aluguel: R$ [ValorAluguel]</li>' + LineEnding +
        '<li>Condomínio / IPTU: R$ [Encargos]</li>' + LineEnding +
        '</ul>' + LineEnding +
        '<right>[Cidade], [Data]</right>' + LineEnding +
        '<br/><br/>' + LineEnding +
        '<center>________________________________________<br/><b>[Locador]</b><br/>CPF/CNPJ: [DocLocador]</center>',
        ['Locatario', 'DocLocatario', 'Total', 'Imovel', 'Competencia',
         'ValorAluguel', 'Encargos', 'Cidade', 'Data', 'Locador', 'DocLocador'],
        ['Rafael Pereira', '345.678.901-22', '2.150,00',
         'Rua das Flores, 120 - Apto 34', FormatDateTime('mm/yyyy', Date),
         '1.800,00', '350,00', 'São Paulo', FormatDateTime('dd/mm/yyyy', Date),
         'José Roberto Almeida', '111.222.333-44']);
    end;
  finally
    Q.Free;
  end;
end;

procedure TfrmNotaRecibo.ConstruirInterface;
begin
  ConstruirBarraTopo;

  FPaginas := TPageControl.Create(Self);
  FPaginas.Parent := Self;
  FPaginas.Align := alClient;

  FTabModelos := TTabSheet.Create(FPaginas);
  FTabModelos.PageControl := FPaginas;
  FTabModelos.Caption := '0. Modelos';

  FTabEditor := TTabSheet.Create(FPaginas);
  FTabEditor.PageControl := FPaginas;
  FTabEditor.Caption := '1. Editor Visual (Layout HTML)';

  FTabMascara := TTabSheet.Create(FPaginas);
  FTabMascara.PageControl := FPaginas;
  FTabMascara.Caption := '2. Máscara de Campos (Rótulos)';

  FTabDados := TTabSheet.Create(FPaginas);
  FTabDados.PageControl := FPaginas;
  FTabDados.Caption := '3. Dados do Modelo (CRUD)';

  ConstruirAbaModelos;
  ConstruirAbaEditor;
  ConstruirAbaMascara;
  ConstruirAbaDados;

  FPaginas.ActivePage := FTabModelos;
  TraduzirFormulario(Self);
end;

procedure TfrmNotaRecibo.ConstruirAbaModelos;
begin
  FPainelModelosTopo := TPanel.Create(FTabModelos);
  FPainelModelosTopo.Parent := FTabModelos;
  FPainelModelosTopo.Align := alTop;
  FPainelModelosTopo.Height := 48;
  FPainelModelosTopo.BevelOuter := bvNone;

  FEdtBuscaModelos := TEdit.Create(FPainelModelosTopo);
  FEdtBuscaModelos.Parent := FPainelModelosTopo;
  FEdtBuscaModelos.Left := 12;
  FEdtBuscaModelos.Top := 12;
  FEdtBuscaModelos.Width := 230;
  FEdtBuscaModelos.TextHint := 'Buscar modelo...';
  FEdtBuscaModelos.OnChange := @EdtBuscaModelosChange;

  FBtnNovoModeloAba0 := TButton.Create(FPainelModelosTopo);
  FBtnNovoModeloAba0.Parent := FPainelModelosTopo;
  FBtnNovoModeloAba0.Left := 252;
  FBtnNovoModeloAba0.Top := 10;
  FBtnNovoModeloAba0.Width := 110;
  FBtnNovoModeloAba0.Height := 28;
  FBtnNovoModeloAba0.Caption := 'Novo Modelo';
  FBtnNovoModeloAba0.OnClick := @BtnNovoModeloClick;

  FBtnEditarModeloAba0 := TButton.Create(FPainelModelosTopo);
  FBtnEditarModeloAba0.Parent := FPainelModelosTopo;
  FBtnEditarModeloAba0.Left := 370;
  FBtnEditarModeloAba0.Top := 10;
  FBtnEditarModeloAba0.Width := 130;
  FBtnEditarModeloAba0.Height := 28;
  FBtnEditarModeloAba0.Caption := 'Editar Modelo';
  FBtnEditarModeloAba0.OnClick := @BtnEditarModeloAba0Click;

  FBtnSelecionarDadosAba0 := TButton.Create(FPainelModelosTopo);
  FBtnSelecionarDadosAba0.Parent := FPainelModelosTopo;
  FBtnSelecionarDadosAba0.Left := 508;
  FBtnSelecionarDadosAba0.Top := 10;
  FBtnSelecionarDadosAba0.Width := 140;
  FBtnSelecionarDadosAba0.Height := 28;
  FBtnSelecionarDadosAba0.Caption := 'Selecionar Dados';
  FBtnSelecionarDadosAba0.OnClick := @BtnSelecionarDadosAba0Click;

  FBtnRenomearAba0 := TButton.Create(FPainelModelosTopo);
  FBtnRenomearAba0.Parent := FPainelModelosTopo;
  FBtnRenomearAba0.Left := 656;
  FBtnRenomearAba0.Top := 10;
  FBtnRenomearAba0.Width := 95;
  FBtnRenomearAba0.Height := 28;
  FBtnRenomearAba0.Caption := 'Renomear';
  FBtnRenomearAba0.OnClick := @BtnRenomearModeloClick;

  FBtnExcluirAba0 := TButton.Create(FPainelModelosTopo);
  FBtnExcluirAba0.Parent := FPainelModelosTopo;
  FBtnExcluirAba0.Left := 759;
  FBtnExcluirAba0.Top := 10;
  FBtnExcluirAba0.Width := 90;
  FBtnExcluirAba0.Height := 28;
  FBtnExcluirAba0.Caption := 'Excluir';
  FBtnExcluirAba0.OnClick := @BtnExcluirModeloClick;

  FBtnModelosPadraoAba0 := TButton.Create(FPainelModelosTopo);
  FBtnModelosPadraoAba0.Parent := FPainelModelosTopo;
  FBtnModelosPadraoAba0.Left := 855;
  FBtnModelosPadraoAba0.Top := 10;
  FBtnModelosPadraoAba0.Width := 150;
  FBtnModelosPadraoAba0.Height := 28;
  FBtnModelosPadraoAba0.Caption := 'Adicionar Modelos Padrão';
  FBtnModelosPadraoAba0.Hint := 'Copia para o seu banco os modelos de exemplo do idioma atual que ainda não existem (certificado, convites, crachá etc.)';
  FBtnModelosPadraoAba0.ShowHint := True;
  FBtnModelosPadraoAba0.OnClick := @BtnModelosPadraoClick;

  FGridModelos := TStringGrid.Create(FTabModelos);
  FGridModelos.Parent := FTabModelos;
  FGridModelos.Align := alClient;
  FGridModelos.Options := FGridModelos.Options + [goRowSelect, goColSizing];
  FGridModelos.FixedCols := 0;
  FGridModelos.ColCount := 5;
  FGridModelos.Cells[0, 0] := 'ID';
  FGridModelos.Cells[1, 0] := 'Nome do Modelo';
  FGridModelos.Cells[2, 0] := 'Rótulos Configurados';
  FGridModelos.Cells[3, 0] := 'Registros';
  FGridModelos.Cells[4, 0] := 'Cadastro';
  FGridModelos.ColWidths[0] := 55;
  FGridModelos.ColWidths[1] := 240;
  FGridModelos.ColWidths[2] := 440;
  FGridModelos.ColWidths[3] := 85;
  FGridModelos.ColWidths[4] := 150;
  FGridModelos.OnSelectCell := @GridModelosSelectCell;
  FGridModelos.OnDblClick := @GridModelosDblClick;
end;

procedure TfrmNotaRecibo.ConstruirBarraTopo;
var
  Lbl: TLabel;
begin
  FPainelTopo := TPanel.Create(Self);
  FPainelTopo.Parent := Self;
  FPainelTopo.Align := alTop;
  FPainelTopo.Height := 82;
  FPainelTopo.BevelOuter := bvNone;
  FPainelTopo.Color := $00F4F4F4;

  Lbl := TLabel.Create(FPainelTopo);
  Lbl.Parent := FPainelTopo;
  Lbl.Left := 12;
  Lbl.Top := 17;
  Lbl.Caption := 'Modelo:';
  Lbl.Font.Style := [fsBold];

  FComboModelos := TComboBox.Create(FPainelTopo);
  FComboModelos.Parent := FPainelTopo;
  FComboModelos.Left := 68;
  FComboModelos.Top := 13;
  FComboModelos.Width := 230;
  FComboModelos.Style := csDropDownList;
  FComboModelos.OnChange := @ComboModelosChange;

  FBtnNovoModelo := TButton.Create(FPainelTopo);
  FBtnNovoModelo.Parent := FPainelTopo;
  FBtnNovoModelo.Left := 306;
  FBtnNovoModelo.Top := 11;
  FBtnNovoModelo.Width := 82;
  FBtnNovoModelo.Height := 28;
  FBtnNovoModelo.Caption := 'Novo';
  FBtnNovoModelo.OnClick := @BtnNovoModeloClick;

  FBtnSalvarModelo := TButton.Create(FPainelTopo);
  FBtnSalvarModelo.Parent := FPainelTopo;
  FBtnSalvarModelo.Left := 394;
  FBtnSalvarModelo.Top := 11;
  FBtnSalvarModelo.Width := 92;
  FBtnSalvarModelo.Height := 28;
  FBtnSalvarModelo.Caption := 'Salvar Modelo';
  FBtnSalvarModelo.OnClick := @BtnSalvarModeloClick;

  FBtnRenomearModelo := TButton.Create(FPainelTopo);
  FBtnRenomearModelo.Parent := FPainelTopo;
  FBtnRenomearModelo.Left := 492;
  FBtnRenomearModelo.Top := 11;
  FBtnRenomearModelo.Width := 82;
  FBtnRenomearModelo.Height := 28;
  FBtnRenomearModelo.Caption := 'Renomear';
  FBtnRenomearModelo.OnClick := @BtnRenomearModeloClick;

  FBtnExcluirModelo := TButton.Create(FPainelTopo);
  FBtnExcluirModelo.Parent := FPainelTopo;
  FBtnExcluirModelo.Left := 580;
  FBtnExcluirModelo.Top := 11;
  FBtnExcluirModelo.Width := 74;
  FBtnExcluirModelo.Height := 28;
  FBtnExcluirModelo.Caption := 'Excluir';
  FBtnExcluirModelo.OnClick := @BtnExcluirModeloClick;

  FBtnNovaJanela := TButton.Create(FPainelTopo);
  FBtnNovaJanela.Parent := FPainelTopo;
  FBtnNovaJanela.Left := 664;
  FBtnNovaJanela.Top := 11;
  FBtnNovaJanela.Width := 116;
  FBtnNovaJanela.Height := 28;
  FBtnNovaJanela.Caption := '+ Abrir Outro';
  FBtnNovaJanela.Hint := 'Abre outra janela independente para trabalhar com vários modelos';
  FBtnNovaJanela.ShowHint := True;
  FBtnNovaJanela.OnClick := @BtnNovaJanelaClick;

  FBtnPreviaA4 := TButton.Create(FPainelTopo);
  FBtnPreviaA4.Parent := FPainelTopo;
  FBtnPreviaA4.Left := 800;
  FBtnPreviaA4.Top := 11;
  FBtnPreviaA4.Width := 120;
  FBtnPreviaA4.Height := 28;
  FBtnPreviaA4.Caption := 'Prévia A4 (Report)';
  FBtnPreviaA4.OnClick := @BtnPreviaA4Click;

  FBtnImprimirA4 := TButton.Create(FPainelTopo);
  FBtnImprimirA4.Parent := FPainelTopo;
  FBtnImprimirA4.Left := 928;
  FBtnImprimirA4.Top := 11;
  FBtnImprimirA4.Width := 116;
  FBtnImprimirA4.Height := 28;
  FBtnImprimirA4.Caption := 'Imprimir A4';
  FBtnImprimirA4.OnClick := @BtnImprimirA4Click;

  FLblOrientacao := TLabel.Create(FPainelTopo);
  FLblOrientacao.Parent := FPainelTopo;
  FLblOrientacao.Left := 12;
  FLblOrientacao.Top := 49;
  FLblOrientacao.Caption := Tr('Orientação do papel:');
  FLblOrientacao.Font.Style := [fsBold];

  FComboOrientacao := TComboBox.Create(FPainelTopo);
  FComboOrientacao.Parent := FPainelTopo;
  FComboOrientacao.Left := 148;
  FComboOrientacao.Top := 45;
  FComboOrientacao.Width := 170;
  FComboOrientacao.Style := csDropDownList;
  FComboOrientacao.Items.Add(Tr('Vertical (Retrato)'));
  FComboOrientacao.Items.Add(Tr('Horizontal (Paisagem)'));
  FComboOrientacao.ItemIndex := 0;
  FComboOrientacao.OnChange := @ComboOrientacaoChange;
end;

procedure TfrmNotaRecibo.ConstruirAbaEditor;
const
  BotoesHtml: array[0..12, 0..1] of string = (
    ('Negrito <B>', 'B'),
    ('Itálico <I>', 'I'),
    ('Subl. <U>', 'U'),
    ('Título H1', 'H1'),
    ('Título H2', 'H2'),
    ('Título H3', 'H3'),
    ('Parágrafo <P>', 'P'),
    ('Quebra <br/>', 'BR'),
    ('Centro', 'CENTER'),
    ('Direita', 'RIGHT'),
    ('Linha <hr/>', 'HR'),
    ('Lista <li>', 'LI'),
    ('Imagem <img>', 'IMG')
  );
var
  I, X: Integer;
  Btn: TButton;
begin
  FPainelBarraHtml := TPanel.Create(FTabEditor);
  FPainelBarraHtml.Parent := FTabEditor;
  FPainelBarraHtml.Align := alTop;
  FPainelBarraHtml.Height := 40;
  FPainelBarraHtml.BevelOuter := bvNone;

  X := 8;
  for I := Low(BotoesHtml) to High(BotoesHtml) do
  begin
    Btn := TButton.Create(FPainelBarraHtml);
    Btn.Parent := FPainelBarraHtml;
    Btn.Left := X;
    Btn.Top := 6;
    Btn.Height := 28;
    Btn.Width := 86;
    Btn.Caption := BotoesHtml[I, 0];
    Btn.Tag := I;
    Btn.Hint := 'Selecionar bloco de texto e clicar para aplicar ' + BotoesHtml[I, 1];
    Btn.ShowHint := True;
    Btn.OnClick := @BtnTagHtmlClick;
    Inc(X, 90);
  end;

  FPainelTags := TScrollBox.Create(FTabEditor);
  FPainelTags.Parent := FTabEditor;
  FPainelTags.Align := alTop;
  FPainelTags.Height := 58;
  FPainelTags.AutoScroll := True;
  FPainelTags.BorderStyle := bsSingle;

  FFlowTags := TFlowPanel.Create(FPainelTags);
  FFlowTags.Parent := FPainelTags;
  FFlowTags.Align := alTop;
  FFlowTags.AutoSize := True;
  FFlowTags.BevelOuter := bvNone;

  FEditorHtml := TMemo.Create(FTabEditor);
  FEditorHtml.Parent := FTabEditor;
  FEditorHtml.Align := alLeft;
  FEditorHtml.Width := 540;
  FEditorHtml.ScrollBars := ssBoth;
  FEditorHtml.Font.Name := 'Consolas';
  FEditorHtml.Font.Size := 10;
  FEditorHtml.OnChange := @EditorHtmlChange;

  FSplitEditor := TSplitter.Create(FTabEditor);
  FSplitEditor.Parent := FTabEditor;
  FSplitEditor.Align := alLeft;
  FSplitEditor.Left := 541;
  FSplitEditor.Width := 6;

  FPainelPrevia := TPanel.Create(FTabEditor);
  FPainelPrevia.Parent := FTabEditor;
  FPainelPrevia.Align := alClient;
  FPainelPrevia.BevelOuter := bvNone;

  FLblInfoPrevia := TLabel.Create(FPainelPrevia);
  FLblInfoPrevia.Parent := FPainelPrevia;
  FLblInfoPrevia.Align := alTop;
  FLblInfoPrevia.Height := 24;
  FLblInfoPrevia.Caption := ' Prévia visual (Folha A4)';
  FLblInfoPrevia.Font.Style := [fsBold];

  FScrollPrevia := TScrollBox.Create(FPainelPrevia);
  FScrollPrevia.Parent := FPainelPrevia;
  FScrollPrevia.Align := alClient;
  FScrollPrevia.Color := $00D8D8D8;

  FImgPrevia := TImage.Create(FScrollPrevia);
  FImgPrevia.Parent := FScrollPrevia;
  FImgPrevia.Left := 16;
  FImgPrevia.Top := 16;
  FImgPrevia.Width := 520;
  FImgPrevia.Height := 735;
  FImgPrevia.Proportional := True;
  FImgPrevia.Stretch := True;
end;

procedure TfrmNotaRecibo.ConstruirAbaMascara;
var
  PainelTopo: TPanel;
  LblInfo, LblCol: TLabel;
  I, Col, Lin: Integer;
begin
  PainelTopo := TPanel.Create(FTabMascara);
  PainelTopo.Parent := FTabMascara;
  PainelTopo.Align := alTop;
  PainelTopo.Height := 48;
  PainelTopo.BevelOuter := bvNone;

  LblInfo := TLabel.Create(PainelTopo);
  LblInfo.Parent := PainelTopo;
  LblInfo.Left := 12;
  LblInfo.Top := 15;
  LblInfo.Caption := 'Defina até 20 rótulos (máx. 20 caracteres cada). No editor HTML, use [NomeDoRotulo].';
  LblInfo.Font.Style := [fsBold];

  FBtnSalvarMascara := TButton.Create(PainelTopo);
  FBtnSalvarMascara.Parent := PainelTopo;
  FBtnSalvarMascara.Left := 620;
  FBtnSalvarMascara.Top := 10;
  FBtnSalvarMascara.Width := 150;
  FBtnSalvarMascara.Height := 28;
  FBtnSalvarMascara.Caption := 'Salvar Máscara e Atualizar';
  FBtnSalvarMascara.OnClick := @BtnSalvarMascaraClick;

  FScrollMascara := TScrollBox.Create(FTabMascara);
  FScrollMascara.Parent := FTabMascara;
  FScrollMascara.Align := alClient;

  for I := 1 to 20 do
  begin
    Col := (I - 1) div 10;
    Lin := (I - 1) mod 10;

    LblCol := TLabel.Create(FScrollMascara);
    LblCol.Parent := FScrollMascara;
    LblCol.Left := 20 + Col * 420;
    LblCol.Top := 20 + Lin * 42;
    LblCol.Caption := Format('Rótulo %.2d (coluna%.2d):', [I, I]);

    FEditsRotulos[I] := TEdit.Create(FScrollMascara);
    FEditsRotulos[I].Parent := FScrollMascara;
    FEditsRotulos[I].Left := 170 + Col * 420;
    FEditsRotulos[I].Top := 16 + Lin * 42;
    FEditsRotulos[I].Width := 220;
    FEditsRotulos[I].MaxLength := 20;
  end;
end;

procedure TfrmNotaRecibo.ConstruirAbaDados;
var
  I: Integer;

  function NovoBotao(const Cap, Dica: string; Largura: Integer; Evento: TNotifyEvent): TButton;
  begin
    Result := TButton.Create(FPainelDadosTopo);
    Result.Parent := FPainelDadosTopo;
    Result.Width := Largura;
    Result.Height := 30;
    Result.Caption := Cap;
    Result.Hint := Dica;
    Result.ShowHint := True;
    Result.BorderSpacing.Around := 3;
    Result.OnClick := Evento;
  end;

  procedure NovoSeparador;
  var
    B: TBevel;
  begin
    B := TBevel.Create(FPainelDadosTopo);
    B.Parent := FPainelDadosTopo;
    B.Shape := bsLeftLine;
    B.Width := 8;
    B.Height := 30;
    B.BorderSpacing.Around := 3;
    B.BorderSpacing.Left := 8;
  end;

begin
  { ---- Barra de ferramentas padrão de CRUD ---- }
  FPainelDadosTopo := TFlowPanel.Create(FTabDados);
  FPainelDadosTopo.Parent := FTabDados;
  FPainelDadosTopo.Align := alTop;
  FPainelDadosTopo.AutoSize := True;
  FPainelDadosTopo.BevelOuter := bvNone;
  FPainelDadosTopo.BorderSpacing.Around := 4;

  FBtnNovoDado := NovoBotao('Novo', 'Novo registro (Ctrl+N)', 80, @BtnNovoDadoClick);
  FBtnSalvarDado := NovoBotao('Salvar', 'Salvar o registro (Ctrl+S)', 80, @BtnSalvarDadoClick);
  FBtnCancelarDado := NovoBotao('Cancelar', 'Descartar alterações não salvas (Esc)', 80, @BtnCancelarDadoClick);
  FBtnExcluirDado := NovoBotao('Excluir', 'Excluir o registro selecionado (Del)', 80, @BtnExcluirDadoClick);
  FBtnDuplicarDado := NovoBotao('Duplicar', 'Criar um novo registro com os valores do atual (Ctrl+D)', 80, @BtnDuplicarDadoClick);
  NovoSeparador;
  FBtnImprimirSel := NovoBotao('Imprimir Marcados', 'Imprime os registros marcados na lista. Sem marcações, imprime o registro atual.', 160, @BtnImprimirMarcadosClick);
  FBtnImprimirTodos := NovoBotao('Imprimir Todos', 'Imprime todos os registros exibidos na lista', 110, @BtnImprimirTodosClick);
  NovoSeparador;
  FBtnExportarCsv := NovoBotao('Exportar CSV', 'Grava os registros deste modelo em um arquivo CSV', 100, @BtnExportarCsvClick);
  FBtnImportarCsv := NovoBotao('Importar CSV', 'Substitui os registros deste modelo pelos do arquivo CSV', 100, @BtnImportarCsvClick);
  FBtnExcluirTodosDados := NovoBotao('Limpar Modelo', 'Exclui todos os registros deste modelo (os outros modelos não são alterados)', 105, @BtnExcluirTodosDadosClick);

  { ---- Barra de status ---- }
  FStatusDados := TStatusBar.Create(FTabDados);
  FStatusDados.Parent := FTabDados;
  FStatusDados.SimplePanel := False;
  with FStatusDados.Panels.Add do Width := 170;
  with FStatusDados.Panels.Add do Width := 210;
  with FStatusDados.Panels.Add do Width := 600;
  FStatusDados.Panels[2].Text := 'Ctrl+N novo · Ctrl+S salvar · Esc cancelar · Del excluir · Espaço marca/desmarca';

  { ---- Lista (lado esquerdo) ---- }
  FPainelLista := TPanel.Create(FTabDados);
  FPainelLista.Parent := FTabDados;
  FPainelLista.Align := alLeft;
  FPainelLista.Width := 620;
  FPainelLista.BevelOuter := bvNone;

  FBarraBusca := TPanel.Create(FPainelLista);
  FBarraBusca.Parent := FPainelLista;
  FBarraBusca.Align := alTop;
  FBarraBusca.Height := 38;
  FBarraBusca.BevelOuter := bvNone;

  FLblBuscaDados := TLabel.Create(FBarraBusca);
  FLblBuscaDados.Parent := FBarraBusca;
  FLblBuscaDados.Left := 8;
  FLblBuscaDados.Top := 11;
  FLblBuscaDados.Caption := 'Pesquisar:';

  FEdtBuscaDados := TEdit.Create(FBarraBusca);
  FEdtBuscaDados.Parent := FBarraBusca;
  FEdtBuscaDados.Left := 74;
  FEdtBuscaDados.Top := 7;
  FEdtBuscaDados.Width := 250;
  FEdtBuscaDados.TextHint := 'Buscar nos registros...';
  FEdtBuscaDados.OnChange := @EdtBuscaDadosChange;

  FBtnMarcarTodos := TButton.Create(FBarraBusca);
  FBtnMarcarTodos.Parent := FBarraBusca;
  FBtnMarcarTodos.Left := 334;
  FBtnMarcarTodos.Top := 5;
  FBtnMarcarTodos.Width := 100;
  FBtnMarcarTodos.Height := 28;
  FBtnMarcarTodos.Caption := 'Marcar todos';
  FBtnMarcarTodos.Hint := 'Marca para impressão todos os registros exibidos';
  FBtnMarcarTodos.ShowHint := True;
  FBtnMarcarTodos.OnClick := @BtnMarcarTodosClick;

  FBtnDesmarcarTodos := TButton.Create(FBarraBusca);
  FBtnDesmarcarTodos.Parent := FBarraBusca;
  FBtnDesmarcarTodos.Left := 440;
  FBtnDesmarcarTodos.Top := 5;
  FBtnDesmarcarTodos.Width := 110;
  FBtnDesmarcarTodos.Height := 28;
  FBtnDesmarcarTodos.Caption := 'Desmarcar todos';
  FBtnDesmarcarTodos.OnClick := @BtnDesmarcarTodosClick;

  FGridDados := TStringGrid.Create(FPainelLista);
  FGridDados.Parent := FPainelLista;
  FGridDados.Align := alClient;
  FGridDados.Options := FGridDados.Options + [goRowSelect, goColSizing] - [goRangeSelect];
  FGridDados.FixedCols := 0;
  FGridDados.DefaultRowHeight := 24;
  FGridDados.AlternateColor := $00F7F3EF;
  FGridDados.OnSelectCell := @GridDadosSelectCell;
  FGridDados.OnDrawCell := @GridDadosDrawCell;
  FGridDados.OnMouseUp := @GridDadosMouseUp;
  FGridDados.OnKeyDown := @TabDadosKeyDown;

  FSplitDados := TSplitter.Create(FTabDados);
  FSplitDados.Parent := FTabDados;
  FSplitDados.Align := alLeft;
  FSplitDados.Left := FPainelLista.Left + FPainelLista.Width + 1;
  FSplitDados.Width := 6;

  { ---- Formulário (lado direito) ---- }
  FPainelForm := TPanel.Create(FTabDados);
  FPainelForm.Parent := FTabDados;
  FPainelForm.Align := alClient;
  FPainelForm.BevelOuter := bvNone;

  FPainelFormTopo := TPanel.Create(FPainelForm);
  FPainelFormTopo.Parent := FPainelForm;
  FPainelFormTopo.Align := alTop;
  FPainelFormTopo.Height := 52;
  FPainelFormTopo.BevelOuter := bvNone;
  FPainelFormTopo.ParentBackground := False;
  FPainelFormTopo.Color := $00F3E9DD;

  FLblStatusDado := TLabel.Create(FPainelFormTopo);
  FLblStatusDado.Parent := FPainelFormTopo;
  FLblStatusDado.Left := 16;
  FLblStatusDado.Top := 8;
  FLblStatusDado.Font.Style := [fsBold];
  FLblStatusDado.Font.Size := 11;
  FLblStatusDado.Caption := 'Novo registro';

  FLblSubStatusDado := TLabel.Create(FPainelFormTopo);
  FLblSubStatusDado.Parent := FPainelFormTopo;
  FLblSubStatusDado.Left := 16;
  FLblSubStatusDado.Top := 30;
  FLblSubStatusDado.Font.Color := clGrayText;
  FLblSubStatusDado.Caption := 'Preencha os campos e clique em Salvar (máx. 255 caracteres por campo)';

  FPainelFormRodape := TPanel.Create(FPainelForm);
  FPainelFormRodape.Parent := FPainelForm;
  FPainelFormRodape.Align := alBottom;
  FPainelFormRodape.Height := 46;
  FPainelFormRodape.BevelOuter := bvNone;

  FBtnCancelarForm := TButton.Create(FPainelFormRodape);
  FBtnCancelarForm.Parent := FPainelFormRodape;
  FBtnCancelarForm.Align := alRight;
  FBtnCancelarForm.Width := 100;
  FBtnCancelarForm.BorderSpacing.Around := 8;
  FBtnCancelarForm.Caption := 'Cancelar';
  FBtnCancelarForm.OnClick := @BtnCancelarDadoClick;

  FBtnSalvarForm := TButton.Create(FPainelFormRodape);
  FBtnSalvarForm.Parent := FPainelFormRodape;
  FBtnSalvarForm.Align := alRight;
  FBtnSalvarForm.Width := 100;
  FBtnSalvarForm.BorderSpacing.Around := 8;
  FBtnSalvarForm.Caption := 'Salvar';
  FBtnSalvarForm.Font.Style := [fsBold];
  FBtnSalvarForm.OnClick := @BtnSalvarDadoClick;

  FScrollCamposDados := TScrollBox.Create(FPainelForm);
  FScrollCamposDados.Parent := FPainelForm;
  FScrollCamposDados.Align := alClient;
  FScrollCamposDados.BorderStyle := bsNone;

  for I := 1 to 20 do
  begin
    FLblsCamposDados[I] := TLabel.Create(FScrollCamposDados);
    FLblsCamposDados[I].Parent := FScrollCamposDados;
    FLblsCamposDados[I].Left := 16;
    FLblsCamposDados[I].Top := 12 + (I - 1) * 50;

    FEditsCamposDados[I] := TEdit.Create(FScrollCamposDados);
    FEditsCamposDados[I].Parent := FScrollCamposDados;
    FEditsCamposDados[I].Left := 16;
    FEditsCamposDados[I].Top := 30 + (I - 1) * 50;
    FEditsCamposDados[I].Width := 440;
    FEditsCamposDados[I].MaxLength := 255;
    FEditsCamposDados[I].OnKeyDown := @TabDadosKeyDown;
    FEditsCamposDados[I].OnChange := @EditCampoDadoChange;
  end;

  AtualizarEstadoDados;
end;

procedure TfrmNotaRecibo.CarregarListaModelos(SelecionarId: Int64 = 0);
var
  Q: TZQuery;
  Conn: TZConnection;
  IdItem: PtrInt;
  IdxSel, I: Integer;
begin
  Conn := Conexao;
  if not Assigned(Conn) then Exit;

  FCarregando := True;
  try
    FComboModelos.Items.Clear;
    Q := TZQuery.Create(nil);
    try
      Q.Connection := Conn;
      Q.SQL.Text := 'SELECT id, nome FROM nota ORDER BY nome, id';
      Q.Open;
      while not Q.EOF do
      begin
        IdItem := Q.FieldByName('id').AsLargeInt;
        FComboModelos.Items.AddObject(Q.FieldByName('nome').AsString, TObject(IdItem));
        Q.Next;
      end;
    finally
      Q.Free;
    end;

    IdxSel := 0;
    if (SelecionarId > 0) and (FComboModelos.Items.Count > 0) then
    begin
      for I := 0 to FComboModelos.Items.Count - 1 do
      begin
        if PtrInt(FComboModelos.Items.Objects[I]) = SelecionarId then
        begin
          IdxSel := I;
          Break;
        end;
      end;
    end;

    if FComboModelos.Items.Count > 0 then
    begin
      FComboModelos.ItemIndex := IdxSel;
      CarregarModelo(PtrInt(FComboModelos.Items.Objects[IdxSel]));
    end;
    PopularGridModelos(FEdtBuscaModelos.Text);
  finally
    FCarregando := False;
  end;
end;

procedure TfrmNotaRecibo.CarregarModelo(NotaId: Int64);
var
  Q: TZQuery;
  Conn: TZConnection;
  I: Integer;
begin
  if NotaId <> FModeloAtual.Id then
  begin
    SetLength(FMarcados, 0);
    FDadoAlterado := False;
  end;
  Conn := Conexao;
  if not Assigned(Conn) then Exit;

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := 'SELECT * FROM nota WHERE id = :id';
    Q.ParamByName('id').AsLargeInt := NotaId;
    Q.Open;
    if Q.EOF then Exit;

    FModeloAtual.Id := Q.FieldByName('id').AsLargeInt;
    FModeloAtual.Nome := Q.FieldByName('nome').AsString;
    FModeloAtual.Texto := Q.FieldByName('texto').AsString;
    if Q.FindField('orientacao') <> nil then
      FModeloAtual.Orientacao := UpperCase(Trim(Q.FieldByName('orientacao').AsString))
    else
      FModeloAtual.Orientacao := 'V';
    if (FModeloAtual.Orientacao <> 'H') and (FModeloAtual.Orientacao <> 'HORIZONTAL') and
       (FModeloAtual.Orientacao <> 'PAISAGEM') then
      FModeloAtual.Orientacao := 'V'
    else
      FModeloAtual.Orientacao := 'H';
    FModeloAtual.DtCad := Q.FieldByName('dtcad').AsString;
    for I := 1 to 20 do
      FModeloAtual.Rotulos[I] := Trim(Q.FieldByName(Format('rotulo%.2d', [I])).AsString);
  finally
    Q.Free;
  end;

  Caption := 'Modelo: ' + FModeloAtual.Nome + ' — Gerador de Recibos A4';
  FCarregando := True;
  try
    FEditorHtml.Lines.Text := FModeloAtual.Texto;
    if SameText(FModeloAtual.Orientacao, 'H') then
      FComboOrientacao.ItemIndex := 1
    else
      FComboOrientacao.ItemIndex := 0;
    AtualizarCamposMascara;
    AtualizarBotoesTags;
    AtualizarColunasECamposDados;
  finally
    FCarregando := False;
  end;

  CarregarDadosModelo(FEdtBuscaDados.Text);
  AtualizarPrevia;
end;

procedure TfrmNotaRecibo.SalvarModeloAtual;
var
  Q: TZQuery;
  Conn: TZConnection;
  SQL: string;
  I: Integer;
begin
  if FModeloAtual.Id <= 0 then Exit;
  Conn := Conexao;
  if not Assigned(Conn) then Exit;

  FModeloAtual.Texto := FEditorHtml.Lines.Text;
  if FComboOrientacao.ItemIndex = 1 then
    FModeloAtual.Orientacao := 'H'
  else
    FModeloAtual.Orientacao := 'V';
  for I := 1 to 20 do
    FModeloAtual.Rotulos[I] := Trim(FEditsRotulos[I].Text);

  SQL := 'UPDATE nota SET nome = :nome, texto = :texto, orientacao = :orientacao';
  for I := 1 to 20 do
    SQL := SQL + Format(', rotulo%.2d = :r%d', [I, I]);
  SQL := SQL + ' WHERE id = :id';

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := SQL;
    Q.ParamByName('nome').AsString := FModeloAtual.Nome;
    Q.ParamByName('texto').AsString := FModeloAtual.Texto;
    Q.ParamByName('orientacao').AsString := FModeloAtual.Orientacao;
    for I := 1 to 20 do
      Q.ParamByName('r' + IntToStr(I)).AsString := FModeloAtual.Rotulos[I];
    Q.ParamByName('id').AsLargeInt := FModeloAtual.Id;
    Q.ExecSQL;
  finally
    Q.Free;
  end;

  AtualizarBotoesTags;
  AtualizarColunasECamposDados;
  CarregarDadosModelo(FEdtBuscaDados.Text);
  AtualizarPrevia;
  PopularGridModelos(FEdtBuscaModelos.Text);
end;

procedure TfrmNotaRecibo.CriarNovoModelo;
var
  Nome: string;
  Q: TZQuery;
  Conn: TZConnection;
  NovoId: Int64;
begin
  Nome := InputBox('Novo Modelo', 'Nome do novo modelo de recibo/documento:', 'Novo Recibo');
  Nome := Trim(Nome);
  if Nome = '' then Exit;

  Conn := Conexao;
  if not Assigned(Conn) then Exit;

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := 'INSERT INTO nota (nome, texto, dtcad) VALUES (:nome, :texto, :dt)';
    Q.ParamByName('nome').AsString := Nome;
    Q.ParamByName('texto').AsString := '<center><h2>' + Nome + '</h2></center><hr/><p>Digite o texto aqui e insira os rótulos.</p>';
    Q.ParamByName('dt').AsString := AgoraISO;
    Q.ExecSQL;

    Q.SQL.Text := 'SELECT last_insert_rowid() AS id';
    Q.Open;
    NovoId := Q.FieldByName('id').AsLargeInt;
  finally
    Q.Free;
  end;

  CarregarListaModelos(NovoId);
end;

procedure TfrmNotaRecibo.RenomearModeloAtual;
var
  NovoNome: string;
begin
  if FModeloAtual.Id <= 0 then Exit;
  NovoNome := InputBox('Renomear Modelo', 'Novo nome do modelo:', FModeloAtual.Nome);
  NovoNome := Trim(NovoNome);
  if (NovoNome = '') or (NovoNome = FModeloAtual.Nome) then Exit;

  FModeloAtual.Nome := NovoNome;
  SalvarModeloAtual;
  CarregarListaModelos(FModeloAtual.Id);
end;

procedure TfrmNotaRecibo.ExcluirModeloAtual;
var
  Q: TZQuery;
  Conn: TZConnection;
begin
  if FModeloAtual.Id <= 0 then Exit;
  if MessageDlg('Confirmar exclusão',
    'Excluir o modelo "' + FModeloAtual.Nome + '" e todos os seus registros de dados?',
    mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;

  Conn := Conexao;
  if not Assigned(Conn) then Exit;

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := 'DELETE FROM nota_dados WHERE nota_id = :id';
    Q.ParamByName('id').AsLargeInt := FModeloAtual.Id;
    Q.ExecSQL;

    Q.SQL.Text := 'DELETE FROM nota WHERE id = :id';
    Q.ParamByName('id').AsLargeInt := FModeloAtual.Id;
    Q.ExecSQL;
  finally
    Q.Free;
  end;

  GarantirModeloInicial;
  CarregarListaModelos(0);
end;

procedure TfrmNotaRecibo.AtualizarBotoesTags;
var
  I: Integer;
  Btn: TButton;
  Lbl: TLabel;
begin
  while FFlowTags.ControlCount > 0 do
    FFlowTags.Controls[0].Free;

  Lbl := TLabel.Create(FFlowTags);
  Lbl.Parent := FFlowTags;
  Lbl.Caption := ' Inserir Tag do Rótulo: ';
  Lbl.Font.Style := [fsBold];

  for I := 1 to 20 do
  begin
    if Trim(FModeloAtual.Rotulos[I]) = '' then
      Continue;
    Btn := TButton.Create(FFlowTags);
    Btn.Parent := FFlowTags;
    Btn.AutoSize := True;
    Btn.Height := 24;
    Btn.Caption := '[' + Trim(FModeloAtual.Rotulos[I]) + ']';
    Btn.Tag := I;
    Btn.OnClick := @BtnCampoRotuloClick;
  end;
end;

procedure TfrmNotaRecibo.AtualizarCamposMascara;
var
  I: Integer;
begin
  for I := 1 to 20 do
    FEditsRotulos[I].Text := FModeloAtual.Rotulos[I];
end;

procedure TfrmNotaRecibo.AtualizarColunasECamposDados;
var
  I, Y, Visiveis: Integer;
  TemRotulo: Boolean;
begin
  TemRotulo := False;
  for I := 1 to 20 do
    if Trim(FModeloAtual.Rotulos[I]) <> '' then
      TemRotulo := True;

  Y := 12;
  Visiveis := 0;
  for I := 1 to 20 do
  begin
    if (not TemRotulo) or (Trim(FModeloAtual.Rotulos[I]) <> '') then
    begin
      if Trim(FModeloAtual.Rotulos[I]) <> '' then
        FLblsCamposDados[I].Caption := FModeloAtual.Rotulos[I] + Format(' (coluna%.2d)', [I])
      else
        FLblsCamposDados[I].Caption := Format('Campo %.2d (coluna%.2d)', [I, I]);

      FLblsCamposDados[I].Visible := True;
      FEditsCamposDados[I].Visible := True;
      FLblsCamposDados[I].Top := Y;
      FEditsCamposDados[I].Top := Y + 18;
      Inc(Y, 50);
      Inc(Visiveis);
    end
    else
    begin
      FLblsCamposDados[I].Visible := False;
      FEditsCamposDados[I].Visible := False;
    end;
  end;
  if Visiveis = 0 then
    FLblStatusDado.Caption := 'Defina os rótulos na aba Máscara de Campos.';
end;

procedure TfrmNotaRecibo.CarregarDadosModelo(const Filtro: string = ''; SelecionarId: Int64 = 0);
var
  Q: TZQuery;
  Conn: TZConnection;
  ColMap: array of Integer;
  I, C, Lin, NCols, Total, IdxSel: Integer;
  TemRotulo, PassaFiltro, CarregandoAnt: Boolean;
  Busca, TextoLinha: string;
  D: TDadoNota;
begin
  Conn := Conexao;
  if not Assigned(Conn) then Exit;

  SetLength(FDados, 0);
  Total := 0;
  Busca := UTF8LowerCase(Trim(Filtro));

  TemRotulo := False;
  for I := 1 to 20 do
    if Trim(FModeloAtual.Rotulos[I]) <> '' then
      TemRotulo := True;

  SetLength(ColMap, 0);
  for I := 1 to 20 do
  begin
    if (not TemRotulo) or (Trim(FModeloAtual.Rotulos[I]) <> '') then
    begin
      NCols := Length(ColMap);
      SetLength(ColMap, NCols + 1);
      ColMap[NCols] := I;
    end;
  end;

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := 'SELECT * FROM nota_dados WHERE nota_id = :nid ORDER BY id DESC';
    Q.ParamByName('nid').AsLargeInt := FModeloAtual.Id;
    Q.Open;

    while not Q.EOF do
    begin
      Inc(Total);
      D.Id := Q.FieldByName('id').AsLargeInt;
      D.NotaId := Q.FieldByName('nota_id').AsLargeInt;
      D.DtCad := Q.FieldByName('dtcad').AsString;
      TextoLinha := '';
      for I := 1 to 20 do
      begin
        D.Colunas[I] := Q.FieldByName(Format('coluna%.2d', [I])).AsString;
        TextoLinha := TextoLinha + ' ' + D.Colunas[I];
      end;

      PassaFiltro := (Busca = '') or (Pos(Busca, UTF8LowerCase(TextoLinha)) > 0);
      if PassaFiltro then
      begin
        Lin := Length(FDados);
        SetLength(FDados, Lin + 1);
        FDados[Lin] := D;
      end;
      Q.Next;
    end;
  finally
    Q.Free;
  end;

  CarregandoAnt := FCarregando;
  FCarregando := True;
  try
  FGridDados.ColCount := 3 + Length(ColMap);
  FGridDados.RowCount := Max(2, Length(FDados) + 1);
  FGridDados.Cells[0, 0] := '';
  FGridDados.ColWidths[0] := 30;
  FGridDados.Cells[1, 0] := 'ID';
  FGridDados.ColWidths[1] := 48;

  for C := 0 to High(ColMap) do
  begin
    I := ColMap[C];
    if Trim(FModeloAtual.Rotulos[I]) <> '' then
      FGridDados.Cells[C + 2, 0] := FModeloAtual.Rotulos[I]
    else
      FGridDados.Cells[C + 2, 0] := Format('Coluna %.2d', [I]);
    FGridDados.ColWidths[C + 2] := 130;
  end;
  FGridDados.Cells[Length(ColMap) + 2, 0] := 'Cadastro';
  FGridDados.ColWidths[Length(ColMap) + 2] := 130;

  if Length(FDados) = 0 then
  begin
    for C := 0 to FGridDados.ColCount - 1 do
      FGridDados.Cells[C, 1] := '';
    LimparFormularioDado;
  end
  else
  begin
    for Lin := 0 to High(FDados) do
    begin
      FGridDados.Cells[0, Lin + 1] := '';
      FGridDados.Cells[1, Lin + 1] := IntToStr(FDados[Lin].Id);
      for C := 0 to High(ColMap) do
        FGridDados.Cells[C + 2, Lin + 1] := FDados[Lin].Colunas[ColMap[C]];
      FGridDados.Cells[Length(ColMap) + 2, Lin + 1] := FDados[Lin].DtCad;
    end;
    IdxSel := 0;
    if SelecionarId > 0 then
      for Lin := 0 to High(FDados) do
        if FDados[Lin].Id = SelecionarId then
        begin
          IdxSel := Lin;
          Break;
        end;
    FGridDados.Row := IdxSel + 1;
    PreencherFormularioDado(FDados[IdxSel]);
  end;
  finally
    FCarregando := CarregandoAnt;
  end;
  FGridDados.Invalidate;

  if Busca <> '' then
    FStatusDados.Panels[0].Text := TrFmt('%d de %d registro(s)', [Length(FDados), Total])
  else
    FStatusDados.Panels[0].Text := TrFmt('%d registro(s)', [Total]);
  FTotalDados := Total;
  AtualizarEstadoDados;
end;

procedure TfrmNotaRecibo.LimparFormularioDado;
var
  I: Integer;
  CarregandoAnt: Boolean;
begin
  FRegistroSelecionadoId := 0;
  FRegistroDtCad := '';
  CarregandoAnt := FCarregando;
  FCarregando := True;
  try
    for I := 1 to 20 do
      FEditsCamposDados[I].Text := '';
  finally
    FCarregando := CarregandoAnt;
  end;
  FDadoAlterado := False;
  AtualizarEstadoDados;
end;

procedure TfrmNotaRecibo.PreencherFormularioDado(const D: TDadoNota);
var
  I: Integer;
  CarregandoAnt: Boolean;
begin
  FRegistroSelecionadoId := D.Id;
  FRegistroDtCad := D.DtCad;
  CarregandoAnt := FCarregando;
  FCarregando := True;
  try
    for I := 1 to 20 do
      FEditsCamposDados[I].Text := D.Colunas[I];
  finally
    FCarregando := CarregandoAnt;
  end;
  FDadoAlterado := False;
  AtualizarEstadoDados;
end;

function TfrmNotaRecibo.ObterDadoAtualOuVazio: TDadoNota;
var
  I: Integer;
begin
  Result.Id := FRegistroSelecionadoId;
  Result.NotaId := FModeloAtual.Id;
  Result.DtCad := '';
  for I := 1 to 20 do
    Result.Colunas[I] := FEditsCamposDados[I].Text;
end;

procedure TfrmNotaRecibo.EnvolverSelecaoHtml(const TagAbre, TagFecha: string);
var
  SelStart, SelLen: Integer;
  Texto, Sel, NovoTexto: string;
begin
  SelStart := FEditorHtml.SelStart;
  SelLen := FEditorHtml.SelLength;
  Texto := FEditorHtml.Text;

  if SelLen > 0 then
  begin
    Sel := FEditorHtml.SelText;
    NovoTexto := TagAbre + Sel + TagFecha;
    FEditorHtml.SelText := NovoTexto;
  end
  else
  begin
    NovoTexto := TagAbre + TagFecha;
    FEditorHtml.SelText := NovoTexto;
    FEditorHtml.SelStart := SelStart + Length(TagAbre);
  end;
  FEditorHtml.SetFocus;
  AtualizarPrevia;
end;

procedure TfrmNotaRecibo.InserirNoCursorHtml(const Texto: string);
begin
  FEditorHtml.SelText := Texto;
  FEditorHtml.SetFocus;
  AtualizarPrevia;
end;

type
  TDialogoImagemHelper = class(TObject)
  public
    EdtSrc: TEdit;
    procedure ProcurarClick(Sender: TObject);
  end;

procedure TDialogoImagemHelper.ProcurarClick(Sender: TObject);
var
  Dlg: TOpenPictureDialog;
begin
  Dlg := TOpenPictureDialog.Create(nil);
  try
    Dlg.Title := 'Selecionar imagem local';
    if EscolherImagem(Dlg) then
      EdtSrc.Text := Dlg.FileName;
  finally
    Dlg.Free;
  end;
end;

procedure TfrmNotaRecibo.InserirTagImagemDialog;
var
  Frm: TForm;
  LblSrc, LblW, LblH: TLabel;
  EdtSrc: TEdit;
  BtnProc, BtnOk, BtnCancel: TButton;
  SpW, SpH: TSpinEdit;
  Helper: TDialogoImagemHelper;
  TagImg: string;
begin
  Frm := TForm.CreateNew(Self);
  Helper := TDialogoImagemHelper.Create;
  try
    Frm.Caption := 'Inserir Imagem (Local ou URL Externa)';
    Frm.Width := 520;
    Frm.Height := 215;
    Frm.Position := poOwnerFormCenter;
    Frm.BorderStyle := bsDialog;

    LblSrc := TLabel.Create(Frm);
    LblSrc.Parent := Frm;
    LblSrc.Left := 16;
    LblSrc.Top := 16;
    LblSrc.Caption := 'Caminho local, URL (http/https) ou tag [Campo]:';

    EdtSrc := TEdit.Create(Frm);
    EdtSrc.Parent := Frm;
    EdtSrc.Left := 16;
    EdtSrc.Top := 36;
    EdtSrc.Width := 386;
    Helper.EdtSrc := EdtSrc;

    BtnProc := TButton.Create(Frm);
    BtnProc.Parent := Frm;
    BtnProc.Left := 410;
    BtnProc.Top := 34;
    BtnProc.Width := 90;
    BtnProc.Height := 26;
    BtnProc.Caption := 'Procurar...';
    BtnProc.OnClick := @Helper.ProcurarClick;

    LblW := TLabel.Create(Frm);
    LblW.Parent := Frm;
    LblW.Left := 16;
    LblW.Top := 82;
    LblW.Caption := 'Largura (px):';

    SpW := TSpinEdit.Create(Frm);
    SpW.Parent := Frm;
    SpW.Left := 16;
    SpW.Top := 102;
    SpW.Width := 120;
    SpW.MinValue := 20;
    SpW.MaxValue := 1200;
    SpW.Value := 220;

    LblH := TLabel.Create(Frm);
    LblH.Parent := Frm;
    LblH.Left := 170;
    LblH.Top := 82;
    LblH.Caption := 'Altura (px, 0 = proporcional):';

    SpH := TSpinEdit.Create(Frm);
    SpH.Parent := Frm;
    SpH.Left := 170;
    SpH.Top := 102;
    SpH.Width := 120;
    SpH.MinValue := 0;
    SpH.MaxValue := 1600;
    SpH.Value := 0;

    BtnOk := TButton.Create(Frm);
    BtnOk.Parent := Frm;
    BtnOk.Left := 304;
    BtnOk.Top := 156;
    BtnOk.Width := 94;
    BtnOk.Height := 30;
    BtnOk.Caption := 'Inserir';
    BtnOk.ModalResult := mrOk;
    BtnOk.Default := True;

    BtnCancel := TButton.Create(Frm);
    BtnCancel.Parent := Frm;
    BtnCancel.Left := 406;
    BtnCancel.Top := 156;
    BtnCancel.Width := 94;
    BtnCancel.Height := 30;
    BtnCancel.Caption := 'Cancelar';
    BtnCancel.ModalResult := mrCancel;
    BtnCancel.Cancel := True;

    if (Frm.ShowModal = mrOk) and (Trim(EdtSrc.Text) <> '') then
    begin
      if SpH.Value > 0 then
        TagImg := Format('<img src="%s" width="%d" height="%d" />',
          [Trim(EdtSrc.Text), SpW.Value, SpH.Value])
      else
        TagImg := Format('<img src="%s" width="%d" />',
          [Trim(EdtSrc.Text), SpW.Value]);
      InserirNoCursorHtml(TagImg);
    end;
  finally
    Helper.Free;
    Frm.Free;
  end;
end;

function TfrmNotaRecibo.OrientacaoPaisagem: Boolean;
begin
  Result := SameText(FModeloAtual.Orientacao, 'H') or
    (Assigned(FComboOrientacao) and (FComboOrientacao.ItemIndex = 1));
end;

procedure TfrmNotaRecibo.DimensoesPaginaAtual(out LargPx, AltPx: Integer);
begin
  if OrientacaoPaisagem then
  begin
    LargPx := A4_ALTURA_PX;
    AltPx := A4_LARGURA_PX;
  end
  else
  begin
    LargPx := A4_LARGURA_PX;
    AltPx := A4_ALTURA_PX;
  end;
end;

procedure TfrmNotaRecibo.AtualizarPrevia;
var
  Dado: TDadoNota;
  HtmlFinal, OrientStr: string;
  Paginas: TFPList;
  LargPx, AltPx: Integer;
begin
  Dado := ObterDadoAtualOuVazio;
  if OrientacaoPaisagem then
    OrientStr := Tr('Horizontal')
  else
    OrientStr := Tr('Vertical');

  if Dado.Id > 0 then
    FLblInfoPrevia.Caption := Format(' Prévia visual A4 %s (com dados do registro #%d)', [OrientStr, Dado.Id])
  else
    FLblInfoPrevia.Caption := Format(' Prévia visual A4 %s (tags de exemplo)', [OrientStr]);

  if OrientacaoPaisagem then
  begin
    FImgPrevia.Width := 735;
    FImgPrevia.Height := 520;
  end
  else
  begin
    FImgPrevia.Width := 520;
    FImgPrevia.Height := 735;
  end;

  DimensoesPaginaAtual(LargPx, AltPx);
  HtmlFinal := SubstituirTagsNota(FEditorHtml.Lines.Text, FModeloAtual, Dado, True);
  Paginas := RenderizarHtmlPaginas(HtmlFinal, LargPx, AltPx, A4_MARGEM_PX, A4_FONTE_PX);
  try
    if Paginas.Count > 0 then
      FImgPrevia.Picture.Bitmap.Assign(TBitmap(Paginas[0]));
  finally
    LiberarPaginasBitmap(Paginas);
  end;
end;

procedure TfrmNotaRecibo.ComboModelosChange(Sender: TObject);
var
  NotaId: Int64;
begin
  if FCarregando or (FComboModelos.ItemIndex < 0) then Exit;
  NotaId := PtrInt(FComboModelos.Items.Objects[FComboModelos.ItemIndex]);
  CarregarModelo(NotaId);
end;

procedure TfrmNotaRecibo.ComboOrientacaoChange(Sender: TObject);
begin
  if FCarregando then Exit;
  if FComboOrientacao.ItemIndex = 1 then
    FModeloAtual.Orientacao := 'H'
  else
    FModeloAtual.Orientacao := 'V';
  AtualizarPrevia;
end;

procedure TfrmNotaRecibo.BtnNovoModeloClick(Sender: TObject);
begin
  CriarNovoModelo;
end;

procedure TfrmNotaRecibo.BtnSalvarModeloClick(Sender: TObject);
begin
  SalvarModeloAtual;
  ShowMessage('Modelo "' + FModeloAtual.Nome + '" salvo com sucesso.');
end;

procedure TfrmNotaRecibo.BtnRenomearModeloClick(Sender: TObject);
begin
  RenomearModeloAtual;
end;

procedure TfrmNotaRecibo.BtnExcluirModeloClick(Sender: TObject);
begin
  ExcluirModeloAtual;
end;

procedure TfrmNotaRecibo.BtnNovaJanelaClick(Sender: TObject);
var
  Nova: TfrmNotaRecibo;
begin
  Nova := TfrmNotaRecibo.CreateComModelo(Application, FModeloAtual.Id);
  Nova.Show;
end;

procedure TfrmNotaRecibo.BtnPreviaA4Click(Sender: TObject);
var
  Dado: TDadoNota;
  HtmlFinal: string;
  Paginas: TFPList;
  LargPx, AltPx: Integer;
begin
  Dado := ObterDadoAtualOuVazio;
  DimensoesPaginaAtual(LargPx, AltPx);
  HtmlFinal := SubstituirTagsNota(FEditorHtml.Lines.Text, FModeloAtual, Dado, True);
  Paginas := RenderizarHtmlPaginas(HtmlFinal, LargPx, AltPx, A4_MARGEM_PX, A4_FONTE_PX);
  try
    ImprimirPaginasFortes(Self, Paginas, FModeloAtual.Nome, True, OrientacaoPaisagem);
  finally
    LiberarPaginasBitmap(Paginas);
  end;
end;

procedure TfrmNotaRecibo.BtnImprimirA4Click(Sender: TObject);
var
  Dado: TDadoNota;
  HtmlFinal: string;
  Paginas: TFPList;
  LargPx, AltPx: Integer;
begin
  Dado := ObterDadoAtualOuVazio;
  DimensoesPaginaAtual(LargPx, AltPx);
  HtmlFinal := SubstituirTagsNota(FEditorHtml.Lines.Text, FModeloAtual, Dado, True);
  Paginas := RenderizarHtmlPaginas(HtmlFinal, LargPx, AltPx, A4_MARGEM_PX, A4_FONTE_PX);
  try
    ImprimirPaginasFortes(Self, Paginas, FModeloAtual.Nome, False, OrientacaoPaisagem);
  finally
    LiberarPaginasBitmap(Paginas);
  end;
end;

procedure TfrmNotaRecibo.BtnTagHtmlClick(Sender: TObject);
begin
  case TComponent(Sender).Tag of
    0: EnvolverSelecaoHtml('<b>', '</b>');
    1: EnvolverSelecaoHtml('<i>', '</i>');
    2: EnvolverSelecaoHtml('<u>', '</u>');
    3: EnvolverSelecaoHtml('<h1>', '</h1>');
    4: EnvolverSelecaoHtml('<h2>', '</h2>');
    5: EnvolverSelecaoHtml('<h3>', '</h3>');
    6: EnvolverSelecaoHtml('<p>', '</p>');
    7: InserirNoCursorHtml('<br/>');
    8: EnvolverSelecaoHtml('<center>', '</center>');
    9: EnvolverSelecaoHtml('<right>', '</right>');
    10: InserirNoCursorHtml('<hr/>' + LineEnding);
    11: EnvolverSelecaoHtml('<ul><li>', '</li></ul>');
    12: InserirTagImagemDialog;
  end;
end;

procedure TfrmNotaRecibo.BtnCampoRotuloClick(Sender: TObject);
var
  Idx: Integer;
begin
  Idx := TComponent(Sender).Tag;
  if (Idx >= 1) and (Idx <= 20) and (Trim(FModeloAtual.Rotulos[Idx]) <> '') then
    InserirNoCursorHtml('[' + Trim(FModeloAtual.Rotulos[Idx]) + ']');
end;

procedure TfrmNotaRecibo.EditorHtmlChange(Sender: TObject);
begin
  if not FCarregando then
    AtualizarPrevia;
end;

procedure TfrmNotaRecibo.BtnSalvarMascaraClick(Sender: TObject);
begin
  SalvarModeloAtual;
  ShowMessage('Máscara de rótulos salva e tags atualizadas.');
end;

procedure TfrmNotaRecibo.EdtBuscaDadosChange(Sender: TObject);
begin
  CarregarDadosModelo(FEdtBuscaDados.Text);
end;

procedure TfrmNotaRecibo.AtualizarEstadoDados;
var
  I, Visiveis: Integer;
  Titulo: string;
begin
  if not Assigned(FStatusDados) then Exit;

  if FRegistroSelecionadoId > 0 then
  begin
    Titulo := TrFmt('Editando registro #%d', [FRegistroSelecionadoId]);
    if FDadoAlterado then
      FLblSubStatusDado.Caption := Tr('Alterações não salvas — clique em Salvar ou Cancelar')
    else
      FLblSubStatusDado.Caption := TrFmt('Cadastrado em %s', [FRegistroDtCad]);
  end
  else
  begin
    Titulo := Tr('Novo registro');
    FLblSubStatusDado.Caption := Tr('Preencha os campos e clique em Salvar (máx. 255 caracteres por campo)');
  end;
  if FDadoAlterado then
    Titulo := Titulo + ' *';
  FLblStatusDado.Caption := Titulo;

  Visiveis := 0;
  for I := 1 to 20 do
    if FEditsCamposDados[I].Visible then
      Inc(Visiveis);
  if Visiveis = 0 then
    FLblSubStatusDado.Caption := Tr('Defina os rótulos na aba Máscara de Campos.');

  FBtnSalvarDado.Enabled := FDadoAlterado;
  FBtnSalvarForm.Enabled := FDadoAlterado;
  FBtnCancelarDado.Enabled := FDadoAlterado;
  FBtnCancelarForm.Enabled := FDadoAlterado;
  FBtnExcluirDado.Enabled := FRegistroSelecionadoId > 0;
  FBtnDuplicarDado.Enabled := FRegistroSelecionadoId > 0;
  FBtnImprimirTodos.Enabled := Length(FDados) > 0;
  FBtnExportarCsv.Enabled := FTotalDados > 0;
  FBtnExcluirTodosDados.Enabled := FTotalDados > 0;

  if Length(FMarcados) > 0 then
    FBtnImprimirSel.Caption := TrFmt('Imprimir Marcados (%d)', [Length(FMarcados)])
  else
    FBtnImprimirSel.Caption := Tr('Imprimir Marcados');
  FStatusDados.Panels[1].Text := TrFmt('%d marcado(s) para imprimir', [Length(FMarcados)]);
end;

function TfrmNotaRecibo.EstaMarcado(Id: Int64): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to High(FMarcados) do
    if FMarcados[I] = Id then
      Exit(True);
end;

procedure TfrmNotaRecibo.DefinirMarca(Id: Int64; Marcar: Boolean);
var
  I, N: Integer;
begin
  if Id <= 0 then Exit;
  for I := 0 to High(FMarcados) do
    if FMarcados[I] = Id then
    begin
      if not Marcar then
      begin
        N := High(FMarcados);
        FMarcados[I] := FMarcados[N];
        SetLength(FMarcados, N);
      end;
      Exit;
    end;
  if Marcar then
  begin
    N := Length(FMarcados);
    SetLength(FMarcados, N + 1);
    FMarcados[N] := Id;
  end;
end;

procedure TfrmNotaRecibo.MarcarVisiveis(Marcar: Boolean);
var
  I: Integer;
begin
  for I := 0 to High(FDados) do
    DefinirMarca(FDados[I].Id, Marcar);
  FGridDados.Invalidate;
  AtualizarEstadoDados;
end;

function TfrmNotaRecibo.ConfirmarDescartarAlteracoes: Boolean;
begin
  Result := (not FDadoAlterado) or
    (MessageDlg(Tr('Alterações não salvas'),
      Tr('O registro atual tem alterações que não foram salvas.') + LineEnding +
      Tr('Deseja descartar essas alterações?'),
      mtConfirmation, [mbYes, mbNo], 0) = mrYes);
end;

{ Busca no banco todos os registros marcados (mesmo os que estão ocultos
  pelo filtro de pesquisa), na ordem de cadastro. }
function TfrmNotaRecibo.ObterDadosMarcados: TDadosNotaArray;
var
  Q: TZQuery;
  D: TDadoNota;
  I, N: Integer;
begin
  SetLength(Result, 0);
  if (Length(FMarcados) = 0) or (FModeloAtual.Id <= 0) or not Assigned(Conexao) then Exit;
  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conexao;
    Q.SQL.Text := 'SELECT * FROM nota_dados WHERE nota_id = :nid ORDER BY id';
    Q.ParamByName('nid').AsLargeInt := FModeloAtual.Id;
    Q.Open;
    while not Q.EOF do
    begin
      D.Id := Q.FieldByName('id').AsLargeInt;
      if EstaMarcado(D.Id) then
      begin
        D.NotaId := Q.FieldByName('nota_id').AsLargeInt;
        D.DtCad := Q.FieldByName('dtcad').AsString;
        for I := 1 to 20 do
          D.Colunas[I] := Q.FieldByName(Format('coluna%.2d', [I])).AsString;
        N := Length(Result);
        SetLength(Result, N + 1);
        Result[N] := D;
      end;
      Q.Next;
    end;
  finally
    Q.Free;
  end;
end;

procedure TfrmNotaRecibo.ImprimirListaDados(const Lista: TDadosNotaArray; const Titulo: string);
var
  TodasPaginas, PaginasReg: TFPList;
  I, J, LargPx, AltPx: Integer;
  HtmlFinal: string;
begin
  if Length(Lista) = 0 then
  begin
    ShowMessage(Tr('Não há registros para imprimir.'));
    Exit;
  end;

  DimensoesPaginaAtual(LargPx, AltPx);
  TodasPaginas := TFPList.Create;
  try
    for I := 0 to High(Lista) do
    begin
      HtmlFinal := SubstituirTagsNota(FEditorHtml.Lines.Text, FModeloAtual, Lista[I], False);
      PaginasReg := RenderizarHtmlPaginas(HtmlFinal, LargPx, AltPx, A4_MARGEM_PX, A4_FONTE_PX);
      try
        for J := 0 to PaginasReg.Count - 1 do
          TodasPaginas.Add(PaginasReg[J]);
      finally
        PaginasReg.Free; { Os bitmaps foram transferidos para TodasPaginas }
      end;
    end;
    ImprimirPaginasFortes(Self, TodasPaginas, Titulo, True, OrientacaoPaisagem);
  finally
    LiberarPaginasBitmap(TodasPaginas);
  end;
end;

procedure TfrmNotaRecibo.BtnImprimirTodosClick(Sender: TObject);
begin
  if Length(FDados) = 0 then
  begin
    ShowMessage(Tr('Não há registros cadastrados para imprimir.'));
    Exit;
  end;
  ImprimirListaDados(FDados, FModeloAtual.Nome + ' (Lote)');
end;

procedure TfrmNotaRecibo.BtnImprimirMarcadosClick(Sender: TObject);
var
  Lista: TDadosNotaArray;
begin
  if Length(FMarcados) = 0 then
  begin
    { Sem marcações: imprime o registro que está no formulário }
    BtnPreviaA4Click(Sender);
    Exit;
  end;
  Lista := ObterDadosMarcados;
  if Length(Lista) = 0 then
  begin
    SetLength(FMarcados, 0);
    FGridDados.Invalidate;
    AtualizarEstadoDados;
    ShowMessage(Tr('Os registros marcados não existem mais. Marque novamente na lista.'));
    Exit;
  end;
  ImprimirListaDados(Lista, TrFmt('%s (%d marcados)', [FModeloAtual.Nome, Length(Lista)]));
end;

procedure TfrmNotaRecibo.BtnMarcarTodosClick(Sender: TObject);
begin
  MarcarVisiveis(True);
end;

procedure TfrmNotaRecibo.BtnDesmarcarTodosClick(Sender: TObject);
begin
  SetLength(FMarcados, 0);
  FGridDados.Invalidate;
  AtualizarEstadoDados;
end;

procedure TfrmNotaRecibo.EditCampoDadoChange(Sender: TObject);
begin
  if FCarregando then Exit;
  if not FDadoAlterado then
  begin
    FDadoAlterado := True;
    AtualizarEstadoDados;
  end;
end;

procedure TfrmNotaRecibo.GridDadosDrawCell(Sender: TObject; aCol, aRow: Integer;
  aRect: TRect; aState: TGridDrawState);
var
  Cx, Cy, Lado: Integer;
  Caixa: TRect;
  Marcado: Boolean;
  I: Integer;
begin
  if aCol <> 0 then Exit;
  if aRow = 0 then
  begin
    { Cabeçalho: marcado quando todos os registros exibidos estão marcados }
    Marcado := Length(FDados) > 0;
    for I := 0 to High(FDados) do
      if not EstaMarcado(FDados[I].Id) then
      begin
        Marcado := False;
        Break;
      end;
  end
  else if (aRow - 1) <= High(FDados) then
    Marcado := EstaMarcado(FDados[aRow - 1].Id)
  else
    Exit;

  Lado := 14;
  Cx := (aRect.Left + aRect.Right) div 2;
  Cy := (aRect.Top + aRect.Bottom) div 2;
  Caixa := Rect(Cx - Lado div 2, Cy - Lado div 2, Cx + Lado div 2, Cy + Lado div 2);
  with FGridDados.Canvas do
  begin
    Pen.Width := 1;
    Pen.Color := clGray;
    Brush.Style := bsSolid;
    if Marcado then
      Brush.Color := $00D77800
    else
      Brush.Color := clWindow;
    Rectangle(Caixa);
    if Marcado then
    begin
      Pen.Color := clWhite;
      Pen.Width := 2;
      MoveTo(Caixa.Left + 3, Cy);
      LineTo(Cx - 1, Caixa.Bottom - 4);
      LineTo(Caixa.Right - 3, Caixa.Top + 3);
      Pen.Width := 1;
    end;
  end;
end;

procedure TfrmNotaRecibo.GridDadosMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  ACol, ARow, I: Integer;
  TodosMarcados: Boolean;
begin
  if Button <> mbLeft then Exit;
  FGridDados.MouseToCell(X, Y, ACol, ARow);
  if ACol <> 0 then Exit;
  if ARow = 0 then
  begin
    TodosMarcados := Length(FDados) > 0;
    for I := 0 to High(FDados) do
      if not EstaMarcado(FDados[I].Id) then
      begin
        TodosMarcados := False;
        Break;
      end;
    MarcarVisiveis(not TodosMarcados);
  end
  else if (ARow >= 1) and (ARow - 1 <= High(FDados)) then
  begin
    DefinirMarca(FDados[ARow - 1].Id, not EstaMarcado(FDados[ARow - 1].Id));
    FGridDados.Invalidate;
    AtualizarEstadoDados;
  end;
end;

procedure TfrmNotaRecibo.GridDadosSelectCell(Sender: TObject; aCol, aRow: Integer;
  var CanSelect: Boolean);
var
  Idx: Integer;
begin
  if FCarregando then Exit;
  Idx := aRow - 1;
  if (Idx >= 0) and (Idx < Length(FDados)) then
  begin
    if FDados[Idx].Id = FRegistroSelecionadoId then Exit;
    if not ConfirmarDescartarAlteracoes then
    begin
      CanSelect := False;
      Exit;
    end;
    PreencherFormularioDado(FDados[Idx]);
    AtualizarPrevia;
  end;
end;

procedure TfrmNotaRecibo.BtnNovoDadoClick(Sender: TObject);
var
  Idx: Integer;
begin
  if not ConfirmarDescartarAlteracoes then Exit;
  LimparFormularioDado;
  AtualizarPrevia;
  for Idx := 1 to 20 do
    if FEditsCamposDados[Idx].Visible and FEditsCamposDados[Idx].CanFocus then
    begin
      FEditsCamposDados[Idx].SetFocus;
      Break;
    end;
end;

function TfrmNotaRecibo.ValidarModeloParaDados: Boolean;
begin
  Result := (FModeloAtual.Id > 0) and Assigned(Conexao);
  if not Result then
    ShowMessage(Tr('Selecione ou crie um modelo antes de trabalhar com os registros.'));
end;

function TfrmNotaRecibo.ContarDadosModelo: Integer;
var
  Q: TZQuery;
begin
  Result := 0;
  if (FModeloAtual.Id <= 0) or not Assigned(Conexao) then Exit;
  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conexao;
    Q.SQL.Text := 'SELECT COUNT(*) AS qtd FROM nota_dados WHERE nota_id = :nid';
    Q.ParamByName('nid').AsLargeInt := FModeloAtual.Id;
    Q.Open;
    Result := Q.FieldByName('qtd').AsInteger;
  finally
    Q.Free;
  end;
end;

{ Exclui somente os registros do modelo atual. Os dados dos demais modelos
  permanecem intactos. }
function TfrmNotaRecibo.ExcluirDadosDoModelo(Conn: TZConnection): Integer;
var
  Q: TZQuery;
begin
  Result := 0;
  if FModeloAtual.Id <= 0 then Exit;
  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := 'DELETE FROM nota_dados WHERE nota_id = :nid';
    Q.ParamByName('nid').AsLargeInt := FModeloAtual.Id;
    Q.ExecSQL;
    Result := Q.RowsAffected;
  finally
    Q.Free;
  end;
end;

procedure TfrmNotaRecibo.InserirDado(Conn: TZConnection; const Valores: array of string);
var
  Q: TZQuery;
  SQL: string;
  I: Integer;
begin
  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    SQL := 'INSERT INTO nota_dados (nota_id';
    for I := 1 to 20 do
      SQL := SQL + Format(', coluna%.2d', [I]);
    SQL := SQL + ', dtcad) VALUES (:nid';
    for I := 1 to 20 do
      SQL := SQL + Format(', :c%d', [I]);
    SQL := SQL + ', :dt)';
    Q.SQL.Text := SQL;
    Q.ParamByName('nid').AsLargeInt := FModeloAtual.Id;
    Q.ParamByName('dt').AsString := AgoraISO;
    for I := 1 to 20 do
      if I - 1 <= High(Valores) then
        Q.ParamByName('c' + IntToStr(I)).AsString := UTF8Copy(Valores[I - 1], 1, 255)
      else
        Q.ParamByName('c' + IntToStr(I)).AsString := '';
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

procedure TfrmNotaRecibo.BtnSalvarDadoClick(Sender: TObject);
var
  Q: TZQuery;
  Conn: TZConnection;
  SQL: string;
  I: Integer;
  Valores: array[0..19] of string;
  TemConteudo: Boolean;
  IdSalvo: Int64;
begin
  if not ValidarModeloParaDados then Exit;
  Conn := Conexao;

  TemConteudo := False;
  for I := 1 to 20 do
  begin
    Valores[I - 1] := FEditsCamposDados[I].Text;
    if Trim(Valores[I - 1]) <> '' then
      TemConteudo := True;
  end;
  if not TemConteudo then
  begin
    ShowMessage(Tr('Preencha pelo menos um campo antes de salvar o registro.'));
    Exit;
  end;

  IdSalvo := FRegistroSelecionadoId;
  if FRegistroSelecionadoId <= 0 then
  begin
    InserirDado(Conn, Valores);
    Q := TZQuery.Create(nil);
    try
      Q.Connection := Conn;
      Q.SQL.Text := 'SELECT last_insert_rowid() AS novo_id';
      Q.Open;
      IdSalvo := Q.FieldByName('novo_id').AsLargeInt;
    finally
      Q.Free;
    end;
  end
  else
  begin
    Q := TZQuery.Create(nil);
    try
      Q.Connection := Conn;
      SQL := 'UPDATE nota_dados SET ';
      for I := 1 to 20 do
      begin
        if I > 1 then SQL := SQL + ', ';
        SQL := SQL + Format('coluna%.2d = :c%d', [I, I]);
      end;
      SQL := SQL + ' WHERE id = :id AND nota_id = :nid';
      Q.SQL.Text := SQL;
      Q.ParamByName('id').AsLargeInt := FRegistroSelecionadoId;
      Q.ParamByName('nid').AsLargeInt := FModeloAtual.Id;
      for I := 1 to 20 do
        Q.ParamByName('c' + IntToStr(I)).AsString := Valores[I - 1];
      Q.ExecSQL;
    finally
      Q.Free;
    end;
  end;

  CarregarDadosModelo(FEdtBuscaDados.Text, IdSalvo);
  AtualizarPrevia;
end;

procedure TfrmNotaRecibo.BtnExcluirDadoClick(Sender: TObject);
var
  Q: TZQuery;
  Conn: TZConnection;
begin
  if FRegistroSelecionadoId <= 0 then
  begin
    ShowMessage(Tr('Selecione na lista o registro que deseja excluir.'));
    Exit;
  end;
  if MessageDlg(Tr('Confirmar exclusão'),
    TrFmt('Excluir o registro #%d?', [FRegistroSelecionadoId]),
    mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;

  Conn := Conexao;
  if not Assigned(Conn) then Exit;

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := 'DELETE FROM nota_dados WHERE id = :id AND nota_id = :nid';
    Q.ParamByName('id').AsLargeInt := FRegistroSelecionadoId;
    Q.ParamByName('nid').AsLargeInt := FModeloAtual.Id;
    Q.ExecSQL;
  finally
    Q.Free;
  end;

  CarregarDadosModelo(FEdtBuscaDados.Text);
  AtualizarPrevia;
end;

procedure TfrmNotaRecibo.BtnDuplicarDadoClick(Sender: TObject);
var
  IdOrigem: Int64;
begin
  if not ValidarModeloParaDados then Exit;
  IdOrigem := FRegistroSelecionadoId;
  if IdOrigem <= 0 then
  begin
    ShowMessage(Tr('Selecione na lista o registro que deseja duplicar.'));
    Exit;
  end;
  { Mantém os valores na tela, mas passa a tratar como registro novo }
  FRegistroSelecionadoId := 0;
  FRegistroDtCad := '';
  FDadoAlterado := True;
  AtualizarEstadoDados;
  FLblSubStatusDado.Caption := TrFmt('Cópia do registro #%d — ajuste os campos e clique em Salvar', [IdOrigem]);
  if FEditsCamposDados[1].CanFocus then
    FEditsCamposDados[1].SetFocus;
end;

procedure TfrmNotaRecibo.BtnCancelarDadoClick(Sender: TObject);
var
  I: Integer;
begin
  FDadoAlterado := False;
  if FRegistroSelecionadoId > 0 then
  begin
    for I := 0 to High(FDados) do
      if FDados[I].Id = FRegistroSelecionadoId then
      begin
        PreencherFormularioDado(FDados[I]);
        Break;
      end;
  end
  else
    LimparFormularioDado;
  AtualizarPrevia;
end;

procedure TfrmNotaRecibo.BtnExcluirTodosDadosClick(Sender: TObject);
var
  Qtd: Integer;
begin
  if not ValidarModeloParaDados then Exit;
  Qtd := ContarDadosModelo;
  if Qtd = 0 then
  begin
    ShowMessage(Tr('Este modelo não possui registros.'));
    Exit;
  end;
  if MessageDlg(Tr('Confirmar exclusão'),
    TrFmt('Excluir TODOS os %d registro(s) do modelo "%s"?', [Qtd, FModeloAtual.Nome]) +
      LineEnding + LineEnding + Tr('Os registros dos outros modelos não serão alterados.') +
      LineEnding + Tr('Esta operação não pode ser desfeita.'),
    mtWarning, [mbYes, mbNo], 0, mbNo) <> mrYes then
    Exit;

  ExcluirDadosDoModelo(Conexao);
  CarregarDadosModelo(FEdtBuscaDados.Text);
  AtualizarPrevia;
end;

procedure TfrmNotaRecibo.TabDadosKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if ssCtrl in Shift then
  begin
    case Key of
      VK_S: begin BtnSalvarDadoClick(Sender); Key := 0; end;
      VK_N: begin BtnNovoDadoClick(Sender); Key := 0; end;
      VK_D: begin BtnDuplicarDadoClick(Sender); Key := 0; end;
    end;
  end
  else if (Key = VK_DELETE) and (Sender = FGridDados) then
  begin
    BtnExcluirDadoClick(Sender);
    Key := 0;
  end
  else if Key = VK_ESCAPE then
  begin
    BtnCancelarDadoClick(Sender);
    Key := 0;
  end;
end;

{ ---------- CSV ---------- }

function CsvEscapar(const Valor: string; Delim: Char): string;
begin
  if (Pos(Delim, Valor) > 0) or (Pos('"', Valor) > 0) or
     (Pos(#10, Valor) > 0) or (Pos(#13, Valor) > 0) or
     (Valor <> Trim(Valor)) then
    Result := '"' + StringReplace(Valor, '"', '""', [rfReplaceAll]) + '"'
  else
    Result := Valor;
end;

function CsvDetectarDelimitador(const Texto: string): Char;
var
  I, NPv, NVg, NTab: Integer;
  EmAspas: Boolean;
begin
  NPv := 0; NVg := 0; NTab := 0;
  EmAspas := False;
  for I := 1 to Length(Texto) do
  begin
    case Texto[I] of
      '"': EmAspas := not EmAspas;
      ';': if not EmAspas then Inc(NPv);
      ',': if not EmAspas then Inc(NVg);
      #9:  if not EmAspas then Inc(NTab);
      #10, #13: if not EmAspas then Break;
    end;
  end;
  if (NTab > NPv) and (NTab > NVg) then
    Result := #9
  else if NVg > NPv then
    Result := ','
  else
    Result := ';';
end;

{ Lê o CSV inteiro respeitando aspas (inclusive quebras de linha dentro de
  campos entre aspas). Cada linha vira um TStringList em Linhas. }
procedure CsvLerTexto(const Texto: string; Delim: Char; Linhas: TFPList);
var
  I, N: Integer;
  Campo: string;
  Linha: TStringList;
  EmAspas, LinhaTemAlgo: Boolean;
  Ch: Char;

  procedure FecharCampo;
  begin
    Linha.Add(Campo);
    Campo := '';
  end;

  procedure FecharLinha;
  var
    J: Integer;
    Vazia: Boolean;
  begin
    FecharCampo;
    Vazia := True;
    for J := 0 to Linha.Count - 1 do
      if Trim(Linha[J]) <> '' then
      begin
        Vazia := False;
        Break;
      end;
    if Vazia and not LinhaTemAlgo then
      Linha.Free
    else
      Linhas.Add(Linha);
    Linha := TStringList.Create;
    LinhaTemAlgo := False;
  end;

begin
  N := Length(Texto);
  I := 1;
  if Copy(Texto, 1, 3) = #$EF#$BB#$BF then
    I := 4;
  Campo := '';
  EmAspas := False;
  LinhaTemAlgo := False;
  Linha := TStringList.Create;
  try
    while I <= N do
    begin
      Ch := Texto[I];
      if EmAspas then
      begin
        if Ch = '"' then
        begin
          if (I < N) and (Texto[I + 1] = '"') then
          begin
            Campo := Campo + '"';
            Inc(I);
          end
          else
            EmAspas := False;
        end
        else
          Campo := Campo + Ch;
      end
      else if Ch = '"' then
      begin
        EmAspas := True;
        LinhaTemAlgo := True;
      end
      else if Ch = Delim then
        FecharCampo
      else if (Ch = #13) or (Ch = #10) then
      begin
        if (Ch = #13) and (I < N) and (Texto[I + 1] = #10) then
          Inc(I);
        FecharLinha;
      end
      else
        Campo := Campo + Ch;
      Inc(I);
    end;
    if (Campo <> '') or (Linha.Count > 0) or LinhaTemAlgo then
      FecharLinha;
  finally
    Linha.Free;
  end;
end;

function NormalizarCabecalho(const S: string): string;
begin
  Result := UTF8LowerCase(Trim(S));
  Result := StringReplace(Result, ' ', '', [rfReplaceAll]);
  Result := StringReplace(Result, '_', '', [rfReplaceAll]);
end;

procedure TfrmNotaRecibo.ExportarDadosCsv;
const
  DELIM = ';';
var
  Q: TZQuery;
  Dlg: TSaveDialog;
  Usada: array[1..20] of Boolean;
  Linhas: array of array[1..20] of string;
  Saida: TStringList;
  I, N: Integer;
  Linha, Arquivo, NomeSugerido: string;
  Primeiro: Boolean;
  Fs: TFileStream;
  Conteudo: string;
begin
  if not ValidarModeloParaDados then Exit;

  { Lê todos os registros do modelo (ignora o filtro de busca da tela) }
  SetLength(Linhas, 0);
  for I := 1 to 20 do
    Usada[I] := Trim(FModeloAtual.Rotulos[I]) <> '';
  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conexao;
    Q.SQL.Text := 'SELECT * FROM nota_dados WHERE nota_id = :nid ORDER BY id';
    Q.ParamByName('nid').AsLargeInt := FModeloAtual.Id;
    Q.Open;
    while not Q.EOF do
    begin
      N := Length(Linhas);
      SetLength(Linhas, N + 1);
      for I := 1 to 20 do
      begin
        Linhas[N][I] := Q.FieldByName(Format('coluna%.2d', [I])).AsString;
        if Linhas[N][I] <> '' then
          Usada[I] := True;
      end;
      Q.Next;
    end;
  finally
    Q.Free;
  end;

  if Length(Linhas) = 0 then
  begin
    ShowMessage(Tr('Este modelo não possui registros para exportar.'));
    Exit;
  end;

  NomeSugerido := Trim(FModeloAtual.Nome);
  for I := 1 to Length(NomeSugerido) do
    if NomeSugerido[I] in ['\', '/', ':', '*', '?', '"', '<', '>', '|'] then
      NomeSugerido[I] := '_';
  if NomeSugerido = '' then
    NomeSugerido := 'registros';

  Dlg := TSaveDialog.Create(nil);
  try
    Dlg.Title := Tr('Exportar registros do modelo para CSV');
    Dlg.Filter := 'Arquivo CSV (*.csv)|*.csv|Todos os arquivos (*.*)|*.*';
    Dlg.DefaultExt := 'csv';
    Dlg.FileName := NomeSugerido + '.csv';
    Dlg.Options := Dlg.Options + [ofOverwritePrompt, ofPathMustExist];
    if not Dlg.Execute then Exit;
    Arquivo := Dlg.FileName;
  finally
    Dlg.Free;
  end;

  if MessageDlg(Tr('Confirmar exportação'),
    TrFmt('Exportar %d registro(s) do modelo "%s" para:', [Length(Linhas), FModeloAtual.Nome]) +
      LineEnding + Arquivo + LineEnding + LineEnding +
      Tr('Se o arquivo já existir, o conteúdo anterior será substituído.'),
    mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;

  Saida := TStringList.Create;
  try
    Linha := '';
    Primeiro := True;
    for I := 1 to 20 do
      if Usada[I] then
      begin
        if not Primeiro then Linha := Linha + DELIM;
        if Trim(FModeloAtual.Rotulos[I]) <> '' then
          Linha := Linha + CsvEscapar(Trim(FModeloAtual.Rotulos[I]), DELIM)
        else
          Linha := Linha + Format('coluna%.2d', [I]);
        Primeiro := False;
      end;
    Saida.Add(Linha);

    for N := 0 to High(Linhas) do
    begin
      Linha := '';
      Primeiro := True;
      for I := 1 to 20 do
        if Usada[I] then
        begin
          if not Primeiro then Linha := Linha + DELIM;
          Linha := Linha + CsvEscapar(Linhas[N][I], DELIM);
          Primeiro := False;
        end;
      Saida.Add(Linha);
    end;

    { UTF-8 com BOM para o Excel abrir os acentos corretamente }
    Saida.LineBreak := #13#10;
    Conteudo := #$EF#$BB#$BF + Saida.Text;
    Fs := TFileStream.Create(Arquivo, fmCreate);
    try
      if Length(Conteudo) > 0 then
        Fs.WriteBuffer(Conteudo[1], Length(Conteudo));
    finally
      Fs.Free;
    end;
  finally
    Saida.Free;
  end;

  if MessageDlg(Tr('Exportação concluída'),
    TrFmt('%d registro(s) exportado(s) para:', [Length(Linhas)]) + LineEnding + Arquivo +
      LineEnding + LineEnding +
      TrFmt('Deseja LIMPAR agora os registros do modelo "%s" no banco?', [FModeloAtual.Nome]) +
      LineEnding + Tr('(Somente este modelo. Os outros modelos não são alterados.)'),
    mtConfirmation, [mbYes, mbNo], 0, mbNo) = mrYes then
  begin
    ExcluirDadosDoModelo(Conexao);
    CarregarDadosModelo(FEdtBuscaDados.Text);
    AtualizarPrevia;
  end;
end;

procedure TfrmNotaRecibo.ImportarDadosCsv;
var
  Dlg: TOpenDialog;
  Arquivo, Texto, Cab: string;
  Fs: TFileStream;
  Linhas: TFPList;
  Linha: TStringList;
  Delim: Char;
  Mapa: array of Integer; { posição no CSV -> coluna 1..20 (0 = ignorar) }
  I, J, K, Inicio, Mapeadas, Atuais, Importados, Removidos: Integer;
  Valores: array[0..19] of string;
  Conn: TZConnection;
  EmTransacao, TemConteudo: Boolean;
begin
  if not ValidarModeloParaDados then Exit;
  Conn := Conexao;

  Dlg := TOpenDialog.Create(nil);
  try
    Dlg.Title := Tr('Importar registros CSV para o modelo');
    Dlg.Filter := 'Arquivo CSV (*.csv;*.txt)|*.csv;*.txt|Todos os arquivos (*.*)|*.*';
    Dlg.Options := Dlg.Options + [ofFileMustExist];
    if not Dlg.Execute then Exit;
    Arquivo := Dlg.FileName;
  finally
    Dlg.Free;
  end;

  Fs := TFileStream.Create(Arquivo, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Texto, Fs.Size);
    if Fs.Size > 0 then
      Fs.ReadBuffer(Texto[1], Fs.Size);
  finally
    Fs.Free;
  end;
  { Arquivos salvos em ANSI (Windows-1252) são convertidos para UTF-8 }
  if (Texto <> '') and (FindInvalidUTF8Codepoint(PChar(Texto), Length(Texto)) >= 0) then
    Texto := WinCPToUTF8(Texto);

  Linhas := TFPList.Create;
  try
    Delim := CsvDetectarDelimitador(Texto);
    CsvLerTexto(Texto, Delim, Linhas);
    if Linhas.Count = 0 then
    begin
      ShowMessage(Tr('O arquivo não contém registros.'));
      Exit;
    end;

    { Verifica se a primeira linha é cabeçalho: nomes "colunaNN" ou rótulos do modelo }
    Linha := TStringList(Linhas[0]);
    SetLength(Mapa, Linha.Count);
    Mapeadas := 0;
    for J := 0 to Linha.Count - 1 do
    begin
      Mapa[J] := 0;
      Cab := NormalizarCabecalho(Linha[J]);
      for K := 1 to 20 do
        if (Cab = Format('coluna%.2d', [K])) or (Cab = 'coluna' + IntToStr(K)) or
           ((Trim(FModeloAtual.Rotulos[K]) <> '') and
            (Cab = NormalizarCabecalho(FModeloAtual.Rotulos[K]))) then
        begin
          Mapa[J] := K;
          Inc(Mapeadas);
          Break;
        end;
    end;

    if Mapeadas > 0 then
      Inicio := 1
    else
    begin
      { Sem cabeçalho reconhecido: cada posição vai para a coluna de mesmo
        número (1ª -> coluna01, 2ª -> coluna02, ...) }
      Inicio := 0;
      SetLength(Mapa, 20);
      for J := 0 to 19 do
        Mapa[J] := J + 1;
    end;

    if Linhas.Count - Inicio <= 0 then
    begin
      ShowMessage(Tr('O arquivo só tem o cabeçalho, nenhum registro para importar.'));
      Exit;
    end;

    Atuais := ContarDadosModelo;
    if MessageDlg(Tr('Confirmar importação'),
      TrFmt('Importar %d registro(s) do arquivo:', [Linhas.Count - Inicio]) + LineEnding +
        Arquivo + LineEnding + LineEnding +
        TrFmt('ATENÇÃO: os %d registro(s) atuais do modelo "%s" serão APAGADOS antes da importação.',
          [Atuais, FModeloAtual.Nome]) + LineEnding +
        Tr('Os registros dos outros modelos não serão alterados.') + LineEnding + LineEnding +
        Tr('Deseja continuar?'),
      mtWarning, [mbYes, mbNo], 0, mbNo) <> mrYes then
      Exit;

    Importados := 0;
    EmTransacao := not Conn.InTransaction;
    if EmTransacao then
      Conn.StartTransaction;
    try
      Removidos := ExcluirDadosDoModelo(Conn);
      for I := Inicio to Linhas.Count - 1 do
      begin
        Linha := TStringList(Linhas[I]);
        for K := 0 to 19 do
          Valores[K] := '';
        TemConteudo := False;
        for J := 0 to Linha.Count - 1 do
          if (J <= High(Mapa)) and (Mapa[J] > 0) then
          begin
            Valores[Mapa[J] - 1] := Trim(Linha[J]);
            if Valores[Mapa[J] - 1] <> '' then
              TemConteudo := True;
          end;
        if not TemConteudo then
          Continue;
        InserirDado(Conn, Valores);
        Inc(Importados);
      end;
      if EmTransacao then
        Conn.Commit;
    except
      on E: Exception do
      begin
        if EmTransacao then
          Conn.Rollback;
        MessageDlg(Tr('Erro na importação'),
          Tr('A importação foi cancelada e os dados anteriores do modelo foram mantidos.') +
          LineEnding + LineEnding + E.Message, mtError, [mbOK], 0);
        Exit;
      end;
    end;
  finally
    for I := 0 to Linhas.Count - 1 do
      TObject(Linhas[I]).Free;
    Linhas.Free;
  end;

  FEdtBuscaDados.Text := '';
  CarregarDadosModelo('');
  AtualizarPrevia;
  ShowMessage(TrFmt('Importação concluída: %d registro(s) importado(s), %d registro(s) anterior(es) removido(s).',
    [Importados, Removidos]));
end;

{ Copia do banco-modelo do idioma atual (db\etiqueta_<idioma>.db instalado com
  o programa) os modelos que ainda não existem no banco do usuário, junto com
  o registro de exemplo de cada um. Nada do que já existe é alterado. }
procedure TfrmNotaRecibo.ImportarModelosPadrao;
var
  Conn: TZConnection;
  Q, Q2: TZQuery;
  Tpl, Lista, SQLCols, SQLDados: string;
  Ids: array of Int64;
  I, N, Adicionados: Integer;
  NovoId: Int64;
begin
  Conn := Conexao;
  if not Assigned(Conn) then Exit;

  Tpl := fdmBase.FindTemplateDatabase(IdiomaAtual);
  if (Tpl = '') or not FileExists(Tpl) then
  begin
    ShowMessage(Tr('Não foi encontrado o banco de modelos padrão (pasta db do programa).'));
    Exit;
  end;
  if SameText(ExpandFileName(Tpl), ExpandFileName(Conn.Database)) then
  begin
    ShowMessage(Tr('O programa já está usando o banco de modelos padrão.'));
    Exit;
  end;

  SQLCols := 'nome, texto';
  for I := 1 to 20 do
    SQLCols := SQLCols + Format(', rotulo%.2d', [I]);
  SQLDados := '';
  for I := 1 to 20 do
  begin
    if I > 1 then SQLDados := SQLDados + ', ';
    SQLDados := SQLDados + Format('coluna%.2d', [I]);
  end;

  Adicionados := 0;
  Q := TZQuery.Create(nil);
  Q2 := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q2.Connection := Conn;
    Q.SQL.Text := 'ATTACH DATABASE ''' + StringReplace(Tpl, '''', '''''', [rfReplaceAll]) + ''' AS tpl';
    Q.ExecSQL;
    try
      Q.SQL.Text := 'SELECT id, nome FROM tpl.nota ' +
        'WHERE nome NOT IN (SELECT nome FROM main.nota) ORDER BY id';
      Q.Open;
      SetLength(Ids, 0);
      Lista := '';
      while not Q.EOF do
      begin
        N := Length(Ids);
        SetLength(Ids, N + 1);
        Ids[N] := Q.FieldByName('id').AsLargeInt;
        Lista := Lista + '  • ' + Q.FieldByName('nome').AsString + LineEnding;
        Q.Next;
      end;
      Q.Close;

      if Length(Ids) = 0 then
      begin
        ShowMessage(Tr('Todos os modelos padrão já estão no seu banco.'));
        Exit;
      end;

      if MessageDlg(Tr('Adicionar Modelos Padrão'),
        TrFmt('Os seguintes %d modelo(s) serão adicionados ao seu banco:', [Length(Ids)]) +
        LineEnding + LineEnding + Lista + LineEnding +
        Tr('Os modelos e registros que você já tem não serão alterados. Continuar?'),
        mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
        Exit;

      for I := 0 to High(Ids) do
      begin
        Q.SQL.Text := 'INSERT INTO main.nota (' + SQLCols + ', dtcad) SELECT ' + SQLCols +
          ', :dt FROM tpl.nota WHERE id = :id';
        Q.ParamByName('dt').AsString := AgoraISO;
        Q.ParamByName('id').AsLargeInt := Ids[I];
        Q.ExecSQL;

        Q2.SQL.Text := 'SELECT last_insert_rowid() AS novo_id';
        Q2.Open;
        NovoId := Q2.FieldByName('novo_id').AsLargeInt;
        Q2.Close;

        Q.SQL.Text := 'INSERT INTO main.nota_dados (nota_id, ' + SQLDados + ', dtcad) SELECT :nid, ' +
          SQLDados + ', :dt FROM tpl.nota_dados WHERE nota_id = :id ORDER BY id';
        Q.ParamByName('nid').AsLargeInt := NovoId;
        Q.ParamByName('dt').AsString := AgoraISO;
        Q.ParamByName('id').AsLargeInt := Ids[I];
        Q.ExecSQL;
        Inc(Adicionados);
      end;
    finally
      Q.Close;
      Q.SQL.Text := 'DETACH DATABASE tpl';
      try
        Q.ExecSQL;
      except
        { ignora: o banco anexado é liberado ao fechar a conexão }
      end;
    end;
  finally
    Q2.Free;
    Q.Free;
  end;

  if Adicionados > 0 then
  begin
    CarregarListaModelos(FModeloAtual.Id);
    ShowMessage(TrFmt('%d modelo(s) padrão adicionado(s).', [Adicionados]));
  end;
end;

procedure TfrmNotaRecibo.BtnModelosPadraoClick(Sender: TObject);
begin
  ImportarModelosPadrao;
end;

procedure TfrmNotaRecibo.BtnExportarCsvClick(Sender: TObject);
begin
  ExportarDadosCsv;
end;

procedure TfrmNotaRecibo.BtnImportarCsvClick(Sender: TObject);
begin
  ImportarDadosCsv;
end;

procedure TfrmNotaRecibo.PopularGridModelos(const Filtro: string = '');
var
  Q: TZQuery;
  Conn: TZConnection;
  Busca, RotulosStr, R: string;
  I, N, Lin, SelRow: Integer;
  Item: TModeloResumo;
begin
  Conn := Conexao;
  if not Assigned(Conn) then Exit;

  SetLength(FModelosLista, 0);
  Busca := UTF8LowerCase(Trim(Filtro));

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text :=
      'SELECT n.*, (SELECT COUNT(*) FROM nota_dados d WHERE d.nota_id = n.id) AS qtd_dados ' +
      'FROM nota n ORDER BY n.nome, n.id';
    Q.Open;
    while not Q.EOF do
    begin
      RotulosStr := '';
      for I := 1 to 20 do
      begin
        R := Trim(Q.FieldByName(Format('rotulo%.2d', [I])).AsString);
        if R <> '' then
        begin
          if RotulosStr <> '' then RotulosStr := RotulosStr + ', ';
          RotulosStr := RotulosStr + '[' + R + ']';
        end;
      end;

      Item.Id := Q.FieldByName('id').AsLargeInt;
      Item.Nome := Q.FieldByName('nome').AsString;
      Item.RotulosResumo := RotulosStr;
      Item.QtdDados := Q.FieldByName('qtd_dados').AsInteger;
      Item.DtCad := Q.FieldByName('dtcad').AsString;

      if (Busca = '') or
         (Pos(Busca, UTF8LowerCase(Item.Nome + ' ' + Item.RotulosResumo)) > 0) then
      begin
        N := Length(FModelosLista);
        SetLength(FModelosLista, N + 1);
        FModelosLista[N] := Item;
      end;
      Q.Next;
    end;
  finally
    Q.Free;
  end;

  FGridModelos.RowCount := Max(2, Length(FModelosLista) + 1);
  if Length(FModelosLista) = 0 then
  begin
    for I := 0 to 4 do
      FGridModelos.Cells[I, 1] := '';
    Exit;
  end;

  SelRow := 1;
  for Lin := 0 to High(FModelosLista) do
  begin
    FGridModelos.Cells[0, Lin + 1] := IntToStr(FModelosLista[Lin].Id);
    FGridModelos.Cells[1, Lin + 1] := FModelosLista[Lin].Nome;
    FGridModelos.Cells[2, Lin + 1] := FModelosLista[Lin].RotulosResumo;
    FGridModelos.Cells[3, Lin + 1] := IntToStr(FModelosLista[Lin].QtdDados);
    FGridModelos.Cells[4, Lin + 1] := FModelosLista[Lin].DtCad;
    if FModelosLista[Lin].Id = FModeloAtual.Id then
      SelRow := Lin + 1;
  end;
  FGridModelos.Row := SelRow;
end;

procedure TfrmNotaRecibo.SelecionarModeloDaLinhaGrid(RowIdx: Integer);
var
  Idx, I: Integer;
  NotaId: Int64;
begin
  Idx := RowIdx - 1;
  if (Idx < 0) or (Idx >= Length(FModelosLista)) then Exit;
  NotaId := FModelosLista[Idx].Id;
  if NotaId = FModeloAtual.Id then Exit;

  FCarregando := True;
  try
    for I := 0 to FComboModelos.Items.Count - 1 do
    begin
      if PtrInt(FComboModelos.Items.Objects[I]) = NotaId then
      begin
        FComboModelos.ItemIndex := I;
        Break;
      end;
    end;
    CarregarModelo(NotaId);
  finally
    FCarregando := False;
  end;
end;

procedure TfrmNotaRecibo.EdtBuscaModelosChange(Sender: TObject);
begin
  PopularGridModelos(FEdtBuscaModelos.Text);
end;

procedure TfrmNotaRecibo.GridModelosSelectCell(Sender: TObject; aCol, aRow: Integer;
  var CanSelect: Boolean);
begin
  if not FCarregando then
    SelecionarModeloDaLinhaGrid(aRow);
end;

procedure TfrmNotaRecibo.GridModelosDblClick(Sender: TObject);
begin
  SelecionarModeloDaLinhaGrid(FGridModelos.Row);
  FPaginas.ActivePage := FTabEditor;
end;

procedure TfrmNotaRecibo.BtnEditarModeloAba0Click(Sender: TObject);
begin
  SelecionarModeloDaLinhaGrid(FGridModelos.Row);
  FPaginas.ActivePage := FTabEditor;
end;

procedure TfrmNotaRecibo.BtnSelecionarDadosAba0Click(Sender: TObject);
begin
  SelecionarModeloDaLinhaGrid(FGridModelos.Row);
  FPaginas.ActivePage := FTabDados;
end;

end.
