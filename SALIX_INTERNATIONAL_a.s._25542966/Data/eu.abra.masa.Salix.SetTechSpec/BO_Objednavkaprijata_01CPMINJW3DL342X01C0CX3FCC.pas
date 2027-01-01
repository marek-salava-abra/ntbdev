
procedure _AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (AFieldCode=self.GetFieldCode('Firm_ID')) and not(AValue.AsString=AOriginalValue.AsString) then begin
      if NxIsBlank(self.GetFieldValueAsString('X_TechSpec')) then self.SetFieldValueAsString('X_TechSpec',self.GetFieldValueAsString('Firm_ID.X_TechSpec'));
  end;
end;



begin
end.