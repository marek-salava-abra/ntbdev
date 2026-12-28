procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
  i : integer;
  mUser:TNxCustomBusinessObject;
begin
  mUser:=Self.BaseObjectSpace.CreateObject(Class_SecurityUser);
  mUser.load(NxGetActualUserID(self.BaseObjectSpace),nil);

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '## vyskladnit ##';
  mAction.Category := 'tabList';
  mAction.OnExecute := @CreateBOD;
end;

Procedure CreateBOD(sender:TComponent);
var
 mSite:TSiteForm;
 mList:TStringList;
 i:Integer;
 mBO, mRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mOS:TNxCustomObjectSpace;
 mTempStr:string;
 mStoreCard_ID:string;
 mQuantity, mAvailableQuantity:Extended;
 mOpenDlg:TOpenDialog;
begin
 mSite:=TComponent(sender).DynSite;
 mOS:=mSite.BaseObjectSpace;
 mList:=tstringlist.create;
 mOpenDlg := TOpenDialog.Create(Sender);
  if mOpenDlg.Execute then begin
    mList.LoadFromFile(mOpenDlg.FileName);
    if mList.Count>0 then begin
     WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
      for i:=0 to mlist.count-1 do begin
         mTempStr:=mlist.Strings[i];
         mStoreCard_ID:=NxTrapStrTrim(mTempStr,';');
         mQuantity:=NxIBStrToFloat(NxTrapStrTrim(mTempStr,';'));
         mBO:=mOS.CreateObject(Class_BillOfDelivery);
         mbo.new;
         mbo.prefill;
         mBO.SetFieldValueAsString('Firm_ID','AAA1000000');
         mbo.SetFieldValueAsString('DocQueue_ID','M000000101');
         mbo.SetFieldValueAsDateTime('DocDate$Date',CFxDate.StrToDateEx('24.11.2024','dd.mm.yyyy','.'));
         mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
         mRowBO:=mRows.AddNewObject;
         mRowBO.SetFieldValueAsInteger('RowType',3);
         mRowBO.SetFieldValueAsString('Store_ID','2000000101');
         mRowBO.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
         mRowBO.SetFieldValueAsString('Division_ID','1000000101');
         mAvailableQuantity:=mOS.SQLSelectFirstAsExtended('Select quantity from storesubcards where storecard_id='+QuotedStr(mStoreCard_ID)+' and store_id='+QuotedStr('2000000101'),0);
         if mAvailableQuantity<mQuantity then begin
           mRowBO.SetFieldValueAsFloat('Quantity', mAvailableQuantity);
           mBO.SetFieldValueAsString('Description', 'Málo '+FloatToStr(mAvailableQuantity)+' požadováno '+FloatToStr(mQuantity)+' id karty '+mStoreCard_ID);
         end else mRowBO.SetFieldValueAsFloat('Quantity', mQuantity);
         if mAvailableQuantity=0 then mRowBO.MarkForDelete;
         mbo.save;
         mbo.free;
      end;
         WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(mList.Count));
         WaitWin.StepIt;
      end;
     WaitWin.Stop;
     NxShowSimpleMessage('Nahráno '+IntToStr(mlist.count)+' DL.',mSite);
  end;

end;

begin
end.