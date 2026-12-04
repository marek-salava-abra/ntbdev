
{Names}

function Names(AReportHelper:TNxQRScriptHelper;mID:String):String;
var
 mList:tstringlist;
 i:integer;
 mResult:string;
 mBO:TNxCustomBusinessObject;
begin
  Result:='';
  mResult:='';
  mList:=TStringList.Create;
  AReportHelper.ObjectSpace.SQLSelect('Select id from defrolldata where clsid='+Quotedstr('2TIIQXNXIXK4B5CZUIZ20K2W10')+' and X_rel_def='+quotedstr('01')+' and X_Value_ID='+QuotedStr(mID),mList);
  if mList.count>0 then begin
    for i:=0 to mList.count-1 do begin
       mBO:=AReportHelper.ObjectSpace.CreateObject('2TIIQXNXIXK4B5CZUIZ20K2W10');
       mBO.Load(mlist.strings[i],nil);
       if i=0 then mResult:=mbo.GetFieldValueAsString('X_Parameter_ID.Name') else mResult:=mResult+'|'+mbo.GetFieldValueAsString('X_Parameter_ID.Name');
       mbo.free;
    end;
  end;
  Result:=mResult;
end;

{GetParamCategoryName}

function GetParamCategoryName(AReportHelper:TNxQRScriptHelper;ACategory, AVariant:Integer):String;
var
  mMainCategory, mSubCategory, mTempStr: string;
  mList: TStringList;
begin
  mList:= TStringList.Create;
  try
    mList.Add('--');
    mList.Add('1. Kompresor');
    mList.Add('2. Sací agregát');
    mList.Add('1. Separátor amalgámu');
    mList.Add('2. Sací jednotka');
    mList.Add('1. Statická zkouška');
    mList.Add('2. Funkční test');
    mList.Add('1. Energoblok');
    mList.Add('1. Energoblok|Vodní cesta');
    mList.Add('1. Energoblok|Vzduchová cesta');
    mList.Add('1. Energoblok|Elektrika');
    mList.Add('2. Stomatologické křeslo');
    mList.Add('3. Ovládací panel lékaře');
    mList.Add('3. Ovládací panel lékaře|Kontrola funkčnosti koncovek');
    mList.Add('4. Svítidlo');
    mList.Add('5. Plivátkový blok + strana sestry');
    mList.Add('6. Separátor amalgámu');
    mList.Add('7. Dezinfekce (Hygiena)');
    mList.Add('8. Servisní sada');
    mSubCategory:= '';
    mMainCategory:= '';
    Result:= '';
    GetMainAndSubCategory(mList[ACategory], mMainCategory, mSubCategory);
    case AVariant of
      0: Result:= mMainCategory;
      1: Result:= mSubCategory;
    end;
  finally
    mList.Free;
  end;
end;


procedure GetMainAndSubCategory(AInput: string; var AMain: string; var ASub: string;);
var
  mTempStr: string;
begin
   mTempStr:= AInput;
   AMain:= NxTrapStr(mTempStr, '|');
   ASub:= NxTrapStr(mTempStr, '|');
end;

begin
end.