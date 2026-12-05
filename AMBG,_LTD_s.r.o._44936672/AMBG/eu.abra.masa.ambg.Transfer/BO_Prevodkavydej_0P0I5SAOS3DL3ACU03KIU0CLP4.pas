{
Umožňuje ovlivnit validaci.
}

procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mRows:TNxCustomBusinessMonikerCollection;
 i:integer;
 mRowBO:TNxCustomBusinessObject;
 mPriceCZK:Extended;
begin
  if self.GetFieldValueAsInteger('VIESKind')>0 then begin
    mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
    for i:=0 to mRows.count-1 do begin
      mRowBO:=mRows.BusinessObject[i];
      mPriceCZK:=NxEvalObjectExprAsFloatDef(mRowBO,'NxGetStoreCardUnitPriceDef('+Quotedstr('')+', '+Quotedstr('')+', ' +
                                                            QuotedStr(mRowBO.GetFieldValueAsString('StoreCard_ID')) + ','+
                                                            Quotedstr('1000000101')+', '+Quotedstr(mRowBO.GetFieldValueAsString('Qunit'))+',false,'+
                                                            QuotedStr('0000CZK000')+','+inttostr(trunc(self.GetFieldValueAsDateTime('DocDate$Date')))+')',0);
      if mRowBO.GetFieldValueAsFloat('InitialLocalIntrastatAmount')=0 then begin
         mRowBO.SetFieldValueAsFloat('InitialLocalIntrastatAmount', mrowBO.GetFieldValueAsFloat('Quantity')*mPriceCZK);
      end;
    end;
  end;
end;

begin
end.