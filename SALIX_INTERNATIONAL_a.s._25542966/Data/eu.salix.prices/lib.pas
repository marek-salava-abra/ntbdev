procedure  CreatePrices(OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
var
 i,j:integer;
 mStorePrice_ID:String;
 mSMBO, mPriceRow:TNxCustomBusinessObject;
 mAmount, mAmount2:Extended;
 mPriceRows:TNxCustomBusinessMonikerCollection;
 mStorecard_ID:string;
 mStoreCardList,mAmountlist, mAmountList2:TStringList;
begin
        mStoreCardList:=TStringList.Create;
        os.SQLSelect('select storecard_id from storeprices where pricelist_id='+Quotedstr('1000000101'),mStoreCardList);
        for i:=0 to mStoreCardList.count-1 do begin
            mStorecard_ID:=mStoreCardList.strings[i];
            mAmount:=0;
            mAmountlist:=TStringList.Create;
            os.SQLSelect(format('select max(averagestoreprice) from storesubcards where storecard_id=''%s'' ',[mStorecard_ID]),mAmountlist);
            if mAmountlist.count>0 then mAmount:=StrToFloat(mAmountlist.strings[0]);
            mAmountlist.free;
            mAmount2:=0;
            mAmountlist2:=TStringList.Create;
            os.SQLSelect(format('select max((purchaseprice*purchasecurrrate)/purchaserefcurrrate) from storesubcards where storecard_id=''%s'' ',[mStorecard_ID]),mAmountlist2);
            if mAmountlist2.count>0 then mAmount2:=StrToFloat(mAmountlist2.strings[0]);
            mAmountlist.free;
            if (mAmount>0) or (mAmount2>0) then begin
            mStorePrice_ID:=GetPrice_ID(OS, mStoreCard_ID,'1000000101');
            if NxIsEmptyOID(mStorePrice_ID) then begin
             mSMBO:=os.CreateObject(Class_StorePrice);
             mSMBO.New;
             mSMBO.SetFieldValueAsString('StoreCard_id',mStoreCard_ID);
             msmbo.SetFieldValueAsString('PriceList_ID','1000000101');
             mPriceRows:=mSMBO.GetCollectionMonikerForFieldCode(mSMBO.GetFieldCode('PriceRows'));
             mPriceRow:=mPriceRows.AddNewObject;
             mPriceRow.SetFieldValueAsString('Price_ID','2100000101');
             mPriceRow.SetFieldValueAsString('Qunit', mSMBO.GetFieldValueAsString('StoreCard_id.MainUnitCode'));
             mPriceRow.SetFieldValueAsFloat('UnitRate',1);
             mPriceRow.SetFieldValueAsFloat('Amount',mAmount);
             mPriceRow:=mPriceRows.AddNewObject;
             mPriceRow.SetFieldValueAsString('Price_ID','1400000101');
             mPriceRow.SetFieldValueAsString('Qunit', mSMBO.GetFieldValueAsString('StoreCard_id.MainUnitCode'));
             mPriceRow.SetFieldValueAsFloat('UnitRate',1);
             mPriceRow.SetFieldValueAsFloat('Amount',mAmount2);
             mPriceRow:=mPriceRows.AddNewObject;
             mPriceRow.SetFieldValueAsString('Price_ID','5100000101');
             mPriceRow.SetFieldValueAsString('Qunit', mSMBO.GetFieldValueAsString('StoreCard_id.MainUnitCode'));
             mPriceRow.SetFieldValueAsFloat('UnitRate',1);
             mPriceRow.SetFieldValueAsFloat('Amount',mAmount2*3);
             mPriceRow:=mPriceRows.AddNewObject;
             mPriceRow.SetFieldValueAsString('Price_ID','3100000101');
             mPriceRow.SetFieldValueAsString('Qunit', mSMBO.GetFieldValueAsString('StoreCard_id.MainUnitCode'));
             mPriceRow.SetFieldValueAsFloat('UnitRate',1);
             mPriceRow.SetFieldValueAsFloat('Amount',mAmount2*1.5);
             mPriceRow:=mPriceRows.AddNewObject;
             mPriceRow.SetFieldValueAsString('Price_ID','4100000101');
             mPriceRow.SetFieldValueAsString('Qunit', mSMBO.GetFieldValueAsString('StoreCard_id.MainUnitCode'));
             mPriceRow.SetFieldValueAsFloat('UnitRate',1);
             mPriceRow.SetFieldValueAsFloat('Amount',mAmount2*2);
             msmbo.save;
             mSMBO.Free;


            end;
            if not(NxIsEmptyOID(mStorePrice_ID)) then begin
             mSMBO:=os.CreateObject(Class_StorePrice);
             mSMBO.Load(mStorePrice_ID,nil);
             mPriceRows:=mSMBO.GetLoadedCollectionMonikerForFieldCode(mSMBO.GetFieldCode('PriceRows'));
            for j:=0 to mPriceRows.count-1 do begin
            mPriceRow:=mPriceRows.BusinessObject[j];
             //NxShowSimpleMessage(mUnit.GetFieldValueAsString('Price_ID'),mSite);
             if mPriceRow.GetFieldValueAsString('Price_ID')='2100000101' then begin
               //NxShowSimpleMessage(NxSearchReplace(mParRow.ParamByName('price').AsString,'"','',[srAll]),mSite);
               mPriceRow.SetFieldValueAsFloat('Amount',mAmount);
               mPriceRow.save;
             end;
             if mPriceRow.GetFieldValueAsString('Price_ID')='1400000101' then begin
               //NxShowSimpleMessage(NxSearchReplace(mParRow.ParamByName('price').AsString,'"','',[srAll]),mSite);
               mPriceRow.SetFieldValueAsFloat('Amount',mAmount2);
               mPriceRow.save;
             end;
             if mPriceRow.GetFieldValueAsString('Price_ID')='5100000101' then begin
               //NxShowSimpleMessage(NxSearchReplace(mParRow.ParamByName('price').AsString,'"','',[srAll]),mSite);
               mPriceRow.SetFieldValueAsFloat('Amount',mAmount2*3);
               mPriceRow.save;
             end;
             if mPriceRow.GetFieldValueAsString('Price_ID')='3100000101' then begin
               //NxShowSimpleMessage(NxSearchReplace(mParRow.ParamByName('price').AsString,'"','',[srAll]),mSite);
               mPriceRow.SetFieldValueAsFloat('Amount',mAmount2*1.5);
               mPriceRow.save;
             end;
             if mPriceRow.GetFieldValueAsString('Price_ID')='4100000101' then begin
               //NxShowSimpleMessage(NxSearchReplace(mParRow.ParamByName('price').AsString,'"','',[srAll]),mSite);
               mPriceRow.SetFieldValueAsFloat('Amount',mAmount2*2);
               mPriceRow.save;
             end;
            end;
             msmbo.save;
             mSMBO.Free;
           end;
         end;
        end;


  Success := True;
  LogInfoStr := '';
end;

function GetPrice_ID(AOS : TNxCustomObjectSpace; AStoreCard_ID, aPriceList_ID : string) : string;
const
  cSQL = 'SELECT ID FROM StorePrices WHERE StoreCard_ID=''%s'' and Pricelist_ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [AStoreCard_ID,aPriceList_ID]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

begin
end.