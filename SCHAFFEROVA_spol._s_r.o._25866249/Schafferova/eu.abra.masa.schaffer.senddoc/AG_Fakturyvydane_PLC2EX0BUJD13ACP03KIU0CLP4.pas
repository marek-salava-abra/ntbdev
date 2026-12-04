const
 cB2BExport_ID='K000000001';
 cForm_ID='4YG0000101';
 cDocumentDriver='1000000101';  //vytvořená samostatná kategorie ISDOC vydaný, nastavení v něm, hlavně vypnout podpis


procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.ShortCut := TextToShortCut('Ctrl+w');
  mAction.Caption := '## Odeslat e-mail ISDOC##';
  mAction.Hint := 'Vytvoří nový email s přílohami PDF s ISDOC';
  mAction.Category := 'tabList';
  mAction.OnExecute := @SendInvoiceByOUtlook;

end;


procedure SendInvoiceByOUtlook(Sender: TComponent);
var
  mOutlook, mItem, mOLE, mDocDriver: Variant;
  mBO, mDocumentBO:TNxCustomBusinessObject;
  mPrintList, mFileList:TStringList;
  mSite:TSiteForm;
  mOS:TNxCustomObjectSpace;
  mFileName, mDoc_ID, mTempDir, mTO:String;
  mP:TNxParameters;
  mContext:TNxContext;
begin
  mSite:=TComponent(Sender).DynSite;
  mBO:=TDynSiteForm(mSite).CurrentObject;
  if Assigned(mBO) then begin
    mOS:=TDynSiteForm(mSite).BaseObjectSpace;
    mOutlook := CreateOleObject('Outlook.Application');
    if VarIsNull(mOutlook) then NxShowSimpleMessage('Chyba při získání instance Outlooku', Sender.Site)
    else begin
      mPrintList:=TStringList.Create;
      mFileList:=TStringList.Create;
      mPrintList.add(mbo.OID);
      mContext:=NxCreateContext_1(mBO);
      mTO:=GetDefaultEmail(NxCreateContext_1(mbo),msite,mBO.GetFieldValueAsString('Firm_ID'),mBO.GetFieldValueAsString('FirmOffice_ID'),mBO.GetFieldValueAsString('Person_ID'));
      mFileName:=NxSearchReplace(mBO.DisplayName,'/','-',[srAll]);
      CFxReportManager.PrintByIDs(NxCreateContext(mOS),mPrintList,GetDynSource(mOS,cForm_ID),cForm_ID,rtoFile,pekPDF,NxGetTempDir,mFileName+'.pdf');
      CFxReportManager.B2BExportByIDs(NxCreateContext(mOS),mPrintList,GetDynSourceE(mOS,cB2BExport_ID),cB2BExport_ID,2,'',NxGetTempDir+mFileName+'.isdoc');
      //NxShowSimpleMessage(NxGetTempDir,nil);
      //vytvoříme PDF s ISDOC, nejde napřímo musíme udělat dokument ISDOC vydaný
      mOLE:=GetAbraOLEApplication;
      mDocDriver:= mOLE.CreateDocumentDriver;
      mDocDriver.NewDocument(cDocumentDriver);
      mDocDriver.AddContentFromFile(NxGetTempDir+mFileName+'.isdoc');
      mDocDriver.Document.ValueByName('Firm_ID'):=mBO.GetFieldValueAsString('Firm_ID');
      mDocDriver.SaveDocument;
      mDoc_ID:=mDocDriver.Document.OID;
      mP := TNxParameters.Create;
      //mP.NewFromDataType(dtBoolean, 'SentKindByCompany').AsBoolean := False;
      //mP.NewFromDataType(dtBoolean, 'SigningRequired').asBoolean := False;
      //mP.NewFromDataType(dtInteger, 'SentKind').AsInteger := 5;
      mP.NewFromDataType(dtList, 'PreviewReports').AsList.NewFromDataType(dtString, '1').AsString:= cForm_ID;
      mTempDir:= NxGetTempDir + mDOC_ID+'\';
      if not(DirectoryExists(mTempDir)) then CreateDir(mTempDir);
      mP.NewFromDataType(dtString, 'OutDir').AsString:= mTempDir;
      try
       mDocumentBO:=mOS.CreateObject(class_document);
       mDocumentBO.ObjectSpace.StartTransaction(taReadCommited);
       mDocumentBO.Load(mDoc_ID,nil);
       mDocumentBO.ExplicitTransaction := true;
       mDocumentBO.SetFieldValueAsInteger('ProcessingType', procAutomatic);
       TNxDocument(mDocumentBO).ProcessDocument(mP);
       if mDocumentBO.NeedSave then
                mDocumentBO.Save;
       mDocumentBO.ObjectSpace.Commit;
       NxGetFileList(mTempDir, mfileList, '*.pdf', False);
      except
              NxShowSimpleMessage(ExceptionMessage,nil);
              mDocumentBO.ObjectSpace.RollBack;
      end;
      if Assigned(mDocumentBO) then mDocumentBO.free;
      mDocumentBO:=mOS.CreateObject(class_document);
      mDocumentBO.Load(mDoc_ID,nil);
      mDocumentBO.Delete;

      mItem := mOutlook.CreateItem(0);
      mItem.To := mTO;
      //mItem.CC := '';
      mItem.Subject := mContext.GetCompanyCache.CompanyName+' '+mbo.DisplayName;
      //mItem.Body := 'tu si klidně dejte body';
      //mItem.Attachments.Add(NxGetTempDir+mFileName+'.pdf');
      //mItem.Attachments.Add(NxGetTempDir+mFileName+'.isdoc');
      if mFileList.count>0 then mItem.Attachments.Add(mTempDir+mFileList.strings[0]);
      mItem.Display; //nebo  .Send pro odeslání
      //mItem.Send;
      if mFileList.count>0 then DeleteFile(mTempDir+mFileList.strings[0]);

      mFileList.Free;
      mPrintList.Free;
    end;
    mOutlook := Null;
  end;
end;


function GetDynSource (AOS : TNxCustomObjectSpace; AValue : string) : String;

const
  cSQL = 'SELECT DataSource FROM Reports WHERE ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [ AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function GetDynSourceE (AOS : TNxCustomObjectSpace; AValue : string) : String;

const
  cSQL = 'SELECT DataSource FROM B2BEXPORTS WHERE ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [ AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

begin
end.