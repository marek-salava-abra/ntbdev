{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mPrice:Extended;
 mSQL:string;
 mList:TStringList;
begin
{ if (osNew in self.state) and not(self.GetFieldValueAsString('Parent_ID.DocQueue_ID')='1F80000101') then begin
 if self.GetFieldValueAsInteger('RowType')=3 then begin
     mList:=TStringList.create;
     mSQL:='Select PurchasePrice/purchasecurrrate from storesubcards where storecard_id=''%s'' and store_id=''%s'' ';
     self.ObjectSpace.SQLSelect(Format(mSQL,[self.GetFieldValueAsString('StoreCard_ID'),self.GetFieldValueAsString('Store_ID')]),mList);
   if mlist.Count>0 then begin
      mPrice:=NxIBStrToFloat(mlist.strings[0]);
      if mPrice>(self.GetFieldValueAsFloat('LocalTamountWithoutVAT')/self.GetFieldValueAsFloat('Quantity')) then begin
        self.AddValidateError(self.GetFieldCode('UnitPrice'),'Zadaná cena je pod nákupní cenou');
        AResult:=False;
      end;
   end;
 end;
end;}
end;

begin
end.