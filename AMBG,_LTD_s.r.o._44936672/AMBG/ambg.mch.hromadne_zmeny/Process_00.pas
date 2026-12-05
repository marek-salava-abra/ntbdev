procedure AMBG_MCH_HromadneZmeny_Process_Run_UpdateFirm_00(mObjectSpace: TNxCustomObjectSpace);
  var
    mData: Array of TStringList;
    i: Integer;
    mDataRow: TStringList;
    mFirm_ID: String;
    mCountryCode: String;
    mCountryName: String;
    mSkupinaProdeje: String;
    mFirmBO: TNxCustomBusinessObject;

  begin
    OutputDebugString('nacitam data');
    mData:= AMBG_MCH_HromadneZmeny_Process_Run_UpdateFirm_00_GetData();
    OutputDebugString('data nactena, celkovy pocet zaznamu:' + IntToStr(Length(mData)));

    for i:= 0 to (Length(mData) - 1) do
      begin

        OutputDebugString('nacitam radek c:' + IntToStr(i + 1) + ' z ' + IntToStr(Length(mData)));
        mDataRow:= TstringList.Create();
        mDataRow:= mData[i];

        mFirm_ID:=        mDataRow.Values['ID'];
        mCountryCode:=    mDataRow.Values['COUNTRY_CODE'];
        mCountryName:=    mDataRow.Values['COUNTRY_NAME'];
        mSkupinaProdeje:= mDataRow.Values['SKUPINA_PRODEJ'];

        mFirmBO:= mObjectSpace.CreateObject(Class_Firm);
        if(mFirmBO.Test(mFirm_ID) = True) then
          begin

            mFirmBO.Load(mFirm_ID, nil);
            mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.CountryCode', mCountryCode);
            mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.Country', mCountryName);
            mFirmBO.SetFieldValueAsString('X_Skupina_Prodej', mSkupinaProdeje);
            mFirmBO.Save();

          end
        else
          begin
            OutputDebugString('firma s ID ' + mFirm_ID + ' nebyla nalezena');
          end;
      end;

  end;

// getovacka dat
function AMBG_MCH_HromadneZmeny_Process_Run_UpdateFirm_00_GetData(): Variant;
  var
    mData: Array of TStringList;
    mDataRow: TStringList;
  begin

    SetLength(mData, 0);

//    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['ID']:= 'BD01000101'; mDataRow.Values['COUNTRY_CODE']:= 'DE'; mDataRow.Values['COUNTRY_NAME']:= 'Deutschland'; mDataRow.Values['SKUPINA_PRODEJ']:= 'Zahraničí'; mData[Length(mData) - 1]:= mDataRow;
//    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['ID']:= '20KH000101'; mDataRow.Values['COUNTRY_CODE']:= 'CZ'; mDataRow.Values['COUNTRY_NAME']:= 'Česká republika'; mDataRow.Values['SKUPINA_PRODEJ']:= 'Tuzemsko'; mData[Length(mData) - 1]:= mDataRow;
//    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['ID']:= 'F750000101'; mDataRow.Values['COUNTRY_CODE']:= 'CZ'; mDataRow.Values['COUNTRY_NAME']:= 'Česká republika'; mDataRow.Values['SKUPINA_PRODEJ']:= 'Tuzemsko'; mData[Length(mData) - 1]:= mDataRow;

    Result:= mData;
  end;

begin
end.