procedure  CheckCSV(OS: TNxCustomObjectSpace; var ProcessContinue: Boolean; Directory: string; FileName: string);
var
 mList, mMailList:TStringList;
 i:Integer;
 mSSCBO, mMailBO:TNxCustomBusinessObject;
 mCode, mStoreCode, mStoreCard_ID, mSSC_ID, mStore_ID, mTempStr:string;
 mQuantity:Extended;
begin
  mList:=TStringList.create;
  mList.LoadFromFile(Directory + '\' + FileName);
  os.SQLExecute('Update StoreSubCards Set Quantity=0 where not(Store_ID=''#000000001'') ');
  if mlist.Count>0 then begin
    for i:=0 to mlist.count-1 do begin
      mTempStr:=NxSearchReplace(mList.Strings[i],'"','',[srAll]);
      mCode:=NxTrapStr(mTempStr,';');
      mStoreCode:=NxTrapStr(mTempStr,';');
      mQuantity:=NxIBStrToFloat(NxTrapStr(mTempStr,';'));
      mStoreCard_ID:=GetStoreCard_ID(OS,mCode);
      mStore_ID:=GetStore_ID(OS,mStoreCode);
      if not(NxIsEmptyOID(mStoreCard_ID)) then begin
         mSSC_ID:=GetStoreSubCard_ID(OS, mStoreCard_ID, mStore_ID);
         mSSCBO:=os.CreateObject(Class_StoreSubCard);
         if NxIsEmptyOID(mSSC_ID) then begin
           mSSCBO.New;
           mSSCBO.Prefill;
           mSSCBO.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
           mSSCBO.SetFieldValueAsString('Store_ID',mStore_ID);
           mSSCBO.SetFieldValueAsFloat('Quantity',mQuantity);
         end else begin
           mSSCBO.Load(mSSC_ID,nil);
           mSSCBO.SetFieldValueAsFloat('Quantity',mQuantity);
         end;
         mSSCBO.save;
         mSSCBO.Free;
      end;
    end;
  end;
  mList.free;
  ProcessContinue := True;

end;

function GetstoreCardCategory_ID(AOS : TNxCustomObjectSpace; aCode : string) : String;
const
  cSQL = 'SELECT id FROM StoreCardCategories WHERE Code=''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

procedure  CheckXML(OS: TNxCustomObjectSpace; var ProcessContinue: Boolean; Directory: string; FileName: string);
var
 mXMLHead:TNxScriptingXMLWrapper;
 i,j,k:integer;
 mStoreCard, mUnit:TNxCustomBusinessObject;
 mUnits:TNxCustomBusinessMonikerCollection;
 mStoreCard_ID:String;
begin
  mXMLHead := TNxScriptingXMLWrapper.Create;
  mXMLHead.loadFromFile(Directory + '\' + FileName);
  for i:=0 to mXMLHead.getElementsCountInArray('StoreCard')-1 do begin
   mSTorecard_ID:=GetStoreCard_ID(OS,mXMLHead.getElementAsString('StoreCard['+inttostr(i)+'].code'));
  if (NxIsEmptyOID(mStoreCard_ID)) then begin
     mStoreCard:=os.CreateObject(Class_StoreCard);
     mStoreCard.New;
     mStoreCard.Prefill;
     mStoreCard.SetFieldValueAsString('Code',mXMLHead.getElementAsString('StoreCard['+inttostr(i)+'].code'));
     mStoreCard.SetFieldValueAsString('Name',mXMLHead.getElementAsString('StoreCard['+inttostr(i)+'].Name'));
     mStoreCard.SetFieldValueAsString('VatRate_ID',mXMLHead.getElementAsString('StoreCard['+inttostr(i)+'].VatRate'));
     mStoreCard.SetFieldValueAsString('StoreCardCategory_ID',GetstoreCardCategory_ID(os,mXMLHead.getElementAsString('StoreCard['+inttostr(i)+'].Category_Code')));
     mUnits:=mStoreCard.GetLoadedCollectionMonikerForFieldCode(mStoreCard.GetfieldCode('StoreUnits'));
     mUnits.BusinessObject[0].MarkForDelete;
     for j:=0 to mXMLHead.getElementsCountInArray('StoreCard['+inttostr(i)+'].Units.Unit')-1 do begin
       mUnit:=mUnits.AddNewObject;
       mUnit.SetFieldValueAsString('Code',mXMLHead.getElementAsString('StoreCard['+inttostr(i)+'].Units.Unit['+IntToStr(j)+'].Code'));
       mUnit.SetFieldValueAsString('EAN',mXMLHead.getElementAsString('StoreCard['+inttostr(i)+'].Units.Unit['+IntToStr(j)+'].EAN'));
       mUnit.SetFieldValueAsFloat('UnitRate',NxIBStrToFloat(mXMLHead.getElementAsString('StoreCard['+inttostr(i)+'].Units.Unit['+IntToStr(j)+'].UnitRate')));
       mUnit.SetFieldValueAsFloat('Weight',NxIBStrToFloat(mXMLHead.getElementAsString('StoreCard['+inttostr(i)+'].Units.Unit['+IntToStr(j)+'].Weight')));
       mUnit.SetFieldValueAsInteger('WeightUnit',Trunc(NxIBStrToFloat(mXMLHead.getElementAsString('StoreCard['+inttostr(i)+'].Units.Unit['+IntToStr(j)+'].WeightUnit'))));
       mUnit.SetFieldValueAsFloat('Width',NxIBStrToFloat(mXMLHead.getElementAsString('StoreCard['+inttostr(i)+'].Units.Unit['+IntToStr(j)+'].Width')));
       mUnit.SetFieldValueAsFloat('Height',NxIBStrToFloat(mXMLHead.getElementAsString('StoreCard['+inttostr(i)+'].Units.Unit['+IntToStr(j)+'].Height')));
       mUnit.SetFieldValueAsFloat('Depth',NxIBStrToFloat(mXMLHead.getElementAsString('StoreCard['+inttostr(i)+'].Units.Unit['+IntToStr(j)+'].Depth')));
       mUnit.SetFieldValueAsInteger('SizeUnit',Trunc(NxIBStrToFloat(mXMLHead.getElementAsString('StoreCard['+inttostr(i)+'].Units.Unit['+IntToStr(j)+'].SizeUnit'))));
     end;
     mStoreCard.SetFieldValueAsString('MainUnitCode',mXMLHead.getElementAsString('StoreCard['+inttostr(i)+'].MainUnitCode'));
     mStoreCard.save;
     mstorecard.free;
     end;
  end;

  ProcessContinue := True;

end;

function GetStore_ID(AOS : TNxCustomObjectSpace; aCode : string) : String;
const
  cSQL = 'SELECT id FROM Stores WHERE Code=''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;



function GetStoreCard_ID(AOS : TNxCustomObjectSpace; aCode : string) : String;
const
  cSQL = 'SELECT id FROM StoreCards WHERE Code=''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;


function GetStoreSubCard_ID(AOS : TNxCustomObjectSpace; aStoreCard_ID, aStore_ID : string) : String;
const
  cSQL = 'SELECT id FROM StoreSubCards WHERE StoreCard_ID=''%s'' and Store_ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [aStoreCard_ID, aStore_ID]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;



begin
end.