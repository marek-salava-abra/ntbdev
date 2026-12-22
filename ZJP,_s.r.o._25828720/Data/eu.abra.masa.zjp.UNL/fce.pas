Function GetOrCreateStoreCard_ID(var AOS:TNxCustomObjectSpace; aName, aJakost, aHmotnost, aTloustka,aVyska,aSirka, aPocetOhyb:string):string;
var
 mBO, mUnitBO:TNxCustomBusinessObject;
 mStoreCard_ID:String;
 mUnits:TNxCustomBusinessMonikerCollection;
begin
 mStoreCard_ID:=GetStoreCard_ID(AOS,'T'+aTloustka+'_'+aJakost+'_'+aName, aJakost);
 if NxIsEmptyOID(mStoreCard_ID) then begin
   mBO:=AOS.CreateObject(class_StoreCard);
   mBO.New;
   mBO.Prefill;
   mBO.SetFieldValueAsString('Code',GetCode(AOS));
   mBO.SetFieldValueAsString('Name','T'+aTloustka+'_'+aJakost+'_'+aName);
   mBO.SetFieldValueAsString('StoreCardCategory_ID','4001000000');
   mBO.SetFieldValueAsString('VatRate_ID','02100X0000');
   mbo.SetFieldValueAsString('X_Jakost',aJakost);
   mBO.SetFieldValueAsString('X_Tloustka', aTloustka);
   mBO.SetFieldValueAsBoolean('IsProduct',True);
   mBO.SetFieldValueAsBoolean('UseOutOfStockDelivery',true);
   mbo.SetFieldValueAsInteger('OutOfStockDelivery',0);
   mBO.SetFieldValueAsString('StoreAssortmentGroup_ID','7AM0000101');
   mUnits:=mBO.GetLoadedCollectionMonikerForFieldCode(mbo.Getfieldcode('StoreUnits'));
   mUnitBO:=mUnits.BusinessObject[0];
   mUnitBO.SetFieldValueAsFloat('Weight',NxIBStrToFloat(aHmotnost));
   mUnitBO.SetFieldValueAsInteger('SizeUnit',3);
   mUnitBO.SetFieldValueAsFloat('Height',NxIBStrToFloat(aVyska));
   mUnitBO.SetFieldValueAsFloat('Width',NxIBStrToFloat(aSirka));
   mUnitBO.SetFieldValueAsFloat('Depth',NxIBStrToFloat(aTloustka));
   mBO.Save;
   mStoreCard_ID:=mBO.OID;
   mBO.Free;
 end;
 Result:=mStoreCard_ID;
end;


Function GetCode (AOS:TNxCustomObjectSpace;):string;
var
 mList:TStringList;
 mNumPart:string;
begin
  Result:='9000001';
  mList:=TStringList.Create;
  AOS.SQLSelect('Select max(code) from StoreCards where code like ''9______'' ',mList);
  if NxIBStrToFloat(mlist.strings[0])>0 then begin
   Result:=FloatToStr(NxIBStrToFloat(mlist.strings[0])+1);
  end;
end;


function GetStoreCard_ID(AOS : TNxCustomObjectSpace; aName, aJakost: string) : string;
const
  cSQL = 'SELECT sc.ID FROM StoreCards sc WHERE sc.Name=''%s'' and sc.X_jakost=''%s'' and sc.Code like ''9______'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    //NxShowSimpleMessage(Format(cSQL, [aCategory, aJakost, aTloustka]),nil);
    AOS.SQLSelect(Format(cSQL, [aName, aJakost]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetSazba(AOS : TNxCustomObjectSpace; aCode:string) : extended;
const
  cSQL = 'SELECT X_Price FROM Defrolldata WHERE Code=''%s'' and clsid=''JSWAFS4C0L54B4R554IJDARA54'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    //NxShowSimpleMessage(Format(cSQL, [aCategory, aJakost, aTloustka]),nil);
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := NxIbStrToFloat(mList.Strings[0])
      else Result:=0
  finally
    mList.Free;
  end;
end;

function GetMarze(AOS : TNxCustomObjectSpace; aCode:string) : extended;
const
  cSQL = 'SELECT X_Margin FROM Defrolldata WHERE Code=''%s'' and clsid=''JSWAFS4C0L54B4R554IJDARA54'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    //NxShowSimpleMessage(Format(cSQL, [aCategory, aJakost, aTloustka]),nil);
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := NxIbStrToFloat(mList.Strings[0])
      else Result:=0
  finally
    mList.Free;
  end;
end;


begin
end.