uses 'eu.abra.OVtoOP.dialog';

procedure InitSite_Hook(Self: TSiteForm);
var
  mBut: TBasicAction;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;
mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := 'Vytvoření OP';
mBut.Category := 'tabList';
mBut.OnExecute := @CreateROfromIO;
end;

procedure CreateROFromIO(Sender: TObject);
var mSite : TSiteForm;
mIssuedOrder, mReceivedOrder, mReceivedOrderRow,mRel:TNxCustomBusinessObject;
mIORows, mRORows, mRORowsForInsert:TNxCustomBusinessMonikerCollection;
i:Integer;
mFirm_id, mStore_ID, mDocQueue_ID, mDivision_ID, mSQL:String;

begin
  mSite := NxFindSiteForm(TComponent(Sender));
  mIssuedOrder:=TDynSiteForm(mSite).CurrentObject;
  mIORows:=mIssuedOrder.GetLoadedCollectionMonikerForFieldCode(mIssuedOrder.GetFieldCode('Rows'));
  if NxMessageBox('Dotaz', 'Přejete vytvořit objednávku přijatou z '+mIssuedOrder.DisplayName+'?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
  mFirm_id:=mIssuedOrder.GetFieldValueAsString('Firm_ID');
  mDivision_ID:= mIORows.BusinessObject[0].GetFieldValueAsString('Division_ID');
  if GetText(msite,mfirm_id,mstore_id,mDocQueue_ID, mDivision_ID) then begin
  //ShowMessage(mDocQueue_ID+' '+mStore_ID);
  mReceivedOrder:=mIssuedOrder.ObjectSpace.CreateObject(Class_ReceivedOrder);
  mReceivedOrder.New;
  mReceivedOrder.Prefill;
  mReceivedOrder.SetFieldValueAsString('Firm_ID',mFirm_id);
  mReceivedOrder.SetFieldValueAsString('DocQueue_ID',mDocQueue_ID);
  mRORows:=mReceivedOrder.GetCollectionMonikerForFieldCode(mReceivedOrder.GetFieldCode('Rows'));
  for i:=0 to mIORows.count-1 do begin
     //NxShowMessage('info',mIORows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID.Name'),mdWarning,true,msite);
     if mIORows.BusinessObject[i].GetFieldValueAsInteger('RowType')=3 then begin
       mReceivedOrderRow:=mRORows.AddNewObject;
       mReceivedOrderRow.SetFieldValueAsInteger('RowType',mIORows.BusinessObject[i].GetFieldValueAsInteger('RowType'));
       mReceivedOrderRow.SetFieldValueAsString('Store_ID',mStore_ID);
       mReceivedOrderRow.SetFieldValueAsString('StoreCard_ID',mIORows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID'));
       mReceivedOrderRow.SetFieldValueAsFloat('Quantity',mIORows.BusinessObject[i].GetFieldValueAsFloat('Quantity'));
       mReceivedOrderRow.SetFieldValueAsFloat('UnitPrice',mIORows.BusinessObject[i].GetFieldValueAsFloat('UnitPrice'));
       mReceivedOrderRow.SetFieldValueAsFloat('VatRate',mIORows.BusinessObject[i].GetFieldValueAsFloat('VatRate'));
       mReceivedOrderRow.SetFieldValueAsString('Division_ID',mDivision_ID);
       mReceivedOrderRow.SetFieldValueAsString('BusOrder_ID',mIORows.BusinessObject[i].GetFieldValueAsString('BusOrder_ID'));
       mReceivedOrderRow.SetFieldValueAsString('BusTransaction_ID',mIORows.BusinessObject[i].GetFieldValueAsString('BusTransaction_ID'));
       mReceivedOrderRow.SetFieldValueAsString('BusProject_ID',mIORows.BusinessObject[i].GetFieldValueAsString('BusProject_ID'));
       mReceivedOrderRow.SetFieldValueAsString('X_Parent_ID',mIssuedOrder.OID);
       mReceivedOrderRow.SetFieldValueAsString('X_ID',mIORows.BusinessObject[i].OID);
     end;

     //mIORows.BusinessObject[i].SetFieldValueAsString('Provide_ID',mReceivedOrder.OID);
     //mIORows.BusinessObject[i].SetFieldValueAsString('ProvideRow_ID',mReceivedOrderRow.OID);
  
  end;
  mReceivedOrder.save;

  mRORowsForInsert:=mReceivedOrder.GetLoadedCollectionMonikerForFieldCode(mReceivedOrder.GetFieldCode('Rows'));
  for i:=0 to mRORowsForInsert.count-1 do begin
    mSQL := 'INSERT INTO ReceivedOrdersToIssuedOrders (SourceHeader_ID, Source_ID,TargetHeader_ID,Target_ID,Quantity) values('+''''+ mRORowsForInsert.BusinessObject[i].GetFieldValueAsString('Parent_ID')+''',''' + mRORowsForInsert.BusinessObject[i].OID
              + ''',''' + mRORowsForInsert.BusinessObject[i].GetFieldValueAsString('X_parent_ID')+''',''' + mRORowsForInsert.BusinessObject[i].GetFieldValueAsString('X_ID')+ ''',' + NxFloatToIBStr(mRORowsForInsert.BusinessObject[i].GetFieldValueAsFloat('Quantity'))+')';
     mIssuedOrder.ObjectSpace.SQLExecute(mSql);
  
  end;
  
  //mIssuedOrder.Save;
  mReceivedOrder.Save;
  mReceivedOrder.Free;
  end;
  NxShowSimpleMessage('Dokončeno',msite);
  end;
end;



begin
end.