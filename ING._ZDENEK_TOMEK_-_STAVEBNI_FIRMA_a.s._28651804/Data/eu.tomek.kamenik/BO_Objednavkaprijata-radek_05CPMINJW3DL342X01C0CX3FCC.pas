{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mBO:TNxCustomBusinessObject;
 mUnits:TNxCustomBusinessMonikerCollection;
 mPlocha:extended;
begin
 if Self.GetFieldValueAsInteger('RowType')=3 then begin
   mbo:=self.ObjectSpace.CreateObject(Class_StoreCard);
   mBO.Load(self.GetFieldValueAsString('StoreCard_ID'),nil);
   mbo.SetFieldValueAsInteger('X_rozmer_A',self.GetFieldValueAsInteger('U_rozmer_A'));
   mbo.SetFieldValueAsInteger('X_rozmer_B',Self.GetFieldValueAsInteger('U_rozmer_B'));
   mbo.SetFieldValueAsString('X_Tloustka_ID', GetTloustka_ID(self.ObjectSpace, IntToStr(self.GetFieldValueAsInteger('U_tloustka'))));
   mUnits:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('StoreUnits'));
   mPlocha:=(mbo.GetFieldValueAsInteger('X_Rozmer_A')/1000)*(mbo.GetFieldValueAsInteger('X_Rozmer_B')/1000);
   mUnits.BusinessObject[0].SetFieldValueAsFloat('Weight',mPlocha*mbo.GetFieldValueAsFloat('X_tloustka_ID.X_FieldSize'));
   mbo.save;
   mbo.free;

 end;
end;

function GetTloustka_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM defrolldata where clsid=''X2BCQHQNGHJOZ41YDZ3AGVFAZ0'' and Code=''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:='Q751000101'
  finally
    mList.Free;
  end;
end;

begin
end.