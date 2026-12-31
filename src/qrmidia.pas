unit qrmidia;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, Forms, Controls, Graphics, StdCtrls, ExtCtrls,
  ExtDlgs, Dialogs, Spin, Printers, PrintersDlgs, ubarcodes, URIParser, LCLIntf, LCLType,
  qrdesenho,
  RLReport, RLTypes, RLConsts, RLUtils, uIdioma;

type
  TfrmQRMidia = class(TForm)
  private
    FTipo: Integer;
    FRede, FSenha: TEdit;
    FRotuloLink, FRotuloRede, FRotuloSenha: TLabel;
    FVerLink: TButton;
    FLink, FTitulo, FChamada: TEdit;
    FTexto: TMemo;
    FFinalidade, FFundo, FFundoImg, FFormato: TComboBox;
    FLargura, FAltura: TSpinEdit;
    FPreview: TImage;
    FImagem, FArte, FPapel: TPicture;
    FQR: TQRCodeImpressao;
    FImprimir, FSalvar: TButton;
    FAviso: TLabel;
    FErro: string;
    FAtualizando: Boolean;
    FCaminhoImagem: string;
    { Imagem de fundo: '' (branco), chave do segmento (ex.: 'saude') ou
      caminho de um arquivo escolhido pelo usuário. }
    FFundoValor: string;
    FFundoIdxAnterior: Integer;
    FTopoValor: string;
    FTopoIdxAnterior: Integer;
    FContato: TCheckBox;
    FTelefone, FDetalhe: TEdit;
    FTelLabel, FDetalheLabel: TLabel;
    FDestino: TEdit;
    FIndiceRel: Integer;
    FImagemRel: TRLImage;
    procedure RelatorioNeedData(Sender: TObject; var MoreData: Boolean);
    procedure BandaBeforePrint(Sender: TObject; var PrintIt: Boolean);
    procedure ImprimirRelatorio(ApenasPrevia: Boolean);
    function PastaFundos: string;
    function PastaBackground(const Sub: string): string;
    procedure FundoImgChange(Sender: TObject);
    procedure AplicarFundoValor(const Valor: string);
    procedure AplicarTopoValor(const Valor: string);
    procedure Atualizar(Sender: TObject);
    procedure FinalidadeChange(Sender: TObject);
    procedure FormatoChange(Sender: TObject);
    procedure FundoChange(Sender: TObject);
    procedure CarregarImagem(Sender: TObject);
    procedure RemoverImagem(Sender: TObject);
    procedure Imprimir(Sender: TObject);
    procedure Salvar(Sender: TObject);
    procedure AbrirLink(Sender: TObject);
    procedure Desenhar(B: TBitmap);
    function WifiAtivo: Boolean;
    function ConteudoQR: string;
    procedure AjustarCampos;
    procedure Validar;
  public
    constructor CreateParaImpressora(AOwner: TComponent; Tipo: Integer);
    destructor Destroy; override;
    procedure CarregarImagemArquivo(const Caminho: string);
  end;

implementation

uses imagemia;

const
  PontosMM = 8; // 203 dpi: native resolution of common thermal printers.
  ArquivosFundos: array[1..10] of string = (
    'saude-clinica.png', 'saude-laboratorio.png',
    'varejo-mercado.png', 'varejo-loja.png',
    'alimentacao-restaurante.png', 'atendimento-whatsapp.png',
    'tecnologia-wifi.png', 'oficina-assistencia.png',
    'educacao-curso.png', 'eventos-ingresso.png'
  );
  { Imagens de fundo padrão (background\fundos\fundo-<chave>.png). }
  ChavesFundo: array[1..14] of string = (
    'saude', 'logistica', 'empresa', 'teatro',
    'educacao', 'alimentacao', 'tecnologia', 'eventos', 'neutro',
    'gastronomia', 'oficina', 'ecologico', 'promocao', 'odonto'
  );
  NomesFundo: array[1..14] of string = (
    'Saúde', 'Logística', 'Empresa', 'Teatro',
    'Educação', 'Alimentação', 'Tecnologia', 'Eventos', 'Neutro',
    'Gastronomia / Café', 'Oficina / Indústria', 'Eco / Sustentável',
    'Promoção / Sazonal', 'Odonto / Estética'
  );
  IdxFundoEscolher = 15;
  IdxTopoEscolher = 11;
  IndiceWifi = 4;
  IndiceWhats = 5;
  IndiceSite = 6;

constructor TfrmQRMidia.CreateParaImpressora(AOwner: TComponent; Tipo: Integer);
var
  Campos: TScrollBox;
  Direita, Rodape: TPanel;
  Y, Y2: Integer;
  function Legenda(const S: string): TLabel;
  var L: TLabel;
  begin
    L := TLabel.Create(Self);
    L.Parent := Campos;
    L.SetBounds(20, Y, 350, 22);
    L.Caption := S;
    Result := L;
    Inc(Y, 24);
  end;
  function Entrada: TEdit;
  begin
    Result := TEdit.Create(Self);
    Result.Parent := Campos;
    Result.SetBounds(20, Y, 350, 30);
    Result.OnChange := @Atualizar;
    Inc(Y, 44);
  end;
  function Lista: TComboBox;
  begin
    Result := TComboBox.Create(Self);
    Result.Parent := Campos;
    Result.SetBounds(20, Y, 350, 30);
    Result.Style := csDropDownList;
    Inc(Y, 44);
  end;
  function Botao(Pai: TWinControl; const S: string; X, Topo, W: Integer;
    Evento: TNotifyEvent): TButton;
  begin
    Result := TButton.Create(Self);
    Result.Parent := Pai;
    Result.SetBounds(X, Topo, W, 34);
    Result.Caption := S;
    Result.OnClick := Evento;
  end;
begin
  inherited CreateNew(AOwner, 1);
  FAtualizando := True;
  FTipo := Tipo;
  Caption := 'Manuais e vídeos · QR Code';
  Position := poOwnerFormCenter;
  SetBounds(0, 0, 1020, 780);
  Constraints.MinWidth := 820;
  Constraints.MinHeight := 600;
  Width := Min(Width, Screen.WorkAreaWidth);
  Height := Min(Height, Screen.WorkAreaHeight);
  Font.Name := 'Segoe UI';
  Font.Size := 10;
  Color := $FAF8F5;
  FImagem := TPicture.Create;
  FArte := TPicture.Create;
  FPapel := TPicture.Create;
  FFundoValor := '';
  FFundoIdxAnterior := 0;
  FQR := TQRCodeImpressao.Create(Self);
  FQR.Visible := False;
  Campos := TScrollBox.Create(Self);
  Campos.Parent := Self;
  Campos.Align := alLeft;
  Campos.Width := 406;
  Campos.BorderStyle := bsNone;
  Campos.HorzScrollBar.Visible := False;
  Rodape := TPanel.Create(Self);
  Rodape.Parent := Self;
  Rodape.Align := alBottom;
  Rodape.Height := 140;
  Rodape.BevelOuter := bvNone;
  FDestino := TEdit.Create(Self);
  FDestino.Parent := Rodape;
  FDestino.SetBounds(20,96,730,28);
  FDestino.ReadOnly := True;
  FDestino.Name := 'DestinoWhatsApp';
  FContato := TCheckBox.Create(Self);
  FContato.Parent := Rodape;
  FContato.SetBounds(610,50,330,32);
  FContato.Name := 'SalvarContato';
  FContato.Caption := 'Gerar cartão de contato (vCard)';
  FContato.OnChange := @Atualizar;
  Direita := TPanel.Create(Self);
  Direita.Parent := Self;
  Direita.Align := alClient;
  Direita.BevelOuter := bvNone;
  Direita.BorderSpacing.Around := 20;
  Direita.Color := $EDE8E1;
  FPreview := TImage.Create(Self);
  FPreview.Parent := Direita;
  FPreview.Align := alClient;
  FPreview.Proportional := True;
  FPreview.Stretch := True;
  FPreview.Center := True;
  FPreview.Name := 'PreviaEtiqueta';
  FImprimir := Botao(Rodape, 'Escolher impressora e imprimir', 20, 50, 245, @Imprimir);
  FSalvar := Botao(Rodape, 'Salvar imagem PNG', 277, 50, 160, @Salvar);
  FVerLink := Botao(Rodape, 'Visualizar link', 449, 50, 140, @AbrirLink);
  FAviso := TLabel.Create(Self);
  FAviso.Parent := Rodape;
  FAviso.SetBounds(20, 4, 930, 42);
  FAviso.Anchors := [akLeft, akRight, akTop];
  FAviso.AutoSize := False;
  FAviso.WordWrap := True;
  Y := 20;
  Legenda('Conteúdo do QR Code');
  FFinalidade := Lista;
  FFinalidade.Name := 'FinalidadeQR';
  FFinalidade.Items.AddStrings([
    'Manual / instruções',
    'Vídeo / tutorial',
    'Saúde / orientações',
    'Cardápio / catálogo',
    'Wi-Fi / visitantes',
    'WhatsApp / atendimento',
    'Avaliação / satisfação',
    'Livre / divulgação'
  ]);
  FFinalidade.ItemIndex := 0;
  FFinalidade.OnChange := @FinalidadeChange;
  FRotuloLink := Legenda('Conteúdo do QR Code (link, texto, código, Wi-Fi...)');
  FLink := Entrada;
  FLink.Name := 'LinkConteudo';
  FLink.Text := '';
  FLink.TextHint := 'https://... ou qualquer texto';
  FLink.MaxLength := 1200;
  { O mesmo espaço recebe os dois campos de rede, fora do cadastro. }
  Dec(Y, 68);
  FRotuloRede := Legenda('Nome da rede (SSID)');
  FRede := Entrada;
  FRede.Name := 'RedeWifi';
  FRede.Width := 170;
  Dec(Y, 68);
  FRotuloSenha := Legenda('Senha do Wi-Fi');
  FRotuloSenha.Left := 200;
  FSenha := Entrada;
  FSenha.Name := 'SenhaWifi';
  FSenha.SetBounds(200, FRede.Top, 170, FRede.Height);
  FSenha.PasswordChar := '*';
  FSenha.MaxLength := 64;
  Dec(Y,68);
  FTelLabel := Legenda('Telefone com DDD');
  FTelefone := Entrada;
  FTelefone.Name := 'TelefoneWhatsApp';
  FTelefone.Width := 170;
  FTelefone.TextHint := '+55 (DD) 99999-9999';
  Dec(Y,68);
  FDetalheLabel := Legenda('Mensagem opcional');
  FDetalheLabel.Left := 200;
  FDetalhe := Entrada;
  FDetalhe.SetBounds(200,FTelefone.Top,170,FTelefone.Height);
  FDetalhe.Name := 'DetalheWhatsApp';
  FDetalhe.MaxLength := 240;
  AjustarCampos;
  Legenda('Título');
  FTitulo := Entrada;
  FTitulo.MaxLength := 120;
  FTitulo.Text := 'Manual de instruções';
  Legenda('Texto de apoio (opcional)');
  FTexto := TMemo.Create(Self);
  FTexto.Name := 'TextoApoio';
  FTexto.Clear;
  FTexto.Parent := Campos;
  FTexto.SetBounds(20, Y, 350, 88);
  FTexto.ScrollBars := ssVertical;
  FTexto.MaxLength := 600;
  FTexto.OnChange := @Atualizar;
  Inc(Y, 102);
  Legenda('Chamada abaixo do QR Code');
  FChamada := Entrada;
  FChamada.MaxLength := 80;
  FChamada.Text := 'Aponte a câmera e acesse o manual';
  Legenda('Imagem de topo');
  FFundo := Lista;
  FFundo.Name := 'ImagemTopo';
  FFundo.Items.AddStrings([
    'Nenhuma',
    'Saúde · clínica',
    'Saúde · laboratório',
    'Varejo · supermercado',
    'Varejo · loja e entregas',
    'Alimentação · restaurante / café',
    'Atendimento · WhatsApp / suporte',
    'Tecnologia · Wi-Fi / acesso rápido',
    'Oficina · assistência técnica',
    'Educação · escola / curso',
    'Eventos · convite / palco',
    'Escolher imagem...'
  ]);
  FFundo.ItemIndex := 0;
  FFundo.OnChange := @FundoChange;
  Legenda('Imagem de fundo');
  FFundoImg := Lista;
  FFundoImg.Name := 'ImagemFundo';
  FFundoImg.Items.Add('Nenhum (branco)');
  for Y2 := Low(NomesFundo) to High(NomesFundo) do
    FFundoImg.Items.Add(NomesFundo[Y2]);
  FFundoImg.Items.Add('Escolher imagem...');
  FFundoImg.ItemIndex := 0;
  FFundoImg.OnChange := @FundoImgChange;
  Botao(Campos, 'Adicionar imagem / logo', 20, Y, 222, @CarregarImagem);
  Botao(Campos, 'Remover', 250, Y, 120, @RemoverImagem);
  Inc(Y, 50);
  Legenda('Formato de impressão');
  FFormato := Lista;
  FFormato.Items.Add('Etiqueta / cartão');
  if FTipo = 3 then FFormato.Items.Add('Cartaz A4');
  FFormato.ItemIndex := 0;
  FFormato.OnChange := @FormatoChange;
  Legenda('Largura x altura em mm');
  FLargura := TSpinEdit.Create(Self);
  FLargura.Parent := Campos;
  FLargura.SetBounds(20, Y, 164, 30);
  FLargura.MinValue := 40;
  case FTipo of
    0: begin FLargura.MaxValue := 104; FLargura.Value := 100; end;
    1: begin FLargura.MaxValue := 72; FLargura.Value := 72; end;
    2: begin FLargura.MaxValue := 48; FLargura.Value := 48; end;
    3: begin FLargura.MaxValue := 190; FLargura.Value := 90; end;
  end;
  FLargura.OnChange := @Atualizar;
  FAltura := TSpinEdit.Create(Self);
  FAltura.Parent := Campos;
  FAltura.SetBounds(200, Y, 170, 30);
  FAltura.MinValue := 80;
  FAltura.MaxValue := 277;
  FAltura.Value := 120;
  FAltura.OnChange := @Atualizar;
  FAtualizando := False;
  TraduzirFormulario(Self);
  Atualizar(Self);
end;

destructor TfrmQRMidia.Destroy;
begin
  FImagem.Free;
  FArte.Free;
  FPapel.Free;
  inherited Destroy;
end;

function TfrmQRMidia.PastaBackground(const Sub: string): string;
begin
  Result := IncludeTrailingPathDelimiter(ExtractFilePath(Application.ExeName)) + 'background' + PathDelim + Sub + PathDelim;
  if not DirectoryExists(Result) then
    Result := ExpandFileName(ExtractFilePath(Application.ExeName) + '..' + PathDelim + 'background' + PathDelim + Sub + PathDelim);
end;

function TfrmQRMidia.PastaFundos: string;
begin
  Result := PastaBackground('qrcode');
end;

{ Carrega a imagem de fundo a partir do valor salvo: '' = branco, chave de
  segmento = background\fundos\fundo-<chave>.png, ou caminho de arquivo. }
procedure TfrmQRMidia.AplicarFundoValor(const Valor: string);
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
    for I := Low(ChavesFundo) to High(ChavesFundo) do
      if SameText(Trim(Valor), ChavesFundo[I]) then
      begin
        Idx := I;
        Caminho := PastaBackground('fundos') + 'fundo-' + ChavesFundo[I] + '.png';
      end;
    if Idx = 0 then
    begin
      Idx := IdxFundoEscolher;
      Caminho := Valor;
    end;
    if FileExists(Caminho) then
    begin
      try
        FPapel.LoadFromFile(Caminho);
        if Idx = IdxFundoEscolher then FFundoValor := Caminho
        else FFundoValor := ChavesFundo[Idx];
      except
        FPapel.Clear;
        Idx := 0;
      end;
    end
    else
      Idx := 0;
  end;
  FFundoImg.OnChange := nil;
  FFundoImg.ItemIndex := Idx;
  FFundoImg.OnChange := @FundoImgChange;
  FFundoIdxAnterior := Idx;
end;

procedure TfrmQRMidia.FundoImgChange(Sender: TObject);
var
  D: TOpenPictureDialog;
  Caminho: string;
begin
  if FFundoImg.ItemIndex = IdxFundoEscolher then
  begin
    D := TOpenPictureDialog.Create(Self);
    try
      D.Title := 'Escolher imagem de fundo';
      D.Filter := 'Imagens (*.png;*.jpg;*.jpeg;*.bmp)|*.png;*.jpg;*.jpeg;*.bmp|Todos os arquivos|*.*';
      if not EscolherImagem(D) then
      begin
        FFundoImg.OnChange := nil;
        FFundoImg.ItemIndex := FFundoIdxAnterior;
        FFundoImg.OnChange := @FundoImgChange;
        Exit;
      end;
      Caminho := D.FileName;
    finally
      D.Free;
    end;
    AplicarFundoValor(Caminho);
    if FFundoValor = '' then
      ShowMessage('Não foi possível abrir a imagem de fundo: ' + Caminho);
  end
  else if FFundoImg.ItemIndex <= 0 then
    AplicarFundoValor('')
  else
  begin
    Caminho := ChavesFundo[FFundoImg.ItemIndex];
    AplicarFundoValor(Caminho);
    if FFundoValor = '' then
      ShowMessage('Imagem de fundo não encontrada: ' + PastaBackground('fundos') + 'fundo-' + Caminho + '.png');
  end;
  Atualizar(Self);
end;

function TfrmQRMidia.WifiAtivo: Boolean;
begin
  Result := FFinalidade.ItemIndex = IndiceWifi;
end;

procedure TfrmQRMidia.AjustarCampos;
var Ativo, Whats: Boolean;
begin
  Ativo := WifiAtivo;
  Whats := FFinalidade.ItemIndex = IndiceWhats;
  FRotuloLink.Visible := not (Ativo or Whats);
  FLink.Visible := FRotuloLink.Visible;
  FVerLink.Visible := not Ativo;
  FTelefone.Visible := Whats;
  FTelLabel.Visible := Whats;
  FDetalhe.Visible := Whats;
  FDetalheLabel.Visible := Whats;
  FContato.Visible := Whats;
  FDestino.Visible := Whats;
  if FFinalidade.ItemIndex = IndiceSite then
  begin
    FRotuloLink.Caption := 'Link do site de avaliação';
    FLink.TextHint := 'https://...';
  end
  else begin
    FRotuloLink.Caption := 'Conteúdo do QR Code';
    FLink.TextHint := 'https://... ou qualquer texto';
  end;
  FRotuloRede.Visible := Ativo;
  FRede.Visible := Ativo;
  FRotuloSenha.Visible := Ativo;
  FSenha.Visible := Ativo;
  if not Ativo then
  begin
    FSenha.Clear;
    FRede.Clear;
  end;
end;

function NumeroWhats(const Entrada: string): string;
var S: string; I: Integer;
begin
  S := Trim(Entrada);
  Result := '';
  if S = '' then Exit;
  for I := 1 to Length(S) do
    case S[I] of
      '0'..'9': Result := Result + S[I];
      ' ', '(', ')', '-', '.': ;
      '+': if I <> 1 then Exit('');
      else Exit('');
    end;
  if (S[1] <> '+') and (Length(Result) in [10,11]) then Result := '55' + Result;
  if (Length(Result)<8) or (Length(Result)>15) or (Result[1]='0') then Exit('');
  if (Copy(Result,1,2)='55') and
    (not (Length(Result) in [12,13]) or (Result[3]='0')) then Exit('');
end;

function MensagemURL(const S: string): string;
var I: Integer;
begin
  Result := '';
  for I := 1 to Length(S) do
    if S[I] in ['a'..'z','A'..'Z','0'..'9','-','.','_','~'] then
      Result := Result + S[I]
    else Result := Result + '%' + IntToHex(Ord(S[I]),2);
end;

function SiteValido(const S: string): Boolean;
var U: TURI; I: Integer;
begin
  Result := False;
  for I:=1 to Length(S) do if (S[I]<=' ') or (S[I]='\') then Exit;
  if (Pos('https://',LowerCase(S))<>1) and (Pos('http://',LowerCase(S))<>1) then Exit;
  try
    U := ParseURI(S);
    Result := (U.Host <> '') and (U.Username='') and (U.Password='');
  except
    Result := False;
  end;
end;

function TfrmQRMidia.ConteudoQR: string;
var Numero, Nome: string;
  function Escapar(const S: string): string;
  var I: Integer;
  begin
    Result := '';
    for I := 1 to Length(S) do
    begin
      if S[I] in ['\', ';', ',', ':', '"'] then Result := Result + '\';
      Result := Result + S[I];
    end;
  end;
begin
  if FFinalidade.ItemIndex = IndiceWhats then
  begin
    Numero := NumeroWhats(FTelefone.Text);
    if Numero = '' then Exit('');
    if FContato.Checked then
    begin
      Nome := Trim(FDetalhe.Text);
      if Nome = '' then Exit('');
      Nome := StringReplace(Nome,'\','\\',[rfReplaceAll]);
      Nome := StringReplace(Nome,',','\,',[rfReplaceAll]);
      Nome := StringReplace(Nome,';','\;',[rfReplaceAll]);
      Exit('BEGIN:VCARD'#13#10'VERSION:3.0'#13#10'N:' + Nome + ';;;;'#13#10 +
        'FN:' + Nome + #13#10'TEL;TYPE=CELL:+' + Numero + #13#10'END:VCARD'#13#10);
    end;
    Result := 'https://wa.me/' + Numero;
    if FDetalhe.Text <> '' then Result := Result + '?text=' + MensagemURL(FDetalhe.Text);
    Exit;
  end;
  if not WifiAtivo then Exit(Trim(FLink.Text));
  if (Trim(FRede.Text) = '') or (Length(FRede.Text) > 32) or
     (FSenha.Text = '') then Exit('');
  Result := 'WIFI:T:WPA;S:' + Escapar(FRede.Text) + ';P:' + Escapar(FSenha.Text) + ';;';
end;

procedure TfrmQRMidia.Validar;
var S: string;
begin
  FErro := '';
  S := ConteudoQR;
  if WifiAtivo then
  begin
    if Trim(FRede.Text) = '' then FErro := 'Informe o nome da rede Wi-Fi.'
    else if Length(FRede.Text) > 32 then FErro := 'O nome da rede deve ter até 32 bytes.'
    else if FSenha.Text = '' then FErro := 'Informe a senha do Wi-Fi.'
    else if Trim(FTitulo.Text) = '' then FErro := 'Informe um título para a etiqueta.';
    Exit;
  end;
  if (FFinalidade.ItemIndex = IndiceSite) and not SiteValido(S) then
    FErro := 'Informe o endereço completo da avaliação com https:// ou http://.'
  else if (FFinalidade.ItemIndex = IndiceWhats) and (S = '') then
    FErro := 'Informe o telefone com DDD e, para o cartão de contato, o nome.'
  else if S = '' then
    FErro := 'Informe o conteúdo do QR Code (link, texto, código, Wi-Fi, etc.).';
  if Trim(FTitulo.Text) = '' then FErro := 'Informe um título para a etiqueta.';
end;

procedure TfrmQRMidia.Desenhar(B: TBitmap);
var
  W, H, M, Y, AltTexto, Lado, Reserva, IW, IH, QX, LogoW, LogoH: Integer;
  R: TRect;
  Escala: Double;
  function Texto(const S: string; Tam, Limite: Integer; Negrito: Boolean): Integer;
  var Flags: LongInt; Medida, Destino: TRect;
  begin
    if Trim(S) = '' then Exit(0);
    B.Canvas.Font.Height := -Tam;
    B.Canvas.Font.Style := [];
    if Negrito then B.Canvas.Font.Style := [fsBold];
    Flags := DT_CENTER or DT_WORDBREAK or DT_NOPREFIX;
    Medida := Rect(M, Y, W-M, Y + 1);
    DrawText(B.Canvas.Handle, PChar(S), Length(S), Medida, Flags or DT_CALCRECT);
    Result := Medida.Bottom - Medida.Top;
    if (Result > Limite) or (Medida.Right > W-M) then
    begin
      FErro := 'O texto não cabe neste formato. Reduza o texto ou aumente a altura da etiqueta.';
      Result := Limite;
    end;
    Destino := Rect(M, Y, W-M, Y+Result);
    B.Canvas.Brush.Style := bsClear;
    DrawText(B.Canvas.Handle, PChar(S), Length(S), Destino, Flags);
    B.Canvas.Brush.Style := bsSolid;
  end;
begin
  W := FLargura.Value * PontosMM;
  H := FAltura.Value * PontosMM;
  M := 4 * PontosMM;
  B.SetSize(W, H);
  B.Canvas.Brush.Color := clWhite;
  B.Canvas.FillRect(0, 0, W, H);
  { Imagem de fundo cobrindo a etiqueta inteira (cover: mantém a proporção
    e corta o excesso), desenhada por baixo de todo o conteúdo. }
  if Assigned(FPapel.Graphic) and not FPapel.Graphic.Empty
    and (FPapel.Width > 0) and (FPapel.Height > 0) then
  begin
    Escala := Max(W / FPapel.Width, H / FPapel.Height);
    IW := Ceil(FPapel.Width * Escala);
    IH := Ceil(FPapel.Height * Escala);
    B.Canvas.StretchDraw(Rect((W-IW) div 2, (H-IH) div 2,
      (W-IW) div 2 + IW, (H-IH) div 2 + IH), FPapel.Graphic);
  end;
  B.Canvas.Font.Name := 'Arial';
  B.Canvas.Font.Color := clBlack;
  Y := M;
  { Artwork stays separate from the QR symbol and its white quiet zone. }
  if Assigned(FArte.Graphic) and not FArte.Graphic.Empty then
  begin
    Reserva := Min(H div 4, 35 * PontosMM);
    Escala := Min((W-2*M) / FArte.Width, Reserva / FArte.Height);
    IW := Round(FArte.Width * Escala);
    IH := Round(FArte.Height * Escala);
    B.Canvas.StretchDraw(Rect((W-IW) div 2, Y, (W+IW) div 2, Y+IH), FArte.Graphic);
    if Assigned(FImagem.Graphic) and not FImagem.Graphic.Empty then
    begin
      Escala := Min((IW * 0.42) / FImagem.Width, (IH * 0.8) / FImagem.Height);
      LogoW := Round(FImagem.Width * Escala);
      LogoH := Round(FImagem.Height * Escala);
      QX := (W-IW) div 2 + Round(IW * 0.05);
      B.Canvas.StretchDraw(Rect(QX, Y+(IH-LogoH) div 2, QX+LogoW,
        Y+(IH+LogoH) div 2), FImagem.Graphic);
    end;
    Inc(Y, IH + 2 * PontosMM);
  end
  else if Assigned(FImagem.Graphic) and not FImagem.Graphic.Empty then
  begin
    Reserva := Min(H div 4, 35 * PontosMM);
    Escala := Min((W-2*M) / FImagem.Width, Reserva / FImagem.Height);
    IW := Round(FImagem.Width * Escala);
    IH := Round(FImagem.Height * Escala);
    B.Canvas.StretchDraw(Rect((W-IW) div 2, Y, (W+IW) div 2, Y+IH), FImagem.Graphic);
    Inc(Y, IH + 2 * PontosMM);
  end;
  Inc(Y, Texto(FTitulo.Text, 5 * PontosMM, 18 * PontosMM, True) + 2 * PontosMM);
  Inc(Y, Texto(FTexto.Text, 3 * PontosMM, H div 5, False) + 2 * PontosMM);
  B.Canvas.Font.Height := -3 * PontosMM;
  R := Rect(M, 0, W-M, 1);
  DrawText(B.Canvas.Handle, PChar(FChamada.Text), Length(FChamada.Text), R,
    DT_CENTER or DT_WORDBREAK or DT_NOPREFIX or DT_CALCRECT);
  AltTexto := R.Bottom - R.Top;
  Lado := Min(W - 2*M, H - Y - AltTexto - M - 2*PontosMM);
  if Lado < 28 * PontosMM then
  begin
    FErro := 'Espaço insuficiente para o QR Code. Aumente a altura, remova a imagem ou reduza o texto.';
    Exit;
  end;
  if (FErro = '') and (ConteudoQR <> '') then
  begin
    FQR.Text := ConteudoQR;
    QX := (W-Lado) div 2;
    FQR.DesenharLegivel(B.Canvas, Rect(QX, Y, QX+Lado, Y+Lado));
  end;
  Inc(Y, Lado + 2*PontosMM);
  Texto(FChamada.Text, 3 * PontosMM, H-Y-M, False);
end;

procedure TfrmQRMidia.Atualizar(Sender: TObject);
var B: TBitmap;
begin
  if FAtualizando then Exit;
  if Sender = FContato then
  begin
    FAtualizando := True;
    FDetalhe.Clear;
    if FContato.Checked then FChamada.Text := 'Aponte a câmera e salve o contato'
    else FChamada.Text := 'Aponte a câmera e inicie a conversa';
    if FContato.Checked then FDetalheLabel.Caption := 'Nome do contato'
    else FDetalheLabel.Caption := 'Mensagem opcional';
    FAtualizando := False;
  end;
  Validar;
  if FDestino.Visible then FDestino.Text := ConteudoQR else FDestino.Clear;
  FVerLink.Visible := not WifiAtivo and not (FContato.Visible and FContato.Checked);
  FVerLink.Enabled := FErro = '';
  FPreview.Picture.Clear;
  B := TBitmap.Create;
  try
    try
      Desenhar(B);
      FPreview.Picture.Assign(B);
    except
      on E: Exception do FErro := 'Não foi possível gerar o QR Code: ' + E.Message;
    end;
  finally
    B.Free;
  end;
  FImprimir.Enabled := FErro = '';
  FSalvar.Enabled := FErro = '';
  FAviso.Font.Color := $392B21;
  if FErro <> '' then
  begin
    FAviso.Caption := FErro;
    FAviso.Font.Color := clMaroon;
  end
  else if FContato.Visible and FContato.Checked then
    FAviso.Caption := 'Ao ler o QR, salve o contato na agenda do celular.'
  else if FContato.Visible then
    FAviso.Caption := 'O QR abre a conversa no WhatsApp. A mensagem só será enviada após confirmação.'
  else if WifiAtivo then
    FAviso.Caption := 'Wi-Fi WPA. Quem tiver acesso ao QR Code poderá ler a senha da rede.'
  else
    FAviso.Caption := 'Prévia · ' + IntToStr(FLargura.Value) + ' x ' + IntToStr(FAltura.Value)
      + ' mm. O QR abre o link informado; o arquivo ou vídeo deve estar disponível nesse endereço.';
end;

procedure TfrmQRMidia.FinalidadeChange(Sender: TObject);
const
  Titulos: array[0..7] of string = (
    'Manual de instruções',
    'Assista ao vídeo',
    'Orientações de saúde',
    'Confira nosso cardápio',
    'Acesse nossa rede Wi-Fi',
    'Fale com o atendimento',
    'Avalie nosso atendimento',
    'Saiba mais'
  );
  Chamadas: array[0..7] of string = (
    'Aponte a câmera e acesse o manual',
    'Aponte a câmera e veja o tutorial',
    'Aponte a câmera e leia as orientações',
    'Aponte a câmera e veja os itens disponíveis',
    'Aponte a câmera para conectar',
    'Aponte a câmera e inicie a conversa',
    'Sua opinião leva menos de 1 minuto',
    'Aponte a câmera e descubra'
  );
begin
  if (FFinalidade.ItemIndex < Low(Titulos)) or (FFinalidade.ItemIndex > High(Titulos)) then
    Exit;
  FAtualizando := True;
  AjustarCampos;
  FTitulo.Text := Titulos[FFinalidade.ItemIndex];
  FChamada.Text := Chamadas[FFinalidade.ItemIndex];
  if FContato.Visible and FContato.Checked then FChamada.Text := 'Aponte a câmera e salve o contato';
  FAtualizando := False;
  TraduzirFormulario(Self);
  Atualizar(Self);
end;

procedure TfrmQRMidia.FormatoChange(Sender: TObject);
begin
  FAtualizando := True;
  if FFormato.ItemIndex = 1 then
  begin
    FLargura.Value := 190;
    FAltura.Value := 277;
  end
  else
  begin
    FLargura.Value := 90;
    FAltura.Value := 120;
  end;
  FAtualizando := False;
  TraduzirFormulario(Self);
  Atualizar(Self);
end;

procedure TfrmQRMidia.AplicarTopoValor(const Valor: string);
var
  Idx: Integer;
  Caminho, V: string;
begin
  FArte.Clear;
  FTopoValor := '';
  Idx := 0;
  V := Trim(Valor);
  if (V <> '') and (V <> '0') then
  begin
    Idx := StrToIntDef(V, -1);
    if (Idx >= 1) and (Idx <= High(ArquivosFundos)) then
    begin
      Caminho := PastaFundos + ArquivosFundos[Idx];
      if FileExists(Caminho) then
      begin
        try
          FArte.LoadFromFile(Caminho);
          FTopoValor := IntToStr(Idx);
        except
          FArte.Clear;
          Idx := 0;
        end;
      end
      else
        Idx := 0;
    end
    else
    begin
      Idx := IdxTopoEscolher;
      Caminho := V;
      if FileExists(Caminho) then
      begin
        try
          FArte.LoadFromFile(Caminho);
          FTopoValor := Caminho;
        except
          FArte.Clear;
          Idx := 0;
        end;
      end
      else
        Idx := 0;
    end;
  end;
  FFundo.OnChange := nil;
  FFundo.ItemIndex := Idx;
  FFundo.OnChange := @FundoChange;
  FTopoIdxAnterior := Idx;
end;

procedure TfrmQRMidia.FundoChange(Sender: TObject);
var
  D: TOpenPictureDialog;
  Caminho: string;
begin
  if FFundo.ItemIndex = IdxTopoEscolher then
  begin
    D := TOpenPictureDialog.Create(Self);
    try
      D.Title := 'Escolher imagem de topo';
      D.Filter := 'Imagens (*.png;*.jpg;*.jpeg;*.bmp)|*.png;*.jpg;*.jpeg;*.bmp|Todos os arquivos|*.*';
      if not EscolherImagem(D) then
      begin
        FFundo.OnChange := nil;
        FFundo.ItemIndex := FTopoIdxAnterior;
        FFundo.OnChange := @FundoChange;
        Exit;
      end;
      Caminho := D.FileName;
    finally
      D.Free;
    end;
    AplicarTopoValor(Caminho);
    if FTopoValor = '' then
      ShowMessage('Não foi possível abrir a imagem de topo: ' + Caminho);
  end
  else if FFundo.ItemIndex <= 0 then
    AplicarTopoValor('')
  else
  begin
    Caminho := IntToStr(FFundo.ItemIndex);
    AplicarTopoValor(Caminho);
    if FTopoValor = '' then
      ShowMessage('Fundo não encontrado: ' + PastaFundos + ArquivosFundos[FFundo.ItemIndex]);
  end;
  Atualizar(Self);
end;

procedure TfrmQRMidia.CarregarImagem(Sender: TObject);
var D: TOpenPictureDialog;
begin
  D := TOpenPictureDialog.Create(Self);
  try
    if not EscolherImagem(D) then Exit;
    try
      CarregarImagemArquivo(D.FileName);
    except
      on E: Exception do ShowMessage('Não foi possível abrir a imagem: ' + E.Message);
    end;
  finally
    D.Free;
  end;
end;

procedure TfrmQRMidia.CarregarImagemArquivo(const Caminho: string);
begin
  FImagem.LoadFromFile(Caminho);
  FCaminhoImagem := Caminho;
  Atualizar(Self);
end;

procedure TfrmQRMidia.RemoverImagem(Sender: TObject);
begin
  FImagem.Clear;
  FCaminhoImagem := '';
  Atualizar(Self);
end;

procedure TfrmQRMidia.AbrirLink(Sender: TObject);
var
  S: string;
begin
  if WifiAtivo then Exit;
  Validar;
  if FErro <> '' then
  begin
    ShowMessage(FErro);
    Exit;
  end;
  S := ConteudoQR;
  if (Pos('http://', LowerCase(S)) = 1) or (Pos('https://', LowerCase(S)) = 1) then
    OpenURL(S)
  else
    ShowMessage('Conteúdo do QR Code:' + LineEnding + LineEnding + S);
end;

procedure TfrmQRMidia.Salvar(Sender: TObject);
var D: TSaveDialog; PNG: TPortableNetworkGraphic;
begin
  Atualizar(Self);
  if FErro <> '' then Exit;
  D := TSaveDialog.Create(Self);
  PNG := TPortableNetworkGraphic.Create;
  try
    D.Filter := 'Imagem PNG|*.png';
    D.DefaultExt := 'png';
    if WifiAtivo then D.FileName := 'wifi.png' else D.FileName := 'manual-qrcode.png';
    D.Options := D.Options + [ofOverwritePrompt];
    if D.Execute then
    begin
      PNG.Assign(FPreview.Picture.Bitmap);
      PNG.SaveToFile(D.FileName);
    end;
  finally
    PNG.Free;
    D.Free;
  end;
end;

function MMRel(V: Double): Integer;
begin
  Result := Round(V * ScreenPPI / 25.4);
end;

procedure TfrmQRMidia.RelatorioNeedData(Sender: TObject; var MoreData: Boolean);
begin
  Inc(FIndiceRel);
  MoreData := FIndiceRel = 0;
end;

procedure TfrmQRMidia.BandaBeforePrint(Sender: TObject; var PrintIt: Boolean);
begin
  PrintIt := FIndiceRel = 0;
  if PrintIt then
    FImagemRel.Picture.Assign(FPreview.Picture.Bitmap);
end;

{ Impressão pelo Windows no formato relatório (FortesReport), igual ao
  Convencional/A4 e à impressão gráfica do assistente: página do tamanho do
  formato escolhido (largura x altura em mm), sem margens, uma etiqueta por
  página, com pré-visualização e escolha da impressora instalada. }
procedure TfrmQRMidia.ImprimirRelatorio(ApenasPrevia: Boolean);
var
  R: TRLReport;
  Banda: TRLBand;
  W, H: Integer;
begin
  if FPreview.Picture.Bitmap.Empty then Exit;
  W := FLargura.Value;
  H := FAltura.Value;
  R := TRLReport.Create(Self);
  try
    R.Title := 'Etiquetas QR Code';
    R.PageSetup.PaperSize := fpCustom;
    R.PageSetup.Orientation := poPortrait;
    R.PageSetup.PaperWidth := W;
    R.PageSetup.PaperHeight := H;
    R.Margins.LeftMargin := 0;
    R.Margins.TopMargin := 0;
    R.Margins.RightMargin := 0;
    R.Margins.BottomMargin := 0;
    if (FFormato.ItemIndex = 1) and (W <= 190) and (H <= 277) then
    begin
      { Cartaz A4: folha A4 real, arte centralizada com margens. }
      R.PageSetup.PaperSize := fpA4;
      R.Margins.LeftMargin := (210 - W) / 2;
      R.Margins.TopMargin := (297 - H) / 2;
    end;
    R.PrintDialog := True; // escolha da impressora instalada no Windows
    R.OnNeedData := @RelatorioNeedData;

    Banda := TRLBand.Create(R);
    Banda.Parent := R;
    Banda.BandType := btDetail;
    Banda.Height := MMRel(H);
    Banda.BeforePrint := @BandaBeforePrint;

    FImagemRel := TRLImage.Create(R);
    FImagemRel.Parent := Banda;
    FImagemRel.Stretch := True;
    FImagemRel.SetBounds(0, 0, MMRel(W), MMRel(H));

    FIndiceRel := -1;
    if ApenasPrevia then
      R.PreviewModal
    else
      R.Print;
  finally
    FImagemRel := nil;
    R.Free;
  end;
end;

procedure TfrmQRMidia.Imprimir(Sender: TObject);
begin
  Atualizar(Self);
  if FErro = '' then ImprimirRelatorio(True);
end;

end.
