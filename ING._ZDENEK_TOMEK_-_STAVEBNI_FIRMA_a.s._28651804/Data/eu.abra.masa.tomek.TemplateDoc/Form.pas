function SendTemplateEmail(aSite: TSiteForm;var aMailAccountID,aPssword,aSubject,aBody:String;var aConcept: Boolean):Boolean;
const
  cSQL = 'Select ID,accountname from EmailAccounts EA where ea.hidden = ''N'' order by accountname';
var
  mTemplateMail: TForm;
  lblEmail: TLabel;
  lbcConcept: TLabel;
  lblSubject: TLabel;
  lblBody: TLabel;
  lblPassword: TLabel;
  cbMailAccount: TComboBox;
  checkConcept: TCheckBox;
  edSubject: TEdit;
  memoBody: TMemo;
  btnOK: TButton;
  btnCancel: TButton;
  edPassword: TEdit;
  mData : TMemoryDataset;
begin
  Result := false;
  mTemplateMail := TForm.Create(aSite);
  mData := TMemoryDataset.Create(nil);
  try
    aSite.BaseObjectSpace.SQLSelect2(cSQL,mData);
    if not mData.Active then
      RaiseException('Není nastaven žádný E-mailový účet v číselníku "E-mailové účty".');
    lblEmail := TLabel.Create(mTemplateMail);
    lbcConcept := TLabel.Create(mTemplateMail);
    lblSubject := TLabel.Create(mTemplateMail);
    lblBody := TLabel.Create(mTemplateMail);
    lblPassword := TLabel.Create(mTemplateMail);
    cbMailAccount := TComboBox.Create(mTemplateMail);
    checkConcept := TCheckBox.Create(mTemplateMail);
    edSubject := TEdit.Create(mTemplateMail);
    memoBody := TMemo.Create(mTemplateMail);
    btnOK := TButton.Create(mTemplateMail);
    btnCancel := TButton.Create(mTemplateMail);
    edPassword := TEdit.Create(mTemplateMail);

     with mTemplateMail do
  begin
    Name := 'mTemplateMail';
    Left := 316;
    Top := 267;
    BorderStyle := bsDialog;
    Caption := 'Rozesl'#225'n'#237' dokument'#367;
    ClientHeight := 384;
    ClientWidth := 591;
    Color := clBtnFace;
    OldCreateOrder := False;
    Position := poScreenCenter;
    PixelsPerInch := 96;
  end;
  with lblEmail do
  begin
    Name := 'lblEmail';
    Parent := mTemplateMail;
    Left := 16;
    Top := 8;
    Width := 52;
    Height := 13;
    Caption := 'Email '#250#269'et:';
  end;
  with lbcConcept do
  begin
    Name := 'lbcConcept';
    Parent := mTemplateMail;
    Left := 296;
    Top := 8;
    Width := 43;
    Height := 13;
    Caption := 'Koncept:';
  end;
  with lblSubject do
  begin
    Name := 'lblSubject';
    Parent := mTemplateMail;
    Left := 16;
    Top := 72;
    Width := 43;
    Height := 13;
    Caption := 'P'#345'edm'#283't:';
  end;
  with lblBody do
  begin
    Name := 'lblBody';
    Parent := mTemplateMail;
    Left := 16;
    Top := 96;
    Width := 67;
    Height := 13;
    Caption := 'Obsah emailu:';
  end;
  with lblPassword do
  begin
    Name := 'lblPassword';
    Parent := mTemplateMail;
    Left := 16;
    Top := 32;
    Width := 24;
    Height := 13;
    Caption := 'Hslo:';
  end;
  with cbMailAccount do
  begin
    Name := 'cbMailAccount';
    Parent := mTemplateMail;
    Left := 88;
    Top := 4;
    Width := 193;
    Height := 21;
    ItemHeight := 13;
    TabOrder := 0;
    Text := '';
    mData.First;
    Items.Clear;
    While not mData.Eof do begin
      Items.Add(mData.FieldByName('accountname').AsString);
      mData.Next;
    end;
  end;
  with checkConcept do
  begin
    Name := 'comboConcept';
    Parent := mTemplateMail;
    Left := 344;
    Top := 6;
    Width := 97;
    Height := 17;
    Caption := 'Koncept';
    Checked := True;
    State := cbChecked;
    TabOrder := 1;
  end;
  with edSubject do
  begin
    Name := 'edSubject';
    Parent := mTemplateMail;
    Left := 88;
    Top := 64;
    Width := 489;
    Height := 21;
    TabOrder := 2;
    Text := '';
  end;
  with memoBody do
  begin
    Name := 'memoBody';
    Parent := mTemplateMail;
    Left := 16;
    Top := 112;
    Width := 561;
    Height := 201;
    TabOrder := 3;
    Text := '';
  end;
  with btnOK do
  begin
    Name := 'btnOK';
    Parent := mTemplateMail;
    Left := 360;
    Top := 328;
    Width := 75;
    Height := 25;
    Caption := '&OK';
    Default := True;
    ModalResult := 1;
    TabOrder := 4;
  end;
  with btnCancel do
  begin
    Name := 'btnCancel';
    Parent := mTemplateMail;
    Left := 448;
    Top := 328;
    Width := 75;
    Height := 25;
    Cancel := True;
    Caption := '&Zru'#353'it';
    ModalResult := 2;
    TabOrder := 5;
  end;
  with edPassword do
  begin
    Name := 'edPassword';
    Parent := mTemplateMail;
    Left := 88;
    Top := 32;
    Width := 193;
    Height := 21;
    TabOrder := 6;
    Text := '';
  end;


    if mTemplateMail.ShowModal(aSite) = mrOK then begin
      mData.First;
      aMailAccountID := '';
      while not mData.Eof do begin
        if mData.FieldByName('accountname').AsString = cbMailAccount.Text then begin
          aMailAccountID := mData.FieldByName('ID').AsString;
          Break;
        end;
        mData.Next;
      end;
      if NxIsEmptyOID(aMailAccountID) then
        RaiseException('Nebyl vybrán odesílací E-mail účet!');
      aPssword := edPassword.Text;
      aSubject := edSubject.Text;
      aBody := memoBody.Lines.Text;
      aConcept := checkConcept.Checked;
      Result := true;
    end;
  finally
    mTemplateMail.Free;
    mData.Free;
  end;
end;

begin
end.