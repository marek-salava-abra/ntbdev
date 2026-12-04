{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var mbusorder_ID:string;
begin
  {
  if self.GetFieldValueAsString('Store_ID')='2A00000101'  then  self.setfieldvalueasstring('Division_id','1P10000101');
  if self.GetFieldValueAsString('Store_ID')='1000000101'  then  self.setfieldvalueasstring('Division_id','V000000101');
  if self.GetFieldValueAsString('Store_ID')='2100000101'  then  self.setfieldvalueasstring('Division_id','V000000101');
  }
  {•	skladový typ V100 = středisko 100
   •	skladový typ V101 = středisko 101
   •	skladový typ V101 = středisko 102
   •	skladový typ V135 = středisko 135}

  if not(NxIsEmptyOID(self.GetFieldValueAsString('StoreCard_ID'))) then begin
    if self.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='1N10000101' then self.setfieldvalueasstring('Division_id','2Z80000101');
    if self.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='2N10000101' then self.setfieldvalueasstring('Division_id','3Z80000101');
    if self.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='3N10000101' then self.setfieldvalueasstring('Division_id','4Z80000101');
    if self.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='5900000101' then self.setfieldvalueasstring('Division_id','1O00000101');
  end;
  if NxIsEmptyOID(self.GetFieldValueAsString('BusOrder_ID')) then begin
      mbusorder_ID:=scrGetBusOrder_ID(self.ObjectSpace,'Code',copy(self.GetMonikerForFieldCode(self.GetFieldCode('storecard_id')).BusinessObject.GetFieldValueAsString('Code'),1,8));
      if not(NxIsEmptyOID(mbusorder_ID)) then self.SetFieldValueAsString('BusOrder_ID',mbusorder_ID);
  end;
  if self.GetMonikerForFieldCode(self.GetFieldCode('parent_id')).BusinessObject.GetFieldValueAsString('Docqueue_id')='1H30000101' then begin
    self.SetFieldValueAsFloat('UnitPrice',0);
    self.SetFieldValueAsFloat('TotalPrice',0);
  end;
end;
function scrGetBusOrder_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM BusOrders WHERE %s like ''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;


begin
end.