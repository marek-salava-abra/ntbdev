
{GetMargin}
function GetMargin(AReportHelper:TNxQRScriptHelper;Order_ID:String):Extended;
var
 mBO:TNxCustomBusinessObject;
begin
 Result:=0;
 if not(NxIsEmptyOID(Order_ID)) then begin
    mBO:=AReportHelper.ObjectSpace.CreateObject(Class_ReceivedOrder);
    mBO.Load(order_ID,nil);
    Result:=mbo.GetFieldValueAsFloat('Margin');
    mbo.free;

 end;
end;

function GetWeight(AReportHelper:TNxQRScriptHelper;aTLList_ID:String):Extended;
var
 mList:TStringList;
 i:integer;
 mBO:TNxCustomBusinessObject;
 mWeight:Extended;
begin
   Result:=0;
   mWeight:=0;
   mList:=TStringList.create;
   AReportHelper.ObjectSpace.SQLSelect('Select id from issuedinvoices where X_TransportationList_ID='+QuotedStr(aTLList_ID),mList);
   if mlist.Count>0 then begin
    for i:=0 to mList.Count-1 do begin
       mBO:=AReportHelper.ObjectSpace.CreateObject(Class_IssuedInvoice);
       mBO.load(mList.Strings[i],nil);
       mWeight:=mWeight+trunc(mbo.GetFieldValueAsFloat('Weight'));
       mBO.free;
    end;
   end;
   Result:=mWeight;
end;

function GetIIMargin(AReportHelper:TNxQRScriptHelper;aTLList_ID:String):Extended;
var
 mList:TStringList;
 i,j:integer;
 mBO, mRowBO:TNxCustomBusinessObject;
 mIIAmount, mSDAmount:Extended;
 mRows:TNxCustomBusinessMonikerCollection;
begin
   Result:=0;
   mIIAmount:=0;
   mSDAmount:=0;
   mList:=TStringList.create;
   AReportHelper.ObjectSpace.SQLSelect('Select id from issuedinvoices where X_TransportationList_ID='+QuotedStr(aTLList_ID),mList);
   if mlist.Count>0 then begin
    for i:=0 to mList.Count-1 do begin
       mBO:=AReportHelper.ObjectSpace.CreateObject(Class_IssuedInvoice);
       mBO.load(mList.Strings[i],nil);
       mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
       for j:=0 to mRows.count-1 do begin
         mRowBO:=mRows.BusinessObject[j];
         mIIAmount:=mIIAmount+mRowBO.GetFieldValueAsFloat('LocalTAmountWithoutVAT');
         mSDAmount:=mSDAmount+AReportHelper.ObjectSpace.SQLSelectFirstAsExtended('Select LocalTAmount from storedocuments2 where id ='+QuotedStr(mRowBO.GetFieldValueAsString('ProvideRow_ID')),0);
       end;
       mBO.free;
    end;
   end;
   Result:=mIIAmount-mSDAmount;
end;

begin
end.