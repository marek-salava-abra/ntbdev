
uses 'eu.abra.tour.APIWebServices.Const',
     'eu.abra.tour.APIWebServices.Lib',
     'eu.abra.tour.APIWebServices.XMLLogon',
     'eu.abra.tour.APIWebServices.XMLData';



procedure WebPrint(
   aOS :TNxCustomObjectSpace;
   aXML,aErrorXML, aRequestXML :TNxScriptingXMLWrapper;
   aXMLPath, aObject, aID : string;);
var mDataFields : TMemoryDataset;
   // mBO: TNxCustomBusinessObject;
    mPartXMLPath, mCyclePath : string;
    mModuleBO : tNxCustomBusinessObject;
    mContext :TNxContext;
    mList :tStringList;
    mListModuleID, mReportID, mDynSQLCLSID, mFileName : string;
    mSQLFilter : string;
    mTempFolder : string;
    i,j : integer;
    mOLE, mQuery, mCond, mDataSet : Variant;

begin
  mTempFolder := NxGetTempDir();
  mContext := NxCreateContext(aOS);
  try

  try
    mModuleBO := aOS.CreateObject(Class_WebServiceModuleBusinessObject);
    mList := TstringList.Create();
    mListModuleID := '';
    mListModuleID := GetFirstSQLResult(format(cSQLModuleListID,[Class_WebServiceModuleBusinessObject,aObject]),aOS,'');

    mModuleBO.Load(mListModuleID, nil);
    // nacteni IDcek , ktera jsou poslana
    try
      mPartXMLPath:= aXMLPath + '.' +  aObject;
      mCyclePath := '';
      try
        if aRequestXML.getElementsCountInArray(mPartXMLPath) > 1 then mCyclePath := '[0]'
        else  mCyclePath := '';

        if mCyclePath <> '' then aID := ''
        else
          if aID = '' then
            aID := aRequestXML.getElementAsString(mPartXMLPath + '.' + 'ID');

        if aID <> '' then  mList.Add(aID);
        for j := 0 to aRequestXML.getElementsCountInArray(mPartXMLPath) - 1 do
        try
          if  mCyclePath <> '' then mCyclePath := '['+ IntToStr(j)+']';
          if mCyclePath <> '' then aID := aRequestXML.getElementAsString(mPartXMLPath + mCyclePath + '.' + 'ID');
          if aID <> '' then   mList.Add(aiD);
        except
          ErrorPost(aErrorXML,97,'SCript '+ExceptionClassName + ' - '+ EXceptionMessage,
            'eu.abra.tour.APIWebServices.XMLPrint.WebPrint');
        end;
      except
        aID := aID;
      end;
  except
    ErrorPost(aErrorXML,99,ExceptionClassName + ' - '+ EXceptionMessage,
      'eu.abra.tour.APIWebServices.XMLPrint.WebPrint')
  end;

     // nacteni idceke pokud je podminka filters
  if mList.Count = 0 then
  try

    if mModuleBO.GetFieldValueAsString('X_FieldCLSID') <> '' then
    begin
      mOLE := mContext.GetAbraOLEApplication();
      mQuery := mOLE.CreateCustomCommand(mModuleBO.GetFieldValueAsString('X_FieldCLSID'));
      // pridano 20131219 na odstraneni podminky hidden a vyhlaseni exception pokud podminka neexistuje
      if mModuleBO.GetFieldValueAsBoolean('X_FieldForList') then
      begin
        mCond := mQuery.FindConstraint('Hidden');
        if not VarIsNull(mCond) then
        try
          mCond.UsedKind := 1;
          mCond.Value := QuotedStr('N');
        except
          mCond := null;
        end;
      end;
      mSQLFilter := mModuleBO.GetFieldValueAsString('X_FieldSQLCondition');

      if aRequestXML.GetElementsCountInArray('filters') > 0 then
        if aRequestXML.GetElementsCountInArray('filters.filter-and') > 0 then
        for i := 0 to aRequestXML.GetElementsCountInArray('filters.filter-and') - 1 do
          if aRequestXML.GetElementsCountInArray('filters.filter-and.filter') > 0 then
          for j := 0 to aRequestXML.GetElementsCountInArray('filters.filter-and.filter') - 1 do
            begin
              mPartXMLPath := 'filters.filter-and.filter['+inttostr(j)+']';
              if aRequestXML.GetElementAsString(mPartXMLPath + '.value') <> '' then
              begin
                mCond := mQuery.FindConstraint(mXML.GetElementAsString(mPartXMLPath + '.name'));
                if not VarIsNull(mCond) then
                try
                  if aRequestXML.GetElementAsString(mPartXMLPath + '.name') = 'ConfirmationState' then
                  begin
                    mCond.UsedKind := 5;
                    mCond.Value := (aRequestXML.GetElementAsString(mPartXMLPath + '.value'));
                  end
                  else
                  begin
                    mCond.UsedKind := 1;
                    mCond.Value := QuotedStr(aRequestXML.GetElementAsString(mPartXMLPath + '.value'));
                  end;
                except
                  mCond := null;
                end;
              end;
            end;
      if (mSQLFilter <> '') then
      begin
        mCond := mQuery.ConstraintByID('UserDynSQLCondition');
        mCond.USedKind := 1;
        mCond.ValueBag := 'DYNUSERSQL = ('+mSQLFilter+')'  ;
      end;
      if aRequestXML.getElementsCountInArray('search')  <> 0 then
      begin
        if uppercase(aRequestXML.GetElementAsString('search')) <> 'NULL'  then
        begin
          if (aRequestXML.GetElementAsString('search') <> '')  then
          begin
            mCond := mQuery.ConstraintByID('Search');
            if not VarIsNull(mCond) then
            try
              mCond.UsedKind := 1;
              mSQLFilter := aRequestXML.GetElementAsString('search');
              if NxLeft(mSQLFilter,1)  <> '*' then mSQLFilter := '*'+ mSQLFilter;
              if NxRight(mSQLFilter,1) <> '*' then mSQLFilter := mSQLFilter + '*';
              mCond.Value := QuotedStr( mSQLFilter);
           except
                mCond := null;
              end;
            end;
          end
        end;

        mDataSet := mQuery.RowSetByName('MAIN');
        mDataSet.Used := true;
        mDataSet.USedFields := 'ID';

        if mModuleBO.GEtFieldValueAsString('X_FieldSQLJoin') <> '' then
        begin
          mCond := mQuery.FindOrder(mModuleBO.GEtFieldValueAsString('X_FieldSQLJoin'));
          try
            mCond.UsedKind := NxIif( mModuleBO.GetFieldValueAsBoolean('X_FieldForAddOnly'),1,2);
          Except
            mCond := null;
          end;
        end;

        mQuery.Execute;
        while (not mDataset.Eof)   do
        begin
          mList.Add(VarToStr(mDataSet.Data.ValueByName('ID')));
          mDataSet.Next;
        end;
      end;
    Except
      ErrorPost(aErrorXML,99,ExceptionClassName + ' - '+ EXceptionMessage,
        'eu.abra.tour.APIWebServices.XMLPrint.WebPrint')
    end;

    if mList.Count > 0 then
    begin
      mReportID := '';
      if mModuleBO.GetFieldVAlueAsString('X_FieldValue') <> '' then
        mReportID :=  RunScriptForGetPrintID(mModuleBO, aErrorXML, aRequestXML, aObject,
             mModuleBO.GetFieldVAlueAsString('X_FieldValue'),mPartXMLPath);

      if NxIsEmptyOID(mReportID) then
        mReportID := mModuleBO.GetFieldVAlueAsString('X_FieldReference');

      if NxIsEmptyOID(mReportID) then mReportId := ''
      else
        mDynSQLCLSID := GetFirstSQLResult(format(cSQLReportDynID,[mReportID]),aOS,'');

      mFileName :=  mModuleBO.OID+'_'+aObject+'_'+mListModuleID+'_'+mReportID+'_'+FormatDateTime('YYMMDDHHmm', now()) +'.pdf';
      CFxReportManager.PrintByIds(mContext, mList, mDynSQLCLSID, mReportID,rtoFile,pekPDF,mTempFolder,mFileName);
      mPartXMLPath := aXMLPath + '.TFile';
      aXML.AddElement(mPArtXMLPath);
     // mPartXMLPath := mPartXMLPath + '['+ inttostr(j) + ']';
      aXML.SetElementAsString(mPartXMLPath+'.fileName',mFileName);
      aXML.SetElementAsString(mPartXMLPath+'.mimeType','application/pdf');
      aXML.SetElementAsString(mPartXMLPath+'.base64data',Get_PDF(mTempFolder+mFileName));
      DeleteFile(mTempFolder+mFileName);
    end;

  finally
    if (mDataFields <> nil) then mDataFields.Free;

    if (mList <> nil) then MList.Free;
  end;
  finally
    if (mModuleBO <> nil) then mModuleBO.Free;
    mContext.Free;
  end;


end;




procedure PrintID(
   aOS :TNxCustomObjectSpace;
   aXML,aErrorXML, aRequestXML :TNxScriptingXMLWrapper;
   aXMLPath, aObject, aID : string;);
var mDataFields : TMemoryDataset;
  //  mBO: TNxCustomBusinessObject;
    mPartXMLPath, mCyclePath : string;
    mContext : TNxContext;
    mModuleBO : tNxCustomBusinessObject;
    mList :tStringList;
    mListModuleID, mReportID, mDynSQLCLSID, mFileName : string;
    mTempFolder : string;
    i,j : integer;
begin
  mTempFolder := NxGetTempDir();
  mContext := NxCreateContext(aOS);
  try

  try
    try
      begin
        mListModuleID := GetFirstSQLResult(format(cSQLModuleListID,[Class_WebServiceModuleBusinessObject,aObject]), aOS,'');

        mPartXMLPath:= aXMLPath + '.' +  aObject;

        if aRequestXML.getElementsCountInArray(mPartXMLPath) > 1 then mCyclePath := '[0]'
        else  mCyclePath := '';

        if mCyclePath <> '' then aID := ''
        else
          if aID = '' then
            aID := aRequestXML.getElementAsString(mPartXMLPath + '.' + 'ID');


        for j := 0 to aRequestXML.getElementsCountInArray(mPartXMLPath) - 1 do
        try
          if  mCyclePath <> '' then mCyclePath := '['+ IntToStr(j)+']';
          if mCyclePath <> '' then aID := aRequestXML.getElementAsString(mPartXMLPath + mCyclePath + '.' + 'ID');

          if aID <> '' then
          try
            if (not NxIsEmptyOID(mListModuleID)) then
            try
              mModuleBO := aOS.CreateObject(Class_WebServiceModuleBusinessObject);

              mModuleBO.Load(mListModuleID, nil);
              if mModuleBO.GetFieldVAlueAsString('X_FieldValue') <> '' then
                mReportID :=  RunScriptForGetPrintID(mModuleBO, aErrorXML, aRequestXML, aObject,
                   mModuleBO.GetFieldVAlueAsString('X_FieldValue'),mPartXMLPath);

              if NxIsEmptyOID(mReportID) then
                mReportID := mModuleBO.GetFieldVAlueAsString('X_FieldReference');

              if NxIsEmptyOID(mReportID) then mReportId := ''
              else
                mDynSQLCLSID := GetFirstSQLResult(format(cSQLReportDynID,[mReportID]),aOS,'');
            finally
              mModuleBo.FRee;
            end;



            mList := TstringList.Create();
            mList.Add(aiD);
            mFileName :=  'Report_'+aID+'.pdf';
//            NxPrintByIDs(mTokenContext, mList, mDynSQLCLSID, mReportID,rtoFile,pekPDF,mTempFolder,mFileName);
            CFxReportManager.PrintByIDs(mContext, mList, mDynSQLCLSID, mReportID,rtoFile,pekPDF,mTempFolder,mFileName);
            mPartXMLPath := aXMLPath + '.TFile';
            aXML.AddElement(mPArtXMLPath);
            mPartXMLPath := mPartXMLPath + '['+ inttostr(j) + ']';
            aXML.SetElementAsString(mPartXMLPath+'.fileName',mFileName);
            aXML.SetElementAsString(mPartXMLPath+'.mimeType','application/pdf');
            aXML.SetElementAsString(mPartXMLPath+'.base64data',Get_PDF(mTempFolder+mFileName));
            DeleteFile(mTempFolder+mFileName);

          finally
            mList.Free;
          end;
        except
          ErrorPost(aErrorXML,97,'SCript '+ExceptionClassName + ' - '+ EXceptionMessage,
            'eu.abra.tour.APIWebServices.XMLPrint.PrintID');
        end;
      end;
    except
      ErrorPost(aErrorXML,99,ExceptionClassName + ' - '+ EXceptionMessage,
        'eu.abra.tour.APIWebServices.XMLPrint.PrintID')
    end;
  finally
    if (mDataFields <> nil) then mDataFields.Free;
  //  if (mBO <> nil) then mBO.Free;
  end;
  finally
    mContext.Free;
  end;


end;
function Get_PDF(AFileNAme: String):String;
var
  mFS: TFileStream;
  mSS: TMemoryStream;

begin
  mFS := TFileStream.Create(AFileName, fmOpenRead);
  try
    mFS.Seek(0, soFromBeginning);
    mSS := TMemoryStream.Create();
    try
      mSS.CopyFrom(mFS, mFS.Size);
      Result := EncodeBase64( mss.GetBytes);
    finally
      mSS.Free;
    end;
  finally
    mFS.Free;
  end;
end;


{
  Spustí definovaný script, který se má zavolat po ulozeni objektu
  script musí chyby posilat pres abort s popisem chyby
}
function RunScriptForGetPrintID(
  aBO : TNxCustomBusinessObject;
  aErrorXML : TNxScriptingXMLWrapper;
  aXML : TNxScriptingXMLWrapper;aObject, aSCript, aXMLPath  : string; ) : string;
var mScript, mResult : string;
begin
  mResult := '0000000000';
  try
    try
      mScript := Format('NxScript(''%s'', %d, ''%s'',''%s'' )',
        [aScript,  ObjToInt(aXML),aObject, aXMLPath]);
      OutputDebugString(mScript);
      mResult :=   NxEvalObjectExprAsString(aBO, mScript);
    except
      ErrorPost(aErrorXML,97,'SCript RunSCriptForGetPrintID '+ExceptionClassName + ' - '+ EXceptionMessage,
        'eu.abra.tour.APIWebServices.XMLPrint.RunScriptForGetPrintID');
    end;
  finally
    result := mResult ;
  end;
end;


begin
end.
