function getImageContentApi(mReportHelper: TNxQRScriptHelper; mStoreCard_ID: String; mPhotoNumber: String): String;
  begin
    Result:= getImageContent(mReportHelper.ObjectSpace, mStoreCard_ID, StrToInt(mPhotoNumber));
  end;

function getImageContent(mObjectSpace: TNxCustomObjectSpace; mStoreCard_ID: String; mPhotoNumber: Integer): String;
  var
    mResult: String;
    mSqlQuery: String;
    mSqlResult: TStringList;
    mPicture_ID: String;
    mPictureBO: TNxCustomBusinessObject;
    mPicture: TPicture;
    mStream: TMemoryStream;
    mFileName: String;
  begin

    mResult:= '';

    mSqlQuery:= 'SELECT TOP 1 SCP.Picture_ID AS P_ID FROM StoreCardPictures SCP WHERE (SCP.Parent_ID = ' + QuotedStr(mStoreCard_ID) + ') AND (SCP.PosIndex = ' + IntToStr(mPhotoNumber) + ')';
    mSqlResult:= TStringList.Create();
    mObjectSpace.SQLSelect(mSqlQuery, mSqlResult);

    if(mSqlResult.Count() = 1) then
      begin

        mPicture_ID:= mSqlResult[0];
        mPictureBO:= mObjectSpace.CreateObject(Class_Picture);
        mPictureBO.Load(mPicture_ID, nil);

        mStream:= TMemoryStream.Create();
        mStream.SetBytes(mPictureBO.GetFieldValueAsBytes('BlobData'));

        mPicture:= TPicture.Create();
        mPicture.LoadMultiFormatFromStream(mStream);

        mFileName:= '\\SERVER\Server-DATA\Reporting MCH\images\' + mStoreCard_ID + '_' + IntToStr(mPhotoNumber) + '.jpg';
        mPicture.SaveToFile(mFileName);

        mResult:= mFileName;

      end;

    Result:= mResult;
  end;

begin
end.