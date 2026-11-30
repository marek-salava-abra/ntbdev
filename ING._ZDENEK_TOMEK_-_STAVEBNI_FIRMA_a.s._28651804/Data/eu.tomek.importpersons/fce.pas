function GetFirm_ID(AOS : TNxCustomObjectSpace; AValue:String) : string;
const
  cSQL = 'SELECT ID FROM Firms where Name like ''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    AOS.SQLSelect(format(cSQL,[AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

begin
end.