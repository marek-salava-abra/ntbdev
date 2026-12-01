{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
mr:tstringlist;
mi:integer;
begin
  if self.GetFieldValueAsDateTime('StoreCard_ID.X_ukonceni')=0 then begin
         if self.GetFieldValueAsFloat('Quantity')=0 then begin
             mr:= tstringlist.Create;
             try
                  self.ObjectSpace.SQLSelect('SELECT A.id FROM StoresubCards A left join StoreCardMenuItemLinks SL on (SL.StoreMenuItem_ID = (''2950000101'') and (sl.StoreCard_ID=a.storecard_ID)) where a.quantity>0 and a.store_ID='+QuotedStr('1120000101') +' and a.storecard_ID='+QuotedStr(self.GetFieldValueAsString('storecard_ID')),mr);
                  if mr.count=0 then begin
                        mi:=self.ObjectSpace.SQLExecute('update storecards set X_ukonceni =' + NxFloatToIBStr(now) + ' where id='+QuotedStr(self.GetFieldValueAsString('storecard_ID')));
                  end;

             finally

             end;
         end;
  end;
end;

begin
end.