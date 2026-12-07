uses '.fce';

{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
  mRows: TNxCustomBusinessMonikerCollection;
  mAvailableQuantity, mProduceQuantity: Extended;
  i: integer;
  aPriority: Integer;
  mRowBO: TNxCustomBusinessObject;
begin
  if osNew in self.state then begin
    if (self.GetFieldValueAsString('TransportationType_ID') = '6110000101') then
      aPriority := 0
    else
      aPriority := 1;

    mRows := self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
    for i := 0 to mRows.Count - 1 do begin
      mRowBO := mRows.BusinessObject[i];
      if mRowBO.GetFieldValueAsInteger('RowType') = 3 then begin
        if mRowBO.GetFieldValueAsBoolean('StoreCard_ID.IsProduct') then begin
          mAvailableQuantity := self.ObjectSpace.SQLSelectFirstAsExtended(
            'SELECT sum(quantity - bookedQuantity) FROM storesubcards WHERE storecard_id = ' +
            QuotedStr(mRowBO.GetFieldValueAsString('StoreCard_ID')), 0);
          if mAvailableQuantity < mRowBO.GetFieldValueAsFloat('Quantity') then begin
            GeneratePLM(
              self.ObjectSpace,
              mRowBO.GetFieldValueAsString('StoreCard_ID'),
              mRowBO.GetFieldValueAsFloat('Quantity') - mAvailableQuantity,
              aPriority,
              '');
          end;
        end;
      end;
    end;
  end;
end;

begin
end.
