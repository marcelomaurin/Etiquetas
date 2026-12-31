unit pix;

{$mode objfpc}{$H+}{$codepage utf8}

interface

uses Classes, SysUtils, Forms, Controls, Graphics, StdCtrls, ExtCtrls;

type
  TfrmPIX = class(TForm)
    procedure FormCreate(Sender: TObject);
  private
    Chave, Valor, Nome, Cidade: TEdit;
    Imagem: TImage;
    Livre, Lembrar: TCheckBox;
    Saida: TComboBox;
    CodigoPix: TEdit;
    Alterando: Boolean;
    Aviso, Perfil: TLabel;
    Copiar, Imprimir, Editar: TButton;
    Payload, Arquivo: string;
    procedure EditarCodigo(Sender: TObject);
    procedure TrocarValor(Sender: TObject);
    procedure Invalidar(Sender: TObject);
    procedure Configurar(Sender: TObject);
    procedure Gerar(Sender: TObject);
    procedure Executar(Sender: TObject);
  public
    procedure SelecionarPapel(Tipo: Integer);
    procedure CarregarPerfil(const Caminho: string);
  end;

var frmPIX: TfrmPIX;

implementation

uses IniFiles, Dialogs, Clipbrd, pixpos58, pixbrcode;
{$R *.lfm}

procedure TfrmPIX.FormCreate(Sender: TObject);
  function Rotulo(const S: string; Y: Integer): TLabel;
  begin
    Result := TLabel.Create(Self);
    Result.Parent := Self;
    Result.AutoSize := False;
    Result.WordWrap := True;
    Result.SetBounds(20,Y,340,40);
    Result.Caption := S;
  end;
  function Campo(const Id, S: string; Y: Integer): TEdit;
  begin
    Result := TEdit.Create(Self);
    Result.Parent := Self;
    Result.Name := Id;
    Result.TextHint := S;
    Result.AccessibleName := S;
    Result.SetBounds(20,Y,340,30);
    Result.OnChange := @Invalidar;
  end;
  function Botao(const S: string; X,Y,W: Integer; Evento: TNotifyEvent): TButton;
  begin
    Result := TButton.Create(Self);
    Result.Parent := Self;
    Result.Caption := S;
    Result.SetBounds(X,Y,W,36);
    Result.OnClick := Evento;
  end;
begin
  Rotulo('Chave Pix',16);
  Chave := Campo('ChavePix','CPF/CNPJ, +55, e-mail ou chave aleatória',40);
  Rotulo('Valor (R$)',82);
  Livre := TCheckBox.Create(Self);
  Livre.Parent := Self;
  Livre.Name := 'ValorLivre';
  Livre.Caption := 'Cliente digita o valor';
  Livre.SetBounds(135,78,220,24);
  Livre.OnChange := @TrocarValor;
  Valor := Campo('ValorPixBR','Exemplo 26,90',106);
  Perfil := Rotulo('',158);
  Nome := Campo('RecebedorPix','Nome sem acentos (até 25 caracteres)',188);
  Cidade := Campo('CidadePix','Cidade sem acentos (até 15 caracteres)',226);
  Editar := Botao('Alterar recebedor',20,266,340,@Configurar);
  Lembrar := TCheckBox.Create(Self);
  Lembrar.Parent := Self;
  Lembrar.SetBounds(20,266,340,32);
  Lembrar.Caption := 'Lembrar nome e cidade neste computador';
  Saida := TComboBox.Create(Self);
  Saida.Parent := Self;
  Saida.Name := 'PapelPix';
  Saida.Style := csDropDownList;
  Saida.SetBounds(20,422,340,30);
  Saida.Items.AddStrings(['Ribbon / etiqueta (driver)', 'POS-80 (driver)', 'POS-58 (driver)', 'Folha A4 (driver)']);
  {$ifdef windows}Saida.Items.Add('POS-58 USB direta (0416:5011)');{$endif}
  Saida.ItemIndex := 0;
  Rotulo('Pix Copia e Cola editável. Para importar, cole o código e clique em Gerar QR Code.',524).Width := 740;
  CodigoPix := Campo('CodigoPix','Cole aqui um Pix estático ou use os campos acima',551);
  CodigoPix.Width := 742;
  CodigoPix.OnChange := @EditarCodigo;
  Botao('Gerar QR Code',20,318,340,@Gerar).Name := 'GerarPix';
  Copiar := Botao('Copiar Pix',20,366,160,@Executar);
  Imprimir := Botao('Imprimir',190,366,170,@Executar);
  Imprimir.Name := 'ImprimirPix';
  Aviso := Rotulo('',462);
  Aviso.Height := 60;
  Imagem := TImage.Create(Self);
  Imagem.Parent := Self;
  Imagem.Name := 'PreviaPix';
  Imagem.SetBounds(382,12,384,500);
  CarregarPerfil(GetAppConfigDir(False) + 'recebedor-pix.ini');
end;

procedure TfrmPIX.SelecionarPapel(Tipo: Integer);
begin
  if Tipo in [0..3] then Saida.ItemIndex := Tipo;
end;

procedure TfrmPIX.EditarCodigo(Sender: TObject);
begin
  if Alterando then Exit;
  Invalidar(CodigoPix);
  if CodigoPix.Text <> '' then
    Aviso.Caption := 'Clique em Gerar QR Code para validar e conferir os dados do código colado.';
end;

procedure TfrmPIX.TrocarValor(Sender: TObject);
begin
  Valor.Enabled := not Livre.Checked;
  if Livre.Checked then Valor.Clear;
  Invalidar(Sender);
end;

procedure TfrmPIX.CarregarPerfil(const Caminho: string);
var Ini: TMemIniFile;
begin
  Arquivo := Caminho;
  Ini := TMemIniFile.Create(Arquivo);
  try
    Nome.Text := Ini.ReadString('Pix','Nome','');
    Cidade.Text := Ini.ReadString('Pix','Cidade','');
  finally Ini.Free end;
  Invalidar(nil);
  if (Nome.Text = '') or (Cidade.Text = '') then Configurar(nil)
  else begin
    Lembrar.Visible := False;
    Nome.Visible := False;
    Cidade.Visible := False;
    Perfil.Caption := Nome.Text + ' / ' + Cidade.Text;
    Editar.Visible := True;
  end;
end;

procedure TfrmPIX.Configurar(Sender: TObject);
begin
  Invalidar(nil);
  Perfil.Caption := 'Dados do recebedor';
  Lembrar.Visible := True;
  Nome.Visible := True;
  Cidade.Visible := True;
  Editar.Visible := False;
end;

procedure TfrmPIX.Invalidar(Sender: TObject);
begin
  if Alterando then Exit;
  if Sender <> CodigoPix then begin
    Alterando := True;
    try CodigoPix.Clear finally Alterando := False end;
  end;
  Payload := '';
  Imagem.Picture.Clear;
  Imprimir.Enabled := False;
  Copiar.Enabled := False;
  Aviso.Caption := 'Telefone com +55 e DDD. CPF ou CNPJ apenas com dígitos. Confira o destinatário no aplicativo do banco.';
end;

procedure TfrmPIX.Gerar(Sender: TObject);
var B: TBitmap; Ini: TMemIniFile; Codigo, K, N, C, V: string; Importado: Boolean;
begin
  Invalidar(CodigoPix);
  try
    Codigo := Trim(CodigoPix.Text);
    Importado := Codigo <> '';
    if Importado then
      LerPixEstatico(Codigo,K,N,C,V)
    else begin
      K := Trim(Chave.Text);
      N := Trim(Nome.Text);
      C := Trim(Cidade.Text);
      if Livre.Checked then V := '' else V := ValorPix(Valor.Text);
      Codigo := PixEstaticoBR(K,N,C,V,'');
    end;
    B := DesenharPix('PAGAMENTO',V,N,Codigo);
    try
      if not Importado and Nome.Visible and Lembrar.Checked then
      begin
        if not ForceDirectories(ExtractFileDir(Arquivo)) then
          raise Exception.Create('Não foi possível criar a pasta de configuração.');
        Ini := TMemIniFile.Create(Arquivo);
        try
          Ini.WriteString('Pix','Nome',Trim(Nome.Text));
          Ini.WriteString('Pix','Cidade',Trim(Cidade.Text));
          Ini.UpdateFile;
        finally Ini.Free end;
        CarregarPerfil(Arquivo);
      end;
      Alterando := True;
      try
        if Importado then begin
          if (N <> Nome.Text) or (C <> Cidade.Text) then begin
            Configurar(nil);
            Lembrar.Checked := False;
          end;
          Nome.Text := N;
          Cidade.Text := C;
          Chave.Text := K;
          Livre.Checked := V = '';
          Valor.Text := StringReplace(V,'.',',',[]);
        end;
        CodigoPix.Text := Codigo;
      finally Alterando := False end;
      Imagem.Picture.Assign(B);
      Payload := Codigo;
      Copiar.Enabled := True;
      Imprimir.Enabled := True;
    finally B.Free end;
  except
    on E: Exception do begin Invalidar(CodigoPix); Aviso.Caption := E.Message end;
  end;
end;

procedure TfrmPIX.Executar(Sender: TObject);
const Larguras: array[0..3] of Integer = (76,68,48,90);
var Descricao: string;
begin
  if Payload = '' then Exit;
  if Sender = Copiar then begin Clipboard.AsText := Payload; Exit end;
  if Livre.Checked then Descricao := 'sem valor fixo'
  else Descricao := 'de R$ ' + StringReplace(ValorPix(Valor.Text),'.',',',[]);
  if MessageDlg('Imprimir Pix ' + Descricao + ' para a chave ' + Trim(Chave.Text) + '?',
    mtConfirmation,[mbYes,mbNo],0) <> mrYes then Exit;
  {$ifdef windows}
  if Saida.ItemIndex = 4 then begin EnviarUSB58(Raster58(Imagem.Picture.Bitmap)); Exit end;
  {$endif}
  if Saida.ItemIndex in [0..3] then
    ImprimirPixDriver(Imagem.Picture.Bitmap,Larguras[Saida.ItemIndex]);
end;
end.
