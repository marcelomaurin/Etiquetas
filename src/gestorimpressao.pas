unit gestorimpressao;
{$mode objfpc}{$H+}
interface
uses Classes, SysUtils, Forms, Controls, StdCtrls, Spin, Dialogs, IniFiles, imp_generico;
type
  TPlanoLote = record
    Inicio, Fim, Bloco, DPI, X10, Y10: Integer;
  end;
function ConfirmarLote(const Destino: string; Protocolo: TPrinterProtocol;
  Total: Integer; PassoMM: Double; Ribbon: Boolean; out Plano: TPlanoLote): Boolean;
procedure RegistrarBloco(Primeiro, Ultimo: Integer; P: TPrinterProtocol; Enviado: Boolean);
procedure ExportarHistorico;
implementation
uses aixlsxwriter;

function Pasta: string;
begin
  Result := IncludeTrailingPathDelimiter(GetAppConfigDir(False));
  if not ForceDirectories(Result) then raise Exception.Create('Não foi possível abrir a pasta de perfis.');
end;

procedure ExportarHistorico;
var
  Nome: string;
  D: TSaveDialog;
  W: TAIXLSXWriter;
  Dados, Colunas: TStringList;
  I,J: Integer;
begin
  Nome := Pasta+'lotes.csv';
  if not FileExists(Nome) then
  begin
    ShowMessage('Ainda não há lotes registrados neste perfil.');
    Exit;
  end;
  D := TSaveDialog.Create(nil);
  try
    D.Filter := 'Excel (*.xlsx)|*.xlsx';
    D.DefaultExt := 'xlsx';
    D.Options := D.Options+[ofOverwritePrompt];
    D.FileName := 'Historico-Etiquetas.xlsx';
    if not D.Execute then Exit;
    W := TAIXLSXWriter.Create;
    Dados := TStringList.Create;
    Colunas := TStringList.Create;
    try
      Dados.LoadFromFile(Nome);
      Colunas.StrictDelimiter := True;
      Colunas.Delimiter := ';';
      for I:=0 to Dados.Count-1 do
      begin
        Colunas.DelimitedText := Dados[I];
        if Colunas.Count<>5 then raise Exception.CreateFmt('Linha inválida no histórico (%d).',[I+1]);
        for J:=0 to 4 do
          if (I>0) and (J in [1,2]) then W.SetNumber(I,J,StrToInt(Colunas[J]))
          else W.SetString(I,J,Colunas[J]);
      end;
      if not W.SaveToFile(D.FileName) then raise Exception.Create('Erro ao exportar o histórico.');
    finally
      Colunas.Free;
      Dados.Free;
      W.Free;
    end;
  finally D.Free; end;
end;

function ConfirmarLote(const Destino: string; Protocolo: TPrinterProtocol;
  Total: Integer; PassoMM: Double; Ribbon: Boolean; out Plano: TPlanoLote): Boolean;
var
  F: TForm;
  Primeiro, Ultimo, Bloco, X, Y: TSpinEdit;
  DPI: TComboBox;
  I: Integer;
  Perfil: string;
  Ini: TIniFile;
  Resumo: TLabel;

  function Rotulo(const Texto: string; A,B: Integer): TLabel;
  begin
    Result := TLabel.Create(F);
    Result.Parent := F;
    Result.SetBounds(A,B,500,20);
    Result.Caption := Texto;
  end;
  function Numero(const Texto: string; A,B,Minimo,Maximo,V: Integer): TSpinEdit;
  begin
    Rotulo(Texto,A,B);
    Result := TSpinEdit.Create(F);
    Result.Parent := F;
    Result.SetBounds(A,B+23,143,28);
    Result.MinValue := Minimo;
    Result.MaxValue := Maximo;
    Result.Value := V;
  end;
  procedure Botao(const Texto: string; A,MR: Integer);
  begin
    with TButton.Create(F) do
    begin
      Parent := F;
      SetBounds(A,302,160,32);
      Caption := Texto;
      ModalResult := MR;
      Cancel := MR = mrCancel;
    end;
  end;
begin
  Result := False;
  if Total < 1 then Exit;
  Perfil := 'p' + IntToStr(Ord(Protocolo)) + '_';
  for I := 1 to Length(Destino) do Perfil := Perfil + IntToHex(Ord(Destino[I]),2);
  Ini := TIniFile.Create(Pasta+'impressoras.ini');
  try
    F := TForm.CreateNew(nil);
    try
      F.Caption := 'Conferir lote e calibração';
      F.BorderStyle := bsDialog;
      F.Position := poScreenCenter;
      F.ClientWidth := 560;
      F.ClientHeight := 352;
      Resumo := Rotulo(Destino,20,14);
      Resumo.AutoSize := False;
      Resumo.Width := 520;
      Resumo.Hint := Destino;
      Resumo.ShowHint := True;
      Primeiro := Numero('Primeira etiqueta',20,46,1,Total,1);
      Ultimo := Numero('Última etiqueta',202,46,1,Total,Total);
      Bloco := Numero('Pausar a cada',384,46,0,Total,0);
      Rotulo('Para testar, selecione de 1 até 1. Pausa zero envia sem interrupções.',20,105);
      X := Numero('Ajuste X (0,1 mm)',20,141,-100,100,Ini.ReadInteger(Perfil,'X10',0));
      Y := Numero('Ajuste Y (0,1 mm)',202,141,-100,100,Ini.ReadInteger(Perfil,'Y10',0));
      X.Enabled := Protocolo=ppNative;
      Y.Enabled := X.Enabled;
      Rotulo('Resolução ZPL',384,141);
      DPI := TComboBox.Create(F);
      DPI.Parent := F;
      DPI.Style := csDropDownList;
      DPI.SetBounds(384,164,143,28);
      DPI.Items.AddStrings(['203','300','600']);
      DPI.ItemIndex := DPI.Items.IndexOf(Ini.ReadString(Perfil,'DPI','203'));
      if DPI.ItemIndex<0 then DPI.ItemIndex := 0;
      DPI.Enabled := Protocolo=ppZpl;
      Rotulo('Windows usa o DPI do driver. Ajustes positivos movem à direita e para baixo.',20,200);
      Resumo := Rotulo(Format('Lote completo de %d etiquetas • mídia estimada %.2f m',[Total,PassoMM*Total/1000]),20,234);
      if Ribbon then Resumo.Caption := Resumo.Caption+' + ribbon equivalente';
      Rotulo('Cada bloco é enviado como um trabalho separado. Confira a saída antes de repetir.',20,261);
      Botao('Cancelar',206,mrCancel);
      Botao('Enviar intervalo',376,mrOK);
      repeat
        if F.ShowModal <> mrOK then Exit;
        if Primeiro.Value <= Ultimo.Value then Break;
        ShowMessage('A primeira etiqueta deve vir antes da última.');
      until False;
      Plano.Inicio := Primeiro.Value;
      Plano.Fim := Ultimo.Value;
      Plano.Bloco := Bloco.Value;
      if Plano.Bloco = 0 then Plano.Bloco := Total;
      Plano.X10 := X.Value;
      Plano.Y10 := Y.Value;
      Plano.DPI := StrToInt(DPI.Text);
      Ini.WriteInteger(Perfil,'DPI',Plano.DPI);
      Ini.WriteInteger(Perfil,'X10',Plano.X10);
      Ini.WriteInteger(Perfil,'Y10',Plano.Y10);
      Result := True;
    finally
      F.Free;
    end;
  finally
    Ini.Free;
  end;
end;

procedure RegistrarBloco(Primeiro, Ultimo: Integer; P: TPrinterProtocol; Enviado: Boolean);
const Protocolos: array[TPrinterProtocol] of string = ('ESC/POS','Windows','EPL','ZPL','TSPL');
var Arq: TextFile; Nome, Est: string; Novo: Boolean;
begin
  try
    Nome := Pasta+'lotes.csv';
    Novo := not FileExists(Nome);
    AssignFile(Arq,Nome);
    if Novo then Rewrite(Arq) else Append(Arq);
    try
      if Novo then WriteLn(Arq,'data;primeira;ultima;protocolo;estado');
      if Enviado then Est := 'enviado' else Est := 'incompleto';
      WriteLn(Arq,FormatDateTime('yyyy-mm-dd hh:nn:ss',Now),';',Primeiro,';',Ultimo,';',Protocolos[P],';',Est);
    finally CloseFile(Arq); end;
  except
    on E: Exception do ShowMessage('Falha apenas no histórico. Não reenvie por isso. '+E.Message);
  end;
end;
end.
