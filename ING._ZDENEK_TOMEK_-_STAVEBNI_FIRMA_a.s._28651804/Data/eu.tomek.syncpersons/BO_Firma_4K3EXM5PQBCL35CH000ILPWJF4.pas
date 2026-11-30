
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mColPersons:TNxCustomBusinessMonikerCollection;
 i:integer;
 mPersonBO, mFirmPersonBO:TNxCustomBusinessObject;
begin
  mColPersons:=self.GetLoadedCollectionMonikerForFieldCode(Self.GetFieldCode('FirmPersons'));
  for i:=0 to mColPersons.count-1 do begin
   mFirmPersonBO:=mColPersons.BusinessObject[i];
   if not(NxIsEmptyOID(mFirmPersonBO.GetFieldValueAsString('Person_ID'))) then begin
       mPersonBO:=self.ObjectSpace.CreateObject(Class_Person);
       mPersonBO.Load(mFirmPersonBO.GetFieldValueAsString('Person_ID'),nil);
       if not(NxIsBlank(mFirmPersonBO.GetFieldValueAsString('Address_ID.PhoneNumber1'))) then
        mPersonBO.SetFieldValueAsString('Address_ID.PhoneNumber1',mFirmPersonBO.GetFieldValueAsString('Address_ID.PhoneNumber1'));
       if not(NxIsBlank(mFirmPersonBO.GetFieldValueAsString('Address_ID.PhoneNumber2'))) then
        mPersonBO.SetFieldValueAsString('Address_ID.PhoneNumber2',mFirmPersonBO.GetFieldValueAsString('Address_ID.PhoneNumber2'));
       if not(NxIsBlank(mFirmPersonBO.GetFieldValueAsString('Address_ID.email'))) then
        mPersonBO.SetFieldValueAsString('Address_ID.email',mFirmPersonBO.GetFieldValueAsString('Address_ID.email'));
       if mPersonBO.NeedSave then mPersonBO.save;
       mPersonBO.Free;
   end;
  end;
end;

begin
end.