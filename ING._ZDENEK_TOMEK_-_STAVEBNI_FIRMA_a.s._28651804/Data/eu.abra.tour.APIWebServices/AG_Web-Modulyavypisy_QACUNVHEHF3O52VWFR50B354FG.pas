uses 'eu.abra.tour.APIWebServices.WebLib',
     'eu.abra.tour.APIWebServices.Const';

const
  cPageCaption = 'Konfigurace';
  cSaveBeforeExit = 'Uložit změny?';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mSepAction : TSeparatorAction;

begin
  mSepAction := Self.GetNewSeparatorAction()  ;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Export';
  mAction.Hint := 'Export označených výpisů a jejich objektů včetně vlastněných podobjektů, mimo DYNSQL';
  mAction.Category := ' tabList';
  mAction.OnExecute := @XMLExportSelectedModules;

  mAction := Self.GetNewAction;
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import';
  mAction.Hint := 'Import dat ze souboru XML, update a insert metody, odstraneni puvodnich udaju je na uzivateli.';
  mAction.Category := ' tabList';
  mAction.OnExecute := @XMLImport;

  mAction := Self.GetNewAction;
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Test';
  mAction.Hint := 'Test UPDATE request';
  mAction.Category := ' tabList';
  mAction.OnExecute := @TestEdit;

end;


procedure TestEdit(Sender :TComponent);
var mTExt : string;

begin
  mText :='';
  if InputQuery('XML update pro '+Sender.BusRollSite.CurrentObject.GetFieldValueAsString('X_FieldName')+' :',
      '<?xml version="1.0" encoding="UTF-8"?><request><data><'+
      Sender.BusRollSite.CurrentObject.GetFieldValueAsString('X_FieldName')+'>'+
      '</'+Sender.BusRollSite.CurrentObject.GetFieldValueAsString('X_FieldName')+'></data></request>',
      mText, Sender.Site)
  then
    Sender.Site.ShowEditorSite(
      HelperPost(Sender.Site.BaseObjectSpace,
      'data',Sender.BusRollSite.CurrentObject.GetFieldValueAsString('X_FieldName'),'update','', mText), false);
end;



procedure actEdit1(Sender: TBasicAction);
var mSite: TSiteForm;
    mFrm: TForm;
    mPnl: TPanel;
begin
  try
    mSite:= TComponent(Sender).Site;

    mPnl:= TPanel(mSite.FindChildControl( 'pnPreview'));
    NxSetReadOnlyRecursive(mPnl, False);

    TBasicAction(mSite.FindComponent('actEdit1')).Enabled:= False;
    TBasicAction(mSite.FindComponent('actSave1')).Visible:= True;
    TBasicAction(mSite.FindComponent('actCancel1')).Visible:= True;
  except end;
end;



procedure actSQL1(Sender: TBasicAction);
var mSite: TSiteForm;
    mFrm: TForm;
    mPnl: TPanel;
begin
  try
    mSite:= TComponent(Sender).Site;

  except end;
end;


procedure actSave1(Sender: TBasicAction);
var mSite: TSiteForm;
    mPnl: TPanel;
begin
    mSite:= TComponent(Sender).Site;

      mPnl:= TPanel(mSite.FindChildControl( 'pnPreview'));
      NxSetReadOnlyRecursive(mPnl, True);

      TBasicAction(mSite.FindComponent('actEdit1')).Enabled:= True;
      TBasicAction(mSite.FindComponent('actSave1')).Visible:= False;
      TBasicAction(mSite.FindComponent('actCancel1')).Visible:= False;


      SetDataToStorage(msite.BaseObjectSpace, 'EmailAccount', GetIDFromRollComboEdit(mSite, 'EmailAccount'));
      SetDataToStorage(msite.BaseObjectSpace, 'WebURL', GetTextFromEdit(mSite, 'WebURL'));
      SetDataToStorage(msite.BaseObjectSpace, 'UserLogin', GetTextFromEdit(mSite, 'UserLogin'));
      SetDataToStorage(msite.BaseObjectSpace, 'UserPass', GetTextFromEdit(mSite, 'UserPass'));
      SetDataToStorage(msite.BaseObjectSpace, 'WarnRecipient', GetTextFromEdit(mSite, 'WarnRecipient'));

      SetDataToStorage(msite.BaseObjectSpace, 'DocQueueForOrder', GetIDFromRollComboEdit(mSite, 'DocQueueForOrder'));
      SetDataToStorage(msite.BaseObjectSpace, 'DocumentCategory', GetIDFromRollComboEdit(mSite, 'DocumentCategory'));
      SetDataToStorage(msite.BaseObjectSpace, 'EmailTemplate', GetTextFromMemo(mSite, 'EmailTemplate'));


end;

procedure actCancel1(Sender: TBasicAction);
var mSite: TSiteForm;
    mPnl: TPanel;
begin
    mSite:= TComponent(Sender).Site;

    mPnl:= TPanel(mSite.FindChildControl( 'pnPreview'));
    NxSetReadOnlyRecursive(mPnl, True);
    TBasicAction(mSite.FindComponent('actEdit1')).Enabled:= True;
    TBasicAction(mSite.FindComponent('actSave1')).Visible:= False;
    TBasicAction(mSite.FindComponent('actCancel1')).Visible:= False;

    SetIDToRollComboEdit(mSite, 'EmailAccount', GetDataFromStorage(msite.BaseObjectSpace, 'EmailAccount', '0000000000'));
    SetTextToEdit(mSite, 'WebURL', GetDataFromStorage(msite.BaseObjectSpace, 'WebURL', ''));
    SetTextToEdit(mSite, 'UserLogin', GetDataFromStorage(msite.BaseObjectSpace, 'UserLogin', ''));
    SetTextToEdit(mSite, 'UserPass', GetDataFromStorage(msite.BaseObjectSpace, 'UserPass', ''));
    SetTextToEdit(mSite, 'WarnRecipient', GetDataFromStorage(msite.BaseObjectSpace, 'WarnRecipient', ''));
    SetIDToRollComboEdit(mSite, 'DocQueueForOrder', GetDataFromStorage(msite.BaseObjectSpace, 'DocQueueForOrder', '0000000000'));
    SetIDToRollComboEdit(mSite, 'DocumentCategory', GetDataFromStorage(msite.BaseObjectSpace, 'DocumentCategory', '0000000000'));
    SetTextToMemo(mSite, 'EmailTemplate', GetDataFromStorage(msite.BaseObjectSpace, 'EmailTemplate', ''));
end;

procedure pgcDataViewsChanging(Sender: TObject; var AllowChange: Boolean);
var mSite: TSiteForm;

begin
  try
    mSite:= TComponent(Sender).Site;
    if not TBasicAction(mSite.FindComponent('actEdit1')).Enabled then
    begin
      case NxMessageBox(Application.Title, cSaveBeforeExit, mdConfirm, mdbYesNoCancel, mrYes, nil, False, mSite) of
        mrYes: TBasicAction(mSite.FindComponent('actSave1')).Execute;
        mrNo: TBasicAction(mSite.FindComponent('actCancel1')).Execute;
        mrCancel: AllowChange:= False;
      end;
    end;
  except ShowMessage(ExceptionMessage) end;
end;

procedure AddControl(aSite: TSiteForm; aPnl: TPanel);
var mEdit : TEdit;
begin
    CreateRollComboEdit('EmailAccount', 'Mailový účet:', 'GKH5VV0IGKLOTAGKVJTPDM4JMK', 'AccountName', 'AccountAddress',
      GetDataFromStorage(asite.BaseObjectSpace, 'EmailAccount', '0000000000'), 10, 10, 600, 120, 310, aPnl);

    CreateEdit('WebURL', 'WWW schvalování :',
      GetDataFromStorage(asite.BaseObjectSpace, 'WebURL', ''), 10, 40, 600, 120,aPnl);

    CreateEdit('UserLogin', 'Uživatel :',
      GetDataFromStorage(asite.BaseObjectSpace, 'UserLogin', ''),       10, 70, 600, 120,aPnl);

    CreateEdit('UserPass', 'Heslo :',
      GetDataFromStorage(asite.BaseObjectSpace, 'UserPass', ''),       10, 100, 600, 120,aPnl);

    CreateEdit('WebMod', 'Web modulů :',
      IntToStr(GetLicence(cLicWebModul,0)),       10, 130, 600, 120,aPnl);

    CreateEdit('WarnRecipient', 'Varovný email :',
          GetDataFromStorage(asite.BaseObjectSpace, 'WarnRecipient', ''),       10,190, 600, 120,aPnl);

    CreateRollComboEdit('DocQueueForOrder', 'Řada objednávek :', 'W2XNBCJK3ZD13ACL03KIU0CLP4', 'Code', 'Name',
          GetDataFromStorage(asite.BaseObjectSpace, 'DocQueueForOrder', '0000000000'), 10, 220, 600, 120, 310, aPnl);

    CreateRollComboEdit('DocumentCategory', 'Kategorie přílohy :', 'UMEAYYJR3ITOVFVMJWXXNE5CRC', 'Code', 'Name',
          GetDataFromStorage(asite.BaseObjectSpace, 'DocumentCategory', '0000000000'), 10, 250, 600, 120, 310, aPnl);

    CreateMemo('EmailTemplate', 'Šablona emailu :',
          GetDataFromStorage(asite.BaseObjectSpace, 'EmailTemplate', '') ,10, 280, 800, 120,500, aPnl);



end;



{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var mControl: TWinControl;
    mPnl: TPanel;
    mDataSource: TDataSource;
    mTabSheet: TTabSheet;
    mAct: TBasicAction;
begin
  mControl:=TWinControl( Self.FindChildControl( 'pgcDataViews'));
  if mControl <> nil then begin
    TPageControl(mControl).OnChanging:= @pgcDataViewsChanging;

    mTabSheet:= TTabSheet.Create(mControl);
    mTabSheet.Caption:= cPageCaption;
    mTabSheet.Name:= 'tabConfig';
    mTabSheet.PageControl:= TPageControl(mControl);

    mPnl:= TPanel.Create(mTabSheet);
    mPnl.Parent:= mTabSheet;
    mPnl.Align:= alClient;
    mPnl.Name:= 'pnPreview';
    mPnl.Caption:= '';

    AddControl(Self, mPnl);

    NxSetReadOnlyRecursive(mPnl, True);

    mAct:= Self.GetNewAction;
    mAct.Name:= 'actEdit1';
    mAct.Caption:= 'Opravit';
    mAct.Category:= 'tabConfig';
    mAct.OnExecute:= @actEdit1;

    mAct:= Self.GetNewAction;
    mAct.KeepApart:= True;
    mAct.Name:= 'actSave1';
    mAct.Caption:= 'Uložit';
    mAct.Category:= 'tabConfig';
    mAct.Visible:= False;
    mAct.OnExecute:= @actSave1;

    mAct:= Self.GetNewAction;
    mAct.KeepApart:= True;
    mAct.Name:= 'actCancel1';
    mAct.Caption:= 'Zrušit změny';
    mAct.Category:= 'tabConfig';
    mAct.Visible:= False;
    mAct.OnExecute:= @actCancel1;
  end;
end;




begin
end.