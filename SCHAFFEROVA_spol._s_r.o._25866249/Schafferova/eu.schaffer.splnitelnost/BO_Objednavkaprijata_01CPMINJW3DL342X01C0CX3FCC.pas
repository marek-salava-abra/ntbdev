

{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
1) procenta plnění OP
Řádek 1 položka A 3ks stav skladu 1ks
Řádek 2 položka B 4ks stav skladu 4ks
Řádek 3 položka C 5ks stav skladu 0ks

V okamžiku uložení OP ((1+4)/(3+4+5))*100 =41,66%

Řádek 1 položka A 3ks stav skladu 1ks
Řádek 2 položka B 4ks stav skladu 4ks
Řádek 3 položka C 5ks stav skladu 10ks (maximálně objednáno)

}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
 mRows:TNxCustomBusinessMonikerCollection;
 mRow:TNxCustomBusinessObject;
 mobjednano, mObjednanoRow, mSklad, mskladRow:Extended;
 i: integer;
begin
 mobjednano:=0;
 mSklad:=0;
  if osNew in self.State then begin
     mrows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
     for i:=0 to mrows.Count-1 do begin
        mrow:=mrows.BusinessObject[i];
        if (mrow.GetFieldValueAsInteger('RowType')=3) then begin
        if not(osMarkForDelete in mrow.State)  then begin
         if not(mRow.GetFieldValueAsFloat('DeliveredQuantity')<mrow.GetFieldValueAsFloat('Quantity')) then mRow.SetFieldValueAsFloat('U_procento_plneni',100);
         if mRow.GetFieldValueAsFloat('DeliveredQuantity')<mrow.GetFieldValueAsFloat('Quantity') then begin
         mobjednano:=mobjednano+mrow.GetFieldValueAsFloat('Quantity')-mrow.GetFieldValueAsFloat('DeliveredQuantity');
         mObjednanoRow:=mrow.GetFieldValueAsFloat('Quantity')-mrow.GetFieldValueAsFloat('DeliveredQuantity');
         mskladRow:=scrGetStoreCardQuantity(mrow.ObjectSpace,mrow.GetFieldValueAsString('Store_ID'),mrow.GetFieldValueAsString('Storecard_ID'))-
         scrGetStoreCardOrderedQuantity(mrow.ObjectSpace,mrow.GetFieldValueAsString('Store_ID'),mrow.GetFieldValueAsString('Storecard_ID'),mrow.GetFieldValueAsString('Parent_ID'));
         if mskladRow<0 then mskladRow:=0;
         if mskladRow>=(mrow.GetFieldValueAsFloat('Quantity')-mrow.GetFieldValueAsFloat('DeliveredQuantity')) then mSklad:=msklad+(mrow.GetFieldValueAsFloat('Quantity')-mrow.GetFieldValueAsFloat('DeliveredQuantity'));

          if not(mskladRow>=(mrow.GetFieldValueAsFloat('Quantity')-mrow.GetFieldValueAsFloat('DeliveredQuantity'))) then mSklad:=msklad+mskladRow;

          if mskladRow>mObjednanoRow then mRow.SetFieldValueAsFloat('U_procento_plneni',100)
          else
          mRow.SetFieldValueAsFloat('U_procento_plneni',(mskladRow/mObjednanoRow)*100);
         end;
        end;
        end;
     end;
   end;
  if mobjednano>0 then  self.SetFieldValueAsFloat('U_procento',(mSklad/mobjednano)*100);
end;

function scrGetStoreCardQuantity(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : Extended;
const
  cSQL = 'SELECT sum(Quantity) FROM StoreSubCards WHERE Store_ID=''%s'' and storecard_id=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := strtofloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function scrGetStoreCardOrderedQuantity(AOS : TNxCustomObjectSpace; aStore_ID : string; aStoreCard_ID : string; aParent_ID:String) : Extended;
const
  cSQL = 'SELECT sum(RO2.Quantity-ro2.DeliveredQuantity) FROM ReceivedOrders ro left join receivedorders2 ro2 on Ro2.Parent_ID=ro.id WHERE ro2.Store_ID=''%s'' and ro2.storecard_id=''%s'' and not(ro2.parent_id=''%s'') and ro.closed=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [aStore_ID, aStoreCard_ID, aParent_ID]), mList);
    if mList.Count > 0 then
      Result := strtofloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

begin
end.