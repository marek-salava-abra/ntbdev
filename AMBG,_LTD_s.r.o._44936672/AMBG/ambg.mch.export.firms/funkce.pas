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

function Ambg_Mch_Export_Funkce_GetFileName(mObjectType: String; mFileNameDate: String): String;
  var
    mResult: String;
  begin
    mResult:= 'export_file_' + mObjectType + '_ambg.csv';
    Result:= mResult;
  end;

function Ambg_Mch_Export_Funkce_StringPrepare(mString: String): String;
  begin
    mString:= StringReplace(mString, '"',  '', [rfIgnoreCase, rfReplaceAll]);
    mString:= StringReplace(mString, ';', ' ', [rfIgnoreCase, rfReplaceAll]);
    Result:= mString;
  end;

begin
end.