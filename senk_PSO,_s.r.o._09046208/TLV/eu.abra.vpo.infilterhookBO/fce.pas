
function GetUserCheck(AOS: TNxCustomObjectSpace): Boolean;
var
  mSQL: string;
  mStr: TStrings;
  mUserChecked: Boolean;
begin
  mUserChecked := false;
  mSQL := Format('Select X_filtrovat_zakazky from SecurityUsers where ID=%s', [QuotedStr(NxGetActualUserID(AOS))]);
  mStr := TStringList.Create;
  try
    AOS.SQLSelect(mSQL, mStr);
    if mStr.Strings[0] = 'N' then
      result := False
    else
      result := True;
    mUserChecked := true;
  finally
    mStr.Free;
  end;
end;

function CreateSQL(aObjSpace: TNxCustomObjectSpace): string;
var mS1, mS2, mUsers: string;

begin
  Result:= '';
  try
   result:= 'A.Division_ID in (select X_division from defrolldata where clsid='+quotedstr('YKQMQM150FVOX4JKLXKZGAI2OC')+' and x_user='+QuotedStr(NxGetActualUserID(aObjSpace))+')';

    finally
  end;
end;


begin
end.