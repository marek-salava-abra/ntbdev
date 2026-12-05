procedure AfterSave_Hook(mBillOfDelivery_BO: TNxCustomBusinessObject);
  var
    mBillOfDeliveryRowList: TNxCustomBusinessMonikerCollection;
    mBillOfDeliveryRow_BO: TNxCustomBusinessObject;
    mStore_ID: String;
    mStore_BO: TNxCustomBusinessObject;
    i: Integer;
  begin
    try
      OutputDebugString('Ukladam DL tak nastavuji na sklad Datum posledniho prodeje');
      mBillOfDeliveryRowList:= mBillOfDelivery_BO.GetLoadedCollectionMonikerForFieldCode(mBillOfDelivery_BO.GetFieldCode('Rows'));
      for i:= 0 to mBillOfDeliveryRowList.Count() - 1 do
        begin
          mBillOfDeliveryRow_BO:= mBillOfDeliveryRowList.BusinessObject(i);
          if(mBillOfDeliveryRow_BO.GetFieldValueAsInteger('RowType') = 3) then
            begin
              mStore_ID:= mBillOfDeliveryRow_BO.GetFieldValueAsString('Store_ID');
              mStore_BO:= mBillOfDeliveryRow_BO.ObjectSpace.CreateObject(Class_Store);
              mStore_BO.Load(mStore_ID, nil);
              mStore_BO.SetFieldValueAsDateTime('X_PosledniHlaseniProdeje', Now());
              mStore_BO.Save();
            end;
        end;
    except
      OutputDebugString(ExceptionMessage);
    end;
  end;

begin
end.