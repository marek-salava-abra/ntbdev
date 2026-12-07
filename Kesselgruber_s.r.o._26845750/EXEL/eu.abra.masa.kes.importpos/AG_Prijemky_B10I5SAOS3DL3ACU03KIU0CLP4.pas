//uses 'eu.elvin.StorePlaces.fce';
procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImport2';
  mAction.Caption := 'Import obsahu pozic';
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
 i:integer;
 mOpenDlg:TOpenDialog;
 mTempStr, mCode:String;
 mStore_ID, mStoreCard_ID, mQuantity: String;
begin
  mSite:=TComponent(sender).DynSite;
  mOS:=mSite.BaseObjectSpace;
  mList:=tstringlist.create;
  mOpenDlg := TOpenDialog.Create(Sender);
  mOpenDlg.Filter:= 'Import z CSV|*.csv';
  mOpenDlg.FilterIndex:= 0;
  if mOpenDlg.Execute then begin
   mList.LoadFromFile(mOpenDlg.FileName);
    if mList.Count>0 then begin
     mBO:=mOS.CreateObject(Class_ReceiptCard);
     mBO.new;
     mBO.prefill;
     mBO.SetFieldValueAsString('DocQueue_ID','2010000101');
     mBO.SetFieldValueAsString('Firm_ID','9110000101');
     mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
     WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
      for i:=0 to mlist.count-1 do begin
         mTempStr:=mlist.Strings[i];
         mStoreCard_ID:= NxTrapStrTrim(mTempStr, ';');
         mQuantity:= NxTrapStr(mTempStr, ';');
         mStore_ID:= '2010000101';
         mRowBO:=mRows.AddNewObject;
         mRowBO.prefill;
         mRowBO.SetFieldValueAsString('Store_ID', mStore_ID);
         mRowBO.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
         mRowBO.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mQuantity));
         mRowBO.SetFieldValueAsString('Division_ID','1000000101');

         WaitWin.ChangeText(IntToStr(i) + ' / ' + IntToStr(mList.Count));
         WaitWin.StepIt;
      end;
     WaitWin.Stop;
     mBO.save;
     mBO.free;
     NxShowSimpleMessage('Nahráno '+IntToStr(mlist.count)+' řádků.',mSite);
    end;
   end;
end;




begin
end.