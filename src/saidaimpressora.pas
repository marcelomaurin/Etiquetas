unit saidaimpressora;

{ Painel compartilhado de configuração de saída para o TAIPOSPrinter.

  Primeiro o usuário escolhe o protocolo de comunicação (TPrinterProtocol,
  unit imp_generico). Conforme o protocolo, o painel mostra somente os campos
  necessários:
    - ppNative ("Padrão Windows")  -> lista das impressoras instaladas;
    - ESC/POS, ZPL, EPL, TSPL      -> tipo de conexão (TPrinterInterface):
        piSerial   -> porta COM e velocidade;
        piEthernet -> IP/host e porta TCP (padrão 9100);
        piUsb      -> porta USB de impressão (USB001, USB002...) com envio RAW
                      direto ao dispositivo, sem driver (térmicas chinesas 58/80 mm). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, Controls, StdCtrls, ExtCtrls, Spin, Dialogs, Printers,
  aiposprinter, imp_generico, aiserial, uIdioma;

type
  {$if declared(piUsb) and declared(TUsbPrinterPortArray)}
  {$define POS_USB}
  {$else}
  TUsbPrinterPortArray = array of record
    Port, Description, HardwareId: string;
    Connected: Boolean;
  end;
  {$endif}
  TArrayProtocolos = array of TPrinterProtocol;

  { TPainelSaidaImpressora }

  TPainelSaidaImpressora = class(TPanel)
  private
    FProtocolos: TArrayProtocolos;
    FOnChange: TNotifyEvent;
    FAtualizando: Boolean;
    lblProtocolo: TLabel;
    cbProtocolo: TComboBox;
    lblConexao: TLabel;
    cbConexao: TComboBox;
    lblPortaSerial: TLabel;
    cbPortaSerial: TComboBox;
    lblVelocidade: TLabel;
    cbVelocidade: TComboBox;
    lblHost: TLabel;
    edHost: TEdit;
    lblPortaTcp: TLabel;
    sePortaTcp: TSpinEdit;
    lblImpressora: TLabel;
    cbImpressora: TComboBox;
    lblPortaUsb: TLabel;
    cbPortaUsb: TComboBox;
    btnAtualizarPortas: TButton;
    FPortasUsb: TUsbPrinterPortArray;
    function GetProtocolo: TPrinterProtocol;
    procedure SetProtocolo(AValue: TPrinterProtocol);
    function GetConexao: TPrinterInterface;
    function GetPortaSerial: string;
    function GetVelocidade: Integer;
    function GetHost: string;
    function GetPortaTcp: Integer;
    function GetImpressoraWindows: string;
    function GetPortaUsb: string;
    procedure CamposChange(Sender: TObject);
    procedure AtualizarPortasClick(Sender: TObject);
    procedure PosicionarBotaoAtualizar(var X: Integer);
    procedure Reorganizar;
    procedure Posicionar(ALabel: TLabel; AControl: TControl; var X: Integer);
    function CriarLabel(const ACaption: string): TLabel;
  public
    constructor Create(AOwner: TComponent); override;
    { Define quais protocolos aparecem no combo (na ordem informada). }
    procedure DefinirProtocolos(const AProtocolos: array of TPrinterProtocol);
    procedure CarregarImpressorasWindows;
    { Lista as portas seriais (COM) presentes no computador, mantendo a escolhida. }
    procedure CarregarPortasSeriais;
    { Lista as portas USB de impressão (conectadas primeiro), mantendo a escolhida. }
    procedure CarregarPortasUsb;
    { Valida os campos do protocolo escolhido; mostra a mensagem e foca o campo. }
    function Validar: Boolean;
    { Seleciona no objeto Printer (LCL) a impressora escolhida no Padrão Windows. }
    function AplicarImpressoraWindows: Boolean;
    { Copia protocolo, conexão e parâmetros para o componente. }
    procedure ConfigurarPOS(APos: TAIPOSPrinter);
    function Descricao: string;

    property Protocolo: TPrinterProtocol read GetProtocolo write SetProtocolo;
    property Conexao: TPrinterInterface read GetConexao;
    property PortaSerial: string read GetPortaSerial;
    property Velocidade: Integer read GetVelocidade;
    property Host: string read GetHost;
    property PortaTcp: Integer read GetPortaTcp;
    property ImpressoraWindows: string read GetImpressoraWindows;
    property PortaUsb: string read GetPortaUsb;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

function NomeProtocolo(AProtocolo: TPrinterProtocol): string;
function EnderecoIPv4Valido(const AValor: string): Boolean;

implementation

uses
  {$IFDEF MSWINDOWS}
  Registry,
  {$ENDIF}
  StrUtils, ailistprinters;

const
  ALTURA_LABEL = 18;
  TOPO_CONTROLE = 22;
  ESPACO = 16;

function NomeProtocolo(AProtocolo: TPrinterProtocol): string;
begin
  case AProtocolo of
    ppNative: Result := Tr('Padrão Windows (driver instalado)');
    ppEscPos: Result := Tr('ESC/POS (térmica de bobina)');
    ppZpl:    Result := Tr('ZPL (Zebra)');
    ppEpl:    Result := Tr('EPL (Zebra / Eltron)');
    ppTspl:   Result := Tr('TSPL (TSC / Argox / Elgin)');
  else
    Result := 'Protocolo ' + IntToStr(Ord(AProtocolo));
  end;
end;

function EnderecoIPv4Valido(const AValor: string): Boolean;
var
  Partes: TStringArray;
  I, N: Integer;
begin
  Result := False;
  Partes := AValor.Split(['.']);
  if Length(Partes) <> 4 then Exit;
  for I := 0 to 3 do
  begin
    if (Partes[I] = '') or (Length(Partes[I]) > 3) then Exit;
    if not TryStrToInt(Partes[I], N) then Exit;
    if (N < 0) or (N > 255) then Exit;
  end;
  Result := True;
end;

function SomenteDigitosEPontos(const S: string): Boolean;
var
  C: Char;
begin
  Result := S <> '';
  for C in S do
    if not (C in ['0'..'9', '.']) then Exit(False);
end;

{ TPainelSaidaImpressora }

constructor TPainelSaidaImpressora.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  BevelOuter := bvNone;
  Caption := '';
  Height := 52;
  Width := 720;

  lblProtocolo := CriarLabel('Protocolo de comunicação:');
  cbProtocolo := TComboBox.Create(Self);
  cbProtocolo.Parent := Self;
  cbProtocolo.Style := csDropDownList;
  cbProtocolo.Width := 230;
  cbProtocolo.OnChange := @CamposChange;

  lblConexao := CriarLabel('Conexão:');
  cbConexao := TComboBox.Create(Self);
  cbConexao.Parent := Self;
  cbConexao.Style := csDropDownList;
  cbConexao.Width := 150;
  cbConexao.Items.Add('Serial (porta COM)');    // piSerial
  cbConexao.Items.Add('Rede TCP/IP');           // piEthernet
  {$IFDEF POS_USB}
  cbConexao.Items.Add('USB');                   // piUsb
  {$ENDIF}
  cbConexao.ItemIndex := 0;
  cbConexao.OnChange := @CamposChange;

  lblPortaSerial := CriarLabel('Porta COM:');
  cbPortaSerial := TComboBox.Create(Self);
  cbPortaSerial.Parent := Self;
  cbPortaSerial.Width := 110;
  cbPortaSerial.Hint := 'Portas seriais (COM) presentes no computador';
  cbPortaSerial.ShowHint := True;

  lblVelocidade := CriarLabel('Velocidade (baud):');
  cbVelocidade := TComboBox.Create(Self);
  cbVelocidade.Parent := Self;
  cbVelocidade.Style := csDropDownList;
  cbVelocidade.Width := 120;
  cbVelocidade.Items.AddStrings(['9600', '19200', '38400', '57600', '115200']);
  cbVelocidade.ItemIndex := 0; // padrão do componente: 9600

  lblHost := CriarLabel('IP / host da impressora:');
  edHost := TEdit.Create(Self);
  edHost.Parent := Self;
  edHost.Width := 170;
  edHost.TextHint := 'ex.: 192.168.0.50';

  lblPortaTcp := CriarLabel('Porta TCP:');
  sePortaTcp := TSpinEdit.Create(Self);
  sePortaTcp.Parent := Self;
  sePortaTcp.Width := 90;
  sePortaTcp.MinValue := 1;
  sePortaTcp.MaxValue := 65535;
  sePortaTcp.Value := 9100;

  lblImpressora := CriarLabel('Impressora instalada no Windows:');
  cbImpressora := TComboBox.Create(Self);
  cbImpressora.Parent := Self;
  cbImpressora.Style := csDropDownList;
  cbImpressora.Width := 360;

  lblPortaUsb := CriarLabel('Porta USB da impressora:');
  cbPortaUsb := TComboBox.Create(Self);
  cbPortaUsb.Parent := Self;
  cbPortaUsb.Style := csDropDownList;
  cbPortaUsb.Width := 320;
  cbPortaUsb.OnChange := @CamposChange;

  btnAtualizarPortas := TButton.Create(Self);
  btnAtualizarPortas.Parent := Self;
  btnAtualizarPortas.Caption := 'Atualizar';
  btnAtualizarPortas.Width := 80;
  btnAtualizarPortas.Hint := 'Procurar novamente as portas conectadas';
  btnAtualizarPortas.ShowHint := True;
  btnAtualizarPortas.OnClick := @AtualizarPortasClick;

  DefinirProtocolos([ppNative, ppEscPos, ppZpl, ppEpl, ppTspl]);
  CarregarImpressorasWindows;
  CarregarPortasSeriais;
  CarregarPortasUsb;
  TraduzirControle(Self);
  Reorganizar;
end;

function TPainelSaidaImpressora.CriarLabel(const ACaption: string): TLabel;
begin
  Result := TLabel.Create(Self);
  Result.Parent := Self;
  Result.Caption := ACaption;
  Result.AutoSize := False;
  Result.Height := ALTURA_LABEL;
end;

procedure TPainelSaidaImpressora.DefinirProtocolos(
  const AProtocolos: array of TPrinterProtocol);
var
  I: Integer;
  Atual: TPrinterProtocol;
  TinhaAtual: Boolean;
begin
  TinhaAtual := cbProtocolo.ItemIndex >= 0;
  if TinhaAtual then
    Atual := GetProtocolo
  else
    Atual := ppNative;
  SetLength(FProtocolos, Length(AProtocolos));
  FAtualizando := True;
  try
    cbProtocolo.Items.Clear;
    for I := 0 to High(AProtocolos) do
    begin
      FProtocolos[I] := AProtocolos[I];
      cbProtocolo.Items.Add(NomeProtocolo(AProtocolos[I]));
    end;
    cbProtocolo.ItemIndex := 0;
    if TinhaAtual then
      for I := 0 to High(FProtocolos) do
        if FProtocolos[I] = Atual then
          cbProtocolo.ItemIndex := I;
  finally
    FAtualizando := False;
  end;
  { Um único protocolo (ex.: Convencional/A4 = só Padrão Windows): combo fixo. }
  cbProtocolo.Enabled := Length(FProtocolos) > 1;
  Reorganizar;
end;

procedure TPainelSaidaImpressora.CarregarImpressorasWindows;
var
  Anterior: string;
  Lista: TAIListPrinters;
begin
  Anterior := GetImpressoraWindows;
  cbImpressora.Items.Clear;
  try
    Lista := TAIListPrinters.Create(nil);
    try
      cbImpressora.Items.Assign(Lista.Printers);
      if Anterior = '' then Anterior := Lista.DefaultPrinter;
      cbImpressora.ItemIndex := cbImpressora.Items.IndexOf(Anterior);
    finally
      Lista.Free;
    end;
  except
    on E: Exception do
      MessageDlg('Impressoras', E.Message, mtWarning, [mbOK], 0);
  end;
end;

procedure TPainelSaidaImpressora.CarregarPortasUsb;
var
  Anterior, S: string;
  I, Sel: Integer;
begin
  Anterior := GetPortaUsb;
  try
  {$IFDEF POS_USB}
    FPortasUsb := TAIPOSPrinter.EnumUsbPrinterPorts;
  {$ENDIF}
  except
    FPortasUsb := nil;
  end;
  Sel := -1;
  cbPortaUsb.Items.BeginUpdate;
  try
    cbPortaUsb.Items.Clear;
    for I := 0 to High(FPortasUsb) do
    begin
      S := FPortasUsb[I].Port;
      if FPortasUsb[I].Description <> '' then
        S := S + ' - ' + FPortasUsb[I].Description;
      if FPortasUsb[I].HardwareId <> '' then
        S := S + ' [' + FPortasUsb[I].HardwareId + ']';
      if not FPortasUsb[I].Connected then
        S := S + ' ' + Tr('(desconectada)');
      cbPortaUsb.Items.Add(S);
      if (Sel < 0) and (Anterior <> '') and SameText(FPortasUsb[I].Port, Anterior) then
        Sel := I;
    end;
  finally
    cbPortaUsb.Items.EndUpdate;
  end;
  { Sem escolha anterior: a primeira da lista (as conectadas vêm primeiro). }
  if (Sel < 0) and (cbPortaUsb.Items.Count > 0) then
    Sel := 0;
  cbPortaUsb.ItemIndex := Sel;
end;

function NumeroDaPortaCom(const S: string): Integer;
begin
  if SameText(Copy(S, 1, 3), 'COM') then
    Result := StrToIntDef(Copy(S, 4, MaxInt), MaxInt)
  else
    Result := MaxInt;
end;

function OrdenarPortasCom(List: TStringList; Index1, Index2: Integer): Integer;
begin
  Result := CompareValue(NumeroDaPortaCom(List[Index1]), NumeroDaPortaCom(List[Index2]));
  if Result = 0 then
    Result := CompareText(List[Index1], List[Index2]);
end;

procedure TPainelSaidaImpressora.CarregarPortasSeriais;
var
  Lista, Nomes: TStringList;
  Anterior, S: string;
  I: Integer;
  {$IFDEF MSWINDOWS}
  Reg: TRegistry;
  {$ELSE}
  SR: TSearchRec;
  Padrao: string;
  {$ENDIF}
begin
  Anterior := GetPortaSerial;
  Lista := TStringList.Create;
  Nomes := TStringList.Create;
  try
    Lista.Duplicates := dupIgnore;
    {$IFDEF MSWINDOWS}
    { Portas COM presentes agora (USB-serial conectado, Bluetooth, placa-mãe). }
    Reg := TRegistry.Create(KEY_READ);
    try
      Reg.RootKey := HKEY_LOCAL_MACHINE;
      if Reg.OpenKeyReadOnly('HARDWARE\DEVICEMAP\SERIALCOMM') then
      begin
        Reg.GetValueNames(Nomes);
        for I := 0 to Nomes.Count - 1 do
        begin
          S := UpperCase(Trim(Reg.ReadString(Nomes[I])));
          if (S <> '') and (Lista.IndexOf(S) < 0) then
            Lista.Add(S);
        end;
        Reg.CloseKey;
      end;
    except
      { sem acesso ao registro: lista vazia }
    end;
    Reg.Free;
    {$ELSE}
    for Padrao in ['/dev/ttyUSB*', '/dev/ttyACM*', '/dev/ttyS*'] do
      if FindFirst(Padrao, faAnyFile, SR) = 0 then
      try
        repeat
          Lista.Add('/dev/' + SR.Name);
        until FindNext(SR) <> 0;
      finally
        FindClose(SR);
      end;
    {$ENDIF}
    Lista.CustomSort(@OrdenarPortasCom);
    cbPortaSerial.Items.Assign(Lista);
  finally
    Nomes.Free;
    Lista.Free;
  end;
  if (Anterior <> '') and (cbPortaSerial.Items.IndexOf(Anterior) >= 0) then
    cbPortaSerial.ItemIndex := cbPortaSerial.Items.IndexOf(Anterior)
  else if cbPortaSerial.Items.Count > 0 then
    cbPortaSerial.ItemIndex := 0
  else
    cbPortaSerial.Text := '';
end;

procedure TPainelSaidaImpressora.PosicionarBotaoAtualizar(var X: Integer);
begin
  { Botão ao lado da lista de portas, alinhado ao combo. }
  btnAtualizarPortas.Visible := True;
  btnAtualizarPortas.SetBounds(X - ESPACO + 6, TOPO_CONTROLE, btnAtualizarPortas.Width,
    cbPortaSerial.Height);
  X := btnAtualizarPortas.Left + btnAtualizarPortas.Width + ESPACO;
end;

procedure TPainelSaidaImpressora.AtualizarPortasClick(Sender: TObject);
begin
  if GetProtocolo = ppNative then
  begin
    Printer.Refresh;
    CarregarImpressorasWindows;
    CamposChange(Sender);
    Exit;
  end;
  CarregarPortasSeriais;
  CarregarPortasUsb;
  {$IFDEF POS_USB}
  if (GetConexao = piUsb) and (cbPortaUsb.Items.Count = 0) then
    MessageDlg('Configuração de saída',
      'Nenhuma impressora USB foi encontrada.' + sLineBreak +
      'Conecte o cabo USB, ligue a impressora e clique em "Atualizar" novamente.',
      mtInformation, [mbOK], 0)
  else if (GetConexao = piSerial) and (cbPortaSerial.Items.Count = 0) then
  {$ELSE}
  if (GetConexao = piSerial) and (cbPortaSerial.Items.Count = 0) then
  {$ENDIF}
    MessageDlg('Configuração de saída',
      'Nenhuma porta serial (COM) foi encontrada neste computador.' + sLineBreak +
      'Para USB, selecione o driver Windows ou USB direto se disponível.',
      mtInformation, [mbOK], 0);
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

function TPainelSaidaImpressora.GetPortaUsb: string;
begin
  if Assigned(cbPortaUsb) and (cbPortaUsb.ItemIndex >= 0) and
     (cbPortaUsb.ItemIndex <= High(FPortasUsb)) then
    Result := FPortasUsb[cbPortaUsb.ItemIndex].Port
  else
    Result := '';
end;

function TPainelSaidaImpressora.GetProtocolo: TPrinterProtocol;
begin
  if (cbProtocolo.ItemIndex >= 0) and (cbProtocolo.ItemIndex <= High(FProtocolos)) then
    Result := FProtocolos[cbProtocolo.ItemIndex]
  else
    Result := ppNative;
end;

procedure TPainelSaidaImpressora.SetProtocolo(AValue: TPrinterProtocol);
var
  I: Integer;
begin
  for I := 0 to High(FProtocolos) do
    if FProtocolos[I] = AValue then
    begin
      FAtualizando := True;
      try
        cbProtocolo.ItemIndex := I;
      finally
        FAtualizando := False;
      end;
      Reorganizar;
      Exit;
    end;
end;

function TPainelSaidaImpressora.GetConexao: TPrinterInterface;
begin
  case cbConexao.ItemIndex of
    1: Result := piEthernet;
  {$IFDEF POS_USB}
    2: Result := piUsb;
  {$ENDIF}
  else
    Result := piSerial;
  end;
end;

function TPainelSaidaImpressora.GetPortaSerial: string;
begin
  Result := UpperCase(Trim(cbPortaSerial.Text));
end;

function TPainelSaidaImpressora.GetVelocidade: Integer;
begin
  Result := StrToIntDef(cbVelocidade.Text, 9600);
end;

function TPainelSaidaImpressora.GetHost: string;
begin
  Result := Trim(edHost.Text);
end;

function TPainelSaidaImpressora.GetPortaTcp: Integer;
begin
  Result := sePortaTcp.Value;
end;

function TPainelSaidaImpressora.GetImpressoraWindows: string;
begin
  if cbImpressora.ItemIndex >= 0 then
    Result := cbImpressora.Items[cbImpressora.ItemIndex]
  else
    Result := '';
end;

procedure TPainelSaidaImpressora.CamposChange(Sender: TObject);
begin
  if FAtualizando then Exit;
  Reorganizar;
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TPainelSaidaImpressora.Posicionar(ALabel: TLabel; AControl: TControl;
  var X: Integer);
begin
  ALabel.Visible := True;
  AControl.Visible := True;
  ALabel.SetBounds(X, 0, AControl.Width, ALTURA_LABEL);
  AControl.Left := X;
  AControl.Top := TOPO_CONTROLE;
  X := X + AControl.Width + ESPACO;
end;

procedure TPainelSaidaImpressora.Reorganizar;
var
  X: Integer;
  Nativo: Boolean;
begin
  DisableAlign;
  try
    lblConexao.Visible := False;     cbConexao.Visible := False;
    lblPortaSerial.Visible := False; cbPortaSerial.Visible := False;
    lblVelocidade.Visible := False;  cbVelocidade.Visible := False;
    lblHost.Visible := False;        edHost.Visible := False;
    lblPortaTcp.Visible := False;    sePortaTcp.Visible := False;
    lblImpressora.Visible := False;  cbImpressora.Visible := False;
    lblPortaUsb.Visible := False;    cbPortaUsb.Visible := False;
    btnAtualizarPortas.Visible := False;

    X := 0;
    Posicionar(lblProtocolo, cbProtocolo, X);
    Nativo := GetProtocolo = ppNative;
    if Nativo then
    begin
      Posicionar(lblImpressora, cbImpressora, X);
      PosicionarBotaoAtualizar(X);
    end
    else
    begin
      Posicionar(lblConexao, cbConexao, X);
      if GetConexao = piSerial then
      begin
        Posicionar(lblPortaSerial, cbPortaSerial, X);
        PosicionarBotaoAtualizar(X);
        Posicionar(lblVelocidade, cbVelocidade, X);
      end
  {$IFDEF POS_USB}
      else if GetConexao = piUsb then
      begin
        Posicionar(lblPortaUsb, cbPortaUsb, X);
        PosicionarBotaoAtualizar(X);
      end
  {$ENDIF}
      else
      begin
        Posicionar(lblHost, edHost, X);
        Posicionar(lblPortaTcp, sePortaTcp, X);
      end;
    end;
    Width := Max(X - ESPACO, 1);
  finally
    EnableAlign;
  end;
end;

function TPainelSaidaImpressora.Validar: Boolean;

  function Falha(const Msg: string; AControl: TWinControl): Boolean;
  begin
    MessageDlg('Configuração de saída', Msg, mtWarning, [mbOK], 0);
    if AControl.CanFocus then
      AControl.SetFocus;
    Result := False;
  end;

var
  P: string;
  I: Integer;
begin
  Result := True;
  if GetProtocolo = ppNative then
  begin
    if cbImpressora.ItemIndex < 0 then
      Exit(Falha('Nenhuma impressora instalada no Windows foi encontrada.' + sLineBreak +
        'Instale a impressora ou escolha outro protocolo de comunicação.', cbProtocolo));
    Exit;
  end;

  if GetConexao = piSerial then
  begin
    P := GetPortaSerial;
    { Porta USB digitada no campo serial: leva o usuário para a conexão USB. }
    if Copy(P, 1, 3) = 'USB' then
    begin
  {$IFDEF POS_USB}
      CarregarPortasUsb;
      for I := 0 to High(FPortasUsb) do
        if SameText(FPortasUsb[I].Port, P) then
          cbPortaUsb.ItemIndex := I;
      cbConexao.ItemIndex := 2; // piUsb
      Reorganizar;
      if Assigned(FOnChange) then
        FOnChange(Self);
      Exit(Falha('"' + P + '" é uma porta USB, não serial.' + sLineBreak +
        'A conexão foi trocada para "USB". Confira a porta e tente de novo.', cbPortaUsb));
  {$ELSE}
      Exit(Falha('Use o driver Windows para USB nesta versão da biblioteca.', cbProtocolo));
  {$ENDIF}
    end;
    if P = '' then
      Exit(Falha('Nenhuma porta serial selecionada.' + sLineBreak +
        'Conecte a impressora e clique em "Atualizar". Se ela é USB, escolha a conexão "USB".',
        cbPortaSerial));
    if (Copy(P, 1, 3) = 'COM') and (StrToIntDef(Copy(P, 4, MaxInt), 0) <= 0) then
      Exit(Falha('Porta serial inválida: "' + P + '". Use o formato COM1, COM2...', cbPortaSerial));
    if (Copy(P, 1, 3) = 'COM') and (cbPortaSerial.Items.IndexOf(P) < 0) then
      Exit(Falha('A porta ' + P + ' não existe neste computador agora.' + sLineBreak +
        'Portas seriais encontradas: ' +
        IfThen(cbPortaSerial.Items.Count > 0, cbPortaSerial.Items.CommaText, 'nenhuma') + '.',
        cbPortaSerial));
  end
  {$IFDEF POS_USB}
  else if GetConexao = piUsb then
  begin
    if cbPortaUsb.Items.Count = 0 then
      CarregarPortasUsb;
    if (cbPortaUsb.ItemIndex < 0) or (cbPortaUsb.ItemIndex > High(FPortasUsb)) then
      Exit(Falha('Nenhuma impressora USB foi encontrada.' + sLineBreak +
        'Conecte o cabo USB, ligue a impressora e clique em "Atualizar".', cbPortaUsb));
    if not FPortasUsb[cbPortaUsb.ItemIndex].Connected then
      Exit(Falha('A impressora da porta ' + GetPortaUsb + ' está desconectada.' + sLineBreak +
        'Verifique o cabo USB e se ela está ligada, depois clique em "Atualizar".', cbPortaUsb));
  end
  {$ENDIF}
  else
  begin
    if GetHost = '' then
      Exit(Falha('Informe o IP da impressora na rede (ex.: 192.168.0.50).', edHost));
    if SomenteDigitosEPontos(GetHost) and not EnderecoIPv4Valido(GetHost) then
      Exit(Falha('IP inválido: "' + GetHost + '". Use quatro números de 0 a 255 separados por ponto.', edHost));
  end;
end;

function TPainelSaidaImpressora.AplicarImpressoraWindows: Boolean;
var Idx: Integer;
begin
  Result := False;
  if cbImpressora.ItemIndex < 0 then Exit;
  try
    Idx := Printer.Printers.IndexOf(GetImpressoraWindows);
    if Idx < 0 then Exit;
    Printer.PrinterIndex := Idx;
    Result := (Printer.PrinterIndex = Idx) and SameText(Printer.Printers[Idx], GetImpressoraWindows);
  except
    Result := False;
  end;
end;

procedure TPainelSaidaImpressora.ConfigurarPOS(APos: TAIPOSPrinter);
begin
  APos.Protocol := GetProtocolo;
  if GetProtocolo = ppNative then
  begin
    { Padrão Windows do componente: impressora instalada escolhida pelo nome. }
    APos.PrinterName := GetImpressoraWindows;
    Exit;
  end;
  APos.InterfaceType := GetConexao;
  if GetConexao = piSerial then
  begin
    APos.DeviceName := TAISerialModem.NormalizeDeviceName(GetPortaSerial);
    APos.SerialBaud := GetVelocidade;
  end
  {$IFDEF POS_USB}
  else if GetConexao = piUsb then
    APos.DeviceName := GetPortaUsb
  {$ENDIF}
  else
  begin
    APos.Host := GetHost;
    APos.Port := GetPortaTcp;
  end;
end;

function TPainelSaidaImpressora.Descricao: string;
begin
  Result := NomeProtocolo(GetProtocolo);
  if GetProtocolo = ppNative then
    Result := Result + ' · ' + GetImpressoraWindows
  else if GetConexao = piSerial then
    Result := Result + Format(' · serial %s a %d baud', [GetPortaSerial, GetVelocidade])
  {$IFDEF POS_USB}
  else if GetConexao = piUsb then
    Result := Result + ' · USB ' + GetPortaUsb
  {$ENDIF}
  else
    Result := Result + Format(' · rede %s:%d', [GetHost, GetPortaTcp]);
end;

end.
