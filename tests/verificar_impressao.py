from pathlib import Path
src=Path(__file__).resolve().parents[1]/'src'
e=(src/'etiquetasnovas.pas').read_text('utf8')
m=(src/'modelosetiqueta.pas').read_text('utf8')
def part(s,a,b):
 i=s.index(a)
 return s[i:s.index(b,i)]
p="""program verificar;
{$mode objfpc}{$H+}{$C+}
uses SysUtils, Math, imp_generico, imp_elginl42dt;
type
"""+part(e,'  TModoImpressoraEtiqueta =','  TCamposSetoriaisArray =')+part(m,'  TTipoMargemEtiqueta =','  TListaModelosEtiqueta =')+part(m.split('implementation')[1],'function GerarComandoSetupZPL','\nend;')+'\nend;\n'+part(e.split('implementation')[1],'function ModeloCompativelComImpressora','function MM(')+part(e,'function ComandosRolo','procedure TfrmEtiquetasSetoriais.ImprimirLotePOS')+"""
var i,j:integer; ok:boolean; t:TPrinterProtocol; cfg:TModeloEtiquetaConfig; dados:TCamposSetoriais; a,b:string; d:TIMP_ELGINL42DT;
begin
 for i:=0 to 2 do for j:=0 to 21 do begin
 case i of
  0: ok:=j in [0..14,21];
  1: ok:=j in [0,4..13,15,16,21];
  2: ok:=j in [0,4..12,17..21];
 end;
 Assert(ModeloCompativelComImpressora(TModoImpressoraEtiqueta(i),TModeloEtiquetaSetorial(j))=ok);
 end;
 for j:=0 to 21 do Assert(ExigeRibbon(TModeloEtiquetaSetorial(j))=(j in [1,2,3,14]));
 writeln('66 combinacoes e 22 regras de ribbon OK');
 cfg.LarguraMM:=50;cfg.AlturaMM:=30;cfg.Nome:='TESTE';dados[0]:='ITEM';dados[7]:='123';
 d:=TIMP_ELGINL42DT.Create;
 for t in [ppZpl,ppEpl,ppTspl] do begin
 d.Protocol:=t;
 a:=d.InitPrint+ComandosRolo(t,cfg,dados,true);
 b:=ComandosRolo(t,cfg,dados,false);
 if t=ppTspl then begin assert(pos('SIZE 50 mm,30 mm',b)=1);assert(pos(b,a)>0);end else assert(a=b);assert(pos('ITEM',a)>0);assert(pos('123',a)>0);
 case t of
 ppZpl: begin assert(pos('^XA',a)=1);assert(pos('^PW400^LL240',a)>0);
 assert(pos('^PW591^LL354',ComandosRolo(t,cfg,dados,false,300))>0);
 assert(pos('^PW1181^LL709',ComandosRolo(t,cfg,dados,false,600))>0);assert(pos('^XZ',a)=length(a)-3);end;
 ppEpl:assert(pos('P1',a)>0);
 ppTspl:assert(pos('PRINT 1,1',a)>0);
 end;
 writeln(t,' lote OK');
 end;
 dados[0]:='^XZ';
 try
   ComandosRolo(ppZpl,cfg,dados,true);
   Assert(False);
 except
   on E:EAssertionFailed do raise;
   on E:Exception do writeln('Campo ZPL invalido bloqueado');
 end;
 d.free;
end.
"""
Path('verificar.pas').write_text(p,'utf8')
