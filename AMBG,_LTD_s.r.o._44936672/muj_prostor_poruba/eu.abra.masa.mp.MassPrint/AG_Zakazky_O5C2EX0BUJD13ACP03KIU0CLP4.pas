procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TBasicAction;
  mUser:TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;


    mBut:= Self.GetNewAction;
    mBut.ShowControl := True;
    mBut.ShowMenuItem := True;
    mBut.Caption := '##Tisk##';
    mBut.Hint := 'Rychle vytiskne doklady';
    mBut.Category := 'tabList';
    mBut.OnExecute := @PrintDoc;

end;

Procedure PrintDoc (sender:Tcomponent);
var
 mSite:TSiteForm;
 mList:tstringList;
 i:integer;
 PrinterName:string;
 mCopyDoc, mCopyDL:extended;
 mResult:integer;
 mPrintDoc, mPrintDL:TStringList;
 mBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
begin
 mSite:=TComponent(sender).BusRollSite;
 Printer.PrinterIndex := -1; // select default printer
 printername := Printer.Printers[ Printer.PrinterIndex ];
 mBO:=TBusRollSiteForm(mSite).CurrentObject;
 if Assigned(mbo) then begin
  mOS:=mbo.ObjectSpace;
  mPrintDoc:=TStringList.Create;
  mPrintDoc.Add(mBO.OID);
    CFxReportManager.PrintByIDs(NxCreateContext_1(mBO), mPrintDoc,GetDynsource(mOS,'~300000002'),'~300000002',rtoPrint,pekPDF,PrinterName,'');
    if mbo.GetFieldValueAsInteger('X_RentedSpace_ID.X_Type')=1 then begin
     ShellAPI.Execute('Open','\\SERVER.ambg.local\Server-DATA\AMBG, LTD s.r.o\Management\Nemovistosti\VOP, INFO\Kóje\Ceník.pdf',PrinterName,'');
     ShellAPI.Execute('Open','\\SERVER.ambg.local\Server-DATA\AMBG, LTD s.r.o\Management\Nemovistosti\VOP, INFO\Kóje\Důležité informace.pdf',PrinterName,'');
     ShellAPI.Execute('Open','\\SERVER.ambg.local\Server-DATA\AMBG, LTD s.r.o\Management\Nemovistosti\VOP, INFO\Kóje\VOP.pdf',PrinterName,'');
     ShellAPI.Execute('Open','\\SERVER.ambg.local\Server-DATA\AMBG, LTD s.r.o\Management\Nemovistosti\VOP, INFO\Kóje\Výpověď.pdf',PrinterName,'');
     ShellAPI.Execute('Open','\\SERVER.ambg.local\Server-DATA\AMBG, LTD s.r.o\Management\Nemovistosti\VOP, INFO\Kóje\Základní Podmínky.pdf',PrinterName,'');
    end;
    if mbo.GetFieldValueAsInteger('X_RentedSpace_ID.X_Type')=2 then begin
     //NxShowSimpleMessage(PrinterName,mSite);
     ShellAPI.Execute('Open','\\SERVER.ambg.local\Server-DATA\AMBG, LTD s.r.o\Management\Nemovistosti\VOP, INFO\Kontejnery\Ceník.pdf',PrinterName,'');
     ShellAPI.Execute('Open','\\SERVER.ambg.local\Server-DATA\AMBG, LTD s.r.o\Management\Nemovistosti\VOP, INFO\Kontejnery\Důležité informace.pdf',PrinterName,'');
     ShellAPI.Execute('Open','\\SERVER.ambg.local\Server-DATA\AMBG, LTD s.r.o\Management\Nemovistosti\VOP, INFO\Kontejnery\VOP.pdf',PrinterName,'');
     ShellAPI.Execute('Open','\\SERVER.ambg.local\Server-DATA\AMBG, LTD s.r.o\Management\Nemovistosti\VOP, INFO\Kontejnery\Výpověď.pdf',PrinterName,'');
     ShellAPI.Execute('Open','\\SERVER.ambg.local\Server-DATA\AMBG, LTD s.r.o\Management\Nemovistosti\VOP, INFO\Kontejnery\Základní Podmínky.pdf',PrinterName,'');
    end;
    if mbo.GetFieldValueAsInteger('X_RentedSpace_ID.X_Type')=3 then begin
     ShellAPI.Execute('Open','\\SERVER.ambg.local\Server-DATA\AMBG, LTD s.r.o\Management\Nemovistosti\VOP, INFO\Parkování\Ceník.pdf',PrinterName,'');
     ShellAPI.Execute('Open','\\SERVER.ambg.local\Server-DATA\AMBG, LTD s.r.o\Management\Nemovistosti\VOP, INFO\Parkování\Důležité informace.pdf',PrinterName,'');
     ShellAPI.Execute('Open','\\SERVER.ambg.local\Server-DATA\AMBG, LTD s.r.o\Management\Nemovistosti\VOP, INFO\Parkování\VOP.pdf',PrinterName,'');
     ShellAPI.Execute('Open','\\SERVER.ambg.local\Server-DATA\AMBG, LTD s.r.o\Management\Nemovistosti\VOP, INFO\Parkování\Výpověď.pdf',PrinterName,'');
     ShellAPI.Execute('Open','\\SERVER.ambg.local\Server-DATA\AMBG, LTD s.r.o\Management\Nemovistosti\VOP, INFO\Parkování\Základní Podmínky.pdf',PrinterName,'');
    end;

  mPrintDoc.free;
 end;
end;

function GetDynSource (AOS : TNxCustomObjectSpace; AValue : string) : String;

const
  cSQL = 'SELECT DataSource FROM Reports WHERE ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [ AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;


begin
end.