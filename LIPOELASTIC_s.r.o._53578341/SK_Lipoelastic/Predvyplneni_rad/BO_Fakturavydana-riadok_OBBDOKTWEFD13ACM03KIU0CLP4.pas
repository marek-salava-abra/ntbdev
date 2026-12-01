procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
  mCode: integer;
  mrsa,mr:tstringlist;
  msite:TSiteForm;
begin
  {
  if (AFieldCode = Self.GetFieldCode('Storecard_ID')) and (self.GetFieldValueAsInteger('RowType')=3) then begin
          if (self.GetFieldValueAsInteger('parent_id.Tradetype')=0) then begin
                           if nxisemptyoid(Self.GetFieldValueAsString('Storecard_ID.StoreCategory_ID.X_Tuzemsky')) then begin
                                   Self.SetFieldValueAsString('VATIndex_ID',Self.GetFieldValueAsString('Storecard_ID.StoreCategory_ID.X_Tuzemsky'));
                           end;
          end;
            if (self.GetFieldValueAsInteger('parent_id.Tradetype')=1) then begin
                           if nxisemptyoid(Self.GetFieldValueAsString('Storecard_ID.StoreCategory_ID.X_vEU')) then begin
                                   Self.SetFieldValueAsString('VATIndex_ID',Self.GetFieldValueAsString('Storecard_ID.StoreCategory_ID.X_vEu'));
                           end;
          end;

           if (self.GetFieldValueAsInteger('parent_id.Tradetype')=2) then begin
                           if nxisemptyoid(Self.GetFieldValueAsString('Storecard_ID.StoreCategory_ID.X_mimoEU')) then begin
                                   Self.SetFieldValueAsString('VATIndex_ID',Self.GetFieldValueAsString('Storecard_ID.StoreCategory_ID.X_mimoEu'));
                           end;
          end;

    end;    }

end;





begin
end.


