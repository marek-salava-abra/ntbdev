uses 'eu.abra.rone_automaticka_fakturace.uScFuncOS',
     'eu.abra.rone_automaticka_fakturace.Constants';
     
const
  cSQLFB = 'select A.ID from DEFROLLDATA A '+
         ' left join UserData U3 on U3.ID = A.ID and U3.CLSID = ''LEROJM1DNHX43303RHGXPJJBGG'' and U3.FieldCode = (select FieldCode from USERFIELDDEFS2 UF2 left join USERFIELDDEFS UF on UF.ID=UF2.Parent_ID where UF.CLSID = A.CLSID and Upper(UF2.Fieldname) = ''PROCESSINGTYPE'' and UF2.System=''N'' and UF2.ExtraField=''N'')'+
         ' left join UserData U1 on U1.ID = A.ID and U1.CLSID = ''LEROJM1DNHX43303RHGXPJJBGG'' and U1.FieldCode = (select FieldCode from USERFIELDDEFS2 UF2 left join USERFIELDDEFS UF on UF.ID=UF2.Parent_ID where UF.CLSID = A.CLSID and Upper(UF2.Fieldname) = ''DOCUMENTTYPE'' and UF2.System=''N'' and UF2.ExtraField=''N'')'+
         ' left join UserData U2 on U2.ID = A.ID and U2.CLSID = ''LEROJM1DNHX43303RHGXPJJBGG'' and U2.FieldCode = (select FieldCode from USERFIELDDEFS2 UF2 left join USERFIELDDEFS UF on UF.ID=UF2.Parent_ID where UF.CLSID = A.CLSID and Upper(UF2.Fieldname) = ''ORDNUMBER'' and UF2.System=''N'' and UF2.ExtraField=''N'')'+
         ' where A.CLSID = ''LEROJM1DNHX43303RHGXPJJBGG'' and A.Hidden <> ''A'' and Coalesce (U3.stringfieldvalue, ''0'') = ''%s'' and U1.stringfieldvalue = ''%s'' '+
         '  order by cast (Coalesce (U2.stringfieldvalue, ''0'') as number)';

  cSQLORA = 'select A.ID from DEFROLLDATA A '+
         ' left join UserData U3 on U3.ID = A.ID and U3.CLSID = ''LEROJM1DNHX43303RHGXPJJBGG'' and U3.FieldCode = GetUserFieldCode(A.CLSID, ''U_PROCESSINGTYPE'') '+
         ' left join UserData U1 on U1.ID = A.ID and U1.CLSID = ''LEROJM1DNHX43303RHGXPJJBGG'' and U1.FieldCode = GetUserFieldCode(A.CLSID, ''U_DOCUMENTTYPE'') '+
         ' left join UserData U2 on U2.ID = A.ID and U2.CLSID = ''LEROJM1DNHX43303RHGXPJJBGG'' and U2.FieldCode = GetUserFieldCode(A.CLSID, ''U_ORDNUMBER'') '+
         ' where A.CLSID = ''LEROJM1DNHX43303RHGXPJJBGG'' and A.Hidden <> ''A'' and Coalesce (U3.stringfieldvalue, ''0'') = ''%s'' and U1.stringfieldvalue = ''%s'' '+
         '  order by cast (Coalesce (U2.stringfieldvalue, ''0'') as number)';

  cSQLDocQueue2DocKat = 'select Parent_ID from DocumentDocQueues where DocQueue_ID=''%s'' ';
     
// TODO - kůli chybně pojměnované položce ve firemní abre dočasně.
function GetStavZpracovani(ABO: TNxCustomBusinessObject): Integer;
begin
  if aBO.GetFieldCode('X_StavZpracovani') > 0 then
    Result:= aBO.GetFieldValueAsInteger('X_StavZpracovani') else
    Result:= aBO.GetFieldValueAsInteger('X_StavSpracovani');
end;

function UnQuotedStr(aValue: string): string;
begin
  Result:= aValue;
  if Length(aValue) < 2 then Exit;
  if (aValue[1] = '"') and (aValue[Length(aValue)] = '"') then
  begin
    Result:= Copy(aValue, 2, Length(aValue) - 2);
    Exit;
  end;
  if (aValue[1] = #39) and (aValue[Length(aValue)] = #39) then
  begin
    Result:= Copy(aValue, 2, Length(aValue) - 2);
    Exit;
  end;
end;

function GetFirstRecordFromSQL(AOS: TNxCustomObjectSpace; ASQL: String): String;
var
  mSQLRes: TStrings;
begin
  Result := '';
  mSQLRes := TStringList.Create;
  try
    AOS.SQLSelect(ASQL, mSQLRes);
    if mSQLRes.Count > 0 then
      Result := mSQLRes.Strings[0]
  finally
    mSQLRes.Free;
  end;
end;

// export se ukládá do souboru, dle cesty definované v def. exportu - cesty by měli být stejné
{function ProcessExport(AExport_ID: String; aID: String;
  AOS: TNxCustomObjectSpace; AContext: TNxContext; aFileName: string): Boolean;
var
  mDynSQLPackedCLSID, mSQL: String;
  mDynSQL: Variant;
  mConstraint: Variant;
  mStrings : Variant;
  I : Integer;
  mRecordIDs: TStringList;
begin
  Result := False;
  try
    mRecordIDs:= TStringList.Create;
    try
      mRecordIDs.Add(aID);
      mSQL := Format('select DataSource from B2BEXPORTS where ID = ''%s''', [AExport_ID]);
      mDynSQLPackedCLSID := GetFirstRecordFromSQL(AOS, mSQL);
      if mDynSQLPackedCLSID <> '' then
      begin
        NxB2BExportByIDs(AContext, mRecordIDs, mDynSQLPackedCLSID, AExport_ID, 2, '', aFileName);
        Result := True;
      end;
    finally
      mRecordIDs.Free;
    end;
  except
  end;
end;   }

function NxFindExport(aBO: TNxCustomBusinessObject; aExportID: string; aType: Byte; aProcType: Byte): string;
var mSQL: string;
    mIDs: TStringList;
    i: Integer;
    mBO: TNxCustomBusinessObject;
begin
  Result:= aExportID;
  mIDs:= TStringList.Create;
  try
    if NxIsOracle then
      mSQL:= cSQLORA else
      mSQL:= cSQLFB;
    case aType of
      cProcessII:
        mSQL:= Format(mSQL, [IntToStr(aProcType), '03']);
      cProcessIDI:
        mSQL:= Format(mSQL, [IntToStr(aProcType), '10']);
      else RaiseException(cBadType);
    end;
    aBO.ObjectSpace.SQLSelect(mSQL, mIDs);
    for i:= 0 to mIDs.Count - 1 do
    begin
      mBO:= aBO.ObjectSpace.CreateObject('LEROJM1DNHX43303RHGXPJJBGG');
      try
        mBO.Load(mIDs[i], nil);
        if NxEvalObjectExprAsBooleanDef(aBO, mBO.GetFieldValueAsString('U_Expression'), False) then
        begin
          Result:= mBO.GetFieldValueAsString('U_Export_ID');
          Exit;
        end;
      finally
        mBO.Free;
      end;
    end;
  finally
    mIDs.Free;
  end;
end;

function ProcessExport(AExport_ID: String; ARecordID: String; aType: Integer;
  aObjSpace: TNxCustomObjectSpace; AContext: TNxContext; aFileName: string): Boolean;
var
  mDynSQLPackedCLSID, mSQL: String;
  mDynSQL: Variant;
  mConstraint: Variant;
  mStrings : Variant;
  I : Integer;
  mExpID: String;
  mRecordIDs: TStringList;
  mBO: TNxCustomBusinessObject;
begin
  Result := False;
  try
    //Zistime ID-cka sestav.
    case aType of
      cProcessII:
        mBO:= aObjSpace.CreateObject('O3BDOKTWEFD13ACM03KIU0CLP4'); //Faktura vydaná
      cProcessIDI:
        mBO:= aObjSpace.CreateObject('WEN033MLM3DL35J301C0CX3F40'); //Zálohový list vydaný
      else RaiseException(cBadType);
    end;
    try
      mBO.Load(ARecordID, nil);
      mExpID:= NxFindExport(mBO, AExport_ID, aType, 2);
      
      mRecordIDs:= TStringList.Create;
      try
        mRecordIDs.Add(ARecordID);
        mSQL := Format('select DataSource from B2BEXPORTS where ID = ''%s''', [mExpID]);
        mDynSQLPackedCLSID := GetFirstRecordFromSQL(aObjSpace, mSQL);
        if mDynSQLPackedCLSID <> '' then
        begin
          CFxReportManager.B2BExportByIDs(AContext, mRecordIDs, mDynSQLPackedCLSID, mExpID, 2, '', aFileName);
          Result := True;
        end;
      finally
        mRecordIDs.Free;
      end;
    finally
      mBO.Free;
    end;
  except
  end;
end;

function NxFindReport(aBO: TNxCustomBusinessObject; aReportID: string; aType: Byte; aProcType: Byte): string;
var mSQL: string;
    mIDs: TStringList;
    i: Integer;
    mBO: TNxCustomBusinessObject;
begin
  Result:= aReportID;
  mIDs:= TStringList.Create;
  try
    if NxIsOracle then
      mSQL:= cSQLORA else
      mSQL:= cSQLFB;
    case aType of
      cProcessII:
        mSQL:= Format(mSQL, [IntToStr(aProcType), '03']);
      cProcessIDI:
        mSQL:= Format(mSQL, [IntToStr(aProcType), '10']);
      else RaiseException(cBadType);
    end;
    aBO.ObjectSpace.SQLSelect(mSQL, mIDs);
    for i:= 0 to mIDs.Count - 1 do
    begin
      mBO:= aBO.ObjectSpace.CreateObject('LEROJM1DNHX43303RHGXPJJBGG');
      try
        mBO.Load(mIDs[i], nil);
        if NxEvalObjectExprAsBooleanDef(aBO, mBO.GetFieldValueAsString('U_Expression'), False) then
        begin
          Result:= mBO.GetFieldValueAsString('U_Report_ID');
          Exit;
        end;
      finally
        mBO.Free;
      end;
    end;
  finally
    mIDs.Free;
  end;
end;

function ProcessReport(AReport_ID: String; ARecordIDs: TStringList;
  aObjSpace: TNxCustomObjectSpace; AContext: TNxContext; aPrinterName: string;
  aABillingShowPrintPreview: Boolean; aType: byte; aIsOwnUse: Boolean): Boolean;
var
  mDynSQLPackedCLSID, mSQL: String;
  mDynSQL: Variant;
  mConstraint: Variant;
  mStrings: Variant;
  i, j, k: Integer;
  mReportTargetOption: TNxReportTargetOption;
  mBO: TNxCustomBusinessObject;
  mReports: TStringList;
  mRepID: String;
begin
  Result := False;
  try
    mReports:= TStringList.Create;
    try
      mReportTargetOption:= rtoPrint;
      if aABillingShowPrintPreview then
        mReportTargetOption:= rtoPreview;
      //Zistime ID-cka sestav.
      for i:= 0 to ARecordIDs.Count - 1 do
      begin
        case aType of
          cProcessII:
            mBO:= aObjSpace.CreateObject('O3BDOKTWEFD13ACM03KIU0CLP4'); //Faktura vydaná
          cProcessIDI:
            mBO:= aObjSpace.CreateObject('WEN033MLM3DL35J301C0CX3F40'); //Zálohový list vydaný
          else RaiseException(cBadType);
        end;
        try
          mBO.Load(ARecordIDs[i], nil);
          if not aIsOwnUse then
            k:= 0 else k:= 3; // 0 - tisk pro klienta; 3 - tisk pro vlastni potrebu
          mRepID:= NxFindReport(mBO, AReport_ID, aType, k);
          j:= mReports.IndexOf(mRepID);
          if j = -1 then
            j:= mReports.AddObject(mRepID, TStringList.Create);
          TStringList(mReports.Objects[j]).add(ARecordIDs[i]);
        finally
          mBO.Free;
        end;
      end;
      for i:= 0 to mReports.Count - 1 do
      begin
        mSQL:= Format('select DataSource from Reports where ID = ''%s''', [mReports[i]]);
        mDynSQLPackedCLSID:= GetFirstRecordFromSQL(aObjSpace, mSQL);
        if mDynSQLPackedCLSID <> '' then begin
          CFxReportManager.PrintByIDs(AContext, TStringList(mReports.Objects[i]), mDynSQLPackedCLSID, mReports[i], mReportTargetOption, pekPDF, aPrinterName, '');
          Result:= True;
        end;
      end;
    finally
      mReports.Free;
    end;
  except
  end;
end;

function SetIIToState_1(aObjSpace: TNxCustomObjectSpace; aID: String; aType: byte; aStatus: Byte; var aError: string): Boolean;
var mBO: TNxCustomBusinessObject;
    mUserFields: TNxParameters;
    mStavSpracovani: String;
    mFieldsName: TStringList;
begin
  Result:= False;
  case aType of
    cProcessII:
      mBO:= aObjSpace.CreateObject('O3BDOKTWEFD13ACM03KIU0CLP4'); //Faktura vydaná
    cProcessIDI:
      mBO:= aObjSpace.CreateObject('WEN033MLM3DL35J301C0CX3F40'); //Zálohový list vydaný
    else RaiseException(cBadType);
  end;
  try
    if Length(aID)= 12 then
      aID:= Copy(aID, 2, 10);
    mBO.Load(aID, nil);
    // TODO - kůli chybně pojměnované položce ve firemní abre dočasně.
    if mBO.GetFieldCode('X_StavZpracovani') > 0 then
      mStavSpracovani:= 'X_StavZpracovani' else
      mStavSpracovani:= 'X_StavSpracovani';

    //Nastaveni pro novou verzi kde se bude zapisovat ne pre Save na BO ale
    //pres ukladani X-polozek
    mUserFields:= TNxParameters.Create;
    try
      mFieldsName:= TStringList.Create;
      try
        mFieldsName.Text:= mStavSpracovani;
        if nxVerzionI < 120110 then
          mFieldsName.Add('ID');
        mBO.GetFields(mFieldsName, mUserFields);
        mUserFields.ParamByName(mStavSpracovani).AsInteger:= aStatus;
        if nxVerzionI < 120110 then
          mUserFields.ParamByName('ID').AsString:= aID;
      finally
        mFieldsName.Free;
      end;
      mBO.DirectSaveUserFields(mUserFields);
      Result:= True;
    finally
      mUserFields.Free;
    end
    
{    // Puvodny spusob zapisani statusu pres Save na BO
    mBO.SetFieldValueAsInteger(mStavSpracovani, aStatus);
    if mBO.NeedSave then
    begin
      try
        mBO.Save;
        Result:= True;
      except
        aError:= ExceptionMessage;
      end;
    end else
    Result:= True;}
  finally
    mBO.Free;
  end;
end;

procedure SetIIToState(aObjSpace: TNxCustomObjectSpace; aIDs: TStringList; aType: byte; aStatus: Byte; aErrors: TStringList);
var i: Integer;
    mError: string;
begin
  i:= 0;
  while i < aIDs.Count do
  begin
    if SetIIToState_1(aObjSpace, aIDs[i], aType, aStatus, mError) then
      Inc(i) else
    begin
      aIDs.Delete(i);
      aErrors.Add(mError);
    end;
  end;
end;

function GetIIDisplayName(aObjSpace: TNxCustomObjectSpace; aID: string; aType: byte): string;
var mBO: TNxCustomBusinessObject;
begin
  Result:= '?';
  case aType of
    cProcessII:
      mBO:= aObjSpace.CreateObject('O3BDOKTWEFD13ACM03KIU0CLP4'); //Faktura vydaná
    cProcessIDI:
      mBO:= aObjSpace.CreateObject('WEN033MLM3DL35J301C0CX3F40'); //Zálohový list vydaný
    else RaiseException(cBadType);
  end;
  try
    mBO.Load(aID, nil);
    Result:= mBO.DisplayName;
  finally
    mBO.Free;
  end;
end;

function TestUserPDM(aObjSpace: TNxCustomObjectSpace): Boolean;
var mBO: TNxCustomBusinessObject;
begin
  mBO:= aObjSpace.CreateObject('EFMK3ZXZQGE4B1SSCYEBDGMCCK');
  try
    mBO.New;
    mBO.Prefill;
    Result:= NxIsEmptyOID(mBO.GetFieldValueAsString('Sender_ID'));
  finally
    mBO.Free;
  end;
end;

function CreatePDM(aObjSpace: TNxCustomObjectSpace;  aID: String; aType: byte; var aError: string): Boolean;
var mBO, mBOII, mBOR: TNxCustomBusinessObject;
    mFirmOffice_ID, mSQL,
    mDivisionID: string;
    mRes: TStringList;
begin
  Result:= False;
  try
    if Length(aID) = 12 then
      aID:= copy(aID, 2, 10);
    if NxIsEmptyOID(aID) then Exit;
    case aType of
      cProcessII:
        mBOII:= aObjSpace.CreateObject('O3BDOKTWEFD13ACM03KIU0CLP4'); //Faktura vydaná
      cProcessIDI:
        mBOII:= aObjSpace.CreateObject('WEN033MLM3DL35J301C0CX3F40'); //Zálohový list vydaný
      else RaiseException(cBadType);
    end;
    try
      mBOII.Load(UnQuotedStr(aID), nil);
      mDivisionID:= mBOII.GetFieldValueAsString('Rows[0].Division_ID');
      mBO:= aObjSpace.CreateObject('EFMK3ZXZQGE4B1SSCYEBDGMCCK');
      try
        mBO.New;
        mBO.Prefill;
        mBO.SetFieldValueAsString('Firm_ID', mBOII.GetFieldValueAsString('Firm_ID'));
        // zjistím korespond. provozovnu
        mFirmOffice_ID:= '0000000000';
        mSQL:= 'Select ID from FirmOffices where Parent_ID=''%s'' and MassCorrespondence=''A'' ';
        mRes:= TStringList.Create;
        try
          mSQL:= Format(mSQL, [mBOII.GetFieldValueAsString('Firm_ID')]);
          aObjSpace.SQLSelect(mSQL, mRes);
          if mRes.COunt > 0 then
            mFirmOffice_ID:= mRes[0];
        finally
          mRes.Free;
        end;
        mBO.SetFieldValueAsString('FirmOffice_ID', mFirmOffice_ID);
        if NxIsEmptyOID(mFirmOffice_ID) then
          mBO.SetFieldValueAsInteger('TargetAddressType', 0);

        mBO.SetFieldValueAsString('Description', mBOII.DisplayName);
        case aType of
          cProcessII: begin
            mBO.SetFieldValueAsString('DocQueue_ID', GetValueFromStorageOS(cABillingPDMDocQueue_ID, aObjSpace, ''));
            mBO.SetFieldValueAsString('PostProvider_ID', GetValueFromStorageOS(cABillingPDMProvider_ID, aObjSpace, ''));
            mBO.SetFieldValueAsString('IssuedContent_ID', GetValueFromStorageOS(cABillingPDMIssuedContentType_ID, aObjSpace, ''));
            mBO.SetFieldValueAsString('PriceList_ID', GetValueFromStorageOS(cABillingPriceList_ID, aObjSpace, ''));
            mBO.SetFieldValueAsFloat('Postage', GetValueFromStorageOS_1(cABillingPostage, aObjSpace, ''));
            mBO.SetFieldValueAsFloat('Weight', GetValueFromStorageOS_1(cABillingWeight, aObjSpace, ''));
          end;
          cProcessIDI: begin
            mBO.SetFieldValueAsString('DocQueue_ID', GetValueFromStorageOS(cABillingIDIPDMDocQueue_ID, aObjSpace, ''));
            mBO.SetFieldValueAsString('PostProvider_ID', GetValueFromStorageOS(cABillingIDIPDMProvider_ID, aObjSpace, ''));
            mBO.SetFieldValueAsString('IssuedContent_ID', GetValueFromStorageOS(cABillingIDIPDMIssuedContentType_ID, aObjSpace, ''));
            mBO.SetFieldValueAsString('PriceList_ID', GetValueFromStorageOS(cABillingIDIPriceList_ID, aObjSpace, ''));
            mBO.SetFieldValueAsFloat('Postage', GetValueFromStorageOS_1(cABillingIDIPostage, aObjSpace, ''));
            mBO.SetFieldValueAsFloat('Weight', GetValueFromStorageOS_1(cABillingIDIWeight, aObjSpace, ''));          end;
          else RaiseException(cBadType);
        end;
        if not NxIsEmptyOID(mDivisionID) then
          mBO.SetFieldValueAsString('Division_ID', mDivisionID);

        if not mBo.Validate then
        begin
          Result:= False;
          mRes:= TStringList.Create;
          try
            mBo.GetValidateErrors(mRes);
            aError:= StringReplace(mRes.Text, #13#10, ', ', [rfReplaceAll,rfIgnoreCase]);
          finally
            mRes.Free;
          end;
        end else
        begin
          mBO.Save;
          Result:= True;
          OutputDebugString('Ideme robit vezbu Fakturou a Odeslanou poštoul');
          // ted vytvoříme vazbu mezi fakturou a odes. po+stou
          mBOR:= aObjSpace.CreateObject('01ZXNDSYDVD135SA02K2CQM5AW');
          try
            mBOR.New; mBOR.Prefill;
            case aType of
             cProcessII:
               mBOR.SetFieldValueAsInteger('Rel_Def', 1400);
             cProcessIDI:
               mBOR.SetFieldValueAsInteger('Rel_Def', 1424);
             else RaiseException(cBadType);
            end;
            mBOR.SetFieldValueAsString('LeftSide_ID', mBO.OID);
            mBOR.SetFieldValueAsString('RightSide_ID', aID);
            mBOR.Save;
          finally
            mBOR.Free
          end;
          OutputDebugString('Vezba OK');
        end;
      finally
        mBO.Free;
      end;
    finally
      mBOII.Free;
    end;
  except
    Result:= False;
    aError:= ExceptionMessage;
  end;
end;

procedure SaveContentToFile(ABO: TNxCustomBusinessObject; AFieldName, AFileName: String);
var
  mM: TMemoryStream;
begin
  mM:= TMemoryStream.Create;
  try
    mM.SetBytes(ABO.GetFieldValueAsBytes(AFieldName));
    mM.SaveToFile(AFileName);
  finally
    mM.Free;
  end;
end;

procedure DeleteFile_(aTempDir: String);
var mS1: TStringList;
    i: Integer;
begin
  mS1:= TStringList.Create;
  try
    NxGetFileList(aTempDir, mS1, '*.*');
    for i:= 0 to mS1.Count - 1 do
      if (mS1[i] <> '.') and (mS1[i] <> '..') then
      try
        NxDeleteFiles(aTempDir + mS1[i], '*.*');
      except end;
    try
      RmDir(aTempDir + mS1[i]);
    except end;
  finally
    mS1.Free;
  end;
end;

function CreateAndConnectDocumentToII(aObjSpace: TNxCustomObjectSpace; aIIID: string; aType: Byte;
 aFileName: string; aStoreName, aSelectCertificate: string; var aError: string;): string;
var mID, mTempDir, mTempDir1, mTempDirOut, mSQL,
    mLinkedPath, mFileName, mS: string;
    mBO, mBOII, mBODocument,
    mBOADocument, mBOADocumentCont: TNxCustomBusinessObject;
    mBOADocumentConts: TNxCustomBusinessMonikerCollection;
    mP: TNxParameters;
    mSQLResult, mExportFiles: TStringList;
    k, l, m: Integer;
    mMoniker: TNxBusinessMoniker;
    mABillingAttachDocumentFromIIToMail,
    mABillingDocumentDocQueueFromIIToMail_ID,
    mRelDefP: string;
    mDoc, mDocContent: TNxCustomBusinessObject;
    mDocContents: TNxCustomBusinessMonikerCollection;
    mStr: TMemoryStream;
begin
  Result:= '0000000000';
  try
    aError:= '';
    mDoc:= aObjSpace.CreateObject(Class_Document);
    mDoc.New;
    mDoc.Prefill;
    mSQLResult:= TStringList.Create;
    try
      aObjSpace.SQLSelect(Format(cSQLDocQueue2DocKat, [GetValueFromStorageOS(cABillingDocumentDocQueueID, aObjSpace, '')]), mSQLResult);
      if mSQLResult.Count = 0 then
        RaiseException(Format(resCanFindDocCategory, [GetValueFromStorageOS(cABillingDocumentDocQueueID, aObjSpace, '')]));
      mDoc.SetFieldValueAsString('Category_ID', mSQLResult[0]);
    finally
      mSQLResult.Free;
    end;
    mDoc.SetFieldValueAsString('DocQueue_ID', GetValueFromStorageOS(cABillingDocumentDocQueueID, aObjSpace, ''));
    case aType of
      cProcessII:
        mBOII:= aObjSpace.CreateObject('O3BDOKTWEFD13ACM03KIU0CLP4'); //Faktura vydaná
      cProcessIDI:
        mBOII:= aObjSpace.CreateObject('WEN033MLM3DL35J301C0CX3F40'); //Zálohový list vydaný
      else RaiseException(cBadType);
    end;
    try
      mBOII.Load(aIIID, nil);
      mDoc.SetFieldValueAsString('Firm_ID', mBOII.GetFieldValueAsString('Firm_ID'));
      mDocContents:= mDoc.GetLoadedCollectionMonikerForFieldCode(mDoc.GetFieldCode('Contents'));
      mDocContent:= mDocContents.AddNewObject;
      mDocContent.SetFieldValueAsString('FileName', ExtractFileName(aFileName));
      mStr:= TMemoryStream.Create();
      try
        mStr.LoadFromFile(aFileName);
        mDocContent.SetFieldValueAsBytes('Data_ID.BlobData', mStr.GetBytes);
      finally
        mStr.Free;
      end;
      mDoc.Save();
      mID:= mDoc.OID;
      Result:= mID;

      mBO:= aObjSpace.CreateObject('01ZXNDSYDVD135SA02K2CQM5AW');
      try
        mBO.ExplicitTransaction:= True;
        mBO.ObjectSpace.StartTransaction(taReadCommited);
        mBO.New; mBO.Prefill;
        case aType of
          cProcessII:
            mBO.SetFieldValueAsInteger('Rel_Def', 600);
          cProcessIDI:
            mBO.SetFieldValueAsInteger('Rel_Def', 615);
          else RaiseException(cBadType);
        end;
        mBO.SetFieldValueAsString('LeftSide_ID', aIIID);
        mBO.SetFieldValueAsString('RightSide_ID', mID);
        mBO.Save;
        mBO.ObjectSpace.Commit;
      finally
        mBO.Free
      end;
      mBO:= aObjSpace.CreateObject('01ZXNDSYDVD135SA02K2CQM5AW');
      try
        mBO.ExplicitTransaction:= True;
        mBO.ObjectSpace.StartTransaction(taReadCommited);
        mBO.New; mBO.Prefill;
        case aType of
          cProcessII:
            mBO.SetFieldValueAsInteger('Rel_Def', 1670);
          cProcessIDI:
            mBO.SetFieldValueAsInteger('Rel_Def', 1675);
          else RaiseException(cBadType);
        end;
        mBO.SetFieldValueAsString('LeftSide_ID', mID);
        mBO.SetFieldValueAsString('RightSide_ID', aIIID);
        mBO.Save;
        mBO.ObjectSpace.Commit;
      finally
        mBO.Free;
      end;

      // tady se pokusíme dokument podepsat
      mExportFiles:= TStringList.Create;
      try
        mBODocument:= aObjSpace.CreateObject('GAMJ5NQHOZ2OFHL1VV3ISBVUVG');
        try
          mBODocument.ObjectSpace.StartTransaction(taReadCommited);
          mBODocument.Load(mID, nil);
          mP := TNxParameters.Create;
          try
            mP.NewFromDataType(dtString, 'SignStore').AsString := aStoreName;
            mP.NewFromDataType(dtString, 'SignCert').AsString := aSelectCertificate;

            mTempDir:= NxGetTempDir + 'A-Billing\';
            mTempDir1:= mTempDir;
            MkDir(mTempDir);
            mTempDir:= mTempDir + mID + '\';
            mTempDirOut:= mTempDir;
            MkDir(mTempDirOut);
            mP.NewFromDataType(dtString, 'OutDir').AsString:= mTempDirOut;

            mP.NewFromDataType(dtBoolean, 'SentKindByCompany').AsBoolean := False;
            mP.NewFromDataType(dtInteger, 'SentKind').AsInteger := 0;

            case aType of
              cProcessII:
                mP.NewFromDataType(dtList, 'PreviewReports').AsList.NewFromDataType(dtString, '1').AsString:=
                  NxFindReport(mBOII, GetValueFromStorageOS(cABillingReportPDF_ID, aObjSpace, ''), aType, 1);
              cProcessIDI:
                mP.NewFromDataType(dtList, 'PreviewReports').AsList.NewFromDataType(dtString, '4').AsString:=
                  NxFindReport(mBOII, GetValueFromStorageOS(cABillingIDIReportPDF_ID, aObjSpace, ''), aType, 1);
              else RaiseException(cBadType);
            end;
            mLinkedPath:= GetValueFromStorageOS(cABillingLinkedFilePath, aObjSpace, '');
            if mLinkedPath = '' then
              mLinkedPath:= mTempDir1 + '430462B0-5E01-4509-98F6-AE1FEEB54A3C\' else
              if mLinkedPath[Length(mLinkedPath)] <> '\' then
                mLinkedPath:= mLinkedPath + '\';
            if not DirectoryExists(mLinkedPath) then
              MkDir(mLinkedPath);
            mP.NewFromDataType(dtString, 'AttachmentsFolder').AsString:= mLinkedPath;

            case aType of
              cProcessII:
                begin
                  mABillingAttachDocumentFromIIToMail:= cABillingAttachDocumentFromIIToMail;
                  mABillingDocumentDocQueueFromIIToMail_ID:= cABillingDocumentDocQueueFromIIToMail_ID;
                  mRelDefP:= '600';
                end;
              cProcessIDI:
                begin
                  mABillingAttachDocumentFromIIToMail:= cABillingIDIAttachDocumentFromIIToMail;
                  mABillingDocumentDocQueueFromIIToMail_ID:= cABillingIDIDocumentDocQueueFromIIToMail_ID;
                  mRelDefP:= '615';
                end;
              else RaiseException(cBadType);
            end;

            if (GetValueFromStorageOS(mABillingAttachDocumentFromIIToMail, aObjSpace, '') = 'A') then
            begin
              mSQLResult:= TStringList.Create;
              try
                mSQL:= 'select R.RightSide_ID from Relations R ' +
                       ' left join Documents D on D.ID = R.RightSide_ID ' +
                       ' where R.Rel_Def = ' + mRelDefP + ' and R.LeftSide_ID = ''%s'' and D.DocQueue_ID = ''%s'' ';
                mSQL:= Format(mSQL, [aIIID, GetValueFromStorageOS(mABillingDocumentDocQueueFromIIToMail_ID, aObjSpace, '')]);

                aObjSpace.SQLSelect(mSQL, mSQLResult);
                OutputDebugString('Existuje dokladu: ' + IntToStr(mSQLResult.Count));
                for k:= 0 to mSQLResult.Count - 1 do
                begin
                  mBOADocument:= aObjSpace.CreateObject('GAMJ5NQHOZ2OFHL1VV3ISBVUVG');
                  try
                    mBOADocument.Load(mSQLResult[k], nil);
                    mBOADocumentConts:= mBOADocument.GetLoadedCollectionMonikerForFieldCode(mBOADocument.GetFieldCode('Contents'));
                    OutputDebugString('Doklad ma prilohy: ' + IntToStr(mBOADocumentConts.Count));
                    for l:= 0 to mBOADocumentConts.Count - 1 do
                    begin
                      mBOADocumentCont:= mBOADocumentConts.BusinessObject(l);
                      mFileName:= mLinkedPath + mBOADocumentCont.GetFieldValueAsString('FileName');
                      m:= 0;
                      while FileExists(mFileName) do
                      begin
                        mS:= mBOADocumentCont.GetFieldValueAsString('FileName');
                        mFileName:= mS;
                        mS:= ExtractFileExt(mS);
                        mFileName:= Copy(mFilename, 1, Length(mFileName) - Length(mS));
                        mFileName:= mLinkedPath + mFileName + Format('(%d)', [m]) + mS;
                        Inc(m);
                      end;
                      OutputDebugString('Ulozime: ' + mFileName);
                      mExportFiles.Add(mFileName);
                      mMoniker := mBOADocumentCont.GetMonikerForFieldCode(mBOADocumentCont.GetFieldCode('Data_ID'));
                      if not mMoniker.IsNull then
                        SaveContentToFile(mMoniker.BusinessObject, 'BlobData', mFileName);
                    end;
                  finally
                    mBOADocument.Free;
                  end;
                end;
              finally
                mSQLResult.Free;
              end;
            end;

            try
              mBODocument.ExplicitTransaction := true;
              mBODocument.SetFieldValueAsInteger('ProcessingType', procAutomatic);
              TNxDocument(mBODocument).ProcessDocument(mP);
              if mBODocument.GetFieldValueAsBoolean('Interrupted') then
              begin
                mBODocument.SetFieldValueAsInteger('ProcessingType', procManual);
                aError:= StringReplace(mBODocument.GetFieldValueAsString('ErrorMessage'), #13#10, ' ', [rfReplaceAll,rfIgnoreCase]);
                Result:= '0000000000';
                mBODocument.Save;
              end;
              if mBODocument.NeedSave then
                mBODocument.Save;
              mBODocument.ObjectSpace.Commit;
            except
              mBODocument.ObjectSpace.RollBack;
              aError:= Format(resCanSygnDocument, [ExceptionMessage]);
              Result:= '0000000000';
            end;
          finally
            mP.Free;
          end;
        finally
          mBODocument.free;
        end;
        // Vymazeme soubory ktere jsme vyexportovali
        for k:= 0 to mExportFiles.Count - 1 do
          try
            DeleteFile(mExportFiles[k]);
          except end;
        //Vymazeme vsetky docasne soubory
        DeleteFile_(mTempDir1);
      finally
        mExportFiles.Free;
      end;
    finally
      mBOII.Free;
    end;
  except
    Result:= '0000000000';
    aError:= Format(resCanCreateDocument, [ExceptionMessage]);
  end;
end;

procedure ShowErrors(mSite: TSiteForm; mErrors: TStringList);
var
    mMessageCaption: string;
    mForm: TForm;
    H, mMessageImage: Integer;
    pnTop: TPanel;
begin
    mMessageCaption:= resMessageErrorCaption;
    mMessageImage:= 103;
    if mErrors.Count = 0 then
    begin
      mMessageCaption:= resMessageOKCaption;
      mMessageImage:= 104;
      mErrors.Add(resEndOK);
    end;
    mForm:= TForm.Create(mSite);
    try
      with mForm do
      begin
        Name:= 'mForm';
        Width:= 520;
        Height:= 270;
        Left:= (Screen.Width  - Width) div 2;
        Top:= (Screen.Height  - Height) div 2;
        BorderIcons:= [biSystemMenu];
        Caption:= Application.Title;
        Color:= clBtnFace;
        Font.Color:= clWindowText;
        Font.Height:= -11;
        Font.Name:= 'MS Sans Serif';
        Font.Style:= nil;
        OldCreateOrder:= False;
        PixelsPerInch:= 96;
      end;
      with TImage.Create(mForm) do
      begin
        Name:= 'img1';
        Parent:= mForm;
        Left:= 10;
        Top:= 60;
        Width:= 48;
        Height:= 48;

        try
          H:= LoadLibrary('User32.dll');
          try
            Picture.Icon.Handle:= CallProcOnAddressA(GetProcAddress(H, 'LoadImageA'),
              'FUNCTION (INTEGER;INTEGER;INTEGER;INTEGER;INTEGER;INTEGER):INTEGER',
              [H, mMessageImage, 1, 48, 48, 0]);
          finally
            FreeLibrary(H);
          end;
        except end;

      end;
      pnTop:= TPanel.Create(mForm);
      with pnTop do
      begin
        Name:= 'pnTop';
        Parent:= mForm;
        Left:= 0;
        Top:= 0;
        Width:= 504;
        Height:= 46;
        Align:= alTop;
        BevelOuter:= bvNone;
        TabOrder:= 0;
        PanelColor:= pcWizardWhite;
        Caption:= '';
      end;
      with TLabel.Create(mForm) do
      begin
        Name := 'lblCaption';
        Parent := pnTop;
        Left := 10;
        Top := 5;
        Width := 122;
        Height := 16;
        Caption := resWizardLblCaption;
        Font.Color := clWindowText;
        Font.Height := -13;
        Font.Name := 'MS Sans Serif';
        Font.Style := [fsBold];
        ParentFont := False;
        Transparent:= True;
      end;
      with TButton.Create(mForm) do
      begin
        Name:= 'btn1';
        Parent:= mForm;
        Left:= 420;
        Top:= 235;
        Width:= 75;
        Height:= 25;
        Anchors:= [akRight, akBottom];
        Caption:= 'OK';
        ModalResult:= 1;
        TabOrder:= 1;
      end;
      with TMemo.Create(mForm) do
      begin
        Name:= 'mmo1';
        Parent:= mForm;
        Left:= 85;
        Top:= 55;
        Width:= 411;
        Height:= 171;
        Anchors:= [akLeft, akTop, akRight, akBottom];
        Lines.Clear;
        Lines.Text:= mErrors.Text;
        ScrollBars:= ssBoth;
        TabOrder:= 2;
      end;
      mForm.ShowModal(mSite);
    finally
      mForm.Free;
    end;
end;

function GetConnecedISDoc(Self: TNxCustomBusinessObject; aJust: Boolean; aType: byte): string;
var mSQL: string;
    mRes: TStringList;
    mRelDef,
    mABillingDocumentDocQueueID: String;
begin
  Result:= '';
  case aType of
    cProcessII:
      begin
        mRelDef:= '600';
        mABillingDocumentDocQueueID:= cABillingDocumentDocQueueID;
      end;
    cProcessIDI:
      begin
        mRelDef:= '615';
        mABillingDocumentDocQueueID:= cABillingIDIDocumentDocQueueID;
      end;
    else RaiseException(cBadType);
  end;
  if (GetStavZpracovani(Self) = 0) or (aJust) then
  begin // zmazeme pripojeni dokument
    mSQL:= 'Select R.RightSide_ID from Relations R' +
           ' left join Documents D on D.ID = R.RightSide_ID ' +
           ' where R.Rel_Def=' + mRelDef + ' and ' +
           '       R.LeftSide_ID=''%s'' and ' +
           '       D.DocQueue_ID=''%s'' ';
    mSQL:= Format(mSQL, [Self.OID, GetValueFromStorageOS(mABillingDocumentDocQueueID, Self.ObjectSpace, '')]);
    OutputDebugString('Delete: ' + mSQL);
    mRes:= TStringList.Create;
    try
      Self.ObjectSpace.SQLSelect(mSQL, mRes);
      Result:= mRes.Text;
    finally
      mRes.Free;
    end;
  end;
end;

procedure RemoveConnectedDocument(Self: TNxCustomBusinessObject; aType: byte);
var i: Integer;
    mRes: TStringList;
    mBO: TNxCustomBusinessObject;
begin
  mRes:= TStringList.Create;
  try
    mRes.Text:= GetConnecedISDoc(Self, False, aType);
    for i:= 0 to mRes.Count - 1 do
    begin
      mBO:= Self.ObjectSpace.CreateObject('GAMJ5NQHOZ2OFHL1VV3ISBVUVG');
      try
        OutputDebugString('Delete: ' + mRes[i]);
        mBO.Load(mRes[i], nil);
        mBO.Delete;
      finally
      end;
    end;
  finally
    mRes.Free;
  end;
end;

begin
end.