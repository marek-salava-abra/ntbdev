const
  cRowDescription2 = ['balast','su', 'au','text'];
  cSeparator2 = ';';
  errStoreCardNotFound2 = 'Skladová karta s kodem %s nenalezena.';

{
  funkce rozloží vstupní parametry a uloží je do TNxParameters > hierarchická struktura s pojmenovanými parametry
  pořadí parametru v řetězcích a jejich pojmenování je definováno poli cHeadDescription a cRowDescription
}
function ParseData(ARows : TStrings ) : TNxParameters;
var
  mRows, mRow : TNxParameters;
  i, j, mPos : integer;
  mToken, mStr : string;
  x : TStringList;
begin
  OutputDebugString('Enter procedure ParseData');
  Result := TNxParameters.Create;
  mRows := TNxParameters(Result.GetOrCreateParam(dtList, 'rows', pkInput));
  for j := 0 to ARows.Count - 1 do begin
    mRow := TNxParameters(mRows.GetOrCreateParam(dtList, IntToStr(j), pkInput));
    mStr := ARows.Strings[j];
   for i := 0 to  Length(cRowDescription2) - 1 do begin
      mPos := AnsiPos(cSeparator2, mStr);
      if mPos = 0 then
        mPos := Length(mStr) + 1;
      mToken := NxLeft(mStr, mPos - 1);
      mStr := copy(mStr, mPos + 1, Length(mStr) - mPos);
      mRow.GetOrCreateParam(dtString, cRowDescription2[i], pkInput).AsString := Trim(mToken);
    end;
  end;

//  Result.GetOrCreateParam(dtString, 'id', pkInput).AsString := '0000000000';
  OutputDebugString('Leave procedure ParseData');
end;

function GetAccount_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM Accounts WHERE Code=''%s''  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

Function GetPerson_ID(AOS: TNxCustomObjectSpace; aPersonalNumber: String): String;
var
  mRes, mOrgIdentNumber: String;
  mList: TStringList;
begin
  mRes := '0000000000';
  if aPersonalNumber <> '' then begin
    mList := TStringList.Create;
    try
      aos.SQLSelect('Select p.id from accounts p where p.code='+QuotedStr(aPersonalNumber)+' and p.Hidden=''N''', mList);
      if mList.Count > 0 then
        mRes := mlist.strings[0];
    finally
      mList.Free;
    end;
  end;
  Result := mRes;
end;

Function GetWL_ID(AOS: TNxCustomObjectSpace; aEmployee_ID: String): String;
var
  mRes, mOrgIdentNumber: String;
  mList: TStringList;
begin
  mRes := '0000000000';
  if aEmployee_ID <> '' then begin
    mList := TStringList.Create;
    try
      aos.SQLSelect('Select wl.id from wagelistpartial wl left join workingrelations wr on wr.id=wl.workingrelation_id where wr.employee_id='+Quotedstr(aEmployee_ID)+' and wl.wageperiod_id=''1200000101'' ', mList);
      if mList.Count > 0 then
        mRes := mlist.strings[0];
    finally
      mList.Free;
    end;
  end;
  Result := mRes;
end;
begin
end.