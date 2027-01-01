
uses
    'eu.abra.eshop.const', 'eu.abra.eshop.fce';
    
    
function PrintDocument(Self: TNxWebServicesHelper;DocumentType: Integer;DocumentID: String):String;

begin
   Result:=DocumentID;
end;


function PrintOrder(Self: TNxWebServicesHelper;Order_ID: String):String;
Var
 mFileName, mSQL:STring;
 moutputlist, mResultList:TStringList;
 mContext:TNxContext;
 mOS:TNxCustomObjectSpace;
begin
 mOS:=self.ObjectSpace;
 mResultList:=TStringList.Create;
 mOutputList:=TStringList.Create;
 mContext := NxCreateContext(mOS);                                                                                      mFileName:=Order_ID+'.pdf';
  if not(NxIsEmptyOID(Order_ID)) then mResultList.Add(Order_ID);
  if mResultList.count>0 then begin
       CFxReportManager.PrintByIDs(self.Context,mResultList,'40V53DORW3DL342X01C0CX3FCC','1200000101',rtoFile,pekPDF,'C:\eshop\',mFileName);
        if FileExists('C:\eshop\'+ mFileName) then begin
          Result:=MakeOutputStreamFromFile('c:\eshop\' + mFileName, False);
          //mOutputList.Clear;
          //mOutputList.LoadFromFile('E:\ABRA\PAPILLONS\ABRAG2\eshop\'+mFileName);
          //Result:=EncodeBase64(mOutputList.text);
        end;
  end;
  DeleteFile('C:\eshop\' + mFileName);
  mContext.Free;
  mResultList.Free;
  mOutputList.Free;

end;



function PrintInvoice(Self: TNxWebServicesHelper;Invoice_ID: String):String;
Var
 mFileName, mSQL:STring;
 moutputlist, mResultList:TStringList;
 mContext:TNxContext;
 mOS:TNxCustomObjectSpace;
begin
 mOS:=self.ObjectSpace;
 mResultList:=TStringList.Create;
 mOutputList:=TStringList.Create;
 mContext := NxCreateContext(mOS);
  mFileName:=Invoice_ID+'.pdf';
  if not(NxIsEmptyOID(Invoice_ID)) then mResultList.Add(Invoice_ID);
  if mResultList.count>0 then begin
       NxPrintByIDs(self.Context,mResultList,'40SBPEINEFD13ACM03KIU0CLP4','2100000101',rtoFile,pekPDF,'C:\eshop\',mFileName);
        if FileExists('C:\eshop\'+ mFileName) then begin
          Result:=MakeOutputStreamFromFile('c:\eshop\' + mFileName, False);
          //mOutputList.Clear;
          //mOutputList.LoadFromFile('E:\ABRA\PAPILLONS\ABRAG2\eshop\'+mFileName);
          //Result:=EncodeBase64(mOutputList.text);
        end;
  end;
  DeleteFile('C:\eshop\' + mFileName);
  mContext.Free;
  mResultList.Free;
  mOutputList.Free;

end;




function GetOrders(Self: TNxWebServicesHelper;Firm_ID: String):String;
Var
 mFileName, mSQL:STring;
 moutputlist, mResultList:TStringList;
 mContext:TNxContext;
 mOS:TNxCustomObjectSpace;
begin
 mOS:=self.ObjectSpace;
 mResultList:=TStringList.Create;
 mOutputList:=TStringList.Create;
 mContext := NxCreateContext(mOS);
  mSQL:='select id from receivedorders where docqueue_id=''%s'' and firm_ID=''%s'' ';
  mFileName:='c:\eshop\Orders2.xml';
  mos.SQLSelect(Format(mSQL,[cdocqueue_id,Firm_ID]),mResultList);
  if mResultList.count>0 then begin
       CFxReportManager.ExportByIDs(mContext,mResultList,'40V53DORW3DL342X01C0CX3FCC','6100000101',0,'',mFileName);
        if FileExists(mFileName) then begin
        mOutputList.Clear;
          mOutputList.LoadFromFile(mFileName);
          Result:=EncodeBase64(TEncoding.Unicode.GetBytes(mOutputList.text));
        end;
  end;
  DeleteFile(mFileName);
  mContext.Free;
  mResultList.Free;
  mOutputList.Free;

end;

function GetOrderRows(Self: TNxWebServicesHelper;Order_ID: String):String;
Var
 mFileName, mSQL:STring;
 moutputlist, mResultList:TStringList;
 mContext:TNxContext;
 mOS:TNxCustomObjectSpace;
begin
 mOS:=self.ObjectSpace;
 mResultList:=TStringList.Create;
 mOutputList:=TStringList.Create;
 mContext := NxCreateContext(mOS);
  mFileName:='c:\eshop\Orders3.xml';
  if not(NxIsEmptyOID(Order_ID)) then mResultList.Add(Order_ID);
  if mResultList.count>0 then begin
       CFxReportManager.ExportByIDs(mContext,mResultList,'40V53DORW3DL342X01C0CX3FCC','7100000101',0,'',mFileName);
        if FileExists(mFileName) then begin
        mOutputList.Clear;
          mOutputList.LoadFromFile(mFileName);
          Result:=EncodeBase64(TEncoding.Unicode.GetBytes(mOutputList.text));
        end;
  end;
  DeleteFile(mFileName);
  mContext.Free;
  mResultList.Free;
  mOutputList.Free;

end;

function InsertFirm(Self: TNxWebServicesHelper;XMLinput: String):String;
var
 mXMLinput:string;
 mXMLHead : TNxScriptingXMLWrapper;
 mFirm, mFirmOffice: TNxCustomBusinessObject;
 mOS: TNxCustomObjectSpace;
 mFirm_ID: String;
 mList, mResultList:TStringList;
 i,j,d,f : integer;
 AResult, mFirmOfficeName, mFileName:String;
 mObjectSpace: TNxCustomObjectSpace;
 mContext: TNxContext;
 mOutputList: TStringList;
 mBool:Boolean;
 mColl : TNxCustomBusinessMonikerCollection;
begin
 Result:='';
 mOS:=self.ObjectSpace;
 mXMLHead := TNxScriptingXMLWrapper.Create;
 //mXMLinput:=DecodeBase64(XMLInput);
 mList:=TStringList.Create;
 mOutputList:=TStringList.Create;
 mResultList:=Tstringlist.create;
 //ShowMessage(mXMLInput);
 mXMLHead.loadFromBytes(DecodeBase64(XMLinput));
    for i:=0 to mXMLHead.getElementsCountInArray('client')-1 do begin
    mFirm:=mos.CreateObject(Class_Firm);
    mfirm.New;
    mfirm.Prefill;
    mFirm.SetFieldValueAsString('Name',Trim(mXMLHead.getElementAsString('client['+inttostr(i)+'].invoicedata.name')));
    mFirm.SetFieldValueAsString('VatIdentNumber',Trim(mXMLHead.getElementAsString('client['+inttostr(i)+'].invoicedata.dic')));
    mFirm.SetFieldValueAsString('OrgIdentNumber',Trim(mXMLHead.getElementAsString('client['+inttostr(i)+'].invoicedata.ic')));
    mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('PostCode',Trim(mXMLHead.getElementAsString('client['+inttostr(i)+'].invoicedata.zip')));
    mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('City',Trim(mXMLHead.getElementAsString('client['+inttostr(i)+'].invoicedata.city')));
    mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('Street',Trim(mXMLHead.getElementAsString('client['+inttostr(i)+'].invoicedata.street')));
    mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber1',Trim(mXMLHead.getElementAsString('client['+inttostr(i)+'].invoicedata.tel')));
    mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('Email',Trim(mXMLHead.getElementAsString('client['+inttostr(i)+'].invoicedata.email')));
    mFirm.SetFieldValueAsString('DealerCategory_ID','1000000101');
    mFirm.SetFieldValueAsString('X_TransportationType_ID','2100000101');
    mFirm.SetFieldValueAsString('X_PaymentType_ID','4000000101');
    mFirm.SetFieldValueAsBoolean('X_reg_eshop',true);
    if not(NxIsBlank(Trim(mXMLHead.getElementAsString('client['+inttostr(i)+'].invoicedata.password')))) then mFirm.SetFieldValueAsString('U_MD5_password',Trim(mXMLHead.getElementAsString('client['+inttostr(i)+'].invoicedata.password')));
      if mXMLHead.getElementsCountInArray('client['+inttostr(i)+'].deliverydata')>0 then begin
          mColl := mFirm.GetCollectionMonikerForFieldCode(mFirm.GetfieldCode('FirmOffices'));
          mFirmOffice:=mColl.AddNewObject;
          mFirmOffice.SetFieldValueAsString('Name', mXMLHead.getElementAsString('client['+inttostr(i)+'].deliverydata.name'));
          mFirmOffice.SetFieldValueAsBoolean('SynchronizeAddress', False);
          mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('City',mXMLHead.getElementAsString('client['+inttostr(i)+'].deliverydata.city'));
          mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PostCode',mXMLHead.getElementAsString('client['+inttostr(i)+'].deliverydata.zip'));
          mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('Street',mXMLHead.getElementAsString('client['+inttostr(i)+'].deliverydata.Street'));
          mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber1',mXMLHead.getElementAsString('client['+inttostr(i)+'].deliverydata.tel'));
      end;
    mfirm.Save;
    mResultList.Add(mFirm.OID);
    mfirm.free;
    
    
    end;



  mObjectSpace := Self.ObjectSpace;
  mContext := NxCreateContext(mObjectSpace);
  mFileName:=Confilename2;
  if mResultList.count>0 then begin
       CFxReportManager.ExportByIDs(mContext,mResultList,conDynSource2,conExportID2,0,'',mFileName);
        if FileExists(mFileName) then begin
        mOutputList.Clear;
          mOutputList.LoadFromFile(mFileName);
          //Result:=mOutputList.Text;
          Result:=EncodeBase64(TEncoding.Unicode.GetBytes(mOutputList.text));
        end;
  end;
  //DeleteFile(mFileName);
  mContext.Free;
  mResultList.Free;
  mOutputList.Free;
end;


function InsertOrder(Self: TNxWebServicesHelper; var XMLinput: String): String;
Var
 mXMLinput:string;
 mXMLHead : TNxScriptingXMLWrapper;
 mReceivedOrderBO, mReceivedOrderRowBO: TNxCustomBusinessObject;
 mFirm, mFirmOffice, mStoreCard, mFirmPerson, mPerson: TNxCustomBusinessObject;
 mRows, mColl : TNxCustomBusinessMonikerCollection;
 mOS: TNxCustomObjectSpace;
 mFirm_ID, mFirmOffice_ID, mStoreCard_ID, mQuantity, mPrice, mPerson_ID, mPer_ID, mOrder_ID: String;
 mQuantityDouble, mPriceDouble :Double;
 mList, mResultList:TStringList;
 i,j,d,f : integer;
 AResult, mFirmOfficeName, mFileName:String;
 mObjectSpace: TNxCustomObjectSpace;
 mContext: TNxContext;
 mOutputList: TStringList;
 mBool:Boolean;
 
begin
 Aresult:='';
 Result:='';
 mOS:=self.ObjectSpace;
 mXMLHead := TNxScriptingXMLWrapper.Create;
 //mXMLinput:=DecodeBase64(XMLInput);
 mList:=TStringList.Create;
 mOutputList:=TStringList.Create;
 mResultList:=Tstringlist.create;
 //ShowMessage(mXMLInput);
 mXMLHead.loadFromBytes(DecodeBase64(XMLinput));
 try
   mXMLHead.saveToFile('c:\eshop\orders\'+mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.id')+'.xml');
 finally
 end;
    for i:=0 to mXMLHead.getElementsCountInArray('order')-1 do begin
    mOrder_ID:= scrOrder_ID(mOS,'ExternalNumber',mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.id'));
    if not(NxIsEmptyOID(mOrder_ID)) then begin
      mReceivedOrderBO:=mOS.CreateObject(Class_ReceivedOrder);
      mReceivedOrderBO.Load(mOrder_ID,nil);
      mResultList.Add(mReceivedOrderBO.OID);
      mReceivedOrderBO.Free;
    end;
    if NxIsEmptyOID(mOrder_ID) then begin
    mFirm_ID:='';
    mFirmOffice_ID:='';
    mPerson_ID:='';
    mFirm_ID:= mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.firm_system_id');
    mPerson_ID:=mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.person_system_id');
    mReceivedOrderBO:=mOS.CreateObject('01CPMINJW3DL342X01C0CX3FCC');
    mReceivedOrderBO.New;
    mReceivedOrderBO.Prefill;
    mReceivedOrderBO.SetFieldValueAsString('DocQueue_ID',cDocqueue_ID);
    if (mXMLHead.getElementsCountInArray('order['+inttostr(i)+'].invoicedata')>0) and NxIsEmptyOID(mfirm_id) then begin
      if NxIsEmptyOID(mfirm_id) and not(NxIsBlank(Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.ic')))) then scrFirm_ID(mOS,'OrgIdentNumber', Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.ic')));
      if NxIsEmptyOID(mfirm_id)  and not(NxIsBlank(Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.dic')))) then scrFirm_ID(mOS,'VatIdentNumber', Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.dic')));
      if not(NxIsBlank(Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.firm')))) then mFirm_ID:=scrFirm_ID(mOS,'Name', Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.firm')));

    end;
    if NxIsEmptyOID(mfirm_id) then mFirm_ID:=scrFirm_ID(mOS,'Name', Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.name')));
    if NxIsEmptyOID(mFirm_ID) then begin
      mFirm:= mOS.CreateObject('4K3EXM5PQBCL35CH000ILPWJF4');
      mFirmOffice:= mOS.CreateObject('AT011EZZ5DFO115YJ1HCZJDXJ4');
       mFirm.New;
       mFirm.Prefill;
       if not(NxIsBlank(Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.firm')))) then mFirm.SetFieldValueAsString('name',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.firm')));
       if (NxIsBlank(Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.firm')))) then mFirm.SetFieldValueAsString('Name',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.name')));
       mFirm.SetFieldValueAsString('VatIdentNumber',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.dic')));
       mFirm.SetFieldValueAsString('OrgIdentNumber',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.ic')));
       mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('PostCode',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.zip')));
       mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('City',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.city')));
       mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('Street',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.street')));
       mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber1',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.tel')));
       mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('Email',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.email')));
       if not(NxIsEmptyOID(mXMLHead.getElementAsString('order['+inttostr(i)+'].transport.system_id'))) then mFirm.SetFieldValueAsString('X_TransportationType_ID',mXMLHead.getElementAsString('order['+inttostr(i)+'].transport.system_id'));
       if not(NxIsEmptyOID(mXMLHead.getElementAsString('order['+inttostr(i)+'].payment.system_id'))) then mFirm.SetFieldValueAsString('X_PaymentType_ID',mXMLHead.getElementAsString('order['+inttostr(i)+'].payment.system_id'));
       if not(NxIsBlank(Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.password')))) then mFirm.SetFieldValueAsString('U_MD5_password',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.password')));
       mfirm.Save;
       mFirm_ID:=mFirm.OID;
       mFirm.Free;
    end;
    if not(NxIsEmptyOID(mFirm_ID)) then begin
        if mXMLHead.getElementsCountInArray('order['+inttostr(i)+'].deliverydata')>0 then begin
         mFirm:= mOS.CreateObject('4K3EXM5PQBCL35CH000ILPWJF4');
         mFirmOffice:= mOS.CreateObject('AT011EZZ5DFO115YJ1HCZJDXJ4');
         mFirm.Load(mFirm_ID,nil);
         mColl := mFirm.GetLoadedCollectionMonikerForFieldCode(mFirm.GetfieldCode('FirmOffices'));
           if not(NxIsEmptyOID(mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.system_ID')))
           then begin

              for d:=0 to mColl.Count-1 do begin
               // if NxSearch(mcoll.BusinessObject[d].GetFieldValueAsString('Name'),Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.name')+' '+mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.surname')),[srAll],0)>0 then
                if mcoll.BusinessObject[d].OID=mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.System_ID') then begin
                mFirmOfficeName:=Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.name')+' '+mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.surname'));
                if not(nxisblank(mFirmOfficeName)) then mFirmOffice.SetFieldValueAsString('Name', mFirmOfficeName);
                if (nxisblank(mFirmOfficeName)) then mFirmOffice.SetFieldValueAsString('Name', 'Provozovna beze jména');
                mcoll.BusinessObject[d].SetFieldValueAsBoolean('SynchronizeAddress', False);
                mcoll.BusinessObject[d].SetFieldValueAsString('Address_ID.City',mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.city'));
                mcoll.BusinessObject[d].SetFieldValueAsString('Address_ID.PostCode',mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.zip'));
                mcoll.BusinessObject[d].SetFieldValueAsString('Address_ID.Street',mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.Street'));
                mcoll.BusinessObject[d].SetFieldValueAsString('Address_ID.PhoneNumber1',mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.tel'));
                mFirmOffice_ID:=mcoll.BusinessObject[d].OID;
                end;
              end;
           end;
           if NxIsEmptyOID(mFirmOffice_ID) then begin
            mFirmOffice :=mColl.AddNewObject;
            mFirmOfficeName:=Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.name')+' '+mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.surname'));
            if not(nxisblank(mFirmOfficeName)) then mFirmOffice.SetFieldValueAsString('Name', mFirmOfficeName);
            if (nxisblank(mFirmOfficeName)) then mFirmOffice.SetFieldValueAsString('Name', 'Provozovna beze jména');
            mFirmOffice.SetFieldValueAsBoolean('SynchronizeAddress', False);
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('City',mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.city'));
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PostCode',mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.zip'));
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('Street',mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.Street'));
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber1',mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.tel'));
            mFirmOffice_ID := mFirmOffice.OID;
           end;

       mFirm.Save;
       mFirm.Free;
       mColl.Free;
      end;
    end;

    // konec hledání

    mReceivedOrderBO.SetFieldValueAsString('Firm_ID',mFirm_ID);
    if not(NxIsEmptyOID(mFirmoffice_ID)) then mReceivedOrderBO.SetFieldValueAsString('FirmOffice_ID',mFirmOffice_ID);
    if not(NxIsEmptyOID(mPerson_ID)) then mReceivedOrderBO.SetFieldValueAsString('Person_ID',mPerson_ID);
    if (mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.currencycode')='EUR') then mReceivedOrderBO.SetFieldValueAsString('Currency_ID','0000EUR000');
    mReceivedOrderBO.SetFieldValueAsString('U_created',mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.created'));
    mReceivedOrderBO.SetFieldValueAsString('U_email',mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.email'));
    mReceivedOrderBO.SetFieldValueAsString('U_note',mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.note'));
    mReceivedOrderBO.SetFieldValueAsString('ExternalNumber',mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.id'));
    if not(NxIsEmptyOID(mXMLHead.getElementAsString('order['+inttostr(i)+'].transport.system_id'))) then mReceivedOrderBO.SetFieldValueAsString('TransportationType_ID',mXMLHead.getElementAsString('order['+inttostr(i)+'].transport.system_id'));
    if not(NxIsEmptyOID(mXMLHead.getElementAsString('order['+inttostr(i)+'].payment.system_id'))) then mReceivedOrderBO.SetFieldValueAsString('PaymentType_ID',mXMLHead.getElementAsString('order['+inttostr(i)+'].payment.system_id'));

        for j:=0 to  mXMLHead.getElementsCountInArray('order['+inttostr(i)+'].products.product')-1 do begin
           mRows:=mReceivedOrderBO.GetCollectionMonikerForFieldCode(mReceivedOrderBO.getfieldcode('Rows'));
           mReceivedOrderRowBO:=mRows.AddNewObject;
           mReceivedOrderRowBO.SetFieldValueAsInteger('RowType',3);
           mReceivedOrderRowBO.SetFieldValueAsString('StoreCard_id',mXMLHead.getElementAsString('order['+inttostr(i)+'].products.product['+inttostr(j)+'].system_id'));
           mReceivedOrderRowBO.SetFieldValueAsString('Store_ID',cStore_ID);
           mReceivedOrderRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);
           mReceivedOrderRowBO.SetFieldValueAsFloat('Quantity',mXMLHead.getElementAsFloat('order['+inttostr(i)+'].products.product['+inttostr(j)+'].amount'));
           mReceivedOrderRowBO.SetFieldValueAsFloat('UnitPrice',StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('order['+inttostr(i)+'].products.product['+inttostr(j)+'].Price'),'.',',',[srAll])));




        end;
     if (mXMLHead.getElementsCountInArray('order['+inttostr(i)+'].deliverydata')>0) and not(NxIsBlank(mXMLHead.getElementAsString('order['+inttostr(i)+'].transport.Price')))then begin
         if
         (StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('order['+inttostr(i)+'].transport.Price'),'.',',',[srAll])) >0) then begin
         mRows:=mReceivedOrderBO.GetCollectionMonikerForFieldCode(mReceivedOrderBO.getfieldcode('Rows'));
           mReceivedOrderRowBO:=mRows.AddNewObject;
           if not(NxIsEmptyOID(mXMLHead.getElementAsString('order['+inttostr(i)+'].transport.system_id'))) then begin
            mReceivedOrderRowBO.SetFieldValueAsInteger('RowType',1);
            mReceivedOrderRowBO.SetFieldValueAsString('Text',mXMLHead.getElementAsString('order['+inttostr(i)+'].transport.Name'));

           mReceivedOrderRowBO.SetFieldValueAsFloat('TotalPrice',StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('order['+inttostr(i)+'].transport.Price'),'.',',',[srAll]))/1.21);
           mReceivedOrderRowBO.SetFieldValueAsFloat('VatRate',21);
           mReceivedOrderRowBO.SetFieldValueAsString('VatRate_ID','02100X0000');
           mReceivedOrderRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);
           end;
         end;
     end;
     if (mXMLHead.getElementsCountInArray('order['+inttostr(i)+'].payment')>0) and
          not(NxIsBlank(mXMLHead.getElementAsString('order['+inttostr(i)+'].payment.Price')))then begin
      if (StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('order['+inttostr(i)+'].payment.Price'),'.',',',[srAll])) >0) then begin
         mRows:=mReceivedOrderBO.GetCollectionMonikerForFieldCode(mReceivedOrderBO.getfieldcode('Rows'));
           mReceivedOrderRowBO:=mRows.AddNewObject;
           if not(NxIsEmptyOID(mXMLHead.getElementAsString('order['+inttostr(i)+'].payment.system_id'))) then begin
            mReceivedOrderRowBO.SetFieldValueAsInteger('RowType',1);
            mReceivedOrderRowBO.SetFieldValueAsString('Text',mXMLHead.getElementAsString('order['+inttostr(i)+'].payment.Name'));

           mReceivedOrderRowBO.SetFieldValueAsFloat('TotalPrice',StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('order['+inttostr(i)+'].payment.Price'),'.',',',[srAll]))/1.21);
           mReceivedOrderRowBO.SetFieldValueAsFloat('VatRate',21);
           mReceivedOrderRowBO.SetFieldValueAsString('VatRate_ID','02100X0000');
           mReceivedOrderRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);
           end;
        end;
     end;
     mReceivedOrderBO.save;
     mResultList.Add(mReceivedOrderBO.OID);
     mReceivedOrderBO.free;
     mFirm_ID:='';
     mFirmOffice_ID:='';
    End;
    
    end;
  mObjectSpace := Self.ObjectSpace;
  mContext := NxCreateContext(mObjectSpace);
  mFileName:='c:\eshop\Orders.xml';
  if mResultList.count>0 then begin
       CFxReportManager.ExportByIDs(mContext,mResultList,'40V53DORW3DL342X01C0CX3FCC','5100000101',0,'',mFileName);
        if FileExists(mFileName) then begin
        mOutputList.Clear;
          mOutputList.LoadFromFile(mFileName);
          //Result:=mOutputList.Text;
          Result:=EncodeBase64(TEncoding.Unicode.GetBytes(mOutputList.text));
        end;
  end;
  //DeleteFile(mFileName);
  mContext.Free;
  mResultList.Free;
  mOutputList.Free;
    
end;




{Funkce GetExport na základě hodnoty ExportType vrátí xml soubor

  ExportType=0 vrací Skladové Menu
  ExportType=1 vrací Skladové karty
  ExportType=2 vrací firmy
  ExportType=3 vrací sortimentní skupiny
  ExportType=4 vrací množství
  ExportType=5 vrací šarže, barvy
  ExportType=6 vrací ceniky
  ExportType=7 vrací akcni ceniky
  
  pro exporttype=1 nebo 2 je možno i druhý parametr, počet dnů dozadu od kterého se vyhrají firmy nebo karty,
  které byly změněny nebo vytvořenyy

}
function GetExport(var Self: TNxWebServicesHelper;var ExportType: Integer; var DayOffset: Integer):String;
var
  mObjectSpace: TNxCustomObjectSpace;
  mIDsList, mOutputList: TStringList;
  mSQL,mExportID, mDynSource, mFileName: String;
  mContext: TNxContext;
  mCreatedDate,mCorrectedDate:Extended;
  


begin
  Result:='';
  mIDsList:=TStringList.Create;
  mOutputList:=TStringList.Create;
  mObjectSpace := Self.ObjectSpace;
  mContext := NxCreateContext(mObjectSpace);
  if ExportType=0 then begin
      msql:=conSQL0;
      mExportID:=conExportID0;
      mFileName:=conFileName0;
      mDynSource:=conDynSource0;
      
  end;
  if ExportType=1 then begin
      if DayOffset>0 then begin;
      mCorrectedDate:=Date-DayOffset;
      mCreatedDate:=Date-DayOffset;
      mSQL:= format(conSQL1d, [IntToStr(trunc(mCreatedDate)), IntToStr(trunc(mCorrectedDate)), IntToStr(trunc(mCorrectedDate))]);
      end;
      if DayOffset=0 then msql:=conSQL1;
      mExportID:=conExportID1;
      mFileName:=conFileName1;
      mDynSource:=conDynSource1;

  end;
  if ExportType=2 then begin
      if DayOffset>0 then begin;
      mCorrectedDate:=Date-DayOffset;
      mCreatedDate:=Date-DayOffset;
      mSQL:= format(conSQL2d, [IntToStr(trunc(mCreatedDate)), IntToStr(trunc(mCorrectedDate))]);
      end;
      if DayOffset=0 then msql:=conSQL2;
      mExportID:=conExportID2;
      mFileName:=conFileName2;
      mDynSource:=conDynSource2;

  end;
  if ExportType=3 then begin
      msql:=conSQL3;
      mExportID:=conExportID3;
      mFileName:=conFileName3;
      mDynSource:=conDynSource3;

  end;
  if ExportType=4 then begin
      msql:=conSQL4;
      mExportID:=conExportID4;
      mFileName:=conFileName4;
      mDynSource:=conDynSource4;

  end;
  if ExportType=5 then begin
      msql:=conSQL5;
      mExportID:=conExportID5;
      mFileName:=conFileName5;
      mDynSource:=conDynSource5;

  end;
  if ExportType=6 then begin
      msql:=conSQL6;
      mExportID:=conExportID6;
      mFileName:=conFileName6;
      mDynSource:=conDynSource6;

  end;
  if ExportType=7 then begin
      msql:=conSQL7;
      mExportID:=conExportID7;
      mFileName:=conFileName7;
      mDynSource:=conDynSource7;

  end;
  if ExportType=8 then begin
      msql:=conSQL8;
      mExportID:=conExportID8;
      mFileName:=conFileName8;
      mDynSource:=conDynSource8;

  end;
  if ExportType=9 then begin
      msql:=conSQL9;
      mExportID:=conExportID9;
      mFileName:=conFileName9;
      mDynSource:=conDynSource9;

  end;
  if ExportType=10 then begin
      msql:=conSQL10;
      mExportID:=conExportID10;
      mFileName:=conFileName10;
      mDynSource:=conDynSource10;

  end;
  if ExportType=11 then begin
      msql:=conSQL11;
      mExportID:=conExportID11;
      mFileName:=conFileName11;
      mDynSource:=conDynSource11;

  end;
  if ExportType=12 then begin
      msql:=conSQL12;
      mExportID:=conExportID12;
      mFileName:=conFileName12;
      mDynSource:=conDynSource12;

  end;
  if ExportType=13 then begin
      msql:=conSQL13;
      mExportID:=conExportID13;
      mFileName:=conFileName13;
      mDynSource:=conDynSource13;

  end;
  if ExportType=14 then begin
      msql:=conSQL14;
      mExportID:=conExportID14;
      mFileName:=conFileName14;
      mDynSource:=conDynSource14;

  end;
  if ExportType=15 then begin
      msql:=conSQL15;
      mExportID:=conExportID15;
      mFileName:=conFileName15;
      mDynSource:=conDynSource15;

  end;
  mObjectSpace.SQLSelect(mSQL, mIDsList);
  if mIDsList.count>0 then begin
       DeleteFile(mFileName);
       CFxReportManager.ExportByIDs(mContext,mIDsList,mDynSource,mExportID,0,'',mFileName);
        if FileExists(mFileName) then begin
        mOutputList.Clear;
          mOutputList.LoadFromFile(mFileName);
          Result:=EncodeBase64(TEncoding.Unicode.GetBytes(mOutputList.text));
        end;
  end;
  //DeleteFile(mFileName);
  mContext.Free;
  mIDsList.Free;
  mOutputList.Free;

end;

function GetQuantity(Self: TNxWebServicesHelper; StoreCard_ID: String):String;
var
 mList:tStringList;
 mObjectSpace: TNxCustomObjectSpace;
 msql:String;
begin
  Result:='0';
  msql:='select sum(quantity) from storesubcards where storecard_id=''%s'' ';
  mList:=TStringList.Create;
  mObjectSpace := Self.ObjectSpace;
  mObjectSpace.SQLSelect(format(msql,[StoreCard_ID]), mList);
  if mList.count>0 then begin
   result:=(mlist.Strings[0]);
  end;
  mlist.free;
  
  
end;
function GetOrderXML(Self: TNxWebServicesHelper):String;
var
mOutputlist:TStringList;

begin
 mOutputlist:=TStringList.Create;
    if FileExists('c:\eshop\orders.xml') then begin
          mOutputList.Clear;
          mOutputList.LoadFromFile('c:\eshop\orders.xml');
          Result:=EncodeBase64(TEncoding.Unicode.GetBytes(mOutputList.text));
    end;
end;


begin
end.