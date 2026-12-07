uses '.fce';

procedure GenerateKL(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
Var
 mStoreCardList:TStringList;
 mQuantity, mLowLimitQ, mMinPLMQ,mResQ, mQuantityKL:Extended;
 i:integer;
 mMessage:string;
begin
  mMessage:='';
  mStoreCardList:=TStringList.Create;
  OS.SQLSelect('select storecard_id from SPMNorms', mStoreCardList);
  if mStoreCardList.count>0 then begin
   for i:=0 to mStoreCardList.count-1 do begin
    mQuantity:=os.SQLSelectFirstAsExtended('Select sum(quantity-bookedquantity) from storesubcards where storecard_id='+Quotedstr(mStoreCardList.strings[i])+
                                           ' and store_id in (''1200000101'') ',0);
    mLowLimitQ:=os.SQLSelectFirstAsExtended('Select sum(lowlimitquantity) from storesubcards where storecard_id='+Quotedstr(mStoreCardList.strings[i])+
                                           ' and store_id in (''1200000101'') ',0);
    mMinPLMQ:=os.SQLSelectFirstAsExtended('Select sum(X_MinProduce) from storesubcards where storecard_id='+Quotedstr(mStoreCardList.strings[i])+
                                           ' and store_id in (''1200000101'',''1000000101'') ',0);
    mQuantityKL:=os.SQLSelectFirstAsExtended('select sum(sa2.quantity-sa2.QuantityProduced) from spmassemblylists sa left join spmassemblylists2 sa2 on sa.id=sa2.parent_id '+
                                             'where sa2.storecard_id='+Quotedstr(mStoreCardList.strings[i])+' and sa.status=0 ',0);
    mResQ:=mLowLimitQ-mQuantity;
    if mResQ>mQuantityKL then begin
        mMessage:=mMessage+#13#10+'Storecard_ID: '+mStoreCardList.strings[i]+' mQuantity: '+FloatToStr(mQuantity)+' mLowLimitQ: '+FloatToStr(mLowLimitQ)+
                      ' mMinPLMQ: '+FloatToStr(mMinPLMQ)+' mQuantity: '+FloatToStr(mQuantityKL)+' mResQ: '+FloatToStr(mResQ);
        mMessage:=mMessage+#13#10+'Množství mResQ '+FloatToStr(mResQ)+' je větší než množství ve výrobě mQuantityKL '+FloatToStr(mQuantityKL);
        if mMinPLMQ>0 then begin
          if (mResQ-mQuantityKL)>=mMinPLMQ then begin
           GeneratePLM(OS,mStoreCardList.strings[i],(mResQ-mQuantityKL),2,'Automat - 2');
          end else begin
           GeneratePLM(OS,mStoreCardList.strings[i],mMinPLMQ,2,'Automat');
          end;
        end;
    end;
   end;
  end;
  Success := True;
  LogInfoStr := ''+mMessage;
end;

begin
end.