{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mRows:TNxCustomBusinessMonikerCollection;
 i:integer;
 mRes_ID:string;
 mResBO:TNxCustomBusinessObject;
begin
  if self.GetFieldValueAsBoolean('Closed') then begin
    mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
    for i:=0 to mRows.count-1 do begin
      mRes_ID:=self.ObjectSpace.SQLSelectFirstAsString('Select ID from reservations where ownerkind=0 and owner_id='+QuotedStr(mRows.BusinessObject[i].OID));
      if not(NxIsEmptyOID(mRes_ID)) then begin
        mResBO:=Self.ObjectSpace.CreateObject(Class_Reservation);
        mresbo.load(mRes_ID,nil);
        if mResBO.GetFieldValueAsFloat('Reserved')>mResBO.GetFieldValueAsFloat('Supplied') then
         mResBO.SetFieldValueAsFloat('Reserved',mResBO.GetFieldValueAsFloat('Supplied'));
        mresbo.save;
      end;
    end;
  end;
end;

begin
end.