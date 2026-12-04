procedure InitSite_Hook(Self: TSiteForm);
begin
  with Self.GetNewAction do
  begin
    Name := 'ActEditFields';
    Caption := '+ Editace nepřístupných údajů';
    Hint := 'Editace adresy stavby, aj.';
    Category := 'tabDetail';
    ShowControl := True;
    ShowMenuItem := True;
    OnExecute := @EditFields;
  end;
end;

procedure EditFields(sender:TComponent);
var
 mSite:TSiteForm;
 mBO:TNxCustomBusinessObject;
 mFOBO, mFirmBO:TNxCustomBusinessObject;
 mFOStreet, mFOPostCode, mFOCity, mFOEmail, mFOPhoneNumber, mFEmail, mFPhoneNumber, mFName, mFOPhoneNumber2, mFPhoneNumber2:string;
 mBool, mBool2, mDRC:Boolean;
begin
 mSite:=TComponent(sender).BusRollSite;
 mBO:=TBusRollSiteForm(mSite).CurrentObject;
 if Assigned(mBO) then begin
   if not(NxIsEmptyOID(mbo.GetFieldValueAsString('X_firmOffice_ID'))) then begin
      mFOBO:=mbo.ObjectSpace.CreateObject(Class_FirmOffice);
      mFOBO.Load(mbo.GetFieldValueAsString('X_firmOffice_ID'),nil);
      mFOStreet:=mFOBO.GetFieldValueAsString('Address_ID.street');
      mFOCity:=mFOBO.GetFieldValueAsString('Address_ID.city');
      mFOPostCode:=mFOBO.GetFieldValueAsString('Address_ID.PostCode');
      mFOPhoneNumber:=mFOBO.GetFieldValueAsString('Address_ID.PhoneNumber1');
      mFOPhoneNumber2:=mFOBO.GetFieldValueAsString('Address_ID.PhoneNumber2');
      mFOEmail:=mFOBO.GetFieldValueAsString('Address_ID.Email');
      mBool2:=mFOBO.GetFieldValueAsBoolean('SynchronizeAddress');
      mFName:=mbo.GetFieldValueAsString('Firm_ID.Name');
      mDRC:=mBO.GetFieldValueAsBoolean('X_DRC');
      mBool:=False;
      if not(NxIsBlank(mbo.GetFieldValueAsString('Firm_ID.OrgIdentNumber'))) then mBool:=True;
      mFPhoneNumber:=mbo.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.PhoneNumber1');
      mFPhoneNumber2:=mbo.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.PhoneNumber2');
      mFEmail:=mbo.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.email');
      if GetBOData(mSite, mFOStreet, mFOPostCode, mFOCity, mFOEmail, mFOPhoneNumber, mFEmail, mFPhoneNumber, mFName, mbo.GetFieldValueAsString('Code'),mFOPhoneNumber2, mFPhoneNumber2,mBool, mBool2, mDRC) then begin
       mFOBO.SetFieldValueAsString('Address_id.Street',mFOStreet);
       mFOBO.SetFieldValueAsString('Address_id.City',mFOCity);
       mFOBO.SetFieldValueAsString('Address_id.PostCode',mFOPostCode);
       mFOBO.SetFieldValueAsString('Address_id.PhoneNumber1',mFOPhoneNumber);
       mFOBO.SetFieldValueAsString('Address_id.PhoneNumber2',mFOPhoneNumber2);
       mFOBO.SetFieldValueAsString('Address_id.Email',mFOEmail);
       if mFOBO.NeedSave then mFOBO.save;
       mFirmBO:=msite.BaseObjectSpace.CreateObject(Class_Firm);
       mFirmBO.Load(mbo.GetFieldValueAsString('Firm_ID'),nil);
       mFirmBO.SetFieldValueAsString('Name',mFName);
       mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.Email',mFEmail);
       mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.PhoneNumber1',mFPhoneNumber);
       mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.PhoneNumber2',mFPhoneNumber2);
       if mFirmBO.NeedSave then mFirmBO.save;
       mBO.SetFieldValueAsBoolean('X_DRC',mDRC);
       if mBO.needsave then mbo.save;
       TBusRollSiteForm(mSite).RefreshData;
      end;
   end;
 end;
end;


Function GetBOData(var ASite : TSiteform; var aFOStreet, aFOPostCode, aFOCity, aFOEmail, aFOPhoneNumber, aFEmail, aFPhoneNumber, aFName, aName, aFOPhoneNumber2, aFPhoneNumber2 : string;var aReadonly, aReadonly2, aDRC:Boolean):Boolean;
var
    mLabel1,mCbCCMaterialComposition: TLabel;
    mEd0, mEd1, mEd2, mEd3, mEd4, mEd5, mEd6, mEd7, mEd8, mEd9:TEdit;
    mButOk, mButCancel : TButton;
    mResult : integer;
    mForm : TForm;
    mCbSupplier: TRollComboEdit;
    mCbCcSupplier: TLabel;
    mCbMaterialComposition: TRollComboEdit;
    mMemo:TMemo;
    mBED01:TCheckBox;
begin
 if ASite <> nil then begin
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 580;
    mForm.Height:= 375;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Údaje pro změnu u zakázky '+aName;


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Firma:';
    mLabel1.Top := 10;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    med0 := TEdit.Create(mForm);
    mEd0.Parent := mForm;
    mEd0.Top := 12;
    med0.Left:= 130;
    med0.Text:=aFName;
    mEd0.Width:=400;
    med0.ReadOnly:=aReadonly;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Ulice stavby:';
    mLabel1.Top := 37;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    med1 := TEdit.Create(mForm);
    mEd1.Parent := mForm;
    mEd1.Top := 35;
    med1.Left:= 130;
    med1.Text:=aFOStreet;
    mEd1.Width:=400;
    med1.ReadOnly:=aReadonly2;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Město stavby:';
    mLabel1.Top := 62;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    med2 := TEdit.Create(mForm);
    mEd2.Parent := mForm;
    mEd2.Top := 60;
    med2.Left:= 130;
    med2.Text:=aFOCity;
    mEd2.Width:=400;
    med2.ReadOnly:=aReadonly2;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'PSČ stavby:';
    mLabel1.Top := 87;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    med3 := TEdit.Create(mForm);
    mEd3.Parent := mForm;
    mEd3.Top := 85;
    med3.Left:= 130;
    med3.Text:=aFOPostCode;
    mEd3.Width:=400;
    med3.ReadOnly:=aReadonly2;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Tel. stavby:';
    mLabel1.Top := 112;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    med4 := TEdit.Create(mForm);
    mEd4.Parent := mForm;
    mEd4.Top := 110;
    med4.Left:= 130;
    med4.Text:=aFOPhoneNumber;
    mEd4.Width:=150;
    med4.ReadOnly:=aReadonly2;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Tel. stavby 2:';
    mLabel1.Top := 137;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    med8 := TEdit.Create(mForm);
    mEd8.Parent := mForm;
    mEd8.Top := 135;
    med8.Left:= 130;
    med8.Text:=aFOPhoneNumber;
    mEd8.Width:=150;
    med8.ReadOnly:=aReadonly2;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Email stavby:';
    mLabel1.Top := 162;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    med5 := TEdit.Create(mForm);
    mEd5.Parent := mForm;
    mEd5.Top := 160;
    med5.Left:= 130;
    med5.Text:=aFOEmail;
    mEd5.Width:=400;
    med5.ReadOnly:=aReadonly2;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Email:';
    mLabel1.Top := 187;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    med6 := TEdit.Create(mForm);
    mEd6.Parent := mForm;
    mEd6.Top := 185;
    med6.Left:= 130;
    med6.Text:=aFEmail;
    mEd6.Width:=400;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Telefon:';
    mLabel1.Top := 212;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    med7 := TEdit.Create(mForm);
    mEd7.Parent := mForm;
    mEd7.Top := 210;
    med7.Left:= 130;
    med7.Text:=aFPhoneNumber;
    mEd7.Width:=400;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Telefon 2:';
    mLabel1.Top := 237;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    med9 := TEdit.Create(mForm);
    mEd9.Parent := mForm;
    mEd9.Top := 235;
    med9.Left:= 130;
    med9.Text:=aFPhoneNumber2;
    mEd9.Width:=400;

    mBEd01:= TCheckBox.Create(mForm);
    mBEd01.Left := 17;
    mBEd01.Top := 260;
    mBEd01.Caption :='PDP';
    mBEd01.Checked := aDRC;
    mBEd01.Parent := mForm;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 300;
    mButOk.Left := 152;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 300;
    mButCancel.Left := 220;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    //aresult:=mresult;
   // if mButCancel.OnC
    if mResult = 1 then

         aFName:=med0.text;
         aFEmail:=med6.Text;
         aFOEmail:=med5.Text;
         aFOPhoneNumber:=mEd4.text;
         aFOPostCode:=med3.Text;
         aFOCity:=mEd2.text;
         aFOStreet:=mEd1.text;
         aFPhoneNumber:=med7.Text;
         aDRC:=mBED01.Checked;
        Result:=true;
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;
  end;
end;


begin
end.

begin
end.