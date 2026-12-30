unit modelosetiqueta;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Math, DB, ZConnection, ZDataset;

type
  TTipoMargemEtiqueta = (
    tmeGap,        // Gap / Espaço entre etiquetas (sensor transmissivo)
    tmeMarcaPreta, // Marca preta / Black Mark (sensor reflexivo)
    tmeContinuo    // Papel contínuo (sem margem entre etiquetas)
  );

  TModoPicoteEtiqueta = (
    mpSemPicote,         // Sem picote / corte
    mpPicotePorEtiqueta, // Picote / corte a cada etiqueta
    mpPicoteFinalLote    // Picote / corte apenas ao final do lote
  );

  TModeloEtiquetaConfig = record
    Id: Integer;
    Codigo: string;
    Nome: string;
    Cabecalho: string;
    TipoImpressora: Integer; // 0=Zebra/Rolo, 1=Térmica 80mm, 2=Térmica 55/58mm, 3=Todas térmicas
    LarguraMM: Double;
    AlturaMM: Double;
    MargemEntreEtiquetasMM: Double;
    TipoMargem: TTipoMargemEtiqueta;
    DeteccaoFimEtiqueta: Boolean;
    ModoPicote: TModoPicoteEtiqueta;
    Sistema: Boolean;
    Ativo: Boolean;
  end;

  TListaModelosEtiqueta = array of TModeloEtiquetaConfig;

procedure GarantirTabelaModelosEtiqueta(Conn: TZConnection);
function ListarModelosEtiqueta(Conn: TZConnection; ApenasAtivos: Boolean = True): TListaModelosEtiqueta;
function ObterModeloEtiquetaPorCodigo(Conn: TZConnection; const Codigo: string;
  out M: TModeloEtiquetaConfig): Boolean;
function SalvarModeloEtiqueta(Conn: TZConnection; var M: TModeloEtiquetaConfig): Integer;
procedure ExcluirModeloEtiqueta(Conn: TZConnection; Id: Integer);
function ProximoCodigoModeloCustom(Conn: TZConnection): string;
function NomeTipoMargem(T: TTipoMargemEtiqueta): string;
function NomeModoPicote(P: TModoPicoteEtiqueta): string;
function NomeTipoImpressoraModelo(Tipo: Integer): string;
function GerarComandoSetupZPL(const M: TModeloEtiquetaConfig; DPI: Integer = 203): string;

implementation

function SqlFloat(V: Double): string;
var
  FS: TFormatSettings;
begin
  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';
  Result := FormatFloat('0.##', V, FS);
end;

function ParseSqlFloat(const S: string; Padrao: Double): Double;
var
  FS: TFormatSettings;
  T: string;
begin
  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';
  T := StringReplace(Trim(S), ',', '.', [rfReplaceAll]);
  Result := StrToFloatDef(T, Padrao, FS);
end;

function NomeTipoMargem(T: TTipoMargemEtiqueta): string;
begin
  case T of
    tmeGap:        Result := 'Gap / Espaço entre etiquetas (sensor)';
    tmeMarcaPreta: Result := 'Marca Preta / Black Mark (sensor reflexivo)';
    tmeContinuo:   Result := 'Papel Contínuo (sem margem)';
  else
    Result := 'Gap / Espaço entre etiquetas';
  end;
end;

function NomeModoPicote(P: TModoPicoteEtiqueta): string;
begin
  case P of
    mpSemPicote:         Result := 'Sem picote / corte';
    mpPicotePorEtiqueta: Result := 'Picote / corte a cada etiqueta';
    mpPicoteFinalLote:   Result := 'Picote / corte ao final do lote';
  else
    Result := 'Sem picote / corte';
  end;
end;

function NomeTipoImpressoraModelo(Tipo: Integer): string;
begin
  case Tipo of
    0: Result := 'Zebra / Ribbon (Rolo Adesivo)';
    1: Result := 'Térmica 80 Colunas (80 mm)';
    2: Result := 'Térmica 55 / 58 mm (Portátil)';
  else
    Result := 'Todas as Térmicas';
  end;
end;

function GerarComandoSetupZPL(const M: TModeloEtiquetaConfig; DPI: Integer): string;
var
  DotsW, DotsH: Integer;
  MediaCmd, TrackCmd, ModeCmd: string;
begin
  case DPI of
    203, 300, 600: ;
    else raise Exception.Create('Resolução ZPL inválida');
  end;
  DotsW := Max(1, Round(M.LarguraMM * DPI / 25.4));
  DotsH := Max(1, Round(M.AlturaMM * DPI / 25.4));
  case M.TipoMargem of
    tmeGap:        MediaCmd := '^MNY';
    tmeMarcaPreta: MediaCmd := '^MNM';
    tmeContinuo:   MediaCmd := '^MNN';
  else
    MediaCmd := '^MNY';
  end;

  if M.DeteccaoFimEtiqueta then
    TrackCmd := '^MFN,C'
  else
    TrackCmd := '^MFN,N';

  case M.ModoPicote of
    mpPicotePorEtiqueta: ModeCmd := '^MMC';
    mpPicoteFinalLote:   ModeCmd := '^MMT';
  else
    ModeCmd := '^MMT';
  end;

  Result := Format('^XA^PW%d^LL%d%s%s%s^XZ',
    [DotsW, DotsH, MediaCmd, TrackCmd, ModeCmd]);
end;

procedure InserirSeedSeNaoExiste(Conn: TZConnection; const Codigo, Nome, Cabecalho: string;
  TipoImp: Integer; W, H, Gap: Double; TipoMargem: TTipoMargemEtiqueta;
  DetFim: Boolean; Picote: TModoPicoteEtiqueta);
var
  Q: TZQuery;
begin
  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := 'SELECT COUNT(*) FROM modelos_etiqueta WHERE codigo = :c';
    Q.ParamByName('c').AsString := Codigo;
    Q.Open;
    if Q.Fields[0].AsInteger > 0 then
      Exit;
    Q.Close;
    Q.SQL.Text :=
      'INSERT INTO modelos_etiqueta ' +
      '(codigo, nome, cabecalho, tipo_impressora, largura_mm, altura_mm, ' +
      ' margem_entre_etiquetas_mm, tipo_margem, deteccao_fim_etiqueta, modo_picote, sistema, ativo) ' +
      'VALUES (:c, :n, :cab, :ti, :w, :h, :g, :tm, :df, :mp, 1, 1)';
    Q.ParamByName('c').AsString := Codigo;
    Q.ParamByName('n').AsString := Nome;
    Q.ParamByName('cab').AsString := Cabecalho;
    Q.ParamByName('ti').AsInteger := TipoImp;
    Q.ParamByName('w').AsFloat := W;
    Q.ParamByName('h').AsFloat := H;
    Q.ParamByName('g').AsFloat := Gap;
    Q.ParamByName('tm').AsInteger := Ord(TipoMargem);
    Q.ParamByName('df').AsInteger := Ord(DetFim);
    Q.ParamByName('mp').AsInteger := Ord(Picote);
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

procedure GarantirTabelaModelosEtiqueta(Conn: TZConnection);
begin
  if (Conn = nil) or (not Conn.Connected) then
    Exit;

  Conn.ExecuteDirect(
    'CREATE TABLE IF NOT EXISTS modelos_etiqueta (' +
    '  id INTEGER PRIMARY KEY AUTOINCREMENT,' +
    '  codigo VARCHAR(60) NOT NULL UNIQUE,' +
    '  nome VARCHAR(180) NOT NULL,' +
    '  cabecalho VARCHAR(160),' +
    '  tipo_impressora INTEGER DEFAULT 3,' +
    '  largura_mm REAL DEFAULT 50.0,' +
    '  altura_mm REAL DEFAULT 30.0,' +
    '  margem_entre_etiquetas_mm REAL DEFAULT 3.0,' +
    '  tipo_margem INTEGER DEFAULT 0,' +
    '  deteccao_fim_etiqueta INTEGER DEFAULT 1,' +
    '  modo_picote INTEGER DEFAULT 0,' +
    '  sistema INTEGER DEFAULT 0,' +
    '  ativo INTEGER DEFAULT 1,' +
    '  atualizado_em DATETIME DEFAULT CURRENT_TIMESTAMP' +
    ');'
  );

  InserirSeedSeNaoExiste(Conn, 'setorial_0',  'Laboratório: Tubo de Coleta / Vacutainer (51 x 25 mm)', 'LABORATÓRIO - AMOSTRA / TUBO', 3, 51.0, 25.0, 3.0, tmeGap, True, mpSemPicote);
  InserirSeedSeNaoExiste(Conn, 'setorial_1',  'Laboratório: Lâmina de Biópsia / Patologia (25 x 15 mm)', 'LABORATÓRIO - LÂMINA', 0, 25.0, 15.0, 2.0, tmeGap, True, mpSemPicote);
  InserirSeedSeNaoExiste(Conn, 'setorial_2',  'Laboratório / Hemoterapia: Bolsa de Sangue (100 x 70 mm)', 'HEMOTERAPIA - BOLSA DE SANGUE', 0, 100.0, 70.0, 3.0, tmeGap, True, mpSemPicote);
  InserirSeedSeNaoExiste(Conn, 'setorial_3',  'Laboratório: Transporte Material Biológico UN 3373 (100 x 100 mm)', 'TRANSPORTE BIOLÓGICO UN 3373', 0, 100.0, 100.0, 3.0, tmeGap, True, mpSemPicote);
  InserirSeedSeNaoExiste(Conn, 'setorial_4',  'Farmácia: Medicamento Avulso / Posologia (60 x 40 mm)', 'FARMÁCIA - ORIENTAÇÃO E POSOLOGIA', 3, 60.0, 40.0, 3.0, tmeGap, True, mpSemPicote);
  InserirSeedSeNaoExiste(Conn, 'setorial_5',  'Farmácia Hospitalar: Unitarização / Dose Unitária (40 x 30 mm)', 'DOSE UNITÁRIA / FRACIONAMENTO', 3, 40.0, 30.0, 3.0, tmeGap, True, mpSemPicote);
  InserirSeedSeNaoExiste(Conn, 'setorial_6',  'Hospitalar: Rótulo de Soro / Infusão EV (80 x 50 mm)', 'CONTROLE DE SORO / INFUSÃO EV', 3, 80.0, 50.0, 3.0, tmeGap, True, mpSemPicote);
  InserirSeedSeNaoExiste(Conn, 'setorial_7',  'Supermercado: Gôndola Preço + Kg/Litro (100 x 35 mm)', 'OFERTA / PREÇO DE GÔNDOLA', 3, 100.0, 35.0, 3.0, tmeGap, True, mpSemPicote);
  InserirSeedSeNaoExiste(Conn, 'setorial_8',  'Supermercado: Balança Padaria / Açougue EAN-13 (60 x 40 mm)', 'PADARIA / AÇOUGUE / PERECÍVEIS', 3, 60.0, 40.0, 3.0, tmeGap, True, mpSemPicote);
  InserirSeedSeNaoExiste(Conn, 'setorial_9',  'Supermercado & Saúde: Validade ANVISA RDC 216 (50 x 30 mm)', 'VALIDADE ANVISA RDC 216', 3, 50.0, 30.0, 3.0, tmeGap, True, mpSemPicote);
  InserirSeedSeNaoExiste(Conn, 'setorial_10', 'Logística & Varejo: Envio e Despacho (100 x 150 mm)', 'EXPEDIÇÃO E DESPACHO DE PRODUTOS', 3, 100.0, 150.0, 3.0, tmeGap, True, mpSemPicote);
  InserirSeedSeNaoExiste(Conn, 'setorial_11', 'Hospitalar: Crachá de Visitante / Acompanhante (80 x 50 mm)', 'CONTROLE DE ACESSO / VISITANTE', 3, 80.0, 50.0, 3.0, tmeGap, True, mpSemPicote);
  InserirSeedSeNaoExiste(Conn, 'setorial_12', 'Varejo & Saúde: Crachá de Funcionário c/ Foto (54 x 86 mm)', 'IDENTIFICAÇÃO FUNCIONAL', 3, 54.0, 86.0, 3.0, tmeGap, True, mpSemPicote);
  InserirSeedSeNaoExiste(Conn, 'setorial_13', 'Logística & E-commerce: Etiqueta Tipo ML (150 x 100 mm)', 'ETIQUETA DE ENVIO - TIPO ML (150 x 100 mm)', 3, 150.0, 100.0, 3.0, tmeGap, True, mpSemPicote);
  InserirSeedSeNaoExiste(Conn, 'setorial_14', 'Ribbon / Zebra: Patrimônio e Ativo Fixo (50 x 25 mm)', 'PATRIMÔNIO / ATIVO FIXO', 0, 50.0, 25.0, 3.0, tmeGap, True, mpSemPicote);
  InserirSeedSeNaoExiste(Conn, 'setorial_15', 'Térmica 80 col: Comanda / Pedido (80 mm)', 'COMANDA / PEDIDO (80 mm)', 1, 80.0, 55.0, 0.0, tmeContinuo, False, mpPicoteFinalLote);
  InserirSeedSeNaoExiste(Conn, 'setorial_16', 'Térmica 80 col: Senha / Ficha de Atendimento (80 mm)', 'SENHA DE ATENDIMENTO (80 mm)', 1, 80.0, 55.0, 0.0, tmeContinuo, False, mpPicotePorEtiqueta);
  InserirSeedSeNaoExiste(Conn, 'setorial_17', 'Térmica 55/58 mm: Sacola / Delivery Compacta (55 mm)', 'ENTREGA / DELIVERY (55 mm)', 2, 58.0, 45.0, 0.0, tmeContinuo, False, mpPicoteFinalLote);
  InserirSeedSeNaoExiste(Conn, 'setorial_18', 'Térmica 55/58 mm: Preço Rápido de Corredor (55 mm)', 'PREÇO RÁPIDO (55 mm)', 2, 58.0, 45.0, 0.0, tmeContinuo, False, mpPicoteFinalLote);
  InserirSeedSeNaoExiste(Conn, 'setorial_19', 'Térmica 55/58 mm: Comanda Resumida Portátil (55 mm)', 'COMANDA PORTÁTIL (55 mm)', 2, 58.0, 45.0, 0.0, tmeContinuo, False, mpPicoteFinalLote);
  InserirSeedSeNaoExiste(Conn, 'setorial_20', 'Térmica 55/58 mm: Senha / Ticket Portátil (55 mm)', 'SENHA / TICKET (55 mm)', 2, 58.0, 45.0, 0.0, tmeContinuo, False, mpPicotePorEtiqueta);
  InserirSeedSeNaoExiste(Conn, 'setorial_21', 'Zebra / Rolo: Etiqueta Padrão SMS (50 x 30 mm · 3 mm entre etiquetas)', 'AMOSTRA / TUBO - PADRÃO SMS', 3, 50.0, 30.0, 3.0, tmeGap, True, mpSemPicote);
end;

procedure PreencherDeQuery(Q: TZQuery; out M: TModeloEtiquetaConfig);
begin
  M.Id := Q.FieldByName('id').AsInteger;
  M.Codigo := Q.FieldByName('codigo').AsString;
  M.Nome := Q.FieldByName('nome').AsString;
  M.Cabecalho := Q.FieldByName('cabecalho').AsString;
  M.TipoImpressora := Q.FieldByName('tipo_impressora').AsInteger;
  M.LarguraMM := Max(10.0, Q.FieldByName('largura_mm').AsFloat);
  M.AlturaMM := Max(10.0, Q.FieldByName('altura_mm').AsFloat);
  M.MargemEntreEtiquetasMM := Max(0.0, Q.FieldByName('margem_entre_etiquetas_mm').AsFloat);
  M.TipoMargem := TTipoMargemEtiqueta(EnsureRange(Q.FieldByName('tipo_margem').AsInteger, 0, Ord(High(TTipoMargemEtiqueta))));
  M.DeteccaoFimEtiqueta := Q.FieldByName('deteccao_fim_etiqueta').AsInteger <> 0;
  M.ModoPicote := TModoPicoteEtiqueta(EnsureRange(Q.FieldByName('modo_picote').AsInteger, 0, Ord(High(TModoPicoteEtiqueta))));
  M.Sistema := Q.FieldByName('sistema').AsInteger <> 0;
  M.Ativo := Q.FieldByName('ativo').AsInteger <> 0;
end;

function ListarModelosEtiqueta(Conn: TZConnection; ApenasAtivos: Boolean): TListaModelosEtiqueta;
var
  Q: TZQuery;
  Idx: Integer;
begin
  Result := nil;
  if (Conn = nil) or (not Conn.Connected) then
    Exit;
  GarantirTabelaModelosEtiqueta(Conn);

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    if ApenasAtivos then
      Q.SQL.Text := 'SELECT * FROM modelos_etiqueta WHERE ativo = 1 ORDER BY sistema DESC, id ASC'
    else
      Q.SQL.Text := 'SELECT * FROM modelos_etiqueta ORDER BY sistema DESC, id ASC';
    Q.Open;
    while not Q.EOF do
    begin
      Idx := Length(Result);
      SetLength(Result, Idx + 1);
      PreencherDeQuery(Q, Result[Idx]);
      Q.Next;
    end;
  finally
    Q.Free;
  end;
end;

function ObterModeloEtiquetaPorCodigo(Conn: TZConnection; const Codigo: string;
  out M: TModeloEtiquetaConfig): Boolean;
var
  Q: TZQuery;
begin
  Result := False;
  if (Conn = nil) or (not Conn.Connected) or (Trim(Codigo) = '') then
    Exit;
  GarantirTabelaModelosEtiqueta(Conn);

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := 'SELECT * FROM modelos_etiqueta WHERE codigo = :c LIMIT 1';
    Q.ParamByName('c').AsString := Trim(Codigo);
    Q.Open;
    if not Q.EOF then
    begin
      PreencherDeQuery(Q, M);
      Result := True;
    end;
  finally
    Q.Free;
  end;
end;

function ProximoCodigoModeloCustom(Conn: TZConnection): string;
var
  Q: TZQuery;
  N: Integer;
begin
  N := 1;
  if (Conn <> nil) and Conn.Connected then
  begin
    Q := TZQuery.Create(nil);
    try
      Q.Connection := Conn;
      Q.SQL.Text := 'SELECT COALESCE(MAX(id), 0) + 1 FROM modelos_etiqueta';
      Q.Open;
      N := Q.Fields[0].AsInteger;
    finally
      Q.Free;
    end;
  end;
  Result := 'custom_' + IntToStr(N);
end;

function SalvarModeloEtiqueta(Conn: TZConnection; var M: TModeloEtiquetaConfig): Integer;
var
  Q: TZQuery;
begin
  Result := 0;
  if (Conn = nil) or (not Conn.Connected) then
    raise Exception.Create('Banco de dados não conectado.');

  GarantirTabelaModelosEtiqueta(Conn);

  if Trim(M.Nome) = '' then
    raise Exception.Create('Informe o nome do modelo de etiqueta.');
  if (M.LarguraMM < 10.0) or (M.AlturaMM < 10.0) then
    raise Exception.Create('Largura e altura mínimas são 10 mm.');
  if M.MargemEntreEtiquetasMM < 0.0 then
    M.MargemEntreEtiquetasMM := 0.0;

  if Trim(M.Codigo) = '' then
    M.Codigo := ProximoCodigoModeloCustom(Conn);

  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    if M.Id > 0 then
    begin
      Q.SQL.Text :=
        'UPDATE modelos_etiqueta SET ' +
        '  nome = :n, cabecalho = :cab, tipo_impressora = :ti, ' +
        '  largura_mm = :w, altura_mm = :h, margem_entre_etiquetas_mm = :g, ' +
        '  tipo_margem = :tm, deteccao_fim_etiqueta = :df, modo_picote = :mp, ' +
        '  ativo = :at, atualizado_em = CURRENT_TIMESTAMP ' +
        'WHERE id = :id';
      Q.ParamByName('id').AsInteger := M.Id;
    end
    else
    begin
      Q.SQL.Text :=
        'INSERT INTO modelos_etiqueta ' +
        '(codigo, nome, cabecalho, tipo_impressora, largura_mm, altura_mm, ' +
        ' margem_entre_etiquetas_mm, tipo_margem, deteccao_fim_etiqueta, modo_picote, sistema, ativo) ' +
        'VALUES (:c, :n, :cab, :ti, :w, :h, :g, :tm, :df, :mp, :sis, :at)';
      Q.ParamByName('c').AsString := Trim(M.Codigo);
      Q.ParamByName('sis').AsInteger := Ord(M.Sistema);
    end;
    Q.ParamByName('n').AsString := Trim(M.Nome);
    Q.ParamByName('cab').AsString := Trim(M.Cabecalho);
    Q.ParamByName('ti').AsInteger := M.TipoImpressora;
    Q.ParamByName('w').AsFloat := M.LarguraMM;
    Q.ParamByName('h').AsFloat := M.AlturaMM;
    Q.ParamByName('g').AsFloat := M.MargemEntreEtiquetasMM;
    Q.ParamByName('tm').AsInteger := Ord(M.TipoMargem);
    Q.ParamByName('df').AsInteger := Ord(M.DeteccaoFimEtiqueta);
    Q.ParamByName('mp').AsInteger := Ord(M.ModoPicote);
    Q.ParamByName('at').AsInteger := Ord(M.Ativo);
    Q.ExecSQL;

    if M.Id <= 0 then
    begin
      Q.Close;
      Q.SQL.Text := 'SELECT last_insert_rowid()';
      Q.Open;
      M.Id := Q.Fields[0].AsInteger;
    end;
    Result := M.Id;
  finally
    Q.Free;
  end;
end;

procedure ExcluirModeloEtiqueta(Conn: TZConnection; Id: Integer);
var
  Q: TZQuery;
begin
  if (Conn = nil) or (not Conn.Connected) or (Id <= 0) then
    Exit;
  Q := TZQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := 'DELETE FROM modelos_etiqueta WHERE id = :id AND sistema = 0';
    Q.ParamByName('id').AsInteger := Id;
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

end.
