{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mList:TStringList;
 mFirmPersonBO:TNxCustomBusinessObject;
 i:integer;
begin
 mList:=TStringList.Create;
 self.ObjectSpace.SQLSelect(format('select id from firmpersons where person_id=''%s'' ',[self.OID]),mList);
 if mList.Count>0 then begin
    for i:=0 to mList.count-1 do begin
       mFirmPersonBO:=self.ObjectSpace.CreateObject(Class_FirmPerson);
       mFirmPersonBO.Load(mList.strings[i],nil);
       if not(NxIsBlank(self.GetFieldValueAsString('Address_ID.PhoneNumber1'))) then
        mFirmPersonBO.SetFieldValueAsString('Address_ID.PhoneNumber1',self.GetFieldValueAsString('Address_ID.PhoneNumber1'));
       if not(NxIsBlank(self.GetFieldValueAsString('Address_ID.PhoneNumber2'))) then
        mFirmPersonBO.SetFieldValueAsString('Address_ID.PhoneNumber2',self.GetFieldValueAsString('Address_ID.PhoneNumber2'));
       if not(NxIsBlank(self.GetFieldValueAsString('Address_ID.email'))) then
        mFirmPersonBO.SetFieldValueAsString('Address_ID.email',self.GetFieldValueAsString('Address_ID.email'));
       if mFirmPersonBO.NeedSave then mFirmPersonBO.save;
       mFirmPersonBO.free;
    end;
 end;
 mList.free;
end;

begin
end.