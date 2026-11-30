uses 'eu.abra.tour.APIWebServices.Lib';
{
Vyvolává se po uložení vlastních dat objektu do databáze.
}



procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var mBO : TNxcustomBusinessObject;
    mCLSID , mSQL: string;
begin

  mCLSID :=  GetActivityRelationRightSideCLSID(Self.GetFieldValueAsinteger('Rel_Def'));
  if mCLSID <> '' then
  begin
    mBO := Self.ObjectSpace.CreateObject(Class_CRMActivity);
    try
      mBO.Load(Self.GetFieldValueAsString('LeftSide_ID'),nil);
      mSQL := Format(cSQLUpdateCRMAct,
                      [QuotedStr(mCLSID),
                      QuotedStr(Self.GetFieldValueAsString('RightSide_ID')),
                      QuotedStr(Self.GetFieldValueAsString('LeftSide_ID')) ]
                    );
      if mBO.HasField('X_SourceObject') then
        Self.ObjectSpace.SQLExecute(mSQL );
    finally
      mBO.Free;
    end;
  end;
end;

begin
end.