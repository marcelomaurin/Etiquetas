unit recibohtml;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, Graphics, Forms, Controls, Printers,
  LazUTF8, RLReport, RLTypes, RLConsts, RLUtils;

type
  TModeloNota = record
    Id: Int64;
    Nome: string;
    Texto: string;
    Rotulos: array[1..20] of string;
    Orientacao: string;
    DtCad: string;
  end;

  TDadoNota = record
    Id: Int64;
    NotaId: Int64;
    Colunas: array[1..20] of string;
    DtCad: string;
  end;

  TAlinhamentoBloco = (abEsquerda, abCentro, abDireita);

  TTokenHtml = record
    Texto: string;
    Negrito: Boolean;
    Italico: Boolean;
    Sublinhado: Boolean;
    EscalaFonte: Double;
    QuebraLinha: Boolean;
    NovoParagrafo: Boolean;
    LinhaHorizontal: Boolean;
    Alinhamento: TAlinhamentoBloco;
    EhImagem: Boolean;
    ImagemSrc: string;
    ImagemLargura: Integer;
    ImagemAltura: Integer;
  end;

  TGerarPaginaA4 = function(Indice: Integer): TBitmap of object;
  TListaTokens = array of TTokenHtml;

function SubstituirTagsNota(const HtmlModelo: string; const Modelo: TModeloNota;
  const Dado: TDadoNota; UsarExemploSeVazio: Boolean = False): string;

function RenderizarHtmlPaginas(const Html: string; LarguraPx, AlturaPx, MargemPx: Integer;
  FonteBasePx: Integer = 16): TFPList;

procedure LiberarPaginasBitmap(Paginas: TFPList);

procedure ImprimirLoteA4(AOwner: TComponent; Total: Integer; Gerar: TGerarPaginaA4;
  const Titulo: string; Previa, Paisagem: Boolean);

procedure ImprimirPaginasFortes(AOwner: TComponent; Paginas: TFPList;
  const TituloRelatorio: string; SomentePrevia: Boolean; Paisagem: Boolean = False);

implementation

uses
  fphttpclient, opensslsockets;

type
  TImpressorHtml = class(TComponent)
  private
    FPaginas: TFPList;
    FIndice, FTotal: Integer;
    FGerar: TGerarPaginaA4;
    FImagemRel: TRLImage;
    procedure RelatorioNeedData(Sender: TObject; var MoreData: Boolean);
    procedure BandaBeforePrint(Sender: TObject; var PrintIt: Boolean);
  public
    procedure Executar(Paginas: TFPList; const Titulo: string; SomentePrevia, Paisagem: Boolean);
  end;

function DecodificarEntidades(const S: string): string;
begin
  Result := S;
  Result := StringReplace(Result, '&nbsp;', ' ', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&amp;', '&', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&lt;', '<', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&gt;', '>', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&quot;', '"', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, '&#39;', '''', [rfReplaceAll, rfIgnoreCase]);
end;

function SubstituirTagsNota(const HtmlModelo: string; const Modelo: TModeloNota;
  const Dado: TDadoNota; UsarExemploSeVazio: Boolean = False): string;
var
  I: Integer;
  Tag, Valor: string;
begin
  Result := HtmlModelo;
  for I := 1 to 20 do
  begin
    Tag := Trim(Modelo.Rotulos[I]);
    if Tag = '' then
      Continue;
    Valor := Dado.Colunas[I];
    if (Valor = '') and UsarExemploSeVazio then
      Valor := '[' + Tag + ']';
    Result := StringReplace(Result, '[' + Tag + ']', Valor, [rfReplaceAll, rfIgnoreCase]);
  end;
end;

function ExtrairNomeTag(const Bruto: string; out EhFechamento: Boolean): string;
var
  S: string;
  P: Integer;
begin
  S := Trim(Bruto);
  EhFechamento := False;
  if (Length(S) > 0) and (S[1] = '/') then
  begin
    EhFechamento := True;
    Delete(S, 1, 1);
    S := Trim(S);
  end;
  if (Length(S) > 0) and ((S[Length(S)] = '/') or (S[Length(S)] = '\')) then
    Delete(S, Length(S), 1);
  S := Trim(S);
  P := Pos(' ', S);
  if P > 0 then
    S := Copy(S, 1, P - 1);
  Result := LowerCase(S);
end;

function ExtrairAtributoTag(const BrutoTag, NomeAttr: string): string;
var
  LowerBruto, Chave: string;
  P, StartPos, EndPos: Integer;
  Aspas: Char;
begin
  Result := '';
  LowerBruto := LowerCase(BrutoTag);
  Chave := LowerCase(NomeAttr) + '=';
  P := Pos(Chave, LowerBruto);
  if P <= 0 then Exit;
  StartPos := P + Length(Chave);
  while (StartPos <= Length(BrutoTag)) and (BrutoTag[StartPos] = ' ') do
    Inc(StartPos);
  if StartPos > Length(BrutoTag) then Exit;

  if (BrutoTag[StartPos] = '"') or (BrutoTag[StartPos] = '''') then
  begin
    Aspas := BrutoTag[StartPos];
    Inc(StartPos);
    EndPos := StartPos;
    while (EndPos <= Length(BrutoTag)) and (BrutoTag[EndPos] <> Aspas) do
      Inc(EndPos);
    Result := Trim(Copy(BrutoTag, StartPos, EndPos - StartPos));
  end
  else
  begin
    EndPos := StartPos;
    while (EndPos <= Length(BrutoTag)) and
          not (BrutoTag[EndPos] in [' ', #9, '/', '\', '>']) do
      Inc(EndPos);
    Result := Trim(Copy(BrutoTag, StartPos, EndPos - StartPos));
  end;
end;

function CarregarBitmapImagem(const Src: string): TBitmap;
var
  S, CaminhoLocal: string;
  Pic: TPicture;
  Http: TFPHTTPClient;
  MS: TMemoryStream;
begin
  Result := nil;
  S := Trim(Src);
  if S = '' then Exit;

  Pic := TPicture.Create;
  try
    try
      if (Pos('http://', LowerCase(S)) = 1) or (Pos('https://', LowerCase(S)) = 1) then
      begin
        MS := TMemoryStream.Create;
        Http := TFPHTTPClient.Create(nil);
        try
          Http.AllowRedirect := True;
          Http.ConnectTimeout := 4000;
          Http.IOTimeout := 6000;
          Http.Get(S, MS);
          MS.Position := 0;
          if MS.Size > 0 then
            Pic.LoadFromStream(MS);
        finally
          Http.Free;
          MS.Free;
        end;
      end
      else
      begin
        CaminhoLocal := S;
        if not FileExists(CaminhoLocal) then
          CaminhoLocal := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + S;
        if FileExists(CaminhoLocal) then
          Pic.LoadFromFile(CaminhoLocal);
      end;

      if (Pic.Graphic <> nil) and (Pic.Width > 0) and (Pic.Height > 0) then
      begin
        Result := TBitmap.Create;
        Result.PixelFormat := pf24bit;
        Result.SetSize(Pic.Width, Pic.Height);
        Result.Canvas.Brush.Color := clWhite;
        Result.Canvas.FillRect(0, 0, Result.Width, Result.Height);
        Result.Canvas.Draw(0, 0, Pic.Graphic);
      end;
    except
      FreeAndNil(Result);
    end;
  finally
    Pic.Free;
  end;
end;

function ExtrairAlinhamentoAttr(const Bruto: string; Atual: TAlinhamentoBloco): TAlinhamentoBloco;
var
  L: string;
begin
  Result := Atual;
  L := LowerCase(Bruto);
  if Pos('center', L) > 0 then
    Result := abCentro
  else if Pos('right', L) > 0 then
    Result := abDireita
  else if Pos('left', L) > 0 then
    Result := abEsquerda;
end;

procedure AdicionarToken(var Lista: TListaTokens; const Tok: TTokenHtml);
var
  N: Integer;
begin
  N := Length(Lista);
  SetLength(Lista, N + 1);
  Lista[N] := Tok;
end;

function TokenizarHtml(const Html: string): TListaTokens;
var
  I, Len, FimTag: Integer;
  Acumulado, BrutoTag, NomeTag: string;
  Fechamento: Boolean;
  Negrito, Italico, Sublinhado: Integer;
  Escala: Double;
  Alinhamento: TAlinhamentoBloco;

  procedure DescarregarTexto;
  var
    Tok: TTokenHtml;
  begin
    if Acumulado = '' then
      Exit;
    Tok.Texto := DecodificarEntidades(Acumulado);
    Tok.Negrito := Negrito > 0;
    Tok.Italico := Italico > 0;
    Tok.Sublinhado := Sublinhado > 0;
    Tok.EscalaFonte := Escala;
    Tok.QuebraLinha := False;
    Tok.NovoParagrafo := False;
    Tok.LinhaHorizontal := False;
    Tok.Alinhamento := Alinhamento;
    Tok.EhImagem := False;
    Tok.ImagemSrc := '';
    Tok.ImagemLargura := 0;
    Tok.ImagemAltura := 0;
    AdicionarToken(Result, Tok);
    Acumulado := '';
  end;

  procedure AdicionarControle(Quebra, Paragrafo, Linha: Boolean);
  var
    Tok: TTokenHtml;
  begin
    Tok.Texto := '';
    Tok.Negrito := Negrito > 0;
    Tok.Italico := Italico > 0;
    Tok.Sublinhado := Sublinhado > 0;
    Tok.EscalaFonte := Escala;
    Tok.QuebraLinha := Quebra;
    Tok.NovoParagrafo := Paragrafo;
    Tok.LinhaHorizontal := Linha;
    Tok.Alinhamento := Alinhamento;
    Tok.EhImagem := False;
    Tok.ImagemSrc := '';
    Tok.ImagemLargura := 0;
    Tok.ImagemAltura := 0;
    AdicionarToken(Result, Tok);
  end;

  procedure AdicionarImagem(const Src: string; W, H: Integer);
  var
    Tok: TTokenHtml;
  begin
    Tok.Texto := '';
    Tok.Negrito := False;
    Tok.Italico := False;
    Tok.Sublinhado := False;
    Tok.EscalaFonte := 1.0;
    Tok.QuebraLinha := False;
    Tok.NovoParagrafo := False;
    Tok.LinhaHorizontal := False;
    Tok.Alinhamento := Alinhamento;
    Tok.EhImagem := True;
    Tok.ImagemSrc := Src;
    Tok.ImagemLargura := W;
    Tok.ImagemAltura := H;
    AdicionarToken(Result, Tok);
  end;

begin
  SetLength(Result, 0);
  Acumulado := '';
  Negrito := 0;
  Italico := 0;
  Sublinhado := 0;
  Escala := 1.0;
  Alinhamento := abEsquerda;

  I := 1;
  Len := Length(Html);
  while I <= Len do
  begin
    if Html[I] = '<' then
    begin
      FimTag := Pos('>', Copy(Html, I, Len - I + 1));
      if FimTag > 0 then
      begin
        DescarregarTexto;
        BrutoTag := Copy(Html, I + 1, FimTag - 2);
        NomeTag := ExtrairNomeTag(BrutoTag, Fechamento);

        if (NomeTag = 'b') or (NomeTag = 'strong') then
        begin
          if Fechamento then Negrito := Max(0, Negrito - 1) else Inc(Negrito);
        end
        else if (NomeTag = 'i') or (NomeTag = 'em') then
        begin
          if Fechamento then Italico := Max(0, Italico - 1) else Inc(Italico);
        end
        else if NomeTag = 'u' then
        begin
          if Fechamento then Sublinhado := Max(0, Sublinhado - 1) else Inc(Sublinhado);
        end
        else if NomeTag = 'br' then
        begin
          AdicionarControle(True, False, False);
        end
        else if NomeTag = 'hr' then
        begin
          AdicionarControle(False, False, True);
        end
        else if NomeTag = 'p' then
        begin
          if Fechamento then
          begin
            Alinhamento := abEsquerda;
            AdicionarControle(True, True, False);
          end
          else
          begin
            Alinhamento := ExtrairAlinhamentoAttr(BrutoTag, Alinhamento);
            AdicionarControle(True, False, False);
          end;
        end
        else if NomeTag = 'div' then
        begin
          if Fechamento then
          begin
            Alinhamento := abEsquerda;
            AdicionarControle(True, False, False);
          end
          else
            Alinhamento := ExtrairAlinhamentoAttr(BrutoTag, Alinhamento);
        end
        else if NomeTag = 'center' then
        begin
          if Fechamento then
          begin
            Alinhamento := abEsquerda;
            AdicionarControle(True, False, False);
          end
          else
          begin
            Alinhamento := abCentro;
            AdicionarControle(True, False, False);
          end;
        end
        else if NomeTag = 'right' then
        begin
          if Fechamento then
          begin
            Alinhamento := abEsquerda;
            AdicionarControle(True, False, False);
          end
          else
          begin
            Alinhamento := abDireita;
            AdicionarControle(True, False, False);
          end;
        end
        else if NomeTag = 'left' then
        begin
          if Fechamento then
          begin
            Alinhamento := abEsquerda;
            AdicionarControle(True, False, False);
          end
          else
          begin
            Alinhamento := abEsquerda;
            AdicionarControle(True, False, False);
          end;
        end
        else if NomeTag = 'h1' then
        begin
          if Fechamento then
          begin
            Negrito := Max(0, Negrito - 1);
            Escala := 1.0;
            AdicionarControle(True, True, False);
          end
          else
          begin
            Inc(Negrito);
            Escala := 1.65;
            AdicionarControle(True, False, False);
          end;
        end
        else if NomeTag = 'h2' then
        begin
          if Fechamento then
          begin
            Negrito := Max(0, Negrito - 1);
            Escala := 1.0;
            AdicionarControle(True, True, False);
          end
          else
          begin
            Inc(Negrito);
            Escala := 1.35;
            AdicionarControle(True, False, False);
          end;
        end
        else if NomeTag = 'h3' then
        begin
          if Fechamento then
          begin
            Negrito := Max(0, Negrito - 1);
            Escala := 1.0;
            AdicionarControle(True, True, False);
          end
          else
          begin
            Inc(Negrito);
            Escala := 1.15;
            AdicionarControle(True, False, False);
          end;
        end
        else if NomeTag = 'big' then
        begin
          if Fechamento then Escala := 1.0 else Escala := 1.25;
        end
        else if NomeTag = 'small' then
        begin
          if Fechamento then Escala := 1.0 else Escala := 0.82;
        end
        else if NomeTag = 'li' then
        begin
          if Fechamento then
            AdicionarControle(True, False, False)
          else
          begin
            AdicionarControle(True, False, False);
            Acumulado := '• ';
          end;
        end
        else if (NomeTag = 'ul') or (NomeTag = 'ol') then
        begin
          AdicionarControle(True, False, False);
        end
        else if (NomeTag = 'img') and (not Fechamento) then
        begin
          AdicionarImagem(
            ExtrairAtributoTag(BrutoTag, 'src'),
            StrToIntDef(StringReplace(ExtrairAtributoTag(BrutoTag, 'width'), 'px', '', [rfIgnoreCase]), 0),
            StrToIntDef(StringReplace(ExtrairAtributoTag(BrutoTag, 'height'), 'px', '', [rfIgnoreCase]), 0)
          );
        end;

        I := I + FimTag;
        Continue;
      end;
    end
    else if (Html[I] = #13) then
    begin
      Inc(I);
      Continue;
    end
    else if (Html[I] = #10) then
    begin
      DescarregarTexto;
      AdicionarControle(True, False, False);
      Inc(I);
      Continue;
    end;

    Acumulado := Acumulado + Html[I];
    Inc(I);
  end;
  DescarregarTexto;
end;

type
  TSegmentoLinha = record
    Texto: string;
    Estilo: TFontStyles;
    TamanhoPx: Integer;
    LarguraPx: Integer;
    AlturaPx: Integer;
  end;

  TLinhaRender = record
    Segmentos: array of TSegmentoLinha;
    LarguraTotal: Integer;
    AlturaMax: Integer;
    Alinhamento: TAlinhamentoBloco;
    EhLinhaHorizontal: Boolean;
    EhImagem: Boolean;
    ImagemBmp: TBitmap;
    ImagemW: Integer;
    ImagemH: Integer;
    ImagemErroSrc: string;
    EspacoExtraDepois: Integer;
  end;

procedure AplicarEstiloFonte(C: TCanvas; Estilo: TFontStyles; TamanhoPx: Integer);
begin
  C.Font.Name := 'Arial';
  C.Font.Color := clBlack;
  C.Font.Style := Estilo;
  C.Font.Height := -TamanhoPx;
end;

function RenderizarHtmlPaginas(const Html: string; LarguraPx, AlturaPx, MargemPx: Integer;
  FonteBasePx: Integer = 16): TFPList;
var
  Tokens: TListaTokens;
  Linhas: array of TLinhaRender;
  LinhaAtual: TLinhaRender;
  AreaUtilW, I, J, X, Y, AlturaLinhaPadrao: Integer;
  BmpMedida, Pagina: TBitmap;
  Palavras: TStringList;
  Estilo: TFontStyles;
  TamPx: Integer;

  function NovaPagina: TBitmap;
  begin
    Result := TBitmap.Create;
    Result.PixelFormat := pf24bit;
    Result.SetSize(LarguraPx, AlturaPx);
    Result.Canvas.Brush.Color := clWhite;
    Result.Canvas.FillRect(0, 0, LarguraPx, AlturaPx);
  end;

  procedure IniciarLinha(Alin: TAlinhamentoBloco);
  begin
    SetLength(LinhaAtual.Segmentos, 0);
    LinhaAtual.LarguraTotal := 0;
    LinhaAtual.AlturaMax := AlturaLinhaPadrao;
    LinhaAtual.Alinhamento := Alin;
    LinhaAtual.EhLinhaHorizontal := False;
    LinhaAtual.EhImagem := False;
    LinhaAtual.ImagemBmp := nil;
    LinhaAtual.ImagemW := 0;
    LinhaAtual.ImagemH := 0;
    LinhaAtual.ImagemErroSrc := '';
    LinhaAtual.EspacoExtraDepois := 0;
  end;

  procedure FecharLinha(EspacoExtra: Integer = 0);
  var
    N: Integer;
  begin
    LinhaAtual.EspacoExtraDepois := EspacoExtra;
    N := Length(Linhas);
    SetLength(Linhas, N + 1);
    Linhas[N] := LinhaAtual;
    IniciarLinha(LinhaAtual.Alinhamento);
  end;

  procedure AdicionarPalavra(const Palavra: string; Est: TFontStyles; Tam: Integer; Alin: TAlinhamentoBloco);
  var
    W, H, N: Integer;
    Seg: TSegmentoLinha;
  begin
    AplicarEstiloFonte(BmpMedida.Canvas, Est, Tam);
    W := BmpMedida.Canvas.TextWidth(Palavra);
    H := BmpMedida.Canvas.TextHeight('Ag');
    if H < AlturaLinhaPadrao then
      H := AlturaLinhaPadrao;

    if (LinhaAtual.LarguraTotal > 0) and (LinhaAtual.LarguraTotal + W > AreaUtilW) then
      FecharLinha(0);

    LinhaAtual.Alinhamento := Alin;
    Seg.Texto := Palavra;
    Seg.Estilo := Est;
    Seg.TamanhoPx := Tam;
    Seg.LarguraPx := W;
    Seg.AlturaPx := H;

    N := Length(LinhaAtual.Segmentos);
    SetLength(LinhaAtual.Segmentos, N + 1);
    LinhaAtual.Segmentos[N] := Seg;
    Inc(LinhaAtual.LarguraTotal, W);
    if H > LinhaAtual.AlturaMax then
      LinhaAtual.AlturaMax := H;
  end;

  procedure QuebrarEmPalavras(const S: string; Destino: TStringList);
  var
    K: Integer;
    Atual: string;
  begin
    Destino.Clear;
    Atual := '';
    for K := 1 to Length(S) do
    begin
      if S[K] = ' ' then
      begin
        if Atual <> '' then
        begin
          Destino.Add(Atual);
          Atual := '';
        end;
        Destino.Add(' ');
      end
      else
        Atual := Atual + S[K];
    end;
    if Atual <> '' then
      Destino.Add(Atual);
  end;

begin
  Result := TFPList.Create;
  AreaUtilW := Max(100, LarguraPx - 2 * MargemPx);
  AlturaLinhaPadrao := Round(FonteBasePx * 1.35);

  BmpMedida := TBitmap.Create;
  Palavras := TStringList.Create;
  try
    BmpMedida.SetSize(16, 16);
    Tokens := TokenizarHtml(Html);
    SetLength(Linhas, 0);
    IniciarLinha(abEsquerda);

    for I := 0 to High(Tokens) do
    begin
      if Tokens[I].LinhaHorizontal then
      begin
        if Length(LinhaAtual.Segmentos) > 0 then
          FecharLinha(0);
        LinhaAtual.EhLinhaHorizontal := True;
        LinhaAtual.AlturaMax := Max(12, FonteBasePx);
        FecharLinha(Round(FonteBasePx * 0.4));
        Continue;
      end;

      if Tokens[I].EhImagem then
      begin
        if Length(LinhaAtual.Segmentos) > 0 then
          FecharLinha(0);
        LinhaAtual.EhImagem := True;
        LinhaAtual.Alinhamento := Tokens[I].Alinhamento;
        LinhaAtual.ImagemBmp := CarregarBitmapImagem(Tokens[I].ImagemSrc);
        if Assigned(LinhaAtual.ImagemBmp) then
        begin
          if (Tokens[I].ImagemLargura > 0) and (Tokens[I].ImagemAltura > 0) then
          begin
            LinhaAtual.ImagemW := Tokens[I].ImagemLargura;
            LinhaAtual.ImagemH := Tokens[I].ImagemAltura;
          end
          else if Tokens[I].ImagemLargura > 0 then
          begin
            LinhaAtual.ImagemW := Tokens[I].ImagemLargura;
            LinhaAtual.ImagemH := Max(1, Round(LinhaAtual.ImagemBmp.Height * (LinhaAtual.ImagemW / LinhaAtual.ImagemBmp.Width)));
          end
          else if Tokens[I].ImagemAltura > 0 then
          begin
            LinhaAtual.ImagemH := Tokens[I].ImagemAltura;
            LinhaAtual.ImagemW := Max(1, Round(LinhaAtual.ImagemBmp.Width * (LinhaAtual.ImagemH / LinhaAtual.ImagemBmp.Height)));
          end
          else
          begin
            LinhaAtual.ImagemW := Min(220, LinhaAtual.ImagemBmp.Width);
            LinhaAtual.ImagemH := Max(1, Round(LinhaAtual.ImagemBmp.Height * (LinhaAtual.ImagemW / LinhaAtual.ImagemBmp.Width)));
          end;

          if LinhaAtual.ImagemW > AreaUtilW then
          begin
            LinhaAtual.ImagemH := Max(1, Round(LinhaAtual.ImagemH * (AreaUtilW / LinhaAtual.ImagemW)));
            LinhaAtual.ImagemW := AreaUtilW;
          end;
        end
        else
        begin
          LinhaAtual.ImagemW := Max(120, Min(AreaUtilW, IfThen(Tokens[I].ImagemLargura > 0, Tokens[I].ImagemLargura, 240)));
          LinhaAtual.ImagemH := Max(40, IfThen(Tokens[I].ImagemAltura > 0, Tokens[I].ImagemAltura, 64));
          LinhaAtual.ImagemErroSrc := Tokens[I].ImagemSrc;
        end;
        LinhaAtual.LarguraTotal := LinhaAtual.ImagemW;
        LinhaAtual.AlturaMax := LinhaAtual.ImagemH;
        FecharLinha(Round(FonteBasePx * 0.4));
        Continue;
      end;

      if Tokens[I].QuebraLinha then
      begin
        if Tokens[I].NovoParagrafo then
          FecharLinha(Round(FonteBasePx * 0.55))
        else
          FecharLinha(0);
        LinhaAtual.Alinhamento := Tokens[I].Alinhamento;
        Continue;
      end;

      Estilo := [];
      if Tokens[I].Negrito then Include(Estilo, fsBold);
      if Tokens[I].Italico then Include(Estilo, fsItalic);
      if Tokens[I].Sublinhado then Include(Estilo, fsUnderline);
      TamPx := Max(8, Round(FonteBasePx * Tokens[I].EscalaFonte));

      QuebrarEmPalavras(Tokens[I].Texto, Palavras);
      for J := 0 to Palavras.Count - 1 do
      begin
        if (Palavras[J] = ' ') and (Length(LinhaAtual.Segmentos) = 0) then
          Continue;
        AdicionarPalavra(Palavras[J], Estilo, TamPx, Tokens[I].Alinhamento);
      end;
    end;

    if Length(LinhaAtual.Segmentos) > 0 then
      FecharLinha(0);

    Pagina := NovaPagina;
    Result.Add(Pagina);
    Y := MargemPx;

    for I := 0 to High(Linhas) do
    begin
      if Y + Linhas[I].AlturaMax > AlturaPx - MargemPx then
      begin
        Pagina := NovaPagina;
        Result.Add(Pagina);
        Y := MargemPx;
      end;

      if Linhas[I].EhLinhaHorizontal then
      begin
        Pagina.Canvas.Pen.Color := clGray;
        Pagina.Canvas.Pen.Width := Max(1, FonteBasePx div 12);
        Pagina.Canvas.MoveTo(MargemPx, Y + Linhas[I].AlturaMax div 2);
        Pagina.Canvas.LineTo(LarguraPx - MargemPx, Y + Linhas[I].AlturaMax div 2);
      end
      else if Linhas[I].EhImagem then
      begin
        case Linhas[I].Alinhamento of
          abCentro: X := MargemPx + Max(0, (AreaUtilW - Linhas[I].ImagemW) div 2);
          abDireita: X := MargemPx + Max(0, AreaUtilW - Linhas[I].ImagemW);
        else
          X := MargemPx;
        end;

        if Assigned(Linhas[I].ImagemBmp) then
          Pagina.Canvas.StretchDraw(Rect(X, Y, X + Linhas[I].ImagemW, Y + Linhas[I].ImagemH), Linhas[I].ImagemBmp)
        else
        begin
          Pagina.Canvas.Pen.Color := clSilver;
          Pagina.Canvas.Pen.Style := psDash;
          Pagina.Canvas.Brush.Color := $00F7F7F7;
          Pagina.Canvas.Rectangle(X, Y, X + Linhas[I].ImagemW, Y + Linhas[I].ImagemH);
          Pagina.Canvas.Pen.Style := psSolid;
          AplicarEstiloFonte(Pagina.Canvas, [fsItalic], Max(12, Round(FonteBasePx * 0.75)));
          Pagina.Canvas.Brush.Style := bsClear;
          Pagina.Canvas.TextOut(X + 8, Y + 8, '[Imagem: ' + Linhas[I].ImagemErroSrc + ']');
        end;
      end
      else
      begin
        case Linhas[I].Alinhamento of
          abCentro: X := MargemPx + Max(0, (AreaUtilW - Linhas[I].LarguraTotal) div 2);
          abDireita: X := MargemPx + Max(0, AreaUtilW - Linhas[I].LarguraTotal);
        else
          X := MargemPx;
        end;

        for J := 0 to High(Linhas[I].Segmentos) do
        begin
          AplicarEstiloFonte(Pagina.Canvas, Linhas[I].Segmentos[J].Estilo,
            Linhas[I].Segmentos[J].TamanhoPx);
          Pagina.Canvas.Brush.Style := bsClear;
          Pagina.Canvas.TextOut(X,
            Y + (Linhas[I].AlturaMax - Linhas[I].Segmentos[J].AlturaPx),
            Linhas[I].Segmentos[J].Texto);
          Inc(X, Linhas[I].Segmentos[J].LarguraPx);
        end;
      end;

      Inc(Y, Linhas[I].AlturaMax + Linhas[I].EspacoExtraDepois);
    end;
  finally
    for I := 0 to High(Linhas) do
      if Assigned(Linhas[I].ImagemBmp) then
        Linhas[I].ImagemBmp.Free;
    Palavras.Free;
    BmpMedida.Free;
  end;
end;

procedure LiberarPaginasBitmap(Paginas: TFPList);
var
  I: Integer;
begin
  if not Assigned(Paginas) then
    Exit;
  for I := 0 to Paginas.Count - 1 do
    TObject(Paginas[I]).Free;
  Paginas.Free;
end;

function MMRelA4(V: Double): Integer;
begin
  Result := Round(V * ScreenPPI / 25.4);
end;

procedure TImpressorHtml.RelatorioNeedData(Sender: TObject; var MoreData: Boolean);
begin
  Inc(FIndice);
  MoreData := FIndice < FTotal;
end;

procedure TImpressorHtml.BandaBeforePrint(Sender: TObject; var PrintIt: Boolean);
var B: TBitmap;
begin
  PrintIt := (FIndice >= 0) and (FIndice < FTotal);
  if not PrintIt then Exit;
  if Assigned(FGerar) then
  begin
    B := FGerar(FIndice);
    try FImagemRel.Picture.Assign(B) finally B.Free end;
  end
  else FImagemRel.Picture.Assign(TBitmap(FPaginas[FIndice]));
end;

procedure ImprimirLoteA4(AOwner: TComponent; Total: Integer; Gerar: TGerarPaginaA4;
  const Titulo: string; Previa, Paisagem: Boolean);
var Imp: TImpressorHtml;
begin
  if (Total <= 0) or not Assigned(Gerar) then Exit;
  Imp := TImpressorHtml.Create(AOwner);
  try
    Imp.FTotal := Total;
    Imp.FGerar := Gerar;
    Imp.Executar(nil, Titulo, Previa, Paisagem);
  finally Imp.Free end;
end;

procedure TImpressorHtml.Executar(Paginas: TFPList; const Titulo: string; SomentePrevia, Paisagem: Boolean);
var
  R: TRLReport;
  Banda: TRLBand;
  LargMM, AltMM: Integer;
begin
  if Assigned(Paginas) then FTotal := Paginas.Count;
  if FTotal <= 0 then Exit;
  FPaginas := Paginas;
  FIndice := -1;

  if Paisagem then
  begin
    LargMM := 297;
    AltMM := 210;
  end
  else
  begin
    LargMM := 210;
    AltMM := 297;
  end;

  R := TRLReport.Create(Self);
  try
    R.Title := Titulo;
    R.PageSetup.PaperSize := fpA4;
    if Paisagem then
      R.PageSetup.Orientation := poLandscape
    else
      R.PageSetup.Orientation := poPortrait;
    R.Margins.LeftMargin := 0;
    R.Margins.RightMargin := 0;
    R.Margins.TopMargin := 0;
    R.Margins.BottomMargin := 0;
    R.PrintDialog := True;
    R.OnNeedData := @RelatorioNeedData;

    Banda := TRLBand.Create(R);
    Banda.Parent := R;
    Banda.BandType := btDetail;
    Banda.Height := MMRelA4(AltMM);
    Banda.BeforePrint := @BandaBeforePrint;

    FImagemRel := TRLImage.Create(R);
    FImagemRel.Parent := Banda;
    FImagemRel.Stretch := True;
    FImagemRel.SetBounds(0, 0, MMRelA4(LargMM), MMRelA4(AltMM));

    if SomentePrevia then
      R.PreviewModal
    else
      R.Print;
  finally
    FImagemRel := nil;
    R.Free;
  end;
end;

procedure ImprimirPaginasFortes(AOwner: TComponent; Paginas: TFPList;
  const TituloRelatorio: string; SomentePrevia: Boolean; Paisagem: Boolean = False);
var
  Imp: TImpressorHtml;
begin
  Imp := TImpressorHtml.Create(AOwner);
  try
    Imp.Executar(Paginas, TituloRelatorio, SomentePrevia, Paisagem);
  finally
    Imp.Free;
  end;
end;

end.
