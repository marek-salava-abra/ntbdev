procedure ZneplatniRezervace (OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
Var
 mDate: Extended;
 mlist: TstringList;
 mSQL: String;
 mReservationBO: TNxCustomBusinessObject;
 i: Integer;
  
  
begin
  mList:=TStringList.Create;
    Try
      mSql:='Select id from reservations where reserved>0 and supplied-reserved<0 and dateto$date<''%s'' ';
      mDate:=Now;
      OS.SQLSelect(Format(mSQL, [IntToStr(trunc(mdate-1))]), mList);
          for i:=0 to mlist.count-1 do begin
            mReservationBO:=OS.CreateObject('K2M34TV4RNDL342W01C0CX3FCC');
            mReservationBO.Load(mlist.Strings[i],nil);
            mReservationBO.SetFieldValueAsFloat('Reserved',mReservationBO.GetFieldValueAsFloat('Supplied'));
            mReservationBO.Save;
            mReservationBO.Free;
          


          end;
    finally
        Success := True;
        LogInfoStr := '';
        mList.Free;
     end;
end;

begin
end.