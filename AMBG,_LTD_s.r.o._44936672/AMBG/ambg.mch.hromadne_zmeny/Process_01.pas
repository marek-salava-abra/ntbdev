procedure AMBG_MCH_HromadneZmeny_Process_Run_UpdateStoreCard_01(mObjectSpace: TNxCustomObjectSpace);
  var
    mData: Array of TStringList;
    i: Integer;
    mDataRow: TStringList;
    mStoreCard_ID: String;
    mProducer_ID: String;
    mBrand_ID: String;
    mStoreCardBO: TNxCustomBusinessObject;

  begin
    OutputDebugString('nacitam data');
    mData:= AMBG_MCH_HromadneZmeny_Process_Run_UpdateStoreCard_01_GetData();
    OutputDebugString('data nactena, celkovy pocet zaznamu:' + IntToStr(Length(mData)));

    for i:= 0 to (Length(mData) - 1) do
      begin

        OutputDebugString('nacitam radek c:' + IntToStr(i + 1) + ' z ' + IntToStr(Length(mData)));
        mDataRow:= TstringList.Create();
        mDataRow:= mData[i];

        mStoreCard_ID:= mDataRow.Values['StoreCard_ID'];
        mProducer_ID:=  mDataRow.Values['Producer_ID'];
        mBrand_ID:=     mDataRow.Values['Brand_ID'];

        OutputDebugString('  objekt id: ' + mStoreCard_ID);

        mStoreCardBO:= mObjectSpace.CreateObject(Class_StoreCard);
        if(mStoreCardBO.Test(mStoreCard_ID) = True) then
          begin

            mStoreCardBO.Load(mStoreCard_ID, nil);
            mStoreCardBO.SetFieldValueAsString('Producer_ID', mProducer_ID);
            mStoreCardBO.SetFieldValueAsString('X_Nova_Polozka', mBrand_ID);
            mStoreCardBO.Save();

          end
        else
          begin
            OutputDebugString('Skladová karta s ID ' + mStoreCard_ID + ' nebyla nalezena');
          end;
      end;

  end;

// getovacka dat
function AMBG_MCH_HromadneZmeny_Process_Run_UpdateStoreCard_01_GetData(): Variant;
  var
    mData: Array of TStringList;
    mDataRow: TStringList;
  begin

    SetLength(mData, 0);

//    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['StoreCard_ID']:= 'WOM0000101'; mDataRow.Values['Producer_ID']:= 'O120000101'; mDataRow.Values['Brand_ID']:= 'H100000101'; mData[Length(mData) - 1]:= mDataRow;
//    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['StoreCard_ID']:= 'WPE0000101'; mDataRow.Values['Producer_ID']:= 'K120000101'; mDataRow.Values['Brand_ID']:= 'H100000101'; mData[Length(mData) - 1]:= mDataRow;
//    SetLength(mData, Length(mData) + 1); mDataRow:= TStringList.Create(); mDataRow.Values['StoreCard_ID']:= 'WPG2000101'; mDataRow.Values['Producer_ID']:= '2LD0000101'; mDataRow.Values['Brand_ID']:= 'H100000101'; mData[Length(mData) - 1]:= mDataRow;

    Result:= mData;
  end;

begin
end.