uses   'eu.abra.tour.APIWebServices.Const' ;


// licence pro web modul
function GetLicence(aModul : string; aBase : integer):integer;
var mLicence : integer;
begin
  try
     if CFxCustomLicence.IsValid( aModul) then
     begin
       mLicence := CFxCustomLicence.GetValue(aModul) ;
       if mLicence = 0 then mLicence := 1;
     end
     else
       mLicence := 0;
   except
     mLicence := aBase; // do budoucna zjisteni skutecne licence
   end;
   result := mLicence ;
end;

function GetActualExchangeRate(AOS : TNxCustomObjectSpace;  ACurrencyID: string; aDate: TDate): Extended;
var mStr : string;
begin
  mStr := GetFirstSQLResult (Format(cCurrencyRate, [ACurrencyID, FloatToStr(aDate)]) ,aOS,  '1');
  OutputDebugString(Format(cCurrencyRate, [ACurrencyID, FloatToStr(aDate)])+';'+mStr);
  result := CFxFloat.StrToFloat(mStr,',');
end;



function GetFirstSQLResult(ASQL: String; AObjectSpace: TNxCustomObjectSpace; ADefaultValue: String = ''): String;
var
  mStrings: TStringList;
begin
  mStrings := TStringList.Create;
  try
    AObjectSpace.SQLSelect(ASQL, mStrings);
    if mStrings.Count > 0 then begin
      Result := mStrings.Strings[0];
    end else begin
      Result := ADefaultValue;
    end;
  finally
    mStrings.Free;
  end;
end;

function NewRelation(aOS: TNxCustomObjectSpace; aRelType : integer; aLeftID, aRightID : string):boolean;
var mBORel : TNxCustomBusinessObject;
var mList : TStringList;
{
1528 - PDMReceivedDoc_ReceivedDepositInvoice
1503 - PDMReceivedDoc_OtherExpense
1501 - PDMReceivedDoc_ReceivedInvoice
}
begin
  result := false;
  mList := TStringList.Create();
  try
    aOS.SQLSelect('select ID from relations where rel_def ='+IntToStr(aRelType)+
           ' and LEFTSIDE_ID = '+QuotedStr(ALeftId)+
           ' and RIGHTSIDE_ID = '+QuotedStr(aRightID),mList);
    If (mList.Count = 0) then
    begin
      mBORel := aOS.CreateObject('01ZXNDSYDVD135SA02K2CQM5AW');
      try
        mBORel.New;
        mBORel.Prefill;
        mBORel.SetFieldValueAsInteger('REL_DEF',aRelType);
        mBORel.SetFieldValueAsString('LEFTSIDE_ID', aLeftID);
        mBORel.SetFieldValueAsString('RIGHTSIDE_ID', aRightID);
        mBORel.Save;
        result := true;
      finally
        mBORel.Free;
        mBORel := nil;
      end;
    end
    else
      result := true;
  finally
    mList.Free;
    mList := nil;
  end;
end;






function GetTypeId(aBaseObjectSpace :TNxCustomObjectSpace; aTyp: string ): string;
var mLists : TStringlist;
begin
  result := '';
  mLists := TStringList.Create;
  try

    aBaseObjectSpace.SQLSelect(Format(cSQLExpenseTypeID,[aTyp]), mLists);
    case mLists.Count of
      1 : result := mLists[0];
    else
      result := '';
    end;
  finally
    mLists.Free;
  end;
end ;


function GetDocQqueueId(aBaseObjectSpace :TNxCustomObjectSpace; aDocQueue, aDoctype: string ): string;
var mLists : TStringlist;
begin
  result := '';
  mLists := TStringList.Create;
  try
    aBaseObjectSpace.SQLSelect(Format(cSQLDocQueueID,[aDocQueue,aDoctype]), mLists);
    case mLists.Count of
      1 : result := mLists[0];
    else
      result := '';
    end;
  finally
    mLists.Free;
  end;
end ;



function GetPeriodId(aBaseObjectSpace :TNxCustomObjectSpace; aCode: string ): string;
var mLists : TStringlist;
begin
  result := '';
  mLists := TStringList.Create;
  try
    aBaseObjectSpace.SQLSelect(format(cSQLPeriodForCodeID,[aCode]) , mLists);
    case mLists.Count of
      1 : result := mLists[0];
    else
      result := '';
    end;
  finally
    mLists.Free;
  end;
end ;


function GetPeriodForDateId(aBaseObjectSpace :TNxCustomObjectSpace; aDate :TDate ): string;
var mLists : TStringlist;
    mDatum : string;
begin
  result := '';
  mDatum := quotedstr(inttostr(round(aDate))) ;
  mLists := TStringList.Create;
  try
    if NxIsOracle then
      aBaseObjectSpace.SQLSelect(Format(cSQLPeriodForDateOrID, [mDatum, mDatum]), mLists)
    else
      aBaseObjectSpace.SQLSelect(Format(cSQLPeriodForDateFbID, [mDatum, mDatum]), mLists);
    case mLists.Count of
      1 : result := mLists[0];
    else
      result := '';
    end;
  finally
    mLists.Free;
  end;
end ;


function GetDataFromStorage(aOS : TNxCustomObjectSpace; AName: string; aDefault: string): string;
var
  mPars: TNxParameters;
  mCon : TNxContext;
begin
  Result := '';
  mPars := TNxParameters.Create;
  try
    AName := Class_WebServiceParamBusinessObject + '_' + AName;
    mCon := NxCreateContext(aOS);
    MCon.GetCompanyCache.LoadPropertiesForCompany(AName, mPars);
    if mPars.ParamExist(AName) then
      Result := mPars.GetOrCreateParam(dtString, AName).AsString
    else
      Result := aDefault;
  finally
    mPars.Free;
    {*TOM STEJSKAL - NxCreateContext neni pry tvurce contextu, ale odkaz na existujici = neuvolnovat *}
  end;
end;

function SetDataToStorage(aOS : TNxCustomObjectSpace; AName: string; AValue: string): Boolean;
var
  mPars: TNxParameters;
  mCon : TNxContext;
begin
  Result := False;
  mPars := TNxParameters.Create;
  try
    AName :=Class_WebServiceParamBusinessObject+ '_' + AName;
    mPars.GetOrCreateParam(dtString, AName).AsString := AValue;
    mCon := NxCreateContext(aOS);
    try
      MCon.GetCompanyCache.SavePropertiesForCompany(AName, mPars);
      Result := True;
    except
      Result := False;
    end;
  finally
    mPars.Free;
    {*TOM STEJSKAL - NxCreateContext neni pry tvurce contextu, ale odkaz na existujici = neuvolnovat *}
  end;
end;

function GetStorageEmailID (aOS : TNxCustomObjectSpace): string;
begin
  result := GetDataFromStorage(aOS, 'EmailAccount', '0000000000');
end;


function GetStorageWebURL (aOS : TNxCustomObjectSpace): string;
begin
  result := GetDataFromStorage(aOS, 'WebURL', '');
end;

function GetStorageWebURLClear (aOS : TNxCustomObjectSpace): string;
begin
  result := GetStorageWebURL(aOS)+ '/core/cache/clearcache/';
end;

function GetStorageUserLogin (aOS : TNxCustomObjectSpace): string;
begin
  result := GetDataFromStorage(aOS, 'UserLogin', '');
end;
function GetStorageUserPass (aOS : TNxCustomObjectSpace): string;
begin
  result := GetDataFromStorage(aOS, 'UserPass', '');
end;

function GetStorageWarnRecipient (aOS : TNxCustomObjectSpace): string;
begin
  result := GetDataFromStorage(aOS, 'WarnRecipient', 'tomas.urban@abra.eu');
end;


function GetDocQueueForOrder (aOS : TNxCustomObjectSpace): string;
begin
  result := GetDataFromStorage(aOS, 'DocQueueForOrder', '0000000000');
end;






function WebBaseConfirmation(AReportHelper:TNxQRScriptHelper;
                              aErrorXML,aXML : TNxScriptingXMLWrapper;
                              aXMLPath, aCLSID : String):boolean;
begin
  result := WebBaseConfirmation2(AreportHelper.ObjectSpace,aErrorXML, aXML, aXMLPath, aCLSID);
end;


function WebBaseConfirmation2(aOS :TNxCustomObjectSpace;
                              aErrorXML,aXML : TNxScriptingXMLWrapper;
                              aXMLPath, aCLSID : String):boolean;
var mOLE , mOBJ : variant;
    mOID : string;
    mConfirmState : integer;
    mConfirmNotes : string;
begin
  try
    result := false;
    mOLE :=  NxCreateContext(aOS).GetAbraOLEApplication();
    mOID := aXML.GetElementAsString(aXMLPath+'.ID');
    mConfirmState := aXML.GetElementAsInteger(aXMLPath+'.X_ApproveType');
    mConfirmNotes := NxRestoreXMLSpecialChars( aXML.GetElementAsString(aXMLPath+'.X_ApproveDescription'));
    mOBJ := mOLE.CreateObject(aCLSID) ;
    case mConfirmState of
      1: mOBJ.Confirm(mOID,mConfirmNotes); // Odsouhlaseno
      2: mOBJ.Reject (mOID,mConfirmNotes);// Zamitnuto
      3: mOBJ.Return (mOID,mConfirmNotes);// Vraceno
    end;

  except
     mOID := mOID;
//     ErrorPost(aErrorXML,99, 'Chyba ve schvalování, přejděte zpět do seznamu dokladů, pokud zde doklad nenajdete, Vaše operace byla dokončena úspěšně i přes chybovou hlášku.', 'eu.abra.tour.UserWebServices.Lib.WebBaseConfirmation2' );
   ErrorPost(aErrorXML,260,ExceptionMessage + ' '+ ExceptionClassName ,'eu.abra.tour.UserWebServices.Lib.WebBaseConfirmation2');
     result := true;
  end;
  result := true;

end;



procedure EmailSentTemplate (aOS   : TNxCustomObjectSpace;
      aEmail, aDiskAttachments, aDocuments : TStringList;
      aCaption,aSubject, aBody, aFooter, aSource: string;aContextLogin :boolean);
var mBOEmail   : TNxEmailSent;
    mBOEmailRecip, mBOAttachment  : TNxCustomBusinessObject;
    mRecipCol, mAttachments : TNxCustomBusinessMonikerCollection;
    mFirmName : string;
    i : integer;
    mContext : TNxContext;
begin

  if aContextLogin then
    mContext := NxCreateNotLoggedContext (aOS)
  else
    mContext := NxCreateContext(aOS);

  try
    try
      if aContextLogin then
       mContext.LogOn( GetStorageUserLogin(aOS), GetStorageUserPass(aOS));

      mBOEmail := tNxEmailSent( mContext.GetObjectSpace.CreateObject(Class_EmailSent));
      try
        mBOEmail.New;
        mBOEmail.Prefill;
        mBOEmail.SetFieldValueAsString('EmailAccount_ID', GetStorageEmailID(aOS));
        mBOEmail.SetFieldValueAsString('Subject',aSubject+  ' ('+mContext.GetConnectionName + ')');
        mBOEmail.SetFieldValueAsInteger('BodySavedAs',2);
        mBOEmail.SetFieldValueAsString('Body',
          cEmailHTML(aOS,
          aCaption, aBody, aFooter,  mContext.GetCompanyCache.CompanyName, mContext.GetConnectionName));
        mRecipCol:= mBOEmail.GetCollectionMonikerForFieldCode(mBOEmail.GetFieldCode('Recipients'));
        mAttachments:= mBOEmail.GetCollectionMonikerForFieldCode(mBOEmail.GetFieldCode('Attachments'));
        for i := 0 to aEmail.Count - 1 do
        begin
          mBOEmailRecip:= mRecipCol.AddNewObject;
          mBOEmailRecip.SetFieldValueAsString('Email', aEmail[i]);
        end;

        if aDocuments <> nil then
          if aDocuments.Count > 0 then
          for i:=0 to aDocuments.Count - 1 do
          begin
            mBOAttachment:= mAttachments.AddNewObject;
            mBOAttachment.Prefill;
            mBOAttachment.SetFieldValueAsInteger('ContentType', 1);
            mBOAttachment.SetFieldValueAsString('Document_ID',aDocuments[i]);
          end;

        if (aDiskAttachments <> nil) then
          if aDiskAttachments.Count > 0 then
          for i:=0 to aDiskAttachments.Count - 1 do
            if FileExists(aDiskAttachments[i]) then
              mBOEmail.AttachFile(aDiskAttachments[i]);

        mBOEmail.SetFieldValueAsinteger('SentState',1);
        mBOEmail.Save;
      finally
        mBOEmail.Free;

      end;
    finally
      mContext.FRee;
    end;
  except
    RaiseException (aSource+#13#10+ ExceptionMessage);
  end;
end;

Function cEmailHTML(aOS: TNxcustomObjectSpace;  aSubject, aBody, aFooter, aCompanyName, aConnection : string) : string;
var mResult : string;
begin
  mResult :=  GetDataFromStorage(aOS, 'EmailTemplate', '');
//  mResult  :=NxSearchReplace(mResult,'$url$',GetDataFromStorage(aOS, 'WebURL', ''), [srAll] );
  mResult  :=NxSearchReplace(mResult,'$subject$',aSubject, [srAll] );
  mResult  :=NxSearchReplace(mResult,'$body$',aBody, [srAll] );
//  mResult  :=NxSearchReplace(mResult,'$footer$',aFooter, [srAll] );
//  mResult  :=NxSearchReplace(mResult,'$companyname$',aCompanyName, [srAll] );
//  mResult  :=NxSearchReplace(mResult,'$conection$',aConnection, [srAll] );
  result := mresult;

end;


function getXMLRoot : TNxScriptingXMLWrapper;
var mXML :TNxscriptingXMLWrapper;
begin
  mXML := TNxScriptingXMLWrapper.Create();
  mXML.CreateEmpty('response');
  mXML.DateSeparator := '.';
  mXML.TrueValue:= 'A';
  mXML.FalseValue:= 'N';
  mXML.DecimalSeparator := '.';
  mXML.DateTimeFormat := 'YYYY-MM-DD';
  result := mXML;
end;

function XMLDate (aStr : string) :TDateTime;
var y,m,d : integer;
begin
  aStr := Copy(aStr,1,10);
  y :=StrToInt( NxToken(aStr,'-'));
  m :=StrToInt( NxToken(aStr,'-'));
  d :=StrToInt( NxToken(aStr,'-'));
  result := EncodeDate(y,m,d);
end;

function XMLDateTime (aStr : string) :TDateTime;
var y,m,d, h, mm,s : integer;
    mDateStr, mTimeStr : string;
begin
  mDateStr := Copy(aStr,1,10);
  mTimeStr:= Copy(aStr,12,8);
  y :=StrToInt( NxToken(mDateStr,'-'));
  m :=StrToInt( NxToken(mDateStr,'-'));
  d :=StrToInt( NxToken(mDateStr,'-'));

  h :=StrToInt( NxToken(mTimeStr,':'));
  mm :=StrToInt( NxToken(mTimeStr,':'));
  s :=StrToInt( NxToken(mTimeStr,':'));

  result := EncodeDateTime(y,m,d,h, mm, s,0);
end;


function getFieldType(aTyp : integer):string;
begin
  case aTyp of
    0: result := 'dtString';
    1: result := 'dtFloat';
    2: result := 'dtInteger';
    3: result := 'dtBoolean';
    4: result := 'dtNote';
    5: result := 'dtDate';
    6: result := 'dtTime';
    7: result := 'dtDateTime';
    8: result := 'dtList';
    9: result := 'dtStringReference'; // odkaz na číselník
    10: result := 'dtIntegerReferece'; // odkaz do jiné tabulky přes číslo
    11: result := 'dtFileBlob'; //stream v base64
    12: result := 'dtImage'; //stream v base64
    13: result := 'dtCollection'; //kolekce obecne
    14: result := 'dtOwnedReference'; // vlastněna reference = adresa
    15: result := 'dtUserCollection'; // speciálni kolekce emulovana uživatelem. Musí mít podmínku v dynsql Parent_ID
    16: result := 'dtOwnedCollection'; // vlastní kolekce, načítá se přes GetLoadedCollectionMoniker
    17: result := 'dtSearchReference'; // pole pro našeptávač
    18: result := 'dtXMLElement'; // XMl element - nepoužit
    19: result := 'dtActionRightButton'; // tlačítko s odkazem na jiný modul zarovnané doprava
    20: result := 'dtActionLeftButton'; // tlačítko s odkazem na jiný modul zarovnané doleva
    21: result := 'dtBooleanHidden'; // boolean pole, ktere neni nikde videt, ale posílá se.
    22: result := 'dtStringUTF';  // pole s povolenymi znaky UTF
    23: result := 'dtNoteUTF';  // pole s povolenymi znaky UTF
    24: result := 'dtStringHidden'; // boolean pole, ktere neni nikde videt, ale posílá se.
  end;
end;
procedure SetElementAsString(aXML : TNxScriptingXMLWrapper; aData:TMemoryDataset; aXMLPath, aField : string );
begin
  if aData.FindField(aField) <> nil then
  begin
    if aData.FieldByName(aField).AsString <> '' then
      aXML.SetElementAsString(aXMLPath, Trim(aData.FieldByName(aField).AsString));
  end
  else
    OutputDebugString('Pole string '+aField+ ' pro  ' + aXMLPath+ ' neexistuje.');
end;

procedure SetElementAsFloat(aXML : TNxScriptingXMLWrapper; aData:TMemoryDataset; aXMLPath, aField : string );
begin
  if aData.FindField(aField) <> nil then
  begin
    if aData.FieldByName(aField).AsString <> '' then
      aXML.setElementAsFloat(aXMLPath, aData.FieldByName(aField).AsFloat);
  end
  else
    OutputDebugString('Pole float '+aField+ ' pro  ' + aXMLPath+ ' neexistuje.');
end;



procedure SetElementAsInteger(aXML : TNxScriptingXMLWrapper; aData:TMemoryDataset; aXMLPath, aField : string );
begin
  if aData.FindField(aField) <> nil then
  begin
    if aData.FieldByName(aField).AsString <> '' then
      aXML.SetElementAsInteger(aXMLPath, aData.FieldByName(aField).AsInteger);
  end
  else
    OutputDebugString('Pole integer '+aField+ ' pro  ' + aXMLPath+ ' neexistuje.');
end;

procedure ErrorPost(aXML:TNxScriptingXMLWrapper; aErrorCode : integer; aErrorMsg, aErrorLocation : string);
var mPath : string;
begin
  if ((NxAt('rtl70.bpl',aErrorMsg)>1) or (NxAt('rtl60.bpl',aErrorMsg)>1) or  (NxAt('rtl250.bpl',aErrorMsg)>1) or (NxAt('rtl160.bpl',aErrorMsg)>1)  or
     (NxAt('fs16160.bpl',aErrorMsg)>1) or (NxLeft(aErrorMsg,12) = 'EInvalidCast')) then
  begin
     OutPutDebugstring('Private TOUR WEBService '+ aErrorLocation +  ' ' +aErrorMsg );
  end
  else
  begin
   OutPutDebugstring('Presented TOUR WEBService '+ aErrorLocation+' '+aErrorMsg);
    aXML.AddElement('errors.error');
    mPath := 'errors.error['+inttoStr(aXML.getElementsCountInArray('errors.error')-1)+'].';
    aXML.SetElementAsInteger(mPath+'code',aErrorCode);
    aXML.SetElementAsString(mPath+'message',aErrorMsg);
    aXML.SetElementAsString(mPath+'location', aErrorLocation);
  end;
end;


procedure XMLImport (Sender:TObject);
var mXML : TNxScriptingXMLWrapper;
    i, pocet : integer;
    mFileName, mXMLPath : string;
    mOS : TNxCustomObjectSpace;
    mErrors : TStringList;
begin
  if not PromptForFileName(mFileName, '*.xml','*.xml','Import definic','',false) then exit;
  mXML := TNxScriptingXMLWrapper.Create();
  mOS :=  TComponent(Sender).Site.BaseObjectSpace;
 // mBO := mOS.CreateObject(Class_WebServiceModuleBusinessObject);
  mErrors := TStringList.Create();
  try
    mXML.LoadFromFile(mFileName);
    mXML.DateSeparator := '.';
    mXML.TrueValue:= 'A';
    mXML.FalseValue:= 'N';
    mXML.DecimalSeparator := '.';
    mXML.DateTimeFormat := 'YYYY-MM-DD';
    mXMLPath := 'modules';
    pocet := mXML.getElementsCountInArray(mXMLPath);
    if pocet > 0 then
    begin
      pocet := mXML.getElementsCountInArray(mXMLPath+'.module');
      for i := 0 to pocet - 1 do
      begin
        mXMLPath := 'modules.module['+IntTosTr(i)+'].';
        try
          if not XMLImportModule (mOS, mXML, mXMLPath) then mErrors.Add('Modul ' + mXMLPath + ' je uživatelsky změněn, nelze nahrát systémovou definici');
        except
           mErrors.Add('Modul '+ mXMLPath + ' nastala chyba ' + ExceptionMessage + ExceptionClassName);
        end;
        
      end;
    end;
    mXMLPath := 'fields';
    pocet := mXML.getElementsCountInArray(mXMLPath);
    if pocet > 0 then
    begin
      pocet := mXML.getElementsCountInArray(mXMLPath+'.field');
      for i := 0 to pocet - 1 do
      begin
        mXMLPath := 'fields.field['+IntTosTr(i)+'].';
        try
          if not XMLImportField (mOS, mXML, mXMLPath) then mErrors.Add('Pole ' + mXMLPath + ' je uživatelsky změněno, nelze nahrát systémovou definici');
        except
          mErrors.Add('Pole ' + mXMLPath + ' nastala chyba ' + ExceptionMessage + ExceptionClassName);
        end;
          
      end;
    end;

    mXMLPath := 'filters';
    pocet := mXML.getElementsCountInArray(mXMLPath);
    if pocet > 0 then
    begin
      pocet := mXML.getElementsCountInArray(mXMLPath+'.filter');
      for i := 0 to pocet - 1 do
      begin
        mXMLPath := 'filters.filter['+IntTosTr(i)+'].';
        try
          if not XMLImportFilter (mOS, mXML, mXMLPath)then mErrors.Add('Filtr ' + mXMLPath + ' je uživatelsky změněn, nelze nahrát systémovou definici');
        except
          mErrors.Add('Filtr ' + mXMLPath + ' nastala chyba ' + ExceptionMessage + ExceptionClassName);
        end;
      end;
    end;



  finally
    if mErrors.Count > 0 then
      ShowMessage('Import ze souboru '+ mFileName + ' byl dokončen neúplně.'+#13#10 + mErrors.Text)
    else
      ShowMessage('Import ze souboru '+ mFileName + ' byl dokončen.');
    mXML.Free;
    mErrors.Free;
    
  end;
end;



function XMLImportModule (aOS : TNxCustomObjectSpace; aXML : TNxScriptingXMLWrapper; aXMLPath : string;) :boolean;
var mBO : TNxCustomBusinessObject;
    mList : TStringList;
begin
  mList := TStringList.Create();
  result := false;
  try
    aOS.SQLSelect(Format(cSQLModuleListID,[Class_WebServiceModuleBusinessObject,
       (aXML.GetElementAsString(aXMLPath + 'object')) ]), mList);

    mBO := aOS.CreateObject(Class_WebServiceModuleBusinessObject);
    if mList.Count > 0 then
    begin
      mBO.Load(mList[0],nil);
      if ((not mBO.GetFieldValueAsBoolean('X_FieldSysDefinition')) and  (aXML.GetElementAsBoolean(aXMLPath + 'sys'))) then
       exit;
    end
    else
    begin
      mBO.New;
      mBO.Prefill;
    end;

    mBO.SetFieldValueAsString('Name',  (aXML.GetElementAsString(aXMLPath + 'name')));
    mBO.SetFieldValueAsString('X_FieldName',  (aXML.GetElementAsString(aXMLPath + 'object')));
    mBO.SetFieldValueAsString('X_FieldCaption',  (aXML.GetElementAsString(aXMLPath + 'caption')));
    mBO.SetFieldValueAsString('X_FieldSQLValue',  (aXML.GetElementAsString(aXMLPath + 'description')));
    mBO.SetFieldValueAsBoolean('X_FieldForObject', aXML.GetElementAsBoolean(aXMLPath + 'ismodule'));
    mBO.SetFieldValueAsString('X_FieldCLSID',  (aXML.GetElementAsString(aXMLPath + 'dynsql')));
    mBO.SetFieldValueAsString('X_FieldSQLCondition',  (aXML.GetElementAsString(aXMLPath + 'dynsqlcondition')));
    mBO.SetFieldValueAsBoolean('X_FieldForList', aXML.GetElementAsBoolean(aXMLPath + 'havehidden'));

    mBO.SetFieldValueAsString('X_FieldSQLJoin',  (aXML.GetElementAsString(aXMLPath + 'baseorder')));
    mBO.SetFieldValueAsBoolean('X_FieldForAddOnly', aXML.GetElementAsBoolean(aXMLPath + 'baseorderdesc'));
    mBO.SetFieldValueAsString('X_FieldFormSpec',  (aXML.GetElementAsString(aXMLPath + 'sql')));
    mBO.SetFieldValueAsString('X_FieldObjectValue',  (aXML.GetElementAsString(aXMLPath + 'script')));
    mBO.SetFieldValueAsString('X_FieldReference',  (aXML.GetElementAsString(aXMLPath + 'report')));
    mBO.SetFieldValueAsString('X_FieldValue',  (aXML.GetElementAsString(aXMLPath + 'reportscript')));

    mBO.SetFieldValueAsInteger('X_FieldColPosition',  (aXML.GetElementAsInteger(aXMLPath + 'actrel')));
    mBO.SetFieldValueAsInteger('X_FieldFormPosIndex',  (aXML.GetElementAsInteger(aXMLPath + 'docrel')));

    mBO.SetFieldValueAsString('X_ModulActNames',  (aXML.GetElementAsString(aXMLPath + 'actionsnames')));
    mBO.SetFieldValueAsString('X_ModulFunctions',  (aXML.GetElementAsString(aXMLPath + 'actions')));
    mBO.SetFieldValueAsString('X_ModulFunctions2',  (aXML.GetElementAsString(aXMLPath + 'actions2')));
    mBO.SetfieldValueAsBoolean('X_FieldSysDefinition',  aXML.GetElementAsBoolean(aXMLPath + 'sys'));
    try
      mBO.SetFieldValueAsInteger('X_FieldListPosIndex',  (aXML.GetElementAsInteger(aXMLPath + 'moduleposition')));
      mBO.SetFieldValueAsInteger('X_ModulWarnEmailSQL',  (aXML.GetElementAsInteger(aXMLPath + 'warnemailsql')));
    except
    end;

    mBO.Save;
    result := true;
  finally
    mBO.Free;
    mList.Free;
  end;
end;




function XMLImportField (aOS : TNxCustomObjectSpace; aXML : TNxScriptingXMLWrapper; aXMLPath : string):boolean;
var mBO : TNxCustomBusinessObject;
    mList : TStringList;
begin
  mList := TStringList.Create();
  result := false;
  try
    aOS.SQLSelect(Format(cSQLFieldListID,[(aXML.GetElementAsString(aXMLPath + 'class')),
       (aXML.GetElementAsString(aXMLPath + 'name')) ]), mList);

    mBO := aOS.CreateObject(Class_WebServiceDescriptionBusinessObject);
    if mList.Count > 0 then
    begin
      mBO.Load(mList[0],nil);
      if ((not mBO.GetFieldValueAsBoolean('X_FieldSysDefinition')) and  (aXML.GetElementAsBoolean(aXMLPath + 'sys'))) then
       exit;
    end
    else
    begin
      mBO.New;
      mBO.Prefill;
    end;

    mBO.SetFieldValueAsString('X_FieldClass',  (aXML.GetElementAsString(aXMLPath + 'class')));
    mBO.SetFieldValueAsString('X_FieldCLSID',  (aXML.GetElementAsString(aXMLPath + 'clsid')));
    mBO.SetFieldValueAsString('X_FieldName',  (aXML.GetElementAsString(aXMLPath + 'name')));
    mBO.SetFieldValueAsString('X_FieldCaption',  (aXML.GetElementAsString(aXMLPath + 'caption')));
    mBO.SetFieldValueAsBoolean('X_FieldForObject',  aXML.GetElementAsBoolean(aXMLPath + 'forobject'));
    mBO.SetFieldValueAsinteger('X_FieldType',  aXML.GetElementAsinteger(aXMLPath + 'type'));
    mBO.SetFieldValueAsFloat('X_FieldSize',  aXML.GetElementAsFloat(aXMLPath + 'size'));
    mBO.SetFieldValueAsBoolean('X_FieldIsID',  aXML.GetElementAsBoolean(aXMLPath + 'isid'));
    mBO.SetFieldValueAsString('X_FieldReference',  (aXML.GetElementAsString(aXMLPath + 'reference')));
    mBO.SetFieldValueAsString('X_FieldCollection',  (aXML.GetElementAsString(aXMLPath + 'collection')));
    mBO.SetFieldValueAsString('X_FieldObjectValue',  (aXML.GetElementAsString(aXMLPath + 'objectvalue')));
    mBO.SetFieldValueAsBoolean('X_FieldReferenceVisible',  aXML.GetElementAsBoolean(aXMLPath + 'referencevisible'));
    mBO.SetFieldValueAsString('X_FieldSQLValue',  (aXML.GetElementAsString(aXMLPath + 'sqlvalue')));
    mBO.SetFieldValueAsString('X_FieldSQLTable',  (aXML.GetElementAsString(aXMLPath + 'sqltable')));
    mBO.SetFieldValueAsBoolean('X_FieldForForm',  aXML.GetElementAsBoolean(aXMLPath + 'forform'));
    mBO.SetFieldValueAsBoolean('X_FieldForMassForm',  aXML.GetElementAsBoolean(aXMLPath + 'formassform'));
    mBO.SetFieldValueAsBoolean('X_FieldForAddOnly',  aXML.GetElementAsBoolean(aXMLPath + 'foraddonly'));
    mBO.SetFieldValueAsBoolean('X_FieldForList',  aXML.GetElementAsBoolean(aXMLPath + 'forlist'));
    mBO.SetFieldValueAsinteger('X_FieldRowPosition',  aXML.GetElementAsinteger(aXMLPath + 'rowposition'));
    mBO.SetFieldValueAsinteger('X_FieldColPosition',  aXML.GetElementAsinteger(aXMLPath + 'colposition'));
    mBO.SetFieldValueAsinteger('X_FieldSectPosition',  aXML.GetElementAsinteger(aXMLPath + 'sectposition'));
    mBO.SetFieldValueAsString('X_FieldFormSection',  (aXML.GetElementAsString(aXMLPath + 'formsection')));
    mBO.SetFieldValueAsinteger('X_FieldFormPosIndex',  aXML.GetElementAsinteger(aXMLPath + 'formposindex'));
    mBO.SetFieldValueAsinteger('X_FieldFormWidth',  aXML.GetElementAsinteger(aXMLPath + 'formwidth'));
    mBO.SetFieldValueAsinteger('X_FieldFormDisplay',  aXML.GetElementAsinteger(aXMLPath + 'formdisplay'));
    mBO.SetFieldValueAsinteger('X_FieldListPosIndex',  aXML.GetElementAsinteger(aXMLPath + 'listposindex'));
    mBO.SetFieldValueAsinteger('X_FieldListWidth',  aXML.GetElementAsinteger(aXMLPath + 'listwidth'));
    mBO.SetFieldValueAsString('X_FieldFormSpec',  (aXML.GetElementAsString(aXMLPath + 'formspec')));
    mBO.SetfieldValueAsBoolean('X_FieldSysDefinition',  aXML.GetElementAsBoolean(aXMLPath + 'sys'));
    mBO.SetFieldValueAsString('X_FieldForListSortField', aXML.GetElementAsString (aXMLPath  + 'sortfield'));
    mBO.SetFieldValueAsString('X_FieldFormBackColorHEX', aXML.GetElementAsString (aXMLPath  + 'backcolor'));
    mBO.Save;
    result := true;
  finally
    mBO.Free;
    mList.Free;
  end;
end;



function XMLImportFilter (aOS : TNxCustomObjectSpace; aXML : TNxScriptingXMLWrapper; aXMLPath : string) :boolean;
var mBO : TNxCustomBusinessObject;
    mList : TStringList;
begin
  result := false;
  mList := TStringList.Create();
  try
    aOS.SQLSelect(Format(cSQLFilterListID,[(aXML.GetElementAsString(aXMLPath + 'class')),
       (aXML.GetElementAsString(aXMLPath + 'name')) ]), mList);

    mBO := aOS.CreateObject(Class_WebServiceFilterBusinessObject);
    if mList.Count > 0 then
   begin
      mBO.Load(mList[0],nil);
      if ((not mBO.GetFieldValueAsBoolean('X_FieldSysDefinition')) and  (aXML.GetElementAsBoolean(aXMLPath + 'sys'))) then
       exit;
    end
    else
    begin
      mBO.New;
      mBO.Prefill;
    end;

    mBO.SetFieldValueAsString('X_FieldClass',  (aXML.GetElementAsString(aXMLPath + 'class')));
    mBO.SetFieldValueAsString('X_FieldCLSID',  (aXML.GetElementAsString(aXMLPath + 'clsid')));
    mBO.SetFieldValueAsString('X_FieldName',  (aXML.GetElementAsString(aXMLPath + 'name')));
    mBO.SetFieldValueAsString('X_FieldCaption',  (aXML.GetElementAsString(aXMLPath + 'caption')));
    mBO.SetFieldValueAsBoolean('X_FieldForObject',  aXML.GetElementAsBoolean(aXMLPath + 'forobject'));
    mBO.SetFieldValueAsinteger('X_FieldType',  aXML.GetElementAsinteger(aXMLPath + 'type'));
    mBO.SetFieldValueAsFloat('X_FieldSize',  aXML.GetElementAsFloat(aXMLPath + 'size'));
    mBO.SetFieldValueAsString('X_FieldReference',  (aXML.GetElementAsString(aXMLPath + 'reference')));
    mBO.SetFieldValueAsString('X_FieldSQLValue',  (aXML.GetElementAsString(aXMLPath + 'sqlvalue')));
    mBO.SetFieldValueAsBoolean('X_FieldForForm',  aXML.GetElementAsBoolean(aXMLPath + 'forform'));
    mBO.SetFieldValueAsinteger('X_FieldRowPosition',  aXML.GetElementAsinteger(aXMLPath + 'rowposition'));
    mBO.SetFieldValueAsinteger('X_FieldColPosition',  aXML.GetElementAsinteger(aXMLPath + 'colposition'));
    mBO.SetFieldValueAsinteger('X_FieldSectPosition',  aXML.GetElementAsinteger(aXMLPath + 'sectposition'));
    mBO.SetFieldValueAsString('X_FieldFormSection',  (aXML.GetElementAsString(aXMLPath + 'formsection')));
    mBO.SetFieldValueAsinteger('X_FieldFormPosIndex',  aXML.GetElementAsinteger(aXMLPath + 'formposindex'));
    mBO.SetFieldValueAsinteger('X_FieldFormWidth',  aXML.GetElementAsinteger(aXMLPath + 'formwidth'));
    mBO.SetFieldValueAsinteger('X_FieldFormDisplay',  aXML.GetElementAsinteger(aXMLPath + 'formdisplay'));
    mBO.SetFieldValueAsString('X_FieldFormSpec',  (aXML.GetElementAsString(aXMLPath + 'formspec')));
    mBO.SetfieldValueAsBoolean('X_FieldSysDefinition',  aXML.GetElementAsBoolean(aXMLPath + 'sys'));
    mBO.Save;
    result := true;
  finally
    mBO.Free;
    mList.Free;
  end;
end;


procedure XMLExportSelectedModules (Sender:TObject);
var mXML : TNxScriptingXMLWrapper;
    mBO : TNxCustomBusinessObject;
    i : integer;
    mFileName : string;
    mList, mObjects, mExportedObjects,mExportedModules : TStringList;
    mOS : TNxCustomObjectSpace;
    mGrid : TDBGrid;
begin
  if not PromptForFileName(mFileName, '*.xml','*.xml','Export definic','',true) then exit;
  mXML := TNxScriptingXMLWrapper.Create();
  mList := TStringList.Create();
  mObjects := TStringList.Create();
  mExportedObjects := TStringList.Create();
  mExportedModules := TStringList.Create();
  mOS :=  TComponent(Sender).Site.BaseObjectSpace;
  mBO := mOS.CreateObject(Class_WebServiceModuleBusinessObject);
  mGrid := TDBGrid( TComponent(Sender).Site.FindChildControl('pnList.grdList'));
  try
    If not (mGrid <> nil) then exit;
    mGrid.FillListFromSelectedRows_1(mList);
    mXML.CreateEmpty('data');
    mXML.DateSeparator := '.';
    mXML.TrueValue:= 'A';
    mXML.FalseValue:= 'N';
    mXML.DecimalSeparator := '.';
    mXML.DateTimeFormat := 'YYYY-MM-DD';
    mXML.AddElement('modules');

    // Pridani modulu
    for i:=0 to mList.Count-1 do
    begin
      mBO.Load(mList[i],nil);
      mObjects.Add(mBO.GetFieldValueAsString('X_FieldName'));
      XMLExportModule(mBO, mXML, mExportedModules);
      XMLExportFilters(mOS,mBO.GetFieldValueAsString('X_FieldName'), mXML, mExportedObjects , mExportedModules);
    end;

    // pridani popisu policek
    if mObjects.Count > 0 then
    begin
     if mEXportedObjects.Count = 0 then  mXML.AddElement('fields');
      for i:= 0 to mList.Count - 1 do
        XMLExportFields(mOS, mObjects[i], mXML, mEXportedObjects, mExportedModules );
    end;



  finally
    ShowMessage('Export do souboru '+ mFileName + ' byl dokončen.');
    mXML.SaveToFile(mFileName,'utf-8' );
    mXML.Free;
    mList.Free;
    mExportedObjects.Free;
    mBO.Free;
    mObjects.Free;

  end;
end;


procedure XMLExportSelectedFields (Sender:TObject);
var mXML : TNxScriptingXMLWrapper;
    mBO : TNxCustomBusinessObject;
    i : integer;
    mFileName : string;
    mList, mObjects, mExportedObjects,mExportedModules : TStringList;
    mOS : TNxCustomObjectSpace;
    mGrid : TDBGrid;
begin
  if not PromptForFileName(mFileName, '*.xml','*.xml','Export definic','',true) then exit;
  mXML := TNxScriptingXMLWrapper.Create();
  mList := TStringList.Create();
  mObjects := TStringList.Create();
  mExportedObjects := TStringList.Create();
  mExportedModules := TStringList.Create();
  mOS :=  TComponent(Sender).site.BaseObjectSpace;
  mBO := mOS.CreateObject(Class_WebServiceDescriptionBusinessObject);
  mGrid := TDBGrid( TComponent(Sender).Site.FindChildControl('pnList.grdList'));
  try
    If not (mGrid <> nil) then exit;
    mGrid.FillListFromSelectedRows_1(mList);
    mXML.CreateEmpty('data');
    mXML.DateSeparator := '.';
    mXML.TrueValue:= 'A';
    mXML.FalseValue:= 'N';
    mXML.DecimalSeparator := '.';
    mXML.DateTimeFormat := 'YYYY-MM-DD';
    mXML.AddElement('modules');
    mXML.AddElement('fields');
    // Pridani modulu
    for i:=0 to mList.Count-1 do
    begin
      mBO.Load(mList[i],nil);
      mExportedModules.Add(mBO.GetFieldValueAsString('X_FieldClass'));
      XMLExportFields(mOS, mBO.GetFieldValueAsString('X_FieldClass'), mXML, mEXportedObjects, mExportedModules,mBO.OID  );
    end;


  finally
    ShowMessage('Export do souboru '+ mFileName + ' byl dokončen.');
    mXML.SaveToFile(mFileName,'utf-8' );
    mXML.Free;
    mList.Free;
    mExportedObjects.Free;
    mBO.Free;
    mObjects.Free;

  end;
end;


procedure XMLExportFilters(aOS : TNxCustomObjectSpace; mObject: string;
   aXML : TNxScriptingXMLWrapper; aExportedList,aExportedModules : TStringList);
var mXMLPath : string;
   i : integer;
   mData :TMemoryDataset;
begin
  mdata := TMemoryDataset.Create(nil);

  aOS.SQLSelect2( 'select * from defrolldata where CLSID =' +
            QuotedStr(Class_WebServiceFilterBusinessObject) +
            ' and hidden =''N'' and X_FieldClass = '+QuotedStr(mObject), mData);

  if not mData.Eof then
  begin
    mData.First;
    while not mData.Eof do
    begin
      aXML.AddElement('filters.filter');
      i := aXML.getElementsCountInArray('filters.filter') - 1;
      mXMLPath := 'filters.filter['+IntTostr(i)+'].';
      aXML.SetElementAsString(mXMLPath + 'class',( mData.FieldByName('X_FieldClass').AsString));
      aXML.SetElementAsString(mXMLPath + 'clsid',( mData.FieldByName('X_FieldCLSID').AsString));
      aXML.SetElementAsString(mXMLPath + 'name',( mData.FieldByName('X_FieldName').AsString));
      aXML.SetElementAsString(mXMLPath + 'caption',( mData.FieldByName('X_FieldCaption').AsString));
      aXML.SetElementAsBoolean(mXMLPath + 'forobject',( mData.FieldByName('X_FieldForObject').AsString = 'A')  );
      aXML.SetElementAsInteger(mXMLPath + 'type',( mData.FieldByName('X_FieldType').AsInteger));
      aXML.SetElementAsFloat(mXMLPath + 'size',( mData.FieldByName('X_FieldSize').AsFloat));
      aXML.SetElementAsString(mXMLPath + 'reference',( mData.FieldByName('X_FieldReference').AsString));
      aXML.SetElementAsString(mXMLPath + 'sqlvalue',( mData.FieldByName('X_FieldSQLValue').AsString));
      aXML.SetElementAsBoolean(mXMLPath + 'forform',( mData.FieldByName('X_FieldForForm').AsString = 'A'));
      aXML.SetElementAsInteger(mXMLPath + 'rowposition',( mData.FieldByName('X_FieldRowPosition').AsInteger));
      aXML.SetElementAsInteger(mXMLPath + 'colposition',( mData.FieldByName('X_FieldColPosition').AsInteger));
      aXML.SetElementAsInteger(mXMLPath + 'sectposition',( mData.FieldByName('X_FieldSectPosition').AsInteger));
      aXML.SetElementAsString(mXMLPath + 'formsection',( mData.FieldByName('X_FieldFormSection').AsString));
      aXML.SetElementAsInteger(mXMLPath + 'formposindex',( mData.FieldByName('X_FieldFormPosIndex').AsInteger));
      aXML.SetElementAsInteger(mXMLPath + 'formwidth',( mData.FieldByName('X_FieldFormWidth').AsInteger));
      aXML.SetElementAsInteger(mXMLPath + 'formdisplay',( mData.FieldByName('X_FieldFormDisplay').AsInteger));
      aXML.SetElementAsString(mXMLPath + 'formspec',( mData.FieldByName('X_FieldFormSpec').AsString));
      aXML.SetElementAsBoolean(mXMLPath + 'sys',( mData.FieldByName('X_FieldSysDefinition').AsString = 'A')  );


      if mData.FieldByName('X_FieldReference').AsString <> '' then
         XMLExportfields ( aOS, mData.FieldByName('X_FieldReference').AsString, aXML, aExportedList, aExportedModules);

      mData.Next;
    end;
  end;
end;


procedure XMLExportFields( aOS : TNxCustomObjectSpace; aObject : string;
   aXML : TNxScriptingXMLWrapper; aExportedList,aExportedModules : TStringList;
   aID: string = '');
var mXMLPath : string;
   i : integer;
   mData :TMemoryDataset;

begin
  // kvuli zanoreni a exeportu modulu ktere jsou potreba pro spravne nastaveni

  XMLExportModuleByName(aOS , aObject, aXML,aEXportedList,  aExportedModules);


  // pokud nenajdu objekt mezi exporotvanymi mohu pokracovat dal
  mdata := TMemoryDataset.Create(nil);
  if aID = '' then
  begin
    aExportedList.Sort;
    if aEXportedList.Find(aObject,i) then exit
    else
      aExportedList.Add(aObject);

    aOS.SQLSelect2( 'select * from defrolldata where CLSID =' +
            QuotedStr(Class_WebServiceDescriptionBusinessObject) +
            ' and hidden =''N'' and X_FieldClass = '+QuotedStr(aObject), mData);
  end
  else
    aOS.SQLSelect2( 'select * from defrolldata where id = '+QuotedStr(aID), mData);

  if not mData.Eof then
  begin
    mData.First;
    while not mData.Eof do
    begin
      aXML.AddElement('fields.field');
      i := aXML.getElementsCountInArray('fields.field') - 1;
      mXMLPath := 'fields.field['+IntTostr(i)+'].';
      aXML.SetElementAsString(mXMLPath + 'class',( mData.FieldByName('X_FieldClass').AsString));
      aXML.SetElementAsString(mXMLPath + 'clsid',( mData.FieldByName('X_FieldCLSID').AsString));
      aXML.SetElementAsString(mXMLPath + 'name',( mData.FieldByName('X_FieldName').AsString));
      aXML.SetElementAsString(mXMLPath + 'caption',( mData.FieldByName('X_FieldCaption').AsString));
      aXML.SetElementAsBoolean(mXMLPath + 'forobject',( mData.FieldByName('X_FieldForObject').AsString = 'A')  );
      aXML.SetElementAsInteger(mXMLPath + 'type',( mData.FieldByName('X_FieldType').AsInteger));
      aXML.SetElementAsFloat(mXMLPath + 'size',( mData.FieldByName('X_FieldSize').AsFloat));
      aXML.SetElementAsBoolean(mXMLPath + 'isid',( mData.FieldByName('X_FieldIsID').AsString = 'A'));
      aXML.SetElementAsString(mXMLPath + 'reference',( mData.FieldByName('X_FieldReference').AsString));
      aXML.SetElementAsString(mXMLPath + 'collection',( mData.FieldByName('X_FieldCollection').AsString));
      aXML.SetElementAsString(mXMLPath + 'objectvalue',( mData.FieldByName('X_FieldObjectValue').AsString));
      aXML.SetElementAsBoolean(mXMLPath + 'referencevisible',( mData.FieldByName('X_FieldReferenceVisible').AsString = 'A'));
      aXML.SetElementAsString(mXMLPath + 'sqlvalue',( mData.FieldByName('X_FieldSQLValue').AsString));
      aXML.SetElementAsString(mXMLPath + 'sqltable',( mData.FieldByName('X_FieldSQLTable').AsString));
      aXML.SetElementAsBoolean(mXMLPath + 'forform',( mData.FieldByName('X_FieldForForm').AsString = 'A'));
      aXML.SetElementAsBoolean(mXMLPath + 'formassform',( mData.FieldByName('X_FieldForMassForm').AsString = 'A'));
      aXML.SetElementAsBoolean(mXMLPath + 'foraddonly',( mData.FieldByName('X_FieldForAddOnly').AsString = 'A'));
      aXML.SetElementAsBoolean(mXMLPath + 'forlist',( mData.FieldByName('X_FieldForList').AsString = 'A'));
      aXML.SetElementAsInteger(mXMLPath + 'rowposition',( mData.FieldByName('X_FieldRowPosition').AsInteger));
      aXML.SetElementAsInteger(mXMLPath + 'colposition',( mData.FieldByName('X_FieldColPosition').AsInteger));
      aXML.SetElementAsInteger(mXMLPath + 'sectposition',( mData.FieldByName('X_FieldSectPosition').AsInteger));
      aXML.SetElementAsString(mXMLPath + 'formsection',( mData.FieldByName('X_FieldFormSection').AsString));
      aXML.SetElementAsInteger(mXMLPath + 'formposindex',( mData.FieldByName('X_FieldFormPosIndex').AsInteger));
      aXML.SetElementAsInteger(mXMLPath + 'formwidth',( mData.FieldByName('X_FieldFormWidth').AsInteger));
      aXML.SetElementAsInteger(mXMLPath + 'formdisplay',( mData.FieldByName('X_FieldFormDisplay').AsInteger));
      aXML.SetElementAsInteger(mXMLPath + 'listposindex',( mData.FieldByName('X_FieldListPosIndex').AsInteger));
      aXML.SetElementAsInteger(mXMLPath + 'listwidth',( mData.FieldByName('X_FieldListWidth').AsInteger));
      aXML.SetElementAsString(mXMLPath + 'formspec',( mData.FieldByName('X_FieldFormSpec').AsString));
      aXML.SetElementAsBoolean(mXMLPath + 'sys',( mData.FieldByName('X_FieldSysDefinition').AsString = 'A')  );
      aXML.SetElementAsString(mXMLPath + 'sortfield',( mData.FieldByName('X_FieldForListSortField').AsString));
      aXML.SetElementAsString(mXMLPath + 'backcolor',( mData.FieldByName('X_FieldFormBackColorHEX').AsString));


      if mData.FieldByName('X_FieldReference').AsString <> '' then
         XMLExportfields ( aOS, mData.FieldByName('X_FieldReference').AsString, aXML, aExportedList,aExportedModules );

      if mData.FieldByName('X_FieldCollection').AsString <> '' then
         XMLExportfields ( aOS, mData.FieldByName('X_FieldCollection').AsString, aXML, aExportedList, aExportedModules);

      mData.Next;
    end;
  end;
end;

procedure XMLExportModuleByName(aOS: TNxCustomObjectSpace;aObjectName : string;
    aXML : TNxScriptingXMLWrapper; aExportedObjects, aExportedModules : TStringList);
var mBO : TNxCustomBusinessObject;
    mList : TStringList;
    i : integer;
begin
  aExportedModules.Sort;
  if aExportedModules.Find(aObjectName,i) then exit;
  mList := TStringList.Create();
  try
    aOS.SQLSelect(Format(cSQLModuleListID,[Class_WebServiceModuleBusinessObject,aObjectName]), mList);
    mBO := aOS.CreateObject(Class_WebServiceModuleBusinessObject);
    if mList.Count > 0 then
    begin
      mBO.Load(mList[0],nil);

      XMLExportModule(mBO, aXML, aExportedModules ) ;
      XMLExportFilters(aOS,mBO.GetFieldValueAsString('X_FieldName'), aXML, aExportedObjects , aExportedModules);
    end;
  finally
    mBO.Free;
    mList.Free;
  end;
end;




procedure XMLExportModule (Self: TNxCustombusinessObject;
    aXML : TNxScriptingXMLWrapper; aExportedModules : TStringList );
var mXMLPath : string;
     i : integer;

begin
  aExportedModules.Sort;
  if aExportedModules.Find(Self.GetFieldValueAsString('X_FieldName'),i) then exit;

  aExportedModules.Add( Self.GetFieldValueAsString('X_FieldName'));

  aXML.AddElement('modules.module') ;
  i := aXML.getElementsCountInArray('modules.module') - 1 ;
  mXMLPath := 'modules.module['+IntTostr(i)+'].';
  aXML.SetElementAsString(mXMLPath + 'name',(Self.GetFieldValueAsString('Name'))); // Název
  aXML.SetElementAsString(mXMLPath + 'object',(Self.GetFieldValueAsString('X_FieldName'))); // Objekt
  aXML.SetElementAsString(mXMLPath + 'caption',(Self.GetFieldValueAsString('X_FieldCaption'))); // Objekt
  aXML.SetElementAsString(mXMLPath + 'description',(Self.GetFieldValueAsString('X_FieldSQLValue'))); // popis
  aXML.SetElementAsBoolean(mXMLPath + 'ismodule',Self.GetFieldValueAsBoolean('X_FieldForObject')); // modulem
  aXML.SetElementAsString(mXMLPath + 'dynsql',(Self.GetFieldValueAsString('X_FieldCLSID'))); // DynSQL
  aXML.SetElementAsString(mXMLPath + 'dynsqlcondition',(Self.GetFieldValueAsString('X_FieldSQLCondition'))); // podmínka DynSQL
  aXML.SetElementAsBoolean(mXMLPath + 'havehidden',Self.GetFieldValueAsBoolean('X_FieldForList')); // má hidden
  aXML.SetElementAsString(mXMLPath + 'baseorder',(Self.GetFieldValueAsString('X_FieldSQLJoin'))); // základní řazení
  aXML.SetElementAsBoolean(mXMLPath + 'baseorderdesc',Self.GetFieldValueAsBoolean('X_FieldForAddOnly')); // sestupne
  aXML.SetElementAsString(mXMLPath + 'sql',(Self.GetFieldValueAsString('X_FieldFormSpec'))); // SQL
  aXML.SetElementAsString(mXMLPath + 'script',(Self.GetFieldValueAsString('X_FieldObjectValue'))); // SCript
  aXML.SetElementAsString(mXMLPath + 'report',(Self.GetFieldValueAsString('X_FieldReference'))); // Report ID
  aXML.SetElementAsString(mXMLPath + 'reportscript',(Self.GetFieldValueAsString('X_FieldValue'))); // Report script
  aXML.SetElementAsInteger(mXMLPath + 'actrel',(Self.GetFieldValueAsInteger('X_FieldColPosition'))); // Vazba na akivitu
  aXML.SetElementAsString(mXMLPath + 'docrel',(Self.GetFieldValueAsString('X_FieldFormPosIndex'))); // Vazba na dokument
  aXML.SetElementAsString(mXMLPath + 'actionsnames',(Self.GetFieldValueAsString('X_ModulActNames'))); // názvy akcí
  aXML.SetElementAsString(mXMLPath + 'actions',(Self.GetFieldValueAsString('X_ModulFunctions'))); // akce
  aXML.SetElementAsString(mXMLPath + 'actions2',(Self.GetFieldValueAsString('X_ModulFunctions2'))); // akce
  aXML.SetElementAsBoolean(mXMLPath + 'sys',( Self.GetFieldValueAsBoolean('X_FieldSysDefinition')));

  aXML.SetElementAsInteger(mXMLPath + 'moduleposition',(Self.GetFieldValueAsInteger('X_FieldListPosIndex'))); // Vazba na akivitu
  aXML.SetElementAsString(mXMLPath + 'warnemailsql',(Self.GetFieldValueAsString('X_ModulWarnEmailSQL'))); // akce
end;


function CreateCheckBox(AName, ACaption: string; AChecked: Boolean;
  ALeft, ATop, AWidth: Integer; ALblWidth: Integer; AParent: TWinControl): TCheckBox;
var mLbl: TLabel;
begin
  mLbl:= TLabel.Create(AParent);
  mLbl.Parent:= AParent;
  mLbl.Top:= ATop + 5;
  mLbl.Left:= ALeft;
  mLbl.AutoSize:= False;
  if AName <> '' then
    mLbl.Name:= 'lbl_' + AName;
  if ALblWidth > -1 then
  begin
    mLbl.Width:= ALblWidth
  end else
  begin
    mLbl.AutoSize:= True;
    ALblWidth:= mLbl.Width + 10;
  end;
  mLbl.Caption:= ACaption;

  Result:= TCheckBox.Create(AParent);
  Result.Parent:= AParent;
  Result.Top:= ATop + 3;
  Result.Left:= ALeft + ALblWidth;
  Result.Checked:= AChecked;
  if AName <> '' then
    Result.Name:= 'cbx_' + AName;
  Result.Width:= Result.Height;
  Result.Caption:= '';
end;

function CreateRollComboEdit(AName, ACaption, AClassID, ATextField, AControlField, AID: string;
  ALeft, ATop, AWidth, ALblWidth, ABevelWidth: Integer; AParent: TWinControl;
  AParam: string = ''): TRollComboEdit;
var mLbl, mLbl1: TLabel;
begin
  mLbl:= TLabel.Create(AParent);
  mLbl.Parent:= AParent;
  mLbl.Top:= ATop + 5;
  mLbl.Left:= ALeft;
  mLbl.AutoSize:= False;
  if AName <> '' then
    mLbl.Name:= 'lbl_' + AName;
  if ALblWidth > -1 then
  begin
    mLbl.Width:= ALblWidth
  end else
  begin
    mLbl.AutoSize:= True;
    ALblWidth:= mLbl.Width + 10;
  end;
  mLbl.Caption:= ACaption;

  mLbl1:= TLabel.Create(AParent);
  mLbl1.Parent:= AParent;
  mLbl1.Top:= ATop + 5;
  mLbl1.AutoSize:= False;
  mLbl1.Caption:= '';
  if AName <> '' then
    mLbl1.Name:= 'lblBev_' + AName;
  mLbl1.Width:= ABevelWidth;

  Result:= TRollComboEdit.Create(AParent);
  Result.Parent:= AParent;
  Result.ClassID:= AClassID;
  Result.ForcedField:= True;
  Result.Prefilling:= pmNone;
  Result.TextField:= ATextField;
  Result.Parameters.Add(AParam);
  Result.Top:= ATop + 3;
  Result.Left:= ALeft + ALblWidth;
  if AControlField <> '' then
  begin
    Result.ConnectedControlField:= AControlField;
    Result.ConnectedControl:= mLbl1;
  end;
  if AName <> '' then
    Result.Name:= 'ced_' + AName;
  Result.DataText:= AID;
  Result.Width:= AWidth - ALblWidth - ABevelWidth - 10;
end;


function CreateEdit(AName, ACaption, aText: string;
  ALeft, ATop, AWidth: Integer; ALblWidth: Integer; AParent: TWinControl): TEdit;
var mLbl: TLabel;
begin
  mLbl:= TLabel.Create(AParent);
  mLbl.Parent:= AParent;
  mLbl.Top:= ATop + 5;
  mLbl.Left:= ALeft;
  mLbl.AutoSize:= False;
  if AName <> '' then
    mLbl.Name:= 'lbl_' + AName;
  if ALblWidth > -1 then
  begin
    mLbl.Width:= ALblWidth
  end else
  begin
    mLbl.AutoSize:= True;
    ALblWidth:= mLbl.Width + 10;
  end;
  mLbl.Caption:= ACaption;

  Result:= TEdit.Create(AParent);
  Result.Parent:= AParent;
  Result.Top:= ATop;
  Result.Left:= ALeft + ALblWidth;
  Result.Text := aText;
  if AName <> '' then
    Result.Name:= 'ed_' + AName;
  Result.Width:= AWidth - ALblWidth;
end;

function CreateMemo(AName, ACaption, aText: string;
  ALeft, ATop, AWidth: Integer; ALblWidth, aHeight: Integer; AParent: TWinControl): TMemo;
var mLbl: TLabel;
begin
  mLbl:= TLabel.Create(AParent);
  mLbl.Parent:= AParent;
  mLbl.Top:= ATop + 5;
  mLbl.Left:= ALeft;
  mLbl.AutoSize:= False;
  if AName <> '' then
    mLbl.Name:= 'lbl_' + AName;
  if ALblWidth > -1 then
  begin
    mLbl.Width:= ALblWidth
  end else
  begin
    mLbl.AutoSize:= True;
    ALblWidth:= mLbl.Width + 10;
  end;
  mLbl.Caption:= ACaption;

  Result:= TMemo.Create(AParent);
  Result.Parent:= AParent;
  Result.Top:= ATop;
  Result.Left:= ALeft + ALblWidth;
  Result.Text := aText;
  Result.ScrollBars := ssBoth;

  if AName <> '' then
    Result.Name:= 'ed_' + AName;

  Result.Width:= AWidth - ALblWidth;
  Result.Height := aHeight;
end;

function GetTextFromEdit(AForm: TSiteForm; AName: string): string;
begin
  Result:= '0000000000';
  try
    Result:= TEdit( AForm.FindChildControl( 'ed_' + AName)).Text
  except end;
end;

procedure SetTextToEdit(AForm: TSiteForm; AName: string; AValue: string);
begin
  try
    TEdit(AForm.FindChildControl( 'ed_' + AName)).Text:= AValue;
  except end;
end;

procedure SetTextToMemo(AForm: TSiteForm; AName: string; AValue: string);
begin
  try
    TMemo(AForm.FindChildControl( 'ed_' + AName)).Text:= AValue;
  except end;
end;


function GetTextFromMemo(AForm: TSiteForm; AName: string): string;
begin
  Result:= '';
  try
    Result:= TMemo( AForm.FindChildControl( 'ed_' + AName)).Text
  except end;
end;


function GetIDFromRollComboEdit(AForm: TSiteForm; AName: string): string;
begin
  Result:= '0000000000';
  try
    Result:= TRollComboEdit(AForm.FindChildControl('ced_' + AName)).DataText
  except end;
end;

procedure SetIDToRollComboEdit(AForm: TsiteForm; AName: string; AValue: string);
begin
  try
    TRollComboEdit(AForm.FindChildControl( 'ced_' + AName)).DataText:= AValue;
  except end;
end;

function GetStringBoolFromCheckBox(AForm: TSiteForm; AName: string): string;
begin
  Result:= '0000000000';
  try
    Result:= 'N';
    if TCheckBox(AForm.FindChildControl( 'cbx_' + AName)).Checked then
      Result:= 'A'
  except end;
end;

procedure SetStringBoolToCheckBox(AForm: TSiteForm; AName: string; AValue: string);
begin
  try
    TCheckBox(AForm.FindChildControl('cbx_' + AName)).Checked:= AValue = 'A';
  except end;
end;


const
  cRelatedDocs = 'select RightSide_ID from Relations where Rel_Def = %d and LeftSide_ID = ''%s''';

function  GetUserField (AOS : TNxCustomObjectSpace; aField : string): string;
var mBO : TNXCustomBusinessObject;
begin
  Try
    mBO := AOS.CreateObject(Class_SecurityUser);
    mBO.Load(NxGetActualUSerID(aOS), nil);
    result := mBO.GetFieldVAlueAsString(aField);
  finally
    mBO.FRee;
  end;
end;

function GetRelationNumberForModul(aOS : TNxcustomObjectSpace; aModule : string ; aType: integer): integer;
var mBO : TNxCustomBusinessObject;
    mModuleID : string;
begin
  result := 0;
  mModuleID := GetFirstSQLResult(format(cSQLModuleListID,[Class_WebServiceModuleBusinessObject,aModule]), aOS,'');
  if not NxIsEmptyOID(mModuleID) then
  try
    mBO := aOS.CreateObject(Class_WebServiceModuleBusinessObject);
    mBO.Load(mModuleID, nil);
    case aType of
      cModuleRelActivity : result := mBO.GetFieldValueAsInteger('X_FieldColPosition');
      cModuleRelDocument : result := mBO.GetFieldValueAsInteger('X_FieldFormPosIndex');
    else
      result := 0;
    end;
  finally
    mBO.Free;
  end;
end;

function ControlLicPDMDoc :boolean;
var mLicence : integer;
begin
  mLicence := GetLicence( cLicPDMDocs,cLicPDMDoc) ; // do budoucna zjisteni skutecne licence
  result := (mLicence > 0);
end;

procedure GetReportDefinition(Self:TNxCustomBusinessObject; var aDynSQLCLSID, aReportID : string);

var mListModuleID  : string;
    mList : TstringList;
    mModuleBO : TNxCustomBusinessObject;

begin
  if  Self.ClassName <> '' then
  begin
    mListModuleID := GetFirstSQLResult(format(cSQLFindReportbyTable,[Class_WebServiceModuleBusinessObject,'%'+Self.ClassName+'%']), Self.ObjectSpace,'');
    if (not NxIsEmptyOID(mListModuleID)) then
    begin
      mModuleBO := Self.ObjectSpace.CreateObject(Class_WebServiceModuleBusinessObject);
      mModuleBO.Load(mListModuleID, nil);
      aReportID := mModuleBO.GetFieldVAlueAsString('X_FieldReference');
      aDynSQLCLSID := GetFirstSQLResult(format(cSQLReportDynID,[aReportID]),Self.ObjectSpace,'');
      mModuleBo.FRee;
    end;
  end;
end;


Function SavePDF(Self: TNxCustomBusinessObject):string;
var mFilePath, mFileName : string;
    mList : TStringList;
    mOLE,mOLEDoc, mOleData, mOleConts , mOleCont:variant;
    mOID , mReportID, mDynSQLCLSID,mDocCategory : string;
    mContext : TNxContext;
begin
  GetReportDefinition (Self, mDynSQLCLSID, mReportID );
  mDocCategory :=GetDataFromStorage(Self.ObjectSpace, 'DocumentCategory', '0000000000');
  mOID := GetFirstSQLResult(Format( cSQLDocumentID ,[Self.DisplayName, mDocCategory]), Self.ObjectSpace,'');
  mList := TStringList.Create();
  mContext :=  NxCreateNotLoggedcontext_1(Self);
  try
    mContext.LogOn (GetStorageUserLogin(Self.ObjectSpace),GetStorageUserPass(Self.ObjectSpace));

    mList.Add(Self.OID);
    mFilePath := NxEvalObjectExprAsString(Self,cPath);
    mFileName := NxEvalObjectExprAsString(Self,cFile);

    mOLE := mContext.GetAbraOLEApplication();
    mOleDoc := mOLE.CreateDocumentDriver();
    CFxReportManager.PrintByIDs(mContext,
      mList,mDynSQLCLSID,mReportID,
      rtoFile,pekPDF,mFilePath, mFileName);
    if FileExists(mFilePath+mFileName) then
    begin
      if NxIsEmptyOID(mOID) then
      begin
        mOleDoc.NewDocument(mDocCategory);
        mOleData := mOleDoc.Document;
        mOleData.ValueByName('Description') := 'PDF '+Self.displayName;
        mOleDoc.AddContentFromFile (mFilePath+mFileName);
      end
      else
      begin
        mOleDoc.LoadDocument(mOID);
        mOleData := mOleDoc.Document;
        mOleConts :=  mOleData.ValueByName('Contents');
        mOleCont := mOleConts.Item(0);
        mOleDoc.LoadContentFromFile(mOleCont,mFilePath+mFileName);
      end;
      if NxIsEmptyOID(Self.GetFieldValueAsString('Firm_ID.Firm_ID')) then
        mOleData.ValueByName('Firm_Id') := Self.GetFieldValueAsString('Firm_ID')
      else
        mOleData.ValueByName('Firm_Id') := Self.GetFieldValueAsString('Firm_ID.Firm_ID');
      mOleDoc.SaveDocument;
      DeleteFile(mFilePath+mFileName);
      if NxIsEmptyOID(mOID) then
      begin
        mOID := GetFirstSQLResult(Format( cSQLDocumentID ,[Self.DisplayName,mDocCategory ]), Self.ObjectSpace,'');

        if not NxIsEmptyOID(mOID) then NewRelation(mContext.GetObjectSpace,632, Self.OID, mOID);
      end;

    end;
    result := mOID;
  finally
    mList.Free;
    mContext.Free;
  end;

end;




function SQLSingleSelect(AOS: TNxCustomObjectSpace; ASQL: string): string;
var
  mIDs: TStringList;
begin
  Result := '';

  if Assigned(AOS) and (ASQL <> '') then
  begin
    mIDs := TStringList.Create;
    try
      SQLMultiSelect(AOS, ASQL, mIDs);
      if mIDs.Count > 0 then
        Result := NxSearchReplace(mIDs.Strings[0], '"', '', [srAll]);
    finally
      mIDs.Free;
    end;
  end;
end;

procedure SQLMultiSelect(AOS: TNxCustomObjectSpace; ASQL: string; AIDs: TStringList);
begin
  if Assigned(AIDs) and Assigned(AOS) and (ASQL <> '') then
    AOS.SQLSelect(ASQL, AIDs);
end;

function CreateMemData(AOwner: TComponent): TMemoryDataset;
begin
  Result := TMemoryDataset.Create(AOwner);
  Result.Active := True;
  Result.FieldDefs.Add('fldDocDescription', ftString, 150);
  Result.FieldDefs.Add('fldContentDescription', ftString, 100);
  Result.FieldDefs.Add('fldContentFileName', ftString, 260);
  Result.FieldDefs.Add('fldContentPath', ftString, 500);
  Result.Name := 'dtMemData';
  Result.Close;
end;

procedure PrepareDialog(ADialog: TForm; ADataSet: TMemoryDataset);
var
  pnlBottom, pnlTop: TPanel;
  btnOk, btnCancel: TButton;
  grdDocSel: TDBGrid;
begin
  ADialog.Name := 'dlgPredani';
  ADialog.Position := poScreenCenter;
  ADialog.Visible := False;
  ADialog.FormStyle := fsNormal;
  ADialog.KeyPreview := True;
  ADialog.Width := 600;
  ADialog.Height := 600;
  ADialog.Constraints.MinWidth := 600;
  ADialog.Constraints.MinHeight := 600;
  ADialog.KeyPreview := True;
  ADialog.OnKeyDown := @dlgDocSelKeyDown;

  pnlBottom := TPanel.Create(ADialog);
  pnlBottom.Parent := ADialog;
  pnlBottom.Name := 'pnlDocSelBottom';
  pnlBottom.BevelOuter := bvNone;
  pnlBottom.BevelInner := bvNone;
  pnlBottom.Align := alBottom;
  pnlBottom.Height := 41;
  pnlBottom.Caption := '';

  grdDocSel := CreateDocSelRowsGrid(ADialog, ADialog, ADataSet);

  btnOk := TButton.Create(ADialog);
  btnOk.Parent := pnlBottom;
  btnOk.Name := 'btnDocSelOk';
  btnOk.Caption := 'OK';
  btnOk.ModalResult := mrOk;
  btnOk.Width := 75;
  btnOk.Height := 25;
  btnOk.Left := pnlBottom.Width - (2 * 76 + 2);
  btnOk.Top := 8;
  btnOk.Font.Style := [fsBold];
  btnOk.Anchors := [akRight];

  btnCancel := TButton.Create(ADialog);
  btnCancel.Parent := pnlBottom;
  btnCancel.Name := 'btnDocSelCancel';
  btnCancel.Caption := 'Zrušit';
  btnCancel.ModalResult := mrCancel;
  btnCancel.Width := 75;
  btnCancel.Height := 25;
  btnCancel.Left := pnlBottom.Width - (1 * 76 + 2);
  btnCancel.Top := 8;
  btnCancel.Font.Style := [fsBold];
  btnCancel.Anchors := [akRight];

  ADialog.ActiveControl := btnOk;
end;

function CreateDocSelRowsGrid(AOwner: TComponent; AParent: TWinControl; ADataSet: TMemoryDataset): TDBGrid;
var
  mDataSource: TDataSource;
  i: Integer;
begin
  mDataSource := TDataSource.Create(AOwner);
  mDataSource.Name := 'dsDocSel';
  mDataSource.DataSet := ADataSet;

  Result := TDBGrid.Create(AOwner);
  Result.Parent := AParent;
  Result.Align := alClient;
  Result.Options := [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgAlwaysShowSelection, dgConfirmDelete, dgCancelOnExit];
  Result.MultiSelect := True;
  //Result.ScrollBars := ssBoth;
  Result.NxOptions := 0;

  with Result.Columns.Add do
  begin
    Expanded := False;
    FieldName := 'fldDocDescription';
    ReadOnly := True;
    Title.Caption := 'Dokument';
    Width := 250;
    Visible := True;
  end;
  {with Result.Columns.Add do
  begin
    Expanded := False;
    FieldName := 'fldContentDescription';
    ReadOnly := True;
    Title.Caption := 'Obsah';
    Width := 120;
    Visible := True;
  end;}
  with Result.Columns.Add do
  begin
    Expanded := False;
    FieldName := 'fldContentFileName';
    ReadOnly := True;
    Title.Caption := 'Název souboru';
    Width := 300;
    Visible := True;
  end;

  Result.Name := 'grdDocSel';
  Result.DataSource := mDataSource;
  Result.OnDblClick := @grdDocSelDblClick;
end;

procedure dlgDocSelKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Sender is TForm then
  begin
    case Key of
      13: if ssCtrl in Shift then
            TForm(Sender).ModalResult := mrOk;
      27: TForm(Sender).ModalResult := mrCancel;
    end;
  end;
end;

procedure grdDocSelDblClick(Sender: TObject);
begin
  TForm(TComponent(Sender).Owner).ModalResult := mrOk;
end;



function GetActivityRelationRightSideCLSID (aRel : integer) : string;
begin
  case aRel of
    1230: result := class_IssuedOrder;
    1269: result := Class_PDMReceivedDoc;
    1270: result := Class_IssuedOffer;
    1201: result := Class_ReceivedInvoice;
    1202: result := Class_InternalDocument;
    1229: result := Class_Document;
    1204: result := Class_OtherIncome;
    1203: result := Class_OtherExpense;
    1233: result := class_CashPaid;
    1228: result := Class_ReceivedDepositInvoice;
    1210: result := Class_PaymentOrder;
    1238: result := Class_BillOfDelivery;
    1255: result := Class_IssuedCreditNote;
    1259: result := Class_PLMCooperation;
 //     : result := Class_CDConfirm; // to to neumi :-/
    1258: result := Class_PLMProduceRequest;
  else
    result := '';
  end;
end;

function GetDocTypeCLSID (aDocType : string) : string;
begin
  case aDocType of
    'IO': result := class_IssuedOrder;
    'P1': result := Class_PDMReceivedDoc;
    'IF': result := Class_IssuedOffer;
    '04': result := Class_ReceivedInvoice;
    '00': result := Class_InternalDocument;
    'DO': result := Class_Document;
    '01': result := Class_OtherIncome;
    '02': result := Class_OtherExpense;
    '06': result := class_CashPaid;
    '11': result := Class_ReceivedDepositInvoice;
    '18': result := Class_PaymentOrder;
    '21': result := Class_BillOfDelivery;
    '60': result := Class_IssuedCreditNote;
    'CO': result := Class_PLMCooperation;
    'DC'  : result := Class_CDConfirm;
    'PQ': result := Class_PLMProduceRequest;
  else
    result := '';
  end;
end;



begin
end.
