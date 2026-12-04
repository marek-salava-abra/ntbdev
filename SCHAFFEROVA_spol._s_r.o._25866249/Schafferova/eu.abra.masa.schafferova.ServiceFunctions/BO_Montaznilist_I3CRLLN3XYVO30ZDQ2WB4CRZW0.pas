{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mRows, mOTRows:TNxCustomBusinessMonikerCollection;
 i:integer;
 mRowBO, mBO, mLog:TNxCustomBusinessObject;
 mQuantity, mQuantity111, mQuantityTech, mRequestQuantity:Extended;
 mOS:TNxCustomObjectSpace;
 mOrderRequest_ID, mOrderRow_ID, mOutgoingTransfer_ID:string;
 mHeaderCreated:Boolean;
 mOTBO, mOTRowBO, mUserXLink:TNxCustomBusinessObject;
begin
 if (self.GetFieldValueAsInteger('AssemblyState')=1) then begin
 mOS:=self.ObjectSpace;
 mHeaderCreated:=false;
 mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
 //mOutgoingTransfer_ID:=mOS.SQLSelectFirstAsString('Select Destination_ID from UserXLinks where Source_ID='+QuotedStr(self.OID)+' and SourceCLSID='+Quotedstr(Class_ServiceAssemblyForm)+' and DestinationCLSID='+QuotedStr(Class_OutgoingTransfer),'');
 for i:=0 to mRows.Count-1 do begin
   mRowBO:=mRows.BusinessObject[i];
   if (mRowBO.GetFieldValueAsInteger('ItemType')=1) and not(osDeleted in mrowbo.State) then begin  //doplněn stav 1
    if NxGetActualUserID(mOS)='SUPER00000' then
    NxShowSimpleMessage(FloatToStr(mRowBO.GetFieldValueAsFloat('MaterialOnStockState'))+'  '+ mRowBO.GetFieldValueAsString('StoreCard_ID.code'),nil);
    if true then begin
     mOrderRequest_ID:='';
    //if mRowBO.GetFieldValueAsFloat('MaterialOnStockState')<1 then begin
      mQuantity:=mOS.SQLSelectFirstAsExtended('Select sum(Quantity-bookedquantity) from storesubcards where storecard_id='+QuotedStr(mRowBO.GetFieldValueAsString('StoreCard_ID')),0);
      mQuantity111:=GetAvailableQTY(mOS,'6510000101',mRowBO.GetFieldValueAsString('StoreCard_ID'));
      //mQuantityTech:= GetAvailableQTY(mOS,Self.GetFieldValueAsString('ResponsibleRole_ID.X_Store_ID'),mRowBO.GetFieldValueAsString('StoreCard_ID'));
      mQuantityTech:= GetAvailableQTY(mOS,mRowBO.GetFieldValueAsString('Store_ID'),mRowBO.GetFieldValueAsString('StoreCard_ID'));
      if NxGetActualUserID(mOS)='SUPER00000' then NxShowSimpleMessage('množství na skladech ' +FloatToStr(mQuantity),nil);
      mOrderRequest_ID:=mOS.SQLSelectFirstAsString('Select ID from ORDERSREQUESTS where X_ServiceAssemblyFormRowID='+QuotedStr(mRowBO.OID),'');
      mOrderRow_ID:=mOS.SQLSelectFirstAsString('Select id from issuedorders2 where storecard_id='+QuotedStr(mRowBO.GetFieldValueAsString('StoreCard_ID'))+' and BusProject_ID='+
                                                  QuotedStr(self.GetFieldValueAsString('ServiceDocument_ID.BusProject_ID')),'');
      if mQuantity=0 then begin
        if NxGetActualUserID(mOS)='SUPER00000' then NxShowSimpleMessage('poz: '+mOrderRequest_ID+' order: '+mOrderRow_ID,nil);
        if NxIsEmptyOID(mOrderRequest_ID) and NxIsEmptyOID(mOrderRow_ID) then begin
          mBO:=mos.CreateObject(Class_OrdersGeneration);
          mBO.New;
          mBO.Prefill;
          mbo.SetFieldValueAsString('StoreCard_ID', mRowBO.GetFieldValueAsString('StoreCard_ID'));
          mbo.SetFieldValueAsString('Store_ID', mRowBO.GetFieldValueAsString('Store_ID'));
          mBO.SetFieldValueAsFloat('Quantity',mRowBO.GetFieldValueAsFloat('Quantity'));
          mBO.SetFieldValueAsString('BusTransaction_ID',self.GetFieldValueAsString('ServiceDocument_ID.BusTransaction_ID'));
          mBO.SetFieldValueAsString('BusProject_ID',self.GetFieldValueAsString('ServiceDocument_ID.BusProject_ID'));
          mBO.SetFieldValueAsString('Firm_ID',mRowBO.GetFieldValueAsString('StoreCard_ID.MainSupplier_ID.Firm_ID'));
          mBO.SetFieldValueAsDateTime('RequestedDelivery$DATE',Date);
          mBO.SetFieldValueAsString('X_ServiceAssemblyFormRowID',mRowBO.OID);
          mbo.save;
          mOrderRequest_ID:=mBO.oid;
          mbo.free;
        end;
      end;
      mOutgoingTransfer_ID:=mOS.SQLSelectFirstAsString('Select parent_id from storedocuments2 where BusProject_ID='+QuotedStr(self.GetFieldValueAsString('ServiceDocument_ID.BusProject_ID'))+
                                                       ' and storecard_id='+QuotedStr(mRowBO.GetFieldValueAsString('StoreCard_ID'))+' and flowtype=''22'' ','');
      if NxIsEmptyOID(mOutgoingTransfer_ID) and NxIsEmptyOID(mOrderRequest_ID) and NxIsEmptyOID(mOrderRow_ID) then begin
       if NxGetActualUserID(mOS)='SUPER00000' then NxShowSimpleMessage('58 budu tvořit převodku výdej pro '+mRowBO.GetFieldValueAsString('StoreCard_ID.code'), nil);
        if (mQuantity111>=mRowBO.GetFieldValueAsFloat('Quantity')) {and (mQuantityTech<mRowBO.GetFieldValueAsFloat('Quantity'))} then begin
         if NxGetActualUserID(mOS)='SUPER00000' then NxShowSimpleMessage('množství 111 '+FloatToStr(mQuantity111)+' množství řádek '+FloatToStr(mRowBO.GetFieldValueAsFloat('Quantity')),nil);
         if mHeaderCreated then begin
           mOTRowBO:=mOTRows.AddNewObject;
           mOTRowBO.prefill;
           mOTRowBO.SetFieldValueAsString('Store_ID','6510000101');
           mOTRowBO.SetFieldValueAsString('StoreCard_ID', mRowBO.GetFieldValueAsString('StoreCard_ID'));
           mOTRowBO.SetFieldValueAsFloat('Quantity',mRowBO.GetFieldValueAsFloat('Quantity'));
           mOTRowBO.SetFieldValueAsString('Division_ID',self.GetFieldValueAsString('ServiceDocument_ID.Division_ID'));
           mOTRowBO.SetFieldValueAsString('BusTransaction_ID',self.GetFieldValueAsString('ServiceDocument_ID.BusTransaction_ID'));
           mOTRowBO.SetFieldValueAsString('BusProject_ID',self.GetFieldValueAsString('ServiceDocument_ID.BusProject_ID'));
         End else begin
           mOTBO:=mOS.CreateObject(Class_OutgoingTransfer);
           mOTBO.New;
           mOTBO.Prefill;
           mOTBO.SetFieldValueAsString('DocQueue_ID','BFG0000101');
           mOTBO.SetFieldValueAsString('Firm_ID',self.GetFieldValueAsString('ServiceDocument_ID.Firm_ID'));
           mOTBO.SetFieldValueAsString('FirmOffice_ID',self.GetFieldValueAsString('ServiceDocument_ID.FirmOffice_ID'));
           mOTBO.SetFieldValueAsString('Description',self.GetFieldValueAsString('ServiceDocument_ID.BusProject_ID.Code'));
           mHeaderCreated:=true;
           mOTRows:=mOTBO.GetLoadedCollectionMonikerForFieldCode(mOTBO.GetFieldCode('Rows'));
           mOTRowBO:=mOTRows.AddNewObject;
           mOTRowBO.Prefill;
           mOTRowBO.SetFieldValueAsString('Store_ID','6510000101');
           mOTRowBO.SetFieldValueAsString('StoreCard_ID', mRowBO.GetFieldValueAsString('StoreCard_ID'));
           mOTRowBO.SetFieldValueAsFloat('Quantity',mRowBO.GetFieldValueAsFloat('Quantity'));
           mOTRowBO.SetFieldValueAsString('Division_ID',self.GetFieldValueAsString('ServiceDocument_ID.Division_ID'));
           mOTRowBO.SetFieldValueAsString('BusTransaction_ID',self.GetFieldValueAsString('ServiceDocument_ID.BusTransaction_ID'));
           mOTRowBO.SetFieldValueAsString('BusProject_ID',self.GetFieldValueAsString('ServiceDocument_ID.BusProject_ID'));
         end;
        end;
       if mQuantity111<mRowBO.GetFieldValueAsFloat('Quantity') then begin
          if NxGetActualUserID(mOS)='SUPER00000' then NxShowSimpleMessage('91 množství 111 '+FloatToStr(mQuantity111)+' množství řádek '+FloatToStr(mRowBO.GetFieldValueAsFloat('Quantity')),nil);
          mOrderRequest_ID:=mOS.SQLSelectFirstAsString('Select ID from ORDERSREQUESTS where X_ServiceAssemblyFormRowID='+QuotedStr(mRowBO.OID),'');
          mOrderRow_ID:=mOS.SQLSelectFirstAsString('Select id from issuedorders2 where storecard_id='+QuotedStr(mRowBO.GetFieldValueAsString('StoreCard_ID'))+' and BusProject_ID='+
                                                    QuotedStr(self.GetFieldValueAsString('ServiceDocument_ID.BusProject_ID')),'');
          if NxGetActualUserID(mOS)='SUPER00000' then NxShowSimpleMessage('Row 96 Poz: '+mOrderRequest_ID+' order: '+mOrderRow_ID,nil);
          if NxIsEmptyOID(mOrderRequest_ID) and NxIsEmptyOID(mOrderRow_ID) then begin
            mBO:=mos.CreateObject(Class_OrdersGeneration);
            mBO.New;
            mBO.Prefill;
            mbo.SetFieldValueAsString('StoreCard_ID', mRowBO.GetFieldValueAsString('StoreCard_ID'));
            mbo.SetFieldValueAsString('Store_ID', mRowBO.GetFieldValueAsString('Store_ID'));
            mBO.SetFieldValueAsFloat('Quantity',mRowBO.GetFieldValueAsFloat('Quantity')-mQuantity111);
            mBO.SetFieldValueAsString('BusTransaction_ID',self.GetFieldValueAsString('ServiceDocument_ID.BusTransaction_ID'));
            mBO.SetFieldValueAsString('BusProject_ID',self.GetFieldValueAsString('ServiceDocument_ID.BusProject_ID'));
            mBO.SetFieldValueAsString('Firm_ID',mRowBO.GetFieldValueAsString('StoreCard_ID.MainSupplier_ID.Firm_ID'));
            mBO.SetFieldValueAsDateTime('RequestedDelivery$DATE',Date);
            mBO.SetFieldValueAsString('X_ServiceAssemblyFormRowID',mRowBO.OID);
            mbo.save;
            mOrderRequest_ID:=mbo.OID;
            mbo.free;
          end;
         if mHeaderCreated then begin
           mOTRowBO:=mOTRows.AddNewObject;
           mOTRowBO.prefill;
           mOTRowBO.SetFieldValueAsString('Store_ID','6510000101');
           mOTRowBO.SetFieldValueAsString('StoreCard_ID', mRowBO.GetFieldValueAsString('StoreCard_ID'));
           mOTRowBO.SetFieldValueAsFloat('Quantity',mQuantity111);
           mOTRowBO.SetFieldValueAsString('Division_ID',self.GetFieldValueAsString('ServiceDocument_ID.Division_ID'));
           mOTRowBO.SetFieldValueAsString('BusTransaction_ID',self.GetFieldValueAsString('ServiceDocument_ID.BusTransaction_ID'));
           mOTRowBO.SetFieldValueAsString('BusProject_ID',self.GetFieldValueAsString('ServiceDocument_ID.BusProject_ID'));
         End else begin
           mOTBO:=mOS.CreateObject(Class_OutgoingTransfer);
           mOTBO.New;
           mOTBO.Prefill;
           mOTBO.SetFieldValueAsString('DocQueue_ID','BFG0000101');
           mOTBO.SetFieldValueAsString('Firm_ID',self.GetFieldValueAsString('ServiceDocument_ID.Firm_ID'));
           mOTBO.SetFieldValueAsString('FirmOffice_ID',self.GetFieldValueAsString('ServiceDocument_ID.FirmOffice_ID'));
           mOTBO.SetFieldValueAsString('Description',self.GetFieldValueAsString('ServiceDocument_ID.BusProject_ID.Code'));
           mHeaderCreated:=true;
           mOTRows:=mOTBO.GetLoadedCollectionMonikerForFieldCode(mOTBO.GetFieldCode('Rows'));
           mOTRowBO:=mOTRows.AddNewObject;
           mOTRowBO.Prefill;
           mOTRowBO.SetFieldValueAsString('Store_ID','6510000101');
           mOTRowBO.SetFieldValueAsString('StoreCard_ID', mRowBO.GetFieldValueAsString('StoreCard_ID'));
           mOTRowBO.SetFieldValueAsFloat('Quantity',mQuantity111);
           mOTRowBO.SetFieldValueAsString('Division_ID',self.GetFieldValueAsString('ServiceDocument_ID.Division_ID'));
           mOTRowBO.SetFieldValueAsString('BusTransaction_ID',self.GetFieldValueAsString('ServiceDocument_ID.BusTransaction_ID'));
           mOTRowBO.SetFieldValueAsString('BusProject_ID',self.GetFieldValueAsString('ServiceDocument_ID.BusProject_ID'));
         end;

       end;
      end;

    end;
   end;
  end;
 end;
 if Assigned(mOTBO) then begin
  try
   mOTBO.save;
   mUserXLink:=mOS.CreateObject(Class_UserXLink);
   mUserXLink.new;
   mUserXLink.SetFieldValueAsString('SourceCLSID',Class_ServiceAssemblyForm);
   mUserXLink.SetFieldValueAsString('Source_ID', self.OID);
   mUserXLink.SetFieldValueAsString('DestinationCLSID', Class_OutgoingTransfer);
   mUserXLink.SetFieldValueAsString('Destination_ID', mOTBO.OID);
   mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
   mUserXLink.SetFieldValueAsString('Description','Převod pro '+self.GetFieldValueAsString('ServiceDocument_ID.BusProject_ID.Code'));
   mUserXLink.save;
   mUserXLink.free;
  except
      mLog:=mOS.CreateObject(Class_PRFLog);
      mLog.new;
      mlog.prefill;
      mLog.SetFieldValueAsString('DocQueue_ID','BFS0000101');
      mLog.SetFieldValueAsString('Code', 'TvorbaOT');
      mLog.SetFieldValueAsString('Note', 'Položka' + nxCrLf + ExceptionMessage);
      mlog.save;
    //
  end;
  //mOTBO.free;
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