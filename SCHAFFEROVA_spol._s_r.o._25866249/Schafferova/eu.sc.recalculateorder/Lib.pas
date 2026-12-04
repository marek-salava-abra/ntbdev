procedure RecalculateRO (OS: TNxCustomObjectSpace;
  var Success: Boolean; var LogInfoStr: String);
var
 mSql:STring;
 mOrderList:tstringlist;
 morder:TNxCustomBusinessObject;
 i:Integer;
 mMessage:String;
begin
  if (HourOfTheDay(now)>5) and (HourOfTheDay(now)<19) then begin
   mSQL:='Select ro.id from receivedorders ro left join receivedorders2 ro2 on ro2.parent_id=ro.id where ro2.Quantity>ro2.deliveredquantity and ro2.store_id=''6510000101'' and ro.closed=''N'' group by ro.id ';
   mOrderList:=TStringList.Create;
   os.SQLSelect(mSql, mOrderList);
   for i:=0 to mOrderList.Count-1 do begin
      mOrder:=os.CreateObject(Class_ReceivedOrder);
      mOrder.Load(mOrderList.strings[i],nil);
      mMessage:=mMessage+RecalculateObject(morder)+Chr(10)+chr(13);
      //morder.save;
      morder.Free;
   end;
  end;
  Success := True;
  LogInfoStr := mMessage+'Přeuložil jsem '+IntToStr(mOrderList.count)+' objednávek';
  mOrderList.Free;
end;

Function RecalculateObject(mBO: TNxCustomBusinessObject):string;
var
 mRows:TNxCustomBusinessMonikerCollection;
 mRow:TNxCustomBusinessObject;
 mobjednano, mObjednanoRow, mSklad, mskladRow:Extended;
 i: integer;
begin
 mobjednano:=0;
 mSklad:=0;
 Result:='';
  //if osNew in self.State then begin
     mrows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
     for i:=0 to mrows.Count-1 do begin
        mrow:=mrows.BusinessObject[i];
        if  (mrow.GetFieldValueAsInteger('RowType')=3) then begin
        if not(osMarkForDelete in mrow.State)  then begin
         if not(mRow.GetFieldValueAsFloat('DeliveredQuantity')<mrow.GetFieldValueAsFloat('Quantity')) then mRow.SetFieldValueAsFloat('U_procento_plneni',100);
         if mRow.GetFieldValueAsFloat('DeliveredQuantity')<mrow.GetFieldValueAsFloat('Quantity') then begin
         mobjednano:=mobjednano+mrow.GetFieldValueAsFloat('Quantity')-mrow.GetFieldValueAsFloat('DeliveredQuantity');
         mObjednanoRow:=mrow.GetFieldValueAsFloat('Quantity')-mrow.GetFieldValueAsFloat('DeliveredQuantity');
         mskladRow:=scrGetStoreCardQuantity(mrow.ObjectSpace,mrow.GetFieldValueAsString('Store_ID'),mrow.GetFieldValueAsString('Storecard_ID'))-
         scrGetStoreCardOrderedQuantity(mrow.ObjectSpace,mrow.GetFieldValueAsString('Storecard_ID'),mrow.OID);
         if mskladRow<0 then mskladRow:=0;
         if mskladRow>=(mrow.GetFieldValueAsFloat('Quantity')-mRow.GetFieldValueAsFloat('DeliveredQuantity')) then mSklad:=msklad+(mrow.GetFieldValueAsFloat('Quantity')-mRow.GetFieldValueAsFloat('DeliveredQuantity'));

          if not(mskladRow>=(mrow.GetFieldValueAsFloat('Quantity')-mrow.GetFieldValueAsFloat('DeliveredQuantity'))) then mSklad:=msklad+mskladRow;

          if mskladRow>=mObjednanoRow then mRow.SetFieldValueAsFloat('U_procento_plneni',100)
          else
          mRow.SetFieldValueAsFloat('U_procento_plneni',(mskladRow/mObjednanoRow)*100);
          Result:=Result+chr(10)+chr(13)+'Obj. číslo: '+mbo.DisplayName+'RowID:'+mrow.OID+' StoreCard_code:'+mrow.GetFieldValueAsString('Storecard_ID.code')+
                  ' sklad '+FloatToStr(scrGetStoreCardQuantity(mrow.ObjectSpace,mrow.GetFieldValueAsString('Store_ID'),mrow.GetFieldValueAsString('Storecard_ID')))+
                  ' objednano:'+FloatToStr(scrGetStoreCardOrderedQuantity(mrow.ObjectSpace,mrow.GetFieldValueAsString('Storecard_ID'),mrow.OID))+
                  ' mskladRow:'+FloatToStr(mSkladrow)+
                  ' mObjednanoRow:'+FloatToStr(mObjednanoRow)+
                  ' procento:'+FloatToStr(mRow.GetFieldValueAsFloat('U_procento_plneni'));
         end;
         end;
        end;
     end;
  //end;
  if mobjednano>0 then  mBO.SetFieldValueAsFloat('U_procento',(mSklad/mobjednano)*100);
  mbo.Save;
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

function scrGetStoreCardOrderedQuantity(AOS : TNxCustomObjectSpace; aStoreCard_ID : string; aRow_ID:String) : Extended;
const
  cSQL = 'Select sum(r.reserved-r.supplied) from reservations r '+
         'where not(r.reserved-r.supplied=0) and r.datefrom$date<=''%s'' and r.dateto$date>=''%s'' and r.storecard_id=''%s'' '+
         'and not(r.owner_id=''%s'') and r.orderdate$date<(select orderdate$date from reservations where owner_id=''%s'') ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [IntToStr(Trunc(date)),IntToStr(Trunc(date)), aStoreCard_ID, aRow_ID,aRow_ID]), mList);
    if mList.Count > 0 then
      Result := strtofloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

begin
end.