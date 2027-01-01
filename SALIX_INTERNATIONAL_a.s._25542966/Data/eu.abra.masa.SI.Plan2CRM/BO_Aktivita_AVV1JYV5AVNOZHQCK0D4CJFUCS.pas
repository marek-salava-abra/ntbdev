procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
  mOS: TNxCustomObjectSpace;
  mJobOrderBO: TNxCustomBusinessObject;
  mJO_ID,mWorkplace_ID: String;
begin
 try
  if ((GlobParams.ParamByName('CalledByJO').AsBoolean = false) or (not GlobParams.ParamExist('CalledByAct'))) then begin
    mOS:=Self.ObjectSpace;
    if not (osNew in Self.State) then begin
      GlobParams.GetOrCreateParam(dtBoolean, 'CalledByAct').AsBoolean := True;


      mJO_ID:=mOS.SQLSelectFirstAsString(
        'select source_id from userxlinks where destinationclsid = '+QuotedStr(Self.CLSID)+' '+
        'and destination_id = '+QuotedStr(Self.OID)+' and sourceclsid = '+QuotedStr(Class_PLMJobOrder)
      ,'');

      if not NxIsEmptyOID(mJO_ID) then begin
        mJobOrderBO:=mOS.CreateObject(Class_PLMJobOrder);
        mJobOrderBO.Load(mJO_ID, nil);
        mJobOrderBO.SetFieldValueAsDateTime('PlanedStartAt$DATE',self.GetFieldValueAsDateTime('SheduledStart$DATE'));
        mJobOrderBO.Save;
        mJobOrderBO.Free;
      end;
    end;
  end;
  GlobParams.GetOrCreateParam(dtBoolean, 'CalledByJO').AsBoolean := False;
  GlobParams.GetOrCreateParam(dtBoolean, 'CalledByAct').AsBoolean := False;
 except
  GlobParams.GetOrCreateParam(dtBoolean, 'CalledByJO').AsBoolean := False;
  GlobParams.GetOrCreateParam(dtBoolean, 'CalledByAct').AsBoolean := False;
 end;
end;

begin
end.