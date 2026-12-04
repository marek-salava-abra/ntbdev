procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mIssuedOrder, mIssuedOrderRow: TNxCustomBusinessObject;
 mIORows: TNxCustomBusinessMonikerCollection;
 i:integer;
 mQuantity:Extended;
begin
  try
    if not(NxIsEmptyOID(self.GetFieldValueAsString('X_parent_ID'))) then begin
      mIssuedOrder:=self.ObjectSpace.CreateObject(Class_IssuedOrder);
      mIssuedOrder.load(self.GetFieldValueAsString('X_parent_ID'),nil);
      mIORows:= mIssuedOrder.GetLoadedCollectionMonikerForFieldCode(mIssuedOrder.GetFieldCode('Rows'));
      for i:=0 to miorows.Count-1 do begin
        if (self.GetFieldValueAsString('X_ID')=mIORows.BusinessObject[i].oid) then begin
          mQuantity:=self.ObjectSpace.SQLSelectFirstAsExtended('Select sum(quantity) from storedocuments2 where FlowType=''24'' and X_ID='+Quotedstr(self.GetFieldValueAsString('X_ID')));
          mIORows.BusinessObject[i].SetFieldValueAsFloat('DeliveredQuantity',mQuantity);
          //mIORows.BusinessObject[i].SetFieldValueAsString('DeliveredQuantityStr',mIORows.BusinessObject[i].GetFieldValueAsString('DeliveredQuantityStr')+' '+self.GetFieldValueAsString('Parent_id.displayname'));
          miorows.BusinessObject[i].Invalidate;
        end;

      end;
      mIssuedOrder.invalidate;
      mIssuedOrder.save;
    end;
  except
  end;
end;

begin
end.