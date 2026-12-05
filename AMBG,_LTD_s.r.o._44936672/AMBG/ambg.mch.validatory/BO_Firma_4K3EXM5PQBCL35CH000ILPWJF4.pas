procedure Validate_Hook(mFirmBO: TNxCustomBusinessObject; var AResult: Boolean);
  var
    mFirmOfficeList: TNxCustomBusinessMonikerCollection;
    mFirmOffice_BO: TNxCustomBusinessObject;
    mFirmOffice_Name: String;
    i: Integer;
    err: Boolean;
  begin
    if(mFirmBO.GetFieldValueAsString('ResidenceAddress_ID.Country') = '') then
      begin
        AResult:= False;
        mFirmBO.AddValidateError(mFirmBO.GetFieldCode('ResidenceAddress_ID.Country'), 'Není vyplněná země.');
      end
    else if(mFirmBO.GetFieldValueAsString('ResidenceAddress_ID.CountryCode') = '') then
      begin
        AResult:= False;
        mFirmBO.AddValidateError(mFirmBO.GetFieldCode('ResidenceAddress_ID.CountryCode'), 'Není vyplněný Kód země.');
      end;

    // kontroluji ze neni v nazvu provozovny nebvalidni znak
    err:= False;
    mFirmOfficeList:= mFirmBO.GetLoadedCollectionMonikerForFieldCode(mFirmBO.GetFieldCode('FirmOffices'));
    OutputDebugString('Validace nazvu provozovny');
    for i:= 0 to mFirmOfficeList.Count() - 1 do
      begin
        mFirmOffice_BO:= mFirmOfficeList.BusinessObject(i);
        mFirmOffice_Name:= mFirmOffice_BO.GetFieldValueAsString('Name');
        if(NxCharPos(chr(10), mFirmOffice_Name) > 0) then begin OutputDebugString('Enter');     err:= True; end;
        if(NxCharPos(chr(9),  mFirmOffice_Name) > 0) then begin OutputDebugString('Tabulator'); err:= True; end;
        if(NxCharPos(chr(59), mFirmOffice_Name) > 0) then begin OutputDebugString('Středník');  err:= True; end;
        if(NxCharPos(chr(34), mFirmOffice_Name) > 0) then begin OutputDebugString('Uvozovky');  err:= True; end;
        if(NxCharPos(chr(39), mFirmOffice_Name) > 0) then begin OutputDebugString('Apostrof');  err:= True; end;
      end;
    if(err = True) then
      begin
        AResult:= False;
        mFirmBO.AddValidateError(nil, 'Provozovna obsahuje v názvu nevalidní znak (enter, středník, tabulátor, uvozovky...');
      end;

  end;

begin
end.