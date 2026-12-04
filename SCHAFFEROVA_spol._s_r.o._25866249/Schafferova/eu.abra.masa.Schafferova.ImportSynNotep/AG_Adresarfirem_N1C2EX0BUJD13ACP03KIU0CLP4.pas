procedure InitSite_Hook(Self: TSiteForm);
var
  mBut: TBasicAction;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;
  mBut:= Self.GetNewAction;
  mBut.ShowControl := True;
  mBut.ShowMenuItem := True;
  mBut.Caption := 'Import Synchro poznámka';
  mBut.Category := 'tabList';
  mBut.OnExecute := @ImportSynNote;
end;

procedure importSynNote(sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mOpenDlg:TOpenDialog;
 i,j,k:integer;
 mList, mList2:TStringList;
 mBO:TNxCustomBusinessObject;
 mFirm_ID, mTempStr, mCode,mSynNote:string;
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:=mSite.BaseObjectSpace;
 mOpenDlg := TOpenDialog.Create(Sender);
  if mOpenDlg.Execute then begin
     mList:=TStringList.Create;
     mList.LoadFromFile(mOpenDlg.FileName);
     j:=mList.count;
     WaitWin.StartProgress('Čekejte, prosím ...', '',j);
     for i:=0 to mList.count-1 do begin
       mTempStr:=mList.strings[i];
       mCode:=NxTrapStrTrim(mTempStr,';');
       mSynNote:=NxTrapStrTrim(mTempStr,';');
       mList2:=TStringList.create;
       mOS.SQLSelect('Select id from firms where code='+QuotedStr(mCode)+' and firm_id is null and hidden=''N'' ',mList2);
       if mList2.Count>0 then begin
        for k:=0 to mlist2.count-1 do begin
            mBO:=mos.CreateObject(Class_Firm);
            mBO.load(mList2.Strings[k],nil);
            mBO.SetFieldValueAsString('X_SynNote',mSynNote);
            mbo.save;
            mbo.free;
         end;
       end;
       mList2.free;
       WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(j));
       WaitWin.StepIt;
      end;
     WaitWin.Stop;
     NxShowSimpleMessage('Naimportováno '+IntToStr(j)+' záznamů',mSite);
  end;
end;

begin
end.