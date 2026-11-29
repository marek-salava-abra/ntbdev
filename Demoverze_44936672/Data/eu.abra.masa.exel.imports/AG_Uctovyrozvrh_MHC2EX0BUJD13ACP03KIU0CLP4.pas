procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import z CSV';
  mAction.Hint := 'CSV';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportAccounts;
end;
procedure ImportAccounts(sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mOpenDlg:TOpenDialog;
 mList:TStringList;
 mBO, mMainBO: TNxCustomBusinessObject;
 mCode, mName, mAccount_ID, mMainAccount_ID, mShortCode,mTempstr:string;
 i:integer;
begin
  mSite := TComponent(Sender).Site;
  mOS:=msite.BaseObjectSpace;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    mOpenDlg.Title := 'Import z CSV';
    mOpenDlg.Filter := 'Soubory s daty (*.csv)|*.csv';
    if mOpenDlg.Execute then begin
      mList:=TStringList.Create;
      mList.LoadFromFile(mOpenDlg.FileName);
      WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
      for i:=0 to mList.count-1 do begin
        mTempstr:=mlist.Strings[i];
        mCode:=NxTrapStrTrim(mTempStr,';');
        mName:=NxTrapStrTrim(mtempstr,';');
        mShortCode:=AnsiLeftStr(mCode, 3);
        mAccount_ID:=mOS.SQLSelectFirstAsString('Select id from Accounts where hidden=''N'' and code='+QuotedStr(mCode),'');
        mMainAccount_ID:=mOS.SQLSelectFirstAsString('Select id from Accounts where hidden=''N'' and code='+QuotedStr(mShortCode),'');

        if not(NxIsEmptyOID(mAccount_ID)) then begin
          mBO:=mOS.CreateObject(Class_Account);
          mBO.load(mAccount_ID,nil);
          mBO.SetFieldValueAsString('Name', mName);
          mBO.save;
          mbo.free;
        end else begin
          if not(NxIsEmptyOID(mMainAccount_ID)) then begin
            mBO:=mOS.CreateObject(Class_Account);
            mMainBO:=mOS.CreateObject(Class_Account);
            mMainBO.Load(mMainAccount_ID,nil);
            mBO:=mMainBO.Clone;
            mBO.SetFieldValueAsString('Code', mCode);
            mBO.SetFieldValueAsString('Name', mName);
            mBO.SetFieldValueAsBoolean('IsIncomplete',false);
            mbo.save;
            mBO.free;
            mMainBO.free;
          end else begin
            mBO:=mOS.CreateObject(Class_Account);
            mBO.new;
            mBO.Prefill;
            mBO.SetFieldValueAsString('Code', mCode);
            mBO.SetFieldValueAsString('Name', mName);
            mBO.SetFieldValueAsBoolean('IsIncomplete',false);
            mBO.save;
            mbo.free;
          end;
        end;
          WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(mList.Count));
           WaitWin.StepIt;
        end;
           WaitWin.Stop;
      mList.free;
    end;
  except
   NxShowSimpleMessage(ExceptionMessage,mSite);
  end;
end;

begin
end.