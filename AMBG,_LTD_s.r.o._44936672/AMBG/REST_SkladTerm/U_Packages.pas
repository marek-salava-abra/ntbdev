uses
  'REST_SkladTerm.U_Func',
  'REST_SkladTerm.U_FuncJSON',
  'StandardUnits.U_GetId';

function Put_GenerateNewPackage(AOS: TNxCustomObjectSpace; APath, AQueryParams, AResponse: TStringList): String;
var
  mSql, mPalletId, mStoreCardId: String;
  mNewPackage: TMemTable;
  mPackageJson: TJSONSuperObject;
begin
  mPackageJson := nil;
  if (APath.Count <> 1) then
  begin
    SetPlainResponse(AResponse, getString('wrong_parameters_count'), HTTP_SC_BadRequest);
    exit;
  end;

  mPalletId := AQueryParams.Values('palletId');
  mStoreCardId := AQueryParams.Values('storeCardId');

  mNewPackage := TMemTable.Create(nil);
  try
    GetNewPackageDataset(AOS, mPalletId, mNewPackage, mStoreCardId);
    mPackageJson := REST_jsonCreate_FromDataSetRow(mNewPackage, nil);
    SetResponse(AResponse, mPackageJson.AsJson);
  finally
    mNewPackage.Free;
    if Assigned(mPackageJson) then
      mPackageJson.Free;
  end;
end;

function Put_GenerateNewPallet(AOS: TNxCustomObjectSpace; APath, AQueryParams, AResponse: TStringList): String;
var
  mId, mSql, mStoreCardId, mPalletStoreCardId: String;
  mNewPackage, mNewPallet: TMemTable;
  mPackageJson, mPalletJson: TJSONSuperObject;
  json: TJSONSuperObject;
begin
  mPackageJson := nil;
  mPalletJson := nil;
  if (APath.Count <> 1) then
  begin
    SetPlainResponse(AResponse, getString('wrong_parameters_count'), HTTP_SC_BadRequest);
    exit;
  end;

  mStoreCardId := AQueryParams.Values('packageStoreCardId');
  mPalletStoreCardId := AQueryParams.Values('palletStoreCardId');

  mNewPackage := TMemTable.Create(nil);
  mNewPallet := TMemTable.Create(nil);
  json := TJSONSuperObject.CreateByDataType(jtObject);
  try
    GetNewPalletDataset(AOS, mNewPallet, mPalletStoreCardId);
    mNewPallet.First;

    GetNewPackageDataset(AOS, mNewPallet.FieldByName('ID').AsString, mNewPackage, mStoreCardId);
    mNewPackage.First;

    mPackageJson := REST_jsonCreate_FromDataSetRow(mNewPackage, nil);
    mPalletJson := REST_jsonCreate_FromDataSetRow(mNewPallet, nil);

    json.O['pack'] := mPackageJson;
    json.O['pallet'] := mPalletJson;

    SetResponse(AResponse, json.AsJson);
  finally
    mNewPackage.Free;
    mNewPallet.Free;
    json.Free;
    if Assigned(mPackageJson) then
      mPackageJson.Free;
    if Assigned(mPalletJson) then
      mPalletJson.Free;
  end;
end;

function Put_SavePalletDimensions(AOS: TNxCustomObjectSpace; APath: TStringList; ABody: String; AResponse: TStringList): String;
var
  inputJson: TJSONSuperObject;
  mBO: TNxCustomBusinessObject;
begin
  if (APath.Count <> 1) then
  begin
    SetPlainResponse(AResponse, getString('wrong_parameters_count'), HTTP_SC_BadRequest);
    exit;
  end;

  AOS.StartTransaction(taReadCommited);
  try
    inputJson := TJSONSuperObject.ParseString(ABody, True);
    try
      mBO := AOS.CreateObject(Class_PalletsWMS);
      try
        mBO.ExplicitTransaction := True;
        mBO.Load(REST_getJSONStr(inputJson, 'id'));
        mBO.SetFieldValueAsInteger('X_Width', REST_getJSONInt(inputJson, 'width'));
        mBO.SetFieldValueAsInteger('X_Height', REST_getJSONInt(inputJson, 'height'));
        mBO.SetFieldValueAsInteger('X_Length', REST_getJSONInt(inputJson, 'length'));
        mBO.Save;
      finally
        mBO.Free;
      end;

      SetResponse(AResponse, PlainResponse(''));

      AOS.Commit;
    finally
      inputJson.Free;
    end;
  except
    AOS.Rollback;
    SetPlainResponse(AResponse, ExceptionMessage, HTTP_SC_ExpectationFailed);
  end;
end;

procedure GetNewPackageDataset(AOS: TNxCustomObjectSpace; APalletId: String; var APackage: TMemTable; APackageType_ID: String);
var
  mSql, mPackageId: String;
begin
  mPackageId := GenerateNewPackage(AOS, Class_PackagesWMS, APalletId, APackageType_ID);
  mSql :=
    'select' + nxCrLf +
    '  DRD.ID as "id",' + nxCrLf +
    '  DRD.Code as "code",' + nxCrLf +
    '  DRD.Name as "name",' + nxCrLf +
    '  DRD.X_Pallet_ID as "palletId"' + nxCrLf +
    'from DefRollData DRD' + nxCrLf +
    'where' + nxCrLf +
    '  DRD.ClSID = ' + QuotedStr(Class_PackagesWMS) + nxCrLf +
    '  and DRD.ID = ' + QuotedStr(mPackageId);
    AOS.SQLSelect2(mSql, APackage);
end;

procedure GetNewPalletDataset(AOS: TNxCustomObjectSpace; var APallet: TMemTable; APalletType_ID: String);
var
  mSql, mPalletId: String;
begin
  mPalletId := GenerateNewPackage(AOS, Class_PalletsWMS, '', APalletType_ID);
  mSql :=
    'select' + nxCrLf +
    '  DRD.ID as "id",' + nxCrLf +
    '  DRD.Code as "code",' + nxCrLf +
    '  DRD.Name as "name",' + nxCrLf +
    '  DRD.X_Width as "width",' + nxCrLf +
    '  DRD.X_Height as "height",' + nxCrLf +
    '  DRD.X_Length as "length"' + nxCrLf +
    'from DefRollData DRD' + nxCrLf +
    'where' + nxCrLf +
    '  DRD.ClSID = ' + QuotedStr(Class_PalletsWMS) + nxCrLf +
    '  and DRD.ID = ' + QuotedStr(mPalletId);
    AOS.SQLSelect2(mSql, APallet);
end;

function GenerateNewPackage(AOS: TNxCustomObjectSpace; AClass: String; APalletId: String = ''; APackageType: String = ''): String;
var
  mSql: String;
  mBO: TNxCustomBusinessObject;
begin
  mBO := AOS.CreateObject(AClass);
  try
    mBO.ExplicitTransaction := AOS.InTransaction;
    mBO.New;
    mBO.Prefill;

    if AClass = Class_PackagesWMS then
    begin
      mBO.SetFieldValueAsString('X_Pallet_ID', APalletId);
      mBO.SetFieldValueAsString('X_PackageType_ID', APackageType);
    end
    else
      mBO.SetFieldValueAsString('X_PalletType_ID', APackageType);

    mBO.Save;
    Result := mBO.OID;
  finally
    mBO.Free;
  end;
end;

begin
end.