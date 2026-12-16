unit papelmodelo;

{ Tamanho do papel por modelo de etiqueta.

  Cada modelo tem um tamanho padrão (em mm) definido no código. O usuário pode
  trocar esse tamanho pelo botão "Tamanho do papel..." e o valor fica gravado em
  papel_modelos.ini, na pasta de configuração do programa.

  Na impressão pelo Windows, o tamanho do modelo é aplicado à impressora antes
  de abrir o trabalho, sem depender do papel configurado no driver:
    1. procura, entre os papéis que o driver oferece, um com a mesma medida;
    2. se não houver, cadastra um formulário do Windows com a medida do modelo
       ("Etiqueta 51x25 mm") e o seleciona;
    3. em último caso, pede o tamanho livre (DMPAPER_USER) com largura/altura.
  Depois a página é desenhada em escala 100%, a partir do canto do papel. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Math, IniFiles, Forms, Controls, StdCtrls, ExtCtrls, Spin,
  Graphics, Dialogs, Printers, RLReport, RLMetaFile;

type
  TPapelImpressora = record
    Codigo: Integer;
    Nome: string;
    Largura: Double; // mm
    Altura: Double;  // mm
  end;
  TPapeisImpressora = array of TPapelImpressora;

{ Configuração por modelo }
function ArquivoPapelModelos: string;
procedure ObterPapelModelo(const Chave: string; PadraoW, PadraoH: Double;
  out W, H: Double);
function PapelModeloPersonalizado(const Chave: string): Boolean;
procedure SalvarPapelModelo(const Chave: string; W, H: Double);
procedure RestaurarPapelModelo(const Chave: string);
function EditarPapelModelo(AOwner: TComponent; const Chave, Descricao: string;
  PadraoW, PadraoH: Double): Boolean;

{ Impressora do Windows }
function ListarPapeisImpressora: TPapeisImpressora;
function AplicarPapelImpressora(W, H: Double; out Detalhe: string): Boolean;

{ Imprime as páginas já preparadas do relatório no papel W x H mm.
  Retorna '' quando a impressora aceitou o papel, ou um aviso para o usuário. }
function ImprimirRelatorioNoPapel(R: TRLReport; W, H: Double;
  const Titulo: string = ''): string;

{ Abre um trabalho com o papel W x H mm e devolve o deslocamento (em pontos da
  impressora) do canto do papel em relação à área imprimível. Feche com
  FinalizarTrabalhoNoPapel, que também devolve à impressora o papel que ela
  tinha antes (para não afetar outras telas que imprimem no papel do driver). }
function IniciarTrabalhoNoPapel(W, H: Double; const Titulo: string;
  out DeslocX, DeslocY: Integer; out Aviso: string): Boolean;
procedure FinalizarTrabalhoNoPapel(Cancelar: Boolean = False);

implementation

{$IFDEF MSWINDOWS}
uses
  Windows, OSPrinters, WinUtilPrn;

type
  TFormInfo1W = record
    Flags: DWORD;
    pName: PWideChar;
    Size: TSize;           // milésimos de mm
    ImageableArea: TRect;  // milésimos de mm
  end;

function AddFormW_(hPrinter: THandle; Level: DWORD; pForm: Pointer): BOOL;
  stdcall; external 'winspool.drv' name 'AddFormW';

const
  CAP_PAPERS = 2;      // DC_PAPERS
  CAP_PAPERSIZE = 3;   // DC_PAPERSIZE
  CAP_PAPERNAMES = 16; // DC_PAPERNAMES
  PAPEL_LIVRE = 256;   // DMPAPER_USER
  CAMPO_ORIENTACAO = $00000001;
  CAMPO_PAPEL = $00000002;
  CAMPO_ALTURA = $00000004;
  CAMPO_LARGURA = $00000008;
  CAMPO_FORMULARIO = $00010000;
  ENTRADA_SAIDA = 2 or 8; // DM_OUT_BUFFER or DM_IN_BUFFER
  ACESSO_USO = $00000008;    // PRINTER_ACCESS_USE
  ACESSO_ADMIN = $00000004;  // PRINTER_ACCESS_ADMINISTER
  DESLOC_X = 112; // PHYSICALOFFSETX
  DESLOC_Y = 113; // PHYSICALOFFSETY
  LARG_FISICA = 110; // PHYSICALWIDTH
  ALT_FISICA = 111;  // PHYSICALHEIGHT
{$ENDIF}

const
  TOLERANCIA_MM = 1.0;

var
  FmtPonto: TFormatSettings;
  { Cópia do DEVMODE antes de trocar o papel, para restaurar depois. }
  FPapelOriginal: array of Byte;
  FImpressoraOriginal: Integer = -1;
  FOrientacaoOriginal: TPrinterOrientation = poPortrait;

function Mm(V: Double): string;
begin
  Result := FormatFloat('0.##', V, FmtPonto);
end;

{ ---------------- Configuração por modelo ---------------- }

function ArquivoPapelModelos: string;
var
  Pasta: string;
begin
  Pasta := IncludeTrailingPathDelimiter(GetAppConfigDir(False));
  if not DirectoryExists(Pasta) then
    ForceDirectories(Pasta);
  Result := Pasta + 'papel_modelos.ini';
end;

function LerMedida(Ini: TIniFile; const Chave, Nome: string; Padrao: Double): Double;
begin
  Result := StrToFloatDef(Ini.ReadString(Chave, Nome, ''), Padrao, FmtPonto);
  if (Result < 5) or (Result > 2000) then
    Result := Padrao;
end;

procedure ObterPapelModelo(const Chave: string; PadraoW, PadraoH: Double;
  out W, H: Double);
var
  Ini: TIniFile;
begin
  W := PadraoW;
  H := PadraoH;
  if Chave = '' then Exit;
  try
    Ini := TIniFile.Create(ArquivoPapelModelos);
    try
      W := LerMedida(Ini, Chave, 'largura_mm', PadraoW);
      H := LerMedida(Ini, Chave, 'altura_mm', PadraoH);
    finally
      Ini.Free;
    end;
  except
    W := PadraoW;
    H := PadraoH;
  end;
end;

function PapelModeloPersonalizado(const Chave: string): Boolean;
var
  Ini: TIniFile;
begin
  Result := False;
  if Chave = '' then Exit;
  try
    Ini := TIniFile.Create(ArquivoPapelModelos);
    try
      Result := Ini.ValueExists(Chave, 'largura_mm');
    finally
      Ini.Free;
    end;
  except
    Result := False;
  end;
end;

procedure SalvarPapelModelo(const Chave: string; W, H: Double);
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(ArquivoPapelModelos);
  try
    Ini.WriteString(Chave, 'largura_mm', Mm(W));
    Ini.WriteString(Chave, 'altura_mm', Mm(H));
  finally
    Ini.Free;
  end;
end;

procedure RestaurarPapelModelo(const Chave: string);
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(ArquivoPapelModelos);
  try
    Ini.EraseSection(Chave);
  finally
    Ini.Free;
  end;
end;

{ ---------------- Impressora do Windows ---------------- }

{$IFDEF MSWINDOWS}
function DispositivoAtual(out PDev: TPrinterDevice): Boolean;
begin
  PDev := nil;
  Result := (Printer.Printers.Count > 0) and (Printer.PrinterIndex >= 0);
  if not Result then Exit;
  PDev := TPrinterDevice(Printer.Printers.Objects[Printer.PrinterIndex]);
  Result := Assigned(PDev) and Assigned(PDev.DevModeW);
end;
{$ENDIF}

function ListarPapeisImpressora: TPapeisImpressora;
{$IFDEF MSWINDOWS}
type
  TNomePapel = array[0..63] of WideChar;
var
  PDev: TPrinterDevice;
  Nome, Porta, NomeW: WideString;
  N, I: Integer;
  Codigos: array of Word;
  Medidas: array of TPoint;
  Nomes: array of TNomePapel;
begin
  Result := nil;
  if not DispositivoAtual(PDev) then Exit;
  Nome := UTF8Decode(PDev.Name);
  Porta := UTF8Decode(PDev.Port);
  N := DeviceCapabilitiesW(PWideChar(Nome), PWideChar(Porta), CAP_PAPERS, nil, nil);
  if N <= 0 then Exit;
  SetLength(Codigos, N);
  SetLength(Medidas, N);
  SetLength(Nomes, N);
  FillChar(Nomes[0], N * SizeOf(TNomePapel), 0);
  DeviceCapabilitiesW(PWideChar(Nome), PWideChar(Porta), CAP_PAPERS, PWideChar(@Codigos[0]), nil);
  if DeviceCapabilitiesW(PWideChar(Nome), PWideChar(Porta), CAP_PAPERSIZE, PWideChar(@Medidas[0]), nil) <> N then
    Exit;
  DeviceCapabilitiesW(PWideChar(Nome), PWideChar(Porta), CAP_PAPERNAMES, PWideChar(@Nomes[0]), nil);
  SetLength(Result, N);
  for I := 0 to N - 1 do
  begin
    Result[I].Codigo := Codigos[I];
    SetString(NomeW, PWideChar(@Nomes[I][0]), 64);
    Result[I].Nome := Trim(StringReplace(UTF8Encode(NomeW), #0, '', [rfReplaceAll]));
    Result[I].Largura := Medidas[I].X / 10;
    Result[I].Altura := Medidas[I].Y / 10;
  end;
end;
{$ELSE}
begin
  Result := nil;
end;
{$ENDIF}

{$IFDEF MSWINDOWS}
function ProcurarPapel(const Papeis: TPapeisImpressora; W, H: Double;
  out Papel: TPapelImpressora; out Girado: Boolean): Boolean;
var
  I: Integer;
begin
  Result := False;
  Girado := False;
  for I := 0 to High(Papeis) do
    if (Papeis[I].Codigo <> PAPEL_LIVRE) and
       (Abs(Papeis[I].Largura - W) <= TOLERANCIA_MM) and
       (Abs(Papeis[I].Altura - H) <= TOLERANCIA_MM) then
    begin
      Papel := Papeis[I];
      Exit(True);
    end;
  for I := 0 to High(Papeis) do
    if (Papeis[I].Codigo <> PAPEL_LIVRE) and
       (Abs(Papeis[I].Largura - H) <= TOLERANCIA_MM) and
       (Abs(Papeis[I].Altura - W) <= TOLERANCIA_MM) then
    begin
      Papel := Papeis[I];
      Girado := True;
      Exit(True);
    end;
end;

function NomeFormulario(W, H: Double): string;
begin
  Result := 'Etiqueta ' + Mm(W) + 'x' + Mm(H) + ' mm';
end;

function CadastrarFormulario(const NomeImpressora: string; W, H: Double): Boolean;
var
  Hnd: THandle;
  Padrao: _PRINTER_DEFAULTSW;
  Info: TFormInfo1W;
  NomeForm, NomeImp: WideString;
  Tentativa: Integer;
begin
  Result := False;
  NomeImp := UTF8Decode(NomeImpressora);
  NomeForm := UTF8Decode(NomeFormulario(W, H));
  for Tentativa := 1 to 2 do
  begin
    FillChar(Padrao, SizeOf(Padrao), 0);
    if Tentativa = 1 then
      Padrao.DesiredAccess := ACESSO_ADMIN
    else
      Padrao.DesiredAccess := ACESSO_USO;
    Hnd := 0;
    if not OpenPrinterW(PWideChar(NomeImp), @Hnd, @Padrao) then
      Continue;
    try
      FillChar(Info, SizeOf(Info), 0);
      Info.Flags := 0; // FORM_USER
      Info.pName := PWideChar(NomeForm);
      Info.Size.cx := Round(W * 1000);
      Info.Size.cy := Round(H * 1000);
      Info.ImageableArea := Types.Rect(0, 0, Info.Size.cx, Info.Size.cy);
      { ERROR_FILE_EXISTS (80): o formulário já existe, o que também serve. }
      Result := AddFormW_(Hnd, 1, @Info) or (GetLastError = 80);
    finally
      ClosePrinter(Hnd);
    end;
    if Result then Exit;
  end;
end;

procedure ValidarNoDriver(PDev: TPrinterDevice);
var
  Hnd: THandle;
  Padrao: _PRINTER_DEFAULTSW;
  NomeImp: WideString;
  Tam: LongInt;
  Saida: PDeviceModeW;
begin
  NomeImp := UTF8Decode(PDev.Name);
  FillChar(Padrao, SizeOf(Padrao), 0);
  Padrao.DesiredAccess := ACESSO_USO;
  Hnd := 0;
  if not OpenPrinterW(PWideChar(NomeImp), @Hnd, @Padrao) then Exit;
  try
    Tam := DocumentPropertiesW(0, Hnd, PWideChar(NomeImp), nil, nil, 0);
    if (Tam <= 0) or (Tam > PDev.DevModeSize) then Exit;
    Saida := AllocMem(Tam);
    try
      if DocumentPropertiesW(0, Hnd, PWideChar(NomeImp), Saida, PDev.DevModeW,
        ENTRADA_SAIDA) >= 0 then
        Move(Saida^, PDev.DevModeW^, Tam);
    finally
      FreeMem(Saida);
    end;
  finally
    ClosePrinter(Hnd);
  end;
end;

procedure CopiarNomeFormulario(DM: PDeviceModeW; const Nome: string);
var
  W: WideString;
  I: Integer;
begin
  W := UTF8Decode(Nome);
  FillChar(DM^.dmFormName, SizeOf(DM^.dmFormName), 0);
  for I := 1 to Min(Length(W), High(DM^.dmFormName)) do
    DM^.dmFormName[I - 1] := W[I];
end;
{$ENDIF}

function AplicarPapelImpressora(W, H: Double; out Detalhe: string): Boolean;
{$IFDEF MSWINDOWS}
var
  PDev: TPrinterDevice;
  DM: PDeviceModeW;
  Papel: TPapelImpressora;
  Girado, Achou: Boolean;
begin
  Result := False;
  Detalhe := 'Nenhuma impressora do Windows selecionada.';
  if not DispositivoAtual(PDev) then Exit;

  if FImpressoraOriginal < 0 then
  begin
    SetLength(FPapelOriginal, PDev.DevModeSize);
    if PDev.DevModeSize > 0 then
      Move(PDev.DevModeW^, FPapelOriginal[0], PDev.DevModeSize);
    FImpressoraOriginal := Printer.PrinterIndex;
    FOrientacaoOriginal := Printer.Orientation;
  end;

  Achou := ProcurarPapel(ListarPapeisImpressora, W, H, Papel, Girado);
  if not Achou then
  begin
    { O driver não tem o papel: cadastra um formulário do Windows e confere se
      o driver passou a oferecê-lo. }
    if CadastrarFormulario(PDev.Name, W, H) then
      Achou := ProcurarPapel(ListarPapeisImpressora, W, H, Papel, Girado);
  end;

  DM := PDev.DevModeW;
  DM^.dmFields := DM^.dmFields and not (CAMPO_ALTURA or CAMPO_LARGURA or CAMPO_FORMULARIO);
  if Achou then
  begin
    DM^.dmFields := DM^.dmFields or CAMPO_PAPEL or CAMPO_FORMULARIO;
    DM^.dmPaperSize := Papel.Codigo;
    CopiarNomeFormulario(DM, Papel.Nome);
    Detalhe := Format('Papel "%s" (%s x %s mm)', [Papel.Nome, Mm(Papel.Largura), Mm(Papel.Altura)]);
  end
  else
  begin
    DM^.dmFields := DM^.dmFields or CAMPO_PAPEL or CAMPO_LARGURA or CAMPO_ALTURA;
    DM^.dmPaperSize := PAPEL_LIVRE;
    DM^.dmPaperWidth := Round(W * 10);
    DM^.dmPaperLength := Round(H * 10);
    Detalhe := Format('Tamanho livre %s x %s mm', [Mm(W), Mm(H)]);
  end;
  DM^.dmFields := DM^.dmFields or CAMPO_ORIENTACAO;
  if Girado then
    DM^.dmOrientation := DMORIENT_LANDSCAPE
  else
    DM^.dmOrientation := DMORIENT_PORTRAIT;

  ValidarNoDriver(PDev);

  { Recria o contexto da impressora com o DEVMODE novo. }
  if Girado then
    Printer.Orientation := poLandscape
  else
    Printer.Orientation := poPortrait;
  Result := True;
end;
{$ELSE}
begin
  Detalhe := 'Tamanho de papel automático disponível apenas no Windows.';
  Result := False;
end;
{$ENDIF}

procedure RestaurarPapelOriginal;
{$IFDEF MSWINDOWS}
var
  PDev: TPrinterDevice;
{$ENDIF}
begin
  if FImpressoraOriginal < 0 then Exit;
  try
{$IFDEF MSWINDOWS}
    if (Printer.PrinterIndex = FImpressoraOriginal) and DispositivoAtual(PDev) and
       (Length(FPapelOriginal) > 0) and (Length(FPapelOriginal) <= PDev.DevModeSize) then
    begin
      Move(FPapelOriginal[0], PDev.DevModeW^, Length(FPapelOriginal));
      Printer.Orientation := FOrientacaoOriginal; // recria o contexto
    end;
{$ENDIF}
  finally
    FImpressoraOriginal := -1;
    FPapelOriginal := nil;
  end;
end;

procedure FinalizarTrabalhoNoPapel(Cancelar: Boolean);
begin
  try
    if Printer.Printing then
    begin
      if Cancelar then
        Printer.Abort
      else
        Printer.EndDoc;
    end;
  finally
    RestaurarPapelOriginal;
  end;
end;

function IniciarTrabalhoNoPapel(W, H: Double; const Titulo: string;
  out DeslocX, DeslocY: Integer; out Aviso: string): Boolean;
var
  Detalhe: string;
  RealW, RealH: Double;
begin
  Aviso := '';
  DeslocX := 0;
  DeslocY := 0;
  AplicarPapelImpressora(W, H, Detalhe);
  Printer.Title := Titulo;
  try
    Printer.BeginDoc;
  except
    RestaurarPapelOriginal;
    raise;
  end;
  Result := True;
  Printer.Canvas.Font.PixelsPerInch := Printer.YDPI;
{$IFDEF MSWINDOWS}
  DeslocX := GetDeviceCaps(Printer.Canvas.Handle, DESLOC_X);
  DeslocY := GetDeviceCaps(Printer.Canvas.Handle, DESLOC_Y);
  RealW := GetDeviceCaps(Printer.Canvas.Handle, LARG_FISICA) * 25.4 / Max(1, Printer.XDPI);
  RealH := GetDeviceCaps(Printer.Canvas.Handle, ALT_FISICA) * 25.4 / Max(1, Printer.YDPI);
{$ELSE}
  DeslocX := Printer.PaperSize.PaperRect.WorkRect.Left;
  DeslocY := Printer.PaperSize.PaperRect.WorkRect.Top;
  RealW := Printer.PaperSize.PaperRect.PhysicalRect.Right * 25.4 / Max(1, Printer.XDPI);
  RealH := Printer.PaperSize.PaperRect.PhysicalRect.Bottom * 25.4 / Max(1, Printer.YDPI);
{$ENDIF}
  if (Abs(RealW - W) > 2) or (Abs(RealH - H) > 2) then
    Aviso := Format('A impressora "%s" ficou com papel de %s x %s mm, mas o modelo pede %s x %s mm (%s).' +
      sLineBreak + 'A etiqueta foi impressa em escala 100%% a partir do canto do papel. ' +
      'Se o driver não aceitar o tamanho, cadastre o papel %s x %s mm nas preferências da impressora.',
      [Printer.Printers[Printer.PrinterIndex], Mm(RealW), Mm(RealH), Mm(W), Mm(H), Detalhe, Mm(W), Mm(H)]);
end;

function ImprimirRelatorioNoPapel(R: TRLReport; W, H: Double;
  const Titulo: string): string;
var
  DX, DY, I, PxW, PxH: Integer;
  Pagina: TRLGraphicSurface;
begin
  Result := '';
  if not R.Prepare then Exit;
  if R.Pages.PageCount = 0 then Exit;
  IniciarTrabalhoNoPapel(W, H, Titulo, DX, DY, Result);
  try
    PxW := Round(W * Printer.XDPI / 25.4);
    PxH := Round(H * Printer.YDPI / 25.4);
    for I := 0 to R.Pages.PageCount - 1 do
    begin
      if I > 0 then Printer.NewPage;
      Pagina := R.Pages[I];
      Pagina.PaintTo(Printer.Canvas, Types.Rect(-DX, -DY, PxW - DX, PxH - DY));
    end;
    FinalizarTrabalhoNoPapel;
  except
    FinalizarTrabalhoNoPapel(True);
    raise;
  end;
end;

{ ---------------- Diálogo ---------------- }

type
  TDlgPapelModelo = class(TForm)
  private
    FPadraoW, FPadraoH: Double;
    FPapeis: TPapeisImpressora;
    edLargura, edAltura: TFloatSpinEdit;
    cbPapeis: TComboBox;
    procedure PapelEscolhido(Sender: TObject);
    procedure RestaurarClick(Sender: TObject);
  public
    Restaurar: Boolean;
    constructor CriarDialogo(AOwner: TComponent; const Descricao: string;
      PadraoW, PadraoH, AtualW, AtualH: Double);
  end;

constructor TDlgPapelModelo.CriarDialogo(AOwner: TComponent; const Descricao: string;
  PadraoW, PadraoH, AtualW, AtualH: Double);
var
  L: TLabel;
  B: TButton;
  I: Integer;
  NomeImp: string;
begin
  inherited CreateNew(AOwner);
  FPadraoW := PadraoW;
  FPadraoH := PadraoH;
  Caption := 'Tamanho do papel do modelo';
  BorderStyle := bsDialog;
  Position := poScreenCenter;
  ClientWidth := 460;
  ClientHeight := 300;

  L := TLabel.Create(Self);
  L.Parent := Self;
  L.Font.Style := [fsBold];
  L.Caption := Descricao;
  L.SetBounds(16, 14, 428, 18);

  L := TLabel.Create(Self);
  L.Parent := Self;
  L.WordWrap := True;
  L.AutoSize := False;
  L.Caption := Format('Padrão do modelo: %s x %s mm. Este tamanho é enviado à impressora do Windows ' +
    'ao imprimir, no lugar do papel configurado no driver.', [Mm(PadraoW), Mm(PadraoH)]);
  L.SetBounds(16, 38, 428, 36);

  L := TLabel.Create(Self);
  L.Parent := Self;
  L.Caption := 'Largura (mm):';
  L.SetBounds(16, 86, 120, 18);
  edLargura := TFloatSpinEdit.Create(Self);
  edLargura.Parent := Self;
  edLargura.DecimalPlaces := 1;
  edLargura.MinValue := 5;
  edLargura.MaxValue := 2000;
  edLargura.Increment := 1;
  edLargura.Value := AtualW;
  edLargura.SetBounds(16, 106, 120, 26);

  L := TLabel.Create(Self);
  L.Parent := Self;
  L.Caption := 'Altura (mm):';
  L.SetBounds(156, 86, 120, 18);
  edAltura := TFloatSpinEdit.Create(Self);
  edAltura.Parent := Self;
  edAltura.DecimalPlaces := 1;
  edAltura.MinValue := 5;
  edAltura.MaxValue := 2000;
  edAltura.Increment := 1;
  edAltura.Value := AtualH;
  edAltura.SetBounds(156, 106, 120, 26);

  if (Printer.Printers.Count > 0) and (Printer.PrinterIndex >= 0) then
    NomeImp := Printer.Printers[Printer.PrinterIndex]
  else
    NomeImp := '';
  L := TLabel.Create(Self);
  L.Parent := Self;
  L.Caption := 'Ou use um papel da impressora "' + NomeImp + '":';
  L.SetBounds(16, 146, 428, 18);
  cbPapeis := TComboBox.Create(Self);
  cbPapeis.Parent := Self;
  cbPapeis.Style := csDropDownList;
  cbPapeis.SetBounds(16, 166, 428, 26);
  try
    FPapeis := ListarPapeisImpressora;
  except
    FPapeis := nil;
  end;
  cbPapeis.Items.Add('(digitar as medidas)');
  for I := 0 to High(FPapeis) do
    cbPapeis.Items.Add(Format('%s  —  %s x %s mm',
      [FPapeis[I].Nome, Mm(FPapeis[I].Largura), Mm(FPapeis[I].Altura)]));
  cbPapeis.ItemIndex := 0;
  cbPapeis.Enabled := Length(FPapeis) > 0;
  cbPapeis.OnChange := @PapelEscolhido;

  B := TButton.Create(Self);
  B.Parent := Self;
  B.Caption := 'Restaurar padrão';
  B.SetBounds(16, ClientHeight - 46, 140, 30);
  B.OnClick := @RestaurarClick;

  B := TButton.Create(Self);
  B.Parent := Self;
  B.Caption := 'Cancelar';
  B.ModalResult := mrCancel;
  B.Cancel := True;
  B.SetBounds(ClientWidth - 220, ClientHeight - 46, 96, 30);

  B := TButton.Create(Self);
  B.Parent := Self;
  B.Caption := 'Salvar';
  B.ModalResult := mrOk;
  B.Default := True;
  B.SetBounds(ClientWidth - 112, ClientHeight - 46, 96, 30);
end;

procedure TDlgPapelModelo.PapelEscolhido(Sender: TObject);
var
  I: Integer;
begin
  I := cbPapeis.ItemIndex - 1;
  if (I < 0) or (I > High(FPapeis)) then Exit;
  edLargura.Value := FPapeis[I].Largura;
  edAltura.Value := FPapeis[I].Altura;
end;

procedure TDlgPapelModelo.RestaurarClick(Sender: TObject);
begin
  Restaurar := True;
  ModalResult := mrOk;
end;

function EditarPapelModelo(AOwner: TComponent; const Chave, Descricao: string;
  PadraoW, PadraoH: Double): Boolean;
var
  Dlg: TDlgPapelModelo;
  W, H: Double;
begin
  ObterPapelModelo(Chave, PadraoW, PadraoH, W, H);
  Dlg := TDlgPapelModelo.CriarDialogo(AOwner, Descricao, PadraoW, PadraoH, W, H);
  try
    Result := Dlg.ShowModal = mrOk;
    if not Result then Exit;
    if Dlg.Restaurar or
       ((Abs(Dlg.edLargura.Value - PadraoW) < 0.05) and (Abs(Dlg.edAltura.Value - PadraoH) < 0.05)) then
      RestaurarPapelModelo(Chave)
    else
      SalvarPapelModelo(Chave, Dlg.edLargura.Value, Dlg.edAltura.Value);
  finally
    Dlg.Free;
  end;
end;

initialization
  FmtPonto := DefaultFormatSettings;
  FmtPonto.DecimalSeparator := '.';
  FmtPonto.ThousandSeparator := #0;

end.
