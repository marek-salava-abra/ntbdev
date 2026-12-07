
function GetUserCheck(AOS: TNxCustomObjectSpace): Boolean;
var
  mSQL: string;
  mStr: TStrings;
  mUserChecked: Boolean;
begin
  mUserChecked := false;
  mSQL := Format('Select X_bruntal from SecurityUsers where ID=%s', [QuotedStr(NxGetActualUserID(AOS))]);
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
   result:= 'A.ID in (select id from firms where x_bruntal=''A'') ';

    finally
  end;
end;


begin
end.