//Objetivo: construir os parâmetros de setup da classe principal
//Criado por Marcelo Maurin Martins - modificado por ChatGPT
//Data: 07/02/2021

unit setmain;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, {$IFDEF WINDOWS}Registry,{$ENDIF} funcoes, uIdioma;

const
  filename = 'etiqueta.cfg';

type
  { TSetMain }

  TSetMain = class(TObject)
  public
    constructor create();
    destructor destroy();
  private
    arquivo : TStringList;
    ckdevice : boolean;
    FPosX : integer;
    FPosY : integer;
    FFixar : boolean;
    FStay : boolean;
    FLastFiles : String;
    FPATH : string;
    FHeight : integer;
    FWidth : integer;
    FSQLLITEDLL : string;
    FCSVFOLDER : String;
    FDB : string;
    // Novos parâmetros:
    FEMPRESA: string;
    FENDERECO1: string;
    FENDERECO2: string;
    FSerialPrinter: string; // Novo parâmetro adicionado
    // Parâmetros do módulo de Etiquetas de Laboratório (etqlab):
    FLabTagType: integer;
    FLabPrinter: string;
    FLabCopies: integer;
    FLabSerialPort: string;
    FLabBaudRate: integer;
    FIdioma: string;
    // Parâmetros de IA para geração de imagens:
    FIAImageProvider: string;
    FIAImageModel: string;
    FIAImageEndpoint: string;
    FIAImageToken: string;
    FTokenBloqueado: string;
    FIAImageWidth: integer;
    FIAImageHeight: integer;
    FIAImageQuality: string;
    procedure SetDevice(const Value: Boolean);
    procedure SetPOSX(value: integer);
    procedure SetPOSY(value: integer);
    procedure SetFixar(value: boolean);
    procedure SetStay(value: boolean);
    procedure SetLastFiles(value: string);
    procedure Default();
  public
    procedure SalvaContexto(flag: boolean);
    procedure CarregaContexto();
    procedure IdentificaArquivo(flag: boolean);
    property device : boolean read ckdevice write SetDevice;
    property posx : integer read FPosX write SetPOSX;
    property posy : integer read FPosY write SetPOSY;
    property fixar : boolean read FFixar write SetFixar;
    property stay : boolean read FStay write SetStay;
    property lastfiles: string read FLastFiles write SetLastFiles;
    property Height: integer read FHeight write FHeight;
    property Width : integer read FWidth write FWidth;
    property SQLLITEDLL: String read FSQLLITEDLL write FSQLLITEDLL;
    property CSVFOLDER: String read FCSVFOLDER write FCSVFOLDER;
    property db: String read Fdb write Fdb;
    // Novas propriedades:
    property EMPRESA: string read FEMPRESA write FEMPRESA;
    property ENDERECO1: string read FENDERECO1 write FENDERECO1;
    property ENDERECO2: string read FENDERECO2 write FENDERECO2;
    property SerialPrinter: string read FSerialPrinter write FSerialPrinter; // Propriedade nova
    property LabTagType: integer read FLabTagType write FLabTagType;
    property LabPrinter: string read FLabPrinter write FLabPrinter;
    property LabCopies: integer read FLabCopies write FLabCopies;
    property LabSerialPort: string read FLabSerialPort write FLabSerialPort;
    property LabBaudRate: integer read FLabBaudRate write FLabBaudRate;
    property Idioma: string read FIdioma write FIdioma;
    property IAImageProvider: string read FIAImageProvider write FIAImageProvider;
    property IAImageModel: string read FIAImageModel write FIAImageModel;
    property IAImageEndpoint: string read FIAImageEndpoint write FIAImageEndpoint;
    property IAImageToken: string read FIAImageToken write FIAImageToken;
    property IAImageWidth: integer read FIAImageWidth write FIAImageWidth;
    property IAImageHeight: integer read FIAImageHeight write FIAImageHeight;
    property IAImageQuality: string read FIAImageQuality write FIAImageQuality;
  end;

var
  FSetMain: TSetMain;

function BancoLocalPadrao(const AIdioma: string = ''): string;
function EhBancoPadraoIdioma(const ACaminho: string): Boolean;
function IdiomaInstaladorPadrao: string;

implementation
uses aiimagemodelcatalog, filalocal;


function IdiomaInstaladorPadrao: string;
var
  AppDir, ArqIdioma, Linha: string;
  SL: TStringList;
  I, P: Integer;
  {$IFDEF WINDOWS}
  Reg: TRegistry;
  {$ENDIF}
begin
  Result := 'pt';
  AppDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  for I := 0 to 1 do
  begin
    if I = 0 then
      ArqIdioma := AppDir + 'idioma.cfg'
    else
      ArqIdioma := ExpandFileName(AppDir + '..' + PathDelim + 'idioma.cfg');

    if FileExists(ArqIdioma) then
    begin
      SL := TStringList.Create;
      try
        SL.LoadFromFile(ArqIdioma);
        for P := 0 to SL.Count - 1 do
        begin
          Linha := Trim(SL[P]);
          if Pos('IDIOMA=', UpperCase(Linha)) = 1 then
            Exit(NormalizarCodigoIdioma(Copy(Linha, 8, MaxInt)));
          if Pos('IDIOMA:', UpperCase(Linha)) = 1 then
            Exit(NormalizarCodigoIdioma(Copy(Linha, 8, MaxInt)));
          if (Linha <> '') and (Linha[1] <> '#') and (Linha[1] <> ';') then
            Exit(NormalizarCodigoIdioma(Linha));
        end;
      finally
        SL.Free;
      end;
    end;
  end;

  {$IFDEF WINDOWS}
  Reg := TRegistry.Create(KEY_READ);
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKeyReadOnly('\Software\Maurinsoft\Etiquetas') and Reg.ValueExists('Language') then
      Exit(NormalizarCodigoIdioma(Reg.ReadString('Language')));
    Reg.CloseKey;
    Reg.RootKey := HKEY_LOCAL_MACHINE;
    if Reg.OpenKeyReadOnly('\Software\Maurinsoft\Etiquetas') and Reg.ValueExists('Language') then
      Exit(NormalizarCodigoIdioma(Reg.ReadString('Language')));
  finally
    Reg.Free;
  end;
  {$ENDIF}
end;

function BancoLocalPadrao(const AIdioma: string = ''): string;
var
  Cod, NomeArq: string;
begin
  Cod := NormalizarCodigoIdioma(AIdioma);
  if (Trim(AIdioma) = '') or (Cod = 'pt') then
    NomeArq := 'etiqueta.db'
  else
    NomeArq := 'etiqueta_' + Cod + '.db';

  {$IFDEF WINDOWS}
  Result := 'C:\db\' + NomeArq;
  {$ELSE}
  Result := IncludeTrailingPathDelimiter(GetAppConfigDir(False)) + 'db' + PathDelim + NomeArq;
  {$ENDIF}
end;

function EhBancoPadraoIdioma(const ACaminho: string): Boolean;
var
  S: string;
  I: Integer;
begin
  S := Trim(ACaminho);
  if S = '' then
    Exit(True);
  if SameText(S, BancoLocalPadrao('pt')) then
    Exit(True);
  for I := Low(IDIOMAS_SUPORTADOS) to High(IDIOMAS_SUPORTADOS) do
  begin
    if SameText(S, BancoLocalPadrao(IDIOMAS_SUPORTADOS[I].Codigo)) then
      Exit(True);
  end;
  Result := False;
end;

procedure TSetMain.SetDevice(const Value: Boolean);
begin
  ckdevice := Value;
end;

// Valores default do código, incluindo os novos parâmetros
procedure TSetMain.Default();
var
  ProgramDataPath: String;
  AppDir: String;
begin
  ckdevice := false;
  fixar := false;
  stay := false;
  fposx := 0;
  fposy := 0;
  // Valores padrão para os novos parâmetros
  FEMPRESA := '';
  FENDERECO1 := '';
  FENDERECO2 := '';
  FSerialPrinter := '';  // Valor default para SerialPrinter
  FLabTagType := 0;
  FLabPrinter := '';
  FLabCopies := 1;
  FLabSerialPort := 'COM1';
  FLabBaudRate := 9600;
  FIdioma := IdiomaInstaladorPadrao;
  FIAImageProvider := 'OpenAI';
  FIAImageModel := GetAIImageDefaultModel('OpenAI');
  FIAImageEndpoint := 'https://api.openai.com/v1/images/generations';
  FIAImageToken := '';
  FIAImageWidth := 1024;
  FIAImageHeight := 1024;
  FIAImageQuality := 'standard';

  ProgramDataPath := IncludeTrailingPathDelimiter(GetAppConfigDir(False)); // Define a pasta global de dados
  AppDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  {$IFDEF WIN64}
  FSQLLITEDLL := AppDir + 'sqlite\win64\sqlite3.dll';
  {$ELSE}
  {$IFDEF WIN32}
  FSQLLITEDLL := AppDir + 'sqlite\win32\sqlite3.dll';
  {$ELSE}
  FSQLLITEDLL := 'libsqlite3.so';
  {$ENDIF}
  {$ENDIF}
  FDB := BancoLocalPadrao(FIdioma);
  FCSVFOLDER := ProgramDataPath + 'csv' + PathDelim + 'etiquetas.csv';
end;

procedure TSetMain.SetPOSX(value: integer);
begin
  FPosX := value;
end;

procedure TSetMain.SetPOSY(value: integer);
begin
  FPosY := value;
end;

procedure TSetMain.SetFixar(value: boolean);
begin
  FFixar := value;
end;

procedure TSetMain.SetStay(value: boolean);
begin
  FStay := value;
end;

procedure TSetMain.SetLastFiles(value: string);
begin
  FLastFiles := value;
end;

procedure TSetMain.CarregaContexto();
var
  posicao: integer;
begin
  Default();

  if BuscaChave(arquivo, 'DEVICE:', posicao) then
    ckdevice := (RetiraInfo(arquivo.Strings[posicao]) = '1');

  if BuscaChave(arquivo, 'POSX:', posicao) then
    FPosX := StrToIntDef(RetiraInfo(arquivo.Strings[posicao]), FPosX);

  if BuscaChave(arquivo, 'POSY:', posicao) then
    FPosY := StrToIntDef(RetiraInfo(arquivo.Strings[posicao]), FPosY);

  if BuscaChave(arquivo, 'FIXAR:', posicao) then
    FFixar := StrToBoolDef(RetiraInfo(arquivo.Strings[posicao]), FFixar);

  if BuscaChave(arquivo, 'STAY:', posicao) then
    FStay := StrToBoolDef(RetiraInfo(arquivo.Strings[posicao]), FStay);

  if BuscaChave(arquivo, 'LASTFILES:', posicao) then
    FLastFiles := RetiraInfo(arquivo.Strings[posicao]);

  if BuscaChave(arquivo, 'HEIGHT:', posicao) then
    FHeight := StrToIntDef(RetiraInfo(arquivo.Strings[posicao]), FHeight);

  if BuscaChave(arquivo, 'WIDTH:', posicao) then
    FWidth := StrToIntDef(RetiraInfo(arquivo.Strings[posicao]), FWidth);

  if BuscaChave(arquivo, 'SQLLITEDLL:', posicao) then
  begin
    if Trim(RetiraInfo(arquivo.Strings[posicao])) <> '' then
      FSQLLITEDLL := RetiraInfo(arquivo.Strings[posicao]);
  end;

  if BuscaChave(arquivo, 'DB:', posicao) then
  begin
    if (Trim(RetiraInfo(arquivo.Strings[posicao])) <> '') and
       (not SameText(Trim(RetiraInfo(arquivo.Strings[posicao])), '\db\etiqueta.db')) then
      FDB := RetiraInfo(arquivo.Strings[posicao]);
  end;

  if BuscaChave(arquivo, 'CSVFOLDER:', posicao) then
  begin
    if Trim(RetiraInfo(arquivo.Strings[posicao])) <> '' then
      FCSVFOLDER := RetiraInfo(arquivo.Strings[posicao]);
  end;

  // Carrega os novos parâmetros:
  if BuscaChave(arquivo, 'EMPRESA:', posicao) then
    FEMPRESA := RetiraInfo(arquivo.Strings[posicao]);

  if BuscaChave(arquivo, 'ENDERECO1:', posicao) then
    FENDERECO1 := RetiraInfo(arquivo.Strings[posicao]);

  if BuscaChave(arquivo, 'ENDERECO2:', posicao) then
    FENDERECO2 := RetiraInfo(arquivo.Strings[posicao]);

  // Carrega o novo parâmetro SerialPrinter:
  if BuscaChave(arquivo, 'SERIALPRINTER:', posicao) then
    FSerialPrinter := RetiraInfo(arquivo.Strings[posicao]);

  // Carrega os parâmetros de etqlab:
  if BuscaChave(arquivo, 'LABTAGTYPE:', posicao) then
    FLabTagType := StrToIntDef(RetiraInfo(arquivo.Strings[posicao]), 0);

  if BuscaChave(arquivo, 'LABPRINTER:', posicao) then
    FLabPrinter := RetiraInfo(arquivo.Strings[posicao]);

  if BuscaChave(arquivo, 'LABCOPIES:', posicao) then
    FLabCopies := StrToIntDef(RetiraInfo(arquivo.Strings[posicao]), 1);

  if BuscaChave(arquivo, 'LABSERIALPORT:', posicao) then
    FLabSerialPort := RetiraInfo(arquivo.Strings[posicao]);

  if BuscaChave(arquivo, 'LABBAUDRATE:', posicao) then
    FLabBaudRate := StrToIntDef(RetiraInfo(arquivo.Strings[posicao]), 9600);

  if BuscaChave(arquivo, 'IDIOMA:', posicao) then
    FIdioma := NormalizarCodigoIdioma(RetiraInfo(arquivo.Strings[posicao]))
  else if (FIdioma <> 'pt') and SameText(Trim(FDB), BancoLocalPadrao('pt')) then
    FDB := BancoLocalPadrao(FIdioma);

  if BuscaChave(arquivo, 'IAIMG_PROVIDER:', posicao) then
  begin
    if Trim(RetiraInfo(arquivo.Strings[posicao])) <> '' then
      FIAImageProvider := Trim(RetiraInfo(arquivo.Strings[posicao]));
  end;

  if BuscaChave(arquivo, 'IAIMG_MODEL:', posicao) then
    FIAImageModel := Trim(RetiraInfo(arquivo.Strings[posicao]));

  if BuscaChave(arquivo, 'IAIMG_URL:', posicao) then
  begin
    if Trim(RetiraInfo(arquivo.Strings[posicao])) <> '' then
      FIAImageEndpoint := Trim(RetiraInfo(arquivo.Strings[posicao]));
  end;

  if BuscaChave(arquivo, 'IAIMG_TOKEN:', posicao) then
  begin
    FTokenBloqueado := Trim(RetiraInfo(arquivo.Strings[posicao]));
    try
      FIAImageToken := AbrirProtegido(FTokenBloqueado);
      FTokenBloqueado := '';
    except
      on E:Exception do FIAImageToken := '';
    end;
  end;

  if BuscaChave(arquivo, 'IAIMG_WIDTH:', posicao) then
    FIAImageWidth := StrToIntDef(RetiraInfo(arquivo.Strings[posicao]), FIAImageWidth);

  if BuscaChave(arquivo, 'IAIMG_HEIGHT:', posicao) then
    FIAImageHeight := StrToIntDef(RetiraInfo(arquivo.Strings[posicao]), FIAImageHeight);

  if BuscaChave(arquivo, 'IAIMG_QUALITY:', posicao) then
  begin
    if Trim(RetiraInfo(arquivo.Strings[posicao])) <> '' then
      FIAImageQuality := Trim(RetiraInfo(arquivo.Strings[posicao]));
  end;
end;

procedure TSetMain.IdentificaArquivo(flag: boolean);
begin
  FPath := IncludeTrailingPathDelimiter(GetAppConfigDir(false));
  if not DirectoryExists(FPATH) then
    ForceDirectories(FPath);

  if FileExists(FPath + filename) then
  begin
    arquivo.LoadFromFile(FPath + filename);
    CarregaContexto();
  end
  else
  begin
    Default();
    SalvaContexto(false);
  end;
  DefinirIdioma(FIdioma);
end;

// Método construtor
constructor TSetMain.create();
begin
  arquivo := TStringList.Create();
  IdentificaArquivo(true);
end;

procedure TSetMain.SalvaContexto(flag: boolean);
begin
  if FPath = '' then
    FPath := IncludeTrailingPathDelimiter(GetAppConfigDir(false));
  if not DirectoryExists(FPath) then
    ForceDirectories(FPath);
  arquivo.Clear;
  arquivo.Append('DEVICE:' + iif(ckdevice, '1', '0'));
  arquivo.Append('POSX:' + IntToStr(FPosX));
  arquivo.Append('POSY:' + IntToStr(FPosY));
  arquivo.Append('FIXAR:' + BoolToStr(FFixar));
  arquivo.Append('STAY:' + BoolToStr(FStay));
  arquivo.Append('LASTFILES:' + FLastFiles);
  arquivo.Append('HEIGHT:' + IntToStr(FHeight));
  arquivo.Append('WIDTH:' + IntToStr(FWidth));
  arquivo.Append('SQLLITEDLL:' + FSQLLITEDLL);
  arquivo.Append('CSVFOLDER:' + FCSVFOLDER);
  arquivo.Append('DB:' + FDB);
  // Grava os novos parâmetros:
  arquivo.Append('EMPRESA:' + FEMPRESA);
  arquivo.Append('ENDERECO1:' + FENDERECO1);
  arquivo.Append('ENDERECO2:' + FENDERECO2);
  arquivo.Append('SERIALPRINTER:' + FSerialPrinter); // Grava o novo parâmetro
  arquivo.Append('LABTAGTYPE:' + IntToStr(FLabTagType));
  arquivo.Append('LABPRINTER:' + FLabPrinter);
  arquivo.Append('LABCOPIES:' + IntToStr(FLabCopies));
  arquivo.Append('LABSERIALPORT:' + FLabSerialPort);
  arquivo.Append('LABBAUDRATE:' + IntToStr(FLabBaudRate));
  arquivo.Append('IDIOMA:' + FIdioma);
  arquivo.Append('IAIMG_PROVIDER:' + FIAImageProvider);
  arquivo.Append('IAIMG_MODEL:' + FIAImageModel);
  arquivo.Append('IAIMG_URL:' + FIAImageEndpoint);
  if (FTokenBloqueado<>'') and (FIAImageToken='') then
    arquivo.Append('IAIMG_TOKEN:' + FTokenBloqueado)
  else
  begin
    {$ifdef windows}
    arquivo.Append('IAIMG_TOKEN:' + Proteger(FIAImageToken));
    {$else}
    arquivo.Append('IAIMG_TOKEN:' + FIAImageToken);
    {$endif}
    FTokenBloqueado:='';
  end;
  arquivo.Append('IAIMG_WIDTH:' + IntToStr(FIAImageWidth));
  arquivo.Append('IAIMG_HEIGHT:' + IntToStr(FIAImageHeight));
  arquivo.Append('IAIMG_QUALITY:' + FIAImageQuality);

  arquivo.SaveToFile(FPath + filename);
end;

destructor TSetMain.destroy();
begin
  SalvaContexto(true);
  arquivo.Free;
  arquivo := nil;
end;

end.

