function GetWL_ID(AOS : TNxCustomObjectSpace; aPeriod_ID,aPersonalNumber : string) : string;
const
  cSQL = 'select wl.id from wagelistpartial wl join workingrelations wr on wr.id=wl.workingrelation_id join employees e on e.id=wr.employee_id '+
         'join persons p on p.id=e.person_id where wl.wageperiod_id=''%s'' and p.personalnumber=''%s'' and wr.employpattern_id=''1000000000'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aPeriod_ID,aPersonalNumber]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:='';
  finally
    mList.Free;
  end;
end;

Function GetActivePeriod_ID(AOS: TNxCustomObjectSpace;): String;
var
  mRes, mCode: String;
  mSQLRes: TStringList;
begin
  mRes := '0000000000';

    mSQLRes := TStringList.Create;
    try
      //mCode := NxPadL(ACode, 5,'0');
      aos.SQLSelect('Select ID from wageperiods where wperiodinitialized=''A'' and wperiodclosed=''N'' ', mSQLRes);
      if mSQLRes.Count > 0 then
        mRes := mSQLRes[0];
    finally
      mSQLRes.Free;
    end;

  Result := mRes
end;

Function GetSC_ID(AOS: TNxCustomObjectSpace;aCode:string): String;
var
  mRes, mCode: String;
  mSQLRes: TStringList;
begin
  mRes := '0000000000';

    mSQLRes := TStringList.Create;
    try
      //mCode := NxPadL(ACode, 5,'0');
      //NxShowSimpleMessage(format('Select ID from StoreCards where code=''%s'' and hidden=''N'' ',[aCode]),nil);
      aos.SQLSelect(format('Select ID from StoreCards where code=''%s'' and hidden=''N'' ',[aCode]), mSQLRes);
      if mSQLRes.Count > 0 then
        mRes := mSQLRes.strings[0];
    finally
      mSQLRes.Free;
    end;

  Result := mRes
end;

begin
end.