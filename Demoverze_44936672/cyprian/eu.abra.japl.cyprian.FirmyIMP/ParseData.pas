const
  cRowDescription2 = ['1','2','3','4','5','6','7','8','9','10','11','12','13','14','15','16','pr_popis','pr_mob_cislo','pr_corient','pr_cpopis','pr_email','pr_fax','pr_fax_pred','pr_mesto','pr_mob_pred','pr_psc','pr_tel','pr_tel_pred','pr_adresa','pr_web','pr_stat','sidlo_popis','sidlo_mobil','sidlo_corient','sidlo_cpopis','sidlo_email','sidlo_fax','sidlo_fax_pred','sidlo_mesto','sidlo_mob_pred','sidlo_psc','sidlo_tel','sidlo_tel_pred','sidlo_ulice','sidlo_wwww','sidlo_stat','sidlo_dat_sch','sidlo_dic','sidlo_ean','sidlo_heslo','sidlo_ico','sidlo_kredit','sidlo_mena','sidlo_nazev','sidlo_nazjm','17','18','19','20','sidlo_popis','sidlo_forma','22','23','sidlo_spl','sidlo_typ','sidlo_popisII','sidlo_id','24','25','os_jmeno','os_prijmeni','os_titul'];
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

function GetFirm_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM Firms WHERE OrgIdentNumber=''%s''  ';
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


function GetFirm_name(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT name FROM Firms WHERE name=''%s''  ';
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


function GetCurr_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM Currencies WHERE Code=''%s''  ';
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

begin
end.
begin
end.