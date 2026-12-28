// Aktualne nevyuzito

// Pro def.formular
procedure X_Note_CS(Self: TSiteForm);
begin
  RunEdit(Self, 'X_Note_CS');
end;
procedure X_Note_ENUS(Self: TSiteForm);
begin
  RunEdit(Self, 'X_Note_ENUS');
end;
procedure X_Note_SK(Self: TSiteForm);
begin
  RunEdit(Self, 'X_Note_SK');
end;
procedure X_Note_DE(Self: TSiteForm);
begin
  RunEdit(Self, 'X_Note_DE');
end;


// Samotna procedura pro vyvolani HTML editoru.
// Puvodne od KAMA, upraveny tlacitka, label a podminka editace.
procedure RunEdit(Sender: TSiteForm; AFieldName: string);
var
  mBO: TNxCustomBusinessObject;
  mBtnOK: TButton;
  mBtnCancel: TButton;
  mEdit: TXHTMLEditor;
  mForm: TForm;
  mLabel: TLabel;
  mPanel: TPanel;
  mSite: TBusRollSiteForm;
begin
  mSite := TBusRollSiteForm(Sender);
  mBO := mSite.CurrentObject;
  if Assigned(mBO) then begin
    // FIKA: Kvuli problemu s aktualizaci datasetu neni funkce dostupná při editaci. -->
    if (TDataset(TBusRollSiteForm(Sender).DataSet).State in [dsInsert, dsEdit] = true) then begin
      ShowMessage('Funkce pro editování popisu pro web v HTML editoru je dostupná až po uložení.');
      Exit;
    end;
    // <--
    mForm := TForm.Create(mSite);
    mForm.Position := poScreenCenter;
    mForm.Width := 800;
    mForm.Height := 600;
    mForm.Caption := 'HTML editor';
    mForm.Font.Name := 'Tahoma';

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Height := 30;
    mLabel.Caption := ' Nepoužívejte nastavení názvu fontu. Font nastaví eshop dle šablony stylů..';
    mLabel.Align := alTop;

    mEdit := TXHTMLEditor.Create(mForm);
    mEdit.Name := 'edXHTMLEditor';
    mEdit.Parent := mForm;
    mEdit.Align := alClient;
    mEdit.Value := mBO.GetFieldValueAsString(AFieldName);
    mEdit.Initialize(True);

    mPanel := TPanel.Create(mForm);
    mPanel.Parent := mForm;
    mPanel.Height := 30;
    mPanel.Align := alBottom;

    mBtnOK := TButton.Create(mPanel);
    with mBtnOK do begin
      Anchors := [akBottom, akRight];
      Caption := '&Uložit';
      Parent := mPanel;
      ModalResult := mrOk;
      Width := 70;
      Height := 25;
      Left := mPanel.Width - 160;
      Font.Style := [fsBold];
    end;
    mBtnCancel := TButton.Create(mPanel);
    with mBtnCancel do begin
      Anchors := [akBottom, akRight];
      Caption := '&Zrušit';
      Parent := mPanel;
      ModalResult := mrCancel;
      Width := 70;
      Height := 25;
      Left := mPanel.Width - 80;
      Font.Style := [fsBold];
    end;
    
    mForm.ShowModal(nil);
    if mForm.ModalResult<> mrOk then Exit;
    if (TDataset(TBusRollSiteForm(Sender).DataSet).State in [dsInsert, dsEdit] = true) then begin
      // FIKA: 11.03.13 - bohuzel pri tomto se neaktualizuje dataset, pokud je karta v rozeditovanem stavu
      TBusRollSiteForm(Sender).DataSet.Resync(0);
    end
    else begin
      mBO.SetFieldValueAsString(AFieldName, mEdit.Value);
      if mBO.NeedSave then begin
        mBO.Save;
        NxRefreshDataSetWithKeptPosition(mSite.DataSet);
      end;
    end
  end;
end;

begin
end.