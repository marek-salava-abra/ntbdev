function getStoreDelaySub(pmContext: TNxContext; psBoCode: string; pdDate: TDate; pbAtyp, pbExpr: boolean): string;
var
  ldDate: TDate;
begin
  ldDate := getStoreDelaySubDate(pmContext.GetObjectSpace, psBoCode, pdDate, pbAtyp, pbExpr);
  if ldDate < 1 then
    Result := '-datum naskladnění nelze určit (neobvyklý kód zakázky nebo chybí záznamy v číselníku kapacit)-'
  else Result := DateToStr(ldDate);
end;

function getStoreDelaySubDate(poOs: TNxCustomObjectSpace; psBoCode: string; pdDate: TDate; pbAtyp, pbExpr: boolean): TDate;
var
  liDays: integer;
  lsSql, lsAtyp: string;
  laSql: TStringList;
begin
  liDays := 0;
  Result := 0;
  if psBoCode = '' then exit;

  // počet počítaných dnů
  if pbExpr then lsSql := 'expres'
  else lsSql := 'standard';
  lsSql := 'SELECT ud.stringFieldValue' //--drd.id, drd.code,
    + #13#10 + 'FROM defRollData drd'
      + #13#10 + 'LEFT JOIN userFieldDefs ufd ON ufd.clsid=drd.clsid'
      + #13#10 + 'LEFT JOIN UserFieldDefs2 uf2 ON UFD.ID=uf2.Parent_ID AND lower(uf2.FieldName)=''max_doba_' + lsSql + ''''
      + #13#10 + 'LEFT JOIN UserData ud ON ud.FieldCode=uf2.FieldCode AND ud.ID=drd.ID AND ud.CLSID=UFD.CLSID'
    + #13#10 + 'where drd.clsid = ''I4W1NZ3IIU5OZHRVFPGGXLOVJ4'''
      + #13#10 + 'and drd.code = ''' + psBoCode[Length(psBoCode)] + '''';
  laSql := TStringList.Create;
  try
    poOs.SQLSelect(lsSql, laSql);
    if laSql.Count <= 0 then exit;
    liDays := StrToInt(laSql[0]);

    // počítají se pouze dny, na které je plánována nenulová kapacita
    if pbAtyp then
      lsAtyp := '_atyp'
    else
      lsAtyp := '';
    lsSql := 'select drdCap.x_dateFrom'
      + #13#10 + 'from defRollData drdCap'
      + #13#10 + 'where drdCap.clsid = ''3QC0BBFEEZQOPBKRXHTNICM4IG'''
        + #13#10 + 'and drdCap.x_dateFrom > ' + IntToStr(Trunc(pdDate))
      + #13#10 + 'group by drdCap.x_dateFrom'
      + #13#10 + 'having sum(drdCap.x_capacity' + lsAtyp + ') > 0'
      + #13#10 + 'order by drdCap.x_dateFrom';
    poOs.SQLSelect(lsSql, laSql);
    if laSql.Count < liDays then exit;
    Result := StrToFloat(laSql[liDays-1]);
  finally
    laSql.Free;
  end;
end;

begin
end.