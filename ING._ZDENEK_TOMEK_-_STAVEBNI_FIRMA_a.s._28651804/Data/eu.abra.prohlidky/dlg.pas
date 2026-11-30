Function GetDataForRevision(var ASite : TSiteform;var aName, aRevision_ID, aObject_ID:string; var aLastRevisionDate, aNextRevisionDate:Extended;):Boolean;
var
 mButOk, mButCancel : TButton;
 mResult, mCount : integer;
 mForm : TForm;
 mCbRevision, mCbObject:TRollComboEdit;
 mLabel, mCbCcRevision, mCbCcObject:TLabel;
 mDateEd1, mDateEd2:TDateEdit;
begin
 if ASite <> nil then begin
    Result:=False;
    mCount:=0;
    mForm:= TForm.Create(ASite);
    mForm.Width:= 510;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Údaje pro '+aName;
    mForm.OnCloseQuery:= @OnFormCloseAction;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Druh prohlídky/revize';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCcRevision:= TLabel.Create(mForm);
    mCbCcRevision.Parent:= mForm;
    mCbCcRevision.Left:= 276;
    mCbCcRevision.Top:= (mCount*25)+12;
    mCbCcRevision.Width:= 255;

    mCbRevision:= TRollComboEdit.Create(mForm);
    mCbRevision.Parent:= mForm;
    mCbRevision.Complete:= True;
    mCbRevision.Prefilling:= pmNone;
    mCbRevision.ClassID:= Roll_UserRoll_Druhy_prohlidek_a_revizi;
    mCbRevision.TextField:= 'Code';
    mCbRevision.ConnectedControlField:= 'Name';
    mCbRevision.Top:= (mCount*25)+10;
    mCbRevision.Left:= 180;
    mCbRevision.Width:= 80;
    mCbRevision.ConnectedControl:= mCbCcRevision;

    mCount:= mCount+1;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Datum poslední prohlídky';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mDateEd1 := TDateEdit.Create(mForm);
    mDateEd1.Left := 180;
    mDateEd1.Top := (mCount*25)+10;
    mDateEd1.Width := 80;
    mDateEd1.Parent := mForm;

    mCount:= mCount+1;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Datum příští prohlídky';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mDateEd2 := TDateEdit.Create(mForm);
    mDateEd2.Left := 180;
    mDateEd2.Top := (mCount*25)+10;
    mDateEd2.Width := 80;
    mDateEd2.Parent := mForm;

    mCount:= mCount+1;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Objekt';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCcObject:= TLabel.Create(mForm);
    mCbCcObject.Parent:= mForm;
    mCbCcObject.Left:= 276;
    mCbCcObject.Top:= (mCount*25)+12;
    mCbCcObject.Width:= 255;

    mCbObject:= TRollComboEdit.Create(mForm);
    mCbObject.Parent:= mForm;
    mCbObject.Complete:= True;
    mCbObject.Prefilling:= pmNone;
    mCbObject.ClassID:= Roll_UserRoll_Objekty;
    mCbObject.TextField:= 'Code';
    mCbObject.ConnectedControlField:= 'Name';
    mCbObject.Top:= (mCount*25)+10;
    mCbObject.Left:= 180;
    mCbObject.Width:= 80;
    mCbObject.ConnectedControl:= mCbCcObject;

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
         aRevision_ID:=mCbRevision.DataText;
         aLastRevisionDate:=mDateEd1.Date;
         aNextRevisionDate:=mDateEd2.date;
         aObject_ID:=mCbObject.DataText;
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