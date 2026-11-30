procedure UpdateBusOrders (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 i:integer;
 mBO:TNxCustomBusinessObject;
begin
  mList:=TStringList.Create;
  os.SQLSelect(Format('Select b.id from busorders b left join BusOrderCheckPoints boc on boc.parent_id=b.id where b.code like ''%s'' and b.closed=''N'' and boc.plannedrevenues>0 ',['2%']),mList);
  for i:=0 to mlist.count-1 do begin
    mBO:=Os.CreateObject(Class_BusOrder);
    mBO.Load(mlist.strings[i],nil);
    mBO.SetFieldValueAsFloat('X_Cena_dila',GetCenaDila(OS,mbo.OID));
    mbo.SetFieldValueAsFloat('X_odprac_hod',GetHodiny(OS,mBO.OID));
    mbo.SetFieldValueAsFloat('X_zbyvajici_hodiny',mbo.GetFieldValueAsFloat('X_plan_hod')-mbo.GetFieldValueAsFloat('X_odprac_hod'));
    mBO.save;
    mbo.free;

  end;
  Success := True;
  LogInfoStr := 'Opraveno '+IntToStr(mlist.count);
end;

function GetHodiny(AOS : TNxCustomObjectSpace; aBusOrder_ID : string) : Extended;
const
  cSQL = 'SELECT Sum((EndDate$DATE-BeginDate$DATE)*24) FROM WLWorkLogs WHERE BusOrder_ID=''%s'' and entrytype_ID=''1000000000'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aBusOrder_ID]), mList);
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0])
      else Result:=0;
  finally
    mList.Free;
  end;
end;

function GetCenaDila(AOS : TNxCustomObjectSpace; aBusOrder_ID : string) : Extended;
const
  cSQL = 'SELECT Sum(PlannedRevenues) FROM BusOrderCheckPoints WHERE Parent_ID=''%s''  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aBusOrder_ID]), mList);
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0])
      else Result:=0;
  finally
    mList.Free;
  end;
end;

begin
end.