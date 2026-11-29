uses 'eu.vpo.translatetext2.lib';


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
  mSite := TComponent(Sender).BusRollSite;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      mList := TStringLIst.Create;
      try
        mList.LoadFromFile(mOpenDlg.FileName);
        for i:=0 to mlist.count-1 do begin
           mbo:=msite.BaseObjectSpace.CreateObject(Class_Firm);
           mBO.Load(NxToken(mList.strings[i],';'),nil);
           mbo.SetFieldValueAsString('Code',NxToken(mList.strings[i],';'));
           mbo.save;
           mbo.free;

        end;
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