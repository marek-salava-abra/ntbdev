uses 'eu.abra.rone_automaticka_fakturace.Constants',
     'eu.abra.rone_automaticka_fakturace.Images',
     'eu.abra.rone_automaticka_fakturace.uScFuncOS';

const
  cWizardModeSelect = 1;
  cWizardModeProgress = 2;

procedure UpdateSettings(aSite: TSiteForm; aForm: TForm;);
var mPrintCount, mEmailCount, mPrintAllCount: Integer;
    mS, mRepID, mExpID, mAllRepID: string;
    mType: Byte;
begin
  mS:= TLabel(aForm.FindChildControl('lblPrint')).Caption;
  mPrintCount:= StrToInt(Copy(mS, 1, Pos(' ', mS) - 1));
  mS:= TLabel(aForm.FindChildControl('lblEmail')).Caption;
  mEmailCount:= StrToInt(Copy(mS, 1, Pos(' ', mS) - 1));

  mType:= StrToInt(TLabel(aForm.FindChildControl('lblDocumentType')).Caption);
  case mType of
    cProcessII:
      begin
        mAllRepID:= GetValueFromStorageOS(cABillingReportAll_ID, aSite.BaseObjectSpace, '');
        mRepID:= GetValueFromStorageOS(cABillingReport_ID, aSite.BaseObjectSpace, '');
        mExpID:= GetValueFromStorageOS(cABillingExport_ID, aSite.BaseObjectSpace, '');
      end;
    cProcessIDI:
      begin
        mAllRepID:= GetValueFromStorageOS(cABillingIDIReportAll_ID, aSite.BaseObjectSpace, '');
        mRepID:= GetValueFromStorageOS(cABillingIDIReport_ID, aSite.BaseObjectSpace, '');
        mExpID:= GetValueFromStorageOS(cABillingIDIExport_ID, aSite.BaseObjectSpace, '');
      end;
    else RaiseException(cBadType);
  end;

  if NxIsEmptyOID(mRepID) then
  begin
    TCheckBox(aForm.FindChildControl('chkPrint')).Checked:= False;
    TCheckBox(aForm.FindChildControl('chkPrint')).Enabled:= False;
  end else
    TCheckBox(aForm.FindChildControl('chkPrint')).Enabled:= mPrintCount > 0;
  if NxIsEmptyOID(mExpID) then
  begin
    TCheckBox(aForm.FindChildControl('chkEmail')).Checked:= False;
    TCheckBox(aForm.FindChildControl('chkEmail')).Enabled:= False;
  end else
    TCheckBox(aForm.FindChildControl('chkEmail')).Enabled:= mEmailCount > 0;
  if NxIsEmptyOID(mAllRepID) then
  begin
    TCheckBox(aForm.FindChildControl('chkPrintAll')).Checked:= False;
    TCheckBox(aForm.FindChildControl('chkPrintAll')).Enabled:= False;
  end else
  begin
    mPrintAllCount:= 0;
    if TCheckBox(aForm.FindChildControl('chkPrint')).Checked then
      mPrintAllCount:= mPrintCount;
    if GetValueFromStorageOS(cABillingPrintAllOnlyForPrint, aSite.BaseObjectSpace, '') <> 'A' then
      if TCheckBox(aForm.FindChildControl('chkEmail')).Checked then
        mPrintAllCount:= mPrintAllCount + mEmailCount;
    TCheckBox(aForm.FindChildControl('chkPrintAll')).Enabled:= mPrintAllCount > 0;
    if GetValueFromStorageOS(cABillingPrintAllOnlyForPrint, aSite.BaseObjectSpace, '') = 'A' then
      TCheckBox(aForm.FindChildControl('chkPrintAll')).Caption:= resWizardPrintAll + resWizardPrintAllAdd else
      TCheckBox(aForm.FindChildControl('chkPrintAll')).Caption:= resWizardPrintAll;
    TLabel(aForm.FindChildControl('lblPrintAll')).Caption:= IntToStr(mPrintAllCount) + ' ks'
  end;
  
  TButton(aForm.FindChildControl('btnNext')).Enabled:=
    (TCheckBox(aForm.FindChildControl('chkPrint')).Checked and
     TCheckBox(aForm.FindChildControl('chkPrint')).Enabled) or
    (TCheckBox(aForm.FindChildControl('chkEmail')).Checked and
     TCheckBox(aForm.FindChildControl('chkEmail')).Enabled);
  
  TLabel(aForm.FindChildControl('lblPrintAll')).Enabled:=
    TCheckBox(aForm.FindChildControl('chkPrintAll')).Enabled;
  TButton(aForm.FindChildControl('btnSelectCert')).Enabled:=
    TCheckBox(aForm.FindChildControl('chkEmail')).Enabled and
    TCheckBox(aForm.FindChildControl('chkEmail')).Checked;

  TLabel(aForm.FindChildControl('lblSelectedCert')).Caption:=
    GetCertificateDisplayName(aSite.SiteContext,
      TLabel(aForm.FindChildControl('lblStoreName')).Caption,
      TLabel(aForm.FindChildControl('lblSelectCertificate')).Caption);
  TLabel(aForm.FindChildControl('lblSelectedCert')).Enabled:=
    TButton(aForm.FindChildControl('btnSelectCert')).Enabled;
  TLabel(aForm.FindChildControl('lblSelectCert')).Enabled:=
    TButton(aForm.FindChildControl('btnSelectCert')).Enabled;
end;

procedure btnSettingsClick(Sender: TButton);
var mSite: TSiteForm;
begin
  mSite:= Sender.Site;
  TForm(Sender.GetParentForm()).FormStyle:= fsNormal;
  NxShowSite('5XOXR1PS5OAOR0NCB1MKDXURCO',  NxCreateContext(mSite.BaseObjectSpace), nil, nil,0, False, '');
  TForm(Sender.GetParentForm()).FormStyle:= fsStayOnTop;
  UpdateSettings(mSite, TForm(Sender.GetParentForm()));
end;

procedure btnSettingsReportsClick(Sender: TButton);
var mSite: TSiteForm;
begin
  mSite:= Sender.Site;
  TForm(Sender.GetParentForm()).FormStyle:= fsNormal;
  NxShowSite('KA4H2HT5GEY4VBDAWWCQS0GAMW',  NxCreateContext(mSite.BaseObjectSpace), nil, nil,0, False, '');
  TForm(Sender.GetParentForm()).FormStyle:= fsStayOnTop;
end;

procedure btnSelectCertClick(Sender: TButton);
var mSite: TSiteForm;
    mStoreName: string;
    mForm: TForm;
begin
  mSite:= Sender.Site;
  mForm:= Sender.GetParentForm();
  mStoreName:= TLabel(mForm.FindChildControl('lblStoreName')).Caption;
  TForm(Sender.GetParentForm()).FormStyle:= fsNormal;
  TLabel(mForm.FindChildControl('lblSelectCertificate')).Caption:=
    SelectCertificateDlg(mSite.SiteContext, mStoreName);
  TForm(Sender.GetParentForm()).FormStyle:= fsStayOnTop;
  TLabel(mForm.FindChildControl('lblStoreName')).Caption:= mStoreName;
  UpdateSettings(mSite, TForm(mForm));

  SetValueToStorageOS(cABillingStoreName, TLabel(mForm.FindChildControl('lblStoreName')).Caption,
    mSite.BaseObjectSpace,
    NxGetActualUserID(mSite.BaseObjectSpace) + ':' + NxGetUserName + ':' + NxGetComputerName);
  SetValueToStorageOS(cABillingSelectCertificate, TLabel(mForm.FindChildControl('lblSelectCertificate')).Caption,
    mSite.BaseObjectSpace,
    NxGetActualUserID(mSite.BaseObjectSpace) + ':' + NxGetUserName + ':' + NxGetComputerName);
end;

procedure SetWizardMode(aForm: TForm; aMode: Integer);
var pnlHead,
    pnlBottom,
    mPanelShow,
    mPanelHidde: TPanel;
begin
  case aMode of
    cWizardModeSelect:
      begin
        mPanelShow:= TPanel(aForm.FindComponent('pnlEdit'));
        mPanelHidde:= TPanel(aForm.FindComponent('pnlProcess'));
      end;
    cWizardModeProgress:
      begin
        mPanelShow:= TPanel(aForm.FindComponent('pnlProcess'));
        mPanelHidde:= TPanel(aForm.FindComponent('pnlEdit'));
      end;
  end;
  pnlHead:= TPanel(aForm.FindComponent('pnlHead'));
  pnlBottom:= TPanel(aForm.FindComponent('pnlBottom'));
  mPanelHidde.Align:= alNone;
  mPanelHidde.Visible:= False;
  mPanelShow.Align:= alTop;
  mPanelShow.Visible:= True;

  TButton(aForm.FindComponent('btnCancel')).Visible:= mPanelShow.Name = 'pnlEdit';
  TButton(aForm.FindComponent('btnNext')).Visible:= mPanelShow.Name = 'pnlEdit';
  TButton(aForm.FindComponent('btnSettings')).Visible:= mPanelShow.Name = 'pnlEdit';
  TButton(aForm.FindComponent('btnSettingsReports')).Visible:= mPanelShow.Name = 'pnlEdit';
  
  aForm.ClientHeight:= pnlHead.Height + pnlBottom.Height + mPanelShow.Height;
end;

procedure cbxClick(Sender: TCheckBox);
var mSite: TSiteForm;
    mForm: TForm;
begin
  mSite:= Sender.Site;
  mForm:= Sender.GetParentForm();
  UpdateSettings(mSite, TForm(mForm));
end;

function CreateWizard(aSite: TSiteForm; aPrintCount, aEmailCount: Integer; aType: Byte): TForm;
var
  Form1: TForm;
  pnlHead: TPanel;
  pnlBottom: TPanel;
  pnlButton: TPanel;
  pnlClient: TPanel;
  pnlEdit: TPanel;
  pnlProcess: TPanel;
begin
  Form1 := TForm.Create(aSite);
  pnlHead := TPanel.Create(Form1);
  pnlBottom := TPanel.Create(Form1);
  pnlButton := TPanel.Create(Form1);
  pnlClient := TPanel.Create(Form1);
  pnlEdit := TPanel.Create(Form1);
  pnlProcess := TPanel.Create(Form1);

  with Form1 do
  begin
    Name := 'Form1';
    Left := 470;
    Top := 149;
    ClientHeight := 240;
    ClientWidth := 400;
    case aType of
      cProcessII:
        Caption := resWizardFormCaption;
      cProcessIDI:
        Caption := resWizardFormIDICaption;
    end;
    Color := clBtnFace;
    Font.Color := clWindowText;
    Font.Height := -11;
    Font.Name := 'MS Sans Serif';
    Font.Style := nil;
    OldCreateOrder := False;
    PixelsPerInch := 96;
    BorderStyle := bsToolWindow;
    FormStyle:= fsStayOnTop;
  end;
    with pnlHead do
    begin
      Name := 'pnlHead';
      Caption:= '';
      Parent := Form1;
      Left := 0;
      Top := 0;
      Width := 400;
      Height := 71;
      Align := alTop;
      BevelOuter := bvNone;
      TabOrder := 0;
      PanelColor := pcWizardWhite;
    end;
      with TLabel.Create(Form1) do
      begin
        Name := 'lbllblCaption';
        Parent := pnlHead;
        Left := 10;
        Top := 5;
        Width := 131;
        Height := 16;
        case aType of
          cProcessII:
            Caption := resWizardLblCaption;
          cProcessIDI:
            Caption := resWizardLblIDICaption
        end;
        Font.Color := clWindowText;
        Font.Height := -13;
        Font.Name := 'MS Sans Serif';
        Font.Style := [fsBold];
        ParentFont := False;
        Transparent := True;
      end;
      with TLabel.Create(Form1) do
      begin
        Name := 'lblDescription';
        Parent := pnlHead;
        Left := 10;
        Top := 25;
        Width := 128;
        Height := 13;
        Caption := resWizardLblDescription;
        Font.Color := clWindowText;
        Font.Height := -11;
        Font.Name := 'MS Sans Serif';
        Font.Style := nil;
        ParentFont := False;
        Transparent := True;
      end;
    with pnlClient do
    begin
      Name := 'pnClient';
      Caption:= '';
      Parent := Form1;
      Left := 0;
      Top := 71;
      Width := 400;
      Height := 493;
      Align := alClient;
      BevelOuter := bvNone;
      TabOrder := 2;
    end;
      with TBevel.Create(Form1) do
      begin
        Name := 'bvlTop';
        Parent := pnlClient;
        Left := 0;
        Top := 0;
        Width := 400;
        Height := 5;
        Align := alTop;
        Shape := bsTopLine;
      end;
      with TBevel.Create(Form1) do
      begin
        Name := 'bvlBottom';
        Parent := pnlClient;
        Left := 0;
        Top := 488;
        Width := 400;
        Height := 5;
        Align := alBottom;
        Shape := bsTopLine;
      end;
      with pnlEdit do
      begin
        Name := 'pnlEdit';
        Parent := pnlClient;
        Left := 0;
        Top := 5;
        Width := 400;
        Height := 231;
        BevelOuter := bvNone;
        TabOrder := 0;
        Align := alNone;
        Visible:= False;
        Caption:= '';
      end;
        with TLabel.Create(Form1) do
        begin
          Name := 'lblPrint';
          Parent := pnlEdit;
          Left := 310;
          Top := 12;
          Width := 60;
          Height := 13;
          Alignment:= taRightJustify;
          Caption:= IntToStr(aPrintCount) + ' ks';
          Enabled:= aPrintCount > 0;
        end;
        with TLabel.Create(Form1) do
        begin
          Name := 'lblEmail';
          Parent := pnlEdit;
          Left := 310;
          Top := 37;
          Width := 60;
          Height := 13;
          Alignment:= taRightJustify;
          Caption:= IntToStr(aEmailCount) + ' ks';
          Enabled:= aEmailCount > 0;
        end;
        with TLabel.Create(Form1) do
        begin
          Name := 'lblPrintAll';
          Parent := pnlEdit;
          Left := 310;
          Top := 64;
          Width := 60;
          Height := 13;
          AutoSize := False;
          Caption := '';
          Alignment:= taRightJustify;
          Enabled:= (aEmailCount + aPrintCount) > 0;
        end;
        with TLabel.Create(Form1) do
        begin
          Name := 'lblSelectCert';
          Parent := pnlEdit;
          Left := 10;
          Top := 95;
          Width := 126;
          Height := 13;
          AutoSize := False;
          Caption := resSelectCert;
        end;
        with TLabel.Create(Form1) do
        begin
          Name := 'lblSelectedCert';
          AutoSize := False;
          Parent := pnlEdit;
          Left := 180;
          Top := 90;
          Width := 211;
          Height := 130;
          WordWrap:= True;
          Caption := '';
        end;
        with TLabel.Create(Form1) do
        begin
          Name := 'lblStoreName';
          Parent := pnlEdit;
          Left := 10;
          Top := 115;
          Width := 63;
          Height := 13;
          Caption := GetValueFromStorageOS(cABillingStoreName, aSite.BaseObjectSpace,
            NxGetActualUserID(aSite.BaseObjectSpace) + ':' + NxGetUserName + ':' + NxGetComputerName);;
          Visible := False;
        end;
        with TLabel.Create(Form1) do
        begin
          Name := 'lblSelectCertificate';
          Parent := pnlEdit;
          Left := 10;
          Top := 130;
          Width := 87;
          Height := 13;
          Caption := GetValueFromStorageOS(cABillingSelectCertificate, aSite.BaseObjectSpace,
            NxGetActualUserID(aSite.BaseObjectSpace) + ':' + NxGetUserName + ':' + NxGetComputerName);
          Visible := False;
        end;
        with TLabel.Create(Form1) do
        begin
          Name := 'lblDocumentType';
          Parent := pnlEdit;
          Left := 10;
          Top := 130;
          Width := 87;
          Height := 13;
          Caption := IntToStr(aType);
          Visible := False;
        end;
        with TCheckBox.Create(Form1) do
        begin
          Name := 'chkPrint';
          Parent := pnlEdit;
          Left := 10;
          Top := 10;
          Width := 296;
          Height := 17;
          Caption := resWizardPrint;
          onClick:= @cbxClick;
          TabOrder := 0;
        end;
        with TCheckBox.Create(Form1) do
        begin
          Name := 'chkEmail';
          Parent := pnlEdit;
          Left := 10;
          Top := 35;
          Width := 296;
          Height := 17;
          Caption := resWizardEmail;
          onClick:= @cbxClick;
          TabOrder := 1;
        end;
        with TCheckBox.Create(Form1) do
        begin
          Name := 'chkPrintAll';
          Parent := pnlEdit;
          Left := 10;
          Top := 60;
          Width := 296;
          Height := 25;
          Caption := resWizardPrintAll;
          TabOrder := 2;
          WordWrap := True;
        end;
        with TButton.Create(Form1) do
        begin
          Name := 'btnSelectCert';
          Parent := pnlEdit;
          Left := 155;
          Top := 90;
          Width := 20;
          Height := 20;
          Caption := '...';
          TabOrder := 3;
          onClick:= @btnSelectCertClick;
        end;
      with pnlProcess do
      begin
        Name := 'pnlProcess';
        Caption:= '';
        Parent := pnlClient;
        Left := 0;
        Top := 236;
        Width := 400;
        Height := 155;
        BevelOuter := bvNone;
        TabOrder := 1;
        Align := alNone;
        Visible:= False;
      end;
        with TLabel.Create(Form1) do
        begin
          Name := 'lblStatus';
          Parent := pnlProcess;
          Left := 10;
          Top := 10;
          Width := 81;
          Height := 13;
          Caption := resWizardStatus;
        end;
        with TImage.Create(Form1) do
        begin
          Name := 'imgProcess01';
          Parent := pnlProcess;
          Left := 5;
          Top := 30;
          Width := 16;
          Height := 16;
          Transparent := True;
        end;
        with TImage.Create(Form1) do
        begin
          Name := 'imgProcessPritnAll';
          Parent := pnlProcess;
          Left := 5;
          Top := 50;
          Width := 16;
          Height := 16;
          Transparent := True;
        end;
        with TImage.Create(Form1) do
        begin
          Name := 'imgProcess02';
          Parent := pnlProcess;
          Left := 5;
          Top := 70;
          Width := 16;
          Height := 16;
          Transparent := True;
        end;
        with TImage.Create(Form1) do
        begin
          Name := 'imgProcess03';
          Parent := pnlProcess;
          Left := 5;
          Top := 90;
          Width := 16;
          Height := 16;
          Transparent := True;
        end;
        with TImage.Create(Form1) do
        begin
          Name := 'imgProcess04';
          Parent := pnlProcess;
          Left := 5;
          Top := 110;
          Width := 16;
          Height := 16;
          Transparent := True;
        end;
        with TImage.Create(Form1) do
        begin
          Name := 'imgProcess05';
          Parent := pnlProcess;
          Left := 5;
          Top := 130;
          Width := 16;
          Height := 16;
          Transparent := True;
        end;
        with TLabel.Create(Form1) do
        begin
          Name := 'lblProcess01';
          Parent := pnlProcess;
          Left := 25;
          Top := 31;
          Width := 89;
          Height := 13;
          Caption := resWizardProcess01;
        end;
        with TLabel.Create(Form1) do
        begin
          Name := 'lblProcessPrintAll';
          Parent := pnlProcess;
          Left := 25;
          Top := 51;
          Width := 109;
          Height := 13;
          Caption := resWizardProcessPrintAll;
        end;
        with TLabel.Create(Form1) do
        begin
          Name := 'lblProcess02';
          Parent := pnlProcess;
          Left := 25;
          Top := 71;
          Width := 89;
          Height := 13;
          Caption := resWizardProcess02;
        end;
        with TLabel.Create(Form1) do
        begin
          Name := 'lblProcess03';
          Parent := pnlProcess;
          Left := 25;
          Top := 91;
          Width := 89;
          Height := 13;
          Caption := resWizardProcess03;
        end;
        with TLabel.Create(Form1) do
        begin
          Name := 'lblProcess04';
          Parent := pnlProcess;
          Left := 25;
          Top := 111;
          Width := 89;
          Height := 13;
          Caption := resWizardProcess04;
        end;
        with TLabel.Create(Form1) do
        begin
          Name := 'lblProcess05';
          Parent := pnlProcess;
          Left := 25;
          Top := 131;
          Width := 89;
          Height := 13;
          Caption := resWizardProcess05;
        end;
        with TProgressBar.Create(Form1) do
        begin
          Name := 'pb1';
          Parent := pnlProcess;
          Left := 110;
          Top := 8;
          Width := 226;
          Height := 17;
          TabOrder := 0;
        end;
    with pnlBottom do
    begin
      Name := 'pnlBottom';
      Parent := Form1;
      Left := 0;
      Top := 564;
      Width := 400;
      Height := 42;
      Align := alBottom;
      BevelOuter := bvNone;
      TabOrder := 1;
      Caption:= '';
    end;
      with TButton.Create(Form1) do
      begin
        Name := 'btnSettings';
        Parent := pnlBottom;
        Tag := 8;
        Left := 9;
        Top := 8;
        Width := 75;
        Height := 25;
        Caption := resWizardbtnSettings;
        TabOrder := 0;
        TabStop := False;
        onClick:= @btnSettingsClick;
      end;
      with TButton.Create(Form1) do
      begin
        Name := 'btnSettingsReports';
        Parent := pnlBottom;
        Tag := 9;
        Left := 90;
        Top := 8;
        Width := 110;
        Height := 25;
        Caption := resWizardbtnSettingsReports;
        TabOrder := 1;
        TabStop := False;
        onClick:= @btnSettingsReportsClick;
      end;
      with pnlButton do
      begin
        Name := 'pnlButton';
        Parent := pnlBottom;
        Left := 223;
        Top := 0;
        Width := 177;
        Height := 42;
        Align := alRight;
        BevelOuter := bvNone;
        TabOrder := 2;
        Caption:= '';
      end;
        with TButton.Create(Form1) do
        begin
          Name := 'btnNext';
          Parent := pnlButton;
          Left := 9;
          Top := 8;
          Width := 75;
          Height := 25;
          Caption := resWizardBtnNext;
          Default := True;
          ModalResult := 1;
          TabOrder := 0;
        end;
        with TButton.Create(Form1) do
        begin
          Name := 'btnCancel';
          Parent := pnlButton;
          Left := 94;
          Top := 8;
          Width := 75;
          Height := 25;
          Caption := resWizardBtnCancel;
          ModalResult := 2;
          TabOrder := 1;
        end;
{        with TButton.Create(Form1) do
        begin
          Name := 'btnCancel1111';
          Parent := pnlButton;
          Left := 0;
          Top := 0;
          Width := 75;
          Height := 25;
          Caption := 'XXXXXXXXXXX';
          OnClick:= @xxxx;
        end;}
  nxVerzion:= CFxNxRuntime.NxGetVersionString;
  try
    nxVerzionI:= StrToInt(Copy(nxVerzion, 1, 2) + Copy(nxVerzion, 4, 2) + Copy(nxVerzion, 7, 2));
  except
    nxVerzionI:= 0;
  end;
  UpdateSettings(aSite, Form1);
  Result:= Form1;
end;

{procedure xxxx(Sender: TButton);
var mF: TCustomForm;
begin
  ShowMessage(NxGetSiteAppForm(TSiteForm(GetParentForm(Sender).Owner)).Caption);
end;}

procedure ChangeImage(aForm: TForm; aName: string; aBmpName: string);
begin
  SetBitmap(TImage(aForm.FindChildControl(aName)).Picture, aBmpName);
  Application.ProcessMessages;
end;

begin
end.
