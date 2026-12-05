uses
  'abra.cz.servis.fika.EshopPrefill.2013-AMBG.Common';

procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  // Predvypplneni CS nazvu pro eshop dle nazvu menu
  if Self.GetFieldValueAsString('X_Text_CS') = '' then begin
    Self.SetFieldValueAsString('X_Text_CS', Self.GetFieldValueAsString('Text'));
  end;
  // Predvypplneni SK nazvu pro eshop dle nazvu menu
  if Self.GetFieldValueAsString('X_Text_SK') = '' then begin
    Self.SetFieldValueAsString('X_Text_SK', Self.GetFieldValueAsString('Text'));
  end;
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