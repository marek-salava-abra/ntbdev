uses 'eu.abra.rone_automaticka_fakturace.uScFuncOS',
     'eu.abra.rone_automaticka_fakturace.Constants',
     'eu.abra.rone_automaticka_fakturace.Commons',
     'eu.abra.rone_automaticka_fakturace.uLicence';

function iGetAllowedContentTypes(AObjSpace: TNxCustomObjectSpace; APostProvider: TNxOID): string;
var mBC: TNxCustomBusinessClass;
    mResult: TStringList;
    mParam: TNXParameters;
    i: Integer;
begin
  Result:= '';
  mResult:= TStringList.Create;
  try
    mParam:= TNXParameters.Create;
    try
      mBC:= AObjSpace.CreateClassObject('0TB2X3G3Y3ROTAPEXVWMTGZ34G');
      try
        mBC.LoadStringsFromObjectAction(APostProvider, 3, mParam, mResult);
        for i:= 0 to mResult.Count - 1 do
          if i < mResult.Count - 1 then
            Result:= Result + mResult[i] + ';' else
            Result:= Result + mResult[i];
      finally
        mBC.Free;
      end;
    finally
      mParam.Free;
    end;
  finally
    mResult.Free;
  end;
end;

function iGetAllowedPriceLists(AObjSpace: TNxCustomObjectSpace; APostProvider, AContentTypes: TNxOID): string;
var mBC: TNxCustomBusinessClass;
    mResult: TStringList;
    mParam: TNXParameters;
    i: Integer;
begin
  Result:= '';
  mResult:= TStringList.Create;
  try
    mParam:= TNXParameters.Create;
    try
      mParam.GetOrCreateParam(dtString, 'IssuedContentType').AsString:= AContentTypes;
      mBC:= AObjSpace.CreateClassObject('0TB2X3G3Y3ROTAPEXVWMTGZ34G');
      try
        mBC.LoadStringsFromObjectAction(APostProvider, 4, mParam, mResult);
        for i:= 0 to mResult.Count - 1 do
          if i < mResult.Count - 1 then
            Result:= Result + mResult[i] + ';' else
            Result:= Result + mResult[i];
      finally
        mBC.Free;
      end;
    finally
      mParam.Free;
    end;
  finally
    mResult.Free;
  end;
end;

procedure ced_IssuedContentType_IDEnter(Sender: TRollComboEdit);
var mPostProvider: string;
    mFrm: TForm;
begin
  mFrm:= Sender.GetParentForm();
  mPostProvider:= GetIDFromNxComboEdit(mFrm, 'PDMProvider_ID');
  if NxIsEmptyOID(mPostProvider) then
    Sender.Parameters.Values('_Allowed'):= '' else
    Sender.Parameters.Values('_Allowed'):=
      iGetAllowedContentTypes(Sender.Site.BaseObjectSpace, mPostProvider);
end;

procedure ced_PDMPriceList_IDEnter(Sender: TRollComboEdit);
var mPostProvider, mContentTypes: string;
    mFrm: TForm;
begin
  mFrm:= Sender.GetParentForm();
  mPostProvider:= GetIDFromNxComboEdit(mFrm, 'PDMProvider_ID');
  mContentTypes:= GetIDFromNxComboEdit(mFrm, 'PDMIssuedContentType_ID');
  if NxIsEmptyOID(mPostProvider) or NxIsEmptyOID(mContentTypes) then
    Sender.Parameters.Values('_Allowed'):= '' else
    Sender.Parameters.Values('_Allowed'):=
      iGetAllowedPriceLists(Sender.Site.BaseObjectSpace, mPostProvider, mContentTypes);
end;

procedure ced_IDIIssuedContentType_IDEnter(Sender: TRollComboEdit);
var mPostProvider: string;
    mFrm: TForm;
begin
  mFrm:= Sender.GetParentForm();
  mPostProvider:= GetIDFromNxComboEdit(mFrm, 'IDIPDMProvider_ID');
  if NxIsEmptyOID(mPostProvider) then
    Sender.Parameters.Values('_Allowed'):= '' else
    Sender.Parameters.Values('_Allowed'):=
      iGetAllowedContentTypes(Sender.Site.BaseObjectSpace, mPostProvider);
end;

procedure ced_IDIPDMPriceList_IDEnter(Sender: TRollComboEdit);
var mPostProvider, mContentTypes: string;
    mFrm: TForm;
begin
  mFrm:= Sender.GetParentForm();
  mPostProvider:= GetIDFromNxComboEdit(mFrm, 'IDIPDMProvider_ID');
  mContentTypes:= GetIDFromNxComboEdit(mFrm, 'IDIPDMIssuedContentType_ID');
  if NxIsEmptyOID(mPostProvider) or NxIsEmptyOID(mContentTypes) then
    Sender.Parameters.Values('_Allowed'):= '' else
    Sender.Parameters.Values('_Allowed'):=
      iGetAllowedPriceLists(Sender.Site.BaseObjectSpace, mPostProvider, mContentTypes);
end;

procedure CkeckBoxClick(AFrm: TForm);
begin
  AttachDocumentFromIIToMailClick(TCheckBox(AFrm.FindChildControl('ch_AttachDocumentFromIIToMail')));
  AttachDocumentFromIDIToMailClick(TCheckBox(AFrm.FindChildControl('ch_IDIAttachDocumentFromIIToMail')));
  CreatePDMClick(TCheckBox(AFrm.FindChildControl('ch_CreatePDM')));
  CreateIDIPDMClick(TCheckBox(AFrm.FindChildControl('ch_IDICreatePDM')));
end;

procedure AttachDocumentFromIIToMailClick(Sender: TCheckBox);
var mFrm: TForm;
begin
  if Assigned(Sender) then
  begin
    mFrm:= Sender.GetParentForm();
    NxDBComboSetEnabled(TRollComboEdit(mFrm.FindChildControl('ced_DocumentDocQueueFromIIToMailID')), Sender.Checked);
  end;
end;

procedure AttachDocumentFromIDIToMailClick(Sender: TCheckBox);
var mFrm: TForm;
begin
  if Assigned(Sender) then
  begin
    mFrm:= Sender.GetParentForm();
    NxDBComboSetEnabled(TRollComboEdit(mFrm.FindChildControl('ced_IDIDocumentDocQueueFromIIToMailID')), Sender.Checked);
  end;
end;
      
procedure CreatePDMClick(Sender: TCheckBox);
var mFrm: TForm;
begin
  if Assigned(Sender) then
  begin
    mFrm:= Sender.GetParentForm();
    NxDBComboSetEnabled(TRollComboEdit(mFrm.FindChildControl('ced_PDMDocQueue_ID')), Sender.Checked);
    NxDBComboSetEnabled(TRollComboEdit(mFrm.FindChildControl('ced_PDMProvider_ID')), Sender.Checked);
    NxDBComboSetEnabled(TRollComboEdit(mFrm.FindChildControl('ced_PDMIssuedContentType_ID')), Sender.Checked);
    NxDBComboSetEnabled(TRollComboEdit(mFrm.FindChildControl('ced_PDMPriceList_ID')), Sender.Checked);
    EditSetEnabled(TEdit(mFrm.FindChildControl('ed_Postage')), Sender.Checked);
    EditSetEnabled(TEdit(mFrm.FindChildControl('ed_Weight')), Sender.Checked);
  end;
end;

procedure CreateIDIPDMClick(Sender: TCheckBox);
var mFrm: TForm;
begin
  if Assigned(Sender) then
  begin
    mFrm:= Sender.GetParentForm();
    NxDBComboSetEnabled(TRollComboEdit(mFrm.FindChildControl('ced_IDIPDMDocQueue_ID')), Sender.Checked);
    NxDBComboSetEnabled(TRollComboEdit(mFrm.FindChildControl('ced_IDIPDMProvider_ID')), Sender.Checked);
    NxDBComboSetEnabled(TRollComboEdit(mFrm.FindChildControl('ced_IDIPDMIssuedContentType_ID')), Sender.Checked);
    NxDBComboSetEnabled(TRollComboEdit(mFrm.FindChildControl('ced_IDIPDMPriceList_ID')), Sender.Checked);
    EditSetEnabled(TEdit(mFrm.FindChildControl('ed_IDIPostage')), Sender.Checked);
    EditSetEnabled(TEdit(mFrm.FindChildControl('ed_IDIWeight')), Sender.Checked);
  end;
end;

procedure EditSetEnabled(Sender: TEdit; AEnable: Boolean;);
var mName: string;
    mLbl: TLabel;
begin
  if not Assigned(Sender) then Exit;
  mName:= Sender.Name;
  mName:= Copy(mName, 4, 100);

  Sender.Enabled:= AEnable;
  mLbl:= TLabel(Sender.Site.FindChildControl('lbl_' + mName));
  if Assigned(mLbl) then
    mLbl.Enabled:= AEnable;
end;

function CreateEdit(AName, ACaption, ADefaultValue: string;
  ALeft, ATop, AWidth: Integer; ALblWidth: Integer; AParent: TWinControl; AEditToNewLine: Boolean = False): TEdit;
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
  if not AEditToNewLine then
  begin
    Result.Top:= ATop;
    Result.Left:= ALeft + ALblWidth;
    Result.Width:= AWidth - ALblWidth;
  end else
  begin
    mLbl.Top:= ATop;
    Result.Top:= ATop + mLbl.Height + 2;
    Result.Width:= AWidth;
    Result.Left:= ALeft;
  end;
  if AName <> '' then
    Result.Name:= 'ed_' + AName;

  Result.Text:= ADefaultValue;
end;

function CreateNumEdit(AName, ACaption, ADefaultValue: string;
  ALeft, ATop, AWidth: Integer; ALblWidth: Integer; AParent: TWinControl): TEdit;
begin
  if ADefaultValue = '' then
    ADefaultValue:= '0,00';
  Result:= CreateEdit(AName, ACaption, ADefaultValue,
     ALeft, ATop, AWidth, ALblWidth, AParent);
end;

function CreateMemo(AName, ACaption, ADefaultValue: string;
  ALeft, ATop, AWidth, AHeight: Integer; ALblWidth: Integer; AParent: TWinControl; AEditToNewLine: Boolean = False): TMemo;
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
  Result.Height:= AHeight;
  
  if not AEditToNewLine then
  begin
    Result.Top:= ATop;
    Result.Left:= ALeft + ALblWidth;
    Result.Width:= AWidth - ALblWidth;
  end else
  begin
    mLbl.Top:= ATop;
    Result.Top:= ATop + mLbl.Height + 2;
    Result.Width:= AWidth;
    Result.Left:= ALeft;
  end;
  
  if AName <> '' then
    Result.Name:= 'mem_' + AName;
  Result.Lines.Text:= ADefaultValue;
end;

function CreateComboBox(AName, ACaption, ADefaultValue, AValues: string;
  ALeft, ATop, AWidth: Integer; ALblWidth: Integer; AParent: TWinControl): TComboBox;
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

  Result:= TComboBox.Create(AParent);
  Result.Parent:= AParent;
  Result.Top:= ATop;
  Result.Left:= ALeft + ALblWidth;
  Result.Items.Text:= AValues;

  if AName <> '' then
    Result.Name:= 'cbx_' + AName;
  Result.Width:= AWidth - ALblWidth;

  Result.Text:= '';
  Result.ItemIndex:= -1;
  Result.ItemIndex:=
    Result.Items.IndexOf(ADefaultValue);
end;

procedure NxDBComboEditChange(Sender: TRollComboEdit);
var mName: string;
    mLbl: TLabel;
    mCed: TRollComboEdit;
    i: Integer;
begin
  mName:= Sender.Name;
  mName:= Copy(mName, 5, 100);

  mLbl:= TLabel(Sender.Site.FindChildControl('lblCh_' + mName));
  if not Assigned(mLbl) then Exit;
  mName:= mLbl.Caption;
  mName:= copy(mName, 1, pos('=', mName) - 1);
  mCed:= TRollComboEdit(Sender.Site.FindChildControl('ced_' + mName));
  if not Assigned(mCed) then Exit;
  mName:= mLbl.Caption;
  mName:= copy(mName, pos('=', mName) + 1, 100);

//  ShowMessage(mname);

  i:= mCed.Parameters.IndexOfName(mName);
  if i = -1 then
    mCed.Parameters.Add(mName + '=' + Sender.DataText) else
    mCed.Parameters[i]:= mName + '=' + Sender.DataText;
end;

procedure NxDBComboSetEnabled(Sender: TWinControl; AEnable: Boolean;);
var mName: string;
    mLbl: TLabel;
begin
  if not Assigned(Sender) then Exit;
  mName:= Sender.Name;
  mName:= Copy(mName, 5, 100);
  
  Sender.Enabled:= AEnable;
  mLbl:= TLabel(Sender.Parent.FindChildControl('lbl_' + mName));
  if Assigned(mLbl) then
    mLbl.Enabled:= AEnable;
    
  mLbl:= TLabel(Sender.Parent.FindChildControl('lblBev_' + mName));
  if Assigned(mLbl) then
    mLbl.Enabled:= AEnable;
end;

function CreateNxComboEdit(AName, ACaption, AClassID, ATextField, AControlField, AID: string;
  ALeft, ATop, AWidth, ALblWidth, ABevelWidth: Integer; AParent: TWinControl;
  AParam: string = ''; AChange: string =''): TRollComboEdit;
var mLbl, mLbl1,
    mLblChange: TLabel;
begin
  if AID = '' then
    AID:= '0000000000';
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
  mLbl1.Visible:= ABevelWidth > 0;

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
  Result.Width:= AWidth - ALblWidth - ABevelWidth;

  if (AChange <> '') and (AName <> '') then
  begin
    mLblChange:= TLabel.Create(AParent);
    mLblChange.Parent:= AParent;
    mLblChange.Top:= 0;
    mLblChange.Left:= 0;
    mLblChange.ViSible:= False;
    mLblChange.Name:= 'lblCh_' + AName;
    mLblChange.Caption:= AChange;
    Result.OnChange:= @NxDBComboEditChange;
  end;
  
  mLbl1.Left:= mLbl1.Left + 10;
  mLbl1.Width:= mLbl1.Width - 10;
end;

function CreateCheckBox(AName, ACaption: string; ADefaultValue: Boolean;
  ALeft, ATop, AWidth: Integer; AParent: TWinControl; AHeight: Integer = -1): TCheckBox;
begin
  Result:= TCheckBox.Create(AParent);
  Result.Parent:= AParent;
  Result.Top:= ATop;
  Result.Left:= ALeft;
  if AName <> '' then
    Result.Name:= 'ch_' + AName;
  Result.Width:= AWidth;
  if AHeight > -1 then
    Result.Height:= AHeight;
  Result.Caption:= ACaption;
  Result.Checked:= ADefaultValue;
  Result.WordWrap:= True;
end;

function CreateBevel(AName: string; ALeft, ATop, AWidth, AHeight: Integer; AShape: TBevelShape; AParent: TWinControl; ): TBevel;
begin
  Result:= TBevel.Create(AParent);
  Result.Parent:= AParent;
  Result.Left:= ALeft;
  Result.Top:= ATop;
  Result.Width:= AWidth;
  Result.Height:= AHeight;
  Result.Shape:= AShape;
  if AName <> '' then
    Result.Name:= AName;
end;

function CreateLabel(AName, ACaption: String; ALeft, ATop, AWidth: Integer; AParent: TWinControl): TLabel;
var mLbl: TLabel;
begin
  mLbl:= TLabel.Create(AParent);
  mLbl.Name:= AName;
  mLbl.Parent:= AParent;
  mLbl.Top:= ATop;
  mLbl.Left:= ALeft;
  if AWidth <> -1 then
  begin
    mLbl.AutoSize:= False;
    mLbl.Width:= AWidth;
  end else
    mLbl.AutoSize:= True;
  mLbl.Caption:= ACaption;
  Result:= mLbl;
end;

function GetIDFromNxComboEdit(AForm: TForm; AName: string): string;
begin
  Result:= '0000000000';
  try
    Result:= TRollComboEdit(AForm.FindChildControl('ced_' + AName)).DataText;
  except NxShowSimpleMessage(ExceptionMessage, AForm) end;
end;

function GetTextFromEdit(AForm: TForm; AName: string): string;
begin
  Result:= '';
  try
    Result:= TEdit(AForm.FindChildControl('ed_' + AName)).Text
  except end;
end;

function GetTextFromEdit_1(AForm: TForm; AName: string): string;
begin
  Result:= GetTextFromEdit(AForm, AName);
  Result:= StringReplace(Result, '.', ',', [rfReplaceAll,rfIgnoreCase]);
  if Result = '' then Result:= '0,00';
  if Result[1] = ',' then
    Result:= '0' + Result;
end;

function GetTextFromComboBox(AForm: TForm; AName: string): string;
var i: Integer;
begin
  Result:= '';
  try
    i:= TComboBox(AForm.FindChildControl('cbx_' + AName)).ItemIndex;
    if i > -1 then
      Result:= TComboBox(AForm.FindChildControl('cbx_' + AName)).Items[i];
  except end;
end;

function GetTextFromMemo(AForm: TForm; AName: string): string;
begin
  Result:= '';
  try
    Result:= TMemo(AForm.FindChildControl('mem_' + AName)).Lines.Text;
  except end;
end;

function GetCheckedFromCheckBox(AForm: TForm; AName: string): String;
begin
  Result:= 'N';
  try
    if TCheckBox(AForm.FindChildControl('ch_' + AName)).Checked then
      Result:= 'A';
  except end;
end;

procedure SetIDFromNxComboEdit(AForm: TForm; AName: string; AValue: string);
begin
  try
    TRollComboEdit(AForm.FindChildControl('ced_' + AName)).DataText:= AValue;
  except NxShowSimpleMessage(ExceptionMessage, AForm) end;
end;

procedure SetTextFromEdit(AForm: TForm; AName: string; AValue: string);
begin
  try
    TEdit(AForm.FindChildControl('ed_' + AName)).Text:= AValue;
  except end;
end;

procedure SetTextFromComboBox(AForm: TForm; AName: string; AValue: string);
var i: Integer;
begin
  try
    i:= TComboBox(AForm.FindChildControl('cbx_' + AName)).Items.IndexOf(AValue);
    TComboBox(AForm.FindChildControl('cbx_' + AName)).ItemIndex:= i;
  except end;
end;

procedure SetTextFromMemo(AForm: TForm; AName: string; AValue: string);
begin
  try
    TMemo(AForm.FindChildControl('mem_' + AName)).Lines.Text:= AValue;
  except end;
end;

procedure SetCheckedFromCheckBox(AForm: TForm; AName: string; AValue: string);
begin
  try
    TCheckBox(AForm.FindChildControl('ch_' + AName)).Checked:= (AValue = 'A');
  except end;
end;

procedure SaveData(aObjSpace: TNxCustomObjectSpace; aFrm: TForm);
var
    mNum: string;
    mEnabledPDM, mEnabledIDIPDM: Boolean;
begin
  SetValueToStorageOS(cABillingAlreadyBeenProcessed, GetTextFromMemo(aFrm, 'AlreadyBeenProcessed'), aObjSpace, '');
  SetValueToStorageOS(cABillingReportAll_ID, GetIDFromNxComboEdit(aFrm, 'ReportAllID'), aObjSpace, '');
  SetValueToStorageOS(cABillingShowPrintPreview, GetCheckedFromCheckBox(aFrm, 'ShowPrintPreview'), aObjSpace, '');
  SetValueToStorageOS(cABillingShowDialogPrevPrint, GetCheckedFromCheckBox(aFrm, 'ShowDialogPrevPrint'), aObjSpace, '');
  SetValueToStorageOS(cABillingCanEditII, GetCheckedFromCheckBox(aFrm, 'CanEditII'), aObjSpace, '');
  SetValueToStorageOS(cABillingDeleteISDOC, GetCheckedFromCheckBox(aFrm, 'DeleteISDOC'), aObjSpace, '');
  SetValueToStorageOS(cABillingPrintAllOnlyForPrint, GetCheckedFromCheckBox(aFrm, 'PrintAllOnlyForPrint'), aObjSpace, '');
  SetValueToStorageOS(cABillingSubject, GetTextFromEdit(aFrm, 'Subject'), aObjSpace, '');
  SetValueToStorageOS(cABillingMailBody, GetTextFromMemo(aFrm, 'Message'), aObjSpace, '');
  SetValueToStorageOS(cABillingExport_ID, GetIDFromNxComboEdit(aFrm, 'ExportID'), aObjSpace, '');
  SetValueToStorageOS(cABillingReportPDF_ID, GetIDFromNxComboEdit(aFrm, 'ReportPDFID'), aObjSpace, '');
  SetValueToStorageOS(cABillingDocumentDocQueueID, GetIDFromNxComboEdit(aFrm, 'DocumentDocQueueID'), aObjSpace, '');
  SetValueToStorageOS(cABillingMailAccount_ID, GetIDFromNxComboEdit(aFrm, 'MailAccountID'), aObjSpace, '');
  SetValueToStorageOS(cABillingReport_ID, GetIDFromNxComboEdit(aFrm, 'ReportID'), aObjSpace, '');
  SetValueToStorageOS(cABillingPrinterName, GetTextFromComboBox(aFrm, 'Printer'), aObjSpace, NxGetComputerName);
  SetValueToStorageOS(cABillingPrinterAllName, GetTextFromComboBox(aFrm, 'PrinterAll'), aObjSpace, NxGetComputerName);
  
  mEnabledPDM:= (aFrm.FindChildControl('ch_CreatePDM') <> nil);
  if (mEnabledPDM) then
  begin
    SetValueToStorageOS(cABillingCreatePDM, GetCheckedFromCheckBox(aFrm, 'CreatePDM'), aObjSpace, '');
    SetValueToStorageOS(cABillingPDMDocQueue_ID, GetIDFromNxComboEdit(aFrm, 'PDMDocQueue_ID'), aObjSpace, '');
    SetValueToStorageOS(cABillingPDMProvider_ID, GetIDFromNxComboEdit(aFrm, 'PDMProvider_ID'), aObjSpace, '');
    SetValueToStorageOS(cABillingPDMIssuedContentType_ID, GetIDFromNxComboEdit(aFrm, 'PDMIssuedContentType_ID'), aObjSpace, '');
    SetValueToStorageOS(cABillingPriceList_ID, GetIDFromNxComboEdit(aFrm, 'PDMPriceList_ID'), aObjSpace, '');
    SetValueToStorageOS_1(cABillingPostage,  StrToCurr(GetTextFromEdit_1(aFrm, 'Postage')), aObjSpace, '');
    SetValueToStorageOS_1(cABillingWeight, StrToCurr(GetTextFromEdit_1(aFrm, 'Weight')), aObjSpace, '');
  end else
    SetValueToStorageOS(cABillingCreatePDM, 'N', aObjSpace, '');
    
  SetValueToStorageOS(cABillingAttachDocumentFromIIToMail, GetCheckedFromCheckBox(aFrm, 'AttachDocumentFromIIToMail'), aObjSpace, '');
  SetValueToStorageOS(cABillingDocumentDocQueueFromIIToMail_ID, GetIDFromNxComboEdit(aFrm, 'DocumentDocQueueFromIIToMailID'), aObjSpace, '');
  SetValueToStorageOS(cABillingLinkedFilePath, GetTextFromEdit(aFrm, 'LinkedFilePath'), aObjSpace, '');
  SetValueToStorageOS(cABillingLicenceNumber, GetTextFromEdit(aFrm, 'EdtLicence'), aObjSpace, '');
  SetValueToStorageOS(cABillingIDISubject, GetTextFromEdit(aFrm, 'IDISubject'), aObjSpace, '');
  SetValueToStorageOS(cABillingIDIMailBody, GetTextFromMemo(aFrm, 'IDIMessage'), aObjSpace, '');
  SetValueToStorageOS(cABillingIDIReportAll_ID, GetIDFromNxComboEdit(aFrm, 'IDIReportAllID'), aObjSpace, '');
  SetValueToStorageOS(cABillingIDIExport_ID, GetIDFromNxComboEdit(aFrm, 'IDIExportID'), aObjSpace, '');
  SetValueToStorageOS(cABillingIDIReportPDF_ID, GetIDFromNxComboEdit(aFrm, 'IDIReportPDFID'), aObjSpace, '');
  SetValueToStorageOS(cABillingIDIDocumentDocQueueID, GetIDFromNxComboEdit(aFrm, 'IDIDocumentDocQueueID'), aObjSpace, '');
  SetValueToStorageOS(cABillingIDIMailAccount_ID, GetIDFromNxComboEdit(aFrm, 'IDIMailAccountID'), aObjSpace, '');
  SetValueToStorageOS(cABillingIDIAttachDocumentFromIIToMail, GetCheckedFromCheckBox(aFrm, 'IDIAttachDocumentFromIIToMail'), aObjSpace, '');
  SetValueToStorageOS(cABillingIDIDocumentDocQueueFromIIToMail_ID, GetIDFromNxComboEdit(aFrm, 'IDIDocumentDocQueueFromIIToMailID'), aObjSpace, '');
  SetValueToStorageOS(cABillingIDILinkedFilePath, GetTextFromEdit(aFrm, 'IDILinkedFilePath'), aObjSpace, '');
  SetValueToStorageOS(cABillingIDIReport_ID, GetIDFromNxComboEdit(aFrm, 'IDIReportID'), aObjSpace, '');
  SetValueToStorageOS(cABillingIDIPrinterName, GetTextFromComboBox(aFrm, 'IDIPrinter'), aObjSpace, NxGetComputerName);
  
  mEnabledIDIPDM:= (aFrm.FindChildControl('ch_IDICreatePDM') <> nil);
  if (mEnabledIDIPDM) then
  begin
    SetValueToStorageOS(cABillingIDICreatePDM, GetCheckedFromCheckBox(aFrm, 'IDICreatePDM'), aObjSpace, '');
    SetValueToStorageOS(cABillingIDIPDMDocQueue_ID, GetIDFromNxComboEdit(aFrm, 'IDIPDMDocQueue_ID'), aObjSpace, '');
    SetValueToStorageOS(cABillingIDIPDMProvider_ID, GetIDFromNxComboEdit(aFrm, 'IDIPDMProvider_ID'), aObjSpace, '');
    SetValueToStorageOS(cABillingIDIPDMIssuedContentType_ID, GetIDFromNxComboEdit(aFrm, 'IDIPDMIssuedContentType_ID'), aObjSpace, '');
    SetValueToStorageOS(cABillingIDIPriceList_ID, GetIDFromNxComboEdit(aFrm, 'IDIPDMPriceList_ID'), aObjSpace, '');
    SetValueToStorageOS_1(cABillingIDIPostage, StrToCurr(GetTextFromEdit_1(aFrm, 'IDIPostage')), aObjSpace, '');
    SetValueToStorageOS_1(cABillingIDIWeight, StrToCurr(GetTextFromEdit_1(aFrm, 'IDIWeight')), aObjSpace, '');
  end else
    SetValueToStorageOS(cABillingIDICreatePDM, 'N', aObjSpace, '');
end;

procedure LoadData(aObjSpace: TNxCustomObjectSpace; aFrm: TForm);
var
    mS, mNum: string;
    mEnabledPDM, mEnabledIDIPDM: Boolean;
begin
  SetTextFromMemo(aFrm, 'AlreadyBeenProcessed', GetValueFromStorageOSDefault(cABillingAlreadyBeenProcessed, aObjSpace, '', resDefaultAlreadyBeenProcessed, true));
  SetCheckedFromCheckBox(aFrm, 'CanEditII', GetValueFromStorageOS(cABillingCanEditII, aObjSpace, ''));
  SetCheckedFromCheckBox(aFrm, 'DeleteISDOC', GetValueFromStorageOS(cABillingDeleteISDOC, aObjSpace, ''));
  SetIDFromNxComboEdit(aFrm, 'ReportAllID', GetValueFromStorageOSDefault(cABillingReportAll_ID, aObjSpace, '', 'W400000001', True));
  SetIDFromNxComboEdit(aFrm, 'IDIReportAllID', GetValueFromStorageOSDefault(cABillingIDIReportAll_ID, aObjSpace, '', '7700000001', True));
  SetTextFromComboBox(aFrm, 'PrinterAll', GetValueFromStorageOS(cABillingPrinterAllName, aObjSpace, NxGetComputerName));
  SetCheckedFromCheckBox(aFrm, 'PrintAllOnlyForPrint', GetValueFromStorageOSDefault(cABillingPrintAllOnlyForPrint, aObjSpace, '', 'A', True));
  SetCheckedFromCheckBox(aFrm, 'ShowPrintPreview', GetValueFromStorageOS(cABillingShowPrintPreview, aObjSpace, ''));
  SetCheckedFromCheckBox(aFrm, 'ShowDialogPrevPrint', GetValueFromStorageOS(cABillingShowDialogPrevPrint, aObjSpace, ''));
  SetTextFromEdit(aFrm, 'EdtLicence', GetValueFromStorageOS(cABillingLicenceNumber, aObjSpace, ''));

  SetIDFromNxComboEdit(aFrm, 'ReportID', GetValueFromStorageOSDefault(cABillingReport_ID, aObjSpace, '', 'W400000001', True));
  SetTextFromComboBox(aFrm, 'Printer', GetValueFromStorageOS(cABillingPrinterName, aObjSpace, NxGetComputerName));
  
  mEnabledPDM:= (aFrm.FindChildControl('ch_CreatePDM') <> nil);
  if (mEnabledPDM) then
  begin
    SetCheckedFromCheckBox(aFrm, 'CreatePDM', GetValueFromStorageOSDefault(cABillingCreatePDM, aObjSpace, '', 'N',True));
    SetIDFromNxComboEdit(aFrm, 'PDMDocQueue_ID', GetValueFromStorageOS(cABillingPDMDocQueue_ID, aObjSpace, ''));
    SetIDFromNxComboEdit(aFrm, 'PDMProvider_ID', GetValueFromStorageOS(cABillingPDMProvider_ID, aObjSpace, ''));
    SetIDFromNxComboEdit(aFrm, 'PDMIssuedContentType_ID', GetValueFromStorageOS(cABillingPDMIssuedContentType_ID, aObjSpace, ''));
    SetIDFromNxComboEdit(aFrm, 'PDMPriceList_ID', GetValueFromStorageOS(cABillingPriceList_ID, aObjSpace, ''));
    SetTextFromEdit(aFrm, 'Postage', FloatToStr(GetValueFromStorageOS_1(cABillingPostage, aObjSpace, '')));
    SetTextFromEdit(aFrm, 'Weight', FloatToStr(GetValueFromStorageOS_1(cABillingWeight, aObjSpace, '')));
  end;
  
  SetIDFromNxComboEdit(aFrm, 'IDIReportID', GetValueFromStorageOSDefault(cABillingIDIReport_ID, aObjSpace, '', '7700000001', True));
  SetTextFromComboBox(aFrm, 'IDIPrinter', GetValueFromStorageOS(cABillingIDIPrinterName, aObjSpace, NxGetComputerName));
  mEnabledIDIPDM:= (aFrm.FindChildControl('ch_IDICreatePDM') <> nil);
  if (mEnabledIDIPDM) then
  begin
    SetCheckedFromCheckBox(aFrm, 'IDICreatePDM', GetValueFromStorageOSDefault(cABillingIDICreatePDM, aObjSpace, '', 'N', True));
    SetIDFromNxComboEdit(aFrm, 'IDIPDMDocQueue_ID', GetValueFromStorageOS(cABillingIDIPDMDocQueue_ID, aObjSpace, ''));
    SetIDFromNxComboEdit(aFrm, 'IDIPDMProvider_ID', GetValueFromStorageOS(cABillingIDIPDMProvider_ID, aObjSpace, ''));
    SetIDFromNxComboEdit(aFrm, 'IDIPDMIssuedContentType_ID', GetValueFromStorageOS(cABillingIDIPDMIssuedContentType_ID, aObjSpace, ''));
    SetIDFromNxComboEdit(aFrm, 'IDIPDMPriceList_ID', GetValueFromStorageOS(cABillingIDIPriceList_ID, aObjSpace, ''));
    SetTextFromEdit(aFrm, 'IDIPostage', FloatToStr(GetValueFromStorageOS_1(cABillingIDIPostage, aObjSpace, '')));
    SetTextFromEdit(aFrm, 'IDIWeight', FloatToStr(GetValueFromStorageOS_1(cABillingIDIWeight, aObjSpace, '')));
  end;

  SetTextFromEdit(aFrm, 'Subject', GetValueFromStorageOSDefault(cABillingSubject, aObjSpace, '', resDefaultSubjectMessage, true));
  SetTextFromMemo(aFrm, 'Message', GetValueFromStorageOSDefault(cABillingMailBody, aObjSpace, '', resDefaultEmailMessage, True));
  SetIDFromNxComboEdit(aFrm, 'ExportID', GetValueFromStorageOSDefault(cABillingExport_ID, aObjSpace, '', 'A000000001', True));
  SetIDFromNxComboEdit(aFrm, 'ReportPDFID', GetValueFromStorageOSDefault(cABillingReportPDF_ID, aObjSpace, '', 'W400000001', True));
  SetIDFromNxComboEdit(aFrm, 'DocumentDocQueueID', GetValueFromStorageOS(cABillingDocumentDocQueueID, aObjSpace, ''));
  SetIDFromNxComboEdit(aFrm, 'MailAccountID', GetValueFromStorageOS(cABillingMailAccount_ID, aObjSpace, ''));
  SetCheckedFromCheckBox(aFrm, 'AttachDocumentFromIIToMail', GetValueFromStorageOSDefault(cABillingAttachDocumentFromIIToMail, aObjSpace, '', 'N', True));
  SetIDFromNxComboEdit(aFrm, 'DocumentDocQueueFromIIToMailID', GetValueFromStorageOS(cABillingDocumentDocQueueFromIIToMail_ID, aObjSpace, ''));
  SetTextFromEdit(aFrm, 'LinkedFilePath', GetValueFromStorageOS(cABillingLinkedFilePath, aObjSpace, ''));
  
  SetTextFromEdit(aFrm, 'IDISubject', GetValueFromStorageOSDefault(cABillingIDISubject, aObjSpace, '', resDefaultIDISubjectMessage, True));
  SetTextFromMemo(aFrm, 'IDIMessage', GetValueFromStorageOSDefault(cABillingIDIMailBody, aObjSpace, '', resDefaultIDIEmailMessage, True));
  SetIDFromNxComboEdit(aFrm, 'IDIExportID', GetValueFromStorageOSDefault(cABillingIDIExport_ID, aObjSpace, '', 'E000000001', True));
  SetIDFromNxComboEdit(aFrm, 'IDIReportPDFID', GetValueFromStorageOSDefault(cABillingIDIReportPDF_ID, aObjSpace, '', '7700000001', True));
  SetIDFromNxComboEdit(aFrm, 'IDIDocumentDocQueueID', GetValueFromStorageOS(cABillingIDIDocumentDocQueueID, aObjSpace, ''));
  SetIDFromNxComboEdit(aFrm, 'IDIMailAccountID', GetValueFromStorageOS(cABillingIDIMailAccount_ID, aObjSpace, ''));
  SetCheckedFromCheckBox(aFrm, 'IDIAttachDocumentFromIIToMail', GetValueFromStorageOSDefault(cABillingIDIAttachDocumentFromIIToMail, aObjSpace, '', 'N', True));
  SetIDFromNxComboEdit(aFrm, 'IDIDocumentDocQueueFromIIToMailID', GetValueFromStorageOS(cABillingIDIDocumentDocQueueFromIIToMail_ID, aObjSpace, ''));
  SetTextFromEdit(aFrm, 'IDILinkedFilePath', GetValueFromStorageOS(cABillingIDILinkedFilePath, aObjSpace, ''));
end;

procedure AddControl(aSite: TSiteForm; aPnl: TWinControl);
var mPages, mPages2: TPageControl;
    mPage, mPage2: TTabSheet;
    mPnl: TPanel;
    mGrd: TDBGrid;
    mDataSet: TNxObjectDataSet;
    mDataSource: TDataSource;
    mHasPDMInstalled: Boolean;
    mBO: TNxCustomBusinessObject;
begin
  try
    mPnl:= TPanel.Create(aPnl);
    mPnl.Parent:= aPnl;
    mPnl.Align:= alClient;
    mPnl.BorderStyle:= bsNone;
    mPnl.BorderWidth:= 5;
    mPnl.BevelOuter:= bvNone;
    mPnl.BevelInner:= bvNone;
    
    mPages:= TPageControl.Create(mPnl);
    mPages.Parent:= mPnl;
    mPages.Align:= alClient;

    mPage:= TTabSheet.Create(mPages);
    mPage.PageControl:= mPages;
    mPage.Caption:= resSettingsGroupAll;
    CreateMemo('AlreadyBeenProcessed', resSettingsAlreadyBeenProcessed, '', 10, 20, 460, 45, -1, mPage{mGrb}, True);
    CreateCheckBox('CanEditII', resSettingsCanEditII, False, 10, 85, 460, mPage{mGrb});
    CreateCheckBox('DeleteISDOC', resSettingsDeleteISDOC, False, 10, 110, 460, mPage{mGrb}, 27);
    CreateNxComboEdit('ReportAllID', resSettingsReportAll, '4CQONRMN0ND13BYP02K2DBYMG4', 'Title', 'Title', '', 10, 145, 460, 210, 0, mPage{mGrb}, '_PROGPOINT=MASKJM5IU3D13ACP03KIU0CLP4');
    CreateNxComboEdit('IDIReportAllID', resSettingsIDIReportAll, '4CQONRMN0ND13BYP02K2DBYMG4', 'Title', 'Title', '', 10, 175, 460, 210, 0, mPage{mGrb}, '_PROGPOINT=SGSTXJVRM3DL35J301C0CX3F40');
    CreateComboBox('PrinterAll', resSettingsPrinterAll, '', Printer.Printers.Text, 10, 205, 460, 190, mPage{mGrb});
    CreateCheckBox('PrintAllOnlyForPrint', resSettingsPrintAllOnlyForPrint, False, 10, 235, 460, mPage{mGrb});
    CreateCheckBox('ShowPrintPreview', resSettingsShowPrintPreview, False, 10, 260, 460, mPage{mGrb});
    CreateCheckBox('ShowDialogPrevPrint', resSettingsShowDialogPrevPrint, False, 10, 285, 460, mPage{mGrb});

//Spracovani poštou
    mPage2:= TTabSheet.Create(mPages);
    mPage2.PageControl:= mPages;
    mPage2.Caption:= resSettingsGroupPDM;
    mPages2:= TPageControl.Create(mPage2);
    mPages2.Parent:= mPage2;
    mPages2.Align:= alClient;
    mPage:= TTabSheet.Create(mPages2);
    mPage.PageControl:= mPages2;
    mPage.Caption:= resSettingsGroupIssuedInvoice;
    CreateNxComboEdit('ReportID', resSettingsReport, '4CQONRMN0ND13BYP02K2DBYMG4', 'Title', 'Title', '', 10, 20, 460, 130, 0, mPage{mGrb}, '_PROGPOINT=MASKJM5IU3D13ACP03KIU0CLP4');
    CreateComboBox('Printer', resSettingsPrinter, '', Printer.Printers.Text, 10, 50, 460, 130, mPage{mGrb});
    mHasPDMInstalled:= False;
    try
      mBO:= aSite.BaseObjectSpace.CreateObject('Z5QZE3BVXOTOD4S3YFWJ2M2I3K');
      mHasPDMInstalled:= True;
      mBO.Free;
    except
      mHasPDMInstalled:= False;
    end;
    if (mHasPDMInstalled) then
    begin
      CreateCheckBox('CreatePDM', resSettingsCreatePDM, False, 10, 80, 460, mPage{mGrb});
      CreateNxComboEdit('PDMDocQueue_ID', resSettingsPDMDocQueue, 'W2XNBCJK3ZD13ACL03KIU0CLP4', 'Code', 'Name', '', 10, 110, 490, 130, 310, mPage{mGrb}, 'FilterDocumentType=P0');
      CreateNxComboEdit('PDMProvider_ID', resSettingsPDMProvider, 'IWIOZEFV3ZKOF1B5IQVYHLVBFK', 'Code', 'Name', '', 10, 140, 490, 130, 310, mPage{mGrb}, '');
      CreateNxComboEdit('PDMIssuedContentType_ID', resSettingsPDMIssuedContentType, 'FUEO2OUNPRS4V5YLJRKPZRZOC4', 'Code', 'Name', '', 10, 170, 490, 130, 310, mPage{mGrb}, '');
      CreateNxComboEdit('PDMPriceList_ID', resSettingsPDMPriceList, 'TNVBDMED0GQ41HVIDJ3R1FRBAS', 'Code', 'Name', '', 10, 200, 490, 130, 310, mPage{mGrb}, '');
      CreateNumEdit('Postage', resSettingsPostage, '', 10, 235, 180, 130, mPage{mGrb});
      CreateNumEdit('Weight', resSettingsWeight, '', 10, 265, 180, 130, mPage{mGrb});
      TRollComboEdit(mPage.FindChildControl('ced_PDMIssuedContentType_ID')).OnEnter:= @ced_IssuedContentType_IDEnter;
      TRollComboEdit(mPage.FindChildControl('ced_PDMPriceList_ID')).OnEnter:= @ced_PDMPriceList_IDEnter;
      TCheckBox(mPage.FindChildControl('ch_CreatePDM')).OnClick:= @CreatePDMClick;
    end;
    
    mPage:= TTabSheet.Create(mPages2);
    mPage.PageControl:= mPages2;
    mPage.Caption:= resSettingsGroupIssuedDepositInvoice;
    CreateNxComboEdit('IDIReportID', resSettingsReport, '4CQONRMN0ND13BYP02K2DBYMG4', 'Title', 'Title', '', 10, 20, 460, 130, 0, mPage{mGrb}, '_PROGPOINT=SGSTXJVRM3DL35J301C0CX3F40');
    CreateComboBox('IDIPrinter', resSettingsPrinter, '', Printer.Printers.Text, 10, 50, 460, 130, mPage{mGrb});
    if (mHasPDMInstalled) then
    begin
      CreateCheckBox('IDICreatePDM', resSettingsCreatePDM, False, 10, 80, 460, mPage{mGrb});
      CreateNxComboEdit('IDIPDMDocQueue_ID', resSettingsPDMDocQueue, 'W2XNBCJK3ZD13ACL03KIU0CLP4', 'Code', 'Name', '', 10, 110, 490, 130, 310, mPage{mGrb}, 'FilterDocumentType=P0');
      CreateNxComboEdit('IDIPDMProvider_ID', resSettingsPDMProvider, 'IWIOZEFV3ZKOF1B5IQVYHLVBFK', 'Code', 'Name', '', 10, 140, 490, 130, 310, mPage{mGrb}, '');
      CreateNxComboEdit('IDIPDMIssuedContentType_ID', resSettingsPDMIssuedContentType, 'FUEO2OUNPRS4V5YLJRKPZRZOC4', 'Code', 'Name', '', 10, 170, 490, 130, 310, mPage{mGrb}, '');
      CreateNxComboEdit('IDIPDMPriceList_ID', resSettingsPDMPriceList, 'TNVBDMED0GQ41HVIDJ3R1FRBAS', 'Code', 'Name', '', 10, 200, 490, 130, 310, mPage{mGrb}, '');
      CreateNumEdit('IDIPostage', resSettingsPostage, '', 10, 235, 180, 130, mPage{mGrb});
      CreateNumEdit('IDIWeight', resSettingsWeight, '', 10, 265, 180, 130, mPage{mGrb});
      TRollComboEdit(mPage.FindChildControl('ced_IDIPDMIssuedContentType_ID')).OnEnter:= @ced_IDIIssuedContentType_IDEnter;
      TRollComboEdit(mPage.FindChildControl('ced_IDIPDMPriceList_ID')).OnEnter:= @ced_IDIPDMPriceList_IDEnter;
      TCheckBox(mPage.FindChildControl('ch_IDICreatePDM')).OnClick:= @CreateIDIPDMClick;
   end;
   
//Spracování elektronicky
    mPage2:= TTabSheet.Create(mPages);
    mPage2.PageControl:= mPages;
    mPage2.Caption:= resSettingsGroupEmail;
    mPages2:= TPageControl.Create(mPage2);
    mPages2.Parent:= mPage2;
    mPages2.Align:= alClient;
    mPage:= TTabSheet.Create(mPages2);
    mPage.PageControl:= mPages2;
    mPage.Caption:= resSettingsGroupIssuedInvoice;
    CreateEdit('Subject', resSettingsSubject, '', 10, 20, 460, 85, mPage{mGrb});
    CreateMemo('Message', resSettingsMessage, '', 10, 50, 460, 150, 85, mPage{mGrb});
    CreateNxComboEdit('ExportID', resSettingsExport, 'TPQ5GTZKFXKOX33KRDF3WYYUBC', 'Title', 'Title', '', 10, 210, 460, 130, 0, mPage{mGrb}, '_PROGPOINT=MASKJM5IU3D13ACP03KIU0CLP4');
    CreateNxComboEdit('ReportPDFID', resSettingsReportPDF, '4CQONRMN0ND13BYP02K2DBYMG4', 'Title', 'Title', '', 10, 240, 460, 205, 0, mPage{mGrb}, '_PROGPOINT=MASKJM5IU3D13ACP03KIU0CLP4');
    CreateNxComboEdit('DocumentDocQueueID', resSettingsDocumentDocQueue, 'W2XNBCJK3ZD13ACL03KIU0CLP4', 'Code', 'Name', '', 10, 270, 560, 130, 380, mPage{mGrb}, 'FilterDocumentType=DO');
    CreateNxComboEdit('MailAccountID', resSettingsMailAccount, 'GKH5VV0IGKLOTAGKVJTPDM4JMK', 'AccountName', 'AccountName', '', 10, 300, 460, 130, 0, mPage{mGrb});
    CreateBevel('', 10, 340, 460, 5, bsTopLine, mPage);
    CreateCheckBox('AttachDocumentFromIIToMail', resAttachDocumentFromIIToMail, False, 10, 350, 500, mPage{mGrb});
    CreateNxComboEdit('DocumentDocQueueFromIIToMailID', resDocumentDocQueueFromIIToMailID, 'W2XNBCJK3ZD13ACL03KIU0CLP4', 'Code', 'Name', '', 10, 370, 715, 205, 460, mPage{mGrb}, 'FilterDocumentType=DO');
    CreateEdit('LinkedFilePath', resLinkedFilePath, '', 10, 400, 460, 205, mPage{mGrb});
    TCheckBox(mPage.FindChildControl('ch_AttachDocumentFromIIToMail')).OnClick:= @AttachDocumentFromIIToMailClick;

    mPage:= TTabSheet.Create(mPages2);
    mPage.PageControl:= mPages2;
    mPage.Caption:= resSettingsGroupIssuedDepositInvoice;
    CreateEdit('IDISubject', resSettingsSubject, '', 10, 20, 460, 85, mPage{mGrb});
    CreateMemo('IDIMessage', resSettingsMessage, '', 10, 50, 460, 150, 85, mPage{mGrb});
    CreateNxComboEdit('IDIExportID', resSettingsExport, 'TPQ5GTZKFXKOX33KRDF3WYYUBC', 'Title', 'Title', '', 10, 210, 460, 130, 0, mPage{mGrb}, '_PROGPOINT=SGSTXJVRM3DL35J301C0CX3F40');
    CreateNxComboEdit('IDIReportPDFID', resSettingsReportPDF, '4CQONRMN0ND13BYP02K2DBYMG4', 'Title', 'Title', '', 10, 240, 460, 205, 0, mPage{mGrb}, '_PROGPOINT=SGSTXJVRM3DL35J301C0CX3F40');
    CreateNxComboEdit('IDIDocumentDocQueueID', resSettingsDocumentDocQueue, 'W2XNBCJK3ZD13ACL03KIU0CLP4', 'Code', 'Name', '', 10, 270, 560, 130, 380, mPage{mGrb}, 'FilterDocumentType=DO');
    CreateNxComboEdit('IDIMailAccountID', resSettingsMailAccount, 'GKH5VV0IGKLOTAGKVJTPDM4JMK', 'AccountName', 'AccountName', '', 10, 300, 460, 130, 0, mPage{mGrb});
    CreateBevel('', 10, 340, 460, 5, bsTopLine, mPage);
    CreateCheckBox('IDIAttachDocumentFromIIToMail', resAttachDocumentFromIIToMail, False, 10, 350, 500, mPage{mGrb});
    CreateNxComboEdit('IDIDocumentDocQueueFromIIToMailID', resDocumentDocQueueFromIIToMailID, 'W2XNBCJK3ZD13ACL03KIU0CLP4', 'Code', 'Name', '', 10, 370, 715, 205, 460, mPage{mGrb}, 'FilterDocumentType=DO');
    CreateEdit('IDILinkedFilePath', resLinkedFilePath, '', 10, 400, 460, 205, mPage{mGrb});
    TCheckBox(mPage.FindChildControl('ch_IDIAttachDocumentFromIIToMail')).OnClick:= @AttachDocumentFromIDIToMailClick;

    LoadData(aSite.BaseObjectSpace, aPnl.GetParentForm());
  except NxShowSimpleMessage(ExceptionMessage, aSite) end;
end;

procedure actEdit1(Sender: TAction);
var mSite: TSiteForm;
    mFrm: TForm;
    mPnl: TPanel;
    s: string;
begin
  if not TestLicence(cIsVisual, s) then exit;
  try
    mSite:= Sender.Site;
    mFrm:= mSite;
    mPnl:= TPanel(mFrm.FindChildControl('pnConfig'));
    NxSetReadOnlyRecursive(mPnl, False);
    CkeckBoxClick(mFrm);
    TAction(mSite.FindComponent('actEdit1')).Enabled:= False;
    TAction(mSite.FindComponent('actSave1')).Visible:= True;
    TAction(mSite.FindComponent('actCancel1')).Visible:= True;
  except NxShowSimpleMessage(ExceptionMessage, mSite) end;
end;

procedure actSave1(Sender: TAction);
var mSite: TSiteForm;
    mFrm: TForm;
    mPnl: TPanel;
    mNum: string;
    s: string;
begin
  if not TestLicence(cIsVisual, s) then exit;
  try
    mSite:= Sender.Site;
    mFrm:= mSite;
    mPnl:= TPanel(mFrm.FindChildControl('pnConfig'));
    NxSetReadOnlyRecursive(mPnl, True);
    CkeckBoxClick(mFrm);
    TAction(mSite.FindComponent('actEdit1')).Enabled:= True;
    TAction(mSite.FindComponent('actSave1')).Visible:= False;
    TAction(mSite.FindComponent('actCancel1')).Visible:= False;
    SaveData(mSite.BaseObjectSpace, mFrm);
  except NxShowSimpleMessage(ExceptionMessage, mSite) end;
end;

procedure actCancel1(Sender: TAction);
var mSite: TSiteForm;
    mFrm: TForm;
    mPnl: TPanel;
    s: string;
begin
  if not TestLicence(cIsVisual, s) then exit;
  try
    mSite:= Sender.Site;
    mFrm:= mSite;
    mPnl:= TPanel(mFrm.FindChildControl('pnConfig'));
    NxSetReadOnlyRecursive(mPnl, True);
    CkeckBoxClick(mFrm);
    TAction(mSite.FindComponent('actEdit1')).Enabled:= True;
    TAction(mSite.FindComponent('actSave1')).Visible:= False;
    TAction(mSite.FindComponent('actCancel1')).Visible:= False;
    LoadData(mSite.BaseObjectSpace, mFrm);
  except NxShowSimpleMessage(ExceptionMessage, mSite) end;
end;

procedure pgcDataViewsChanging(Sender: TPageControl; var AllowChange: Boolean);
var mSite: TSiteForm;
    mFrm: TForm;
begin
  try
    mSite:= Sender.Site;
    mFrm:= mSite;
    if not TAction(mSite.FindComponent('actEdit1')).Enabled then
    begin
      case NxMessageBox(Application.Title, resSaveBeforeExit, mdConfirm, mdbYesNoCancel, mrYes, nil, False, mFrm) of
        mrYes: TAction(mSite.FindComponent('actSave1')).Execute;
        mrNo: TAction(mSite.FindComponent('actCancel1')).Execute;
        mrCancel: AllowChange:= False;
      end;
    end;
  except NxShowSimpleMessage(ExceptionMessage, mSite) end;
end;

{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var mControl, mControl1: TWinControl;
    mPnl: TPanel;
    mDataSource: TDataSource;
    mTabSheet: TTabSheet;
    mAct: TAction;
    i: Integer;
    mScroll: TScrollBox;
    aRes: TNxParameters;
    mDataSet: TNxObjectDataSet;
    mGrd: TDbGrid;
begin
  mControl:= TWinControl(Self.FindChildControl('pgcDataViews'));
  if mControl <> nil then
  begin
    for i:= 0 to Self.GetMainActionList.ActionCount - 1 do
      Self.GetMainActionList.Actions[i].Category:= 'DISABLE';
    TPageControl(mControl).OnChanging:= @pgcDataViewsChanging;
    mTabSheet:= TTabSheet.Create(mControl);
    mTabSheet.Caption:= resSettingsPage;
    mTabSheet.Name:= 'tabConfig';
    mTabSheet.PageControl:= TPageControl(mControl);

    mPnl:= TPanel.Create(mTabSheet);
    mPnl.Parent:= mTabSheet;
    mPnl.Align:= alClient;
    mPnl.Name:= 'pnConfig';
    mPnl.BevelInner:= bvNone;
    mPnl.BevelOuter:= bvNone;
    mPnl.Caption:= '';

    mScroll:= TScrollBox.Create(mPnl);
    mScroll.Parent:= mPnl;
    mScroll.Align:= alClient;

{
    mTabSheet:= TTabSheet.Create(mControl);
    mTabSheet.Caption:= resSettingsTemplateVariable;
    mTabSheet.Name:= 'tabComfigVariables';
    mTabSheet.PageControl:= TPageControl(mControl);
    mDataSet:= TNxObjectDataSet.Create(mTabSheet);
    mDataSource:= TDataSource.Create(mTabSheet);
    mDataSource.DataSet:= mDataSet;
    mDataSet.ObjectSpace:= Self.BaseObjectSpace;
    mDataSet.BusinessObjectCLSID:= 'EBMVDPYJVQF4N0LBLWYT52EA1O';
    mDataSet.ForcedRefresh:= true;
    mDataSet.Open;
    
    mGrd:= TDBGrid.Create(mTabSheet);
    mGrd.Parent:= mTabSheet;
    mGrd.Align:= alClient;
    mGrd.DataSource:= mDataSource;
    with mGrd.Columns.add do
    begin
      FieldName:= 'Name';
      Title.Caption:= resVariable;
    end;
    with mGrd.Columns.add do
    begin
      FieldName:= 'X_AutoProcDocuExpression';
      Title.Caption:= Copy(resExpression, 1, Length(resExpression) - 1);
      ButtonStyle:= cbsEllipsis;
      Width:= 150;
    end;
}

    AddControl(Self, mScroll);
    NxSetReadOnlyRecursive(mPnl, True);
    mAct:= Self.GetNewAction;
    mAct.Name:= 'actEdit1';
    mAct.Caption:= resActEdit; //'Opravit';
    mAct.Category:= 'tabList,tabConfig';
    mAct.ShortCut:= TextToShortCut('F4');
    mAct.OnExecute:= @actEdit1;

    mAct:= Self.GetNewAction;
    mAct.KeepApart:= True;
    mAct.Name:= 'actSave1';
    mAct.Caption:= resActSave; //'Uložit';
    mAct.Category:= 'tabList,tabConfig';
    mAct.Visible:= False;
    mAct.OnExecute:= @actSave1;

    mAct:= Self.GetNewAction;
    mAct.KeepApart:= True;
    mAct.Name:= 'actCancel1';
    mAct.Caption:= resActCancel; //'Zrušit změny';
    mAct.Category:= 'tabList,tabConfig';
    mAct.Visible:= False;
    mAct.OnExecute:= @actCancel1;

    mControl1:= TWinControl(Self.FindChildControl('tabDetail'));
    if Assigned(mControl1) then
      TTabSheet(mControl1).TabVisible:= False;
  end;
end;

{
Vyvolává se po provedení metody Show na dané agendě. Tato událost se volá i při přepínání agend.
}
procedure _FormActivate_PostHook(Self: TSiteForm);
var mControl: TWinControl;
begin
  mControl:= TWinControl(Self.FindChildControl('tabList'));
  if Assigned(mControl) then
    if TTabSheet(mControl).TabVisible then
      TTabSheet(mControl).TabVisible:= False;
  TPageControl(Self.FindChildControl('pgcDataViews')).ActivePage:=
    TTabSheet(Self.FindChildControl('tabConfig'));
end;


begin
end.