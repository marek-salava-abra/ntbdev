procedure CheckCreated (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList, mDataList:TStringList;
 i:integer;
 mBO:TNxCustomBusinessObject;
begin
  mList:=TStringList.Create;
  os.SQLSelect(format('select id from busorders where X_CreatedAtDate=%s and X_CreatedCheck=''N'' and hidden=''N'' and division_id=''2000000101'' ',[IntToStr(Trunc(Date))]),mList);
  if mList.Count>0 then begin
     for i:=0 to mlist.count-1 do begin
         mBO:=OS.CreateObject(Class_BusOrder);
         mBO.Load(mlist.Strings[i],nil);
         mDataList:=TStringList.create;
         mDataList.add(mbo.GetFieldValueAsString('Code')+';'+mBO.GetFieldValueAsString('Name')+';'+mBO.OID+';0');
         mDataList.SaveToFile('C:\DataImap\'+mBO.OID+'.NOV');
         mDataList.free;
         mBO.SetFieldValueAsBoolean('X_CreatedCheck',True);
         mbo.save;
         mbo.free;
      end;
  end;
  Success := True;
  LogInfoStr := '';
end;

procedure CheckRealized (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList, mDataList:TStringList;
 i:integer;
 mBO:TNxCustomBusinessObject;
begin
  mList:=TStringList.Create;
  os.SQLSelect(format('select id from busorders where X_RealizedAtDate=%s and X_realizedCheck=''N'' and hidden=''N'' and division_id=''2000000101'' ',[IntToStr(Trunc(Date))]),mList);
  if mList.Count>0 then begin
     for i:=0 to mlist.count-1 do begin
         mBO:=OS.CreateObject(Class_BusOrder);
         mBO.Load(mlist.Strings[i],nil);
         mDataList:=TStringList.create;
         mDataList.add(mbo.GetFieldValueAsString('Code')+';'+mBO.GetFieldValueAsString('Name')+';'+mBO.OID+';1');
         mDataList.SaveToFile('C:\DataImap\'+mBO.OID+'.REA');
         mDataList.free;
         mBO.SetFieldValueAsBoolean('X_realizedCheck',True);
         mbo.save;
         mbo.free;
      end;
  end;
  Success := True;
  LogInfoStr := '';
end;

begin
end.