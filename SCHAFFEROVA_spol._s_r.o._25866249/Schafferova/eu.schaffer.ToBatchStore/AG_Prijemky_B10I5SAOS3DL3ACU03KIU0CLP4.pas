procedure InitSite_Hook(Self: TSiteForm);
var
  mBut: TBasicAction;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;
    mBut:= Self.GetNewAction;
    mBut.ShowControl := True;
    mBut.ShowMenuItem := True;
    mBut.Caption := 'Vytvoření přeměny';
    mBut.Category := 'tabList';
    mBut.OnExecute := @CreateTransformation;
end;

Procedure CreateTransformation(sender:TObject);
var
 mSite:TSiteForm;
 i,j,k, l:integer;
 mBO, mRowBO, mOTBO, mOTRowBO, mITBO, mITRowBO, mITRowDRB:TNxCustomBusinessObject;
 mRows, mOTRows, mITRows, mBODRBCol, mITDRBCol:TNxCustomBusinessMonikerCollection;
 mAvailableQuantity:extended;
 mOS:TNxCustomObjectSpace;
 mImportMan:TNxDocumentImportManager;
 mInputParams:TNxParameters;
 mParam:TNxParameter;
 mSelectedList:TStringList;
begin
  mSite:=TComponent(sender).DynSite;
  mSelectedList:=TStringList.Create;
  TDynSiteForm(mSite).list.GetSelectedId(mSelectedList);
  if NxMessageBox('Dotaz', 'Přejete si vytvořit přeměny příjem a výdej z '+inttostr(mSelectedList.Count)+' příjemek?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
  for  l:=0 to mSelectedList.count-1 do begin
  mBO:=msite.BaseObjectSpace.CreateObject(Class_ReceiptCard);
  mBO.Load(mSelectedList.strings[l],nil);
  if Assigned(mBO) then begin
   if not(mBO.GetFieldValueAsBoolean('U_smazat')) then begin
    mOS:=mBO.ObjectSpace;
    if true then begin
       mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
       {for i:=0 to mRows.Count-1 do begin
         mRowBO:=mRows.BusinessObject[i];
         mAvailableQuantity:=GetAvailableQTY(mOS,'1000000102',mRowBO.GetFieldValueAsString('StoreCard_ID'));
         if mAvailableQuantity<mRowBO.GetFieldValueAsFloat('Quantity') then begin
           NxShowSimpleMessage('Na olomouckém skladě je u položky '+mRowBO.GetFieldValueAsString('StoreCard_ID.Code')+' '+mRowBO.GetFieldValueAsString('StoreCard_ID.name')+' dostatečné množství.'+#13#10+
                               'Požadováno '+FloatToStr(mRowBO.GetFieldValueAsFloat('Quantity'))+'  dostupné '+FloatToStr(mAvailableQuantity)+'. Ukončuji.',mSite);

           exit;
         end;
       end;  }
       for i:=0 to mRows.Count-1 do begin
          mRowBO:=mRows.BusinessObject[i];
          mOTBO:=mOS.CreateObject(Class_OutgoingTransformation);
          mOTBO.New;
          mOTBO.Prefill;
          //mOTBO.SetFieldValueAsString('Period_ID','4BC0000101');
          //mOTBO.SetFieldValueAsDateTime('DocDate$Date',44560);
          mOTBO.SetFieldValueAsString('Description', mBO.GetFieldValueAsString('Description'));
          mOTRows:=mOTBO.GetLoadedCollectionMonikerForFieldCode(mOTBO.GetFieldCode('Rows'));
          mOTRowBO:=mOTRows.AddNewObject;
          mOTRowBO.SetFieldValueAsInteger('RowType',3);
          mOTRowBo.SetFieldValueAsString('Store_ID','3000000102');
          mOTRowBO.SetFieldValueAsString('StoreCard_ID',mRowBO.GetFieldValueAsString('StoreCard_ID'));
          mOTRowBO.SetFieldValueAsFloat('Quantity',mRowBO.GetFieldValueAsFloat('Quantity'));
          mOTRowBO.SetFieldValueAsString('Division_ID',mRowBO.GetFieldValueAsString('Division_ID'));
          mOTRowBO.SetFieldValueAsString('BusTransaction_ID',mRowBO.GetFieldValueAsString('BusTransaction_ID'));
          mOTBO.Save;
          try
          mInputParams := TNxParameters.Create;
          mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
          mParam.AsString := 'CFF0000101';
          mParam := mInputParams.GetOrCreateParam(dtString, 'Store_ID');
          mParam.AsString := '6540000101';
          mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
          mParam.AsString := mOTBO.OID;
          mImportMan:=NxCreateDocumentImportManager(mOS,Class_OutgoingTransformation,Class_IncomingTransformation);
          mImportMan.AddInputDocument(mOTBO.OID);
          mImportMan.LoadParams(mInputParams);
          mImportMan.Execute;
          mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', 'CFF0000101');
          mBODRBCol:=mRowBO.GetLoadedCollectionMonikerForFieldCode(mRowBO.GetFieldCode('DocRowBatches'));
          //if mBODRBCol.Count>0 then begin
            mITRows:=mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
            mITRowBO:=mITRows.AddNewObject;
            mITRowBO.SetFieldValueAsInteger('RowType',3);
            mITRowBO.SetFieldValueAsString('Store_ID',mRowBO.GetFieldValueAsString('Store_ID'));
            mITRowBO.SetFieldValueAsString('StoreCard_ID',mRowBO.GetFieldValueAsString('StoreCard_ID'));
            mITRowBO.SetFieldValueAsFloat('Quantity',mRowBO.GetFieldValueAsFloat('Quantity'));
            mITRowBO.SetFieldValueAsString('Division_ID',mRowBO.GetFieldValueAsString('Division_ID'));
            mITRowBO.SetFieldValueAsString('BusTransaction_ID',mRowBO.GetFieldValueAsString('BusTransaction_ID'));
            mITRowBO.SetFieldValueAsFloat('PercentPriceTransformationCoef',100);
            mITRowBO.SetFieldValueAsFloat('PriceTransformationCoefficient',1);
            mITDRBCol:=mITRowBO.GetLoadedCollectionMonikerForFieldCode(mITRowBO.GetFieldCode('DocRowBatches'));
            if mBODRBCol.Count>0 then begin
              for j:=0 to mBODRBCol.Count-1 do begin
                mITRowDRB:=mITDRBCol.AddNewObject;
                mITRowDRB.SetFieldValueAsBoolean('NewBatch',False);
                mITRowDRB.SetFieldValueAsString('StoreBatch_ID',mBODRBCol.BusinessObject[j].GetFieldValueAsString('StoreBatch_ID'));
                mITRowDRB.SetFieldValueAsString('Qunit',mBODRBCol.BusinessObject[j].GetFieldValueAsString('Qunit'));
                mITRowDRB.SetFieldValueAsFloat('Quantity',mBODRBCol.BusinessObject[j].GetFieldValueAsFloat('Quantity'));
              end;
            end;
          //end;
          mImportMan.OutputDocument.save;
          except
            NxShowSimpleMessage(ExceptionMessage,mSite);
          end;
       end;
     //if NxMessageBox('Dotaz', 'Přejete si označit příjemku '+mBO.DisplayName+' ke smazání?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
      mBO.SetFieldValueAsBoolean('U_smazat',true);
      mbo.save;
     // TDynSiteForm(mSite).RefreshData;
     end;
    end;
    end;
   end;
  end;
end;

function GetAvailableQTY(Self: TNxCustomObjectSpace; StoreID, StoreCardID: String):Extended;
var
  mSCList, mStores: TStringList;
  mAQtyList: array of double;
begin
  Result := 0;
  mSCList := TStringList.Create;
  mStores := TStringList.Create;
  try
    mSCList.Clear;
    mSCList.Add(StoreCardID);
    mStores.Add(StoreID);
    NxGetAvailableQuantity(Self,mSCList,mStores,Today,True,mAQtyList);
    Result := mAQtyList[0];
  finally
    mSCList.free;
    mStores.free;
  end;
end;

begin
end.