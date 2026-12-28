procedure CLL(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList, mSubList:TStringList;
 i, j:integer;
 mStoreSubCardBO:TNxCustomBusinessObject;
 mQuantity:Extended;
 mDate:string;
begin
  for j:=1 to 5 do begin
    if j=1 then mDate:=inttostr(trunc(Date-28));
    if j=2 then mDate:=inttostr(trunc(Date-42));
    if j=3 then mDate:=inttostr(trunc(Date-90));
    if j=4 then mDate:=inttostr(trunc(Date-28));
    if j=5 then mDate:=inttostr(trunc(Date-28));
    mList:=TStringList.Create;
     OS.SQLSelect(Format('Select id from storecards where X_Category=%s and hidden=''N'' ',[IntToStr(j)]),mList);
     for i:=0 to mList.Count-1 do begin
       mSubList:=TStringList.Create;
       OS.SQLSelect(Format('Select id from StoreSubCards where StoreCard_ID=''%s'' and Store_ID=''%s'' ',[mList.Strings[i],'1410000101']),mSubList);
       mQuantity:=scrGetQuantity(OS,mList.Strings[i], '2000000101',mdate);
       mQuantity:=mQuantity+scrGetQuantity(OS,mList.Strings[i], '1410000101',mdate);
       if (mSubList.count>0) and (mQuantity>-1) then begin
          mStoreSubCardBO:=OS.CreateObject(Class_StoreSubCard);
          mStoreSubCardBO.Load(mSubList.Strings[0],nil);

          if j=1 then mQuantity:=mQuantity*(10/28);
          if j=2 then mQuantity:=mQuantity*(20/42);
          if j=3 then mQuantity:=mQuantity*(42/90);
          if j=4 then mQuantity:=mQuantity*(7/28);
          //if j=5 then mQuantity:=mQuantity*(10/28);
          if j=5 then mQuantity:=0;
          mQuantity:=NxRoundByValue(mQuantity,ctArithmetic,1);
          mStoreSubCardBO.SetFieldValueAsFloat('LowLimitQuantity',mQuantity);
          mStoreSubCardBO.Save;
          mStoreSubCardBO.Free;

       end;
       mSubList.free;
     end;
    mList.free;
  end;
  Success := True;
  LogInfoStr := '';
end;

function scrGetQuantity(AOS : TNxCustomObjectSpace;var aStoreCard_ID,aStore_ID, aDateString : string) : double;
const
  cSQL = 'Select sum(sd2.Quantity) from StoreDocuments2 sd2 left join storedocuments sd on sd.id=SD2.parent_id where sd2.storecard_id=''%s'' and sd2.store_id=''%s'' and (sd.documenttype=''21'') and sd.docdate$date>=%s and sd2.X_DontCount=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    //NxShowSimpleMessage(Format(cSQL, [aStoreCard_ID, aStore_ID, aDateString]),nil);
    AOS.SQLSelect(Format(cSQL, [aStoreCard_ID, aStore_ID, aDateString]), mList);
    if mList.Count > 0 then
      Result := strtofloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

begin
end.