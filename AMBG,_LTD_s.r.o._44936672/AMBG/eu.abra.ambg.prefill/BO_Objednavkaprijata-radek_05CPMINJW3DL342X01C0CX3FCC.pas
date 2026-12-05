uses 'eu.abra.ambg.prefill.fce';

{
procedure AfterSoftValidate_Hook(Self: TNxCustomBusinessObject);
begin
  Self.ClearValidateErrors;
end;      }
//zakomentováno dle JOFL

{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
 mUser: TNxCustomBusinessObject;
begin
  if AFieldCode=self.getfieldcode('RowType') then begin
  mUser := Self.ObjectSpace.CreateObject('22AHIVDVAVE13C5S00CA141B44');
  mUser.Load(NxGetActualUserID_1(Self), nil);
    if (mUser.GetFieldCode('X_Division_ID')>0) and not(NxIsEmptyOID(mUser.GetFieldValueAsString('X_Division_ID'))) then begin
      self.SetFieldValueAsString('Division_ID',mUser.GetFieldValueAsString('X_Division_ID'));
    end;
  end;
end;


begin
end.

begin
end.