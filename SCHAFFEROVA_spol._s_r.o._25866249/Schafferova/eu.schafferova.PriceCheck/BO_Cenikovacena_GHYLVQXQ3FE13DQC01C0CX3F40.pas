procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  self.SetFieldValueAsDateTime('X_date_of_change',Now);
end;


begin
end.