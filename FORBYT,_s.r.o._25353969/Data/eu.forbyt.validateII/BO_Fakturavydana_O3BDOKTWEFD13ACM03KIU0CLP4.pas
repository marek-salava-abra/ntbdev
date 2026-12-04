

{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 i:integer;
 mRowBO:TNxCustomBusinessObject;
 mList:Tstringlist;
begin
 try
   mList:=TStringList.create;
     for i:=0 to self.GetLoadedCollectionMonikerForFieldCode(Self.GetFieldCode('rows')).Count-1 do begin
      mRowBO:=self.GetLoadedCollectionMonikerForFieldCode(Self.GetFieldCode('rows')).BusinessObject[i];
      if ((mRowBO.GetFieldValueAsFloat('LocalTAmountWithoutVAT')>=0) and (mRowBO.GetFieldValueAsFloat('Quantity')>0)) then begin
      if ((mRowBO.GetFieldValueAsFloat('LocalTAmountWithoutVAT')/mRowBO.GetFieldValueAsFloat('Quantity'))<3)  and (mrowbo.GetFieldValueAsInteger('RowType')>0) then begin
         mList.Add('Řádek číslo: '+IntToStr(mRowBO.GetFieldValueAsInteger('Posindex'))+' má cenu nižší než 3 CZK');

      end;
      end;
     end;
 finally
  if mList.Count>0 then begin
  mlist.Sort;
  NxShowSimpleMessage(mList.Text,nil);
  end;
 end;
end;

begin
end.