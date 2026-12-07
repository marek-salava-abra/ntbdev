procedure CheckLastMovement(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mSCList:TStringList;
 mDateList:tstringlist;
 i:integer;
 mSCBO:TNxCustomBusinessObject;
begin
  mSCList:=TStringList.create;
  os.SQLSelect('Select id from storecards where hidden=''N'' ',mSCList);
  if mSClist.count>0 then begin
    for i:=0 to mSCList.count-1 do begin
       mDateList:=TStringList.create;
       os.SQLSelect(format('select max(sd.docdate$date) from storedocuments2 sd2 left join storedocuments sd on sd.id=sd2.parent_id where sd2.storecard_id=''%s'' ',[mSCList.Strings[i]]),mDateList);
       if mDateList.count>0 then begin
         mSCBO:=OS.CreateObject(Class_StoreCard);
         mSCBO.load(mSCList.strings[i],nil);
         mSCBO.SetFieldValueAsDateTime('X_LastMovementDay',NxIBStrToFloat(mDateList.Strings[0]));
         mSCBO.save;
         mSCBO.free;
       end;
       mDateList.free;
    end;
  end;
  Success := True;
  LogInfoStr := '';
end;

begin
end.