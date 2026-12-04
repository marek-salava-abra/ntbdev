{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mRows:TNxCustomBusinessMonikerCollection;
 i:integer;
 mRowBO:TNxCustomBusinessObject;
begin
  if (osNew in self.State) and self.GetFieldValueAsBoolean('U_Signys') then begin
     mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
     for i:=0 to mRows.CountOfNotDeleted-1 do begin
       if not(NxIsEmptyOID(mrows.BusinessObject[i].GetFieldValueAsString('ProvideRow_ID'))) then begin
         mRowBO:=self.ObjectSpace.CreateObject(Class_IssuedOrderRow);
         mRowBO.Load(mrows.BusinessObject[i].GetFieldValueAsString('ProvideRow_ID'),nil);
         mRowBo.SetFieldValueAsFloat('DeliveredQuantity',mRowBO.GetFieldValueAsFloat('DeliveredQuantity')+mrows.BusinessObject[i].GetFieldValueAsFloat('Quantity'));
         mRowBO.save;
         mRowBo.free;
       end;
     end;
  end;
end;

begin
end.