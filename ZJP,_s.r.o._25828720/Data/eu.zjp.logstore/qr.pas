
{GetPositions}

function GetPositions(AReportHelper:TNxQRScriptHelper;StoreCard_ID:String;Store_ID:String):String;
var
 i:integer;
 mList:tstringlist;
 mString:string;
begin
  Result:='';
  mList:=TStringList.Create;
  AReportHelper.ObjectSpace.SQLSelect('SELECT lsp.code FROM LogStoreContents A '+
                                      'JOIN LogStorePositions LSP ON LSP.ID = A.Parent_ID '+
                                      'JOIN StoreCards SC ON SC.ID = A.StoreCard_ID '+
                                      'WHERE (LSP.Store_ID = '+QuotedStr(Store_ID)+') AND (A.StoreCard_ID = '+QuotedStr(StoreCard_ID)+') AND (A.Quantity >0) ORDER BY lsp.code',mList);
  if mList.count>0 then begin
    for i:=0 to mlist.count-1 do begin
       if i=0 then mString:=mList.strings[i] else mString:=mString+', '+mList.strings[i];
    end;
    Result:=mString;
  end;

end;

begin
end.