
{HIBCModuloGen}

function HIBCModuloGen(AReportHelper:TNxQRScriptHelper;ACode:String):String;
Var
  mCharCollection: string;
  i: integer;
  mCodeSum: integer;
begin
  mCharCollection:= '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ-. $/+%';
  mCodeSum:= 0;
  for i:= 1 to Length(Acode) do
    mCodeSum:= mCodeSum + (pos(ACode[i], mCharCollection) -1);
  Result:= (ACode + mCharCollection[(mCodeSum mod 43)+1]);
end;

begin
end.