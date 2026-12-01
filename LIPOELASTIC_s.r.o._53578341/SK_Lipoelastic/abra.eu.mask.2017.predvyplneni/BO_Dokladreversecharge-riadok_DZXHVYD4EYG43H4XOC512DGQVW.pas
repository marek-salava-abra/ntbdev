procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
  mCode: integer;
  mString:String;
begin
    if Self.GetFieldValueAsString('Parent_id.SDocumentType')='04' then begin
                  mstring:='';
                  mString:=self.ObjectSpace.SQLSelectFirstAsString('Select Docqueue_id from Receivedinvoices where id=' + quotedstr(self.GetFieldValueAsString('parent_id.SDocument_ID')));

                   mCode := Self.GetFieldCode('VATRate_ID');
                    if AFieldCode = mCode then begin
                         if AOriginalValue.AsString <> AValue.AsString then begin

                            if (mString='68N1000101') or (mString='58N1000101')  then begin                   // zboží
                                   if AValue.AsString='02300X0000' then begin
                                         self.SetFieldValueAsString('VATIndex_ID','Z91X000000');
                                   end;
                                   if AValue.AsString='01900X0000' then begin
                                         self.SetFieldValueAsString('VATIndex_ID','B94X000000');
                                   end;
                            end;
                            if (mString='78N1000101') then begin                                              // služby
                                   if AValue.AsString='02300X0000' then begin
                                         self.SetFieldValueAsString('VATIndex_ID','W91X000000');
                                   end;
                                   if AValue.AsString='01900X0000' then begin
                                         self.SetFieldValueAsString('VATIndex_ID','K95X000000');
                                   end;
                            end;




                         end;
                    end;

    end;
end;

begin
end.