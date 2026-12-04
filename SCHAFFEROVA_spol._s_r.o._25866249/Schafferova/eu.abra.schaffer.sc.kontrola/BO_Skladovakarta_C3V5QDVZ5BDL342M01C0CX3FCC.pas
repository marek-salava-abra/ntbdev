{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
mq : TStringList;
username: string;
begin
   if (AFieldCode=self.getfieldcode('X_zkontrolovano')) and
   (self.GetFieldValueAsBoolean('X_zkontrolovano')=true) and not(avalue.AsBoolean=AOriginalValue.AsBoolean) then begin
   mQ := TStringList.Create;
   self.ObjectSpace.SQLSelect(Format('SELECT u.name FROM securityusers u where u.id=''%s'' ', [NxGetActualUserID_1(self)])
                                        , mQ);
   if mQ.Count > 0 then
          username:= mQ.Strings[0];
   self.SetFieldValueAsString('X_zkontrolovano_user',username);

   end;
   if (AFieldCode=self.getfieldcode('X_zkontrolovano_foto')) and (self.GetFieldValueAsBoolean('X_zkontrolovano_foto')=true) and not(avalue.AsBoolean=AOriginalValue.AsBoolean) then begin
   mQ := TStringList.Create;
   self.ObjectSpace.SQLSelect(Format('SELECT u.name FROM securityusers u where u.id=''%s'' ', [NxGetActualUserID_1(self)])
                                        , mQ);
   if mQ.Count > 0 then
          username:= mQ.Strings[0];
   self.SetFieldValueAsString('X_zkontrolovano_foto_user',username);

   end;
end;




{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if self.GetFieldValueAsBoolean('X_zkontrolovano')=False then self.SetFieldValueAsString('X_zkontrolovano_user','');
  if self.GetFieldValueAsBoolean('X_zkontrolovano_foto')=False then self.SetFieldValueAsString('X_zkontrolovano_foto_user','');
  AResult:=True;
end;

begin
end.