{
Vyvolá se při vytváření DynSQL výrazu. Pro tisk reportu existuje jiný háček: _CreateDynSQLWhere_Print_Hook
}
procedure _CreateDynSQLWhere_Hook(Self: TDynSiteForm; var aSQLFragment: string);
var
 mUser:TNxCustomBusinessObject;
begin
  mUser:=TDynSiteForm(self).BaseObjectSpace.CreateObject(Class_SecurityUser);
  mUser.Load(NxGetActualUserID(self.BaseObjectSpace),nil);
  if not(nxisemptyoid(muser.GetFieldValueAsString('X_BusTransaction_ID'))) then begin
  aSQLFragment:=format('A.Firm_ID in (select id from firms where X_BusTransaction_ID=''%s'')',[muser.GetFieldValueAsString('X_BusTransaction_ID')]);
  //aSQLFragment:=format('a.id in (Select parent_ID from issuedinvoices2 where BusTransaction_ID=''%s'') ',[muser.GetFieldValueAsString('X_BusTransaction_ID')]);
  //aSQLFragment:=format('a.id in (Select f.pricelist_id from firms f where f.store_id=''%s'') or a.id in (Select f.pricelist_id from firms f where f.store_id is null)  or a.id in (select p.id from pricelists p /*left*/ join firms  f on f.pricelist_id=p.id where f.pricelist_id is null)  ',[muser.GetFieldValueAsString('X_Store_ID')]);
  //NxShowSimpleMessage(aSQLFragment,nil);
  end;
end;

begin
end.