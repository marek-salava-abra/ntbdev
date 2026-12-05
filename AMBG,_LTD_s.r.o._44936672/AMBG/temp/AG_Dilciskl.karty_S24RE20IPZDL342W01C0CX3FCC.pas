procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImportLLQ';
  mAction.Caption := 'Import limitu';
  mAction.Hint := 'Naimportuje spodní limit struktura csv '+#13#10+'import očekává hlavičkový řádek!'+#13#10+'kód;sklad;limit';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportData;
end;

Procedure ImportData(sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mList:TStringList;
 mBO:TNxCustomBusinessObject;
 i,j,k,l,m,n,o:integer;
 mOpenDlg:TOpenDialog;
 mCode, mStore, mQuatity, mTempStr, mStoreCard_ID, mStore_ID, mStoreSubCard_ID:String;
 mFirm_ID, mStore00, mStore01, mStore02, mStore03, mStore04, mStore05, mStore06, mStore07, mStore08, mStore09, mStore10:string;
begin
  mSite:=TComponent(sender).DynSite;
  mOS:=mSite.BaseObjectSpace;
  if True then begin
    mOpenDlg := TOpenDialog.Create(Sender);
    mOpenDlg.Title := 'Import z CSV';
    mOpenDlg.Filter := 'Soubory aplikace Excel (*.txt)| *.txt';
      if mOpenDlg.Execute then begin
        try
          mList:=TStringList.create;
          mList.LoadFromFile(mOpenDlg.FileName);
          n:=mList.Count;
           WaitWin.StartProgress('Čekejte, prosím ...', '',  n);
                 for i:=0 to mlist.count-1 do begin
                    mTempStr:=mList.Strings[i];
                    k:=1;
                    mFirm_ID:=NxTrapStr(mTempStr,';');
                    mStore00:=NxTrapStr(mTempStr,';');
                    mStore01:=NxTrapStr(mTempStr,';');
                    mStore02:=NxTrapStr(mTempStr,';');
                    mStore03:=NxTrapStr(mTempStr,';');
                    mStore04:=NxTrapStr(mTempStr,';');
                    mStore05:=NxTrapStr(mTempStr,';');
                    mStore06:=NxTrapStr(mTempStr,';');
                    mStore07:=NxTrapStr(mTempStr,';');
                    mStore08:=NxTrapStr(mTempStr,';');
                    mStore09:=NxTrapStr(mTempStr,';');
                    mStore10:=NxTrapStr(mTempStr,';');
                    if not(NxIsEmptyOID(mStore00)) then begin
                       mBO:=mOS.CreateObject('2TIIQXNXIXK4B5CZUIZ20K2W10');
                       mBO.new;
                       mbo.SetFieldValueAsString('X_Value_ID',mFirm_ID);
                       mbo.SetFieldValueAsString('X_Store_ID',mStore00);
                       mBO.SetFieldValueAsString('X_Rel_Def','01');
                       mBO.SetFieldValueAsString('X_Posindex',AnsiRightStr('0'+IntToStr(k),2));
                       mBO.save;
                       mBO.free;
                       k:=k+1;
                    end;
                    if not(NxIsEmptyOID(mStore01)) then begin
                       mBO:=mOS.CreateObject('2TIIQXNXIXK4B5CZUIZ20K2W10');
                       mBO.new;
                       mbo.SetFieldValueAsString('X_Value_ID',mFirm_ID);
                       mbo.SetFieldValueAsString('X_Store_ID',mStore01);
                       mBO.SetFieldValueAsString('X_Rel_Def','01');
                       mBO.SetFieldValueAsString('X_Posindex',AnsiRightStr('0'+IntToStr(k),2));
                       mBO.save;
                       mBO.free;
                       k:=k+1;
                    end;
                    if not(NxIsEmptyOID(mStore02)) then begin
                       mBO:=mOS.CreateObject('2TIIQXNXIXK4B5CZUIZ20K2W10');
                       mBO.new;
                       mbo.SetFieldValueAsString('X_Value_ID',mFirm_ID);
                       mbo.SetFieldValueAsString('X_Store_ID',mStore02);
                       mBO.SetFieldValueAsString('X_Rel_Def','01');
                       mBO.SetFieldValueAsString('X_Posindex',AnsiRightStr('0'+IntToStr(k),2));
                       mBO.save;
                       mBO.free;
                       k:=k+1;
                    end;
                    if not(NxIsEmptyOID(mStore03)) then begin
                       mBO:=mOS.CreateObject('2TIIQXNXIXK4B5CZUIZ20K2W10');
                       mBO.new;
                       mbo.SetFieldValueAsString('X_Value_ID',mFirm_ID);
                       mbo.SetFieldValueAsString('X_Store_ID',mStore03);
                       mBO.SetFieldValueAsString('X_Rel_Def','01');
                       mBO.SetFieldValueAsString('X_Posindex',AnsiRightStr('0'+IntToStr(k),2));
                       mBO.save;
                       mBO.free;
                       k:=k+1;
                    end;
                    if not(NxIsEmptyOID(mStore04)) then begin
                       mBO:=mOS.CreateObject('2TIIQXNXIXK4B5CZUIZ20K2W10');
                       mBO.new;
                       mbo.SetFieldValueAsString('X_Value_ID',mFirm_ID);
                       mbo.SetFieldValueAsString('X_Store_ID',mStore04);
                       mBO.SetFieldValueAsString('X_Rel_Def','01');
                       mBO.SetFieldValueAsString('X_Posindex',AnsiRightStr('0'+IntToStr(k),2));
                       mBO.save;
                       mBO.free;
                       k:=k+1;
                    end;
                    if not(NxIsEmptyOID(mStore05)) then begin
                       mBO:=mOS.CreateObject('2TIIQXNXIXK4B5CZUIZ20K2W10');
                       mBO.new;
                       mbo.SetFieldValueAsString('X_Value_ID',mFirm_ID);
                       mbo.SetFieldValueAsString('X_Store_ID',mStore05);
                       mBO.SetFieldValueAsString('X_Rel_Def','01');
                       mBO.SetFieldValueAsString('X_Posindex',AnsiRightStr('0'+IntToStr(k),2));
                       mBO.save;
                       mBO.free;
                       k:=k+1;
                    end;
                    if not(NxIsEmptyOID(mStore06)) then begin
                       mBO:=mOS.CreateObject('2TIIQXNXIXK4B5CZUIZ20K2W10');
                       mBO.new;
                       mbo.SetFieldValueAsString('X_Value_ID',mFirm_ID);
                       mbo.SetFieldValueAsString('X_Store_ID',mStore06);
                       mBO.SetFieldValueAsString('X_Rel_Def','01');
                       mBO.SetFieldValueAsString('X_Posindex',AnsiRightStr('0'+IntToStr(k),2));
                       mBO.save;
                       mBO.free;
                       k:=k+1;
                    end;
                    if not(NxIsEmptyOID(mStore07)) then begin
                       mBO:=mOS.CreateObject('2TIIQXNXIXK4B5CZUIZ20K2W10');
                       mBO.new;
                       mbo.SetFieldValueAsString('X_Value_ID',mFirm_ID);
                       mbo.SetFieldValueAsString('X_Store_ID',mStore07);
                       mBO.SetFieldValueAsString('X_Rel_Def','01');
                       mBO.SetFieldValueAsString('X_Posindex',AnsiRightStr('0'+IntToStr(k),2));
                       mBO.save;
                       mBO.free;
                       k:=k+1;
                    end;
                    if not(NxIsEmptyOID(mStore08)) then begin
                       mBO:=mOS.CreateObject('2TIIQXNXIXK4B5CZUIZ20K2W10');
                       mBO.new;
                       mbo.SetFieldValueAsString('X_Value_ID',mFirm_ID);
                       mbo.SetFieldValueAsString('X_Store_ID',mStore08);
                       mBO.SetFieldValueAsString('X_Rel_Def','01');
                       mBO.SetFieldValueAsString('X_Posindex',AnsiRightStr('0'+IntToStr(k),2));
                       mBO.save;
                       mBO.free;
                       k:=k+1;
                    end;
                    if not(NxIsEmptyOID(mStore09)) then begin
                       mBO:=mOS.CreateObject('2TIIQXNXIXK4B5CZUIZ20K2W10');
                       mBO.new;
                       mbo.SetFieldValueAsString('X_Value_ID',mFirm_ID);
                       mbo.SetFieldValueAsString('X_Store_ID',mStore09);
                       mBO.SetFieldValueAsString('X_Rel_Def','01');
                       mBO.SetFieldValueAsString('X_Posindex',AnsiRightStr('0'+IntToStr(k),2));
                       mBO.save;
                       mBO.free;
                       k:=k+1;
                    end;
                    if not(NxIsEmptyOID(mStore10)) then begin
                       mBO:=mOS.CreateObject('2TIIQXNXIXK4B5CZUIZ20K2W10');
                       mBO.new;
                       mbo.SetFieldValueAsString('X_Value_ID',mFirm_ID);
                       mbo.SetFieldValueAsString('X_Store_ID',mStore10);
                       mBO.SetFieldValueAsString('X_Rel_Def','01');
                       mBO.SetFieldValueAsString('X_Posindex',AnsiRightStr('0'+IntToStr(k),2));
                       mBO.save;
                       mBO.free;
                       k:=k+1;
                    end;
                    WaitWin.ChangeText(IntToStr(i) + ' / ' + IntToStr(n));
                    WaitWin.StepIt;

                   end;

        finally
         WaitWin.Stop;
        end;

       NxShowSimpleMessage('Nahráno '+IntToStr(n)+' záznamů.',mSite);
      end;
  end;
end;

begin
end.