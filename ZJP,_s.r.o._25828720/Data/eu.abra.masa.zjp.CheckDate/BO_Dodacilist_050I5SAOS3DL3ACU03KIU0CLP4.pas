{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
 mOrigDate:Extended;
begin
  if not(osNew in self.State) then begin
    if CFxNxRuntime.NxGetEnvironmentType = reRuntimeExe then begin
      self.GetOriginalValue_1('DocDate$Date',mOrigDate);
      if not(mOrigDate=self.GetFieldValueAsDateTime('DocDate$Date')) then begin
       if NxMessageBox('Dotaz', 'Přejete si doopravdy změnit datum dokladu?', mdConfirm, mdbYesNo, 1, nil, False, nil) = mrNo then begin
        self.SetFieldValueAsDateTime('DocDate$Date',mOrigDate);
       end;
      end;
    end;
  end;
end;

begin
end.