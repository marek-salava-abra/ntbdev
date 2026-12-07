uses '.fce';
{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
begin
  if osNew in self.state  then begin
     if self.GetFieldValueAsBoolean('Firm_ID.X_ReportRC') then
       //obchod@olejspol.cz; eshop@olejspol.cz
       SendInternalMail(self.ObjectSpace, 'obchod@olejspol.cz;eshop@olejspol.cz','',
                               'Nová příjemka '+self.DisplayName+' od firmy '+self.GetFieldValueAsString('Firm_ID.name'),'',
                               '','',self.GetFieldValueAsString('Firm_ID'),'1000000101','', '');

  end;
end;

begin
end.