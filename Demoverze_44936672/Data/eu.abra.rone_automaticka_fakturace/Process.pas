uses 'eu.abra.rone_automaticka_fakturace.Wizard',
     'eu.abra.rone_automaticka_fakturace.Constants',
     'eu.abra.rone_automaticka_fakturace.uScFuncOS',
     'eu.abra.rone_automaticka_fakturace.EMails',
     'eu.abra.rone_automaticka_fakturace.Commons',
     'eu.abra.rone_automaticka_fakturace.uLicence';

const
  cTaskPrint = 1;
  cTaskEmail = 2;
  cTaskPrintAll = 4;
  cTaskSaveToEFolder = 8;
  cTaskError = 16;
  cTaskIINotRow = 32;

procedure ProcessIDI(Sender: TAction);
begin
  Process(Sender, cProcessIDI);
end;

procedure ProcessII(Sender: TAction);
begin
  Process(Sender, cProcessII);
end;

{}
procedure Process(Sender: TAction; aType: Byte);
var
  mSite: TDynSiteForm;
  mDBGrid: TDBGrid;
  mWizard: TForm;
  mPrg: TProgressBar;
  mSiteF: TForm;
  mDocID, mAllRepID, mRepID, mExpID: string;
  mABillingShowPrintPreview, mABillingShowDialogPrevPrint: Boolean;
  mPrintAll, mPrint, mEmail, mPrintAllOnlyForPrint: Boolean;
  mBS: string;
  mErrors, mIDs1, mIDs, mProcessIDs: TStringList;
  mPrintCount, mEmailCount: Integer;
  i, j: Integer;
  mBO, mBODocument: TNxCustomBusinessObject;
  mTasks: Integer;
  mYesOrToAll: Integer;
  fProcessThis, mOK: Boolean;
  mError: string;
  mErrorB: Boolean;
  mStoreName, mSelectCertificate: string;
  mTmp, mExpFileName: string;
  mAnyError: Boolean;
  mABillingCreatePDM,
  mABillingPrinterName: String;
  mLicD: TDate;
  mLicErr: String;
  s: string;
begin
  if not TestLicence(cIsVisual, s) then exit;
  //Projistotu mazeme vse
  mDocID:= '';
  mAllRepID:= '';
  mRepID:= '';
  mExpID:= '';
  mABillingShowPrintPreview:= False;
  mABillingShowDialogPrevPrint:= False;
  mPrintAll:= False;
  mPrint:= False;
  mEmail:= False;
  mPrintAllOnlyForPrint:= False;
  mBS:= '';
  mPrintCount:= 0;
  mEmailCount:= 0;
  i:= 0;
  j:= 0;
  mTasks:= 0;
  mYesOrToAll:= 0;
  fProcessThis:= False;
  mOK:= False;
  mError:= '';
  mErrorB:= False;
  mStoreName:= '';
  mSelectCertificate:= '';
  mTmp:= NxGetTempDir + '\';
  mExpFileName:= '';
  mAnyError:= False;

  mSite:= TDynSiteForm(Sender.Site);
  try
    case aType of
      cProcessII:
        begin
          mRepID:= GetValueFromStorageOS(cABillingReport_ID, mSite.BaseObjectSpace, '');
          mExpID:= GetValueFromStorageOS(cABillingExport_ID, mSite.BaseObjectSpace, '');
          mAllRepID:= GetValueFromStorageOS(cABillingReportAll_ID, mSite.BaseObjectSpace, '');
        end;
      cProcessIDI:
        begin
          mRepID:= GetValueFromStorageOS(cABillingIDIReport_ID, mSite.BaseObjectSpace, '');
          mExpID:= GetValueFromStorageOS(cABillingIDIExport_ID, mSite.BaseObjectSpace, '');
          mAllRepID:= GetValueFromStorageOS(cABillingIDIReportAll_ID, mSite.BaseObjectSpace, '');
        end;
      else RaiseException(cBadType);
    end;
    mABillingShowPrintPreview:= GetValueFromStorageOS(cABillingShowPrintPreview, mSite.BaseObjectSpace, '') = 'A';
    mABillingShowDialogPrevPrint:= GetValueFromStorageOS(cABillingShowDialogPrevPrint, mSite.BaseObjectSpace, '') = 'A';

    mErrors:= TStringList.Create;
    try
      if (GetValueFromStorageOS(cABillingCreatePDM, mSite.BaseObjectSpace, '') = 'A') and
         TestUserPDM(mSite.BaseObjectSpace) then
      begin
        mErrors.Add(resErrorPersonPDM);
        ShowErrors(mSite, mErrors);
        Exit;
      end;
    finally
      mErrors.Free;
    end;

    mProcessIDs:= TStringList.Create;
    try
      mErrors:= TStringList.Create;
      try
        mErrors.Clear;
        //Zistime kolik je toho na zpracovani
        mIDs:= TStringList.Create;
        try
          mPrintCount:= 0;
          mEmailCount:= 0;
          mIDs.Clear;
//          mSite.FillListWithSelectedRows(mIDs);
// id ziskam pres grid kde je to serazeno jak to vidi uzivatel
          mSite := TDynSiteForm(Sender.Site);
          mDBGrid := TDBGrid(mSite.FindChildControl('grdList'));
          if Assigned(mDBGrid) and (mDBGrid is TDBGrid) then
            mDBGrid.FillSortedStringsFromSelectedRows(mIDs);
          mSite:= TDynSiteForm(Sender.Site);
          case aType of
            cProcessII:
              mBO:= mSite.BaseObjectSpace.CreateObject('O3BDOKTWEFD13ACM03KIU0CLP4'); //Faktura vydaná
            cProcessIDI:
              mBO:= mSite.BaseObjectSpace.CreateObject('WEN033MLM3DL35J301C0CX3F40'); //Zálohový list vydaný
            else RaiseException(cBadType);
          end;
          try
            mBO.ExplicitTransaction:= True;
            for i:= 0 to mIDs.Count - 1 do
            begin
              mBO.Load(mIDs[i], nil);
              j:= mBO.getFieldValueAsInteger('Firm_ID.InvoicingDelivery'); // 0 - Postou, 2 - emailem
              case j of
                0: Inc(mPrintCount);
                2: Inc(mEmailCount);
              end;
            end;
          finally
            mBO.Free;
          end;

          mWizard:= CreateWizard(mSite, mPrintCount, mEmailCount, aType);
          try
            case aType of
              cProcessII:
              begin
                TCheckBox(mWizard.FindChildControl('chkPrintAll')).Checked:=
                  GetValueFromStorageOS(cABillingPrintAll, mSite.BaseObjectSpace, NxGetActualUserID(mSite.BaseObjectSpace)) = 'A';
                TCheckBox(mWizard.FindChildControl(('chkPrint'))).Checked:=
                  GetValueFromStorageOS(cABillingPrint, mSite.BaseObjectSpace, NxGetActualUserID(mSite.BaseObjectSpace)) = 'A';
                TCheckBox(mWizard.FindChildControl(('chkEmail'))).Checked:=
                  GetValueFromStorageOS(cABillingEmail, mSite.BaseObjectSpace, NxGetActualUserID(mSite.BaseObjectSpace)) = 'A';
              end;
              cProcessIDI:
              begin
                TCheckBox(mWizard.FindChildControl('chkPrintAll')).Checked:=
                  GetValueFromStorageOS(cABillingIDIPrintAll, mSite.BaseObjectSpace, NxGetActualUserID(mSite.BaseObjectSpace)) = 'A';
                TCheckBox(mWizard.FindChildControl('chkPrint')).Checked:=
                  GetValueFromStorageOS(cABillingIDIPrint, mSite.BaseObjectSpace, NxGetActualUserID(mSite.BaseObjectSpace)) = 'A';
                TCheckBox(mWizard.FindChildControl('chkEmail')).Checked:=
                  GetValueFromStorageOS(cABillingIDIEmail, mSite.BaseObjectSpace, NxGetActualUserID(mSite.BaseObjectSpace)) = 'A';
              end;
              else RaiseException(cBadType);
            end;
            mWizard.Left:= mSite.Left + ((mSite.Width - mWizard.Width) div 2);
            mWizard.Top:= mSite.Top + ((mSite.Height- mWizard.Height) div 2);

            // ak zruším wizard končíme
            SetWizardMode(mWizard, cWizardModeSelect);
            if mWizard.ShowModal(mSite) <> mrOk then Exit;

            mSelectCertificate:= TLabel(mWizard.FindChildControl('lblSelectCertificate')).Caption;
            mStoreName:= TLabel(mWizard.FindChildControl('lblStoreName')).Caption;

            TForm(mWizard).FormStyle:= fsStayOnTop;
            mSiteF:= mSite;
            mWizard.Left:= mSiteF.Left + mSiteF.Width - mWizard.Width- 15;
            mWizard.Top:= mSiteF.Top + 30;

            mPrintAll:= TCheckBox(mWizard.FindChildControl('chkPrintAll')).Checked;
            mPrint:= TCheckBox(mWizard.FindChildControl('chkPrint')).Checked;
            mEmail:= TCheckBox(mWizard.FindChildControl('chkEmail')).Checked;
            mPrintAllOnlyForPrint:= (GetValueFromStorageOS(cABillingPrintAllOnlyForPrint, mSite.BaseObjectSpace, '') = 'A');

            case aType of
              cProcessII:
              begin
                if mPrintAll then mBS:= 'A' else mBS:= 'N';
                SetValueToStorageOS(cABillingPrintAll, mBS, mSite.BaseObjectSpace, NxGetActualUserID(mSite.BaseObjectSpace));
                if mPrint then mBS:= 'A' else mBS:= 'N';
                SetValueToStorageOS(cABillingPrint, mBS, mSite.BaseObjectSpace, NxGetActualUserID(mSite.BaseObjectSpace));
                if mEmail then mBS:= 'A' else mBS:= 'N';
                SetValueToStorageOS(cABillingEmail, mBS, mSite.BaseObjectSpace, NxGetActualUserID(mSite.BaseObjectSpace));
              end;
              cProcessIDI:
              begin
                if mPrintAll then mBS:= 'A' else mBS:= 'N';
                SetValueToStorageOS(cABillingIDIPrintAll, mBS, mSite.BaseObjectSpace, NxGetActualUserID(mSite.BaseObjectSpace));
                if mPrint then mBS:= 'A' else mBS:= 'N';
                SetValueToStorageOS(cABillingIDIPrint, mBS, mSite.BaseObjectSpace, NxGetActualUserID(mSite.BaseObjectSpace));
                if mEmail then mBS:= 'A' else mBS:= 'N';
                SetValueToStorageOS(cABillingIDIEmail, mBS, mSite.BaseObjectSpace, NxGetActualUserID(mSite.BaseObjectSpace));
              end;
              else RaiseException(cBadType);
            end;
            mPrg:= TProgressBar(mWizard.FindChildControl('pb1'));
            SetWizardMode(mWizard, cWizardModeProgress);
            mWizard.Show;
            try
              ChangeImage(mWizard, 'imgProcess01', 'process'); // Priprava dokladu
//              mSite.FillListWithSelectedRows(mIDs);
              mPrg.Position:= 0;
              mPrg.Max:= mIDs.Count;
              case aType of
                cProcessII:
                  mBO:= mSite.BaseObjectSpace.CreateObject('O3BDOKTWEFD13ACM03KIU0CLP4'); //Faktura vydaná
                cProcessIDI:
                  mBO:= mSite.BaseObjectSpace.CreateObject('WEN033MLM3DL35J301C0CX3F40'); //Zálohový list vydaný
                else RaiseException(cBadType);
              end;
              try
                mBO.ExplicitTransaction:= True;
                for i:= 0 to mIDs.Count - 1 do
                begin
                  mPrg.Position:= i + 1;
                  Application.ProcessMessages;
                  mBO.Load(mIDs[i], nil);
                  fProcessThis:= GetStavZpracovani(mBO) = 0;
                  if not fProcessThis then
                  begin  // jiz byla zpracovana ale kontrolujeme message
                    if mYesOrToAll = 0 then
                    begin
                      case MessageDlg(resProcessAgain, mtConfirmation, [mbYes,mbNo,mbNoToAll,mbYesToAll], 0) of
                        mrYes: fProcessThis:= True;
                        mrNo: fProcessThis:= False;
                        mrYesToAll: mYesOrToAll:= 1;
                        mrNoToAll: mYesOrToAll:= 2;
                      else
                        fProcessThis:= False;
                      end;
                    end;
                    if mYesOrToAll = 1 then
                      fProcessThis:= True;
                    if mYesOrToAll = 2 then
                      fProcessThis:= False;
                  end;
                  if (fProcessThis) then
                  begin // ma se zpracovat
                    mTasks:= 0;
                    j:= mBO.getFieldValueAsInteger('Firm_ID.InvoicingDelivery'); // 0 - Postou, 2 - emailem
                    if (j = 0) and mPrint then mTasks:= mTasks + cTaskPrint;
                    if (j = 2) and mEmail then mTasks:= mTasks + cTaskEmail;
                    if ((mTasks and cTaskPrint) = cTaskPrint) or
                       ((mTasks and cTaskEmail) = cTaskEmail) then
                    begin
                      if mPrintAll then
                      begin
                        if mPrintAllOnlyForPrint then
                        begin
                          if (j = 0) then mTasks:= mTasks + cTaskPrintAll
                        end else
                          mTasks:= mTasks + cTaskPrintAll;
                      end;
                      if not SetIIToState_1(mSite.BaseObjectSpace, mIDs[i], aType, 1, mError) then
                         mTasks:= cTaskError;
                    end;
                    if mError <> '' then
                      mErrors.Add(mError);
                    if TNxHeaderBusinessObject(mBO).Rows.Count = 0 then
                      mTasks:= cTaskIINotRow;
                    mIDs.Objects[i]:= IntToObj(mTasks);
                  end;
                end;
              finally
                mBO.Free;
              end;
            finally
            end;
            
            mPrg.Position:= 0;
            Application.ProcessMessages;
            ChangeImage(mWizard, 'imgProcess01', 'ok');
            // v IDs jsou IDčka a je tam ještě informace o tom co se má s fakturou spravit....

            // ak je zaskrtnuto tisk vsech tak se vytisknou
            if mPrintAll then
            begin
              mProcessIDs.Clear;
              for i:= 0 to mIDs.Count - 1 do
              begin
                j:= ObjToInt(mIDs.Objects[i]);
                if (j and cTaskPrintAll) = cTaskPrintAll then
                  mProcessIDs.Add(mIDs[i]);
              end;
              if mProcessIDs.Count > 0 then
              begin // Je co tisknout posleme do tiskarne
                ChangeImage(mWizard, 'imgProcessPritnAll', 'process');
                mProcessIDs.Text:= StringReplace(mProcessIDs.Text, '''', '', [rfReplaceAll, rfIgnoreCase]);
                mOk:= ProcessReport(mAllRepID, mProcessIDs, mSite.BaseObjectSpace, mSite.SiteContext,
                  GetValueFromStorageOS(cABillingPrinterAllName, mSite.BaseObjectSpace, NxGetComputerName), mABillingShowPrintPreview, aType, True);
                if not(mOk) then
                begin
                  ChangeImage(mWizard, 'imgProcessPritnAll', 'error');
                  mErrors.Add(resErrorPritnAll)
                end else
                ChangeImage(mWizard, 'imgProcessPritnAll', 'ok');
              end else // ak nic netiskneme tak to jenom oznacime ze je tisk OK
              ChangeImage(mWizard, 'imgProcessPritnAll', 'ok');
            end;

            //Ak je zaskrtnuto print jdeme tisknout
            if mPrint then
            begin
              mProcessIDs.Clear;
              for i:= 0 to mIDs.Count - 1 do
              begin
                j:= ObjToInt(mIDs.Objects[i]);
                if (j and cTaskPrint) = cTaskPrint then
                  mProcessIDs.Add(mIDs[i]);
              end;
              if mProcessIDs.Count > 0 then
              begin // Je co tisknout posleme do tiskarne
                case aType of
                  cProcessII:
                  begin
                    mABillingCreatePDM:= cABillingCreatePDM;
                    mABillingPrinterName:= cABillingPrinterName;
                  end;
                  cProcessIDI:
                  begin
                    mABillingCreatePDM:= cABillingIDICreatePDM;
                    mABillingPrinterName:= cABillingIDIPrinterName;
                  end;
                  else RaiseException(cBadType);
                end;
                ChangeImage(mWizard, 'imgProcess02', 'process'); // tisk
                if mABillingShowDialogPrevPrint and mPrintAll then // Zobrazime dialog
                  NxShowMessage(Application.Title, resABillingShowDialogPrevPrintText, mdInformation, False, mSite);

                mProcessIDs.Text:= StringReplace(mProcessIDs.Text, '''', '', [rfReplaceAll, rfIgnoreCase]);
                mOk:= ProcessReport(mRepID, mProcessIDs, mSite.BaseObjectSpace, mSite.SiteContext,
                  GetValueFromStorageOS(mABillingPrinterName, mSite.BaseObjectSpace, NxGetComputerName), mABillingShowPrintPreview, aType, False);
                if mOK then
                  ChangeImage(mWizard, 'imgProcess02', 'ok') else // Tisk konec
                  ChangeImage(mWizard, 'imgProcess02', 'error'); // Tisk konec
                if not(mOK) then
                  mErrors.Add(resErrorPrint);
                if (mOK) and
                   (GetValueFromStorageOS(mABillingCreatePDM, mSite.BaseObjectSpace, '') <> 'A') then
                   SetIIToState(mSite.BaseObjectSpace, mProcessIDs, aType, 2, mErrors);
                if (mOk) and
                   (GetValueFromStorageOS(mABillingCreatePDM, mSite.BaseObjectSpace, '') = 'A') then
                begin // Budou se vytvářet i záznami do odeslané pošty
                  mPrg.Position:= 0;
                  mPrg.Max:= mProcessIDs.Count;
                  ChangeImage(mWizard, 'imgProcess02', 'ok');
                  ChangeImage(mWizard, 'imgProcess03', 'process');
                  mErrorB:= False;
                  for i:= 0 to mProcessIDs.count - 1 do
                  begin
                    mPrg.Position:= i + 1;
                    Application.ProcessMessages;
                    mOK:= CreatePDM(mSite.BaseObjectSpace, mProcessIDs[i], aType, mError);
                    if not mOK then
                      mErrorB:= True;
                    if not mOK then
                      mErrors.Add(Format(resErroCreatePDM, [GetIIDisplayName(mSite.BaseObjectSpace, mProcessIDs[i], aType), mError]));
                    if mOK then
                      mOK:= SetIIToState_1(mSite.BaseObjectSpace, mProcessIDs[i], aType, 2, mError);
                    if not mOK then
                      mErrors.Add(mError);
                  end;
                  mPrg.Position:= 0;
                  if mErrorB then
                    ChangeImage(mWizard, 'imgProcess03', 'error') else
                    ChangeImage(mWizard, 'imgProcess03', 'ok'); // tisk
                end;
              end;
            end;

            //ak je zaskrtnuto email delame isdoc
            if (mEmail) then
            begin
              mProcessIDs.Clear;
              for i:= 0 to mIDs.Count - 1 do
              begin
                j:= ObjToInt(mIDs.Objects[i]);
                if (j and cTaskEmail) = cTaskEmail then
                  mProcessIDs.Add(mIDs[i]);
              end;
              if mProcessIDs.Count > 0 then
              begin
                ChangeImage(mWizard, 'imgProcess04', 'process');
                mPrg.Position:= 0;
                mPrg.Max:= mProcessIDs.Count;
                mAnyError:= false;
                for i:= 0 to mProcessIDs.Count - 1 do
                begin
                  mPrg.Position:= i + 1;
                  Application.ProcessMessages;
                  mExpFileName:= StringReplace(GetIIDisplayName(mSite.BaseObjectSpace, mProcessIDs[i], aType), '/', '_', [rfReplaceAll,rfIgnoreCase]);
                  mExpFileName:= mTmp + (mExpFileName) + '.isdoc';
                  mOk:= ProcessExport(mExpID, mProcessIDs[i], aType, mSite.BaseObjectSpace, mSite.SiteContext, mExpFileName);
                  if not mOK then
                  begin
                    mErrors.Add(Format(resErroCreateExport, [GetIIDisplayName(mSite.BaseObjectSpace, mProcessIDs[i], aType)]));
                    mAnyError:= True;
                  end else
                  begin // OK vytvorime Dokument, pripojime k fakture a podepisem
                    mError:= '';
                    mDocID:= CreateAndConnectDocumentToII(mSite.BaseObjectSpace, mProcessIDs[i], aType, mExpFileName, mStoreName, mSelectCertificate, mError);
                    if NxIsEmptyOID(mDocID) then
                    begin
                      mErrors.Add(mError);
                      mAnyError:= True;
                    end else
                      mProcessIDs[i]:= mProcessIDs[i] + ':' + mDocID;
                  end;
                end;
                if mAnyError then
                  ChangeImage(mWizard, 'imgProcess04', 'error') else
                  ChangeImage(mWizard, 'imgProcess04', 'ok');
                // jdeme vytvaret emaili
                ChangeImage(mWizard, 'imgProcess05', 'process');
                mOK:= SendEmails(mSite.BaseObjectSpace, mProcessIDs, aType, mPrg, mErrors);
                if mOk then
                  ChangeImage(mWizard, 'imgProcess05', 'ok') else
                  ChangeImage(mWizard, 'imgProcess05', 'error');
              end;
            end;

            mPrg.Hide;
            //te jeste vypiseme ty ktere se nedaly spracovat....
            case aType of
              cProcessII:
                mBO:= mSite.BaseObjectSpace.CreateObject('O3BDOKTWEFD13ACM03KIU0CLP4'); //Faktura vydaná
              cProcessIDI:
                mBO:= mSite.BaseObjectSpace.CreateObject('WEN033MLM3DL35J301C0CX3F40'); //Zálohový list vydaný
              else RaiseException(cBadType);
            end;
            try
              mBO.ExplicitTransaction:= True;
              for i:= 0 to mIDs.Count - 1 do
              begin
                j:= ObjToInt(mIDs.Objects[i]);
                if (j and cTaskIINotRow) = cTaskIINotRow then
                begin
                  mBO.Load(mIDs[i], nil);
                  mErrors.Add(Format(resNotProcessNotRow, [mBO.DisplayName]));
                end;
                if (j and cTaskError) = cTaskError then
                begin
                  mBO.Load(mIDs[i], nil);
                  mErrors.Add(Format(resCannotChangeStatus, [mBO.DisplayName]));
                end;
              end;
            finally
              mBO.Free;
            end;
            ShowErrors(mSite, mErrors);
          finally
            mWizard.Free;
          end;
        finally
          mIDs.Free;
        end;
      finally
        mErrors.Free;
      end;
    finally
      mProcessIDs.Free;
    end;
    mSite.ActiveDataSet.Refresh;
  finally
  end;
end;

begin
end.