procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
  mAdrBo: TNxCustomBusinessObject;
  mAdrMon: TNxBusinessMoniker;
  mUserID: String;
begin
  try
    // pouze pro uzivatele z eshopu - RASO
    mUserID:= NxGetActualUserID(Self.ObjectSpace);
    if(mUserID = '1X00000101') then
      begin
        // Eshop  - pro vypocet postovneho je nutno urcit zemi
        mAdrMon := Self.GetMonikerForFieldCode(Self.GetFieldCode('ResidenceAddress_ID'));
        mAdrBo := mAdrMon.BusinessObject;
        if Assigned(mAdrBo) then begin
          if mAdrBo.GetFieldValueAsString('Country') = '' then begin
            mAdrBo.SetFieldValueAsString('Country', 'Česká republika');
            mAdrBo.SetFieldValueAsString('CountryCode', 'CZ');
          end;
        end;
      end;
  finally
    mAdrBo := nil;
    mAdrMon := nil;
  end;
end;


begin
end.