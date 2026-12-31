program testar_inicio;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Classes, SysUtils, Graphics, Controls, StdCtrls,
  ExtCtrls, inicio, certificado, imagemia, base64, pix, qrmidia, enviosarquivo, zipper, mercadolivre,
  ZConnection, tabelafinalidade, crudfinalidade, wizardimpressao, etiquetasnovas,
  sobre, uIdioma;

var
  Log: TStringList;
  Saida: string;

procedure Check(OK: Boolean; const Mensagem: string);
begin
  if not OK then raise Exception.Create(Mensagem);
  Log.Add('OK: ' + Mensagem);
end;

procedure SalvarImagem(G: TGraphic; const Nome: string);
var P: TPortableNetworkGraphic;
begin
  P := TPortableNetworkGraphic.Create;
  try P.Assign(G); P.SaveToFile(Saida + Nome + '.png'); finally P.Free; end;
end;

procedure Capturar(F: TForm; const Nome: string);
var B: TBitmap;
begin
  F.Show;
  Application.ProcessMessages;
  B := TBitmap.Create;
  try
    F.GetFormImage(B);
    SalvarImagem(B, Nome);
  finally B.Free; end;
end;

procedure TestarInicio;
var F: TForm; D: TInicio; I, J, N: Integer; E: TEdit; C: TCartaoInicio;
begin
  F := TForm.CreateNew(nil);
  try
    F.SetBounds(20, 20, 1120, 820);
    D := TInicio.Create(F);
    D.Parent := F;
    D.Align := alClient;
    F.Show;
    Application.ProcessMessages;
    for I := 0 to 3 do
    begin
      D.SelecionarImpressora(I);
      N := 0;
      for J := 0 to D.ComponentCount - 1 do
        if (D.Components[J] is TCartaoInicio) then
        begin
          C := TCartaoInicio(D.Components[J]);
          if not C.Impressora then begin
            if C.Tag=1005 then Check(I=3,'Certificado exclusivo A4');
            Inc(N);
          end;
        end;
      Check(N >= 15, 'Catálogo completo da impressora ' + IntToStr(I));
    end;
    D.SelecionarImpressora(0);
    Capturar(F, 'inicio');
    F.Width := 760;
    Capturar(F, 'inicio-compacto');
    for J := 0 to D.ComponentCount - 1 do
      if D.Components[J] is TEdit then
      begin
        E := TEdit(D.Components[J]);
        E.Text := 'qR CoDe';
      end;
    N := 0;
    for J := 0 to D.ComponentCount - 1 do
      if D.Components[J] is TCartaoInicio then
      begin
        C := TCartaoInicio(D.Components[J]);
        if not C.Impressora and C.Visible then
        begin
          Check((C.Tag=1000) or (C.Tag=1007), 'Busca encontra somente QR e Pix');
          Inc(N);
        end;
      end;
    Check(N = 2, 'Busca sem diferenciar maiúsculas e minúsculas');
  finally F.Free; end;
end;

procedure TestarCertificados;
var Conn: TZConnection; Lista: specialize TArray<TCertLoteItem>;
    I,J: Integer; Verso: Boolean;
begin
  Conn:=TZConnection.Create(nil);
  try
    Conn.Protocol:='sqlite';
    Conn.Database:=':memory:';
    {$ifdef windows}
    Conn.LibraryLocation:=ExpandFileName(ExtractFilePath(ParamStr(0))+'../src/sqlite3.dll');
    {$endif}
    Conn.Connect;
    Conn.ExecuteDirect('CREATE TABLE certificados_lote(id INTEGER, certificado_id INTEGER, marcado INTEGER, nome TEXT, documento TEXT, curso TEXT, carga_horaria TEXT, data_conclusao TEXT, hash_sha256 TEXT, url_validacao TEXT, dtcad TEXT)');
    Conn.ExecuteDirect('INSERT INTO certificados_lote(id,certificado_id,marcado,nome) VALUES(2,1,0,''B''),(1,1,1,''A''),(3,2,1,''C'')');
    Lista:=LerLoteCertificado(Conn,1);
    Check((Length(Lista)=2) and (Lista[0].Nome='A') and Lista[0].Marcado and not Lista[1].Marcado,'Lote SQLite por modelo e ordem');
    for I:=0 to 3 do
    begin
      MapearPaginaA4(0,2,I,J,Verso);
      Check((J=I div 2) and (Verso=Odd(I)),'Ordem intercalada');
      MapearPaginaA4(1,2,I,J,Verso);
      Check((J=I mod 2) and (Verso=(I>=2)),'Ordem separada');
    end;
    MapearPaginaA4(2,2,1,J,Verso);
    Check((J=1) and not Verso,'Somente frente A4');
    MapearPaginaA4(3,2,1,J,Verso);
    Check((J=1) and Verso,'Somente verso A4');
  finally Conn.Free end;
end;

procedure TestarProvedores;
var P,M: TStringList; I: Integer;
begin
  P:=TStringList.Create;
  M:=TStringList.Create;
  try
    {$ifdef windows}
    Check(SalvarRetornoIA('{"data":[{"b64_json":"iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII="}]}',
      Saida+'ia-resposta.png'),'Decodifica imagem da resposta IA');
    Check(not SalvarRetornoIA('{"data":[]}',Saida+'ia-invalida.png'),'Recusa resposta vazia');
    {$endif}
    ProvedoresImagem(P);
    Check((P.Count>=10) and (P.IndexOf('LocalAI')>=0) and (P.IndexOf('vLLM-Omni')>=0),'Catálogo de imagem');
    for I:=0 to P.Count-1 do
    begin
      ModelosImagem(P[I],M);
      Check(ProvedorValido(P[I]) and (M.Count>0),'Modelos de '+P[I]);
    end;
    Check(not ProvedorValido('inexistente'),'Bloqueia provedor desconhecido');
  finally M.Free; P.Free end;
end;

procedure TestarPagamento;
const K = '123e4567-e12b-12d1-a456-426655440000';
var F: TfrmPIX; Gerar, Imprimir: TButton; Codigo, Valor: TEdit; Livre: TCheckBox;
    P: TImage; S: string; I: Integer;
begin
  F := TfrmPIX.Create(nil);
  try
    F.CarregarPerfil(Saida + 'pix-teste.ini');
    F.Show;
    Gerar := TButton(F.FindComponent('GerarPix'));
    Imprimir := TButton(F.FindComponent('ImprimirPix'));
    Codigo := TEdit(F.FindComponent('CodigoPix'));
    Valor := TEdit(F.FindComponent('ValorPixBR'));
    Livre := TCheckBox(F.FindComponent('ValorLivre'));
    P := TImage(F.FindComponent('PreviaPix'));
    for I := 0 to 2 do begin
      F.SelecionarPapel(I);
      Check(TComboBox(F.FindComponent('PapelPix')).ItemIndex=I,'Papel Pix '+IntToStr(I));
    end;
    TEdit(F.FindComponent('ChavePix')).Text := K;
    TEdit(F.FindComponent('RecebedorPix')).Text := 'Fulano de Tal';
    TEdit(F.FindComponent('CidadePix')).Text := 'BRASILIA';
    Gerar.Click;
    Check(not Imprimir.Enabled, 'Exige valor no modo fixo');
    Valor.Text := '26,90';
    Gerar.Click;
    S := Codigo.Text;
    Check(Imprimir.Enabled and (Pos('540526.905802BR',S)>0), 'Pix fixo');
    SalvarImagem(P.Picture.Bitmap,'pix-fixo');
    Livre.Checked := True;
    Check(not Imprimir.Enabled and (Codigo.Text=''), 'Descarta Pix anterior');
    Gerar.Click;
    Check(Imprimir.Enabled and (Pos('63041D3D',Codigo.Text)>0), 'Pix livre do manual BCB');
    SalvarImagem(P.Picture.Bitmap,'pix-livre');
    Codigo.Text := S+'1'; Gerar.Click;
    Check(not Imprimir.Enabled, 'Bloqueia CRC incorreto');
    Codigo.Text := S; Gerar.Click;
    Check(Imprimir.Enabled and not Livre.Checked and (Valor.Text='26,90'), 'Importa Pix');
  finally F.Free end;
end;

procedure TestarWifi;
var F: TfrmQRMidia; C: TComboBox; Rede, Senha: TEdit; Tel, Detalhe, Link: TEdit; Contato: TCheckBox;
  P: TImage; Btn: TButton; I: Integer;
begin
  F := TfrmQRMidia.CreateParaImpressora(nil, 0);
  try
    F.Show;
    C := TComboBox(F.FindComponent('FinalidadeQR'));
    Check(F.FindComponent('BancoQR') = nil, 'Editor sem listagem');
    Rede := TEdit(F.FindComponent('RedeWifi'));
    Senha := TEdit(F.FindComponent('SenhaWifi'));
    P := TImage(F.FindComponent('PreviaEtiqueta'));
    Btn := nil;
    for I := 0 to F.ComponentCount-1 do
      if (F.Components[I] is TButton) and (TButton(F.Components[I]).Caption = 'Salvar imagem PNG') then
        Btn := TButton(F.Components[I]);
    C.ItemIndex := 4;
    C.OnChange(C);
    Check(Rede.Visible and Senha.Visible, 'Wi-Fi sem banco');
    Rede.Text := 'MinhaRede';
    Check(not Btn.Enabled and (Senha.PasswordChar <> #0), 'Senha obrigatória e mascarada');
    Senha.Text := '12345678';
    Check(Btn.Enabled, 'Wi-Fi pronto');
    SalvarImagem(P.Picture.Bitmap, 'wifi-padrao');
    Rede.Text := 'Loja;A:B';
    Senha.Text := 'a,b\c"d ';
    SalvarImagem(P.Picture.Bitmap, 'wifi-especial');
    C.ItemIndex := 0;
    C.OnChange(C);
    Tel := TEdit(F.FindComponent('TelefoneWhatsApp'));
    Detalhe := TEdit(F.FindComponent('DetalheWhatsApp'));
    Contato := TCheckBox(F.FindComponent('SalvarContato'));
    Link := TEdit(F.FindComponent('LinkConteudo'));
    C.ItemIndex := 5; C.OnChange(C);
    Tel.Text := '123';
    Check(not Btn.Enabled, 'Telefone incompleto');
    Tel.Text := '(16) 99999-0000';
    Detalhe.Text := 'Olá & oi';
    Check(Btn.Enabled, 'WhatsApp válido');
    SalvarImagem(P.Picture.Bitmap, 'whats');
    Contato.Checked := True;
    Detalhe.Text := 'Loja ABC';
    Check(Btn.Enabled, 'vCard válido');
    SalvarImagem(P.Picture.Bitmap, 'contato');
    C.ItemIndex := 6; C.OnChange(C);
    Link.Text := 'javascript:teste';
    Check(not Btn.Enabled, 'Bloqueia URL inválida');
    Link.Text := 'https://example.com/avaliar?id=123';
    Check(Btn.Enabled, 'Link de avaliação');
    SalvarImagem(P.Picture.Bitmap, 'avaliacao');
    Check((Senha.Text = '') and not Senha.Visible, 'Limpeza ao sair do Wi-Fi');
  finally F.Free end;
end;

procedure TestarQR;
var F: TfrmQRMidia; E: TEdit; P: TImage; I, J, K: Integer; C: TComboBox; B: TButton;
  Texto: TMemo;
begin
  for I := 0 to 3 do
  begin
    F := TfrmQRMidia.CreateParaImpressora(nil, I);
    try
      F.Show;
      Application.ProcessMessages;
      E := TEdit(F.FindComponent('LinkConteudo'));
      P := TImage(F.FindComponent('PreviaEtiqueta'));
      Check(E.Text = '', 'Link começa vazio ' + IntToStr(I));
      Check(TMemo(F.FindComponent('TextoApoio')).Text = '', 'Texto opcional começa vazio ' + IntToStr(I));
      E.Text := 'https://example.com/manual?produto=123';
      Check(not P.Picture.Bitmap.Empty, 'Prévia QR para impressora ' + IntToStr(I));
      for J := 0 to F.ComponentCount - 1 do
        if F.Components[J] is TButton then
        begin
          B := TButton(F.Components[J]);
          if B.Caption = 'Salvar imagem PNG' then Check(B.Enabled, 'QR válido habilita exportação ' + IntToStr(I));
        end;
      SalvarImagem(P.Picture.Bitmap, 'qr-' + IntToStr(I));
      for J := 0 to F.ComponentCount - 1 do
        if F.Components[J] is TComboBox then
        begin
          C := TComboBox(F.Components[J]);
          if C.Items.IndexOf('Saúde · clínica') >= 0 then
            for K := 1 to 4 do
            begin
              C.ItemIndex := K;
              C.OnChange(C);
              SalvarImagem(P.Picture.Bitmap, 'qr-' + IntToStr(I) + '-fundo-' + IntToStr(K));
            end;
        end;
      { Imagem de fundo (cobre a etiqueta inteira; QR sobre retângulo branco). }
      C := TComboBox(F.FindComponent('ImagemFundo'));
      Check(Assigned(C) and (C.Items.Count = 16), 'Lista de imagens de fundo ' + IntToStr(I));
      Check(TComboBox(F.FindComponent('ImagemTopo')).Items[0] = 'Nenhuma', 'Imagem de topo aceita Nenhuma ' + IntToStr(I));
      for K := 1 to 14 do
      begin
        C.ItemIndex := K;
        C.OnChange(C);
        Check(C.ItemIndex = K, 'Imagem de fundo ' + IntToStr(K) + ' encontrada ' + IntToStr(I));
        SalvarImagem(P.Picture.Bitmap, 'qr-' + IntToStr(I) + '-bg-' + IntToStr(K));
      end;
      C.ItemIndex := 0;
      C.OnChange(C);
      if I = 0 then
      begin
        C := TComboBox(F.FindComponent('ImagemTopo'));
        C.ItemIndex := 1;
        C.OnChange(C);
        C := TComboBox(F.FindComponent('ImagemFundo'));
        C.ItemIndex := 1;
        C.OnChange(C);
        SalvarImagem(P.Picture.Bitmap, 'qr-0-topo-e-fundo');
        Capturar(F, 'editor-qr-fundo');
        C.ItemIndex := 4;
        C.OnChange(C);
        SalvarImagem(P.Picture.Bitmap, 'qr-0-teatro');
        C.ItemIndex := 0;
        C.OnChange(C);
        C := TComboBox(F.FindComponent('ImagemTopo'));
        C.ItemIndex := 0;
        C.OnChange(C);
      end;
      if I = 0 then
      begin
        for J := 0 to F.ComponentCount - 1 do
          if F.Components[J] is TComboBox then
          begin
            C := TComboBox(F.Components[J]);
            if C.Items.IndexOf('Saúde · clínica') >= 0 then
            begin
              C.ItemIndex := 1;
              C.OnChange(C);
            end;
          end;
        Capturar(F, 'editor-qr');
      end;
      F.CarregarImagemArquivo(ExpandFileName(ExtractFilePath(ParamStr(0)) + '../background/qrcode/saude-clinica.png'));
      SalvarImagem(P.Picture.Bitmap, 'qr-' + IntToStr(I) + '-imagem');
      if I = 3 then
        for J := 0 to F.ComponentCount - 1 do
          if F.Components[J] is TComboBox then
          begin
            C := TComboBox(F.Components[J]);
            if C.Items.IndexOf('Cartaz A4') >= 0 then
            begin
              C.ItemIndex := 1;
              C.OnChange(C);
              SalvarImagem(P.Picture.Bitmap, 'qr-cartaz-a4');
            end;
          end;
      Texto := TMemo(F.FindComponent('TextoApoio'));
      Texto.Text := StringOfChar('W', 600);
      for J := 0 to F.ComponentCount - 1 do
        if F.Components[J] is TButton then
        begin
          B := TButton(F.Components[J]);
          if B.Caption = 'Salvar imagem PNG' then Check(not B.Enabled, 'Texto excedente bloqueia exportação ' + IntToStr(I));
        end;
      Texto.Clear;
      E.Text := 'arquivo-local.pdf';
      for J := 0 to F.ComponentCount - 1 do
        if F.Components[J] is TButton then
        begin
          B := TButton(F.Components[J]);
          if B.Caption = 'Salvar imagem PNG' then Check(B.Enabled, 'QR aceita texto livre ' + IntToStr(I));
        end;
      E.Text := '   ';
      for J := 0 to F.ComponentCount - 1 do
        if F.Components[J] is TButton then
        begin
          B := TButton(F.Components[J]);
          if B.Caption = 'Salvar imagem PNG' then Check(not B.Enabled, 'QR vazio bloqueia exportação ' + IntToStr(I));
        end;
    finally F.Free; end;
  end;
end;

procedure TestarJanelaEnvios;
var F: TfrmMercadoLivre;
begin
  F := TfrmMercadoLivre.CreateParaImpressora(nil, 0);
  try Capturar(F, 'mercado-livre'); finally F.Free; end;
  Check(True, 'Janela de importação Mercado Livre criada');
end;

procedure TestarSobre;
var
  S, SEn: TfrmSobre;
  I: Integer;
  TextoTudo, TextoEn: string;
begin
  DefinirIdioma('pt');
  S := TfrmSobre.CreateSobre(nil, '0131');
  try
    Capturar(S, 'sobre');
    TextoTudo := S.Caption;
    for I := 0 to S.ComponentCount - 1 do
      if S.Components[I] is TLabel then
        TextoTudo := TextoTudo + LineEnding + TLabel(S.Components[I]).Caption;
    Check(Pos('Sobre nós', S.Caption) > 0, 'Sobre nós exibe título em português');
    Check(Pos('v0131', TextoTudo) > 0, 'Sobre nós exibe versão 0131');
    Check(Pos('Marcelo Maurin Martins', TextoTudo) > 0, 'Sobre nós exibe nome do autor');
    Check(Pos('marcelomaurinmartins@gmail.com', TextoTudo) > 0, 'Sobre nós exibe e-mail');
    Check(Pos('16981434112', TextoTudo) > 0, 'Sobre nós exibe WhatsApp');
    Check(Pos('Todos os direitos reservados a Marcelo Maurin Martins', TextoTudo) > 0,
      'Sobre nós exibe direitos reservados');
  finally
    S.Free;
  end;

  DefinirIdioma('en');
  try
    SEn := TfrmSobre.CreateSobre(nil, '0131');
    try
      TextoEn := SEn.Caption;
      for I := 0 to SEn.ComponentCount - 1 do
        if SEn.Components[I] is TLabel then
          TextoEn := TextoEn + LineEnding + TLabel(SEn.Components[I]).Caption;
      Check(Pos('About Us', SEn.Caption) > 0, 'Sobre nós traduz título para inglês');
      Check(Pos('Marcelo Maurin Martins', TextoEn) > 0, 'Sobre nós mantém nome do autor em inglês');
      Check(Pos('All rights reserved to Marcelo Maurin Martins', TextoEn) > 0,
        'Sobre nós traduz direitos reservados para inglês');
    finally
      SEn.Free;
    end;
  finally
    DefinirIdioma('pt');
  end;
end;

procedure TestarImportacao;
const ZPL: RawByteString = '^XA^FO30,30^FDTESTE^FS^XZ';
var A: TArquivoEnvio; Z: TZipper; S, D: TMemoryStream; L: TStringList;
  Caminho: string; Falhou: Boolean; Bytes: RawByteString;
begin
  A := TArquivoEnvio.Create;
  S := TMemoryStream.Create;
  D := TMemoryStream.Create;
  L := TStringList.Create;
  Z := TZipper.Create;
  try
    S.WriteBuffer(ZPL[1], Length(ZPL));
    S.Position := 0;
    Caminho := Saida + 'etiquetas.zip';
    Z.FileName := Caminho;
    Z.Entries.AddFileEntry(S, '../nao-extrair/etiqueta.txt');
    Z.ZipAllFiles;
    TArquivoEnvio.ListarZIP(Caminho, L);
    Check(L.Count = 1, 'ZIP lista etiqueta TXT');
    A.Carregar(Caminho, L[0], D);
    Check(TArquivoEnvio.Formato(D) = 'ZPL', 'TXT reconhecido por conteúdo ZPL');
    SetLength(Bytes, D.Size);
    D.ReadBuffer(Bytes[1], Length(Bytes));
    Check(Bytes = ZPL, 'Importação preserva todos os bytes originais');
    Check(not DirectoryExists(Saida + 'nao-extrair'), 'ZIP processado em memória sem criar caminhos do arquivo');
    D.Clear;
    Bytes := 'arquivo de texto sem comandos';
    D.WriteBuffer(Bytes[1], Length(Bytes));
    Falhou := False;
    try TArquivoEnvio.Formato(D); except on E: Exception do Falhou := True; end;
    Check(Falhou, 'TXT inválido rejeitado');
    D.Clear;
    Bytes := '%PDF-1.4 teste';
    D.WriteBuffer(Bytes[1], Length(Bytes));
    Check(TArquivoEnvio.Formato(D) = 'PDF', 'PDF identificado por assinatura');
    D.Size := LimiteEtiqueta + 1;
    Falhou := False;
    try TArquivoEnvio.Formato(D); except on E: Exception do Falhou := True; end;
    Check(Falhou, 'Arquivo acima do limite rejeitado');
  finally
    Z.Free; L.Free; D.Free; S.Free; A.Free;
  end;
end;

{ Banco de teste (cópia do modelo): migração da coluna imagem_fundo,
  gravação/recarga do fundo e capturas das telas de cadastro e do assistente. }
procedure TestarBancoETelas;
var
  Conn: TZConnection;
  Spec: TTabelaFinalidade;
  Linhas: TListaLinhasTabela;
  Valores: array of string;
  G: TfrmGerenciadorTabelas;
  Crud: TfrmCrudFinalidade;
  Wiz: TfrmWizardImpressao;
  Setorial: TfrmEtiquetasSetoriais;
  Opcoes: TOpcoesPapelWizard;
  Banco: string;
  I: Integer;
  Achou: Boolean;
begin
  Banco := Saida + 'teste.db';
  DeleteFile(Banco);
  with TMemoryStream.Create do
  try
    LoadFromFile(ExpandFileName(ExtractFilePath(ParamStr(0)) + '../db/etiqueta.db'));
    SaveToFile(Banco);
  finally Free; end;
  Conn := TZConnection.Create(nil);
  try
    Conn.Protocol := 'sqlite';
    Conn.Database := Banco;
    Conn.LibraryLocation := ExpandFileName(ExtractFilePath(ParamStr(0)) + '../src/sqlite3.dll');
    Conn.Connect;
    GConexaoFinalidade := Conn;
    CriarTodasTabelasFinalidade(Conn);
    Check(ObterTabelaFinalidade('qr_midia', Spec), 'Tabela qr_midia registrada');
    Check(Spec.Campos[High(Spec.Campos)].Coluna = 'imagem_fundo', 'Coluna imagem_fundo no fim da lista');
    SetLength(Valores, 11);
    Valores[0] := '0';
    Valores[1] := 'https://example.com/manual?produto=123';
    Valores[2] := 'Manual de instruções';
    Valores[3] := 'Leia antes de usar o equipamento.';
    Valores[4] := 'Aponte a câmera e acesse o manual';
    Valores[5] := '1';
    Valores[6] := '0';
    Valores[7] := '90';
    Valores[8] := '120';
    Valores[9] := '';
    Valores[10] := 'teatro';
    InserirRegistroTabela(Conn, Spec, Valores);
    Valores[2] := 'Assista ao vídeo';
    Valores[5] := '3';
    Valores[10] := 'logistica';
    InserirRegistroTabela(Conn, Spec, Valores);
    Linhas := CarregarRegistrosTabela(Conn, Spec);
    Achou := False;
    for I := 0 to High(Linhas) do
      if (Length(Linhas[I].Valores) > 10) and (Linhas[I].Valores[10] = 'teatro') then Achou := True;
    Check(Achou, 'Imagem de fundo gravada e relida do banco');

    G := TfrmGerenciadorTabelas.CreateGerenciador(nil, 'qr_midia');
    try Capturar(G, 'cadastros'); finally G.Free; end;
    Crud := TfrmCrudFinalidade.CreateComFinalidade(nil, 'qr_midia', False);
    try Capturar(Crud, 'gerenciar-registros'); finally Crud.Free; end;
    SetLength(Opcoes, 1);
    Opcoes[0].Codigo := 'qr_midia';
    Opcoes[0].Descricao := 'QR Code (90 x 120 mm)';
    Opcoes[0].ChaveFinalidade := 'qr_midia';
    Wiz := TfrmWizardImpressao.CreateWizard(nil, 'qr_midia', Opcoes, 0, Valores, 1);
    try Capturar(Wiz, 'assistente-registros-passo1'); finally Wiz.Free; end;
    Setorial := TfrmEtiquetasSetoriais.CreateSetorial(nil, miZebraRolo, msLabTuboColeta);
    try Capturar(Setorial, 'assistente-passo1'); finally Setorial.Free; end;
    Check(True, 'Telas de cadastro e assistente capturadas');
  finally
    GConexaoFinalidade := nil;
    Conn.Free;
  end;
end;

begin
  Application.Initialize;
  Saida := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'output' + PathDelim;
  ForceDirectories(Saida);
  Log := TStringList.Create;
  try
    try
      if ParamStr(1) = '--teste-ia-local' then
      begin
        Check(GerarArquivoIA('LocalAI','stablediffusion',
          'http://127.0.0.1:'+IntToStr(StrToInt(ParamStr(2)))+'/v1/images/generations',
          '','standard','teste local',Saida+'ia-local.png',512,512),'Imagem de teste');
        Exit;
      end;
      TestarImportacao;
      TestarInicio;
      TestarSobre;
      TestarCertificados;
      TestarProvedores;
      TestarPagamento;
      TestarWifi;
      TestarQR;
      TestarJanelaEnvios;
      TestarBancoETelas;
      Log.Add('PASSOU');
    except
      on E: Exception do
      begin
        Log.Add('FALHOU: ' + E.Message);
        Log.SaveToFile(Saida + 'verificacao.txt');
        Halt(1);
      end;
    end;
    Log.SaveToFile(Saida + 'verificacao.txt');
  finally Log.Free; end;
end.
