procedure zjpPrubeznaInvet (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mPocet, i: Integer;
  mList, mLogs:TStringList;
  mSQL:String;
  mBO:TNxCustomBusinessObject;
begin
  mList:=TStringList.Create;
  mLogs:=TStringList.create;
  mSQL:='select distinct(Ax.StoreCard_ID) FROM StoreDocuments2 Ax JOIN StoreDocuments SDx ON SDx.ID=Ax.Parent_ID' +
               ' where Ax.RowType = 3 AND Ax.FlowType = '+ QuotedStr('20') +
               ' and ((SDx.CreatedAt$DATE >= '+ IntToStr(Trunc(Date)-4) +' and SDx.CreatedAt$DATE < '+ IntToStr(Trunc(Date-3)) +') or' +
               ' (SDx.CorrectedAt$DATE >= '+ IntToStr(Trunc(Date)-4) +' and SDx.CorrectedAt$DATE < '+ IntToStr(Trunc(Date-3)) +'))';

  mLogs.Add('___________________________');
  mLogs.add(DateTimeToStr(now)+' Začátek úlohy');
  mLogs.add(DateTimeToStr(now)+' Datum příjemky '+DateToStr(date-4));
  mLogs.add(DateTimeToStr(now)+' Počet karet z příjemek: '+IntToStr(mlist.count));
  mLogs.add(DateTimeToStr(now)+' '+mSQL);
  OS.SQLSelect(mSQL,mList);
  mLogs.add(DateTimeToStr(now)+' po SQL Select');
  if mlist.Count>0 then begin
    mBO:=OS.CreateObject(Class_StoreCard);
    for i:=0 to mlist.count-1 do begin
      mBO.Load(mList.Strings[i],nil);
      if not(mBO.GetFieldValueAsBoolean('X_Inventarizovano_Prijmem')) then begin
       mLogs.add(DateTimeToStr(now)+' Ano '+mbo.DisplayName);
       mBO.SetFieldValueAsBoolean('X_Inventarizovano_Prijmem',true);
      end else begin
       mLogs.add(DateTimeToStr(now)+' Ne  '+mbo.DisplayName);
      end;
      if mbo.NeedSave then mbo.save;
    end;
    mBO.free;
  end;
  mLogs.add(DateTimeToStr(now)+' Konec úlohy');
  mLogs.Add('___________________________');
  Success := True;
  LogInfoStr := 'Počet skladových karet: ' + IntToStr(mlist.count)+nxCrLf+mlogs.Text;
end;

begin
end.