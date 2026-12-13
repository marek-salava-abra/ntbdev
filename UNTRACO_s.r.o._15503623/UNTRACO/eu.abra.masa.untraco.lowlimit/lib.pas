


procedure SetLowLimit (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
const
 cSQLOut = 'SELECT SUM(sd2.Quantity/sd2.unitrate) FROM StoreDocuments2 sd2 ' +
         'LEFT JOIN StoreDocuments sd ON sd.id = sd2.parent_id ' +
         'WHERE sd2.storecard_id = ''%s'' ' +
         'AND sd2.store_id = ''%s'' AND (sd.documenttype = ''21'' or sd.documenttype = ''22'') ' +
         'AND sd.docdate$date >= %s';
 cSQLIn = 'SELECT SUM(-1*(sd2.Quantity/sd2.unitrate)) FROM StoreDocuments2 sd2 ' +
         'LEFT JOIN StoreDocuments sd ON sd.id = sd2.parent_id ' +
         'WHERE sd2.storecard_id = ''%s'' ' +
         'AND sd2.store_id = ''%s'' AND (sd.documenttype = ''23'') ' +
         'AND sd.docdate$date >= %s';
 cCardsWithOwnLimits = 'select ID from StoreCards where X_DaysLowLimit > 0 or X_DaysHighLimit > 0';

var
 mSClist, mStoreList, mLogs, mExportCSV:TStringList;
 i,j:integer;
 mDaysBefore, mStoreDaysLow, mStoreDaysHigh, mDaysLow, mDaysHigh: Integer;
 mQuantityOut, mQuantityIn, mKarton, mUnitRate:Extended;
 mDailyQuantity, mLowLimit, mHighLimit: Extended;
 mHorizontalSplitter, mSubCardFilter: string;
 mSSCBO, mStoreBO:TNxCustomBusinessObject;

begin
  mHorizontalSplitter:=GetHorizontalSplitter(50);
  mLogs:=TStringList.Create;
  mSClist:=TStringList.Create;
  mStoreList:=TStringList.Create;
  mExportCSV:=TStringList.Create;
  OS.SQLSelect('select s.ID from Stores s where s.Hidden = ''N'' and s.X_DaysBefore > 0 ' +
    'and (s.X_DaysLowLimit > 0 or exists (select 1 from StoreSubCards sc ' +
    'where sc.Store_ID = s.ID and sc.StoreCard_ID in (' + cCardsWithOwnLimits + ')))', mStoreList);
  mLogs.add(mHorizontalSplitter);
  mLogs.add(DateTimeToStr(Now)+' začátek');
  mlogs.add(mHorizontalSplitter);
  mExportCSV.add('kód;název;spotřeba 365;denní;v kartonu;spodní limit;horní limit');
  if mStoreList.count>0 then begin
    mStoreBO:=OS.CreateObject(Class_Store);
    mLogs.add(DateTimeToStr(Now)+' Počet skladů s nastavenými údaji: '+IntToStr(mStoreList.count));
    for i:=0 to mStoreList.count-1 do begin
      mStoreBO.load(mStoreList.Strings[i],nil);
      mDaysBefore := mStoreBO.GetFieldValueAsInteger('X_DaysBefore');
      mStoreDaysLow := mStoreBO.GetFieldValueAsInteger('X_DaysLowLimit');
      mStoreDaysHigh := mStoreBO.GetFieldValueAsInteger('X_DaysHighLimit');
      mSubCardFilter := ' where Store_ID = ' + QuotedStr(mStoreBO.OID);
      if mStoreDaysLow <= 0 then
        mSubCardFilter := mSubCardFilter + ' and StoreCard_ID in (' + cCardsWithOwnLimits + ')';
      mLogs.add(mHorizontalSplitter);
      mlogs.Add(DateTimeToStr(now)+' sklad: '+mStoreBO.GetFieldValueAsString('Name'));
      mLogs.add(mHorizontalSplitter);
      mSClist.Clear;
      mLogs.add(DateTimeToStr(Now)+' vyčistíme spodní a horní limity');
      OS.SQLExecute('Update StoreSubCards set LowLimitQuantity = 0, HighLimitQuantity = 0' + mSubCardFilter);
      mLogs.add(DateTimeToStr(Now)+' konec čištění');
      OS.SQLSelect('Select ID from StoreSubCards' + mSubCardFilter, mSClist);
      if mSClist.count>0 then begin
        mLogs.add(mHorizontalSplitter);
        mLogs.add(DateTimeToStr(Now)+' Počet karet: '+IntToStr(mSClist.count));
        mLogs.add(mHorizontalSplitter);
        mSSCBO:=OS.CreateObject(Class_StoreSubCard);
        for j:=0 to mSClist.Count-1 do begin
          mSSCBO.Load(mSClist.strings[j],nil);
          mDaysLow := mSSCBO.GetFieldValueAsInteger('StoreCard_ID.X_DaysLowLimit');
          if mDaysLow <= 0 then
            mDaysLow := mStoreDaysLow;
          mDaysHigh := mSSCBO.GetFieldValueAsInteger('StoreCard_ID.X_DaysHighLimit');
          if mDaysHigh <= 0 then
            mDaysHigh := mStoreDaysHigh;

          mQuantityOut:=OS.SQLSelectFirstAsExtended(format(cSQLOut,[mSSCBO.GetFieldValueAsString('StoreCard_ID'),mStoreBO.OID,NxFloatToIBStr(date-mDaysBefore)]),0);
          mQuantityIn:=OS.SQLSelectFirstAsExtended(format(cSQLIn,[mSSCBO.GetFieldValueAsString('StoreCard_ID'),mStoreBO.OID,NxFloatToIBStr(date-mDaysBefore)]),0);
          mKarton:=NxIBStrToFloat(NxEvalObjectExprAsString(mSSCBO,'NxStoreUnitValueByCode('+Quotedstr(mSSCBO.GetFieldValueAsString('StoreCard_ID'))+
                                                   ','+Quotedstr('krt')+','+QuotedStr('UnitRate')+')'))/mSSCBO.GetFieldValueAsFloat('StoreCard_ID.MainUnitRate');
          mUnitRate:=mSSCBO.GetFieldValueAsFloat('StoreCard_ID.MainUnitRate');
          mDailyQuantity := mUnitRate * (mQuantityIn + mQuantityOut) / mDaysBefore;
          mLowLimit := NxRoundByValue(mDailyQuantity * mDaysLow, ctUp, 1);
          mHighLimit := NxRoundByValue(mDailyQuantity * mDaysHigh, ctUp, 1);
          mLogs.add(mSSCBO.GetFieldValueAsString('StoreCard_ID.code')+chr(9)+FloatToStr((mQuantityIn+mQuantityOut))+chr(9)+FloatToStr(mKarton));
          mExportCSV.add(mSSCBO.GetFieldValueAsString('StoreCard_ID.code')+';'+
                         mSSCBO.GetFieldValueAsString('StoreCard_ID.Name')+';'+
                         FloatToStr(mUnitRate*(mQuantityIn+mQuantityOut))+';'+
                         FloatToStr(mDailyQuantity)+';'+
                         FloatToStr(mKarton)+';'+
                         FloatToStr(mLowLimit)+';'+
                         FloatToStr(mHighLimit));
          if (mLowLimit > 0) or (mHighLimit > 0) then begin
           mSSCBO.SetFieldValueAsFloat('LowLimitQuantity', mLowLimit);
           mSSCBO.SetFieldValueAsFloat('HighLimitQuantity', mHighLimit);
           mSSCBO.save;
          end;
        end;
        mSSCBO.free;
      end;
    end;
    mStoreBO.free;
  end;
  mLogs.add(mHorizontalSplitter);
  mLogs.add(DateTimeToStr(Now)+' začátek');
  mlogs.add(mHorizontalSplitter);
  mExportCSV.savetofile('c:\server\abra\AbraG2\sklad_8.csv');
  Success := True;
  LogInfoStr := ''+nxCrLf+mLogs.Text;
  mLogs.free;
  mSClist.free;
  mStoreList.free;
end;

function GetHorizontalSplitter(aLength: Integer): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to aLength do
    Result := Result + '─';
end;

begin
end.
