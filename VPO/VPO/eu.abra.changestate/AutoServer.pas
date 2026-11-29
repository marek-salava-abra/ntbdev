procedure CheckPayment (OS: TNxCustomObjectSpace;
  var Success: Boolean; var LogInfoStr: String);
var
 mBusOrder:TNxCustomBusinessObject;
 mListBO_ID:TStringList;
 mSQL:STring;
 i:Integer;
 mZaplaceno:Extended;
begin
  Success := True;
  LogInfoStr := '';
  mListBO_ID:=TStringList.Create;
  try
    msql:='select id from busorders where X_Stav='+QuotedStr('2Q50000101');
    OS.SQLSelect(mSQL,mListBO_ID);
    for i:=0 to mListBO_ID.count-1 do begin
       mZaplaceno:=scrGetIIPaid(OS,mListBO_ID.Strings[i]);
       if mZaplaceno<=0 then begin
           mBusOrder:=os.CreateObject(Class_BusOrder);
           mBusOrder.Load(mListBO_ID.strings[i],nil);
           mBusOrder.SetFieldValueAsString('X_stav','3Q50000101');
           mBusOrder.Save;
           mBusOrder.Free;
       
       
       end;
    
    
    end;
  finally
   mListBO_ID.Free
  end;
  
end;

function scrGetIIPaid(AOS : TNxCustomObjectSpace; AValue : string) : Extended;
const
  cSQL = 'select sum(ii.Amount-ii.PaidAmount) from issuedInvoices ii left join Issuedinvoices2 ii2 on ii2.parent_id=ii.id where ii2.busorder_id=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

begin
end.