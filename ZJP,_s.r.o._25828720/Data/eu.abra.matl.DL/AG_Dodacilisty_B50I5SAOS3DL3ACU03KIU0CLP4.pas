procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.Name := 'scannerform';
  mAction.Caption := '';
  mAction.Category := 'tablist';
  mAction.ShortCut := TextToShortCut('ctrl+b');
  mAction.Visible := False;
  mAction.OnExecute := @CreateMyForm;
end;

procedure CreateMyForm(Sender: TComponent);
var
  mSite: TSiteForm;
  mForm: TForm;
  mActionList: TActionList;
  mRunConfirm: TAction;
  mEditID: TEdit;
begin
  mSite := Sender.Site;
  mForm := TForm.Create(mSite);
  mForm.Width := 228;
  mForm.Height := 80;
  mForm.KeyPreview := True;

  mActionList := TActionList.Create(mForm);

  mRunConfirm := TAction.Create(mForm);
  mRunConfirm.ActionList := mActionList;
  mRunConfirm.ShortCut := TextToShortCut('Enter');
  mRunConfirm.Tag := ObjToInt(mForm);
  mRunConfirm.OnExecute := @RunConfirm;

  mEditID := TEdit.Create(mForm);
  mEditID.Name := 'meID';
  mEditID.Width := 200;
  mEditID.Top := 8;
  mEditID.Left := 8;
  mEditID.Text := '';
  mForm.InsertControl(mEditID);

  mForm.ShowModal(mSite);
end;

procedure RunConfirm(Sender: TAction);
var
  mForm: TForm;
  mEditID: TEdit;
  mBoDID, mDescription: string;
  mOS:TNxCustomObjectSpace;
  msite: TSiteForm;
begin
  mForm := TForm(TAction(Sender).Tag);
  mOS:=mForm.Site.BaseObjectSpace;
  mEditID := TEdit(mForm.FindComponent('meID'));
  msite:=mForm.site;

  if NxIsEmptyOID(mBoDID) then begin
    mBoDID:=mEditID.text;
    mBoDID:=mOS.SQLSelectFirstAsString('SELECT ID FROM STOREDOCUMENTS WHERE ID='+QuotedStr(mBoDID),'');
    if NxIsEmptyOID(mBoDID) then begin
      mBoDID:='';
      mDescription:='';
      mForm.Close;
    End
    else begin
      mEditID.Text:='';
      mForm.Caption:='Naskenujte osobní štítek';
      //mForm.Close;
    end;
  end
  else begin
    mDescription:=mEditID.Text;
    mOS.SQLExecute('update storedocuments set X_GDPR_OSOBA='+QuotedStr(mDescription)+' where id='+QuotedStr(mBoDID),nil);
    mDescription:='';
    mBoDID:='';
    mEditID:=nil;
    mForm.Close;
  end;
  TDynSiteForm(msite).RefreshData;
  TDynSiteForm(msite).ActiveDataSet.SeekID(mBoDID);
end;


begin
end.
