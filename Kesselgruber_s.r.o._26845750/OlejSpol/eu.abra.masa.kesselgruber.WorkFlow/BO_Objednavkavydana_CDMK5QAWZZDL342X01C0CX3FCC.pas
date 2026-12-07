procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mRows:TNxCustomBusinessMonikerCollection;
 i:integer;
 mRowBO, mRoRowBO:TNxCustomBusinessObject;
 mSQL:string;
begin
                  mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
                  for i:=0 to mrows.Count-1 do begin
                   mRowBO:=mRows.BusinessObject[i];
                   if not(NxIsEmptyOID(mRowBO.GetFieldValueAsString('X_RowOP'))) and not(NxIsEmptyOID(mRowBO.GetFieldValueAsString('X_OP'))) then begin
                     if GetRelation_ID(self.ObjectSpace,mRowBO.GetFieldValueAsString('X_OP'),mRowBO.GetFieldValueAsString('X_RowOP'))='' then begin
                       mSQL := 'Insert Into ReceivedOrdersToIssuedOrders(SourceHeader_ID,Source_ID,TargetHeader_ID,Target_ID,Quantity) values('
                              +QuotedStr(mRowBO.GetFieldValueAsString('X_OP'))+','
                              +QuotedStr(mRowBO.GetFieldValueAsString('X_RowOP'))+','
                              +QuotedStr(mRowBO.GetFieldValueAsString('Parent_ID'))+','
                              +QuotedStr(mRowBO.OID)+','
                              +NxFloatToIBStr(mRowBO.GetFieldValueAsFloat('Quantity'))+')';
                       self.ObjectSpace.SQLExecute(msql);
                      end;

                  end;
                 end;
end;

function GetRelation_ID(AOS : TNxCustomObjectSpace; aCode, bCode : string) : string;
const
  cSQL = 'SELECT TargetHeader_ID FROM ReceivedOrdersToIssuedOrders WHERE SourceHeader_ID=''%s'' and Source_ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode,bCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

begin
end.