{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mRows:TNxCustomBusinessMonikerCollection;
 i:integer;
 mSCBO:TNxCustomBusinessObject;
begin
  if osNew in self.state then begin
   try
     mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
     for i:=0 to mrows.CountOfNotDeleted-1 do begin
       if mRows.BusinessObject[i].GetFieldValueAsString('Store_ID.Code') in ['004','005','005AS','540','540AS','084','602','505','007','555M','554M',
                                                                             '553M','541','397','116','116AS','534M','006M','461'] then begin
         mSCBO:=self.ObjectSpace.CreateObject(Class_StoreCard);
         mSCBO.load(mRows.BusinessObject[i].GetFieldValueAsString('StoreCar_ID'),nil);
         mSCBO.SetFieldValueAsDateTime('X_Datum_Prijeti',self.GetFieldValueAsDateTime('DocDate$Date'));
         mSCBO.save;
         mSCBO.free;
       end;
     end;
   except

   end;
  end;
end;

begin
end.