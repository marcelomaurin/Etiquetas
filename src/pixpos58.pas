unit pixpos58;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses {$ifdef windows}Windows,{$endif} Types, Classes, SysUtils, Graphics, Forms, Controls, StdCtrls, ExtCtrls, tabelafinalidade;
procedure AbrirPix58(AOwner:TComponent);
function ImagemPix58(const Produto,Preco,Chave,Nome,Cidade,Tx:string; out Payload:string):Graphics.TBitmap;
function DesenharPix(const Produto,V,Nome,Payload:string):Graphics.TBitmap;
procedure ImprimirPixDriver(B:Graphics.TBitmap; LarguraMM:Integer);
function Raster58(B:Graphics.TBitmap):RawByteString;
{$ifdef windows}
procedure EnviarUSB58(const Dados:RawByteString);
{$endif}
implementation
uses Dialogs, Printers, PrintersDlgs, Clipbrd,
  qrdesenho, pixbrcode;

function ImagemPix58(const Produto,Preco,Chave,Nome,Cidade,Tx:string; out Payload:string):Graphics.TBitmap;
var V:string;
begin
  if Trim(Produto)='' then raise Exception.Create('Informe o produto.');
  V:=ValorPix(Preco);
  Payload:=PixProdutoBR(Chave,Nome,Cidade,V,Tx);
  Result:=DesenharPix(Produto,V,Nome,Payload);
end;

function DesenharPix(const Produto,V,Nome,Payload:string):Graphics.TBitmap;
var Q:TQRCodeImpressao;
  procedure Linha(const S:string; Y,Tam:integer);
  begin
    with Result.Canvas do begin
      Brush.Color:=clWhite; Font.Color:=clBlack; Font.Height:=-Tam;
      while (TextWidth(S)>368) and (Font.Height < -15) do Font.Height:=Font.Height+1;
      if TextWidth(S)>368 then raise Exception.Create('Abrevie o nome do produto para a bobina.');
      TextOut((384-TextWidth(S)) div 2,Y,S);
    end;
  end;
begin
  Result:=Graphics.TBitmap.Create;
  try
    Result.SetSize(384,500);
    Result.Canvas.Brush.Color:=clWhite;
    Result.Canvas.FillRect(Types.Rect(0,0,384,500));
    Result.Canvas.Font.Color:=clBlack;
    Result.Canvas.Font.Name:='Arial';
    Result.Canvas.Font.Style:=[fsBold];
    Linha(Trim(Produto),6,26);
    if V='' then Linha('PIX - VALOR LIVRE',39,32)
    else Linha('PIX   R$ '+StringReplace(V,'.',',',[]),39,36);
    Q:=TQRCodeImpressao.Create(nil);
    try
      Q.Text:=Payload;
      Q.DesenharLegivel(Result.Canvas,Types.Rect(0,80,384,464));
    finally Q.Free end;
    Linha(Trim(Nome),466,21);
  except Result.Free; raise end;
end;

function Raster58(B:Graphics.TBitmap):RawByteString;
var X,Y,P:integer; C:Graphics.TColor;
begin
  if (B.Width<>384) or (B.Height<>500) then raise Exception.Create('Raster inválido.');
  Result:=#27'@'#29'v0'#0#48#0#244#1+StringOfChar(#0,48*500)+#10#10#10#10;
  for Y:=0 to 499 do for X:=0 to 383 do begin
    C:=Graphics.ColorToRGB(B.Canvas.Pixels[X,Y]);
    if ((C and 255)+((C shr 8) and 255)+((C shr 16) and 255))<384 then begin
      P:=11+48*Y+X div 8;
      Result[P]:=Chr(Ord(Result[P]) or ($80 shr (X mod 8)));
    end;
  end;
end;

{$ifdef windows}
function InterfacesUSB(constref G:TGUID; ID,Lista:PWideChar; N,Flags:DWORD):DWORD;
  stdcall; external 'cfgmgr32.dll' name 'CM_Get_Device_Interface_ListW';
procedure EnviarUSB58(const Dados:RawByteString);
const G:TGUID='{28D78FAD-5A12-11D1-AE5B-0000F803A8C2}';
var Lista:array[0..8191] of WideChar; Caminho:UnicodeString; H:THandle; N:DWORD;
begin
  FillChar(Lista,SizeOf(Lista),0);
  if InterfacesUSB(G,nil,@Lista[0],Length(Lista),0)<>0 then
    raise Exception.Create('Falha ao consultar as impressoras USB.');
  Caminho:=PWideChar(@Lista[0]);
  if (Caminho='') or (Lista[Length(Caminho)+1]<>#0) or
    (Pos('vid_0416&pid_5011',LowerCase(Caminho))=0) then
    raise Exception.Create('Conecte somente a POS-58 USB 0416:5011 ou use o driver.');
  H:=CreateFileW(PWideChar(Caminho),GENERIC_WRITE,FILE_SHARE_READ or FILE_SHARE_WRITE,
    nil,OPEN_EXISTING,FILE_ATTRIBUTE_NORMAL,0);
  if H=INVALID_HANDLE_VALUE then RaiseLastOSError;
  try
    if not Windows.WriteFile(H,Dados[1],Length(Dados),N,nil) then RaiseLastOSError;
    if N<>Length(Dados) then raise Exception.Create('Envio parcial. Confira o papel antes de repetir.');
  finally CloseHandle(H) end;
end;
{$endif}

type
  TPagamento58=class(TForm) private
    Lista:TComboBox;
    Produtos:TListaLinhasTabela;
    Produto,Preco,Chave,Nome,Cidade,Tx:TEdit;
    Imagem:TImage;
    Saida:TComboBox;
    Payload:string;
    Copiar,Imprimir:TButton;
    procedure Montar;
    procedure Selecionar(Sender:TObject);
    procedure Invalidar(Sender:TObject);
    procedure Gerar(Sender:TObject);
    procedure Executar(Sender:TObject);
  end;

procedure TPagamento58.Montar;
var S:TTabelaFinalidade; I:integer;
  procedure Rotulo(const Texto:string; Y:integer);
  var L:TLabel;
  begin L:=TLabel.Create(Self); L.Parent:=Self; L.Left:=16; L.Top:=Y; L.Caption:=Texto end;
  function Entrada(const Texto:string; Y:integer):TEdit;
  begin
    Rotulo(Texto,Y);
    Result:=TEdit.Create(Self); Result.Parent:=Self; Result.SetBounds(16,Y+19,340,27);
    Result.OnChange:=@Invalidar;
  end;
  function Botao(const Texto:string; X,W:integer; Acao:TNotifyEvent):TButton;
  begin
    Result:=TButton.Create(Self); Result.Parent:=Self; Result.Caption:=Texto;
    Result.SetBounds(X,522,W,36); Result.OnClick:=Acao;
  end;
begin
  Caption:='Pix com preço do produto | POS-58';
  Position:=poScreenCenter; BorderStyle:=bsDialog; ClientWidth:=774; ClientHeight:=577;
  Rotulo('Produtos do cadastro Preço Rápido',12);
  Lista:=TComboBox.Create(Self); Lista.Parent:=Self; Lista.Style:=csDropDownList;
  Lista.SetBounds(16,32,340,28); Lista.Items.Add('Informar produto e preço');
  if Assigned(GConexaoFinalidade) and GConexaoFinalidade.Connected and
    ObterTabelaFinalidade('setorial_18',S) then begin
    Produtos:=CarregarRegistrosTabela(GConexaoFinalidade,S);
    for I:=0 to High(Produtos) do
      Lista.Items.Add(Produtos[I].Valores[0]+' | '+Produtos[I].Valores[1]+' | '+Produtos[I].Valores[2]);
  end;
  Lista.ItemIndex:=0; Lista.OnChange:=@Selecionar;
  Produto:=Entrada('Produto',68);
  Preco:=Entrada('Preço de venda (R$) • obrigatório',120);
  Chave:=Entrada('Chave Pix cadastrada no banco',172);
  Nome:=Entrada('Recebedor sem acentos (até 25 caracteres)',224);
  Cidade:=Entrada('Cidade sem acentos (até 15 caracteres)',276);
  Tx:=Entrada('Identificador opcional (até 25 letras ou números)',328);
  Rotulo('Impressora térmica de 58 mm',384);
  Saida:=TComboBox.Create(Self); Saida.Parent:=Self; Saida.Style:=csDropDownList;
  Saida.SetBounds(16,405,340,28); Saida.Items.Add('Selecionar pelo driver');
  {$ifdef windows}Saida.Items.Add('POS-58 USB direta (0416:5011)');{$endif}
  Saida.ItemIndex:=0;
  Rotulo('Confira o destinatário no aplicativo do banco.',450);
  Rotulo('A etiqueta não confirma o recebimento.',473);
  Imagem:=TImage.Create(Self); Imagem.Parent:=Self; Imagem.SetBounds(374,12,384,500);
  Botao('Gerar QR Code',16,165,@Gerar);
  Copiar:=Botao('Copiar Pix',190,166,@Executar);
  Imprimir:=Botao('Imprimir etiqueta de pagamento',374,384,@Executar);
  Invalidar(nil);
end;

procedure TPagamento58.Selecionar(Sender:TObject);
var I:integer;
begin
  I:=Lista.ItemIndex-1;
  Produto.ReadOnly:=I>=0; Preco.ReadOnly:=I>=0;
  if I<0 then begin Produto.Clear; Preco.Clear end
  else begin Produto.Text:=Produtos[I].Valores[0]; Preco.Text:=Produtos[I].Valores[2] end;
  Tx.Clear; Invalidar(nil);
end;

procedure TPagamento58.Invalidar(Sender:TObject);
begin
  Payload:=''; Imagem.Picture.Clear; Imprimir.Enabled:=False; Copiar.Enabled:=False;
end;

procedure TPagamento58.Gerar(Sender:TObject);
var B:Graphics.TBitmap;
begin
  Invalidar(nil);
  B:=ImagemPix58(Produto.Text,Preco.Text,Chave.Text,Nome.Text,Cidade.Text,Tx.Text,Payload);
  try Imagem.Picture.Assign(B) finally B.Free end;
  Imprimir.Enabled:=True; Copiar.Enabled:=True;
end;

procedure TPagamento58.Executar(Sender:TObject);
begin
  if Payload='' then Exit;
  if Sender=Copiar then begin Clipboard.AsText:=Payload; Exit end;
  if MessageDlg('Imprimir Pix de R$ '+StringReplace(ValorPix(Preco.Text),'.',',',[])+
    ' para '+Nome.Text+'?'+LineEnding+'Confira a chave '+Chave.Text,mtConfirmation,[mbYes,mbNo],0)<>mrYes then Exit;
  {$ifdef windows}
  if Saida.ItemIndex=1 then begin EnviarUSB58(Raster58(Imagem.Picture.Bitmap)); Exit end;
  {$endif}
  ImprimirPixDriver(Imagem.Picture.Bitmap,48);
end;

procedure ImprimirPixDriver(B:Graphics.TBitmap; LarguraMM:Integer);
var D:TPrintDialog; W,H,X:integer;
begin
  D:=TPrintDialog.Create(nil);
  try if not D.Execute then Exit finally D.Free end;
  Printer.Title:='Pagamento Pix';
  Printer.BeginDoc;
  try
    W:=Round(LarguraMM*Printer.XDPI/25.4);
    if W>Printer.PageWidth then W:=Printer.PageWidth;
    H:=Round(W*500/384*Printer.YDPI/Printer.XDPI);
    if (H>Printer.PageHeight) and (LarguraMM>48) then
    begin
      W:=Trunc(Printer.PageHeight*384/500*Printer.XDPI/Printer.YDPI);
      H:=Round(W*500/384*Printer.YDPI/Printer.XDPI);
    end;
    if (W<320) or (H>Printer.PageHeight) then
      raise Exception.Create('Escolha uma etiqueta ou bobina maior nas preferências da impressora.');
    X:=(Printer.PageWidth-W) div 2;
    Printer.Canvas.StretchDraw(Types.Rect(X,0,X+W,H),B);
  except Printer.Abort; raise end;
  Printer.EndDoc;
end;

procedure AbrirPix58(AOwner:TComponent);
var F:TPagamento58;
begin
  F:=TPagamento58.CreateNew(AOwner);
  try F.Montar; F.ShowModal finally F.Free end;
end;
end.
