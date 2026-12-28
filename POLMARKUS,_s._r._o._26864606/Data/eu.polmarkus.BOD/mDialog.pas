Function mDialogFV(asite:tsiteform;var aDocQueue_ID:string;var aDate:Extended; var adialog:Boolean):Boolean;
var
mForm : TForm;
mCbDocqueue:TRollComboEdit;
mCbCcDocQueue: TLabel;
mDateEdit:TDateEdit;
mLabel3 : TLabel;
mButOk, mButCancel : TButton;
mResult : integer;

begin
    mForm:= TForm.Create(asite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Width:= 320;
    mForm.Height:= 140;
    mForm.Caption := 'Zadejte údaje pro fakturaci';
    mForm.Position := poScreenCenter;

    mLabel3 := TLabel.Create(mForm);
    mLabel3.Parent := mForm;
    mLabel3.Caption := 'Řada:';
    mLabel3.Top := 17;
    mLabel3.Left := 17;
    mLabel3.Height := 13;

    mCbCcDocQueue:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCcDocQueue.Parent:= mForm;
    //mCbCcFirm.BevelOuter:= bvLowered;
    mCbCcDocQueue.Left:= 228;
    mCbCcDocQueue.Top:= 15;
    mCbCcDocQueue.Width:= 255;

    mCbDocqueue:= TRollComboEdit.Create(mForm);
    mCbDocqueue.Parent:= mForm;

    mCbDocqueue.ClassID:= 'W2XNBCJK3ZD13ACL03KIU0CLP4';
    mCbDocqueue.Complete:= True;
    mCbDocqueue.ForcedField:= True;
    mCbDocqueue.Prefilling:= pmNone;
    mCbDocqueue.TextField:= 'Code';  // položka podle které se bude vyhledávat
    mCbDocqueue.Top:= 15;
    mCbDocqueue.Left:= 107;
    mCbDocqueue.Width:= 108;
    mCbDocqueue.DataText:=aDocQueue_ID;
    mCbDocqueue.Parameters.Add('FilterDocumentType=03');
    mCbDocqueue.ConnectedControl:= mCbCcDocQueue;
    mCbDocqueue.ConnectedControlField:= 'Name';  //položka která bude zobrazena v containeru

    mLabel3 := TLabel.Create(mForm);
    mLabel3.Parent := mForm;
    mLabel3.Caption := 'Datum:';
    mLabel3.Top := 37;
    mLabel3.Left := 17;
    mLabel3.Height := 13;

    mDateEdit:= TDateEdit.Create(mForm);
    mDateEdit.Parent := mForm;
    mDateEdit.Top := 37;
    mDateEdit.Left := 107;
    mDateEdit.Width:= 108;
    mDateEdit.Date:=aDate;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'Ok';
    mButOk.Top := 80;
    mButOk.Left := 92;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Cancel';
    mButCancel.Top := 80;
    mButCancel.Left := 160;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(asite);
   // if mButCancel.OnC
    if mResult = 1 then begin
        aDocQueue_ID:= mCbDocqueue.DataText;
        aDate:=mDateEdit.Date;
        adialog:=true;
      end;
    if mResult=2 then aDialog:=False;

    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;


end;


begin
end.