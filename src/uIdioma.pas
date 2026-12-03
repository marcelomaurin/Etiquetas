unit uIdioma;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, StdCtrls, ExtCtrls, ComCtrls, Buttons,
  Menus, Forms, Grids, DBGrids, LazUTF8;

type
  TIdiomaInfo = record
    Codigo: string;
    NomeNativo: string;
    InnoNome: string;
  end;

const
  IDIOMAS_SUPORTADOS: array[0..9] of TIdiomaInfo = (
    (Codigo: 'pt'; NomeNativo: 'Português (Brasil)'; InnoNome: 'brazilianportuguese'),
    (Codigo: 'en'; NomeNativo: 'English';            InnoNome: 'english'),
    (Codigo: 'es'; NomeNativo: 'Español';            InnoNome: 'spanish'),
    (Codigo: 'ru'; NomeNativo: 'Русский';            InnoNome: 'russian'),
    (Codigo: 'ar'; NomeNativo: 'العربية';            InnoNome: 'arabic'),
    (Codigo: 'fr'; NomeNativo: 'Français';           InnoNome: 'french'),
    (Codigo: 'de'; NomeNativo: 'Deutsch';            InnoNome: 'german'),
    (Codigo: 'hi'; NomeNativo: 'हिन्दी';             InnoNome: 'hindi'),
    (Codigo: 'zh'; NomeNativo: '简体中文';           InnoNome: 'chinesesimplified'),
    (Codigo: 'ja'; NomeNativo: '日本語';             InnoNome: 'japanese')
  );

function IdiomaAtual: string;
function IndiceIdiomaAtual: Integer;
function NormalizarCodigoIdioma(const ACodigo: string): string;
function NomeNativoIdioma(const ACodigo: string): string;
procedure DefinirIdioma(const ACodigo: string);
function Tr(const ATexto: string): string;
function TrFmt(const ATexto: string; const Args: array of const): string;
procedure TraduzirControle(ARoot: TComponent);
procedure TraduzirFormulario(AForm: TForm);

implementation

type
  TOrigTexto = record
    Obj: Pointer;
    Prop: Integer; { 0=Caption, 1=Hint, 2=TextHint }
    Valor: string;
  end;

  TOrigLista = record
    Obj: Pointer;
    Itens: array of string;
  end;

var
  GIdiomaAtual: string = 'pt';
  GChaves: TStringList = nil;
  GValores: TStringList = nil;
  GOrigTextos: array of TOrigTexto;
  GOrigListas: array of TOrigLista;

function UnescapeLangStr(const S: string): string;
var
  I, Len: Integer;
begin
  Result := '';
  I := 1;
  Len := Length(S);
  while I <= Len do
  begin
    if (S[I] = '\') and (I < Len) then
    begin
      case S[I + 1] of
        'n': Result := Result + #10;
        'r': Result := Result + #13;
        't': Result := Result + #9;
        '\': Result := Result + '\';
      else
        Result := Result + S[I + 1];
      end;
      Inc(I, 2);
    end
    else
    begin
      Result := Result + S[I];
      Inc(I);
    end;
  end;
end;

function NormalizarCodigoIdioma(const ACodigo: string): string;
var
  S: string;
  I: Integer;
begin
  S := LowerCase(Trim(ACodigo));
  if S = '' then
    Exit('pt');

  for I := Low(IDIOMAS_SUPORTADOS) to High(IDIOMAS_SUPORTADOS) do
  begin
    if (S = IDIOMAS_SUPORTADOS[I].Codigo) or
       (S = LowerCase(IDIOMAS_SUPORTADOS[I].InnoNome)) then
      Exit(IDIOMAS_SUPORTADOS[I].Codigo);
  end;

  if (Pos('pt', S) = 1) or (Pos('portug', S) > 0) then Exit('pt');
  if (Pos('en', S) = 1) or (Pos('ingl', S) > 0) then Exit('en');
  if (Pos('es', S) = 1) or (Pos('espan', S) > 0) then Exit('es');
  if (Pos('ru', S) = 1) or (Pos('russ', S) > 0) then Exit('ru');
  if (Pos('ar', S) = 1) or (Pos('arab', S) > 0) then Exit('ar');
  if (Pos('fr', S) = 1) or (Pos('fran', S) > 0) then Exit('fr');
  if (Pos('de', S) = 1) or (Pos('alem', S) > 0) or (Pos('germ', S) > 0) then Exit('de');
  if (Pos('hi', S) = 1) or (Pos('hind', S) > 0) or (Pos('ind', S) > 0) then Exit('hi');
  if (Pos('zh', S) = 1) or (Pos('chin', S) > 0) then Exit('zh');
  if (Pos('ja', S) = 1) or (Pos('jp', S) = 1) or (Pos('japon', S) > 0) then Exit('ja');

  Result := 'pt';
end;

function NomeNativoIdioma(const ACodigo: string): string;
var
  Cod: string;
  I: Integer;
begin
  Cod := NormalizarCodigoIdioma(ACodigo);
  for I := Low(IDIOMAS_SUPORTADOS) to High(IDIOMAS_SUPORTADOS) do
    if IDIOMAS_SUPORTADOS[I].Codigo = Cod then
      Exit(IDIOMAS_SUPORTADOS[I].NomeNativo);
  Result := 'Português (Brasil)';
end;

function IdiomaAtual: string;
begin
  Result := GIdiomaAtual;
end;

function IndiceIdiomaAtual: Integer;
var
  I: Integer;
begin
  for I := Low(IDIOMAS_SUPORTADOS) to High(IDIOMAS_SUPORTADOS) do
    if IDIOMAS_SUPORTADOS[I].Codigo = GIdiomaAtual then
      Exit(I);
  Result := 0;
end;

function FindLangFile(const ACodigo: string): string;
var
  AppDir, NomeArq: string;
  Candidatos: array[0..3] of string;
  I: Integer;
begin
  Result := '';
  NomeArq := ACodigo + '.lang';
  AppDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  Candidatos[0] := AppDir + 'lang' + PathDelim + NomeArq;
  Candidatos[1] := ExpandFileName(AppDir + '..' + PathDelim + 'lang' + PathDelim + NomeArq);
  Candidatos[2] := IncludeTrailingPathDelimiter(GetAppConfigDir(True)) + 'lang' + PathDelim + NomeArq;
  Candidatos[3] := IncludeTrailingPathDelimiter(GetAppConfigDir(False)) + 'lang' + PathDelim + NomeArq;

  for I := Low(Candidatos) to High(Candidatos) do
    if FileExists(Candidatos[I]) then
      Exit(Candidatos[I]);
end;

procedure LimparDicionario;
begin
  if Assigned(GChaves) then
    GChaves.Clear;
  if Assigned(GValores) then
    GValores.Clear;
end;

procedure DefinirIdioma(const ACodigo: string);
var
  Cod, Caminho, Linha, Chave, Valor: string;
  SL: TStringList;
  I, P, PosVal: Integer;
begin
  Cod := NormalizarCodigoIdioma(ACodigo);
  GIdiomaAtual := Cod;

  if not Assigned(GChaves) then
  begin
    GChaves := TStringList.Create;
    GChaves.CaseSensitive := True;
    GChaves.UseLocale := False;
    GChaves.Sorted := True;
    GChaves.Duplicates := dupIgnore;
  end;
  if not Assigned(GValores) then
    GValores := TStringList.Create;

  LimparDicionario;
  if Cod = 'pt' then
    Exit;

  Caminho := FindLangFile(Cod);
  if Caminho = '' then
    Exit;

  SL := TStringList.Create;
  try
    SL.LoadFromFile(Caminho);
    for I := 0 to SL.Count - 1 do
    begin
      Linha := SL[I];
      if (Linha = '') or (Linha[1] = '#') then
        Continue;
      P := Pos(#9, Linha);
      if P <= 1 then
        Continue;
      Chave := UnescapeLangStr(Copy(Linha, 1, P - 1));
      Valor := UnescapeLangStr(Copy(Linha, P + 1, MaxInt));
      if (Chave <> '') and (Valor <> '') then
      begin
        if not GChaves.Find(Chave, PosVal) then
        begin
          PosVal := GValores.Add(Valor);
          GChaves.AddObject(Chave, TObject(PtrInt(PosVal)));
        end;
      end;
    end;
  finally
    SL.Free;
  end;
end;

function Tr(const ATexto: string): string;
var
  Idx, ValIdx: Integer;
begin
  if (ATexto = '') or (GIdiomaAtual = 'pt') or (not Assigned(GChaves)) or (GChaves.Count = 0) then
    Exit(ATexto);

  if GChaves.Find(ATexto, Idx) then
  begin
    ValIdx := PtrInt(GChaves.Objects[Idx]);
    if (ValIdx >= 0) and (ValIdx < GValores.Count) and (GValores[ValIdx] <> '') then
      Exit(GValores[ValIdx]);
  end;

  Result := ATexto;
end;

function TrFmt(const ATexto: string; const Args: array of const): string;
begin
  Result := Format(Tr(ATexto), Args);
end;

function ObterOuRegistrarOrig(Obj: Pointer; Prop: Integer; const Atual: string): string;
var
  I, N: Integer;
begin
  for I := 0 to High(GOrigTextos) do
  begin
    if (GOrigTextos[I].Obj = Obj) and (GOrigTextos[I].Prop = Prop) then
      Exit(GOrigTextos[I].Valor);
  end;
  N := Length(GOrigTextos);
  SetLength(GOrigTextos, N + 1);
  GOrigTextos[N].Obj := Obj;
  GOrigTextos[N].Prop := Prop;
  GOrigTextos[N].Valor := Atual;
  Result := Atual;
end;

procedure ObterOuRegistrarLista(Obj: Pointer; Items: TStrings; out Orig: TStringArray);
var
  I, J, N: Integer;
begin
  for I := 0 to High(GOrigListas) do
  begin
    if GOrigListas[I].Obj = Obj then
    begin
      if Length(GOrigListas[I].Itens) = Items.Count then
      begin
        SetLength(Orig, Length(GOrigListas[I].Itens));
        for J := 0 to High(Orig) do
          Orig[J] := GOrigListas[I].Itens[J];
        Exit;
      end;
      { Lista mudou de tamanho: atualiza snapshot }
      SetLength(GOrigListas[I].Itens, Items.Count);
      SetLength(Orig, Items.Count);
      for J := 0 to Items.Count - 1 do
      begin
        GOrigListas[I].Itens[J] := Items[J];
        Orig[J] := Items[J];
      end;
      Exit;
    end;
  end;

  N := Length(GOrigListas);
  SetLength(GOrigListas, N + 1);
  GOrigListas[N].Obj := Obj;
  SetLength(GOrigListas[N].Itens, Items.Count);
  SetLength(Orig, Items.Count);
  for J := 0 to Items.Count - 1 do
  begin
    GOrigListas[N].Itens[J] := Items[J];
    Orig[J] := Items[J];
  end;
end;

function PareceCaminhoOuNumero(const S: string): Boolean;
var
  T: string;
begin
  T := Trim(S);
  if T = '' then Exit(True);
  if (T = '-') or (T = '<') or (T = '>') then Exit(True);
  if (Pos(':\', T) > 0) or (Pos('.db', LowerCase(T)) > 0) or (Pos('.dll', LowerCase(T)) > 0) then
    Exit(True);
  if (Pos('@', T) > 0) and (Pos(' ', T) = 0) then
    Exit(True);
  Result := False;
end;

procedure TraduzirProp(Obj: Pointer; Prop: Integer; var Valor: string);
var
  Orig: string;
begin
  if PareceCaminhoOuNumero(Valor) then
    Exit;
  Orig := ObterOuRegistrarOrig(Obj, Prop, Valor);
  Valor := Tr(Orig);
end;

procedure TraduzirControle(ARoot: TComponent);
var
  I, J, IdxSel: Integer;
  C: TComponent;
  S: string;
  OrigItens: TStringArray;
  CB: TComboBox;
  RG: TRadioGroup;
  LB: TListBox;
  MI: TMenuItem;
  SG: TStringGrid;
  DG: TDBGrid;
begin
  if not Assigned(ARoot) then
    Exit;

  { Tag = -999 marca controles que nao devem ser traduzidos (ex.: combo de idiomas) }
  if ARoot.Tag = -999 then
    Exit;

  if ARoot is TControl then
  begin
    if TControl(ARoot).Hint <> '' then
    begin
      S := TControl(ARoot).Hint;
      TraduzirProp(ARoot, 1, S);
      TControl(ARoot).Hint := S;
    end;
  end;

  if ARoot is TForm then
  begin
    S := TForm(ARoot).Caption;
    TraduzirProp(ARoot, 0, S);
    TForm(ARoot).Caption := S;
  end
  else if ARoot is TLabel then
  begin
    S := TLabel(ARoot).Caption;
    TraduzirProp(ARoot, 0, S);
    TLabel(ARoot).Caption := S;
  end
  else if ARoot is TButton then
  begin
    S := TButton(ARoot).Caption;
    TraduzirProp(ARoot, 0, S);
    TButton(ARoot).Caption := S;
  end
  else if ARoot is TBitBtn then
  begin
    S := TBitBtn(ARoot).Caption;
    TraduzirProp(ARoot, 0, S);
    TBitBtn(ARoot).Caption := S;
  end
  else if ARoot is TSpeedButton then
  begin
    S := TSpeedButton(ARoot).Caption;
    TraduzirProp(ARoot, 0, S);
    TSpeedButton(ARoot).Caption := S;
  end
  else if ARoot is TCheckBox then
  begin
    S := TCheckBox(ARoot).Caption;
    TraduzirProp(ARoot, 0, S);
    TCheckBox(ARoot).Caption := S;
  end
  else if ARoot is TRadioButton then
  begin
    S := TRadioButton(ARoot).Caption;
    TraduzirProp(ARoot, 0, S);
    TRadioButton(ARoot).Caption := S;
  end
  else if ARoot is TGroupBox then
  begin
    S := TGroupBox(ARoot).Caption;
    TraduzirProp(ARoot, 0, S);
    TGroupBox(ARoot).Caption := S;
  end
  else if ARoot is TTabSheet then
  begin
    S := TTabSheet(ARoot).Caption;
    TraduzirProp(ARoot, 0, S);
    TTabSheet(ARoot).Caption := S;
  end
  else if ARoot is TPanel then
  begin
    S := TPanel(ARoot).Caption;
    if Trim(S) <> '' then
    begin
      TraduzirProp(ARoot, 0, S);
      TPanel(ARoot).Caption := S;
    end;
  end
  else if ARoot is TEdit then
  begin
    if TEdit(ARoot).TextHint <> '' then
    begin
      S := TEdit(ARoot).TextHint;
      TraduzirProp(ARoot, 2, S);
      TEdit(ARoot).TextHint := S;
    end;
  end
  else if ARoot is TComboBox then
  begin
    CB := TComboBox(ARoot);
    if (CB.Style = csDropDownList) and (CB.Items.Count > 0) then
    begin
      IdxSel := CB.ItemIndex;
      ObterOuRegistrarLista(CB, CB.Items, OrigItens);
      CB.Items.BeginUpdate;
      try
        for J := 0 to High(OrigItens) do
          CB.Items[J] := Tr(OrigItens[J]);
      finally
        CB.Items.EndUpdate;
      end;
      if (IdxSel >= 0) and (IdxSel < CB.Items.Count) then
        CB.ItemIndex := IdxSel;
    end;
  end
  else if ARoot is TRadioGroup then
  begin
    RG := TRadioGroup(ARoot);
    S := RG.Caption;
    TraduzirProp(RG, 0, S);
    RG.Caption := S;
    if RG.Items.Count > 0 then
    begin
      IdxSel := RG.ItemIndex;
      ObterOuRegistrarLista(RG, RG.Items, OrigItens);
      RG.Items.BeginUpdate;
      try
        for J := 0 to High(OrigItens) do
          RG.Items[J] := Tr(OrigItens[J]);
      finally
        RG.Items.EndUpdate;
      end;
      if (IdxSel >= 0) and (IdxSel < RG.Items.Count) then
        RG.ItemIndex := IdxSel;
    end;
  end
  else if ARoot is TListBox then
  begin
    LB := TListBox(ARoot);
    if LB.Items.Count > 0 then
    begin
      IdxSel := LB.ItemIndex;
      ObterOuRegistrarLista(LB, LB.Items, OrigItens);
      LB.Items.BeginUpdate;
      try
        for J := 0 to High(OrigItens) do
          LB.Items[J] := Tr(OrigItens[J]);
      finally
        LB.Items.EndUpdate;
      end;
      if (IdxSel >= 0) and (IdxSel < LB.Items.Count) then
        LB.ItemIndex := IdxSel;
    end;
  end
  else if ARoot is TStringGrid then
  begin
    SG := TStringGrid(ARoot);
    if (SG.FixedRows > 0) and (SG.RowCount > 0) then
    begin
      for J := 0 to SG.ColCount - 1 do
      begin
        S := SG.Cells[J, 0];
        if Trim(S) <> '' then
        begin
          TraduzirProp(SG, 100 + J, S);
          SG.Cells[J, 0] := S;
        end;
      end;
    end;
  end
  else if ARoot is TDBGrid then
  begin
    DG := TDBGrid(ARoot);
    for J := 0 to DG.Columns.Count - 1 do
    begin
      S := DG.Columns[J].Title.Caption;
      if Trim(S) <> '' then
      begin
        TraduzirProp(DG.Columns[J], 0, S);
        DG.Columns[J].Title.Caption := S;
      end;
    end;
  end
  else if ARoot is TMainMenu then
  begin
    for I := 0 to TMainMenu(ARoot).Items.Count - 1 do
      TraduzirControle(TMainMenu(ARoot).Items[I]);
  end
  else if ARoot is TMenuItem then
  begin
    MI := TMenuItem(ARoot);
    if (MI.Caption <> '') and (MI.Caption <> '-') then
    begin
      S := MI.Caption;
      TraduzirProp(MI, 0, S);
      MI.Caption := S;
    end;
    for I := 0 to MI.Count - 1 do
      TraduzirControle(MI.Items[I]);
  end;

  for I := 0 to ARoot.ComponentCount - 1 do
    TraduzirControle(ARoot.Components[I]);

  if ARoot is TWinControl then
    for I := 0 to TWinControl(ARoot).ControlCount - 1 do
      if TWinControl(ARoot).Controls[I].Owner <> ARoot then
        TraduzirControle(TWinControl(ARoot).Controls[I]);
end;

procedure TraduzirFormulario(AForm: TForm);
begin
  TraduzirControle(AForm);
end;

finalization
  FreeAndNil(GChaves);
  FreeAndNil(GValores);

end.
