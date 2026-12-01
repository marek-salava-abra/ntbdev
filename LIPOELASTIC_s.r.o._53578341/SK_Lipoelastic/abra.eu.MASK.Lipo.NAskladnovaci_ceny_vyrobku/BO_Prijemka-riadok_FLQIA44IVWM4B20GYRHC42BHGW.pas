uses 'EU.Aabra.Mask.Validace.lib';
var
price: Double;



procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
  mCode: integer;

begin
  // Zjistime kod polozky Nazev
if (Self.GetFieldValueAsString('Parent_id.docqueue_ID')<>'1320000101') then begin
if (self.GetFieldValueAsString('Storecard_id')<>'') and (self.GetFieldValueAsString('Storecard_id')<>'0000000000')then begin
  mCode := Self.GetFieldCode('Storecard_ID');
  // Pokud se meni polozka Nazev
//  ShowMessage(IntToStr(AFieldCode));
  if (AFieldCode = mCode) or (AFieldCode=345) then begin
               if Self.GetFieldValueAsString('Store_ID')<>'6131000101' then begin


                          if Self.GetFieldValueAsString('Store_ID.X_Cena')='R' then begin
                              price:=Self.getFieldValueAsFloat('StoreCard_ID.X_Cena_rozprac');
                              self.SetFieldValueAsFloat('UnitPrice',price);
                      //                ShowMessage('03');
                          end;
                              if Self.GetFieldValueAsString('Store_ID.X_Cena')='S' then begin
                              price:=Self.getFieldValueAsFloat('StoreCard_ID.X_Cena_skladova');
                              self.SetFieldValueAsFloat('UnitPrice',price);
                      //                ShowMessage('04');
                          end;
                          if Self.GetFieldValueAsString('Store_ID.X_Cena')='P' then begin
                              price:=Self.getFieldValueAsFloat('StoreCard_ID.X_Cena_precen');
                              self.SetFieldValueAsFloat('UnitPrice',price);
                      //                ShowMessage('04');
                          end;
                          if Self.GetFieldValueAsString('Store_ID.X_Cena')='A' then begin
                              price:=Self.getFieldValueAsFloat('StoreCard_ID.X_Cena_rozprac1');
                              self.SetFieldValueAsFloat('UnitPrice',price);
                      //                ShowMessage('04');
                          end;
                          if Self.GetFieldValueAsString('Store_ID.X_Cena')='SR' then begin
                              price:=Self.getFieldValueAsFloat('StoreCard_ID.X_Cena_rozprac_SK');
                              self.SetFieldValueAsFloat('UnitPrice',price);
                      //                ShowMessage('04');
                          end;

                            if Self.GetFieldValueAsString('Store_ID.X_Cena')='SK' then begin
                              price:=Self.getFieldValueAsFloat('StoreCard_ID.X_Cena_skladova_SK');
                              self.SetFieldValueAsFloat('UnitPrice',price);
                                      //ShowMessage('04');
                          end;
                 end;

  end;
  end;
end;

end;




procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
  mCode: integer;

begin
    if (Self.GetFieldValueAsString('Parent_id.docqueue_ID')<>'1320000101') and (Self.GetFieldValueAsString('Parent_id.docqueue_ID')<>'G7N1000101')   then begin
        if (self.GetFieldValueAsString('Storecard_id')<>'') and (self.GetFieldValueAsString('Storecard_id')<>'0000000000')then begin
            if (Self.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='1700000101') or (Self.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='2H00000101') or (Self.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='1300000101') or (Self.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='A000000101') or (Self.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='1900000101') then begin

                      if Self.GetFieldValueAsString('Store_ID.X_Cena')='R' then begin
                          price:=Self.GetFieldValueAsFloat('StoreCard_ID.X_Cena_rozprac');
                          if price>0 then self.SetFieldValueAsFloat('UnitPrice',price);
                      end;
                      if Self.GetFieldValueAsString('Store_ID.X_Cena')='S' then begin
                          price:=Self.GetFieldValueAsFloat('StoreCard_ID.X_Cena_skladova');
                           if price>0 then self.SetFieldValueAsFloat('UnitPrice',price);
                      end;
                       if Self.GetFieldValueAsString('Store_ID.X_Cena')='SK' then begin
                          price:=Self.GetFieldValueAsFloat('StoreCard_ID.X_Cena_skladova_SK');
                           if price>0 then self.SetFieldValueAsFloat('UnitPrice',price);
                           //ShowMessage('04');
                      end;
            end;
        end;

    end;
end;

begin
end.