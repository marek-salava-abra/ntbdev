uses
  'abra.cz.servis.fika.EshopPrefill.2013-AMBG.Common';

procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
  mEncoding: TEncoding;
begin
  mEncoding := TEncoding.Create;
  try
    if not (osDeleting in self.InternalState) then begin
      // Vypleni paraovaci karty. Je nutne parovat i sam na sebe.
      if (Self.GetFieldValueAsString('X_Eshop_Group_SC_ID') = '') or (Self.GetFieldValueAsString('X_Eshop_Group_SC_ID') = '0000000000') then begin
        Self.SetFieldValueAsString('X_Eshop_Group_SC_ID', Self.OID);
      end;
      // Predvypplneni CS nazvu pro eshop dle nazvu karty
      if Self.GetFieldValueAsString('X_Eshop_Name_CS') = '' then begin
        Self.SetFieldValueAsString('X_Eshop_Name_CS', Self.GetFieldValueAsString('ShortName'));
      end;
      // Predvypplneni SK nazvu pro eshop dle nazvu karty
      if Self.GetFieldValueAsString('X_Eshop_Name_SK') = '' then begin
        Self.SetFieldValueAsString('X_Eshop_Name_SK', Self.GetFieldValueAsString('ShortName'));
      end;
      if Self.GetFieldValueAsString('X_DocumentsPath') = '' then begin
        Self.SetFieldValueAsString('X_DocumentsPath', NxTrim(mEncoding.RemoveDiacritics(ReplaceChar(Self.GetFieldValueAsString('Code'),'-',0)),' '));
      end;
    end;
  finally
    mEncoding.Free;
  end;
end;

procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
  mOrigBoolVal: Boolean;
begin
  try
    // Pokud dojde ke zmene priznaku pro zobrazeni na eshopu, tak se zalozi folder
    Self.GetOriginalValue_3(C_ScKeyField, mOrigBoolVal);
    if (mOrigBoolVal = False) and (Self.GetFieldValueAsBoolean(C_ScKeyField) = True) then begin
      CallCreateScFolder(Self, False);
    end;
  finally
    mOrigBoolVal := nil;
  end;
end;


procedure CanDelete_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
  mSqlData: TStringList;
begin
  mSqlData := TStringList.Create;
  try
    Self.ObjectSpace.SQLSelect('SELECT SC.X_Eshop_Group_SC_ID ' +
                                ' FROM StoreCards SC '+
                                ' WHERE SC.ID <> ' + QuotedStr(Self.OID) +
                                  ' AND SC.X_Eshop_Group_SC_ID = ' + QuotedStr(Self.OID), mSqlData);
    if mSqlData.Count > 0 then begin
      Self.AddValidateError(0, 'Kartu není možné smazat, protože je použita pro e-shop jako párovací karta pro variantní zobrazení.');
      AResult := False;
    end;
  finally
    mSqlData.Free;
  end;
end;


procedure BeforeDelete_Hook(Self: TNxCustomBusinessObject);
var
  mPairedSCs: TStringList;
  i: Integer;
begin
  mPairedSCs:=TStringList.Create;
  self.ObjectSpace.SQLSelect(
    'select distinct(id) from storecards where X_Eshop_Group_SC_ID ='+QuotedStr(self.OID)
  ,mPairedSCs);

  if mPairedSCs.Count > 0 then begin
    for i:=0 to mPairedSCs.Count - 1 do begin
      self.ObjectSpace.SQLExecute('update storecards set X_Eshop_Group_SC_ID = '''' where id = '+QuotedStr(mPairedSCs[i]),nil);
    end;
  end;

  mPairedSCs.Free;
end;


begin
end.