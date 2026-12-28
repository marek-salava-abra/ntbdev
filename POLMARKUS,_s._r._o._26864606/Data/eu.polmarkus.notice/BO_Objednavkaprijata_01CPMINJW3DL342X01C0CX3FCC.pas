{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
 if CFxNxRuntime.NxGetEnvironmentType=reRuntimeExe then begin
  if (afieldcode=self.GetFieldCode('Firm_ID')) and not(AValue.AsString=AOriginalValue.AsString) then begin
     if not(NxIsBlank(self.GetFieldValueAsString('Firm_ID.Note'))) then
     NxShowSimpleMessage('Poznámka k firmě :'+Self.getfieldvalueasstring('Firm_ID.name')+#13+#10+#13+#10+self.GetFieldValueAsString('Firm_ID.Note'),nil);
  end;
 end;
end;

begin
end.