
{
Umožňuje ovlivnit validaci.
}
{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if afieldcode=self.GetFieldCode('Firm_ID') then begin
    self.SetFieldValueAsString('X_note',self.GetFieldValueAsString('Firm_ID.Note'));


  end;
end;

{procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
mCurrentRowBO: TNxCustomBusinessObject;

mhead2: TNxCustomBusinessObject;

mrows, mprijemkarows, mprijemkarowsSN: TNxCustomBusinessMonikerCollection;
i,j: integer;
mBusProject_id: String;

begin
   mHead2 := self;

   try


                mBusProject_id:=mhead2.GetFieldValueAsString('U_dealer.X_BusProject_ID');
                if not(NxIsEmptyOID(mBusProject_id)) then begin
                  for i := 0 to (mhead2.GetLoadedCollectionMonikerForFieldCode(mHead2.GetFieldCode('Rows')).Count - 1) do begin
                        mCurrentRowBO := mhead2.GetLoadedCollectionMonikerForFieldCode(mHead2.GetFieldCode('Rows')).BusinessObject(i);
                        //mCurrentRowBO.SetFieldValueAsString('BusProject_ID',mBusProject_id);
                       // mCurrentRowBO.Save
                  end;
               end;
    finally
    AResult:=True;
    end;
end; }





begin
end.