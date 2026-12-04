{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var mbusorder_ID:string;
begin

  if self.GetFieldValueAsString('Store_ID')='2A00000101'  then  self.setfieldvalueasstring('Division_id','1P10000101');
  if self.GetFieldValueAsString('Store_ID')='1000000101'  then  self.setfieldvalueasstring('Division_id','V000000101');
  if self.GetFieldValueAsString('Store_ID')='2100000101'  then  self.setfieldvalueasstring('Division_id','V000000101');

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