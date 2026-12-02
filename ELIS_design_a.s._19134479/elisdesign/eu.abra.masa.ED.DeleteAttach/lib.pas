procedure DeleteBBSticker (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList, mLogs:TStringList;
 i, j, l, k:integer;
 mSQL, mDateString:string;
 mBO:TNxCustomBusinessObject;
begin
  mLogs:=TStringList.Create;
  mList:=TStringList.Create;
  mBO:=os.CreateObject(Class_Document);
  //3.8.2021
  for l:=101 downto 10 do begin
    mList.Clear;
    mDateString:=IntToStr(trunc(Now-l));
    mSQL:='SELECT distinct(D.ID) FROM Documents D left join relations r on R.RIGHTSIDE_ID = D.ID where R.REL_DEF = 668 and d.docdate$date='+mDateString;
    OS.SQLSelect(msql, mList);
    try
     j:=mList.count;
     if mList.count>0 then begin
      for i:=0 to mList.count-1 do begin
        mBO.Load(mList.strings[i],nil);
        mBO.Delete;
      end;
     end;
    finally

    end;
    mLogs.add(DateTimeToStr(now)+' - Smazal jsem '+inttostr(j)+' dokumentů ze dne ' +FormatDateTime('d.m.yyyy',StrToFloat(mDateString)));
  end;
  Success := True;
  LogInfoStr := ''+NxCrLf+mLogs.Text;
  mList.free;
  mLogs.free;
end;

procedure DeleteAttachements (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList, mLogs:TstringList;
 mBO:TNxCustomBusinessObject;
 mCol:TNxCustomBusinessMonikerCollection;
 mAtt:TNxCustomBusinessObject;
 i,j, k, l, mState:Integer;
 mDateString:STring;
 msql, mMessage:String;
begin
 mMessage:='';
 mLogs:=TStringList.Create;
 for l:=50 downto 14 do begin
  mDateString:=IntToStr(trunc(Now-l));
  mList:=TStringList.Create;
  k:=0;
  try
     mSQL:='Select id from EmailsSent where docdate$date=%s and id in (select parent_id from EmailSentAttachments) ';
     OS.SQLSelect(Format(mSQL, [mDateString]), mList);
     if mlist.Count>0 then begin
      for i:=0 to mlist.count-1 do begin
         mState:=OS.SQLSelectFirstAsInteger('Select SentState from emailssent where id='+QuotedStr(mlist.Strings[i]),0);
         os.SQLExecute(format('update emailssent set sentstate=0 where id=''%s'' ',[mlist.strings[i]]));
         mBO:=os.CreateObject(Class_EmailSent);
         mBO.Load(mList.strings[i],nil);
          mCol:=mBO.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Attachments'));
          if mCol.count>0 then begin
           for j:=0 to mCol.count-1 do begin
            mCol.BusinessObject[j].MarkForDelete;
            k:=k+1;
           end;
          end;
         mbo.save;
         mbo.free;
         mBO:=os.CreateObject(Class_EmailSent);
         mBO.Load(mList.strings[i],nil);
         mbo.SetFieldValueAsInteger('SentState',mState);
         mbo.save;
         mbo.free;
      end;
     end;
  finally
  end;
  mLogs.Add(DateTimeToStr(Now)+'Smazal jsem '+inttostr(k)+' příloh ze dne ' +FormatDateTime('d.m.yyyy',StrToFloat(mDateString)));
  end;
  Success := True;
  LogInfoStr := mMessage+NxCrlF+mLogs.Text;
end;



begin
end.