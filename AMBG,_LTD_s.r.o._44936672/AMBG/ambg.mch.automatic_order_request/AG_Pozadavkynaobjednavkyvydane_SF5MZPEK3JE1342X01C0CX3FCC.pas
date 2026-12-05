procedure InitSite_Hook(mSiteForm: TSiteForm);
  var
    mAction: TAction;
  begin
    mAction:= mSiteForm.GetNewAction;
    mAction.Name:= 'DownLimitSetNull';
    mAction.Caption:= 'Nastavit Spodní limit = 0';
    mAction.ShowControl:= True;
    mAction.ShowMenuItem:= True;
    mAction.Category:= 'tabList';
    mAction.onExecute:= @DownLimitSetNull_Click;
  end;

procedure DownLimitSetNull_Click(mAction: TAction);
  var
    mSiteForm: TSiteForm;
    mObjectSpace: TNxCustomObjectSpace;
    mDocumentList: TStringList;
    i: Integer;
    mStoreCard_ID: String;
    mStoreCard_BO: TNxCustomBusinessObject;
    mOrderRequest_ID: String;
    mOrderRequest_BO: TNxCustomBusinessObject;
  begin
    mSiteForm:= TComponent(mAction).Site;
    mObjectSpace:= mSiteForm.BaseObjectSpace;
    mDocumentList:= TStringList.Create();
    TDynSiteForm(mSiteForm).FillListWithSelectedRows(mDocumentList);
    for i:= 0 to mDocumentList.Count() - 1 do
      begin

        mOrderRequest_ID:= mDocumentList[i];
        mOrderRequest_BO:= mObjectSpace.CreateObject(Class_OrdersGeneration);
        mOrderRequest_BO.Load(mOrderRequest_ID, nil);

        mStoreCard_ID:= mOrderRequest_BO.GetFieldValueAsString('StoreCard_ID');
        mStoreCard_BO:= mObjectSpace.CreateObject(Class_StoreCard);
        mStoreCard_BO.Load(mStoreCard_ID, nil);

        mStoreCard_BO.SetFieldValueAsInteger('X_LimitForAutoIssuedOrder', 0);

        mStoreCard_BO.Save();

      end;

    ShowMessage('Změna proběhla');

  end;

begin
end.
