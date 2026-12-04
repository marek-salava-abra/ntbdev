procedure ClearParams(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 i:integer;
 mStoreCardBO:TNxCustomBusinessObject;
 mDate:string;
 mMessage:String;
begin
  mDate:=IntToStr(Trunc(Date));
  mList:=TStringList.create;
  mMessage:='';
  OS.SQLSelect('select id from storecards where X_Public=''A'' and X_Public_ValidTill='+mDate ,mList);
  if mlist.Count>0 then begin
    for i:=0 to mList.count-1 do begin
      try
        mStoreCardBO:=OS.CreateObject(Class_StoreCard);
        mStoreCardBO.Load(mlist.Strings[i],nil);
        mStoreCardBO.SetFieldValueAsBoolean('X_Public',false);
        //mStoreCardBO.SetFieldValueAsDateTime('X_Public_ValidTill',0);
        mStoreCardBO.save;
        mStoreCardBO.Free;
      except
        mMessage:=mMessage+#13#10+ExceptionMessage;
      end;
    end;
    mMessage:=mMessage+#13#10+'Příznak Veřejné odstraněn z '+IntToStr(mlist.count)+' karet';
  end;
  mList.Clear;
  OS.SQLSelect('select id from storecards where X_HomePage=''A'' and X_HomePage_ValidTill='+mDate ,mList);
  if mlist.Count>0 then begin
    for i:=0 to mList.count-1 do begin
      try
        mStoreCardBO:=OS.CreateObject(Class_StoreCard);
        mStoreCardBO.Load(mlist.Strings[i],nil);
        mStoreCardBO.SetFieldValueAsBoolean('X_Homepage',false);
        //mStoreCardBO.SetFieldValueAsDateTime('X_HomePage_ValidTill',0);
        mStoreCardBO.save;
        mStoreCardBO.Free;
      except
        mMessage:=mMessage+#13#10+ExceptionMessage;
      end;
    end;
    mMessage:=mMessage+#13#10+'Příznak Homepage odstraněn z '+IntToStr(mlist.count)+' karet';
  end;
  mList.Clear;
  OS.SQLSelect('select id from storecards where X_SellOut=''A'' and X_SellOut_ValidTill='+mDate ,mList);
  if mlist.Count>0 then begin
    for i:=0 to mList.count-1 do begin
      try
        mStoreCardBO:=OS.CreateObject(Class_StoreCard);
        mStoreCardBO.Load(mlist.Strings[i],nil);
        mStoreCardBO.SetFieldValueAsBoolean('X_SellOut',false);
        //mStoreCardBO.SetFieldValueAsDateTime('X_SellOut_ValidTill',0);
        mStoreCardBO.save;
        mStoreCardBO.Free;
      except
        mMessage:=mMessage+#13#10+ExceptionMessage;
      end;
    end;
    mMessage:=mMessage+#13#10+'Příznak Výprodej odstraněn z '+IntToStr(mlist.count)+' karet';
  end;
  mList.Clear;
  OS.SQLSelect('select id from storecards where X_New=''A'' and X_New_ValidTill='+mDate ,mList);
  if mlist.Count>0 then begin
    for i:=0 to mList.count-1 do begin
      try
        mStoreCardBO:=OS.CreateObject(Class_StoreCard);
        mStoreCardBO.Load(mlist.Strings[i],nil);
        mStoreCardBO.SetFieldValueAsBoolean('X_New',false);
        //mStoreCardBO.SetFieldValueAsDateTime('X_New_ValidTill',0);
        mStoreCardBO.save;
        mStoreCardBO.Free;
      except
        mMessage:=mMessage+#13#10+ExceptionMessage;
      end;
    end;
    mMessage:=mMessage+#13#10+'Příznak Novinka odstraněn z '+IntToStr(mlist.count)+' karet';
  end;
  mList.Clear;
  OS.SQLSelect('select id from storecards where X_SHOWPRICE_ANONYMOUS_USERS=''A'' and X_ShowPrice_ValidTill='+mDate ,mList);
  if mlist.Count>0 then begin
    for i:=0 to mList.count-1 do begin
      try
        mStoreCardBO:=OS.CreateObject(Class_StoreCard);
        mStoreCardBO.Load(mlist.Strings[i],nil);
        mStoreCardBO.SetFieldValueAsBoolean('X_SHOWPRICE_ANONYMOUS_USERS',false);
        //mStoreCardBO.SetFieldValueAsDateTime('X_ShowPrice_ValidTill',0);
        mStoreCardBO.save;
        mStoreCardBO.Free;
      except
        mMessage:=mMessage+#13#10+ExceptionMessage;
      end;
    end;
    mMessage:=mMessage+#13#10+'Příznak Ukázat cenu neregistrovanému uživateli odstraněn z '+IntToStr(mlist.count)+' karet';
  end;
  mList.Clear;
  OS.SQLSelect('select id from storecards where X_Poradi_ValidTill='+mDate ,mList);
  if mlist.Count>0 then begin
    for i:=0 to mList.count-1 do begin
      try
        mStoreCardBO:=OS.CreateObject(Class_StoreCard);
        mStoreCardBO.Load(mlist.Strings[i],nil);
        mStoreCardBO.SetFieldValueAsInteger('X_Poradi',mStoreCardBO.GetFieldValueAsInteger('X_Poradi_DefaultValue'));
        //mStoreCardBO.SetFieldValueAsDateTime('X_Poradi_ValidTill',0);
        mStoreCardBO.save;
        mStoreCardBO.Free;
      except
        mMessage:=mMessage+#13#10+ExceptionMessage;
      end;
    end;
    mMessage:=mMessage+#13#10+'Příznak Výchozí pořadí nastaven na '+IntToStr(mlist.count)+' kartách';
  end;
  mList.Clear;
  OS.SQLSelect('select id from storecards where X_Action_left_ValidTill='+mDate ,mList);
  if mlist.Count>0 then begin
    for i:=0 to mList.count-1 do begin
      try
        mStoreCardBO:=OS.CreateObject(Class_StoreCard);
        mStoreCardBO.Load(mlist.Strings[i],nil);
        mStoreCardBO.SetFieldValueAsString('X_ACTION_LEFT_ID','');
        //mStoreCardBO.SetFieldValueAsDateTime('X_Action_left_ValidTill',0);
        mStoreCardBO.save;
        mStoreCardBO.Free;
      except
        mMessage:=mMessage+#13#10+ExceptionMessage;
      end;
    end;
    mMessage:=mMessage+#13#10+'Příznak Akce levá vynulován na '+IntToStr(mlist.count)+' kartách';
  end;
  mList.Clear;
  OS.SQLSelect('select id from storecards where X_Note_Action_ValidTill='+mDate ,mList);
  if mlist.Count>0 then begin
    for i:=0 to mList.count-1 do begin
      try
        mStoreCardBO:=OS.CreateObject(Class_StoreCard);
        mStoreCardBO.Load(mlist.Strings[i],nil);
        mStoreCardBO.SetFieldValueAsString('X_NOTE_ACTION','');
        //mStoreCardBO.SetFieldValueAsDateTime('X_Note_Action_ValidTill',0);
        mStoreCardBO.save;
        mStoreCardBO.Free;
      except
        mMessage:=mMessage+#13#10+ExceptionMessage;
      end;
    end;
    mMessage:=mMessage+#13#10+'Příznak Poznámka k akci vynulován na '+IntToStr(mlist.count)+' kartách';
  end;
  mList.Clear;
  OS.SQLSelect('select id from storecards where X_BonusForStoreCard_ValidTill='+mDate ,mList);
  if mlist.Count>0 then begin
    for i:=0 to mList.count-1 do begin
      try
        mStoreCardBO:=OS.CreateObject(Class_StoreCard);
        mStoreCardBO.Load(mlist.Strings[i],nil);
        mStoreCardBO.SetFieldValueAsString('X_BONUSFORSTORECARD_ID','');
        //mStoreCardBO.SetFieldValueAsDateTime('X_BonusForStoreCard_ValidTill',0);
        mStoreCardBO.save;
        mStoreCardBO.Free;
      except
        mMessage:=mMessage+#13#10+ExceptionMessage;
      end;
    end;
    mMessage:=mMessage+#13#10+'Příznak Skladové karta bonusu vynulován na '+IntToStr(mlist.count)+' kartách';
  end;
  Success := True;
  LogInfoStr := ''+mMessage;
end;

procedure ClearSellOut(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 i:integer;
 mStoreCardBO:TNxCustomBusinessObject;
 mDate:string;
 mMessage:String;
begin
  mDate:=IntToStr(Trunc(Date));
  mList:=TStringList.create;
  mMessage:='';
  OS.SQLSelect('select sc.id from storecards sc '+
               'left join storesubcards ssc on sc.id=ssc.storecard_id '+
               'where sc.X_SellOut=''A'' and ssc.store_id=''6510000101'' and ssc.quantity-ssc.bookedquantity<=0',mList);
  if mlist.Count>0 then begin
    for i:=0 to mList.count-1 do begin
      try
        mStoreCardBO:=OS.CreateObject(Class_StoreCard);
        mStoreCardBO.Load(mlist.Strings[i],nil);
        mStoreCardBO.SetFieldValueAsBoolean('X_SellOut',false);
        mStoreCardBO.SetFieldValueAsDateTime('X_SellOut_ValidTill',0);
        mStoreCardBO.save;
        mStoreCardBO.Free;
      except
        mMessage:=mMessage+#13#10+ExceptionMessage;
      end;
    end;
    mMessage:=mMessage+#13#10+'Příznak Výprodej odstraněn z '+IntToStr(mlist.count)+' karet';
  end;
  Success := True;
  LogInfoStr := ''+mMessage;
end;
begin
end.