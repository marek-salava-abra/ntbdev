procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if afieldcode=self.GetFieldCode('Firm_ID') then begin
    self.SetFieldValueAsString('U_note',NxLeft(self.GetFieldValueAsString('Firm_ID.Note'),500));


  end;
end;


begin
end.