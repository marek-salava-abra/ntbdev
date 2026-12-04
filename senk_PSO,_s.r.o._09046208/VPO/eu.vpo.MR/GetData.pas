Function GetBOData(var ASite : TSiteform; var aFirm_ID, aStreet, aCity, aPostcode, aEmail, aPhoneNumber, aName, aWorkCode, aDescription : string;var aTermin:Extended):Boolean;
var
    mLabel1,mCbCCMaterialComposition: TLabel;
    mEd1, mEd2, mEd3, mEd4, mEd5, mEd6, mEd7:TEdit;
    mButOk, mButCancel : TButton;
    mResult : integer;
    mForm : TForm;
    mCbSupplier: TRollComboEdit;
    mCbCcSupplier: TLabel;
    mCbMaterialComposition: TRollComboEdit;
    mMemo:TMemo;
    mEd8:TNumEdit;
begin
 if ASite <> nil then begin
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 550;
    mForm.Height:= 490;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Údaje pro aktivitu a zakázku';


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Firma:';
    mLabel1.Top := 10;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCbCCMaterialComposition:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCCMaterialComposition.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;              FIRMA
    mCbCCMaterialComposition.Left:= 236;
    mCbCCMaterialComposition.Top:= 10;
    mCbCCMaterialComposition.Width:= 255;

    mCbMaterialComposition:= TRollComboEdit.Create(mForm);
    mCbMaterialComposition.Parent:= mForm;

    mCbMaterialComposition.ClassID:= 'O3OWQQYWYJCL3J0B01K0LEIOE0';
    mCbMaterialComposition.Complete:= True;
    mCbMaterialComposition.Prefilling:= pmNone;
    mCbMaterialComposition.TextField:= 'CODE';  // položka podle které se bude vyhledávat středisko
    mCbMaterialComposition.Top:= 10;
    mCbMaterialComposition.Left:= 100;
    mCbMaterialComposition.Width:= 108;
    mCbMaterialComposition.DataText:='';
    mCbMaterialComposition.ConnectedControl:= mCbCCMaterialComposition;
    mCbMaterialComposition.ConnectedControlField:= 'Name';

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Akce:';
    mLabel1.Top := 37;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    med1 := TEdit.Create(mForm);
    mEd1.Parent := mForm;
    mEd1.Top := 35;
    med1.Left:= 100;
    med1.Text:=aName;
    mEd1.Width:=400;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Ulice stavby:';
    mLabel1.Top := 62;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    med2 := TEdit.Create(mForm);
    mEd2.Parent := mForm;
    mEd2.Top := 60;
    med2.Left:= 100;
    med2.Text:=aStreet;
    mEd2.Width:=400;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Město stavby:';
    mLabel1.Top := 87;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    med3 := TEdit.Create(mForm);
    mEd3.Parent := mForm;
    mEd3.Top := 85;
    med3.Left:= 100;
    med3.Text:=aCity;
    mEd3.Width:=400;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'PSČ stavby:';
    mLabel1.Top := 112;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    med4 := TEdit.Create(mForm);
    mEd4.Parent := mForm;
    mEd4.Top := 110;
    med4.Left:= 100;
    med4.Text:=aPostcode;
    mEd4.Width:=150;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Telefon:';
    mLabel1.Top := 137;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    med5 := TEdit.Create(mForm);
    mEd5.Parent := mForm;
    mEd5.Top := 135;
    med5.Left:= 100;
    med5.Text:=aPhoneNumber;
    mEd5.Width:=400;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Email:';
    mLabel1.Top := 162;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    med6 := TEdit.Create(mForm);
    mEd6.Parent := mForm;
    mEd6.Top := 160;
    med6.Left:= 100;
    med6.Text:=aEmail;
    mEd6.Width:=400;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Kódy prací:';
    mLabel1.Top := 187;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    med7 := TEdit.Create(mForm);
    mEd7.Parent := mForm;
    mEd7.Top := 185;
    med7.Left:= 100;
    med7.Text:=aWorkCode;
    mEd7.Width:=400;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Termín v KT:';
    mLabel1.Top := 212;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mEd8 := TNumEdit.Create(mForm);
    mEd8.Parent:= mForm;
    mEd8.top := 212;
    mEd8.Left := 100;
    mEd8.Height := 13;
    mEd8.Width :=108;
    mEd8.DecimalPlaces :=0;


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Popis akce:';
    mLabel1.Top := 239;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mMemo := TMemo.Create(mForm);
    mMemo.Left := 100;
    mMemo.Top := 237;
    mMemo.Width := 400;
    mMemo.Height:= 170;
    mMemo.Text := '';
    mMemo.Parent := mForm;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 415;
    mButOk.Left := 152;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 415;
    mButCancel.Left := 220;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    //aresult:=mresult;
   // if mButCancel.OnC
    if mResult = 1 then

         aFirm_ID:=mCbMaterialComposition.DataText;
         aEmail:=med6.Text;
         aPhoneNumber:=med5.Text;
         aPostcode:=mEd4.text;
         aCity:=med3.Text;
         aStreet:=mEd2.text;
         aName:=mEd1.text;
         aWorkCode:=med7.Text;
         aDescription:=mMemo.Text;
         aTermin:=med8.value;
        Result:=true;
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;
  end;
end;


begin
end.