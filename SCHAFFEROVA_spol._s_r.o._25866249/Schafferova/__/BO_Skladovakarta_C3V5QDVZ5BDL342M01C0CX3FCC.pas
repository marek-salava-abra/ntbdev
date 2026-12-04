{
Umožňuje ovlivnit validaci.
}
{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
 mList:TStringList;
 mSSCBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 i:Integer;
begin
  mOS:=self.ObjectSpace;
  mList:=TStringList.Create;
  mOS.SQLSelect(format('Select id from storesubcards where storecard_id=''%s'' ',[Self.OID]),mList);
  if mList.Count>0 then begin
     for i:=0 to mList.count-1 do begin
       //mSSCBO:=mOS.CreateObject(Class_StoreSubCard);
       //mSSCBO.Load(mlist.strings[i],nil);
       //mSSCBO.SetFieldValueAsBoolean('X_ToStore',self.GetFieldValueAsBoolean('X_ToStore'));
       //mSSCBO.save;
       //mSSCBO.Free;
       try
       if self.GetFieldValueAsBoolean('X_ToStore') then begin
        mSSCBO:=mOS.CreateObject(Class_StoreSubCard);
        mSSCBO.Load(mlist.strings[i],nil);
        if not(mSSCBO.GetFieldValueAsBoolean('X_ToStore')) then
         mos.SQLExecute('Update storesubcards set X_ToStore='+Quotedstr('A') +' where id='+Quotedstr(mList.strings[i]));
       end;
       if not(self.GetFieldValueAsBoolean('X_ToStore')) then begin
        mSSCBO:=mOS.CreateObject(Class_StoreSubCard);
        mSSCBO.Load(mlist.strings[i],nil);
        if mSSCBO.GetFieldValueAsBoolean('X_ToStore') then
         mos.SQLExecute('Update storesubcards set X_ToStore='+Quotedstr('N') +' where id='+Quotedstr(mList.strings[i]));
       end;
       except

       end;
     end;
  end;
end;



begin
end.