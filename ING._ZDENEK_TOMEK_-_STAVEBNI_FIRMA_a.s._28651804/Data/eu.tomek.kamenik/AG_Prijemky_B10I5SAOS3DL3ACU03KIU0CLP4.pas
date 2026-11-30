uses 'eu.tomek.kamenik.const', 'eu.tomek.kamenik.fce';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAct, mAct2: TBasicAction;
  mAlist:TActionList;
  i:Integer;
begin
  mAlist:=self.GetMainActionList;
  mAct := Self.GetNewAction;
  mAct.Caption := 'Nový materiál';
  mAct.Category := 'tabDetail';
  mAct.OnExecute := @NewMaterial;

  mAct2 := Self.GetNewAction;
  mAct2.Caption := 'Opraví materiál';
  mAct2.Category := 'tabDetail';
  mAct2.OnExecute := @CorrectCurrentRowCard;
  {for i:=0 to mAlist.Actioncount-1 do begin
   if mAlist.Actions[i].Name='actNew' then TMultiAction(mAlist.Actions[i]).Visible:=false;
  end; }
end;


procedure NewMaterial (sender:TComponent);
var
 mSite:TSiteForm;
 mCurrBO, mRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mStoreCard_ID:string;
 mGRows:TMultiGrid;
 dtRows: TNxRowsObjectDataSet;
 mQuantity, mUnitprice:Extended;
begin
  mSite:=TComponent(Sender).DynSite;
  if Assigned(msite) then begin
     mCurrBO:=TDynSiteForm(mSite).CurrentObject;
     if Assigned(mCurrBO) then begin
       if TDynSiteForm(mSite).Edit then begin
          mRows:=mCurrBO.GetLoadedCollectionMonikerForFieldCode(mCurrBO.GetFieldCode('Rows'));
          mQuantity:=0;
          mUnitPrice:=0;
          mStoreCard_ID:=CreateStoreCard(mSite, mQuantity, mUnitPrice);
          if not(NxIsEmptyOID(mStoreCard_ID)) then begin
            mRowBO := mRows.AddNewObject;
            mRowBO.Prefill;
            mRowBO.SetFieldValueAsString('Store_ID', cStore_ID);
            mRowBO.SetFieldValueAsString('StoreCard_ID', mStoreCard_ID);
            mRowBo.SetFieldValueAsString('Division_ID', cDivision_ID);
            mRowBO.SetFieldValueAsFloat('Quantity', mQuantity);
            mRowBO.SetFieldValueAsFloat('UnitPrice', mUnitPrice);
            mRowBO.SetFieldValueAsString('BusOrder_ID',cBusOrder_ID);
            mGRows := TMultiGrid(NxFindChildControl(NxGetSiteAppForm(mSite), 'grdRows'));
            if Assigned(mGRows) then begin
              mGRows.DataSource.DataSet.Refresh;
              mGRows.DataSource.DataSet.Last;
              mGRows.SetFocus;
              //NxRefreshDataSetWithKeptPosition(TNxCustomObjectDataSet(mGRows.DataSource.DataSet));
              dtRows := TNxRowsObjectDataSet(mGRows.DataSource.DataSet);

            end;
           end;
       end;
     end;
  end;
end;

procedure CorrectCurrentRowCard(Sender : TComponent);
var
  mSite : TSiteForm;
  mDataset: TNxRowsObjectDataSet;
  mList : TStringList;
  mBO, mRowObject : TNxCustomBusinessObject;
  mGRows : TMultiGrid;
  mStore_ID : string;
  mQuantity, mUnitPrice:extended;
begin
  mQuantity:=0;
  mSite := TComponent(Sender).DynSite;
  try

      try

        mBO := TDynSiteForm(mSite).CurrentObject;

        // po přidání řádku provedu refresh
        mGRows := TMultiGrid(NxFindChildControl(NxGetSiteAppForm(mSite), 'grdRows'));
         mDataSet := TNxRowsObjectDataSet(mGRows.DataSource.DataSet);
         if mDataSet.IsEmpty then exit;
         mRowObject := mDataSet.CurrentObject;
         if not Assigned(mRowObject) then exit;
         if NxIsEmptyOID(mRowObject.GetFieldValueAsString('StoreCard_ID')) then exit;
         mUnitPrice:=mRowObject.GetFieldValueAsFloat('UnitPrice');
         CorrectStoreCard(mSite,mRowObject.GetFieldValueAsString('StoreCard_ID'), mQuantity, mUnitPrice);
         mRowObject.SetFieldValueAsFloat('Quantity', mQuantity);
         mRowObject.SetFieldValueAsFloat('UnitPrice', mUnitPrice);
         mGRows.DataSource.DataSet.Refresh;
      finally

      end;


  finally
  end;
end;


begin
end.