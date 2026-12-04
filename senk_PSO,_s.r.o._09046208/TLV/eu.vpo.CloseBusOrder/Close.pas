procedure  CloseBusOrder1(OS: TNxCustomObjectSpace;
  var Success: Boolean; var LogInfoStr: String);
var
 mBusOrderList:TStringList;
 mDateSTring, mSQL:STring;
 i:integer;
 mBusOrderBO:TNxCustomBusinessObject;
begin
  mDateString:=IntToStr(trunc(Now-60));
  mBusOrderList:=TStringList.Create;
  LogInfoStr:=Chr(10)+Chr(13)+'Pořadí;Kód zakázky;stav zakázky;datum poslední změny stavu'+Chr(10)+Chr(13);
  try
     mSQL:='Select id from BusOrders where X_Stav=''3Q50000101'' and x_datum_zmena<''%s'' and x_typ_zakazky=1 and hidden=''N'' ';
     OS.SQLSelect(Format(mSQL, [mDateString]), mBusOrderList);
      if mBusOrderList.Count>0 then begin
        for i:=0 to mBusOrderList.count-1 do begin
          mBusOrderBO:=OS.CreateObject(Class_BusOrder);
          mBusOrderBO.Load(mBusOrderList.strings[i],nil);
          mbusorderbo.SetFieldValueAsBoolean('Closed',True);
          mbusorderbo.SetFieldValueAsDateTime('ClosingDate$DATE',Now);
          LogInfoStr:=LogInfoStr+(inttostr(i))+';'+mBusOrderBO.GetFieldValueAsString('Code')+';'+mBusOrderBO.GetFieldValueAsString('X_stav.Code')+';'+DateToStr(mBusOrderBO.GetFieldValueAsDateTime('X_datum_zmena'))+(chr(13))+Chr(10);
          mBusOrderBO.save;
          mBusOrderBO.free;
        end;
      end;
  finally

  end;
  Success := True;
  //LogInfoStr := '';
end;

procedure  CloseBusOrder2(OS: TNxCustomObjectSpace;
  var Success: Boolean; var LogInfoStr: String);
var
 mBusOrderList:TStringList;
 mDateSTring, mSQL:STring;
 i:integer;
 mBusOrderBO:TNxCustomBusinessObject;
begin
  mBusOrderList:=TStringList.Create;
  LogInfoStr:=Chr(10)+Chr(13)+'Pořadí;Kód zakázky;stav zakázky;datum poslední změny stavu'+Chr(10)+Chr(13);
  try
     mSQL:='Select id from BusOrders where closed=''N'' and x_typ_zakazky=2 and parent_id in (select id from busorders where closed=''A'' and hidden=''N'') ';
     OS.SQLSelect(mSQL, mBusOrderList);
      if mBusOrderList.Count>0 then begin
        for i:=0 to mBusOrderList.count-1 do begin
          mBusOrderBO:=OS.CreateObject(Class_BusOrder);
          mBusOrderBO.Load(mBusOrderList.strings[i],nil);
          mbusorderbo.SetFieldValueAsBoolean('Closed',True);
          mbusorderbo.SetFieldValueAsDateTime('ClosingDate$DATE',Now);
          mBusOrderBO.save;
          LogInfoStr:=LogInfoStr+(inttostr(i))+';'+mBusOrderBO.GetFieldValueAsString('Code')+';'+mBusOrderBO.GetFieldValueAsString('X_stav.Code')+';'+DateToStr(mBusOrderBO.GetFieldValueAsDateTime('X_datum_zmena'))+(chr(13))+Chr(10);
          mBusOrderBO.free;
        end;
      end;
  finally

  end;
  Success := True;
  //LogInfoStr := '';
end;

begin
end.