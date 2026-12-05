procedure AMBG_MCH_HromadneZmeny_Process_Run_UpdateStore_03(mObjectSpace: TNxCustomObjectSpace);
  var
    mData: Array of TStringList;
    i: Integer;
    mDataRow: TStringList;
    mStore_ID: String;
    mStore_Type: String;
    mStoreBO: TNxCustomBusinessObject;

  begin
    OutputDebugString('nacitam data');
    mData:= AMBG_MCH_HromadneZmeny_Process_Run_UpdateStore_03_GetData();
    OutputDebugString('data nactena, celkovy pocet zaznamu:' + IntToStr(Length(mData)));

    for i:= 0 to (Length(mData) - 1) do
      begin

        OutputDebugString('nacitam radek c:' + IntToStr(i + 1) + ' z ' + IntToStr(Length(mData)));
        mDataRow:= TstringList.Create();
        mDataRow:= mData[i];

        mStore_ID:= mDataRow.Values['Store_ID'];
        mStore_Type:= mDataRow.Values['Store_Type'];

        OutputDebugString('  objekt id: ' + mStore_ID);

        mStoreBO:= mObjectSpace.CreateObject(Class_Store);

        if(mStoreBO.Test(mStore_ID) = True) then
          begin

            mStoreBO.Load(mStore_ID, nil);
            mStoreBO.SetFieldValueAsString('X_Type', mStore_Type);
            mStoreBO.Save();

          end

        else
          begin
            OutputDebugString('Sklad s ID ' + mStore_ID + ' nebyl nalezen');
          end;

      end;

  end;

// getovacka dat
function AMBG_MCH_HromadneZmeny_Process_Run_UpdateStore_03_GetData(): Variant;
  var
    mData: Array of TStringList;
    mDataRow: TStringList;
  begin

    SetLength(mData, 0);

    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '3630000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '8100000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '9100000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'I100000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'J100000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'K100000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'L100000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'O100000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'P100000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'Z100000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '6200000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '7200000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '8200000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'A200000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'G200000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'J200000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'M200000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'O200000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'R200000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'V200000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'W200000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'Y200000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '3300000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '7300000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '9300000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'A300000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'F300000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'J300000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'K300000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'N300000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'O300000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'P300000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'Q300000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'R300000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'V300000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= 'W300000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '3100000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '4100000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1500000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '2500000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '3500000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '4500000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '2600000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '3600000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1B00000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1C00000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1D00000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1E00000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '2E00000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '3E00000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '4E00000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1F00000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '2F00000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1H00000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '2I00000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1K00000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1M00000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '4M00000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1Q00000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '2Q00000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '3R00000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1T00000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1V00000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1X00000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1310000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1610000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1710000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1810000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1910000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1B10000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1C10000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '2C10000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '3C10000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '2K10000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '2M10000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '3M10000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '4M10000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1O10000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1P10000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1T10000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '2T10000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1U10000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '2U10000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1V10000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '3V10000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '4Z10000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1020000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '2020000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1420000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '2630000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1920000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1B20000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '2G20000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1H20000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '2K20000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1Q20000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1T20000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '2W20000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1130000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1330000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1I30000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1N30000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1P30000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1W30000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1540000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1640000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1940000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1O40000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1Q40000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1X40000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1850000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '2B50000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '2J50000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '3J50000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1P50000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1Q50000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1R50000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1V50000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;
    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['Store_ID']:= '1Y80000101'; mDataRow.Values['Store_Type']:= 'Z2CF100101'; mData[Length(mData) - 1]:= mDataRow;

    Result:= mData;
  end;

begin
end.