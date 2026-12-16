unit dmbase;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, DB, csvdataset, ZConnection, ZDataset, ZAbstractRODataset,
  ZSqlUpdate, setmain, dialogs, Interfaces, modelosetiqueta;

type TCSVLayout = ( csv_Nada, csv_Produtos, csv_Endereco, csv_etqlab);

type

  { TdmBase }

  TdmBase = class(TDataModule)
    tbcsv: TCSVDataset;
    dsCSV: TDataSource;
    zcon: TZConnection;
    zetqlab: TZTable;
    zetqlabbarcode: TZRawStringField;
    zetqlabid: TZInt64Field;
    zetqlabrotulo01: TZRawStringField;
    zetqlabrotulo02: TZRawStringField;
    zselendereco: TZTable;
    zEnderecoBairro: TZRawStringField;
    zEnderecoCEP: TZRawStringField;
    zEnderecoCidade: TZRawStringField;
    zEnderecoDocumento: TZRawStringField;
    zEnderecoInd: TZInt64Field;
    zEnderecoLogradouro: TZRawStringField;
    zEnderecoNome: TZRawStringField;
    zEnderecoReferencia: TZRawStringField;
    zEnderecoTipoPessoa: TZInt64Field;
    zproduct: TZTable;
    zqryaux: TZQuery;
    zseletqlab: TZTable;
    zselenderecoBairro: TStringField;
    zselenderecoBARCODE: TStringField;
    zselenderecoCEP: TStringField;
    zselenderecoCidade: TStringField;
    zselenderecodescprod: TStringField;
    zselenderecoDocumento: TStringField;
    zselenderecoInd: TLargeintField;
    zselenderecoLogradouro: TStringField;
    zselenderecoNome: TStringField;
    zselenderecoQRCODE: TStringField;
    zselenderecoReferencia: TStringField;
    zselenderecoTipoPessoa: TLargeintField;
    zseletqlabbarcode: TZRawStringField;
    zseletqlabid: TZInt64Field;
    zseletqlabrotulo01: TZRawStringField;
    zseletqlabrotulo02: TZRawStringField;
    zselproduct: TZTable;
    zproductDetail01: TStringField;
    zproductDetail02: TStringField;
    zproductidproduto: TLongintField;
    zproductprice: TStringField;
    zproductproductDesc: TStringField;
    zproductproductDetail: TStringField;
    zendereco: TZTable;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    function ImportReportDS(): boolean;
    function ImportEderecoDS(): boolean;
    function ImportEtqLabDS(): boolean;
    function ResolveSQLiteLibrary(): string;
    procedure EnsureSchema();

  public
    function FindTemplateDatabase(const AIdioma: string = ''): string;
    function EnsureLocalDatabase(const ADestino: string = ''; const AIdioma: string = ''): boolean;
    function TrocarBancoParaIdioma(const AIdioma: string; Forcar: Boolean = False): boolean;
    procedure opendb();
    procedure closedb();
    procedure product();
    procedure Endereco();
    procedure SelEtqLab();
    procedure SelEndereco();
    procedure selproduct();
    procedure delallselectproducts();
    procedure NewSel();
    procedure NewIns();
    function ImportCVSReport( tipo: TCSVLayout; filename: string) : boolean;
    function csvValidaLayout( tipo : TCSVLayout) : boolean;
    function dropproducts(): boolean;
    procedure config();
    procedure NewSelEndereco();
    procedure NewSelEtqLab();
  end;

var
  fdmBase: TdmBase;

implementation

{$R *.lfm}

{ TdmBase }

uses main, FileUtil, tabelafinalidade, uIdioma;

function ExtrairIdiomaDoNomeBanco(const Caminho: string): string;
var
  Nome: string;
begin
  Result := '';
  Nome := LowerCase(ExtractFileName(Caminho));
  if (Pos('etiqueta_', Nome) = 1) and (Pos('.db', Nome) > 10) then
    Result := NormalizarCodigoIdioma(Copy(Nome, 10, Pos('.db', Nome) - 10));
end;

function TdmBase.FindTemplateDatabase(const AIdioma: string = ''): string;
var
  AppDir, Cod, NomeArq: string;
  Candidatos: array[0..5] of string;
  I: Integer;
begin
  Result := '';
  AppDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  Cod := NormalizarCodigoIdioma(AIdioma);
  if (Trim(AIdioma) <> '') and (Cod <> '') then
    NomeArq := 'etiqueta_' + Cod + '.db'
  else
    NomeArq := 'etiqueta.db';

  Candidatos[0] := AppDir + 'db' + PathDelim + NomeArq;
  Candidatos[1] := ExpandFileName(AppDir + '..' + PathDelim + 'db' + PathDelim + NomeArq);
  Candidatos[2] := IncludeTrailingPathDelimiter(GetAppConfigDir(True)) + 'db' + PathDelim + NomeArq;
  Candidatos[3] := AppDir + 'db' + PathDelim + 'etiqueta.db';
  Candidatos[4] := ExpandFileName(AppDir + '..' + PathDelim + 'db' + PathDelim + 'etiqueta.db');
  Candidatos[5] := IncludeTrailingPathDelimiter(GetAppConfigDir(True)) + 'db' + PathDelim + 'etiqueta.db';

  for I := Low(Candidatos) to High(Candidatos) do
  begin
    if FileExists(Candidatos[I]) then
      Exit(Candidatos[I]);
  end;
end;

function DLLCompativelArquitetura(const Caminho: string): Boolean;
{$IFDEF WINDOWS}
var
  FS: TFileStream;
  MZ: Word;
  PEOffset: LongInt;
  PESig: LongWord;
  Machine: Word;
begin
  Result := False;
  if not FileExists(Caminho) then
    Exit;
  try
    FS := TFileStream.Create(Caminho, fmOpenRead or fmShareDenyNone);
    try
      if FS.Size < 64 then Exit;
      FS.ReadBuffer(MZ, SizeOf(MZ));
      if MZ <> $5A4D then Exit;
      FS.Position := $3C;
      FS.ReadBuffer(PEOffset, SizeOf(PEOffset));
      if (PEOffset <= 0) or (PEOffset + 6 > FS.Size) then Exit;
      FS.Position := PEOffset;
      FS.ReadBuffer(PESig, SizeOf(PESig));
      if PESig <> $00004550 then Exit;
      FS.ReadBuffer(Machine, SizeOf(Machine));
      {$IFDEF WIN64}
      Result := (Machine = $8664);
      {$ELSE}
      Result := (Machine = $014C);
      {$ENDIF}
    finally
      FS.Free;
    end;
  except
    Result := False;
  end;
end;
{$ELSE}
begin
  Result := FileExists(Caminho);
end;
{$ENDIF}

function TdmBase.ResolveSQLiteLibrary(): string;
var
  AppDir: string;
  Candidatos: array[0..3] of string;
  I: Integer;
begin
  Result := Trim(FSetMain.SQLLITEDLL);
  if (Result <> '') and FileExists(Result) and DLLCompativelArquitetura(Result) then
    Exit;
  Result := '';

  {$IFDEF WINDOWS}
  AppDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  {$IFDEF WIN64}
  Candidatos[0] := AppDir + 'sqlite\win64\sqlite3.dll';
  Candidatos[1] := AppDir + '..\src\libs\sqlite\win64\sqlite3.dll';
  Candidatos[2] := AppDir + 'libs\sqlite\win64\sqlite3.dll';
  {$ELSE}
  Candidatos[0] := AppDir + 'sqlite\win32\sqlite3.dll';
  Candidatos[1] := AppDir + '..\src\libs\sqlite\win32\sqlite3.dll';
  Candidatos[2] := AppDir + 'libs\sqlite\win32\sqlite3.dll';
  {$ENDIF}
  Candidatos[3] := AppDir + 'sqlite3.dll';

  for I := Low(Candidatos) to High(Candidatos) do
  begin
    Candidatos[I] := ExpandFileName(Candidatos[I]);
    if FileExists(Candidatos[I]) and DLLCompativelArquitetura(Candidatos[I]) then
    begin
      FSetMain.SQLLITEDLL := Candidatos[I];
      Exit(Candidatos[I]);
    end;
  end;
  {$ELSE}
  if Result = '' then
    Result := 'libsqlite3.so';
  {$ENDIF}
end;

function TdmBase.EnsureLocalDatabase(const ADestino: string = ''; const AIdioma: string = ''): boolean;
var
  TargetDB, DirDB, TemplateDB, CodIdioma: string;
begin
  CodIdioma := Trim(AIdioma);
  if CodIdioma = '' then
    CodIdioma := ExtrairIdiomaDoNomeBanco(ADestino);
  if (CodIdioma = '') and Assigned(FSetMain) then
    CodIdioma := FSetMain.Idioma;

  TargetDB := Trim(ADestino);
  if TargetDB = '' then
    TargetDB := Trim(FSetMain.DB);
  if TargetDB = '' then
  begin
    TargetDB := BancoLocalPadrao(CodIdioma);
    FSetMain.DB := TargetDB;
  end;

  DirDB := ExtractFilePath(TargetDB);
  if (DirDB <> '') and (not DirectoryExists(DirDB)) then
  begin
    if not ForceDirectories(DirDB) then
      Exit(False);
  end;

  if not FileExists(TargetDB) then
  begin
    TemplateDB := FindTemplateDatabase(CodIdioma);
    if (TemplateDB <> '') and (not SameText(TemplateDB, TargetDB)) and FileExists(TemplateDB) then
      CopyFile(TemplateDB, TargetDB);
  end;

  Result := (DirDB = '') or DirectoryExists(DirDB);
end;

function TdmBase.TrocarBancoParaIdioma(const AIdioma: string; Forcar: Boolean = False): boolean;
var
  NovoBanco, Cod: string;
begin
  Result := False;
  if not Assigned(FSetMain) then
    Exit;
  Cod := NormalizarCodigoIdioma(AIdioma);
  if (not Forcar) and (not EhBancoPadraoIdioma(FSetMain.DB)) then
    Exit;

  NovoBanco := BancoLocalPadrao(Cod);
  if SameText(Trim(FSetMain.DB), NovoBanco) and zcon.Connected then
    Exit(True);

  if zcon.Connected then
    zcon.Disconnect;
  FSetMain.DB := NovoBanco;
  EnsureLocalDatabase(NovoBanco, Cod);
  opendb();
  Result := zcon.Connected;
end;

procedure TdmBase.EnsureSchema();
const
  DDLSelecao: array[0..7] of string = (
    'CREATE TABLE IF NOT EXISTS selproduct (' +
    '  idproduto INTEGER PRIMARY KEY AUTOINCREMENT,' +
    '  productDesc char(20) not null,' +
    '  productDetail char(40),' +
    '  Detail01 char(20),' +
    '  Detail02 char(20),' +
    '  price char(20)' +
    ')',
    'CREATE TABLE IF NOT EXISTS selendereco (' +
    '  Ind INTEGER PRIMARY KEY,' +
    '  Nome var(40) NOT NULL,' +
    '  TipoPessoa INTEGER NOT NULL,' +
    '  Documento char(40),' +
    '  Logradouro char(40),' +
    '  Bairro char(40),' +
    '  Cidade char(40),' +
    '  CEP char(20),' +
    '  Referencia char(40),' +
    '  BARCODE STRING(20),' +
    '  QRCODE STRING(200),' +
    '  descprod STRING(200)' +
    ')',
    'CREATE TABLE IF NOT EXISTS seletqlab (' +
    '  id INTEGER PRIMARY KEY AUTOINCREMENT,' +
    '  rotulo01 STRING(60),' +
    '  rotulo02 STRING(60),' +
    '  barcode STRING(20)' +
    ')',
    'CREATE TABLE IF NOT EXISTS nota (' +
    '  id INTEGER PRIMARY KEY AUTOINCREMENT,' +
    '  nome VARCHAR(100) NOT NULL,' +
    '  texto BLOB,' +
    '  rotulo01 VARCHAR(20), rotulo02 VARCHAR(20), rotulo03 VARCHAR(20), rotulo04 VARCHAR(20), rotulo05 VARCHAR(20),' +
    '  rotulo06 VARCHAR(20), rotulo07 VARCHAR(20), rotulo08 VARCHAR(20), rotulo09 VARCHAR(20), rotulo10 VARCHAR(20),' +
    '  rotulo11 VARCHAR(20), rotulo12 VARCHAR(20), rotulo13 VARCHAR(20), rotulo14 VARCHAR(20), rotulo15 VARCHAR(20),' +
    '  rotulo16 VARCHAR(20), rotulo17 VARCHAR(20), rotulo18 VARCHAR(20), rotulo19 VARCHAR(20), rotulo20 VARCHAR(20),' +
    '  orientacao VARCHAR(10) DEFAULT ''V'',' +
    '  dtcad TEXT' +
    ')',
    'CREATE TABLE IF NOT EXISTS nota_dados (' +
    '  id INTEGER PRIMARY KEY AUTOINCREMENT,' +
    '  nota_id INTEGER NOT NULL,' +
    '  coluna01 VARCHAR(255), coluna02 VARCHAR(255), coluna03 VARCHAR(255), coluna04 VARCHAR(255), coluna05 VARCHAR(255),' +
    '  coluna06 VARCHAR(255), coluna07 VARCHAR(255), coluna08 VARCHAR(255), coluna09 VARCHAR(255), coluna10 VARCHAR(255),' +
    '  coluna11 VARCHAR(255), coluna12 VARCHAR(255), coluna13 VARCHAR(255), coluna14 VARCHAR(255), coluna15 VARCHAR(255),' +
    '  coluna16 VARCHAR(255), coluna17 VARCHAR(255), coluna18 VARCHAR(255), coluna19 VARCHAR(255), coluna20 VARCHAR(255),' +
    '  dtcad TEXT' +
    ')',
    'CREATE TABLE IF NOT EXISTS calendario_eventos (' +
    '  id INTEGER PRIMARY KEY AUTOINCREMENT,' +
    '  dia INTEGER NOT NULL,' +
    '  mes INTEGER NOT NULL,' +
    '  ano INTEGER NOT NULL,' +
    '  evento VARCHAR(255) NOT NULL,' +
    '  cor VARCHAR(20),' +
    '  dtcad TEXT' +
    ')',
    'CREATE TABLE IF NOT EXISTS certificados (' +
    '  id INTEGER PRIMARY KEY AUTOINCREMENT,' +
    '  nome VARCHAR(120) NOT NULL,' +
    '  orientacao VARCHAR(10) DEFAULT ''H'',' +
    '  tema INTEGER DEFAULT 0,' +
    '  cor_fundo VARCHAR(20) DEFAULT ''#FBF8F1'',' +
    '  cor_primaria VARCHAR(20) DEFAULT ''#1A2B4C'',' +
    '  cor_secundaria VARCHAR(20) DEFAULT ''#C9A24B'',' +
    '  cor_texto VARCHAR(20) DEFAULT ''#2B2B2B'',' +
    '  borda_estilo INTEGER DEFAULT 1,' +
    '  borda_espessura INTEGER DEFAULT 4,' +
    '  imagem_fundo TEXT,' +
    '  url_validacao VARCHAR(255) DEFAULT ''https://meusite.com.br?certificado=[link]'',' +
    '  verso_habilitado INTEGER DEFAULT 1,' +
    '  verso_cor_fundo VARCHAR(20) DEFAULT ''#FFFFFF'',' +
    '  verso_borda_estilo INTEGER DEFAULT 1,' +
    '  verso_imagem_fundo TEXT,' +
    '  verso_elementos_json TEXT,' +
    '  elementos_json TEXT,' +
    '  dtcad TEXT' +
    ')',
    'CREATE TABLE IF NOT EXISTS certificados_lote (' +
    '  id INTEGER PRIMARY KEY AUTOINCREMENT,' +
    '  certificado_id INTEGER NOT NULL,' +
    '  marcado INTEGER DEFAULT 1,' +
    '  nome VARCHAR(180) NOT NULL,' +
    '  documento VARCHAR(60),' +
    '  curso VARCHAR(180),' +
    '  carga_horaria VARCHAR(60),' +
    '  data_conclusao VARCHAR(60),' +
    '  hash_sha256 VARCHAR(64),' +
    '  url_validacao VARCHAR(500),' +
    '  dtcad TEXT' +
    ')'
  );
var
  Q: TZQuery;
  I: Integer;
  procedure GarantirColuna(const Tabela, Coluna, Definicao: string);
  var
    Achou: Boolean;
  begin
    Achou := False;
    Q.SQL.Text := 'PRAGMA table_info(' + Tabela + ')';
    Q.Open;
    while not Q.EOF do
    begin
      if SameText(Q.FieldByName('name').AsString, Coluna) then
      begin
        Achou := True;
        Break;
      end;
      Q.Next;
    end;
    Q.Close;
    if not Achou then
    begin
      Q.SQL.Text := 'ALTER TABLE ' + Tabela + ' ADD COLUMN ' + Coluna + ' ' + Definicao;
      Q.ExecSQL;
    end;
  end;
begin
  if not zcon.Connected then
    Exit;

  CriarTodasTabelasFinalidade(zcon);
  GarantirTabelaModelosEtiqueta(zcon);

  Q := TZQuery.Create(nil);
  try
    Q.Connection := zcon;
    for I := Low(DDLSelecao) to High(DDLSelecao) do
    begin
      Q.SQL.Text := DDLSelecao[I];
      Q.ExecSQL;
    end;

    GarantirColuna('nota', 'orientacao', 'VARCHAR(10) DEFAULT ''V''');
    GarantirColuna('certificados', 'imagem_fundo', 'TEXT');
    GarantirColuna('certificados', 'url_validacao', 'VARCHAR(255) DEFAULT ''https://meusite.com.br?certificado=[link]''');
    GarantirColuna('certificados', 'verso_habilitado', 'INTEGER DEFAULT 1');
    GarantirColuna('certificados', 'verso_cor_fundo', 'VARCHAR(20) DEFAULT ''#FFFFFF''');
    GarantirColuna('certificados', 'verso_borda_estilo', 'INTEGER DEFAULT 1');
    GarantirColuna('certificados', 'verso_imagem_fundo', 'TEXT');
    GarantirColuna('certificados', 'verso_elementos_json', 'TEXT');
  finally
    Q.Free;
  end;
end;

procedure TdmBase.DataModuleCreate(Sender: TObject);
begin
  GConexaoFinalidade := zcon;
  EnsureLocalDatabase(FSetMain.DB);
  zcon.Database := FSetMain.db;
  zcon.LibraryLocation := ResolveSQLiteLibrary();
end;

procedure TdmBase.DataModuleDestroy(Sender: TObject);
begin
  if GConexaoFinalidade = zcon then
    GConexaoFinalidade := nil;
  zcon.Disconnect;
end;

function TdmBase.ImportReportDS: boolean;
var
  resultado :boolean;
  emTransacao: boolean;
begin
    zproduct.close;
    zproduct.Filtered:= false;
    zproduct.open;

    resultado := true;
    tbcsv.first;
    product();
    emTransacao := zcon.Connected and (not zcon.InTransaction);
    if emTransacao then
      zcon.StartTransaction;
    try
      while not tbcsv.EOF do
      begin
        try
          zproduct.Append();
          zproduct.FieldByName('productDesc').asstring := tbcsv.Fields[0].asstring;
          zproduct.FieldByName('productDetail').asstring := tbcsv.Fields[1].asstring;
          zproduct.FieldByName('Detail01').asstring := tbcsv.Fields[2].asstring;
          zproduct.FieldByName('Detail02').asstring := tbcsv.Fields[3].asstring;
          zproduct.FieldByName('price').asstring := tbcsv.Fields[4].asstring;

          zproduct.Post;
          zproduct.ApplyUpdates;
          tbcsv.next();
        except
          resultado := false;
          tbcsv.next();
        end;
      end;
      if emTransacao then
        zcon.Commit;
    except
      if emTransacao then
        zcon.Rollback;
      resultado := false;
    end;
    if resultado then ShowMessage('Importação do CSV de produtos concluída com sucesso.');
    zproduct.Prior;
    zproduct.close;
    result := resultado;
end;

function TdmBase.ImportEderecoDS: boolean;
var
  resultado: boolean;
begin
  resultado := true;
  try
    tbcsv.Open;
    tbcsv.First;

    while not tbcsv.EOF do
    begin
      try
        zqryaux.SQL.Text := 'INSERT INTO "endereco" ' +
                            '("Nome", "TipoPessoa", "Documento", "Logradouro", "Bairro", "Cidade", ' +
                            '"CEP", "Referencia") ' +
                            'VALUES (:Nome, :TipoPessoa, :Documento, :Logradouro, :Bairro, :Cidade, :CEP, :Referencia)';
        zqryaux.ParamByName('Nome').AsString := tbcsv.Fields[0].AsString;
        zqryaux.ParamByName('TipoPessoa').AsInteger := StrToInt(tbcsv.Fields[1].AsString);
        zqryaux.ParamByName('Documento').AsString := tbcsv.Fields[2].AsString;
        zqryaux.ParamByName('Logradouro').AsString := tbcsv.Fields[3].AsString;
        zqryaux.ParamByName('Bairro').AsString := tbcsv.Fields[4].AsString;
        zqryaux.ParamByName('Cidade').AsString := tbcsv.Fields[5].AsString;
        zqryaux.ParamByName('CEP').AsString := tbcsv.Fields[6].AsString;
        zqryaux.ParamByName('Referencia').AsString := tbcsv.Fields[7].AsString;

        zqryaux.ExecSQL;
      except
        on E: Exception do
        begin
          ShowMessage('Erro ao importar registro: ' + E.Message);
          resultado := false;
        end;
      end;
      tbcsv.Next;
    end;

    if resultado then
      ShowMessage('Importação do CSV realizada com sucesso.')
    else
      ShowMessage('A importação do CSV terminou com erros em alguns registros.');
  finally
    tbcsv.Close;
  end;

  Result := resultado;
end;

function TdmBase.ImportEtqLabDS(): boolean;
var
  resultado: boolean;
begin
  resultado := true;
  try
    tbcsv.Open;
    tbcsv.First;

    while not tbcsv.EOF do
    begin
      try
        zqryaux.SQL.Text := 'INSERT INTO "etqlab" ' +
                            '("rotulo01", "rotulo02", "barcode") ' +
                            'VALUES (:rotulo01, :rotulo02, :barcode)';
        zqryaux.Prepare;
        zqryaux.ParamByName('rotulo01').AsString := tbcsv.Fields[0].AsString;
        zqryaux.ParamByName('rotulo02').AsString := tbcsv.Fields[1].AsString;
        zqryaux.ParamByName('barcode').AsString := tbcsv.Fields[2].AsString;
        zqryaux.ExecSQL;
        zqryaux.ApplyUpdates;
      except
        on E: Exception do
        begin
          ShowMessage('Erro ao importar registro: ' + E.Message);
          resultado := false;
        end;
      end;
      tbcsv.Next;
    end;

    if resultado then
      ShowMessage('Importação do CSV realizada com sucesso.')
    else
      ShowMessage('A importação do CSV terminou com erros em alguns registros.');
  finally
    tbcsv.Close;
  end;

  Result := resultado;
end;



procedure TdmBase.opendb();
begin
  if zcon.Connected then
    zcon.Disconnect;

  if not EnsureLocalDatabase(FSetMain.DB, FSetMain.Idioma) then
  begin
    ShowMessage(Tr('Não foi possível criar a pasta do banco de dados') + ' (' + ExtractFilePath(FSetMain.DB) + '). ' + Tr('Configurando...'));
    config;
    Exit;
  end;

  // Define os caminhos do banco de dados e da biblioteca SQLite
  zcon.Database := FSetMain.DB;
  zcon.LibraryLocation := ResolveSQLiteLibrary();

  {$IFDEF WINDOWS}
  if (zcon.LibraryLocation = '') or (not FileExists(zcon.LibraryLocation)) then
  begin
    ShowMessage(Tr('Biblioteca SQLite não encontrada. Configurando...'));
    config;
    Exit;
  end;
  {$ENDIF}

  try
    zcon.Connect;
    if zcon.Connected then
    begin
      EnsureSchema();
      selproduct();
      Endereco();
    end
    else
    begin
      ShowMessage(Tr('Falha ao conectar ao banco de dados'));
    end;
  except
    on E: Exception do
      ShowMessage(Tr('Falha ao conectar ao banco de dados: ') + E.Message);
  end;
end;


procedure TdmBase.closedb();
begin
  zselproduct.close;
  //zcon.Disconnect;
end;

procedure TdmBase.product();
begin
  if zcon.Connected then
  begin
    zproduct.Close;
    zproduct.open;

  end;
end;

procedure TdmBase.Endereco;
begin
  if zcon.Connected then
  begin
    zendereco.Close;
    zendereco.open;
  end;
end;

procedure TdmBase.SelEtqLab();
begin
  if zcon.Connected then
  begin
    zetqlab.Close;
    zetqlab.open;
  end;
end;

procedure TdmBase.SelEndereco();
begin
  if zcon.Connected then
  begin
    zselendereco.Close;
    zselendereco.open;
  end;
end;

procedure TdmBase.selproduct();
begin
  if zselproduct.Active then
  begin
    zselproduct.Close;
  end;
  zselproduct.open;


end;

procedure TdmBase.delallselectproducts();
begin
  zqryaux.close;
  zqryaux.sql.Text := 'delete from selproduct ';
  zqryaux.ExecSQL;
  zselproduct.Refresh;
end;

procedure TdmBase.NewSel();
begin
  zselproduct.Insert();
  zselproduct.fieldbyname('productDesc').asstring := zproduct.fieldbyname('productDesc').asstring;
  zselproduct.fieldbyname('productDetail').asstring := zproduct.fieldbyname('productDetail').asstring;
  zselproduct.fieldbyname('Detail01').asstring := zproduct.fieldbyname('Detail01').asstring;
  zselproduct.fieldbyname('Detail02').asstring := zproduct.fieldbyname('Detail02').asstring;
  zselproduct.fieldbyname('price').asstring := zproduct.fieldbyname('price').asstring;
  zselproduct.Post;
end;

procedure TdmBase.NewIns;
begin
  zproduct.Insert();
  zproduct.fieldbyname('productDesc').asstring := 'New product';
  zproduct.fieldbyname('productDetail').asstring := 'Product Detail';
  zproduct.fieldbyname('Detail01').asstring := 'Detail 01';
  zproduct.fieldbyname('Detail02').asstring := 'Detail 02';
  zproduct.fieldbyname('price').asstring := 'R$ 1.00';
  zproduct.Post;
end;

function TdmBase.ImportCVSReport(tipo: TCSVLayout; filename: string): boolean;
var resultado: boolean;
begin
   resultado := false;
   if FileExists(filename) then
   begin
       try
        tbcsv.LoadFromCSVFile(filename);
        tbcsv.Open;
        if (tipo = csv_Produtos) then
        begin
          if (csvValidaLayout(csv_Produtos)) then
          begin
            if ImportReportDS() then
            begin
                resultado := true;
            end
            else
            begin
              resultado := false;
            end;
          end
          else
          begin
            showmessage('Layout CSV not valid!');
            resultado := false;
          end;
        end;
        if (tipo = csv_Endereco) then
        begin
          if (csvValidaLayout(csv_Endereco)) then
          begin
            if ImportEderecoDS() then
            begin
              resultado := true;
            end
            else
            begin
                ShowMessage('Fail in Import CSV');
                resultado := false;
            end;
          end
          else
          begin
            showmessage('Layout CSV not valid!');
            resultado := false;
          end;
        end;
        if (tipo = csv_etqlab) then
        begin
          if (csvValidaLayout(csv_etqlab)) then
          begin
            if ImportEtqLabDS() then
            begin
              resultado := true;
            end
            else
            begin
                ShowMessage('Fail in Import CSV');
                resultado := false;
            end;
          end
          else
          begin
            showmessage('Layout CSV not valid!');
            resultado := false;
          end;
        end;
        tbcsv.close;

        //resultado := true;

       finally
       end;

   end
   else
   begin
     showmessage('File not exist');
   end;
   result := resultado;
end;


function TdmBase.csvValidaLayout(tipo: TCSVLayout): boolean;
var
   resultado : boolean;
begin
    resultado := false;
    if tipo = csv_Produtos then
    begin
      //ShowMessage(inttostr(tbcsv.Fields.Count));
      if  (tbcsv.Fields.Count = 5) then
      begin
         resultado := true;
      end
      else
      begin
        showmessage('Invalid CSV fields number');
      end;
    end;
    if tipo = csv_Endereco then
    begin
      //ShowMessage(inttostr(tbcsv.Fields.Count));
      if  (tbcsv.Fields.Count = 8) then
      begin
         resultado := true;
      end
      else
      begin
        showmessage('Invalid CSV fields number');
      end;

    end;
    if tipo = csv_etqlab then
    begin
      //ShowMessage(inttostr(tbcsv.Fields.Count));
      if  (tbcsv.Fields.Count = 3) then
      begin
         resultado := true;
      end
      else
      begin
        showmessage('Invalid CSV fields number');
      end;
    end;
    result := resultado;
end;



function TdmBase.dropproducts: boolean;
var
   resultado : boolean;
begin
  resultado := false;
  try
    zproduct.Delete;

  finally;
    resultado := true;
  end;

  result := resultado;
end;

procedure TdmBase.config();
begin
  frmmain.config();
end;

procedure TdmBase.NewSelEndereco();
begin
  if (not zselendereco.Active) then
  begin
    zselendereco.Open;
  end;
  zselendereco.Insert;
  zselendereco.FieldByName('Nome').AsString       := zendereco.FieldByName('Nome').AsString;
  zselendereco.FieldByName('TipoPessoa').AsInteger := zendereco.FieldByName('TipoPessoa').AsInteger;
  zselendereco.FieldByName('Documento').AsString   := zendereco.FieldByName('Documento').AsString;
  zselendereco.FieldByName('Logradouro').AsString  := zendereco.FieldByName('Logradouro').AsString;
  zselendereco.FieldByName('Bairro').AsString      := zendereco.FieldByName('Bairro').AsString;
  zselendereco.FieldByName('Cidade').AsString      := zendereco.FieldByName('Cidade').AsString;
  zselendereco.FieldByName('CEP').AsString         := zendereco.FieldByName('CEP').AsString;
  zselendereco.FieldByName('Referencia').AsString  := zendereco.FieldByName('Referencia').AsString;

  // Caso seja necessário, você pode preencher os campos adicionais da tabela selendereco:
  zselendereco.FieldByName('BARCODE').AsString := '';
  zselendereco.FieldByName('QRCODE').AsString  := '';
  zselendereco.FieldByName('descprod').AsString  := '';

  zselendereco.Post;
end;

procedure TdmBase.NewSelEtqLab();
begin
  if (not zseletqlab.Active) then
  begin
    zseletqlab.Open;
  end;
  zseletqlab.Insert;
  zseletqlab.FieldByName('rotulo01').AsString := zetqlab.FieldByName('rotulo01').AsString;
  zseletqlab.FieldByName('rotulo02').AsString := zetqlab.FieldByName('rotulo02').AsString;
  zseletqlab.FieldByName('barcode').AsString := zetqlab.FieldByName('barcode').AsString;
  zseletqlab.Post;
end;


end.

