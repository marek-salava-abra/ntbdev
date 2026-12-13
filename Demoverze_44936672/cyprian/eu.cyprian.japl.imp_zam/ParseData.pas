const
  cRowDescription2 = ['pbydliste_corient','pbydliste_cpopis','1','2','3','pbydliste_mesto','4','pbydliste_psc','pbydliste_tel','pbydliste_pred','pbydliste_ulice','7','8','pbydliste_stat','zam_jmeno','zam_prijmeni','9','zam_rprij','zam_titul','zam_mnarozeni','zam_rcislo','10','zam_obcanstvi','zam_zd_pojistovna','zam_pozn','tbydliste_corient','tbydliste_cpopis','tbydliste_email','tbydliste_mesto','zam_rstav','tbydliste_psc','tbydliste_tel','tbydliste_pred','tbydliste_ulice','zam_zd_pojisteni','zam_s_pojisteni','tbydliste_stat','zam_zap_den','zam_zap_rok','zam_nastup','zam_bucet','zam_vs','zam_ks','zam_podep_prohl','zam_duch_sporeni','zam_vzdelani','zam_poplatnik','zam_ztp','zam_invalida12','dite_prijmeni','dite_jmeno','dite_rcislo','nazev_pr_pozice','zam_pohlavi','nar','dite_dat_nar','dite2_prijmeni','dite2_jmeno','dite2_rcislo','dite2_dat_nar','dite3_prijmeni','dite3_jmeno','dite3_rcislo','dite3_dat_nar'];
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

function GetNation_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM Countries WHERE Code=''%s''  ';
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

function GetEducation_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM EducationGrades  WHERE code=''%s'' ';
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

function GetInsuranceComp_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM InsuranceCompanies  WHERE code=''%s'' ';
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

function GetSymbol_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM ConstantSymbols  WHERE code=''%s'' ';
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

  procedure check_CalcRetSaving(OS: TNxCustomObjectSpace; Emp_ID: String; Fieldcode: string; value: string; clsid: string);
  var
    mSQL: string;
    mContext: TNxContext;
  begin
    mSQL := 'INSERT INTO userwgdata (ID, FIELDCODE,STRINGFIELDVALUE,CLSID) values (''' + Emp_ID + ''',''' + Fieldcode +''',''' + value +''',''' + clsid +''' )';
    try
      mContext := NxCreateContext(OS);
      try
        mContext.SQLExecute(mSQL);
      finally
        mContext.Free;
      end;
    except
    end;
  end;




begin
end.
begin
end.