procedure ImportQuantity(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 mStoreCard_ID, mStoreSubCard_ID:string;
 mSSCBO:TNxCustomBusinessObject;
 i:integer;
 mCode, mTempStr:string;
 mQuantity:Extended;

function AddPrefixToCode(const Code: string): string;
begin
  Result := '06-' + Code;
end;

begin
  mList:=TStringList.create;
  mList.LoadFromFile('d:\abragen\_dataexchange\logisticquantity.csv');
  for i:=0 to mlist.Count-1 do begin
     mTempStr:=mList.strings[i];
     mCode:=NxTrapStr(mTempStr,';');
     mCode:=AddPrefixToCode(mCode);  // Přidání prefixu "71-"
     mQuantity:=NxIBStrToFloat(NxTrapStr(mTempStr,';'));
     if mQuantity<0 then mQuantity:=0;
     if not(NxIsBlank(mCode)) then begin
       mStoreCard_ID:=os.SQLSelectFirstAsString('Select id from storecards where hidden='+Quotedstr('N')+' and code='+Quotedstr(mCode),'');
       if not(NxIsEmptyOID(mStoreCard_ID)) then begin
          mStoreSubCard_ID:=Os.SQLSelectFirstAsString('Select id from storesubcards where storecard_id='+QuotedStr(mStoreCard_ID)+' and store_id='+QuotedStr('2320000101'),'');
          if not(NxIsEmptyOID(mStoreSubCard_ID)) then begin
            mSSCBO:=os.CreateObject(Class_StoreSubCard);
            mSSCBO.load(mStoreSubCard_ID,nil);
            msscbo.SetFieldValueAsFloat('Quantity',mQuantity);
            mSSCBO.save;
            msscbo.Free;
          end else begin
            mSSCBO:=os.CreateObject(Class_StoreSubCard);
            mSSCBO.new;
            mSSCBO.Prefill;
            msscbo.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
            mSSCBO.SetFieldValueAsString('Store_ID','2320000101');
            msscbo.SetFieldValueAsFloat('Quantity',mQuantity);
            mSSCBO.save;
            msscbo.Free;

          end;
       end;
     end;
  end;
  Success := True;
  LogInfoStr := '';
end;

begin
end.
