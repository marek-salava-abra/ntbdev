function scrGetCode(AOS : TNxCustomObjectSpace; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM BusOrders WHERE Code like ''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=AValue+'1';
    //NxShowSimplemessage(Format(cSQL, [AValue+'%']),nil);
    AOS.SQLSelect(Format(cSQL, [AValue+'%']), mList);
    if mList.Count > 0 then
      Result := AValue+IntToStr(mList.Count+1);
  finally
    mList.Free;
  end;
end;

begin
end.