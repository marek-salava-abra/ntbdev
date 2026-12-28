{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mStorePrice:Extended;
 mDL_ID:string;
begin
  if self.GetFieldValueAsInteger('RowType')=3 then begin
   mDL_ID:=GetDLP(self.ObjectSpace,self.GetFieldValueAsString('Parent_ID'),self.oid);
   if NxIsEmptyOID(mDL_ID) then begin
   if not(self.GetFieldValueAsFloat('StoreCard_ID.UsualGrossProfit')=-77) then begin
    mStorePrice:=GetASP(self.ObjectSpace,self.GetFieldValueAsString('StoreCard_ID'),self.GetFieldValueAsString('Store_ID'));
    if (mStorePrice*((100+self.GetFieldValueAsFloat('StoreCard_ID.UsualGrossProfit'))/100))>(self.GetFieldValueAsFloat('LocalTAmountWithoutVAT')/(self.GetFieldValueAsFloat('Quantity')/self.GetFieldValueAsFloat('UnitRate'))) then begin
      self.AddValidateError(self.GetFieldCode('UnitPrice'),'Prodejní cena by negenerovala profit pro firmu.');
      AResult:=False;
    end;
   end;
   end;
  end;
end;


function GetASP(AOS : TNxCustomObjectSpace; aStoreCard_ID, aStore_ID : string) : Extended;
const
  cSQL = 'SELECT sum(PurchasePrice*PurchaseCurrRate) FROM StoreSubCards WHERE StoreCard_ID=''%s'' and Store_ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aStoreCard_ID, aStore_ID]), mList);
    if mList.Count > 0 then
      Result := NxIBStrToFloat(mList.Strings[0])
      else Result:=0
  finally
    mList.Free;
  end;
end;

function GetDLP(AOS : TNxCustomObjectSpace; aHead_ID, aID : string) : String;
const
  cSQL = 'SELECT ID FROM StoreDocuments2 WHERE Provide_ID=''%s'' and ProvideRow_ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aHead_ID, aID]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0])
      else Result:=''
  finally
    mList.Free;
  end;
end;

begin
end.