program testar_pix58;
{$mode objfpc}{$H+}{$C+}
uses Interfaces, Forms, SysUtils, Graphics, Classes, StdCtrls, Controls, ZConnection, tabelafinalidade, pixbrcode, pixpos58;
const K='123e4567-e12b-12d1-a456-426655440000';
var B:TBitmap; S,P:string; R:RawByteString; F:TFileStream;
type TTesteTela=class
  procedure Conferir(Data:PtrInt);
end;
var Conn:TZConnection; Spec:TTabelaFinalidade; Teste:TTesteTela; Passou:Boolean;
procedure TTesteTela.Conferir(Data:PtrInt);
var Jan:TForm; I,N:Integer; E:array[0..5] of TEdit; Lista:TComboBox; Gerar,Imprimir:TButton;
begin
  Jan:=Screen.ActiveCustomForm as TForm;
  try
    try
      N:=0; Lista:=nil; Gerar:=nil; Imprimir:=nil;
      for I:=0 to Jan.ComponentCount-1 do begin
        if Jan.Components[I] is TEdit then begin
          E[N]:=TEdit(Jan.Components[I]); Inc(N);
        end;
        if (Jan.Components[I] is TComboBox) and not Assigned(Lista) then Lista:=TComboBox(Jan.Components[I]);
        if Jan.Components[I] is TButton then begin
          if TButton(Jan.Components[I]).Caption='Gerar QR Code' then Gerar:=TButton(Jan.Components[I]);
          if Pos('Imprimir',TButton(Jan.Components[I]).Caption)=1 then Imprimir:=TButton(Jan.Components[I]);
        end;
      end;
      Assert((N=6) and (Lista.Items.Count=2));
      Lista.ItemIndex:=1; Lista.OnChange(Lista);
      Assert((E[0].Text='ARROZ') and (E[1].Text='R$ 26,90') and E[1].ReadOnly);
      E[2].Text:=K; E[3].Text:='Fulano de Tal'; E[4].Text:='BRASILIA';
      Gerar.Click; Assert(Imprimir.Enabled);
      E[2].Clear; Assert(not Imprimir.Enabled);
      Passou:=True;
    except on Err:Exception do writeln(Err.Message) end;
  finally Jan.ModalResult:=mrCancel end;
end;

procedure Invalido(const V:string);
begin
  try ValorPix(V) except on E:Exception do Exit end;
  raise Exception.Create('Valor indevido aceito '+V);
end;
begin
  try
    Application.Initialize;
    Conn:=TZConnection.Create(nil);
    Conn.Protocol:='sqlite'; Conn.Database:=':memory:';
    {$ifdef windows}
    Conn.LibraryLocation:=ExpandFileName(ExtractFilePath(ParamStr(0))+'../src/sqlite3.dll');
    {$endif}
    Conn.Connect; GConexaoFinalidade:=Conn;
    CriarTodasTabelasFinalidade(Conn);
    Assert(ObterTabelaFinalidade('setorial_18',Spec));
    InserirRegistroTabela(Conn,Spec,['ARROZ','5 KG','R$ 26,90','23,90','','','','']);
    Teste:=TTesteTela.Create;
    Application.QueueAsyncCall(@Teste.Conferir,0);
    AbrirPix58(nil);
    Assert(Passou);
    Teste.Free; GConexaoFinalidade:=nil; Conn.Free;
    Assert(CRC16Pix('123456789')='29B1');
    Assert(ValorPix('R$ 1.234,56')='1234.56');
    Assert(ValorPix('0,01')='0.01');
    Assert(ValorPix('9.9')='9.90');
    Assert(ValorPix('10')='10.00');
    Invalido(''); Invalido('0'); Invalido('0,00'); Invalido('1.234');
    Invalido('1,234'); Invalido('-1'); Invalido('1e2'); Invalido('9,90 2');
    S:=PixProdutoBR(K,'Fulano de Tal','BRASILIA','26,90','');
    Assert(Pos('540526.905802BR',S)>0);
    Assert(CRC16Pix(StringReplace(Copy(S,1,Length(S)-4),'540526.90','',[]))='1D3D');
    B:=ImagemPix58('TESTE - NAO PAGAR','R$ 26,90',K,'Fulano de Tal','BRASILIA','',P);
    try
      Assert(S=P);
      R:=Raster58(B);
      Assert(Length(R)=24014);
      F:=TFileStream.Create(ExtractFilePath(ParamStr(0))+'teste58.bin',fmCreate);
      try F.WriteBuffer(R[1],Length(R)) finally F.Free end;
      writeln(P);
    finally B.Free end;
  except on E:Exception do begin writeln(E.Message); Halt(1) end end;
end.
