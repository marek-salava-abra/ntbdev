uses 'eu.abra.imports2.progress', 'eu.abra.imports2.fce';

Procedure ImportFile(aFileName:String;AOS:TNxCustomObjectSpace; mSite:TSiteForm);
var
 mXMLHead:TNxScriptingXMLWrapper;
 i,j,k:integer;
 mStoreCard, mUnit:TNxCustomBusinessObject;
 mUnits:TNxCustomBusinessMonikerCollection;
 mStoreCard_ID:String;
begin
  mXMLHead := TNxScriptingXMLWrapper.Create;
  mXMLHead.loadFromFile(aFilename);
  if mXMLHead.getElementsCountInArray('StoreCard')=0 then begin
    NxShowSimpleMessage('Chybný soubor',mSite);
    exit;
  end;
  ProgressInit(mSite, 'Import karet...', mXMLHead.getElementsCountInArray('StoreCard'));
  for i:=0 to mXMLHead.getElementsCountInArray('StoreCard')-1 do begin
   mSTorecard_ID:=GetStoreCard_ID(AOS,mXMLHead.getElementAsString('StoreCard['+inttostr(i)+'].code'));
     {if not(NxIsEmptyOID(mStoreCard_ID)) then begin
     mStoreCard:=aos.CreateObject(Class_StoreCard);
     mStoreCard.load(mStoreCard_ID,nil);
     mStoreCard.save;
     mstorecard.free;
     end; }
     if (NxIsEmptyOID(mStoreCard_ID)) then begin
     mStoreCard:=aos.CreateObject(Class_StoreCard);
     mStoreCard.New;
     mStoreCard.Prefill;
     mStoreCard.SetFieldValueAsString('Code',mXMLHead.getElementAsString('StoreCard['+inttostr(i)+'].code'));
     mStoreCard.SetFieldValueAsString('Name',mXMLHead.getElementAsString('StoreCard['+inttostr(i)+'].Name'));
     mStoreCard.SetFieldValueAsString('VatRate_ID',mXMLHead.getElementAsString('StoreCard['+inttostr(i)+'].VatRate'));
     mStoreCard.SetFieldValueAsString('StoreCardCategory_ID',GetstoreCardCategory_ID(aos,mXMLHead.getElementAsString('StoreCard['+inttostr(i)+'].Category_Code')));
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
     ProgressSetPos(i+1);
  end;
    ProgressDispose();

end;

begin
end.