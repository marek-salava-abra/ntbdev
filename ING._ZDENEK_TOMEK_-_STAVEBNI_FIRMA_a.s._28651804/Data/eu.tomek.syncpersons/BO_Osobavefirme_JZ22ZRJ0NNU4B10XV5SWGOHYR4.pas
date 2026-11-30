procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mFirmBO, mFirmPersonBO, mPersonBO:TNxCustomBusinessObject;
begin
  mFirmBO:=self.GetMonikerForFieldCode(self.GetFieldCode('Parent_ID')).BusinessObject;
  if (osNew in self.State) and not(osUpdated in mFirmBO.State) then begin
       mFirmPersonBO:=self.ObjectSpace.CreateObject(Class_FirmPerson);
       mFirmPersonBO.Load(self.OID,nil);
       mPersonBO:=self.ObjectSpace.CreateObject(Class_Person);
       mPersonBO.Load(mFirmPersonBO.GetFieldValueAsString('Person_ID'),nil);
       if not(NxIsBlank(mPersonBO.GetFieldValueAsString('Address_ID.PhoneNumber1'))) then
        mFirmPersonBO.SetFieldValueAsString('Address_ID.PhoneNumber1',mPersonBO.GetFieldValueAsString('Address_ID.PhoneNumber1'));
       if not(NxIsBlank(mPersonBO.GetFieldValueAsString('Address_ID.PhoneNumber2'))) then
        mFirmPersonBO.SetFieldValueAsString('Address_ID.PhoneNumber2',mPersonBO.GetFieldValueAsString('Address_ID.PhoneNumber2'));
       if not(NxIsBlank(mPersonBO.GetFieldValueAsString('Address_ID.email'))) then
        mFirmPersonBO.SetFieldValueAsString('Address_ID.email',mPersonBO.GetFieldValueAsString('Address_ID.email'));
       if mFirmPersonBO.NeedSave then mFirmPersonBO.save;
       mFirmPersonBO.free;
       mPersonBO.free;
  end;
end;

begin
end.