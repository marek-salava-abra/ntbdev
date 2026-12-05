procedure AMBG_MCH_HromadneZmeny_Process_Run_UpdateFirms_02(mObjectSpace: TNxCustomObjectSpace);
  var
    mData: Array of TStringList;
    i: Integer;
    mDataRow: TStringList;
    mFirm_ID: String;
    mFirm_Code: String;
    mFirm_Name: String;
    mType: String;
    mAddress_City: String;
    mAddress_PostCode: String;
    mAddress_Phone1: String;
    mAddress_Phone2: String;
    mAddress_Email: String;
    mFirmBO: TNxCustomBusinessObject;
    mAddress_ID: String;
    mAddressBO: TNxCustomBusinessObject;

  begin
    OutputDebugString('nacitam data');
    mData:= AMBG_MCH_HromadneZmeny_Process_Run_UpdateFirms_02_GetData();
    OutputDebugString('data nactena, celkovy pocet zaznamu:' + IntToStr(Length(mData)));

    for i:= 0 to (Length(mData) - 1) do
      begin

        OutputDebugString('nacitam radek c:' + IntToStr(i + 1) + ' z ' + IntToStr(Length(mData)));
        mDataRow:= TstringList.Create();
        mDataRow:= mData[i];

        mFirm_ID:= mDataRow.Values['Firm_ID'];
        mFirm_Code:= mDataRow.Values['Code'];
        mFirm_Name:= mDataRow.Values['Name'];
        if(mDataRow.Values['Type'] = 'Nepřiřazeno') then mType:= '0' else if(mDataRow.Values['Type'] = 'Dodavatel') then mType:= '1' else if(mDataRow.Values['Type'] = 'Odběratel') then mType:= '2' else mType:= '0';
        mAddress_City:= mDataRow.Values['City'];
        mAddress_PostCode:= mDataRow.Values['PostCode'];
        mAddress_Phone1:= mDataRow.Values['Phone1'];
        mAddress_Phone2:= mDataRow.Values['Phone2'];
        mAddress_Email:= mDataRow.Values['Email'];

        OutputDebugString('  objekt id: ' + mFirm_ID);

        mFirmBO:= mObjectSpace.CreateObject(Class_Firm);

        if(mFirmBO.Test(mFirm_ID) = True) then
          begin

            mFirmBO.Load(mFirm_ID, nil);
            mFirmBO.SetFieldValueAsString('Code', mFirm_Code);
            mFirmBO.SetFieldValueAsString('Name', mFirm_Name);
            mFirmBO.SetFieldValueAsString('X_TypeOfFirm', mType);
            mFirmBO.Save();
            mFirmBO.Refresh();

            mAddress_ID:= mFirmBO.GetFieldValueAsString('ResidenceAddress_ID');
            mAddressBO:= mObjectSpace.CreateObject(Class_Address);
            mAddressBO.Load(mAddress_ID, nil);
            mAddressBO.SetFieldValueAsString('City', mAddress_City);
            mAddressBO.SetFieldValueAsString('PostCode', copy(mAddress_PostCode, 1, 10));
            mAddressBO.SetFieldValueAsString('PhoneNumber1', mAddress_Phone1);
            mAddressBO.SetFieldValueAsString('PhoneNumber2', mAddress_Phone2);
            mAddressBO.SetFieldValueAsString('EMail', mAddress_Email);
            mAddressBO.Save();

          end

        else
          begin
            OutputDebugString('Firma s ID ' + mFirm_ID + ' nebyla nalezena');
          end;

      end;

  end;

// getovacka dat
function AMBG_MCH_HromadneZmeny_Process_Run_UpdateFirms_02_GetData(): Variant;
  var
    mData: Array of TStringList;
    mDataRow: TStringList;
  begin

    SetLength(mData, 0);

//    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Firm_ID']:= '32H1000101'; mDataRow.Values['Code']:= 'Nepřiřazeno'; mDataRow.Values['Name']:= 'STYLEX'; mDataRow.Values['Type']:= 'Nepřiřazeno'; mDataRow.Values['City']:= 'Nepřiřazeno'; mDataRow.Values['PostCode']:= 'Nepřiřazeno'; mDataRow.Values['Phone1']:= '+972-52-4520918'; mDataRow.Values['Phone2']:= ''; mDataRow.Values['Email']:= 'tamir@stylex.co.il'; mData[Length(mData) - 1]:= mDataRow;

    Result:= mData;
  end;

begin
end.