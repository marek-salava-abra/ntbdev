function GetDate(Asite: TSiteForm;var ADate: TDateTime) : Boolean;
var
    mForm : TForm;
    //mCb: TComboBox;
    //mCbCc, mCbCc1: TLabel;
    mLabel1: TLabel;
    mButOk, mButCancel : TButton;
    i,mResult : integer;
    mDateBox: TDateEdit;
    //mUserList: TStringList;
begin
    mForm:= TForm.Create(Asite);
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 300;
    mForm.Height:= 150;
    mForm.Caption := 'Vyberte servisované předměty';

    mDateBox:=TDateEdit.Create(mForm);
    mDateBox.Parent:=mForm;
    mDateBox.Date:=Today;
    mDateBox.Width := 270;
    mDateBox.Top := 8;
    mDateBox.Left := 10;

    mLabel1:=TLabel.Create(Asite);
    mLabel1.Parent:=mForm;
    mLabel1.Left := 8;
    mLabel1.Top :=35;
    mLabel1.Caption:='Zadejte datum: ';


    {mLabel3 := TLabel.Create(mForm);
    mLabel3.Parent := mForm;
    mLabel3.Caption := 'Uživatel:';
    mLabel3.Top := 8;
    mLabel3.Left := 17;
    mLabel3.Height := 13;
    mLabel3.Width := 200;
    mLabel3.Font.Size := 10;}

    {mUserList:=TStringList.Create;
    AOS.SQLSelect(
      'SELECT NAME FROM SECURITYUSERS WHERE LOCKED = ''N''' +
      ' AND ID NOT IN (''3000000101'',''1B00000101'',''2000000101'',''2600000101'',''1H00000101'',''1G00000101'',''1F00000101'',''1800000101'',''1H30000101'',''1D00000101'',''1H10000101'',''6000000101'',''4000000101'',''1000000101'',''SUPER00000'',''2100000101'')',mUserList);}

    {mCb:= TComboBox.create(mForm);
    mCb.Parent:= mForm;
    mCb.Top:= 31;
    mCb.Left:= 17;
    mCb.Width:= 210;
    for i:=0 to mUserList.Count - 1 do begin
      mCb.items.add(NxSearchReplace(mUserList[i],'"','',[srAll]));
    end;}

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'Ok';
    mButOk.Top := 60;
    mButOk.Left := 19;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.Default := True;
    mbutok.Cancel := false;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Cancel';
    mButCancel.Top := 60;
    mButCancel.Left := 119;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.Cancel := True;
    mButCancel.ModalResult := 2;

    mResult := mForm.ShowModal(nil);
    if mResult = 1 then begin
        Result := true;
        ADate:=mDateBox.Date;
    end else Result := false;

    mForm.free;
end;

begin
end.