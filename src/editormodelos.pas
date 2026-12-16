unit editormodelos;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Math, Forms, Controls, Graphics, Dialogs, StdCtrls,
  ExtCtrls, Buttons, modelosetiqueta, tabelafinalidade, uIdioma;

type

  { TfrmEditorModelos }

  TfrmEditorModelos = class(TForm)
  private
    FModelos: TListaModelosEtiqueta;
    FAtual: TModeloEtiquetaConfig;
    FCarregando: Boolean;

    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblSubtitulo: TLabel;

    pnlEsq: TPanel;
    edBusca: TEdit;
    lbModelos: TListBox;
    btnNovo: TButton;
    btnExcluir: TButton;

    pnlDir: TPanel;
    lblCodigo: TLabel;
    edNome: TEdit;
    edCabecalho: TEdit;
    cbTipoImpressora: TComboBox;
    edLargura: TEdit;
    edAltura: TEdit;
    edMargemGap: TEdit;
    cbTipoMargem: TComboBox;
    chkDeteccaoFim: TCheckBox;
    cbPicote: TComboBox;
    chkAtivo: TCheckBox;
    lblResumoZpl: TLabel;
    btnSalvar: TBitBtn;
    btnFechar: TButton;

    procedure RecarregarLista(const CodigoSelecionar: string = '');
    procedure PreencherFormulario(const M: TModeloEtiquetaConfig);
    function LerFloatCampo(const Texto: string; const NomeCampo: string; Minimo: Double): Double;
    procedure AtualizarResumoZpl(Sender: TObject);
    procedure BuscaChange(Sender: TObject);
    procedure ListaClick(Sender: TObject);
    procedure NovoClick(Sender: TObject);
    procedure ExcluirClick(Sender: TObject);
    procedure SalvarClick(Sender: TObject);
    procedure FecharClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
  end;

procedure AbrirEditorModelos(AOwner: TComponent);

implementation

procedure AbrirEditorModelos(AOwner: TComponent);
var
  F: TfrmEditorModelos;
begin
  F := TfrmEditorModelos.Create(AOwner);
  try
    F.ShowModal;
  finally
    F.Free;
  end;
end;

{ TfrmEditorModelos }

constructor TfrmEditorModelos.Create(AOwner: TComponent);
var
  L: TLabel;

  function AddLabel(const Cap: string; X, Y, W: Integer): TLabel;
  begin
    Result := TLabel.Create(Self);
    Result.Parent := pnlDir;
    Result.Caption := Cap;
    Result.SetBounds(X, Y, W, 18);
  end;

begin
  inherited CreateNew(AOwner);
  Caption := 'Configurações — Editor de Modelos de Etiquetas';
  Position := poScreenCenter;
  BorderStyle := bsDialog;
  ClientWidth := 900;
  ClientHeight := 560;

  pnlTopo := TPanel.Create(Self);
  pnlTopo.Parent := Self;
  pnlTopo.Align := alTop;
  pnlTopo.Height := 58;
  pnlTopo.BevelOuter := bvLowered;
  pnlTopo.Color := $00F4EFEA;

  lblTitulo := TLabel.Create(Self);
  lblTitulo.Parent := pnlTopo;
  lblTitulo.Caption := 'Editor de Modelos de Etiquetas';
  lblTitulo.Font.Size := 12;
  lblTitulo.Font.Style := [fsBold];
  lblTitulo.SetBounds(16, 8, 600, 22);

  lblSubtitulo := TLabel.Create(Self);
  lblSubtitulo.Parent := pnlTopo;
  lblSubtitulo.Caption := 'Edite modelos já cadastrados, crie novos e ajuste tamanho, margem entre etiquetas, detecção de fim e picote.';
  lblSubtitulo.Font.Color := clGrayText;
  lblSubtitulo.SetBounds(16, 32, 860, 18);

  pnlEsq := TPanel.Create(Self);
  pnlEsq.Parent := Self;
  pnlEsq.Align := alLeft;
  pnlEsq.Width := 340;
  pnlEsq.BevelOuter := bvNone;

  L := TLabel.Create(Self);
  L.Parent := pnlEsq;
  L.Caption := 'Modelos cadastrados:';
  L.Font.Style := [fsBold];
  L.SetBounds(12, 12, 316, 18);

  edBusca := TEdit.Create(Self);
  edBusca.Parent := pnlEsq;
  edBusca.TextHint := 'Buscar modelo...';
  edBusca.SetBounds(12, 34, 316, 24);
  edBusca.OnChange := @BuscaChange;

  lbModelos := TListBox.Create(Self);
  lbModelos.Parent := pnlEsq;
  lbModelos.SetBounds(12, 66, 316, 386);
  lbModelos.OnClick := @ListaClick;

  btnNovo := TButton.Create(Self);
  btnNovo.Parent := pnlEsq;
  btnNovo.Caption := '+ Novo Modelo';
  btnNovo.SetBounds(12, 460, 152, 30);
  btnNovo.OnClick := @NovoClick;

  btnExcluir := TButton.Create(Self);
  btnExcluir.Parent := pnlEsq;
  btnExcluir.Caption := 'Excluir';
  btnExcluir.SetBounds(176, 460, 152, 30);
  btnExcluir.OnClick := @ExcluirClick;

  pnlDir := TPanel.Create(Self);
  pnlDir.Parent := Self;
  pnlDir.Align := alClient;
  pnlDir.BevelOuter := bvNone;

  lblCodigo := TLabel.Create(Self);
  lblCodigo.Parent := pnlDir;
  lblCodigo.Font.Color := clNavy;
  lblCodigo.Font.Style := [fsBold];
  lblCodigo.SetBounds(16, 12, 520, 18);

  AddLabel('Nome do Modelo *:', 16, 38, 520);
  edNome := TEdit.Create(Self);
  edNome.Parent := pnlDir;
  edNome.SetBounds(16, 58, 520, 24);

  AddLabel('Cabeçalho impresso na etiqueta:', 16, 90, 520);
  edCabecalho := TEdit.Create(Self);
  edCabecalho.Parent := pnlDir;
  edCabecalho.SetBounds(16, 110, 520, 24);

  AddLabel('Tipo de Impressora compatível:', 16, 142, 300);
  cbTipoImpressora := TComboBox.Create(Self);
  cbTipoImpressora.Parent := pnlDir;
  cbTipoImpressora.Style := csDropDownList;
  cbTipoImpressora.SetBounds(16, 162, 300, 26);
  cbTipoImpressora.Items.Add('0 - Zebra / Ribbon (Rolo Adesivo)');
  cbTipoImpressora.Items.Add('1 - Térmica 80 Colunas (80 mm)');
  cbTipoImpressora.Items.Add('2 - Térmica 55 / 58 mm (Portátil)');
  cbTipoImpressora.Items.Add('3 - Todas as Térmicas');
  cbTipoImpressora.OnChange := @AtualizarResumoZpl;

  chkAtivo := TCheckBox.Create(Self);
  chkAtivo.Parent := pnlDir;
  chkAtivo.Caption := 'Modelo ativo para uso';
  chkAtivo.Checked := True;
  chkAtivo.SetBounds(336, 165, 200, 22);

  AddLabel('Comprimento / Largura (mm) *:', 16, 198, 165);
  edLargura := TEdit.Create(Self);
  edLargura.Parent := pnlDir;
  edLargura.SetBounds(16, 218, 160, 24);
  edLargura.OnChange := @AtualizarResumoZpl;

  AddLabel('Altura (mm) *:', 196, 198, 165);
  edAltura := TEdit.Create(Self);
  edAltura.Parent := pnlDir;
  edAltura.SetBounds(196, 218, 160, 24);
  edAltura.OnChange := @AtualizarResumoZpl;

  AddLabel('Margem entre etiquetas (mm):', 376, 198, 175);
  edMargemGap := TEdit.Create(Self);
  edMargemGap.Parent := pnlDir;
  edMargemGap.SetBounds(376, 218, 160, 24);
  edMargemGap.OnChange := @AtualizarResumoZpl;

  AddLabel('Reconhecimento de margem entre etiquetas (sensor):', 16, 254, 520);
  cbTipoMargem := TComboBox.Create(Self);
  cbTipoMargem.Parent := pnlDir;
  cbTipoMargem.Style := csDropDownList;
  cbTipoMargem.SetBounds(16, 274, 520, 26);
  cbTipoMargem.Items.Add('Gap / Espaço entre etiquetas (sensor transmissivo)');
  cbTipoMargem.Items.Add('Marca Preta / Black Mark (sensor reflexivo)');
  cbTipoMargem.Items.Add('Papel Contínuo (sem margem entre etiquetas)');
  cbTipoMargem.OnChange := @AtualizarResumoZpl;

  chkDeteccaoFim := TCheckBox.Create(Self);
  chkDeteccaoFim.Parent := pnlDir;
  chkDeteccaoFim.Caption := 'Ativar detecção de fim de etiquetas / mídia (quando a impressora possuir ajuste)';
  chkDeteccaoFim.SetBounds(16, 312, 520, 22);
  chkDeteccaoFim.OnClick := @AtualizarResumoZpl;

  AddLabel('Opção de picote / corte da impressora:', 16, 344, 520);
  cbPicote := TComboBox.Create(Self);
  cbPicote.Parent := pnlDir;
  cbPicote.Style := csDropDownList;
  cbPicote.SetBounds(16, 364, 520, 26);
  cbPicote.Items.Add('Sem picote / corte');
  cbPicote.Items.Add('Picote / corte a cada etiqueta');
  cbPicote.Items.Add('Picote / corte ao final do lote');
  cbPicote.OnChange := @AtualizarResumoZpl;

  lblResumoZpl := TLabel.Create(Self);
  lblResumoZpl.Parent := pnlDir;
  lblResumoZpl.AutoSize := False;
  lblResumoZpl.WordWrap := True;
  lblResumoZpl.Font.Color := clGrayText;
  lblResumoZpl.SetBounds(16, 400, 520, 44);

  btnSalvar := TBitBtn.Create(Self);
  btnSalvar.Parent := pnlDir;
  btnSalvar.Caption := 'Salvar Modelo';
  btnSalvar.SetBounds(16, 458, 170, 32);
  btnSalvar.OnClick := @SalvarClick;

  btnFechar := TButton.Create(Self);
  btnFechar.Parent := pnlDir;
  btnFechar.Caption := 'Fechar';
  btnFechar.SetBounds(416, 458, 120, 32);
  btnFechar.OnClick := @FecharClick;

  RecarregarLista('');
  if IdiomaAtual <> 'pt' then
    TraduzirFormulario(Self);
end;

procedure TfrmEditorModelos.RecarregarLista(const CodigoSelecionar: string);
var
  I, AlvoIdx: Integer;
  Filtro, Linha: string;
begin
  FModelos := ListarModelosEtiqueta(GConexaoFinalidade, False);
  Filtro := LowerCase(Trim(edBusca.Text));
  lbModelos.Items.BeginUpdate;
  try
    lbModelos.Items.Clear;
    AlvoIdx := -1;
    for I := 0 to High(FModelos) do
    begin
      if (Filtro <> '') and
         (Pos(Filtro, LowerCase(FModelos[I].Nome)) = 0) and
         (Pos(Filtro, LowerCase(FModelos[I].Codigo)) = 0) then
        Continue;
      Linha := Format('%s (%.0fx%.0f mm)', [FModelos[I].Nome, FModelos[I].LarguraMM, FModelos[I].AlturaMM]);
      lbModelos.Items.AddObject(Linha, TObject(PtrInt(I)));
      if (CodigoSelecionar <> '') and SameText(FModelos[I].Codigo, CodigoSelecionar) then
        AlvoIdx := lbModelos.Items.Count - 1;
    end;
  finally
    lbModelos.Items.EndUpdate;
  end;

  if lbModelos.Items.Count > 0 then
  begin
    if AlvoIdx < 0 then
      AlvoIdx := 0;
    lbModelos.ItemIndex := AlvoIdx;
    ListaClick(nil);
  end
  else
    NovoClick(nil);
end;

procedure TfrmEditorModelos.PreencherFormulario(const M: TModeloEtiquetaConfig);
begin
  FCarregando := True;
  try
    FAtual := M;
    if M.Sistema then
      lblCodigo.Caption := 'Modelo pré-cadastrado (' + M.Codigo + ') — editável'
    else if M.Id > 0 then
      lblCodigo.Caption := 'Modelo personalizado (' + M.Codigo + ')'
    else
      lblCodigo.Caption := 'Novo modelo personalizado (' + M.Codigo + ')';

    edNome.Text := M.Nome;
    edCabecalho.Text := M.Cabecalho;
    cbTipoImpressora.ItemIndex := EnsureRange(M.TipoImpressora, 0, 3);
    edLargura.Text := FormatFloat('0.##', M.LarguraMM);
    edAltura.Text := FormatFloat('0.##', M.AlturaMM);
    edMargemGap.Text := FormatFloat('0.##', M.MargemEntreEtiquetasMM);
    cbTipoMargem.ItemIndex := Ord(M.TipoMargem);
    chkDeteccaoFim.Checked := M.DeteccaoFimEtiqueta;
    cbPicote.ItemIndex := Ord(M.ModoPicote);
    chkAtivo.Checked := M.Ativo;
    btnExcluir.Enabled := (M.Id > 0) and (not M.Sistema);
  finally
    FCarregando := False;
  end;
  AtualizarResumoZpl(nil);
end;

function TfrmEditorModelos.LerFloatCampo(const Texto: string; const NomeCampo: string; Minimo: Double): Double;
var
  FS: TFormatSettings;
  S: string;
begin
  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';
  S := StringReplace(Trim(Texto), ',', '.', [rfReplaceAll]);
  if not TryStrToFloat(S, Result, FS) then
    raise Exception.CreateFmt('Valor inválido para %s: "%s".', [NomeCampo, Texto]);
  if Result < Minimo then
    raise Exception.CreateFmt('%s deve ser maior ou igual a %.1f mm.', [NomeCampo, Minimo]);
end;

procedure TfrmEditorModelos.AtualizarResumoZpl(Sender: TObject);
var
  M: TModeloEtiquetaConfig;
  FS: TFormatSettings;
begin
  if FCarregando then
    Exit;
  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';
  M := FAtual;
  M.LarguraMM := StrToFloatDef(StringReplace(Trim(edLargura.Text), ',', '.', [rfReplaceAll]), 50.0, FS);
  M.AlturaMM := StrToFloatDef(StringReplace(Trim(edAltura.Text), ',', '.', [rfReplaceAll]), 30.0, FS);
  M.MargemEntreEtiquetasMM := StrToFloatDef(StringReplace(Trim(edMargemGap.Text), ',', '.', [rfReplaceAll]), 3.0, FS);
  M.TipoMargem := TTipoMargemEtiqueta(EnsureRange(cbTipoMargem.ItemIndex, 0, 2));
  M.DeteccaoFimEtiqueta := chkDeteccaoFim.Checked;
  M.ModoPicote := TModoPicoteEtiqueta(EnsureRange(cbPicote.ItemIndex, 0, 2));
  lblResumoZpl.Caption := 'Comando ZPL / Sensor gerado: ' + GerarComandoSetupZPL(M);
end;

procedure TfrmEditorModelos.BuscaChange(Sender: TObject);
begin
  RecarregarLista(FAtual.Codigo);
end;

procedure TfrmEditorModelos.ListaClick(Sender: TObject);
var
  Idx: Integer;
begin
  if (lbModelos.ItemIndex < 0) or (lbModelos.ItemIndex >= lbModelos.Items.Count) then
    Exit;
  Idx := PtrInt(lbModelos.Items.Objects[lbModelos.ItemIndex]);
  if (Idx >= 0) and (Idx < Length(FModelos)) then
    PreencherFormulario(FModelos[Idx]);
end;

procedure TfrmEditorModelos.NovoClick(Sender: TObject);
var
  M: TModeloEtiquetaConfig;
begin
  M.Id := 0;
  M.Codigo := ProximoCodigoModeloCustom(GConexaoFinalidade);
  M.Nome := 'Novo Modelo Personalizado';
  M.Cabecalho := 'ETIQUETA PERSONALIZADA';
  M.TipoImpressora := 3;
  M.LarguraMM := 50.0;
  M.AlturaMM := 30.0;
  M.MargemEntreEtiquetasMM := 3.0;
  M.TipoMargem := tmeGap;
  M.DeteccaoFimEtiqueta := True;
  M.ModoPicote := mpSemPicote;
  M.Sistema := False;
  M.Ativo := True;
  PreencherFormulario(M);
  edNome.SetFocus;
  edNome.SelectAll;
end;

procedure TfrmEditorModelos.ExcluirClick(Sender: TObject);
begin
  if (FAtual.Id <= 0) or FAtual.Sistema then
  begin
    ShowMessage('Modelos pré-cadastrados do sistema não podem ser excluídos, apenas editados ou desativados.');
    Exit;
  end;
  if MessageDlg('Excluir Modelo', 'Deseja realmente excluir o modelo "' + FAtual.Nome + '"?',
    mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  ExcluirModeloEtiqueta(GConexaoFinalidade, FAtual.Id);
  RecarregarLista('');
end;

procedure TfrmEditorModelos.SalvarClick(Sender: TObject);
begin
  FAtual.Nome := Trim(edNome.Text);
  FAtual.Cabecalho := Trim(edCabecalho.Text);
  FAtual.TipoImpressora := EnsureRange(cbTipoImpressora.ItemIndex, 0, 3);
  FAtual.LarguraMM := LerFloatCampo(edLargura.Text, 'Comprimento / Largura', 10.0);
  FAtual.AlturaMM := LerFloatCampo(edAltura.Text, 'Altura', 10.0);
  FAtual.MargemEntreEtiquetasMM := LerFloatCampo(edMargemGap.Text, 'Margem entre etiquetas', 0.0);
  FAtual.TipoMargem := TTipoMargemEtiqueta(EnsureRange(cbTipoMargem.ItemIndex, 0, 2));
  FAtual.DeteccaoFimEtiqueta := chkDeteccaoFim.Checked;
  FAtual.ModoPicote := TModoPicoteEtiqueta(EnsureRange(cbPicote.ItemIndex, 0, 2));
  FAtual.Ativo := chkAtivo.Checked;

  SalvarModeloEtiqueta(GConexaoFinalidade, FAtual);
  RecarregarLista(FAtual.Codigo);
  ShowMessage('Modelo salvo com sucesso!');
end;

procedure TfrmEditorModelos.FecharClick(Sender: TObject);
begin
  Close;
end;

end.
