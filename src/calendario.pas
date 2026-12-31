unit calendario;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, DateUtils, DB, Forms, Controls, Graphics, Dialogs,
  StdCtrls, ExtCtrls, ComCtrls, Grids, Spin, ExtDlgs, LCLIntf, LCLType, LazUTF8,
  ZDataset, ZConnection, dmbase, recibohtml, uIdioma;

type
  TEventoCalendario = record
    Id: Int64;
    Dia: Integer;
    Mes: Integer;
    Ano: Integer;
    Evento: string;
    Cor: string;
  end;

  { TfrmCalendario }
  TfrmCalendario = class(TForm)
  private
    FEventos: array of TEventoCalendario;
    FEventoSelId: Int64;
    FLogo: TPicture;
    FPapel: TPicture;
    FFundoValor: string;
    FFundoIdxAnterior: Integer;
    FAtualizando: Boolean;

    { Painel Esquerdo }
    FPainelEsq: TPanel;
    FPaginasEsq: TPageControl;
    FTabVisual: TTabSheet;
    FTabEventos: TTabSheet;

    { Aba Visual }
    FCbMes: TComboBox;
    FSpAno: TSpinEdit;
    FCbOrientacao: TComboBox;
    FEdtTitulo: TEdit;
    FEdtSubtitulo: TEdit;
    FCbFundo: TComboBox;
    FCbEfeito: TComboBox;
    FLblLogoInfo: TLabel;

    { Aba Eventos (CRUD) }
    FSpEvDia: TSpinEdit;
    FCbEvMes: TComboBox;
    FSpEvAno: TSpinEdit;
    FEdtEvento: TEdit;
    FCbEvCor: TComboBox;
    FChkFiltrarMes: TCheckBox;
    FLblEvStatus: TLabel;
    FGridEventos: TStringGrid;

    { Painel Direito - Previa e Acoes }
    FSplitPrincipal: TSplitter;
    FPainelDir: TPanel;
    FPainelTopoDir: TPanel;
    FScrollPrevia: TScrollBox;
    FImgPrevia: TImage;

    function Conexao: TZConnection;
    function PastaFundos: string;
    procedure ConstruirInterface;
    procedure ConstruirAbaVisual;
    procedure ConstruirAbaEventos;

    procedure AplicarFundoValor(const Valor: string);
    procedure CarregarEventos;
    procedure LimparFormularioEvento;
    procedure DesenharCalendario(B: TBitmap);
    procedure AtualizarPrevia(Sender: TObject);
    function EhPaisagem: Boolean;

    { Eventos UI }
    procedure MesAnoChange(Sender: TObject);
    procedure CbFundoChange(Sender: TObject);
    procedure BtnLogoClick(Sender: TObject);
    procedure BtnRemoverLogoClick(Sender: TObject);
    procedure BtnNovoEvClick(Sender: TObject);
    procedure BtnSalvarEvClick(Sender: TObject);
    procedure BtnExcluirEvClick(Sender: TObject);
    procedure ChkFiltrarMesChange(Sender: TObject);
    procedure GridEventosSelectCell(Sender: TObject; aCol, aRow: Integer; var CanSelect: Boolean);
    procedure BtnPreviaA4Click(Sender: TObject);
    procedure BtnImprimirA4Click(Sender: TObject);
    procedure BtnSalvarPngClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

implementation

uses imagemia;

const
  NomesMeses: array[1..12] of string = (
    'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
    'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'
  );
  NomesDias: array[0..6] of string = (
    'DOMINGO', 'SEGUNDA', 'TERÇA', 'QUARTA', 'QUINTA', 'SEXTA', 'SÁBADO'
  );
  ChavesFundoCal: array[1..14] of string = (
    'saude', 'logistica', 'empresa', 'teatro',
    'educacao', 'alimentacao', 'tecnologia', 'eventos', 'neutro',
    'gastronomia', 'oficina', 'ecologico', 'promocao', 'odonto'
  );
  NomesFundoCal: array[1..14] of string = (
    'Saúde', 'Logística', 'Empresa', 'Teatro',
    'Educação', 'Alimentação', 'Tecnologia', 'Eventos', 'Neutro',
    'Gastronomia / Café', 'Oficina / Indústria', 'Eco / Sustentável',
    'Promoção / Sazonal', 'Odonto / Estética'
  );
  IdxFundoEscolherCal = 15;

constructor TfrmCalendario.Create(AOwner: TComponent);
var
  Y, M, D: Word;
begin
  inherited CreateNew(AOwner);
  Caption := 'Calendário Empresarial A4';
  Width := 1180;
  Height := 760;
  Position := poScreenCenter;
  Font.Name := 'Segoe UI';
  Font.Size := 9;

  FLogo := TPicture.Create;
  FPapel := TPicture.Create;
  FFundoValor := '';
  FFundoIdxAnterior := 0;
  FEventoSelId := 0;

  DecodeDate(Date, Y, M, D);
  FAtualizando := True;
  ConstruirInterface;
  FCbMes.ItemIndex := M - 1;
  FSpAno.Value := Y;
  FSpEvDia.Value := D;
  FCbEvMes.ItemIndex := M - 1;
  FSpEvAno.Value := Y;
  AplicarFundoValor('empresa');
  FAtualizando := False;

  CarregarEventos;
  AtualizarPrevia(Self);
end;

destructor TfrmCalendario.Destroy;
begin
  FLogo.Free;
  FPapel.Free;
  inherited Destroy;
end;

function TfrmCalendario.Conexao: TZConnection;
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

function TfrmCalendario.PastaFundos: string;
begin
  Result := IncludeTrailingPathDelimiter(ExtractFilePath(Application.ExeName)) +
    'background' + PathDelim + 'fundos' + PathDelim;
  if not DirectoryExists(Result) then
    Result := ExpandFileName(ExtractFilePath(Application.ExeName) + '..' + PathDelim +
      'background' + PathDelim + 'fundos' + PathDelim);
end;

procedure TfrmCalendario.ConstruirInterface;
var
  BtnPrevia, BtnImp, BtnPng: TButton;
begin
  FPainelEsq := TPanel.Create(Self);
  FPainelEsq.Parent := Self;
  FPainelEsq.Align := alLeft;
  FPainelEsq.Width := 420;
  FPainelEsq.BevelOuter := bvNone;

  FPaginasEsq := TPageControl.Create(FPainelEsq);
  FPaginasEsq.Parent := FPainelEsq;
  FPaginasEsq.Align := alClient;

  FTabVisual := TTabSheet.Create(FPaginasEsq);
  FTabVisual.PageControl := FPaginasEsq;
  FTabVisual.Caption := '1. Visual & Empresa';

  FTabEventos := TTabSheet.Create(FPaginasEsq);
  FTabEventos.PageControl := FPaginasEsq;
  FTabEventos.Caption := '2. Eventos do Calendário';

  ConstruirAbaVisual;
  ConstruirAbaEventos;

  FSplitPrincipal := TSplitter.Create(Self);
  FSplitPrincipal.Parent := Self;
  FSplitPrincipal.Align := alLeft;
  FSplitPrincipal.Left := 421;
  FSplitPrincipal.Width := 6;

  FPainelDir := TPanel.Create(Self);
  FPainelDir.Parent := Self;
  FPainelDir.Align := alClient;
  FPainelDir.BevelOuter := bvNone;

  FPainelTopoDir := TPanel.Create(FPainelDir);
  FPainelTopoDir.Parent := FPainelDir;
  FPainelTopoDir.Align := alTop;
  FPainelTopoDir.Height := 46;
  FPainelTopoDir.BevelOuter := bvNone;
  FPainelTopoDir.Color := $00F4F4F4;

  BtnPrevia := TButton.Create(FPainelTopoDir);
  BtnPrevia.Parent := FPainelTopoDir;
  BtnPrevia.Left := 12;
  BtnPrevia.Top := 9;
  BtnPrevia.Width := 145;
  BtnPrevia.Height := 28;
  BtnPrevia.Caption := 'Prévia A4 (Report)';
  BtnPrevia.OnClick := @BtnPreviaA4Click;

  BtnImp := TButton.Create(FPainelTopoDir);
  BtnImp.Parent := FPainelTopoDir;
  BtnImp.Left := 165;
  BtnImp.Top := 9;
  BtnImp.Width := 125;
  BtnImp.Height := 28;
  BtnImp.Caption := 'Imprimir A4';
  BtnImp.OnClick := @BtnImprimirA4Click;

  BtnPng := TButton.Create(FPainelTopoDir);
  BtnPng.Parent := FPainelTopoDir;
  BtnPng.Left := 298;
  BtnPng.Top := 9;
  BtnPng.Width := 125;
  BtnPng.Height := 28;
  BtnPng.Caption := 'Salvar PNG';
  BtnPng.OnClick := @BtnSalvarPngClick;

  FScrollPrevia := TScrollBox.Create(FPainelDir);
  FScrollPrevia.Parent := FPainelDir;
  FScrollPrevia.Align := alClient;
  FScrollPrevia.Color := $00D8D8D8;

  FImgPrevia := TImage.Create(FScrollPrevia);
  FImgPrevia.Parent := FScrollPrevia;
  FImgPrevia.Left := 16;
  FImgPrevia.Top := 16;
  FImgPrevia.Width := 700;
  FImgPrevia.Height := 495;
  FImgPrevia.Proportional := True;
  FImgPrevia.Stretch := True;

  TraduzirFormulario(Self);
end;

procedure TfrmCalendario.ConstruirAbaVisual;
var
  Scroll: TScrollBox;
  I, Y: Integer;
  BtnLogo, BtnRem: TButton;

  procedure Lbl(const S: string);
  var L: TLabel;
  begin
    L := TLabel.Create(Scroll);
    L.Parent := Scroll;
    L.Left := 16;
    L.Top := Y;
    L.Caption := S;
    L.Font.Style := [fsBold];
    Inc(Y, 20);
  end;

begin
  Scroll := TScrollBox.Create(FTabVisual);
  Scroll.Parent := FTabVisual;
  Scroll.Align := alClient;
  Y := 14;

  Lbl('Mês e Ano para Impressão:');
  FCbMes := TComboBox.Create(Scroll);
  FCbMes.Parent := Scroll;
  FCbMes.Left := 16;
  FCbMes.Top := Y;
  FCbMes.Width := 220;
  FCbMes.Style := csDropDownList;
  for I := 1 to 12 do
    FCbMes.Items.Add(NomesMeses[I]);
  FCbMes.OnChange := @MesAnoChange;

  FSpAno := TSpinEdit.Create(Scroll);
  FSpAno.Parent := Scroll;
  FSpAno.Left := 246;
  FSpAno.Top := Y;
  FSpAno.Width := 110;
  FSpAno.MinValue := 2000;
  FSpAno.MaxValue := 2100;
  FSpAno.OnChange := @MesAnoChange;
  Inc(Y, 38);

  Lbl('Orientação da Folha A4:');
  FCbOrientacao := TComboBox.Create(Scroll);
  FCbOrientacao.Parent := Scroll;
  FCbOrientacao.Left := 16;
  FCbOrientacao.Top := Y;
  FCbOrientacao.Width := 340;
  FCbOrientacao.Style := csDropDownList;
  FCbOrientacao.Items.AddStrings([
    'Paisagem A4 (297 x 210 mm)',
    'Retrato A4 (210 x 297 mm)'
  ]);
  FCbOrientacao.ItemIndex := 0;
  FCbOrientacao.OnChange := @AtualizarPrevia;
  Inc(Y, 38);

  Lbl('Título / Nome da Empresa:');
  FEdtTitulo := TEdit.Create(Scroll);
  FEdtTitulo.Parent := Scroll;
  FEdtTitulo.Left := 16;
  FEdtTitulo.Top := Y;
  FEdtTitulo.Width := 340;
  FEdtTitulo.Text := 'MINHA EMPRESA';
  FEdtTitulo.OnChange := @AtualizarPrevia;
  Inc(Y, 38);

  Lbl('Subtítulo / Slogan:');
  FEdtSubtitulo := TEdit.Create(Scroll);
  FEdtSubtitulo.Parent := Scroll;
  FEdtSubtitulo.Left := 16;
  FEdtSubtitulo.Top := Y;
  FEdtSubtitulo.Width := 340;
  FEdtSubtitulo.Text := 'Calendário de Atividades e Eventos';
  FEdtSubtitulo.OnChange := @AtualizarPrevia;
  Inc(Y, 38);

  Lbl('Logo da Empresa:');
  BtnLogo := TButton.Create(Scroll);
  BtnLogo.Parent := Scroll;
  BtnLogo.Left := 16;
  BtnLogo.Top := Y;
  BtnLogo.Width := 160;
  BtnLogo.Height := 28;
  BtnLogo.Caption := 'Escolher logo...';
  BtnLogo.OnClick := @BtnLogoClick;

  BtnRem := TButton.Create(Scroll);
  BtnRem.Parent := Scroll;
  BtnRem.Left := 184;
  BtnRem.Top := Y;
  BtnRem.Width := 120;
  BtnRem.Height := 28;
  BtnRem.Caption := 'Remover logo';
  BtnRem.OnClick := @BtnRemoverLogoClick;
  Inc(Y, 32);

  FLblLogoInfo := TLabel.Create(Scroll);
  FLblLogoInfo.Parent := Scroll;
  FLblLogoInfo.Left := 16;
  FLblLogoInfo.Top := Y;
  FLblLogoInfo.Caption := 'Nenhum logo carregado.';
  Inc(Y, 26);

  Lbl('Background (Imagem de Fundo):');
  FCbFundo := TComboBox.Create(Scroll);
  FCbFundo.Parent := Scroll;
  FCbFundo.Left := 16;
  FCbFundo.Top := Y;
  FCbFundo.Width := 340;
  FCbFundo.Style := csDropDownList;
  FCbFundo.Items.Add('Nenhum (branco)');
  for I := Low(NomesFundoCal) to High(NomesFundoCal) do
    FCbFundo.Items.Add(NomesFundoCal[I]);
  FCbFundo.Items.Add('Escolher imagem...');
  FCbFundo.OnChange := @CbFundoChange;
  Inc(Y, 38);

  Lbl('Efeito Visual da Grade:');
  FCbEfeito := TComboBox.Create(Scroll);
  FCbEfeito.Parent := Scroll;
  FCbEfeito.Left := 16;
  FCbEfeito.Top := Y;
  FCbEfeito.Width := 340;
  FCbEfeito.Style := csDropDownList;
  FCbEfeito.Items.AddStrings([
    'Clássico (Grade Branca Nítida)',
    'Translúcido (Deixa o Background Aparecer)',
    'Moderno (Cabeçalho Colorido + Bordas)'
  ]);
  FCbEfeito.ItemIndex := 1;
  FCbEfeito.OnChange := @AtualizarPrevia;
end;

procedure TfrmCalendario.ConstruirAbaEventos;
var
  PainelForm: TPanel;
  I: Integer;
  L: TLabel;
  BtnNovo, BtnSalvar, BtnExcluir: TButton;
begin
  PainelForm := TPanel.Create(FTabEventos);
  PainelForm.Parent := FTabEventos;
  PainelForm.Align := alTop;
  PainelForm.Height := 210;
  PainelForm.BevelOuter := bvNone;

  FLblEvStatus := TLabel.Create(PainelForm);
  FLblEvStatus.Parent := PainelForm;
  FLblEvStatus.Left := 12;
  FLblEvStatus.Top := 10;
  FLblEvStatus.Caption := 'Novo Evento';
  FLblEvStatus.Font.Style := [fsBold];

  L := TLabel.Create(PainelForm);
  L.Parent := PainelForm;
  L.Left := 12;
  L.Top := 34;
  L.Caption := 'Dia / Mês / Ano:';

  FSpEvDia := TSpinEdit.Create(PainelForm);
  FSpEvDia.Parent := PainelForm;
  FSpEvDia.Left := 12;
  FSpEvDia.Top := 52;
  FSpEvDia.Width := 65;
  FSpEvDia.MinValue := 1;
  FSpEvDia.MaxValue := 31;

  FCbEvMes := TComboBox.Create(PainelForm);
  FCbEvMes.Parent := PainelForm;
  FCbEvMes.Left := 84;
  FCbEvMes.Top := 52;
  FCbEvMes.Width := 160;
  FCbEvMes.Style := csDropDownList;
  for I := 1 to 12 do
    FCbEvMes.Items.Add(NomesMeses[I]);

  FSpEvAno := TSpinEdit.Create(PainelForm);
  FSpEvAno.Parent := PainelForm;
  FSpEvAno.Left := 252;
  FSpEvAno.Top := 52;
  FSpEvAno.Width := 90;
  FSpEvAno.MinValue := 2000;
  FSpEvAno.MaxValue := 2100;

  L := TLabel.Create(PainelForm);
  L.Parent := PainelForm;
  L.Left := 12;
  L.Top := 84;
  L.Caption := 'Descrição do Evento:';

  FEdtEvento := TEdit.Create(PainelForm);
  FEdtEvento.Parent := PainelForm;
  FEdtEvento.Left := 12;
  FEdtEvento.Top := 102;
  FEdtEvento.Width := 375;
  FEdtEvento.MaxLength := 255;

  L := TLabel.Create(PainelForm);
  L.Parent := PainelForm;
  L.Left := 12;
  L.Top := 132;
  L.Caption := 'Destaque / Cor:';

  FCbEvCor := TComboBox.Create(PainelForm);
  FCbEvCor.Parent := PainelForm;
  FCbEvCor.Left := 12;
  FCbEvCor.Top := 150;
  FCbEvCor.Width := 160;
  FCbEvCor.Style := csDropDownList;
  FCbEvCor.Items.AddStrings([
    'Normal (Cinza)',
    'Feriado (Vermelho)',
    'Importante (Azul)',
    'Comercial (Verde)'
  ]);
  FCbEvCor.ItemIndex := 0;

  BtnNovo := TButton.Create(PainelForm);
  BtnNovo.Parent := PainelForm;
  BtnNovo.Left := 180;
  BtnNovo.Top := 148;
  BtnNovo.Width := 62;
  BtnNovo.Height := 26;
  BtnNovo.Caption := 'Novo';
  BtnNovo.OnClick := @BtnNovoEvClick;

  BtnSalvar := TButton.Create(PainelForm);
  BtnSalvar.Parent := PainelForm;
  BtnSalvar.Left := 248;
  BtnSalvar.Top := 148;
  BtnSalvar.Width := 72;
  BtnSalvar.Height := 26;
  BtnSalvar.Caption := 'Salvar';
  BtnSalvar.OnClick := @BtnSalvarEvClick;

  BtnExcluir := TButton.Create(PainelForm);
  BtnExcluir.Parent := PainelForm;
  BtnExcluir.Left := 326;
  BtnExcluir.Top := 148;
  BtnExcluir.Width := 62;
  BtnExcluir.Height := 26;
  BtnExcluir.Caption := 'Excluir';
  BtnExcluir.OnClick := @BtnExcluirEvClick;

  FChkFiltrarMes := TCheckBox.Create(PainelForm);
  FChkFiltrarMes.Parent := PainelForm;
  FChkFiltrarMes.Left := 12;
  FChkFiltrarMes.Top := 184;
  FChkFiltrarMes.Width := 360;
  FChkFiltrarMes.Caption := 'Mostrar apenas eventos do mês/ano selecionado';
  FChkFiltrarMes.Checked := True;
  FChkFiltrarMes.OnChange := @ChkFiltrarMesChange;

  FGridEventos := TStringGrid.Create(FTabEventos);
  FGridEventos.Parent := FTabEventos;
  FGridEventos.Align := alClient;
  FGridEventos.Options := FGridEventos.Options + [goRowSelect, goColSizing];
  FGridEventos.FixedCols := 0;
  FGridEventos.ColCount := 4;
  FGridEventos.Cells[0, 0] := 'ID';
  FGridEventos.Cells[1, 0] := 'Data';
  FGridEventos.Cells[2, 0] := 'Evento';
  FGridEventos.Cells[3, 0] := 'Cor';
  FGridEventos.ColWidths[0] := 40;
  FGridEventos.ColWidths[1] := 82;
  FGridEventos.ColWidths[2] := 190;
  FGridEventos.ColWidths[3] := 70;
  FGridEventos.OnSelectCell := @GridEventosSelectCell;
end;

procedure TfrmCalendario.AplicarFundoValor(const Valor: string);
var
  I, Idx: Integer;
  Caminho: string;
begin
  FPapel.Clear;
  FFundoValor := '';
  Idx := 0;
  if Trim(Valor) <> '' then
  begin
    Caminho := '';
    for I := Low(ChavesFundoCal) to High(ChavesFundoCal) do
      if SameText(Trim(Valor), ChavesFundoCal[I]) then
      begin
        Idx := I;
        Caminho := PastaFundos + 'fundo-' + ChavesFundoCal[I] + '.png';
      end;
    if Idx = 0 then
    begin
      Idx := IdxFundoEscolherCal;
      Caminho := Valor;
    end;
    if FileExists(Caminho) then
    begin
      try
        FPapel.LoadFromFile(Caminho);
        if Idx = IdxFundoEscolherCal then FFundoValor := Caminho
        else FFundoValor := ChavesFundoCal[Idx];
      except
        FPapel.Clear;
        Idx := 0;
      end;
    end
    else
      Idx := 0;
  end;
  FCbFundo.OnChange := nil;
  FCbFundo.ItemIndex := Idx;
  FCbFundo.OnChange := @CbFundoChange;
  FFundoIdxAnterior := Idx;
end;

procedure TfrmCalendario.CarregarEventos;
var
  Q: TZQuery;
  Conn: TZConnection;
  N, Lin: Integer;
  Ev: TEventoCalendario;
  MesFiltro, AnoFiltro: Integer;
begin
  Conn := Conexao;
  if not Assigned(Conn) then Exit;

  SetLength(FEventos, 0);
  MesFiltro := FCbMes.ItemIndex + 1;
  AnoFiltro := FSpAno.Value;

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    if FChkFiltrarMes.Checked then
    begin
      Q.SQL.Text :=
        'SELECT * FROM calendario_eventos WHERE mes = :m AND ano = :a ' +
        'ORDER BY ano, mes, dia, id';
      Q.ParamByName('m').AsInteger := MesFiltro;
      Q.ParamByName('a').AsInteger := AnoFiltro;
    end
    else
      Q.SQL.Text := 'SELECT * FROM calendario_eventos ORDER BY ano, mes, dia, id';
    Q.Open;

    while not Q.EOF do
    begin
      Ev.Id := Q.FieldByName('id').AsLargeInt;
      Ev.Dia := Q.FieldByName('dia').AsInteger;
      Ev.Mes := Q.FieldByName('mes').AsInteger;
      Ev.Ano := Q.FieldByName('ano').AsInteger;
      Ev.Evento := Q.FieldByName('evento').AsString;
      Ev.Cor := LowerCase(Trim(Q.FieldByName('cor').AsString));
      N := Length(FEventos);
      SetLength(FEventos, N + 1);
      FEventos[N] := Ev;
      Q.Next;
    end;
  finally
    Q.Free;
  end;

  FGridEventos.RowCount := Max(2, Length(FEventos) + 1);
  if Length(FEventos) = 0 then
  begin
    for N := 0 to 3 do
      FGridEventos.Cells[N, 1] := '';
    Exit;
  end;

  for Lin := 0 to High(FEventos) do
  begin
    FGridEventos.Cells[0, Lin + 1] := IntToStr(FEventos[Lin].Id);
    FGridEventos.Cells[1, Lin + 1] := Format('%.2d/%.2d/%d',
      [FEventos[Lin].Dia, FEventos[Lin].Mes, FEventos[Lin].Ano]);
    FGridEventos.Cells[2, Lin + 1] := FEventos[Lin].Evento;
    FGridEventos.Cells[3, Lin + 1] := FEventos[Lin].Cor;
  end;
end;

procedure TfrmCalendario.LimparFormularioEvento;
begin
  FEventoSelId := 0;
  FLblEvStatus.Caption := 'Novo Evento';
  FEdtEvento.Text := '';
  FCbEvMes.ItemIndex := FCbMes.ItemIndex;
  FSpEvAno.Value := FSpAno.Value;
end;

function TfrmCalendario.EhPaisagem: Boolean;
begin
  Result := FCbOrientacao.ItemIndex = 0;
end;

procedure TfrmCalendario.DesenharCalendario(B: TBitmap);
var
  W, H, Margem, CabH, DiasCabH, GradeTop, GradeH, GradeW: Integer;
  ColW, LinH, PrimeiroDiaSemana, QtdDiasMes, QtdDiasAnt: Integer;
  Mes, Ano, I, Col, Lin, DiaNum, DiaExibir, CX, CY, EY: Integer;
  AreaEvTop, AreaEvH, GapEv, AltEv, EvBottom: Integer;
  Escala: Double;
  IW, IH, LogoW, LogoH: Integer;
  TitMes, CorTag: string;
  FundoCelula, CorBorda, CorTextoDia, CorBadge: TColor;
  R: TRect;
  EventosDia: TStringList;
  CoresDia: TStringList;

  function CorDoTipo(const C: string): TColor;
  begin
    if C = 'vermelho' then Result := $003333D0
    else if C = 'azul' then Result := $00C86420
    else if C = 'verde' then Result := $00388E3C
    else Result := $00555555;
  end;

begin
  if EhPaisagem then
  begin
    W := 1754;
    H := 1240;
  end
  else
  begin
    W := 1240;
    H := 1754;
  end;

  B.PixelFormat := pf24bit;
  B.SetSize(W, H);
  B.Canvas.Brush.Color := clWhite;
  B.Canvas.FillRect(0, 0, W, H);

  { Background }
  if Assigned(FPapel.Graphic) and not FPapel.Graphic.Empty and
     (FPapel.Width > 0) and (FPapel.Height > 0) then
  begin
    Escala := Max(W / FPapel.Width, H / FPapel.Height);
    IW := Ceil(FPapel.Width * Escala);
    IH := Ceil(FPapel.Height * Escala);
    B.Canvas.StretchDraw(Rect((W - IW) div 2, (H - IH) div 2,
      (W - IW) div 2 + IW, (H - IH) div 2 + IH), FPapel.Graphic);
  end;

  Margem := 64;
  CabH := 155;
  DiasCabH := 48;
  GradeTop := Margem + CabH + DiasCabH;
  GradeW := W - 2 * Margem;
  GradeH := H - GradeTop - Margem;
  ColW := GradeW div 7;
  LinH := GradeH div 6;

  Mes := FCbMes.ItemIndex + 1;
  Ano := FSpAno.Value;

  { Cabeçalho }
  if FCbEfeito.ItemIndex = 2 then
  begin
    B.Canvas.Brush.Color := $008C4A1E;
    B.Canvas.FillRect(Margem, Margem, W - Margem, Margem + CabH - 12);
    B.Canvas.Font.Color := clWhite;
  end
  else
  begin
    B.Canvas.Brush.Style := bsClear;
    B.Canvas.Font.Color := $00222222;
  end;

  { Logo à esquerda }
  if Assigned(FLogo.Graphic) and not FLogo.Graphic.Empty and
     (FLogo.Width > 0) and (FLogo.Height > 0) then
  begin
    Escala := Min(240 / FLogo.Width, (CabH - 28) / FLogo.Height);
    LogoW := Round(FLogo.Width * Escala);
    LogoH := Round(FLogo.Height * Escala);
    B.Canvas.StretchDraw(
      Rect(Margem + 16, Margem + ((CabH - 12 - LogoH) div 2),
           Margem + 16 + LogoW, Margem + ((CabH - 12 - LogoH) div 2) + LogoH),
      FLogo.Graphic);
  end;

  { Título do Mês / Ano no centro }
  TitMes := UTF8UpperCase(Tr(NomesMeses[Mes])) + ' ' + IntToStr(Ano);
  B.Canvas.Font.Name := 'Arial';
  B.Canvas.Font.Style := [fsBold];
  B.Canvas.Font.Height := -54;
  B.Canvas.Brush.Style := bsClear;
  R := Rect(Margem, Margem + 12, W - Margem, Margem + 80);
  DrawText(B.Canvas.Handle, PChar(TitMes), Length(TitMes), R, DT_CENTER or DT_SINGLELINE);

  { Nome da empresa e subtítulo }
  B.Canvas.Font.Height := -24;
  R := Rect(Margem, Margem + 78, W - Margem, Margem + 112);
  DrawText(B.Canvas.Handle, PChar(FEdtTitulo.Text), Length(FEdtTitulo.Text), R, DT_CENTER or DT_SINGLELINE);

  B.Canvas.Font.Style := [];
  B.Canvas.Font.Height := -18;
  R := Rect(Margem, Margem + 110, W - Margem, Margem + 140);
  DrawText(B.Canvas.Handle, PChar(FEdtSubtitulo.Text), Length(FEdtSubtitulo.Text), R, DT_CENTER or DT_SINGLELINE);

  { Cabeçalho dias da semana }
  for Col := 0 to 6 do
  begin
    CX := Margem + Col * ColW;
    CY := Margem + CabH;
    if FCbEfeito.ItemIndex = 2 then
      B.Canvas.Brush.Color := $00EFECE8
    else
      B.Canvas.Brush.Color := $00F4F4F4;
    B.Canvas.Pen.Color := $00C0C0C0;
    B.Canvas.Pen.Width := 1;
    B.Canvas.Rectangle(CX, CY, CX + ColW + 1, CY + DiasCabH + 1);

    B.Canvas.Font.Style := [fsBold];
    B.Canvas.Font.Height := -18;
    if Col = 0 then B.Canvas.Font.Color := $003333D0
    else B.Canvas.Font.Color := $00333333;
    B.Canvas.Brush.Style := bsClear;
    R := Rect(CX, CY, CX + ColW, CY + DiasCabH);
    DrawText(B.Canvas.Handle, PChar(Tr(NomesDias[Col])), Length(Tr(NomesDias[Col])), R,
      DT_CENTER or DT_VCENTER or DT_SINGLELINE);
  end;

  { Cálculo dos dias }
  PrimeiroDiaSemana := DayOfWeek(EncodeDate(Ano, Mes, 1)) - 1; { 0=Dom..6=Sab }
  QtdDiasMes := DaysInAMonth(Ano, Mes);
  if Mes = 1 then
    QtdDiasAnt := DaysInAMonth(Ano - 1, 12)
  else
    QtdDiasAnt := DaysInAMonth(Ano, Mes - 1);

  EventosDia := TStringList.Create;
  CoresDia := TStringList.Create;
  try
    for Lin := 0 to 5 do
    begin
      for Col := 0 to 6 do
      begin
        CX := Margem + Col * ColW;
        CY := GradeTop + Lin * LinH;
        DiaNum := (Lin * 7 + Col) - PrimeiroDiaSemana + 1;

        if DiaNum < 1 then
        begin
          DiaExibir := QtdDiasAnt + DiaNum;
          FundoCelula := $00F7F7F7;
          CorTextoDia := $00AAAAAA;
        end
        else if DiaNum > QtdDiasMes then
        begin
          DiaExibir := DiaNum - QtdDiasMes;
          FundoCelula := $00F7F7F7;
          CorTextoDia := $00AAAAAA;
        end
        else
        begin
          DiaExibir := DiaNum;
          if Col = 0 then
          begin
            FundoCelula := $00F8F6FF;
            CorTextoDia := $003333D0;
          end
          else
          begin
            FundoCelula := clWhite;
            CorTextoDia := $00222222;
          end;
        end;

        CorBorda := $00C4C4C4;
        B.Canvas.Pen.Color := CorBorda;
        B.Canvas.Pen.Width := 1;

        if FCbEfeito.ItemIndex = 1 then
        begin
          { Translúcido: apenas borda e faixa branca leve no número }
          B.Canvas.Brush.Style := bsClear;
          B.Canvas.Rectangle(CX, CY, CX + ColW + 1, CY + LinH + 1);
        end
        else if FCbEfeito.ItemIndex = 2 then
        begin
          B.Canvas.Brush.Color := FundoCelula;
          B.Canvas.RoundRect(CX + 3, CY + 3, CX + ColW - 3, CY + LinH - 3, 14, 14);
        end
        else
        begin
          B.Canvas.Brush.Color := FundoCelula;
          B.Canvas.Rectangle(CX, CY, CX + ColW + 1, CY + LinH + 1);
        end;

        { Número do dia }
        B.Canvas.Brush.Style := bsClear;
        B.Canvas.Font.Style := [fsBold];
        B.Canvas.Font.Height := -28;
        B.Canvas.Font.Color := CorTextoDia;
        B.Canvas.TextOut(CX + 10, CY + 6, IntToStr(DiaExibir));

        { Eventos do dia (somente mês atual) }
        if (DiaNum >= 1) and (DiaNum <= QtdDiasMes) then
        begin
          EventosDia.Clear;
          CoresDia.Clear;
          for I := 0 to High(FEventos) do
          begin
            if (FEventos[I].Dia = DiaNum) and
               (FEventos[I].Mes = Mes) and
               (FEventos[I].Ano = Ano) then
            begin
              EventosDia.Add(FEventos[I].Evento);
              CoresDia.Add(FEventos[I].Cor);
            end;
          end;

          if EventosDia.Count > 0 then
          begin
            AreaEvTop := CY + 40;
            AreaEvH := (CY + LinH - 8) - AreaEvTop;
            GapEv := 4;
            AltEv := Max(22, (AreaEvH - (EventosDia.Count - 1) * GapEv) div EventosDia.Count);
            EY := AreaEvTop;
            for I := 0 to EventosDia.Count - 1 do
            begin
              if EY + 18 > CY + LinH - 6 then Break;
              EvBottom := Min(CY + LinH - 8, EY + AltEv);
              if I = EventosDia.Count - 1 then
                EvBottom := CY + LinH - 8;

              CorTag := CoresDia[I];
              CorBadge := CorDoTipo(CorTag);

              B.Canvas.Brush.Color := CorBadge;
              B.Canvas.Pen.Color := CorBadge;
              B.Canvas.RoundRect(CX + 8, EY, CX + ColW - 8, EvBottom, 8, 8);

              B.Canvas.Font.Style := [fsBold];
              if EventosDia.Count = 1 then
                B.Canvas.Font.Height := -20
              else if EventosDia.Count = 2 then
                B.Canvas.Font.Height := -16
              else
                B.Canvas.Font.Height := -13;
              B.Canvas.Font.Color := clWhite;
              B.Canvas.Brush.Style := bsClear;
              R := Rect(CX + 14, EY + 6, CX + ColW - 14, EvBottom - 6);
              DrawText(B.Canvas.Handle, PChar(EventosDia[I]), Length(EventosDia[I]), R,
                DT_CENTER or DT_WORDBREAK or DT_NOPREFIX);
              EY := EvBottom + GapEv;
            end;
          end;
        end;
      end;
    end;
  finally
    EventosDia.Free;
    CoresDia.Free;
  end;
end;

procedure TfrmCalendario.AtualizarPrevia(Sender: TObject);
var
  B: TBitmap;
begin
  if FAtualizando then Exit;
  if EhPaisagem then
  begin
    FImgPrevia.Width := 760;
    FImgPrevia.Height := 537;
  end
  else
  begin
    FImgPrevia.Width := 537;
    FImgPrevia.Height := 760;
  end;

  B := TBitmap.Create;
  try
    DesenharCalendario(B);
    FImgPrevia.Picture.Bitmap.Assign(B);
  finally
    B.Free;
  end;
end;

procedure TfrmCalendario.MesAnoChange(Sender: TObject);
begin
  if FAtualizando then Exit;
  if FChkFiltrarMes.Checked then
    CarregarEventos;
  AtualizarPrevia(Self);
end;

procedure TfrmCalendario.CbFundoChange(Sender: TObject);
var
  D: TOpenPictureDialog;
  Caminho: string;
begin
  if FCbFundo.ItemIndex = IdxFundoEscolherCal then
  begin
    D := TOpenPictureDialog.Create(Self);
    try
      D.Title := 'Escolher imagem de fundo';
      D.Filter := 'Imagens (*.png;*.jpg;*.jpeg;*.bmp)|*.png;*.jpg;*.jpeg;*.bmp|Todos os arquivos|*.*';
      if not EscolherImagem(D) then
      begin
        FCbFundo.OnChange := nil;
        FCbFundo.ItemIndex := FFundoIdxAnterior;
        FCbFundo.OnChange := @CbFundoChange;
        Exit;
      end;
      Caminho := D.FileName;
    finally
      D.Free;
    end;
    AplicarFundoValor(Caminho);
  end
  else if FCbFundo.ItemIndex <= 0 then
    AplicarFundoValor('')
  else
    AplicarFundoValor(ChavesFundoCal[FCbFundo.ItemIndex]);

  AtualizarPrevia(Self);
end;

procedure TfrmCalendario.BtnLogoClick(Sender: TObject);
var
  D: TOpenPictureDialog;
begin
  D := TOpenPictureDialog.Create(Self);
  try
    D.Title := 'Escolher logo da empresa';
    D.Filter := 'Imagens (*.png;*.jpg;*.jpeg;*.bmp)|*.png;*.jpg;*.jpeg;*.bmp|Todos os arquivos|*.*';
    if EscolherImagem(D) then
    begin
      FLogo.LoadFromFile(D.FileName);
      FLblLogoInfo.Caption := ExtractFileName(D.FileName);
      AtualizarPrevia(Self);
    end;
  finally
    D.Free;
  end;
end;

procedure TfrmCalendario.BtnRemoverLogoClick(Sender: TObject);
begin
  FLogo.Clear;
  FLblLogoInfo.Caption := 'Nenhum logo carregado.';
  AtualizarPrevia(Self);
end;

procedure TfrmCalendario.BtnNovoEvClick(Sender: TObject);
begin
  LimparFormularioEvento;
end;

procedure TfrmCalendario.BtnSalvarEvClick(Sender: TObject);
var
  Q: TZQuery;
  Conn: TZConnection;
  CorStr: string;
begin
  if Trim(FEdtEvento.Text) = '' then
  begin
    ShowMessage('Informe a descrição do evento.');
    Exit;
  end;
  Conn := Conexao;
  if not Assigned(Conn) then Exit;

  case FCbEvCor.ItemIndex of
    1: CorStr := 'vermelho';
    2: CorStr := 'azul';
    3: CorStr := 'verde';
  else
    CorStr := 'normal';
  end;

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    if FEventoSelId <= 0 then
    begin
      Q.SQL.Text :=
        'INSERT INTO calendario_eventos (dia, mes, ano, evento, cor, dtcad) ' +
        'VALUES (:d, :m, :a, :ev, :c, :dt)';
      Q.ParamByName('dt').AsString := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now);
    end
    else
    begin
      Q.SQL.Text :=
        'UPDATE calendario_eventos SET dia = :d, mes = :m, ano = :a, evento = :ev, cor = :c ' +
        'WHERE id = :id';
      Q.ParamByName('id').AsLargeInt := FEventoSelId;
    end;
    Q.ParamByName('d').AsInteger := FSpEvDia.Value;
    Q.ParamByName('m').AsInteger := FCbEvMes.ItemIndex + 1;
    Q.ParamByName('a').AsInteger := FSpEvAno.Value;
    Q.ParamByName('ev').AsString := Trim(FEdtEvento.Text);
    Q.ParamByName('c').AsString := CorStr;
    Q.ExecSQL;
  finally
    Q.Free;
  end;

  LimparFormularioEvento;
  CarregarEventos;
  AtualizarPrevia(Self);
end;

procedure TfrmCalendario.BtnExcluirEvClick(Sender: TObject);
var
  Q: TZQuery;
  Conn: TZConnection;
begin
  if FEventoSelId <= 0 then Exit;
  if MessageDlg('Confirmar exclusão', 'Excluir o evento selecionado?',
    mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;

  Conn := Conexao;
  if not Assigned(Conn) then Exit;
  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := 'DELETE FROM calendario_eventos WHERE id = :id';
    Q.ParamByName('id').AsLargeInt := FEventoSelId;
    Q.ExecSQL;
  finally
    Q.Free;
  end;

  LimparFormularioEvento;
  CarregarEventos;
  AtualizarPrevia(Self);
end;

procedure TfrmCalendario.ChkFiltrarMesChange(Sender: TObject);
begin
  CarregarEventos;
end;

procedure TfrmCalendario.GridEventosSelectCell(Sender: TObject; aCol, aRow: Integer;
  var CanSelect: Boolean);
var
  Idx: Integer;
  Ev: TEventoCalendario;
begin
  Idx := aRow - 1;
  if (Idx < 0) or (Idx >= Length(FEventos)) then Exit;
  Ev := FEventos[Idx];
  FEventoSelId := Ev.Id;
  FLblEvStatus.Caption := Format('Editando Evento #%d', [Ev.Id]);
  FSpEvDia.Value := Ev.Dia;
  FCbEvMes.ItemIndex := EnsureRange(Ev.Mes - 1, 0, 11);
  FSpEvAno.Value := Ev.Ano;
  FEdtEvento.Text := Ev.Evento;
  if Ev.Cor = 'vermelho' then FCbEvCor.ItemIndex := 1
  else if Ev.Cor = 'azul' then FCbEvCor.ItemIndex := 2
  else if Ev.Cor = 'verde' then FCbEvCor.ItemIndex := 3
  else FCbEvCor.ItemIndex := 0;
end;

procedure TfrmCalendario.BtnPreviaA4Click(Sender: TObject);
var
  Paginas: TFPList;
  B: TBitmap;
begin
  Paginas := TFPList.Create;
  B := TBitmap.Create;
  try
    DesenharCalendario(B);
    Paginas.Add(B);
    ImprimirPaginasFortes(Self, Paginas,
      Format('Calendário %s %d', [NomesMeses[FCbMes.ItemIndex + 1], FSpAno.Value]),
      True, EhPaisagem);
  finally
    LiberarPaginasBitmap(Paginas);
  end;
end;

procedure TfrmCalendario.BtnImprimirA4Click(Sender: TObject);
var
  Paginas: TFPList;
  B: TBitmap;
begin
  Paginas := TFPList.Create;
  B := TBitmap.Create;
  try
    DesenharCalendario(B);
    Paginas.Add(B);
    ImprimirPaginasFortes(Self, Paginas,
      Format('Calendário %s %d', [NomesMeses[FCbMes.ItemIndex + 1], FSpAno.Value]),
      False, EhPaisagem);
  finally
    LiberarPaginasBitmap(Paginas);
  end;
end;

procedure TfrmCalendario.BtnSalvarPngClick(Sender: TObject);
var
  D: TSaveDialog;
  B: TBitmap;
  PNG: TPortableNetworkGraphic;
begin
  D := TSaveDialog.Create(Self);
  try
    D.Filter := 'Imagem PNG (*.png)|*.png';
    D.DefaultExt := 'png';
    D.FileName := Format('calendario_%d_%.2d.png', [FSpAno.Value, FCbMes.ItemIndex + 1]);
    if not D.Execute then Exit;
    B := TBitmap.Create;
    PNG := TPortableNetworkGraphic.Create;
    try
      DesenharCalendario(B);
      PNG.Assign(B);
      PNG.SaveToFile(D.FileName);
    finally
      PNG.Free;
      B.Free;
    end;
  finally
    D.Free;
  end;
end;

end.
