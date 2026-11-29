Function GetDataForMail(var ASite : TSiteform; var aSubject, aTo, aCCto, aInternalBody : string;var aMontazniList, aPredavaciProtokol,aZamereni, aPrehledPrvku:Boolean):Boolean;
var
    mLabel1: TLabel;
    mEd1, mEd2, mEd3:TEdit;
    mEd4: TMemo;
    mButOk, mButCancel : TButton;
    mResult : integer;
    mForm : TForm;
    mBEd01,mBEd02,mBEd03,mBEd04:TCheckBox;
begin
  Result:=False;
  if ASite <> nil then begin
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 750;
    mForm.Height:= 560;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Údaje pro odeslání emailu';


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Komu:';
    mLabel1.Top := 15;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    med1 := TEdit.Create(mForm);
    mEd1.Parent := mForm;
    mEd1.Top := 17;
    med1.Left:= 130;
    med1.Text:=aTo;
    mEd1.Width:=400;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Skrytá kopie:';
    mLabel1.Top := 50;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    med2 := TEdit.Create(mForm);
    mEd2.Parent := mForm;
    mEd2.Top := 50;
    med2.Left:= 130;
    med2.Text:=accTo;
    mEd2.Width:=400;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Předmět:';
    mLabel1.Top := 85;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;


    med3 := TEdit.Create(mForm);
    mEd3.Parent := mForm;
    mEd3.Top := 85;
    med3.Left:= 130;
    med3.Text:=aSubject;
    mEd3.Width:=400;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Doplňující text:';
    mLabel1.Top := 120;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := '(vloží do šablony)';
    mLabel1.Top := 145;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

     mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := '(MSINFO)';
    mLabel1.Top := 170;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mEd4 := TMemo.Create(mForm);
    mEd4.Left := 130;
    mEd4.Top := 120;
    mEd4.Width := 400;
    med4.Height:= 200;
    mEd4.Text := '';
    mEd4.Parent := mForm;

    mBEd01:= TCheckBox.Create(mForm);
    mBEd01.Left := 17;
    mBEd01.Top := 310;
    mBEd01.Caption :='Montážní list';
    mBEd01.Checked := aMontazniList;
    mBEd01.Parent := mForm;

    mBEd02:= TCheckBox.Create(mForm);
    mBEd02.Left := 17;
    mBEd02.Top := 335;
    mBEd02.Caption :='Předávácí protokol';
    mBEd02.Checked := aPredavaciProtokol;
    mBEd02.Parent := mForm;

    mBEd03:= TCheckBox.Create(mForm);
    mBEd03.Left := 17;
    mBEd03.Top := 360;
    mBEd03.Caption :='Zaměření';
    mBEd03.Checked := aZamereni;
    mBEd03.Parent := mForm;

    mBEd04:= TCheckBox.Create(mForm);
    mBEd04.Left := 17;
    mBEd04.Top := 385;
    mBEd04.Caption :='Přehled prvků';
    mBEd04.Checked := aPrehledPrvku;
    mBEd04.Parent := mForm;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 455;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 455;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;
    mResult := mForm.ShowModal(ASite);
    if mResult=1 then begin
         aSubject:=med3.Text;
         aCCto:=mEd2.text;
         aTo:=mEd1.text;
         aInternalBody:=mEd4.Text;
         aMontazniList:=mBEd01.Checked;
         aPredavaciProtokol:=mBEd02.Checked;
         aZamereni:=mBEd03.Checked;
         aPrehledPrvku:=mBEd04.Checked;
         Result:=True;
    end
 end;
end;

procedure SendInternalMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ABCC:String; ASubject:String; ABody:String; AAtachement:String;
     AFirm_ID:String; ADivision_ID:String; ABusOrder_ID:String; mAttachment1, mAttachment2, mAttachment3, mAttachment4, mAttachment5, mAttachment6, mAttachment7, mReplyTo:string;);
Var
  mMailBO:TNxCustomBusinessObject;
  mMRecipients:TNxCustomBusinessMonikerCollection;
  mMailRecipient:TNxCustomBusinessObject;
begin
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('EmailAccount_ID','1300000101');
     mMailBO.SetFieldValueAsString('Subject',ASubject);
     mMailbo.SetFieldValueAsInteger('SentState',1);
     mMailBO.SetFieldValueAsInteger('BodySavedAs',1);
     mMailBO.SetFieldValueAsString('Body',ABody);
     mMailBO.SetFieldValueAsString('Firm_ID',AFirm_ID);
     mMailBO.SetFieldValueAsString('Division_ID',ADivision_ID);
     mMailBO.SetFieldValueAsString('BusOrder_ID',ABusOrder_ID);
     if not(NxIsBlank(mReplyTo)) then mMailBO.SetFieldValueAsString('ReplyTo',mReplyTo);
     mMRecipients:=mMailBO.GetCollectionMonikerForFieldCode(mMailBO.GetFieldCode('Recipients'));

     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ATo);
     mMailRecipient.SetFieldValueAsInteger('EmailType',0);
     if not(acc='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ACC);
     mMailRecipient.SetFieldValueAsInteger('EmailType',1);
     end;
     if not(ABCC='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ABCC);
     mMailRecipient.SetFieldValueAsInteger('EmailType',2);
     end;
     if not(AAtachement='') then begin
      if FileExists(AAtachement) then TNxEmailSent(mMailBO).AttachFile(AAtachement);

     end;
     if not(mAttachment1='') then begin
       if FileExists(mAttachment1) then TNxEmailSent(mMailBO).AttachFile(mAttachment1);
     end;
     if not(mAttachment2='') then begin
       if FileExists(mAttachment2) then TNxEmailSent(mMailBO).AttachFile(mAttachment2);
     end;
     if not(mAttachment3='') then begin
       if FileExists(mAttachment3) then TNxEmailSent(mMailBO).AttachFile(mAttachment3);
     end;
     if not(mAttachment4='') then begin
       if FileExists(mAttachment4) then TNxEmailSent(mMailBO).AttachFile(mAttachment4);
     end;
     if not(mAttachment5='') then begin
       if FileExists(mAttachment5) then TNxEmailSent(mMailBO).AttachFile(mAttachment5);
     end;
     if not(mAttachment6='') then begin
       if FileExists(mAttachment6) then TNxEmailSent(mMailBO).AttachFile(mAttachment6);
     end;
     if not(mAttachment7='') then begin
       if FileExists(mAttachment7) then TNxEmailSent(mMailBO).AttachFile(mAttachment7);
     end;

     mMailBO.Save;
     mMailBO.free;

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


begin
end.