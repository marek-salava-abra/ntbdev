uses 'eu.kesselgruber.EshopFnc.fce';

{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mPrintList:TStringList;
begin
 { if osNew in self.state then begin
   if self.GetFieldValueAsString('DocQueue_ID.Code')='OPE' then begin
     if self.GetFieldValueAsString('CreatedBy_ID')='25C0000101' then begin
        mPrintList:=TStringList.Create;
        mPrintList.Add(Self.OID);
        NxScriptingLog.WriteEvent(logInfo, self.DisplayName+' '+NxGetTempDir);
      CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mPrintList,GetDynSource(self.ObjectSpace,'2E30000101'),'2E30000101',rtofile,pekPDF,NxGetTempDir, self.oid+'.pdf');
    //  CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mPrintList,GetDynSource(self.ObjectSpace,'2E30000101'),'2E30000101',rtoPrint,pekPDF,'MF440 Series', '');
        CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mPrintList,GetDynSource(self.ObjectSpace,'2E30000101'),'2E30000101',rtoPrint,pekPDF,'MF440 Series', '');
        mPrintList.Free;
     end;
   end;
  end;}
end;

begin
end.