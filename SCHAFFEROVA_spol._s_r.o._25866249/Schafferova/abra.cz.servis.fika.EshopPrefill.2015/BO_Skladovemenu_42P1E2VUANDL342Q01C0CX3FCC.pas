uses
  'abra.cz.servis.fika.EshopPrefill.2015.Common';

procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
{  // Predvypplneni CS nazvu pro eshop dle nazvu menu
  if Self.GetFieldValueAsString('X_Text_CS') = '' then begin
    Self.SetFieldValueAsString('X_Text_CS', Self.GetFieldValueAsString('Text'));
  end;
  // Predvypplneni SK nazvu pro eshop dle nazvu menu
  if Self.GetFieldValueAsString('X_Text_SK') = '' then begin
    Self.SetFieldValueAsString('X_Text_SK', Self.GetFieldValueAsString('Text'));
  end;

  // Predvypplneni EN nazvu pro eshop dle nazvu menu
  if Self.GetFieldValueAsString('X_Text_ENUS') = '' then begin
    Self.SetFieldValueAsString('X_Text_ENUS', Self.GetFieldValueAsString('Text'));
  end;

  // Predvypplneni DE nazvu pro eshop dle nazvu menu
  if Self.GetFieldValueAsString('X_Text_DE') = '' then begin
    Self.SetFieldValueAsString('X_Text_DE', Self.GetFieldValueAsString('Text'));
  end;


  // Predvypplneni CS URL nazvu pro eshop dle nazvu menu
  if Self.GetFieldValueAsString('X_UrlText_CS') = '' then begin
    Self.SetFieldValueAsString('X_UrlText_CS', Self.GetFieldValueAsString('Text'));
  end;
  // Predvypplneni SK URL nazvu pro eshop dle nazvu menu
  if Self.GetFieldValueAsString('X_UrlText_SK') = '' then begin
    Self.SetFieldValueAsString('X_UrlText_SK', Self.GetFieldValueAsString('Text'));
  end;

  // Predvypplneni EN URL nazvu pro eshop dle nazvu menu
  if Self.GetFieldValueAsString('X_UrlText_ENUS') = '' then begin
    Self.SetFieldValueAsString('X_UrlText_ENUS', Self.GetFieldValueAsString('Text'));
  end;

  // Predvypplneni DE URL nazvu pro eshop dle nazvu menu
  if Self.GetFieldValueAsString('X_UrlText_DE') = '' then begin
    Self.SetFieldValueAsString('X_UrlText_DE', Self.GetFieldValueAsString('Text'));
  end;  }
end;

procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
  mOrigBoolVal: Boolean;
begin
  try
    // Pokud dojde ke zmene priznaku pro zobrazeni na eshopu, tak se zalozi folder
    Self.GetOriginalValue_3(C_SmKeyField, mOrigBoolVal);
    if (mOrigBoolVal = False) and (Self.GetFieldValueAsBoolean(C_SmKeyField) = True) then begin
      CallCreateSmFolder(Self, False);
    end;
  finally
    mOrigBoolVal := nil;
  end;
end;


begin
end.