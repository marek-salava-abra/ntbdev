uses 'eu.abra.masa.zjp.PLM.lib';

procedure CreateVMV(Sender: TComponent);
const
  cMaterialStore_ID = '2A00000101'; // sklad 22
var
  mSite: TSiteForm;
  aOS: TNxCustomObjectSpace;
  mBO, mVYPBO, mStoreCardBO, mRowBO, mRowBatch: TNxCustomBusinessObject;
  mRows, mInputItems, mRowBatches: TNxCustomBusinessMonikerCollection;
  mVypList, mJobQuantities: TStringList;
  mMaterial_ID, mStoreBatch_ID, mQUnit: string;
  mCategory, i, j, z, k: integer;
  mQuantity, mUnitRate, mActualQuantity, mAvailableQuantity: Extended;
  mPlannedQuantity, mJobPlannedQuantity, mPlannedProcessed: Extended;
  mJobQuantity, mTargetQuantity, mDistributedQuantity: Extended;
  mRowsQuantity, mRowsProcessed, mRowQuantity, mRowTarget, mJobDistributed: Extended;
  mImportMan: TNxDocumentImportManager;
  mInputParams: TNxParameters;
  mParam: TNxParameter;

  procedure ClearRowBatches(ARow: TNxCustomBusinessObject);
  var
    mBatches: TNxCustomBusinessMonikerCollection;
    b: integer;
  begin
    mBatches := ARow.GetLoadedCollectionMonikerForFieldCode(ARow.GetFieldCode('DocRowBatches'));
    for b := mBatches.Count-1 downto 0 do
      if not (osMarkForDelete in mBatches.BusinessObject[b].State) then
        mBatches.BusinessObject[b].MarkForDelete;
  end;

begin
  mSite := TComponent(Sender).BusRollSite;
  aOS := mSite.BaseObjectSpace;
  mBO := TBusRollSiteForm(mSite).CurrentObject;
  if not Assigned(mBO) then exit;

  if aOS.SQLSelectFirstAsInteger('Select count(sd2.id) from busorders bo left join storedocuments2 sd2 on sd2.busorder_id=bo.id where sd2.flowtype=''27'' and bo.code='+QuotedStr(mBO.GetFieldValueAsString('Code')))>0 then begin
    NxShowSimpleMessage('Již existuje VMV, nelze pokračovat.', mSite);
    exit;
  end;
  if NxMessageBox('Dotaz', 'Přejete si vydat materiál?', mdConfirm, mdbYesNo, 0, 0, False, mSite)<>mrYes then exit;

  mVypList := TStringList.Create;
  mJobQuantities := TStringList.Create;
  try
    aOS.SQLSelect(Format('Select id from plmjoborders where X_davka_id=''%s'' ', [mBO.OID]), mVypList);
    if mVypList.Count=0 then exit;

    mMaterial_ID := '';
    mStoreBatch_ID := '';
    mQuantity := 0;
    if not GetVMVQuantity(mSite, mMaterial_ID, mStoreBatch_ID, mQuantity) then exit;
    if NxIsEmptyOID(mMaterial_ID) then begin
      NxShowSimpleMessage('Není vybrán materiál, ukončuji.', mSite);
      exit;
    end;
    if mQuantity<=0 then begin
      NxShowSimpleMessage('Množství musí být větší než nula.', mSite);
      exit;
    end;

    mStoreCardBO := aOS.CreateObject(Class_StoreCard);
    try
      mStoreCardBO.Load(mMaterial_ID, nil);
      mCategory := mStoreCardBO.GetFieldValueAsInteger('Category');
      mQUnit := mStoreCardBO.GetFieldValueAsString('MainUnitCode');
      if (mCategory=2) and NxIsEmptyOID(mStoreBatch_ID) then begin
        NxShowSimpleMessage('Není zadána šarže, ukončuji.', mSite);
        exit;
      end;
      if mCategory=1 then begin
        NxShowSimpleMessage('Tato akce nepodporuje sériová čísla.', mSite);
        exit;
      end;
      if mStoreCardBO.GetFieldValueAsFloat('X_tloustka')<>mBO.GetFieldValueAsFloat('X_tloustka') then begin
        NxShowSimpleMessage('Materiál má jinou tloušťku než výrobní dávka. Ukončuji.', mSite);
        exit;
      end;
    finally
      mStoreCardBO.Free;
    end;

    // Zadání je v hlavní jednotce; skladové Quantity je v základní jednotce.
    mUnitRate := aOS.SQLSelectFirstAsExtended('Select su.unitrate from storeunits su where su.parent_id='+QuotedStr(mMaterial_ID)+' and su.code='+QuotedStr(mQUnit), 0);
    if (mUnitRate<=0) or (mQUnit='') then begin
      NxShowSimpleMessage('Materiál nemá platnou hlavní jednotku.', mSite);
      exit;
    end;
    mActualQuantity := NxRoundByValue(mQuantity*mUnitRate, ctArithmetic, 0.001);
    if mActualQuantity<=0 then begin
      NxShowSimpleMessage('Zadané množství je po zaokrouhlení nulové.', mSite);
      exit;
    end;
    mAvailableQuantity := aOS.SQLSelectFirstAsExtended('Select quantity from storesubcards where storecard_id='+QuotedStr(mMaterial_ID)+' and store_id='+QuotedStr(cMaterialStore_ID), 0);
    if mAvailableQuantity<mActualQuantity then begin
      NxShowSimpleMessage('Není dost skutečného materiálu na skladě 22. Ukončuji.', mSite);
      exit;
    end;
    if mCategory=2 then begin
      mAvailableQuantity := aOS.SQLSelectFirstAsExtended(
        'Select ssb.quantity from storesubbatches ssb join storebatches sb on sb.id=ssb.storebatch_id where sb.id='+QuotedStr(mStoreBatch_ID)+
        ' and sb.storecard_id='+QuotedStr(mMaterial_ID)+' and sb.hidden=''N'' and ssb.store_id='+QuotedStr(cMaterialStore_ID), 0);
      if mAvailableQuantity<mActualQuantity then begin
        NxShowSimpleMessage('Vybraná šarže nepatří k materiálu nebo jí není dost na skladě 22.', mSite);
        exit;
      end;
    end;

    // Zachováme poměr plánovaných množství jednotlivých VYP.
    mPlannedQuantity := 0;
    for i := 0 to mVypList.Count-1 do begin
      mVYPBO := aOS.CreateObject(Class_PLMJobOrder);
      try
        mVYPBO.Load(mVypList.Strings[i], nil);
        mInputItems := mVYPBO.GetLoadedCollectionMonikerForFieldCode(mVYPBO.GetFieldCode('Inputs'));
        mJobPlannedQuantity := 0;
        for j := 0 to mInputItems.Count-1 do
          if mInputItems.BusinessObject[j].GetFieldValueAsInteger('Owner_ID.Issue')=0 then
            mJobPlannedQuantity := mJobPlannedQuantity+mVYPBO.GetFieldValueAsFloat('Quantity')*mInputItems.BusinessObject[j].GetFieldValueAsFloat('Quantity');
        if mJobPlannedQuantity<=0 then begin
          NxShowSimpleMessage('Výrobní příkaz nemá kladné plánované množství materiálu: '+mVYPBO.DisplayName, mSite);
          exit;
        end;
        mJobQuantities.Add(FloatToStr(mJobPlannedQuantity));
        mPlannedQuantity := mPlannedQuantity+mJobPlannedQuantity;
      finally
        mVYPBO.Free;
      end;
    end;

    // Kumulativní rozdělení odstraní rozdíl ze zaokrouhlení mezi jednotlivými VYP.
    mPlannedProcessed := 0;
    mDistributedQuantity := 0;
    for i := 0 to mVypList.Count-1 do begin
      mPlannedProcessed := mPlannedProcessed+StrToFloat(mJobQuantities.Strings[i]);
      mTargetQuantity := NxRoundByValue(mActualQuantity*mPlannedProcessed/mPlannedQuantity, ctArithmetic, 0.001);
      if i=mVypList.Count-1 then mTargetQuantity := mActualQuantity;
      mJobQuantity := mTargetQuantity-mDistributedQuantity;
      if mJobQuantity<=0 then begin
        NxShowSimpleMessage('Zadané množství je příliš malé pro všechny výrobní příkazy.', mSite);
        exit;
      end;
      mJobQuantities.Strings[i] := FloatToStr(mJobQuantity);
      mDistributedQuantity := mTargetQuantity;
    end;

    for i := 0 to mVypList.Count-1 do begin
      mVYPBO := aOS.CreateObject(Class_PLMJobOrder);
      try
        mVYPBO.Load(mVypList.Strings[i], nil);
        mJobQuantity := StrToFloat(mJobQuantities.Strings[i]);
        mInputParams := TNxParameters.Create;
        try
          mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
          mParam.AsString := 'I100000101';
          mParam := mInputParams.GetOrCreateParam(dtString, 'Firm_ID');
          mParam.AsString := mVYPBO.GetFieldValueAsString('Firm_ID');
          mParam := mInputParams.GetOrCreateParam(dtInteger, 'MethodOfMD');
          mParam.AsInteger := 0;
          mParam := mInputParams.GetOrCreateParam(dtList, 'JOQuantities');
          mParam.AsList.GetOrCreateParam(dtFloat, mVYPBO.OID).AsFloat := mVYPBO.GetFieldValueAsFloat('Quantity');
          mImportMan := NxCreateDocumentImportManager(mVYPBO.ObjectSpace, Class_PLMJobOrder, Class_MaterialDistribution);
          try
            mImportMan.AddInputDocument(mVYPBO.OID);
            mImportMan.LoadParams(mInputParams);
            mImportMan.Execute;
            mRows := mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
            mRowsQuantity := 0;
            k := -1;
            for z := 0 to mRows.Count-1 do begin
              mRowBO := mRows.BusinessObject[z];
              if not (osMarkForDelete in mRowBO.State) then begin
                if mRowBO.GetFieldValueAsInteger('RowType')<>3 then
                  RaiseException('Výdejka obsahuje neočekávaný typ řádku.');
                if mRowBO.GetFieldValueAsFloat('Quantity')>0 then begin
                  mRowsQuantity := mRowsQuantity+mRowBO.GetFieldValueAsFloat('Quantity');
                  if k=-1 then k := z;
                end;
              end;
            end;
            if mRowsQuantity<=0 then RaiseException('Výrobní příkaz nemá řádky pro výdej materiálu: '+mVYPBO.DisplayName);

            mRowsProcessed := 0;
            mJobDistributed := 0;
            for z := mRows.Count-1 downto 0 do begin
              mRowBO := mRows.BusinessObject[z];
              if osMarkForDelete in mRowBO.State then continue;
              if mRowBO.GetFieldValueAsFloat('Quantity')<=0 then begin
                mRowBO.MarkForDelete;
                continue;
              end;

              mRowsProcessed := mRowsProcessed+mRowBO.GetFieldValueAsFloat('Quantity');
              mRowTarget := NxRoundByValue(mJobQuantity*mRowsProcessed/mRowsQuantity, ctArithmetic, 0.001);
              if z=k then mRowTarget := mJobQuantity;
              mRowQuantity := mRowTarget-mJobDistributed;
              mJobDistributed := mRowTarget;
              if mRowQuantity<=0 then begin
                mRowBO.MarkForDelete;
                continue;
              end;

              // Ponecháme vazbu na VYP, ale nahradíme plánovanou kartu a šarže skutečným materiálem.
              ClearRowBatches(mRowBO);
              if mRowBO.GetFieldValueAsString('StoreCard_ID')<>mMaterial_ID then
                mRowBO.SetFieldValueAsString('StoreCard_ID', mMaterial_ID);
              mRowBO.SetFieldValueAsString('Store_ID', cMaterialStore_ID);
              mRowBO.SetFieldValueAsString('QUnit', mQUnit);
              mRowBO.SetFieldValueAsFloat('Quantity', mRowQuantity);
              if (mRowBO.GetFieldValueAsString('StoreCard_ID')<>mMaterial_ID) or
                 (mRowBO.GetFieldValueAsString('Store_ID')<>cMaterialStore_ID) or
                 (mRowBO.GetFieldValueAsString('QUnit')<>mQUnit) or
                 not CFxFloat.Equal6(mRowBO.GetFieldValueAsFloat('Quantity'), mRowQuantity) then
                RaiseException('Nepodařilo se nastavit vybraný materiál, sklad nebo množství na řádku VMV.');

              // Změna karty nebo množství může předvyplnit jiné šarže.
              ClearRowBatches(mRowBO);
              if mCategory=2 then begin
                mRowBatches := mRowBO.GetLoadedCollectionMonikerForFieldCode(mRowBO.GetFieldCode('DocRowBatches'));
                mRowBatch := mRowBatches.AddNewObject;
                mRowBatch.SetFieldValueAsBoolean('NewBatch', False);
                mRowBatch.SetFieldValueAsString('StoreBatch_ID', mStoreBatch_ID);
                mRowBatch.SetFieldValueAsString('QUnit', mRowBO.GetFieldValueAsString('QUnit'));
                mRowBatch.SetFieldValueAsFloat('Quantity', mRowQuantity);
                if (mRowBatch.GetFieldValueAsString('StoreBatch_ID')<>mStoreBatch_ID) or
                   not CFxFloat.Equal6(mRowBatch.GetFieldValueAsFloat('Quantity'), mRowQuantity) then
                  RaiseException('Nepodařilo se nastavit vybranou šarži na řádku VMV.');
              end;
            end;
            mImportMan.OutputDocument.Save;
          finally
            mImportMan.Free;
          end;
        finally
          mInputParams.Free;
        end;
      finally
        mVYPBO.Free;
      end;
    end;
    mBO.SetFieldValueAsBoolean('X_VMVExists', True);
    mBO.Save;
    TBusRollSiteForm(mSite).RefreshData;
    NxShowSimpleMessage('Provedeno', mSite);
  finally
    mJobQuantities.Free;
    mVypList.Free;
  end;
end;

begin
end.
