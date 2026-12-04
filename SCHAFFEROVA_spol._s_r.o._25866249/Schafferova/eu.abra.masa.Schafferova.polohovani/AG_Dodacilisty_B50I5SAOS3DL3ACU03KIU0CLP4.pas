const
  cLogStoreDocQueue_ID = 'CFI0000101';
  cStoreGateWay_ID = '1000000101';
  cLogStorePosition = 'Z220000101';
procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin

  mAction2 := Self.GetNewAction;
  mAction2.ShowControl := True;
  mAction2.ShowMenuItem := True;
  mAction2.Name := 'act12CreateLog';
  mAction2.Caption := 'Polohování DLLCT';
  mAction2.Hint := 'Polohuje a vyřídí doklad 12';
  mAction2.Category := 'tabList';
  mAction2.OnExecute := @CreateLog2;
end;


procedure CreateLog2(Sender: TObject);

var mSite : TSiteForm;
    mList : TStringList;
    mPosRow, mBO : TNxCustomBusinessObject;
    mImportMan:TNxDocumentImportManager;
    mAbraOLE,mObject:Variant;
    mRows, mPosRows: TNxCustomBusinessMonikerCollection;
    i : integer;
    mInputParams : TNxParameters;
    mParam: TNxParameter;
    mOS: TNxCustomObjectSpace;
begin
  try
    mList := TStringList.Create;
    mSite := NxFindSiteForm(TComponent(Sender));
    mOS:=   mSite.BaseObjectSpace;
    if Assigned(mSite) then begin
      TDynSiteForm(mSite).FillListWithSelectedRows(mList);
      if NxMessageBox('Dotaz', 'Přejete si dodací list napolohovat z výchozích pozic?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
        try
          for i := 0 to (mList.Count - 1) do begin
            //mBO := mOS.CreateObject(Class_ReceiptCard);
            //mBO.Load(mList.Strings[i],nil);
            mInputParams := TNxParameters.Create;
            mParam := mInputParams.GetOrCreateParam(dtString, 'StoreGateWay_ID');
            mParam.AsString := cStoreGateWay_ID;
            mParam := mInputParams.GetOrCreateParam(dtString,'DocQueue_ID');
            mParam.AsString := cLogStoreDocQueue_ID;
            //mParam := mInputParams.GetOrCreateParam(dtString,'StoreMan_ID');
            //mParam.AsString := 'YNT2000101';
            mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
            mParam.AsString := mList.Strings[i];
            mParam := mInputParams.GetOrCreateParam(dtBoolean, 'AutoPrefillPosition');
            mParam.AsBoolean := True;
            mParam := mInputParams.GetOrCreateParam(dtInteger, 'PrefillType');
            mParam.AsInteger := 0;

            mImportMan := NxCreateDocumentImportManager(mOS, Class_BillOfDelivery, Class_LogStoreOutput);
            mImportMan.AddInputDocument(mList.Strings[i]);
            mImportMan.LoadParams(mInputParams);
            mImportMan.Execute;
            OutputDebugString('After importmanager execute');
            mPosRows := mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
            OutputDebugString('RowsCount: '+inttostr(mPosRows.Count));
            {for i:=0 to mPosRows.Count-1 do begin
              mPosRow:= mPosRows.BusinessObject(i);
              OutputDebugString('řádek: '+IntToStr(i+1)+' | ' + mPosRow.GetFieldValueAsString('StoreCard_ID.Name'));
              mPosRow.SetFieldValueAsString('StorePosition_ID', cLogStorePosition);
              mPosRow.SetFieldValueAsFloat('InPositionQuantity', mPosRow.GetFieldValueAsFloat('RestQuantity'));
            end; }
            mImportMan.OutputDocument.Save;
            OutputDebugString('After save: '+ mImportMan.OutputDocument.OID);

            //provedení dokladu
            {mAbraOLE := GetAbraOLEApplication;
            mObject := mAbraOLE.CreateObject(Class_LogStoreOutput);
            try
              mObject.MakeExecuted(mImportMan.OutputDocument.OID);
            finally
              mObject := nil;
            end;
            mBO := mOS.CreateObject(Class_BillOfDelivery);
            mBO.Load(mList.Strings[i],nil);
            mBO.SetFieldValueAsString('PMState_ID','SDDEF00000');
            mbo.save;
            mbo.free; }
           end;
           TDynSiteForm(mSite).RefreshData;
        except
          ShowMessage('Nepodařilo se napolohovat: '+ExceptionMessage);
        end;
      end;
    end;
  finally
    ShowMessage('Hotovo');
  end;
end;


begin
end.

begin
end.