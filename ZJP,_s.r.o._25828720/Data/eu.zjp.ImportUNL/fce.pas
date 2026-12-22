const
  cRowDescription2 = ['NazevP','Datum','mezera','jakost','tloustka',
                      'sirka','delka','mezera2','NazevD','kusy','cistavaha',
                      'mezera3','mezera4','delkarezu'];
  cSeparator2 = '|';
  errStoreCardNotFound2 = 'Skladová karta s kodem %s nenalezena.';
  cStore_ID ='2A00000101';
  cDivision_ID ='1000000101';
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

function GetStoreCard_ID(AOS : TNxCustomObjectSpace; aCategory, aJakost, aTloustka : string) : string;
const
  cSQL = 'SELECT sc.ID FROM StoreCards sc left join storecardcategories scc on scc.id=sc.storecardcategory_ID WHERE scc.Code=''%s'' and sc.X_jakost=''%s'' and sc.X_Tloustka=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    //NxShowSimpleMessage(Format(cSQL, [aCategory, aJakost, aTloustka]),nil);
    AOS.SQLSelect(Format(cSQL, [aCategory, aJakost, aTloustka]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;


begin
end.