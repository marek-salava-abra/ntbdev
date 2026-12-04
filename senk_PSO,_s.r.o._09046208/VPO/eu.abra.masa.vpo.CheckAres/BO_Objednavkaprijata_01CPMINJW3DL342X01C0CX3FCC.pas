{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mFirmBO:TNxCustomBusinessObject;
 mErrText:string;
begin
 if (osNew in self.State) and (self.GetFieldValueAsString('DocQueue_ID.Code')='OP') then begin
  if not(NxIsBlank(self.GetFieldValueAsString('Firm_ID.OrgidentNumber'))) then begin
    mFirmBO:=self.ObjectSpace.CreateObject(Class_Firm);
    mFirmBO.Load(self.GetFieldValueAsString('Firm_ID'));
    if AnsiLeftStr(mFirmBO.GetFieldValueAsString('ResidenceAddress_ID.PostCode'),1) in ['1','2','3','4','5','6','7'] then begin
      if (mFirmBO.GetFieldValueAsDateTime('ImportDataFromARESAt$DATE')<1000) then begin
       TNxFirm(TNxHeaderBusinessObject(mFirmBO)).GetARESCZData(mErrText, True);
      end;
    end;
    mFirmBO.save;
  end;
 end;
end;

begin
end.