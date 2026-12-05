procedure BeforeDelete_Hook(Self: TNxCustomBusinessObject);
var
  mBO: TNxCustomBusinessObject;
  mOS: TNxCustomObjectSpace;
  mList, mList2: TStringList;
  i: Integer;
begin
  mOS:=self.ObjectSpace;
  mList:=TStringList.Create;
  mList2:=TStringList.Create;

  mOS.SQLSelect(
    'select id from userxlinks where SourceCLSID = '+QuotedStr(Class_EmailSent)+' '+
    'and source_id = '+QuotedStr(self.OID)
  ,mList);

  mOS.SQLSelect(
    'select id from userxlinks where DestinationCLSID = '+QuotedStr(Class_EmailSent)+' '+
    'and destination_id = '+QuotedStr(self.OID)
  ,mList2);

  mList.AddStrings(mList2);

  if mList.Count > 0 then begin
    for i:=0 to mList.Count - 1 do begin
      mBO:=mOS.CreateObject(Class_UserXLink);
      mBO.Load(mList[i], nil);
      mBO.MarkForDelete;
      mBO.Save;
      mBO.Free;
    end;
  end;

  mList.Free;
  mList2.Free;
end;

begin
end.