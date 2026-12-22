
{
Vyvolává se po vyplnění výstupního řádku dokladu z vstupního řádku dokladu importovacím managerem
}
procedure AfterFillOutputRowFromInputRow_Hook(Self: TNxDocumentImportManager; AnInputRow: TNxCustomBusinessObject; aOutputRow: TNxCustomBusinessObject);
begin
    if AnInputRow.GetFieldValueAsFloat('U_cena_celkem') <> 0 then begin
         aOutputRow.SetFieldValueAsFloat('Unitprice',AnInputRow.GetFieldValueAsFloat('U_cena_celkem')/AnInputRow.GetFieldValueAsFloat('Quantity')) ;
         aOutputRow.SetFieldValueAsFloat('Totalprice',AnInputRow.GetFieldValueAsFloat('U_cena_celkem'));
    end;


end;

begin
end.