procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImport2';
  mAction.Caption := 'Import pozic';
  mAction.Hint := 'Naimportuje data z CSV';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportData;
end;

Procedure ImportData(sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mList:TStringList;
 mBO, mRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 i, j:integer;
 mOpenDlg:TOpenDialog;
 mTempStr, mCode:String;
 mrowtxt, mStoreCard_ID, mStoreBatch_ID: String;
 mQuantity:Extended;
begin
  j:=0;
  mSite:=TComponent(sender).DynSite;
  mOS:=mSite.BaseObjectSpace;
  mList:=tstringlist.create;
  mOpenDlg := TOpenDialog.Create(Sender);
  mOpenDlg.Filter:= 'Import z CSV|*.csv';
  mOpenDlg.FilterIndex:= 0;
  if mOpenDlg.Execute then begin
   mList.LoadFromFile(mOpenDlg.FileName);
    if mList.Count>0 then begin
     WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
      for i:=0 to mlist.count-1 do begin
        try
          mRowTxt := mlist.strings[i];
          mStoreCard_id:= NxTrapStr(mRowTxt, ';');
          mQuantity := NxIBStrToFloat(NxTrapStr(mRowTxt, ';'));
          mStoreBatch_ID:=NxTrapStr(mRowTxt, ';');
          if j=0 then begin
            mBO:=mOS.CreateObject(Class_LogStoreInput);
            mBO.New;
            mBO.Prefill;
            mBO.SetFieldValueAsBoolean('NoStoreDocument', True);
            mBO.SetFieldValueAsString('Description','SČ');
            mRows:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
          end;
          if (mQuantity > 0) and not(NxIsEmptyOID(mStoreCard_ID))then begin
              mRowBO := mRows.AddNewObject;
              mRowBO.Prefill;
              //mRowBO.SetFieldValueAsInteger('RowType', 3);
              mRowBO.SetFieldValueAsString('Store_ID', '6510000101');
              mRowBO.SetFieldValueAsString('StoreCard_ID', mStoreCard_ID);
              mRowBO.SetFieldValueAsFloat('Quantity', mQuantity);
              mRowBO.SetFieldValueAsString('StorePosition_ID','8U20000101');
              if not(NxIsEmptyOID(mStoreBatch_ID)) then mRowBO.SetFieldValueAsString('StoreBatch_ID',mStoreBatch_ID);
              j:=j+1;
          end;
          if (j=1) or (i=(mlist.count-1)) then begin
            mbo.save;
            j:=0;
          end;
        Except
           j:=0;
           NxShowSimpleMessage(ExceptionMessage,mSite);
        end;
        WaitWin.ChangeText(IntToStr(i) + ' / ' + IntToStr(mList.Count));
        WaitWin.StepIt;
      end;
     WaitWin.Stop;
     NxShowSimpleMessage('Nahráno '+IntToStr(mlist.count)+' položek.',mSite);
    end;
   end;
end;

begin
end.