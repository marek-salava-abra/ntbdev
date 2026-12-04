
{GetPictureFullPath}

function GetPictureFullPath(AReportHelper:TNxQRScriptHelper;AUser_ID:String):String;
var
  mUserBO: TNxCustomBusinessObject;
  mGenFolder, mRazitkaFolder, mFullPath, mPictureName: string;
begin
  if CFxNxRuntime.NxGetEnvironmentType = reRuntimeExe then begin
    mGenFolder:= NxEvalParametersExprAsString(AReportHelper.ObjectSpace, nil, 'NxGetSpecialFolder(11)');
  end else begin
    mGenFolder:= 'C:\AbraGen\';
  end;
  mRazitkaFolder:= '_razitka\';
  mUserBO:= AReportHelper.ObjectSpace.CreateObject(Class_SecurityUser);
  try
    mUserBO.Load(AUser_ID, nil);
    mPictureName:= mUserBO.GetFieldValueAsString('Address_ID.Recipient');
  finally
    mUserBO.Free;
  end;
  mFullPath:= mGenFolder+mRazitkaFolder+mPictureName;
  Result:= mFullPath;
end;


{GetMaterialStatus}

function GetMaterialStatus(AReportHelper:TNxQRScriptHelper; ASAF_ID:String):String;
var
  mRowReq, mSum, mAllReq: Extended;
  mStoreCardsList, mStoreList, mStoreQuantities, mRequirements: TStringList;
  mOS: TNxCustomObjectSpace;
  mSAFBO: TNxCustomBusinessObject;
  mSAFRows: TNxCustomBusinessMonikerCollection;
  i, j, mRowCount, mCoveredCount: integer;
  mArray: array of Double;
  mNoMaterial: boolean;
begin
  mNoMaterial:= true;
  mOS:= AReportHelper.ObjectSpace;

  mRequirements:= TStringList.Create;
  mSAFBO:= mOS.CreateObject(Class_ServiceAssemblyForm);
  try
    mSAFBO.Load(ASAF_ID, nil);
    mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));
    mRowCount:= 0;
    mCoveredCount:= 0;
    mAllReq:= 0;
    for i:= 0 to mSAFRows.Count -1 do begin
      mStoreCardsList:= TStringList.Create;
      mStoreList:= TStringList.Create;
      try
        if mSAFRows.BusinessObject[i].GetFieldValueAsInteger('ItemType') = 1 then begin
          mRowCount:= mRowCount + 1;
          mStoreCardsList.Add(mSAFRows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID'));
          mStoreList.Add(mSAFRows.BusinessObject[i].GetFieldValueAsString('Store_ID'));
          mRowReq:= mSAFRows.BusinessObject[i].GetFieldValueAsFloat('Quantity') - mSAFRows.BusinessObject[i].GetFieldValueAsFloat('QuantityDelivered') + mSAFRows.BusinessObject[i].GetFieldValueAsFloat('QuantityReturned');
          NxGetAvailableQuantity(mOS, mStoreCardsList, mStoreList, Date, true, mArray);
          mAllReq:= mOS.SQLSelectFirstAsExtended(
            ' SELECT SUM(SAF2.Quantity - SAF2.QuantityDelivered + SAF2.QuantityReturned) '+
            ' FROM ServiceAssemblyForms2 SAF2 '+
            ' JOIN ServiceAssemblyForms SAF ON SAF.ID = SAF2.Parent_ID '+
            ' WHERE (SAF.AssemblyState < 3) AND (SAF2.ItemType = 1) '+
            ' AND ((SAF2.Quantity - SAF2.QuantityDelivered + SAF2.QuantityReturned) > 0) '+
            ' AND StartDate$DATE <='+NxFloatToIBStr(mSAFBO.GetFieldValueAsDateTime('StartDate$DATE'))+
            ' AND SAF2.StoreCard_ID= '+QuotedStr(mSAFRows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID'))+
            ' AND SAF2.Store_ID= '+QuotedStr(mSAFRows.BusinessObject[i].GetFieldValueAsString('Store_ID')), 0);


          //mSum:= mArray[0] - mRowReq;
          mSum:= mArray[0] - mAllReq;
          if mSum >= 0 then mCoveredCount:= mCoveredCount + 1;
          mNoMaterial:= false;
        end;
      finally
        mStoreCardsList.Free;
        mStoreList.Free;
      end;
    end;
    if mNoMaterial = false then begin
      if mRowCount = mCoveredCount then
        Result:= 'Vše skladem';
      if mRowCount > mCoveredCount then
        Result:= 'Částečně skladem';
      if (mRowCount > 0) and (mCoveredCount = 0) then
        Result:= 'Mat. není skladem';
    end else begin
      Result := 'Bez materiálu';
    end;
  finally
    mSAFBO.Free;
  end;
end;

function CalculateSAFMaterials(AReportHelper:TNxQRScriptHelper; ARow_ID, AParent_ID, AStoreCard_ID, AStore_ID: string; ADate: TDateEdit): Integer;
var
  mDS: TMemoryDataset;
  mSelectedCard: string;
  mSCList, mStoreCardList, mStoreList: TStringList;
  i, mRowCount, mCoveredCount: Integer;
  mArray: array of double;
  mReqInTime, mRestQuantity: Extended;
  AOS: TNxCustomObjectSpace;
begin
  Result:= 0;
  AOS:= AReportHelper.ObjectSpace;
  mSCList:= TStringList.Create;
  mDS:= TMemoryDataset.Create(nil);
  try
    AOS.SQLSelect2(
      ' SELECT SAF2.ID AS Row_ID, '+
      ' SAF2.Parent_ID AS Parent_ID, '+
      ' SAF2.StoreCard_ID AS StoreCard_ID, '+
      ' (SAF2.Quantity - SAF2.QuantityDelivered + SAF2.QuantityReturned) AS Requirements, '+
      ' SAF2.Store_ID AS Store_ID, '+
      ' 0.0 AS StoreQuantity, '+
      ' SAF.StartDate$DATE AS SAFDate '+
      ' FROM ServiceAssemblyForms2 SAF2 '+
      ' JOIN ServiceAssemblyForms SAF ON SAF.ID = SAF2.Parent_ID '+
      ' JOIN StoreCards SC ON SC.ID = SAF2.StoreCard_ID '+
      ' WHERE (SAF.AssemblyState < 3) AND (SAF2.ItemType = 1) '+
      ' AND ((SAF2.Quantity - SAF2.QuantityDelivered + SAF2.QuantityReturned) > 0) '+
      ' ORDER BY StartDate$DATE ASC ', mDS);

    mDS.First;
    while not mDS.Eof do begin
      mDS.Edit;
      mStoreCardList:= TStringList.Create;
      mStoreList:= TStringList.Create;
      try
        mStoreCardList.Add(mDS.FieldByName('StoreCard_ID').AsString);
        mStoreList.Add(mDS.FieldByName('Store_ID').AsString);
        NxGetAvailableQuantity(AOS, mStoreCardList, mStoreList, Date, true, mArray);
        mReqInTime:= AOS.SQLSelectFirstAsExtended(
          ' SELECT SUM(SAF2.Quantity - SAF2.QuantityDelivered + SAF2.QuantityReturned) '+
          ' FROM ServiceAssemblyForms2 SAF2 '+
          ' JOIN ServiceAssemblyForms SAF ON SAF.ID = SAF2.Parent_ID '+
          ' WHERE (SAF.AssemblyState < 3) AND (SAF2.ItemType = 1) '+
          ' AND ((SAF2.Quantity - SAF2.QuantityDelivered + SAF2.QuantityReturned) > 0) '+
          ' AND StartDate$DATE <='+NxFloatToIBStr(mDS.FieldByName('SAFDate').AsFloat)+
          ' AND SAF2.StoreCard_ID= '+QuotedStr(mDs.FieldByName('StoreCard_ID').AsString)+
          ' AND SAF2.Store_ID= '+QuotedStr(mDS.FieldByName('Store_ID').AsString));
        mRestQuantity:= mArray[0] - mReqInTime;
        mDS.FieldByName('StoreQuantity').AsFloat:= mRestQuantity;
      finally
        mStoreCardList.Free;
        mStoreList.Free;
      end;
      mDS.Post;
      mDS.Next;
    end;


    mRowCount:= 0;
    mCoveredCount:= 0;
    mDS.First;
    while not mDS.Eof do begin
      if mDS.FieldByName('Parent_ID').AsString = AParent_ID then begin
         mRowCount:= mRowCount + 1;
        if mDS.FieldByName('StoreQuantity').AsFloat = 0 then begin
          mCoveredCount:= mCoveredCount + 1;
        end;
      end;
      mDS.Next;
    end;

    if mRowCount = 0 then
      Result:= -1;
    if (mRowCount > 0) and (mCoveredCount = 0) then
      Result:= 0;
    if (mCoveredCount > 0) and (mCoveredCount < mRowCount) then
      Result:= 1;
    if mCoveredCount = mRowCount then
      Result:= 2;
  finally
    mDS.Free;
  end;
end;


function CalculateMaterialStatusForSAF(AReportHelper:TNxQRScriptHelper; ASAF_ID: string): string;
var
  mSAFBO: TNxCustomBusinessObject;
  mSAFRow: TNxCustomBusinessMonikerCollection;
  i: integer;
begin

end;



begin
end.