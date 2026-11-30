uses 'eu.tomek.commons.mail';

{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mCode,mName, mFirmName, mFirm_ID, mBusOrder_ID, mDivision_ID:string;
begin
  if not(self.GetFieldValueAsBoolean('X_bool')) then begin
     mCode:= self.GetFieldValueAsString('X_BusOrder_ID.Code');
     mName:= self.GetFieldValueAsString('X_BusOrder_ID.Name');
     mFirmName:=self.GetFieldValueAsString('X_Firm_ID.Name');
     mFirm_ID:=self.GetFieldValueAsString('X_Firm_ID');
     mDivision_ID:=self.GetFieldValueAsString('X_BusOrder_ID.Division_ID');
     mBusOrder_ID:=self.GetFieldValueAsString('X_BusOrder_ID');
     SendInternalMail(self.ObjectSpace,'jtomek@zdenektomek.cz','','',
                        'Nesouhlasné stanovisko '+mCode,'V rámci zakázky '+mcode+' '+mName+' bylo vydáno od firmy '+mFirmName+' nesouhlasné stanovisko.'+'<br>'+'<br>'+'' ,'',
                        mFirm_ID,mDivision_ID,mBusOrder_ID,1);

  end;
end;

begin
end.