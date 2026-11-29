uses 'eu.vpo.translatetext.lib';


procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TAction;

  mUser : TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;

mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := 'CP852';
mBut.Category := 'tabList';
mBut.OnExecute := @ImportTXT_OnExecute;


end;


procedure ImportTXT_OnExecute(Sender : TComponent);
var
  mSite : TSiteForm;
  mOpenDlg : TOpenDialog;
  mList : TStringList;
  mBO : TNxCustomBusinessObject;
  mOS: TNxCustomObjectSpace;
  i :Integer;
  mStore_ID, mStoreCardCode, mStoreCard_ID:string;
  mQuantity:Extended;
  mString:String;
  mMemory:TMemoryStream;
  mBytes:tBytes;
begin
  mSite := NxFindSiteForm(TComponent(Sender));
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      mList := TStringLIst.Create;
      try
        mMemory:= TMemoryStream.Create;
        mMemory.LoadFromFile(mOpenDlg.FileName);
        mBytes:=mMemory.GetBytes;
        mList.Text := TEncoding.CP852.GetString(mBytes);
        //mList.LoadFromStream(mMemory);

          mstring:=fce(mList,'Prijmeni');
          //mstring:=ConvertUTF8toString(mString);
          NxShowSimpleMessage(mString,mSite);
      finally
        mList.Free;
      end;
      //NxShowSimpleMessage('Import dokončen.',mSite);
    end else
      //NxShowSimpleMessage('Import přerušen.',mSite);
  finally
    mOpenDlg.Free;
  end;
end;




begin
end.