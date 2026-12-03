unit sobre;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, StdCtrls, ExtCtrls,
  LCLIntf, LCLType, Clipbrd, uIdioma;

type

  { TfrmSobre }

  TfrmSobre = class(TForm)
  private
    FVersao: string;
    FPnlHeader: TPanel;
    FImgIcone: TImage;
    FPbIcone: TPaintBox;
    FLblApp: TLabel;
    FLblVersao: TLabel;
    FLblSubtitulo: TLabel;
    FPnlCard: TPanel;
    FCardBorda: TShape;
    FLblSecao: TLabel;
    FLblAutorTit: TLabel;
    FLblAutorVal: TLabel;
    FLblEmailTit: TLabel;
    FLblEmailVal: TLabel;
    FLblWhatsTit: TLabel;
    FLblWhatsVal: TLabel;
    FLblDireitos: TLabel;
    FLblFeedback: TLabel;
    FPnlFooter: TPanel;
    FBtnCopiar: TButton;
    FBtnFechar: TButton;
    procedure ConstruirInterface;
    procedure PintarIconeFallback(Sender: TObject);
    procedure EmailClick(Sender: TObject);
    procedure WhatsAppClick(Sender: TObject);
    procedure LinkMouseEnter(Sender: TObject);
    procedure LinkMouseLeave(Sender: TObject);
    procedure CopiarClick(Sender: TObject);
    procedure FecharClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  public
    constructor CreateSobre(AOwner: TComponent; const AVersao: string = '');
  end;

implementation

const
  CorFundo = $FAF8F5;
  CorCabecalho = $F3EEE8;
  CorBorda = $E9E2DA;
  CorDestaque = $C66A26;
  CorTinta = $392B21;
  CorSuave = $796B60;

  AutorNome = 'Marcelo Maurin Martins';
  AutorEmail = 'marcelomaurinmartins@gmail.com';
  AutorWhatsApp = '16981434112';

{ TfrmSobre }

constructor TfrmSobre.CreateSobre(AOwner: TComponent; const AVersao: string);
begin
  inherited CreateNew(AOwner);
  FVersao := Trim(AVersao);

  Caption := 'Sobre nós';
  Width := 520;
  Height := 400;
  BorderStyle := bsDialog;
  if Assigned(AOwner) then
    Position := poOwnerFormCenter
  else
    Position := poScreenCenter;
  Color := CorFundo;
  Font.Name := 'Segoe UI';
  Font.Size := 10;
  KeyPreview := True;
  OnKeyDown := @FormKeyDown;

  ConstruirInterface;
  TraduzirFormulario(Self);
end;

procedure TfrmSobre.ConstruirInterface;
var
  LinhaHeader: TShape;
begin
  FPnlHeader := TPanel.Create(Self);
  FPnlHeader.Parent := Self;
  FPnlHeader.Align := alTop;
  FPnlHeader.Height := 96;
  FPnlHeader.BevelOuter := bvNone;
  FPnlHeader.Color := CorCabecalho;

  LinhaHeader := TShape.Create(Self);
  LinhaHeader.Parent := FPnlHeader;
  LinhaHeader.Align := alBottom;
  LinhaHeader.Height := 1;
  LinhaHeader.Pen.Color := CorBorda;
  LinhaHeader.Brush.Color := CorBorda;

  if Assigned(Application.Icon) and (not Application.Icon.Empty) then
  begin
    FImgIcone := TImage.Create(Self);
    FImgIcone.Parent := FPnlHeader;
    FImgIcone.SetBounds(20, 20, 56, 56);
    FImgIcone.Stretch := True;
    FImgIcone.Proportional := True;
    FImgIcone.Center := True;
    FImgIcone.Picture.Icon.Assign(Application.Icon);
  end
  else
  begin
    FPbIcone := TPaintBox.Create(Self);
    FPbIcone.Parent := FPnlHeader;
    FPbIcone.SetBounds(20, 20, 56, 56);
    FPbIcone.OnPaint := @PintarIconeFallback;
  end;

  FLblApp := TLabel.Create(Self);
  FLblApp.Parent := FPnlHeader;
  FLblApp.SetBounds(92, 18, 290, 28);
  FLblApp.AutoSize := False;
  FLblApp.Font.Size := 16;
  FLblApp.Font.Style := [fsBold];
  FLblApp.Font.Color := CorTinta;
  FLblApp.Caption := 'Etiquetas Maurinsoft';
  FLblApp.Tag := -999;

  FLblVersao := TLabel.Create(Self);
  FLblVersao.Parent := FPnlHeader;
  FLblVersao.SetBounds(390, 22, 110, 22);
  FLblVersao.AutoSize := False;
  FLblVersao.Alignment := taRightJustify;
  FLblVersao.Font.Size := 10;
  FLblVersao.Font.Style := [fsBold];
  FLblVersao.Font.Color := CorDestaque;
  if FVersao <> '' then
    FLblVersao.Caption := 'v' + FVersao
  else
    FLblVersao.Caption := '';
  FLblVersao.Tag := -999;

  FLblSubtitulo := TLabel.Create(Self);
  FLblSubtitulo.Parent := FPnlHeader;
  FLblSubtitulo.SetBounds(92, 50, 408, 36);
  FLblSubtitulo.AutoSize := False;
  FLblSubtitulo.WordWrap := True;
  FLblSubtitulo.Font.Size := 9;
  FLblSubtitulo.Font.Color := CorSuave;
  FLblSubtitulo.Caption := 'Sistema para gerenciamento e impressão de etiquetas';

  FPnlCard := TPanel.Create(Self);
  FPnlCard.Parent := Self;
  FPnlCard.SetBounds(20, 114, 480, 192);
  FPnlCard.BevelOuter := bvNone;
  FPnlCard.Color := CorFundo;

  FCardBorda := TShape.Create(Self);
  FCardBorda.Parent := FPnlCard;
  FCardBorda.Align := alClient;
  FCardBorda.Shape := stRoundRect;
  FCardBorda.Brush.Color := clWhite;
  FCardBorda.Pen.Color := CorBorda;

  FLblSecao := TLabel.Create(Self);
  FLblSecao.Parent := FPnlCard;
  FLblSecao.Transparent := True;
  FLblSecao.SetBounds(20, 16, 440, 22);
  FLblSecao.AutoSize := False;
  FLblSecao.Font.Size := 10;
  FLblSecao.Font.Style := [fsBold];
  FLblSecao.Font.Color := CorDestaque;
  FLblSecao.Caption := 'Desenvolvedor e Contato';

  FLblAutorTit := TLabel.Create(Self);
  FLblAutorTit.Parent := FPnlCard;
  FLblAutorTit.Transparent := True;
  FLblAutorTit.SetBounds(20, 48, 136, 22);
  FLblAutorTit.AutoSize := False;
  FLblAutorTit.Font.Style := [fsBold];
  FLblAutorTit.Font.Color := CorSuave;
  FLblAutorTit.Caption := 'Desenvolvido por:';

  FLblAutorVal := TLabel.Create(Self);
  FLblAutorVal.Parent := FPnlCard;
  FLblAutorVal.Transparent := True;
  FLblAutorVal.SetBounds(162, 48, 298, 22);
  FLblAutorVal.AutoSize := False;
  FLblAutorVal.Font.Style := [fsBold];
  FLblAutorVal.Font.Color := CorTinta;
  FLblAutorVal.Caption := AutorNome;
  FLblAutorVal.Tag := -999;

  FLblEmailTit := TLabel.Create(Self);
  FLblEmailTit.Parent := FPnlCard;
  FLblEmailTit.Transparent := True;
  FLblEmailTit.SetBounds(20, 78, 136, 22);
  FLblEmailTit.AutoSize := False;
  FLblEmailTit.Font.Style := [fsBold];
  FLblEmailTit.Font.Color := CorSuave;
  FLblEmailTit.Caption := 'E-mail:';

  FLblEmailVal := TLabel.Create(Self);
  FLblEmailVal.Parent := FPnlCard;
  FLblEmailVal.Transparent := True;
  FLblEmailVal.SetBounds(162, 78, 298, 22);
  FLblEmailVal.AutoSize := False;
  FLblEmailVal.Font.Color := CorDestaque;
  FLblEmailVal.Cursor := crHandPoint;
  FLblEmailVal.Caption := AutorEmail;
  FLblEmailVal.Tag := -999;
  FLblEmailVal.OnClick := @EmailClick;
  FLblEmailVal.OnMouseEnter := @LinkMouseEnter;
  FLblEmailVal.OnMouseLeave := @LinkMouseLeave;

  FLblWhatsTit := TLabel.Create(Self);
  FLblWhatsTit.Parent := FPnlCard;
  FLblWhatsTit.Transparent := True;
  FLblWhatsTit.SetBounds(20, 108, 136, 22);
  FLblWhatsTit.AutoSize := False;
  FLblWhatsTit.Font.Style := [fsBold];
  FLblWhatsTit.Font.Color := CorSuave;
  FLblWhatsTit.Caption := 'WhatsApp:';

  FLblWhatsVal := TLabel.Create(Self);
  FLblWhatsVal.Parent := FPnlCard;
  FLblWhatsVal.Transparent := True;
  FLblWhatsVal.SetBounds(162, 108, 298, 22);
  FLblWhatsVal.AutoSize := False;
  FLblWhatsVal.Font.Color := CorDestaque;
  FLblWhatsVal.Cursor := crHandPoint;
  FLblWhatsVal.Caption := AutorWhatsApp;
  FLblWhatsVal.Tag := -999;
  FLblWhatsVal.OnClick := @WhatsAppClick;
  FLblWhatsVal.OnMouseEnter := @LinkMouseEnter;
  FLblWhatsVal.OnMouseLeave := @LinkMouseLeave;

  FLblDireitos := TLabel.Create(Self);
  FLblDireitos.Parent := FPnlCard;
  FLblDireitos.Transparent := True;
  FLblDireitos.SetBounds(20, 146, 440, 34);
  FLblDireitos.AutoSize := False;
  FLblDireitos.WordWrap := True;
  FLblDireitos.Font.Size := 9;
  FLblDireitos.Font.Style := [fsBold];
  FLblDireitos.Font.Color := CorSuave;
  FLblDireitos.Caption := 'Todos os direitos reservados a Marcelo Maurin Martins';

  FLblFeedback := TLabel.Create(Self);
  FLblFeedback.Parent := Self;
  FLblFeedback.SetBounds(20, 314, 480, 20);
  FLblFeedback.AutoSize := False;
  FLblFeedback.Font.Size := 9;
  FLblFeedback.Font.Color := CorDestaque;
  FLblFeedback.Caption := '';
  FLblFeedback.Tag := -999;

  FPnlFooter := TPanel.Create(Self);
  FPnlFooter.Parent := Self;
  FPnlFooter.Align := alBottom;
  FPnlFooter.Height := 56;
  FPnlFooter.BevelOuter := bvNone;
  FPnlFooter.Color := CorFundo;

  FBtnCopiar := TButton.Create(Self);
  FBtnCopiar.Parent := FPnlFooter;
  FBtnCopiar.SetBounds(20, 12, 160, 32);
  FBtnCopiar.Caption := 'Copiar contato';
  FBtnCopiar.OnClick := @CopiarClick;

  FBtnFechar := TButton.Create(Self);
  FBtnFechar.Parent := FPnlFooter;
  FBtnFechar.SetBounds(380, 12, 120, 32);
  FBtnFechar.Caption := 'Fechar';
  FBtnFechar.Default := True;
  FBtnFechar.Cancel := True;
  FBtnFechar.OnClick := @FecharClick;
end;

procedure TfrmSobre.PintarIconeFallback(Sender: TObject);
var
  PB: TPaintBox;
begin
  PB := TPaintBox(Sender);
  PB.Canvas.Brush.Color := clWhite;
  PB.Canvas.Pen.Color := CorDestaque;
  PB.Canvas.Pen.Width := 2;
  PB.Canvas.RoundRect(2, 2, PB.Width - 2, PB.Height - 2, 12, 12);
  PB.Canvas.Brush.Color := $F8E8D9;
  PB.Canvas.RoundRect(10, 12, PB.Width - 10, PB.Height - 12, 6, 6);
  PB.Canvas.MoveTo(16, 22);
  PB.Canvas.LineTo(PB.Width - 16, 22);
  PB.Canvas.MoveTo(16, 30);
  PB.Canvas.LineTo(PB.Width - 20, 30);
  PB.Canvas.MoveTo(16, 38);
  PB.Canvas.LineTo(PB.Width - 24, 38);
end;

procedure TfrmSobre.EmailClick(Sender: TObject);
begin
  OpenURL('mailto:' + AutorEmail);
end;

procedure TfrmSobre.WhatsAppClick(Sender: TObject);
begin
  OpenURL('https://wa.me/55' + AutorWhatsApp);
end;

procedure TfrmSobre.LinkMouseEnter(Sender: TObject);
begin
  if Sender is TLabel then
    TLabel(Sender).Font.Style := TLabel(Sender).Font.Style + [fsUnderline];
end;

procedure TfrmSobre.LinkMouseLeave(Sender: TObject);
begin
  if Sender is TLabel then
    TLabel(Sender).Font.Style := TLabel(Sender).Font.Style - [fsUnderline];
end;

procedure TfrmSobre.CopiarClick(Sender: TObject);
begin
  Clipboard.AsText :=
    AutorNome + LineEnding +
    'E-mail: ' + AutorEmail + LineEnding +
    'WhatsApp: ' + AutorWhatsApp + LineEnding +
    'Todos os direitos reservados a Marcelo Maurin Martins';
  FLblFeedback.Caption := Tr('Dados de contato copiados.');
end;

procedure TfrmSobre.FecharClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmSobre.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    Close;
  end;
end;

end.
