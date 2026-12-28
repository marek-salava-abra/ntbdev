{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mOriginalValue, mReport_ID,mCLSID:string;
 mPrintList:TStringList;
begin
 if not(CFxNxRuntime.NxGetEnvironmentType=reRuntimeExe) then begin
  mReport_ID:='1FE0000101';
  Self.GetOriginalValue('PMState_ID',mOriginalValue);
  if not (mOriginalValue = Self.GetFieldValueAsString('PMState_ID')) and
  (Self.GetFieldValueAsString('DocQueue_ID') in ['1K10000101']) and
   (Self.GetFieldValueAsString('PMState_ID') = 'SDDEF00000') then begin
    try
     mPrintList:=TStringList.Create;
     mPrintList.add(self.OID);
     mCLSID:=self.ObjectSpace.SQLSelectFirstAsString('SELECT DataSource FROM Reports WHERE ID='+Quotedstr(mReport_ID),'');
     CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mPrintList,mCLSID,mReport_ID,rtoPrint,pekPDF,'HP_LaserJet Pro_MFP_M26nw','');
    except
     CFxLog.SaveLog(NxCreateContext(self.ObjectSpace),'ERR','Chyba tisku',ExceptionMessage,2,Now);
    end;
  end;
 end;
end;

begin
end.