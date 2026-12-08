
{GetEans}

function GetEans(AReportHelper:TNxQRScriptHelper;StoreCard_ID:String):String;
var
 mBO, mUnitBO:TNxCustomBusinessObject;
 mUnits, mEans:TNxCustomBusinessMonikerCollection;
 i,j:integer;
 mResult:string;
begin
 try
   mResult:='';
   mBO:=AReportHelper.ObjectSpace.CreateObject(class_storecard);
   mBO.Load(StoreCard_ID,nil);
   mUnits:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('StoreUnits'));
   for i:=0 to mUnits.count-1 do begin
    mUnitBO:=mUnits.BusinessObject[i];
    mEans:=mUnitBO.GetLoadedCollectionMonikerForFieldCode(mUnitBO.GetFieldCode('StoreEANs'));
    for j:=0 to mEans.count-1 do begin
      if NxIsBlank(mResult) then mResult:=mEans.BusinessObject[j].GetFieldValueAsString('EAN')
       else mResult:=mResult+' '+mEans.BusinessObject[j].GetFieldValueAsString('EAN');
    end;
   end;
   mbo.free;
   Result:=mResult;
 except
  Result:=ExceptionMessage;
 end;
end;

begin
end.