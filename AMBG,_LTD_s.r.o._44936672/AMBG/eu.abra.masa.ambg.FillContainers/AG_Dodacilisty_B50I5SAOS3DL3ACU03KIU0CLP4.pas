procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TAction;
begin

 { mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Doplnit pouzdra';
  mAction.Hint := 'Doplní pouzdra do dodacího listu';
  mAction.Category := 'tabList';
  mAction.OnExecute := @FillContainers;    }

  mAction2 := Self.GetNewAction;
  mAction2.ShowControl := True;
  mAction2.ShowMenuItem := True;
  mAction2.Caption := 'Doplnit pouzdra V2';
  mAction2.Hint := 'Doplní pouzdra do dodacího listu';
  mAction2.Category := 'tabList';
  mAction2.OnExecute := @FillContainers2;
end;

Procedure FillContainers(Sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mBO, mRowBO, mCardBO:TNxCustomBusinessObject;
 i,j, mIndex:integer;
 mRows:TNxCustomBusinessMonikerCollection;
 mStoreContainer_ID:string;
 mContainerList:TStringList;
 mStore_ID, mDivision_ID, mBusOrder_ID, mBusTransaction_ID, mBusProject_ID:string;
 mQuantity:Extended;
begin
 mSite:=TComponent(Sender).DynSite;
 mBO:=TDynSiteForm(mSite).CurrentObject;
 if Assigned(mBO) then begin
    if NxMessageBox('Dotaz', 'Přejete si doplnit pouzdra (obaly) do dodacího listu '+mbo.DisplayName+'?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
        mOS:=mBO.ObjectSpace;
        mContainerList:=TStringList.create;
        mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
        for i:=0 to mRows.count-1 do begin
          mRowBO:=mRows.BusinessObject[i];
          if mRowBO.GetFieldValueAsInteger('RowType')=3 then begin
          if NxIsEmptyOID(mStore_ID) then mStore_ID:=mRowBO.GetFieldValueAsString('Store_ID');
          if NxIsEmptyOID(mDivision_ID) then mDivision_ID:=mRowBO.GetFieldValueAsString('Division_ID');
          if NxIsEmptyOID(mBusOrder_ID) then mBusOrder_ID:=mRowBO.GetFieldValueAsString('BusOrder_ID');
          if NxIsEmptyOID(mBusTransaction_ID) then mBusTransaction_ID:=mRowBO.GetFieldValueAsString('BusTransaction_ID');
          if NxIsEmptyOID(mBusProject_ID) then mBusProject_ID:=mRowBO.GetFieldValueAsString('BusProject_ID');
           //if mRowBO.GetFieldValueAsInteger('StoreCard_ID.Category')=4 then mRowBO.MarkForDelete;
           mStoreContainer_ID:=mOS.SQLSelectFirstAsString('Select sc.storecard_id from storecontainers sc left join storeunits su on sc.parent_id=su.id where su.parent_id='+Quotedstr(mRowBO.GetFieldValueAsString('StoreCard_ID')),'');
           if not(NxIsEmptyOID(mStoreContainer_ID)) then begin
             if NxSearch(mContainerList.DelimitedText,mStoreContainer_ID,[srAll],1)=0 then
              mContainerList.Add(mStoreContainer_ID);
           end;
          end;
        end;
        if mContainerList.count>0 then begin
          for j:=0 to mContainerList.Count-1 do begin
            mRowBO:=mRows.AddNewObject;
            mRowBO.SetFieldValueAsInteger('RowType',2);
            mQuantity:=mOS.SQLSelectFirstAsExtended('select sum(sd2.quantity) from storedocuments2 sd2 '+
                                                    'left join storecards sc on sc.id=sd2.storecard_id '+
                                                    'left join storeunits su on su.parent_id=sc.id '+
                                                    'left join storecontainers sco on sco.parent_id=su.id '+
                                                    'where sd2.parent_id='+Quotedstr(mbo.OID)+' and sco.storecard_id='+QuotedStr(mContainerList.strings[j]),0);
            mCardBO:=mOS.CreateObject(Class_StoreCard);
            mCardBO.load(mContainerList.strings[j],nil);
            mRowBo.SetFieldValueAsString('Text',mCardBO.DisplayName);
            mCardBO.free;
            mRowBO.SetFieldValueAsFloat('Quantity',mQuantity);
            mRowBO.SetFieldValueAsString('Qunit','ks');
            mRowBO.SetFieldValueAsString('Division_ID',mDivision_ID);
            mRowBO.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
            mRowBO.SetFieldValueAsString('BusTransaction_ID',mBusTransaction_ID);
            mRowBO.SetFieldValueAsString('BusProject_ID',mBusProject_ID);
            mRowBO.SetFieldValueAsBoolean('U_Container',True);
          end;
          mbo.Save;
        mContainerList.free;
        TDynSiteForm(mSite).RefreshData;
        TDynSiteForm(mSite).ActiveDataSet.SeekID(mBO.OID);
        end;
    end;
 end;
end;

Procedure FillContainers2(Sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mBO, mRowBO, mCardBO:TNxCustomBusinessObject;
 i,j, mIndex:integer;
 mRows:TNxCustomBusinessMonikerCollection;
 mStoreContainer_ID:string;
 mContainerList:TStringList;
 mStore_ID, mDivision_ID, mBusOrder_ID, mBusTransaction_ID, mBusProject_ID:string;
 mQuantity:Extended;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 mContainerList:=TStringList.create;
 TDynSiteForm(mSite).List.GetSelectedId(mContainerList);
 if mContainerList.count>0 then begin
 //mBO:=TDynSiteForm(mSite).CurrentObject;
     mBO:=mOS.CreateObject(Class_BillOfDelivery);
     mBO.Load(mContainerList.strings[0],nil);
     if Assigned(mBO) then begin
        if NxMessageBox('Dotaz', 'Přejete si doplnit pouzdra (obaly) do dodacího listu '+mbo.DisplayName+'?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
          try


            mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
            for i:=0 to mRows.count-1 do begin
              mRowBO:=mRows.BusinessObject[i];
              if mRowBO.GetFieldValueAsInteger('RowType')=3 then begin
               mStoreContainer_ID:=mOS.SQLSelectFirstAsString('Select sc.storecard_id from storecontainers sc left join storeunits su on sc.parent_id=su.id where su.parent_id='+Quotedstr(mRowBO.GetFieldValueAsString('StoreCard_ID')),'');
               if not(NxIsEmptyOID(mStoreContainer_ID)) then mRowBO.SetFieldValueAsString('U_StoreContainerID',mStoreContainer_ID);
              end;
            end;
            mBO.Save;
            TDynSiteForm(mSite).RefreshData;
            TDynSiteForm(mSite).ActiveDataSet.SeekID(mBO.OID);
           except
            NxShowSimpleMessage('Něco se nepovedlo: '+#13#10+ExceptionMessage,mSite);
           end;
        end;
     end;
 end;
end;
begin
end.