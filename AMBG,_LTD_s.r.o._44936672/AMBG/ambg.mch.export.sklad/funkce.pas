uses 'konstanty';

function getFormatedDateTimeLog(mFormat: String): String;
  var
    mResult: String;
  begin
    DateTimeToString(mResult, mFormat, Now());
    Result:= mResult;
  end;

function getFormatedDateTimeData(mFormat: String; mDate: TDateTime): String;
  var
    mResult: String;
  begin
    if(mDate = nil) or (mDate = 0)then
      begin
        mResult:= '';
      end
    else
      begin
        DateTimeToString(mResult, mFormat, mDate);
      end;
    Result:= mResult;
  end;

function Mch_Export_Funkce_GetFirmName(): String;
  var
    mResult: String;
  begin
    mResult:= 'Neznama firma';
    if(CONST_FIRM_ID = 1) then
      begin
        mResult:= 'MOREL Eyewear s.r.o.';
      end
    else if(CONST_FIRM_ID = 2) then
      begin
        mResult:= 'AMBG LTD S.r.o.';
      end;

    Result:= mResult;
  end;

function Mch_Export_Funkce_GetFileName(mObjectType: String; mFileNameDate: String; mPart: Integer = 0): String;
  var
    mResult: String;
  begin
    mResult:= 'export_file_' + mObjectType + '_' + mFileNameDate + '_part_';
    if(CONST_FIRM_ID = 1) then
      begin
        mResult:= mResult + '001';
      end
    else if(CONST_FIRM_ID = 2) then
      begin
        mResult:= mResult + '002';
      end
    else
      begin
        mResult:= mResult + '000';
      end;
    if(mPart > 0) then
      mResult:= mResult + '_' + IntToStr(mPart) + '.csv'
    else
      mResult:= mResult + '.csv';

    Result:= mResult;
  end;

function Mch_Export_Funkce_IsFirmNumber(mNumber: Integer): Integer;
  begin
    if(CONST_FIRM_ID = mNumber) then
      Result:= 1
    else
      Result:= 0;
  end;

function Mch_Export_Funkce_StringPrepare(mString: String): String;
  begin
    mString:= StringReplace(mString, '"', '', [rfIgnoreCase, rfReplaceAll]);
    Result:= mString;
  end;

function Mch_Export_Funkce_GetPeriodID(mObjectSpace: TNxCustomObjectSpace; mPeriodCode: Integer): String;
  var
    mSqlQuery: String;
    mSqlResult: TStringList;
  begin
    mSqlResult:= TStringList.Create();
    mSqlQuery:= 'SELECT P.ID FROM Periods P WHERE (P.Code = ' + QuotedStr(IntToStr(mPeriodCode)) + ')';
    mObjectSpace.SQLSelect(mSqlQuery, mSqlResult);
    Result:= mSqlResult[0];
  end;

begin
end.