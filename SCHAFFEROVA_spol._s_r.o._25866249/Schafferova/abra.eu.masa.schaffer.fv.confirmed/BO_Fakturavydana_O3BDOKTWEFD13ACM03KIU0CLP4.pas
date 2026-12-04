
{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
mPravo,mPuvodnihodnota: boolean;
begin



        self.GetOriginalValue_3('FrozenDiscounts',mPuvodnihodnota);
        self.SetFieldValueAsBoolean('FrozenDiscounts',False);

end;

begin
end.