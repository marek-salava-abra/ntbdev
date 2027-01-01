{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mRows:TNxCustomBusinessMonikerCollection;
 i:integer;
 mMessage:string;
begin
 if osNew in self.state then begin
    mMessage:='';
    mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
    for i:=0 to mrows.Count-1 do begin
      if not(NxIsBlank(mrows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID.X_ActualStoreBatch'))) then
       mMessage:=mMessage+#13#10+mrows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID.Code')+'     '+
          mrows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID.X_ActualStoreBatch');
    end;
    self.SetFieldValueAsString('X_StoreBatches',mMessage);
 end;
end;

begin
end.