{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
 mDQCode,mOrdNumber,mPeriodCode, mDocument_ID, mString:String;
 mList:TStringList;
 mII:TNxCustomBusinessObject;
begin
  if (AFieldCode=self.GetFieldCode('Description')) and (osNew in self.state) and (nxsearch(self.GetFieldValueAsString('Description'),'Odeslaná pošta k dokladu ',[srAll],0)>0) then begin
    mString:=NxSearchReplace(self.GetFieldValueAsString('Description'),'Odeslaná pošta k dokladu ','',[srAll]);
    mDQCode:=NxToken(mString,'-');
    mOrdNumber:=NxToken(mString,'/');
    mPeriodCode:=mString;
    mList:=TStringList.Create;
    self.ObjectSpace.SQLSelect(format('Select sd.id from issuedInvoices sd left join periods p on p.id=sd.period_id left join docqueues dq on dq.id=sd.docqueue_id where dq.code=''%s'' and p.code=''%s'' and sd.ordnumber=%s',[UpperCase(mDQCode),mPeriodCode,mOrdNumber]),mList);
    if mList.count>0 then mDocument_ID:=mList.Strings[0];
     if not(NxIsEmptyOID(mDocument_ID)) then begin
     mII:=self.ObjectSpace.CreateObject(Class_IssuedInvoice);
     mII.Load(mDocument_ID,nil);
     self.SetFieldValueAsString('Division_ID', mII.GetLoadedCollectionMonikerForFieldCode(mII.GetFieldCode('Rows')).BusinessObject[0].GetFieldValueAsString('Division_ID'));
     self.SetFieldValueAsString('BusOrder_ID', mII.GetLoadedCollectionMonikerForFieldCode(mII.GetFieldCode('Rows')).BusinessObject[0].GetFieldValueAsString('BusOrder_ID'));
     end;
  end;
end;

begin
end.