Function GetDataForEmail(var ASite : TSiteform;var aAccount_ID, aText_ID:string;):Boolean;
var
 mButOk, mButCancel : TButton;
 mResult, mCount : integer;
 mForm : TForm;
 mCbAccount, mCbText:TRollComboEdit;
 mLabel, mCbCcAcount, mCbCcText:TLabel;
 mDateEd1, mDateEd2:TDateEdit;
begin
 if ASite <> nil then begin
    Result:=False;
    mCount:=0;
    mForm:= TForm.Create(ASite);
    mForm.Width:= 510;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Údaje pro hromadný mail';
    mForm.OnCloseQuery:= @OnFormCloseAction;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Mailový účet';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCcAcount:= TLabel.Create(mForm);
    mCbCcAcount.Parent:= mForm;
    mCbCcAcount.Left:= 276;
    mCbCcAcount.Top:= (mCount*25)+12;
    mCbCcAcount.Width:= 255;

    mCbAccount:= TRollComboEdit.Create(mForm);
    mCbAccount.Parent:= mForm;
    mCbAccount.Complete:= True;
    mCbAccount.Prefilling:= pmNone;
    mCbAccount.ClassID:= Roll_EmailAccounts;
    mCbAccount.TextField:= 'AccountAddress';
    mCbAccount.ConnectedControlField:= 'AccountName';
    mCbAccount.Top:= (mCount*25)+10;
    mCbAccount.Left:= 180;
    mCbAccount.Width:= 80;
    mCbAccount.ConnectedControl:= mCbCcAcount;

    mCount:= mCount+1;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Text';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCcText:= TLabel.Create(mForm);
    mCbCcText.Parent:= mForm;
    mCbCcText.Left:= 276;
    mCbCcText.Top:= (mCount*25)+12;
    mCbCcText.Width:= 255;

    mCbText:= TRollComboEdit.Create(mForm);
    mCbText.Parent:= mForm;
    mCbText.Complete:= True;
    mCbText.Prefilling:= pmNone;
    mCbText.ClassID:= Roll_BO_MailTexts;
    mCbText.TextField:= 'Code';
    mCbText.ConnectedControlField:= 'Name';
    mCbText.Top:= (mCount*25)+10;
    mCbText.Left:= 180;
    mCbText.Width:= 80;
    mCbText.ConnectedControl:= mCbCcText;

    mCount:= mCount+1;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Default := True;
    mButOk.Top := (mCount*25)+20;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := (mCount*25)+20;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;
    mForm.Height:= (mCount*25)+95;

    mResult := mForm.ShowModal(ASite);
    if mResult = 1 then begin
         Result:=True;
         aAccount_ID:=mCbAccount.DataText;
         aText_ID:=mCbText.DataText;
     end;
    mForm.free;
 end;
end;

procedure OnFormCloseAction(Sender: TObject; var Action: TCloseAction);
begin
  if Action = caHide then TForm(Sender).ModalResult := mrCancel;
end;

begin
end.