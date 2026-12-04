uses 'eu.abra.vpo.reklamace2.fce';

Procedure InsertReclamation(sender:Tcomponent);
var
 mSite:TsiteForm;
 mCurrentBO, mNewBO, mFirmOfficeBO, mActivityBO:TNxCustomBusinessObject;
 mFirm_ID, mFirmOffice_ID, mFirmName, mFirmStreet, mFirmCity, mFirmPhone, mFirmEmail:String;
 mFOName, mFOStreet, mFOcity, mFOPhone, mFOEmail, mDescription, mCode, mNewBO_ID, mZpusob, mZpusobDescription, mContactPerson:String;
 mFOSync:Boolean;
 mOS:TNxCustomObjectSpace;
 mStringList:TStringList;
begin
  mFOSync:=True;
  msite:=TComponent(sender).BusRollSite;
  mCurrentBO:=TBusRollSiteForm(mSite).CurrentObject;
  mOS:=mCurrentBO.ObjectSpace;
  mNewBO_ID:='';
  Try
   if not(NxIsEmptyOID(mCurrentBO.GetFieldValueAsString('X_FirmOffice_ID'))) then begin
    mFirmOfficeBO:=mOS.CreateObject(Class_FirmOffice);
    mFirmOfficeBO.Load(mCurrentBO.GetFieldValueAsString('X_FirmOffice_ID'),nil);
    mFOName:=mFirmOfficeBO.GetFieldValueAsString('Name');
    mFOcity:=mFirmOfficeBO.GetFieldValueAsString('Address_ID.City');
    mFOStreet:=mFirmOfficeBO.GetFieldValueAsString('Address_ID.Street');
    mFOPhone:=mFirmOfficeBO.GetFieldValueAsString('Address_ID.PhoneNumber1');
    mFOEmail:=mFirmOfficeBO.GetFieldValueAsString('Address_ID.Email');
    mFOSync:=mFirmOfficeBO.GetFieldValueAsBoolean('SynchronizeAddress');
   end;
   mCode:=scrGetCode(mOS,mCurrentBO.GetFieldValueAsString('Code')+'Y');
   mFirmName:=mCurrentBO.GetFieldValueAsString('Firm_ID.Name');
   mFirmStreet:=mCurrentBO.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Street');
   mFirmCity:=mCurrentBO.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.City');
   mFirmPhone:=mCurrentBO.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.PhoneNumber1');
   mFirmEmail:=mCurrentBO.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Email');

   if mRecDialog( msite, mFirmName, mFirmStreet, mFirmCity, mFirmPhone, mFirmEmail, mFOName, mFOStreet, mFOcity, mFOPhone, mFOEmail, mDescription, mCode, mFOSync, mZpusob, mZpusobDescription, mContactPerson) then  begin
      mNewBO:=mOS.CreateObject(Class_BusOrder);
      mNewBO.New;
      mNewBO.SetFieldValueAsString('Code',mCode);
      mNewBO.SetFieldValueAsString('Name',mCurrentBO.GetFieldValueAsString('Name'));
      mNewBo.SetFieldValueAsString('Parent_ID',mCurrentBO.OID);
      mNewBO.SetFieldValueAsString('Firm_ID',mCurrentBO.GetFieldValueAsString('Firm_ID'));
      mnewbo.SetFieldValueAsString('X_FirmOffice_ID',mCurrentBO.GetFieldValueAsString('X_FirmOffice_ID'));
      mNewBO.SetFieldValueAsString('Division_ID',mCurrentBO.GetFieldValueAsString('Division_ID'));

     mNewBO.save;
     mNewBO_ID:=mnewbo.OID;
     //mNewBO.Free;
   end;
     if not(NxIsEmptyOID(mNewBO_ID)) then begin
        mActivityBO:=mOS.CreateObject(Class_CRMActivity);
        mActivityBO.New;
        mActivityBO.Prefill;
        mActivityBO.SetFieldValueAsString('SolverRole_ID','1800000101');
        mActivityBO.SetFieldValueAsString('Firm_ID',mNewBO.GetFieldValueAsString('Firm_ID'));
        mActivityBO.SetFieldValueAsString('BusOrder_ID',mNewBO_ID);
        mActivityBO.SetFieldValueAsString('Division_ID','9100000101');
        mActivityBO.SetFieldValueAsString('Subject',mNewBO.GetFieldValueAsString('Code')+' '+mFOcity);
        mActivityBO.SetFieldValueAsString('ActivityType_ID','1100000101');
        mActivityBO.SetFieldValueAsString('ActivityArea_ID','1000000101');
        mActivityBO.SetFieldValueAsString('ActQueue_ID','1100000101');
        mActivityBO.SetFieldValueAsString('Description',mDescription);
        mActivityBO.SetFieldValueAsString('X_kontaktosoba',mContactPerson);
        mActivityBO.SetFieldValueAsString('U_zpusob',mZpusob);
        mActivityBO.SetFieldValueAsString('U_zpusobpopis',mZpusobDescription);




        mActivityBO.Save;
        if NxMessageBox('Dotaz', 'Založil jsem reklamaci '+mActivitybo.DisplayName+'. Chcete ji vytisknout?', mdConfirm, mdbYesNo, 0, 0, False, msite)=mrYes then begin

            mStringList:=TStringList.Create;
            mStringList.Add(mActivityBO.OID);
            CFxReportManager.PrintByIDs(msite.SiteContext,mStringList,'YAQO3JZE02Y4L1PJGSXVJE41A4','2G50000101',rtoPreview,pekPDF,'','');
            mStringList.Free;
       end;
        mActivityBO.Free;
        mNewBO.Free;
     end;
  finally

   TBusRollSiteForm(mSite).RefreshData;
  end;
end;

function mRecDialog(var aSite:TSiteForm; var aFirmName, aFirmStreet, aFirmCity, aFirmPhone, aFirmEmail, aFOName, aFOStreet, aFOcity, aFOPhone, aFOEmail, aDescription, aCode:String;
                    var aFOSync:Boolean; var aZpusob,aZpusobDescription,aContactPerson:string):Boolean;
Var
 mForm:TForm;
 mLabel: Tlabel;
 mEd1, mEd2, mEd3, mEd4, mEd5, mEd6, mEd7:TEdit;
 mEd12, mEd13, mEd14, mEd15, mEd16, mEd17, mEd18 :TEdit;
 mMed6: TMemo;
 mResult:integer;
 mButOk, mButCancel : TButton;
 aReadOnly:Boolean;
 mlist:TStringList;
 cbZpusob:TComboBox;
begin
    mlist:=TStringList.Create;
    mlist.Add('Oprava výrobku');
    mlist.Add('Dodání nového výrobku');
    mlist.Add('Jiný způsob vyřízení reklamace');

    aFOSync:=True; //natvrdo nastavení na readonly
    aReadOnly:=True; //nastavení chlívku na readonly
    Result:=False;
    mForm:= TForm.Create(aSite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Parent:=nil;
    mForm.Width:= 720;
    mForm.Height:= 520;
    mForm.Caption := 'Zadejte údaje pro reklamaci';
    mForm.Position := poScreenCenter;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Kód zakázky:';
    mLabel.Top := 17;
    mLabel.Left := 17;
    mLabel.Height := 13;

    med1 := TEdit.Create(mForm);
    mEd1.Parent := mForm;
    mEd1.Top := 17;
    med1.Left:= 117;
    med1.Text:=aCode;
    med1.ReadOnly:= True;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Firma:';
    mLabel.Top := 42;
    mLabel.Left := 17;
    mLabel.Height := 13;

    med2 := TEdit.Create(mForm);
    mEd2.Parent := mForm;
    mEd2.Top := 42;
    med2.Left:= 117;
    med2.Width:= 200;
    med2.Text := aFirmName;
    med2.ReadOnly := aReadOnly;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Ulice:';
    mLabel.Top := 67;
    mLabel.Left := 17;
    mLabel.Height := 13;

    med3 := TEdit.Create(mForm);
    mEd3.Parent := mForm;
    mEd3.Top := 67;
    med3.Left:= 117;
    med3.Width:= 200;
    med3.Text := aFirmStreet;
    med3.ReadOnly := aReadOnly;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Město:';
    mLabel.Top := 92;
    mLabel.Left := 17;
    mLabel.Height := 13;

    med4 := TEdit.Create(mForm);
    mEd4.Parent := mForm;
    mEd4.Top := 92;
    med4.Left:= 117;
    med4.Width:= 200;
    med4.Text := aFirmCity;
    med4.ReadOnly := aReadOnly;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Telefon:';
    mLabel.Top := 117;
    mLabel.Left := 17;
    mLabel.Height := 13;

    med5 := TEdit.Create(mForm);
    mEd5.Parent := mForm;
    mEd5.Top := 117;
    med5.Left:= 117;
    med5.Width:= 200;
    med5.Text := aFirmPhone;
    med5.ReadOnly := aReadOnly;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Email:';
    mLabel.Top := 142;
    mLabel.Left := 17;
    mLabel.Height := 13;

    med6 := TEdit.Create(mForm);
    mEd6.Parent := mForm;
    mEd6.Top := 142;
    med6.Left:= 117;
    med6.Width:= 200;
    med6.Text := aFirmEmail;
    med6.ReadOnly := aReadOnly;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Provozovna:';
    mLabel.Top := 42;
    mLabel.Left := 357;
    mLabel.Height := 13;

    med12 := TEdit.Create(mForm);
    mEd12.Parent := mForm;
    mEd12.Top := 42;
    med12.Left:= 437;
    med12.Width:= 200;
    med12.Text := aFOName;
    med12.ReadOnly:= aFOSync;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Ulice:';
    mLabel.Top := 67;
    mLabel.Left := 357;
    mLabel.Height := 13;

    med13 := TEdit.Create(mForm);
    mEd13.Parent := mForm;
    mEd13.Top := 67;
    med13.Left:= 437;
    med13.Width:= 200;
    med13.Text := aFOStreet;
    med13.ReadOnly:= aFOSync;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Město:';
    mLabel.Top := 92;
    mLabel.Left := 357;
    mLabel.Height := 13;

    med14 := TEdit.Create(mForm);
    mEd14.Parent := mForm;
    mEd14.Top := 92;
    med14.Left:= 437;
    med14.Width:= 200;
    med14.Text := aFOCity;
    med14.ReadOnly:= aFOSync;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Telefon:';
    mLabel.Top := 117;
    mLabel.Left := 357;
    mLabel.Height := 13;

    med15 := TEdit.Create(mForm);
    mEd15.Parent := mForm;
    mEd15.Top := 117;
    med15.Left:= 437;
    med15.Width:= 200;
    med15.Text := aFOPhone;
    med15.ReadOnly:= aFOSync;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Email:';
    mLabel.Top := 142;
    mLabel.Left := 357;
    mLabel.Height := 13;

    med16 := TEdit.Create(mForm);
    mEd16.Parent := mForm;
    mEd16.Top := 142;
    med16.Left:= 437;
    med16.Width:= 200;
    med16.Text := aFOEmail;
    med16.ReadOnly:= aFOSync;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Předmět reklamace:';
    mLabel.Top := 167;
    mLabel.Left := 17;
    mLabel.Height := 13;

    mMEd6 := TMemo.Create(mForm);
    mMEd6.Left := 117;
    mMEd6.Top := 167;
    mMEd6.Width := 480;
    mMed6.Height:= 170;
    mMEd6.Text := '';
    mMEd6.Parent := mForm;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Způsob reklamace:';
    mLabel.Top := 340;
    mLabel.Left := 17;
    mLabel.Height := 13;

    cbZpusob := TComboBox.Create(mForm);
    cbZpusob.Left := 117;
    cbZpusob.Top := 340;
    cbZpusob.Width := 250;
    cbZpusob.Text := '';
    mForm.InsertControl(cbZpusob);
    cbZpusob.Items:=mlist;
    if cbZpusob.Items.Count >= 0 then begin
       cbZpusob.ItemIndex := 0;
    end;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Kont. osoba:';
    mLabel.Top := 390;
    mLabel.Left := 17;
    mLabel.Height := 13;

    med18 := TEdit.Create(mForm);
    mEd18.Parent := mForm;
    mEd18.Top := 390;
    med18.Left:= 117;
    med18.Width:= 480;
    med18.Text := '';

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Popis reklamace:';
    mLabel.Top := 365;
    mLabel.Left := 17;
    mLabel.Height := 13;

    med17 := TEdit.Create(mForm);
    mEd17.Parent := mForm;
    mEd17.Top := 365;
    med17.Left:= 117;
    med17.Width:= 480;
    med17.Text := '';

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'Ok';
    mButOk.Top := 449;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Cancel';
    mButCancel.Top := 449;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(asite);
   // if mButCancel.OnC
    if mResult = 1 then begin
      aDescription:=mMed6.Text;
      aZpusob:=cbZpusob.Text;
      aZpusobDescription:=med17.Text;
      aContactPerson:=med18.Text;
      Result:=True;
    end;

end;


begin
end.