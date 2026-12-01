uses '_Knihovny_ALL.Stavovost';

{
Vyvolává se poté, co se provede na objektu metoda New.
}
procedure New_Hook(Self: TNxCustomBusinessObject);
begin
  self.SetFieldValueAsString('PMState_ID','1000000101');
end;



{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
mPLState_ID:string;
begin
mPLState_ID:='' ;
mPLState_ID:=Receivedorder_State_ID(Self);
if mPLState_ID<>'' then begin
      if self.GetFieldValueAsString('PMState_ID')<>mPLState_ID then begin
           self.SetFieldValueAsString('PMState_ID',mPLState_ID);
      end;
end;

end;

begin
end.