
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
 mBO:TNxCustomBusinessObject;
 mCode:string;
 mBusProject_ID:string;
begin
  if NxIsEmptyOID(self.GetFieldValueAsString('BusProject_ID')) and (osNew in self.State) then begin
    if self.GetFieldValueAsInteger('GuarantyRepair')=2 then mCode:=self.DisplayName+'-Z' else mCode:=self.DisplayName;
    mBusProject_ID:=self.ObjectSpace.SQLSelectFirstAsString('Select id from busprojects where code='+QuotedStr(mCode)+' and hidden=''N'' ','');
    if NxIsEmptyOID(mBusProject_ID) then begin
      mBO:=self.ObjectSpace.CreateObject(Class_BusProject);
      mBO.new;
      mbo.prefill;
      mbo.SetFieldValueAsString('Code',mCode);
      mBO.SetFieldValueAsString('Division_ID',self.GetFieldValueAsString('Division_ID'));
      mbo.SetFieldValueAsString('Firm_ID',self.GetFieldValueAsString('Firm_ID'));
      mbo.save;
      mBusProject_ID:=mbo.OID;
      mBO.free;
    end;
    self.SetFieldValueAsString('BusProject_ID',mBusProject_ID);
  end;
end;



begin
end.