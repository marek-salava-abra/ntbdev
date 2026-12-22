uses
    'eu.abra.eshop.const', 'eu.abra.eshop.fce', 'eu.simon.emaileshop.mail';

function InsertOrder(Self: TNxWebServicesHelper; var XMLinput: String):String;
Var
 mXMLinput:string;
 mXMLHead : TNxScriptingXMLWrapper;
 mReceivedOrderBO, mReceivedOrderRowBO: TNxCustomBusinessObject;
 mFirm, mFirmOffice, mStoreCard: TNxCustomBusinessObject;
 mRows, mColl : TNxCustomBusinessMonikerCollection;
 mOS: TNxCustomObjectSpace;
 mFirm_ID, mFirmOffice_ID, mStoreCard_ID, mQuantity, mPrice, mFirmCode, mOrder_ID, mPeriod_ID: String;
 mr1:TstringList;
 mQuantityDouble, mPriceDouble :Double;
 mList, mResultList:TStringList;
 i,j,d: integer;
 AResult:String;
 mFileName:String;
 mAccount_ID:string;
begin
 Aresult:='';
 Result:='';
 mOS:=self.ObjectSpace;
 mXMLHead := TNxScriptingXMLWrapper.Create;
 //mXMLinput:=DecodeBase64(XMLInput);
 mList:=TStringList.Create;
 //ShowMessage(mXMLInput);
 mXMLHead.loadFromBytes(DecodeBase64(XMLinput));
    for i:=0 to mXMLHead.getElementsCountInArray('order')-1 do begin
    //mPeriod_ID:='2V00000101';
    if not(NxIsBlank(mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.id'))) then mOrder_ID:=scrGetORder_ID(mOS,mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.id'));
    if NxIsBlank(mOrder_ID) then begin
    mFirm_ID:='';
    mFirmOffice_ID:='';
    mReceivedOrderBO:=mOS.CreateObject('01CPMINJW3DL342X01C0CX3FCC');
    mReceivedOrderBO.New;
    mReceivedOrderBO.Prefill;
    mReceivedOrderBO.SetFieldValueAsString('DocQueue_ID',cDocqueue_ID);
    mReceivedOrderBO.SetFieldValueAsString('CreatedBy_ID','1C10000101');
    mReceivedOrderBO.SetFieldValueAsString('U_OrderState_ID','5C92000101');
    if not(NxIsEmptyOID(mXMLHead.getElementAsString('order['+inttostr(i)+'].transport.System_ID'))) then mReceivedOrderBO.SetFieldValueAsString('TransportationType_ID',mXMLHead.getElementAsString('order['+inttostr(i)+'].transport.System_ID'));
    if not(NxIsEmptyOID(mXMLHead.getElementAsString('order['+inttostr(i)+'].payment.System_ID'))) then mReceivedOrderBO.SetFieldValueAsString('PaymentType_ID',mXMLHead.getElementAsString('order['+inttostr(i)+'].payment.System_ID'));
    if (mXMLHead.getElementAsString('order['+inttostr(i)+'].transport.Name')='DPD') then mReceivedOrderBO.SetFieldValueAsString('TransportationType_ID','1300000101');
    if (mXMLHead.getElementAsString('order['+inttostr(i)+'].transport.Name')='Česká pošta') then mReceivedOrderBO.SetFieldValueAsString('TransportationType_ID','00000P1000');
    //if (StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('order['+inttostr(i)+'].transport.Price'),'.',',',[srAll])) =0) then mReceivedOrderBO.SetFieldValueAsString('TransportationType_ID','00000O1000');
    
    if mXMLHead.getElementsCountInArray('order['+inttostr(i)+'].invoicedata')>0 then begin
      if not(NxIsEmptyOID(mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.firm_system_id'))) then mFirm_ID:=mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.firm_system_id');
      // dohledávání dle názvu firmy
      //if NxIsEmptyOID(mFirm_ID) and not(NxIsBlank(Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.firm')))) then mFirm_ID:=scrFirm_ID(mOS,'Name', Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.firm')));
      if NxIsEmptyOID(mfirm_id) then mFirm_ID:=scrFirm_ID(mOS,'OrgIdentNumber', Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.ic')));
      if NxIsEmptyOID(mfirm_id) then mFirm_ID:=scrFirm_ID(mOS,'VatIdentNumber', Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.dic')));
    end;
    //dohledávání dle jsména a příjmení
    //if NxIsEmptyOID(mfirm_id) then mFirm_ID:=scrFirm_ID(mOS,'Name', Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.name')+' '+mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.surname')));
    if NxIsEmptyOID(mFirm_ID) then begin
      mFirm:= mOS.CreateObject('4K3EXM5PQBCL35CH000ILPWJF4');
      mFirmOffice:= mOS.CreateObject('AT011EZZ5DFO115YJ1HCZJDXJ4');
       mFirm.New;
       mFirm.Prefill;
       if not(NxIsBlank(Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.firm')))) then mFirm.SetFieldValueAsString('name',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.firm')));
       if (NxIsBlank(Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.firm')))) then mFirm.SetFieldValueAsString('Name',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.name')+' '+mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.surname')));
       mFirm.SetFieldValueAsString('VatIdentNumber',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.dic')));
       mFirm.SetFieldValueAsString('OrgIdentNumber',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.ic')));
       mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('PostCode',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.zip')));
       mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('City',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.city')));
       mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('Street',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.street')));
       mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber1',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].invoicedata.tel')));
       mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('Email',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.email')));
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
         if not(NxIsEmptyOID(mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.system_id'))) then mFirmOffice_ID:=mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.system_id');
           if (NxIsEmptyOID(mFirmOffice_ID)) and not(Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.name')+' '+mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.surname'))='') then begin

              for d:=0 to mColl.Count-1 do begin
               // if NxSearch(mcoll.BusinessObject[d].GetFieldValueAsString('Name'),Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.name')+' '+mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.surname')),[srAll],0)>0 then
                if NxSearch(mcoll.BusinessObject[d].GetMonikerForFieldCode(mcoll.BusinessObject[d].GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Street'),Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.street')),[srAll],0)>0 then
                mFirmOffice_ID:=mcoll.BusinessObject[d].OID;

              end;
           end;
           if NxIsEmptyOID(mFirmOffice_ID) then begin
            mFirmOffice :=mColl.AddNewObject;
            mFirmOffice.SetFieldValueAsString('Name', Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.name')+' '+mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.surname')));
            mFirmOffice.SetFieldValueAsBoolean('SynchronizeAddress', False);
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('City',mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.city'));
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PostCode',mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.zip'));
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('Street',mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.Street'));
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber1',mXMLHead.getElementAsString('order['+inttostr(i)+'].deliverydata.tel'));
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('Email',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.email')));
            if mFirmOffice.GetFieldValueAsString('Name')='' then mFirmOffice.SetFieldValueAsString('Name', 'Provozovna');
            mFirmOffice_ID := mFirmOffice.OID;
           end;
       mFirm.Save;
       mFirm.Free;
      end;
    end;
    mReceivedOrderBO.SetFieldValueAsString('Firm_ID',mFirm_ID);
    if not(NxIsEmptyOID(mFirmoffice_ID)) then mReceivedOrderBO.SetFieldValueAsString('FirmOffice_ID',mFirmOffice_ID);
    //mReceivedOrderBO.SetFieldValueAsString('U_created',mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.created'));
    //mReceivedOrderBO.SetFieldValueAsString('U_email',mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.email'));
    //mReceivedOrderBO.SetFieldValueAsString('X_poznamka_memo',mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.note'));
    mReceivedOrderBO.SetFieldValueAsString('ExternalNumber',mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.id'));
    if not(NxIsEmptyOID(mXMLHead.getElementAsString('order['+inttostr(i)+'].transport.System_ID'))) then mReceivedOrderBO.SetFieldValueAsString('TransportationType_ID',mXMLHead.getElementAsString('order['+inttostr(i)+'].transport.System_ID'));
    if not(NxIsEmptyOID(mXMLHead.getElementAsString('order['+inttostr(i)+'].payment.System_ID'))) then mReceivedOrderBO.SetFieldValueAsString('PaymentType_ID',mXMLHead.getElementAsString('order['+inttostr(i)+'].payment.System_ID'));

        for j:=0 to  mXMLHead.getElementsCountInArray('order['+inttostr(i)+'].products.product')-1 do begin
          if mXMLHead.getElementAsFloat('order['+inttostr(i)+'].products.product['+inttostr(j)+'].amount')>0 then begin
           mRows:=mReceivedOrderBO.GetCollectionMonikerForFieldCode(mReceivedOrderBO.getfieldcode('Rows'));
           mReceivedOrderRowBO:=mRows.AddNewObject;
           mReceivedOrderRowBO.SetFieldValueAsInteger('RowType',3);
           mReceivedOrderRowBO.SetFieldValueAsString('StoreCard_id',mXMLHead.getElementAsString('order['+inttostr(i)+'].products.product['+inttostr(j)+'].system_id'));
           mReceivedOrderRowBO.SetFieldValueAsString('Store_ID',cStore_ID);
           mReceivedOrderRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);
           mReceivedOrderRowBO.SetFieldValueAsFloat('Quantity',mXMLHead.getElementAsFloat('order['+inttostr(i)+'].products.product['+inttostr(j)+'].amount'));
           mReceivedOrderRowBO.SetFieldValueAsFloat('UnitPrice',StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('order['+inttostr(i)+'].products.product['+inttostr(j)+'].Price'),'.',',',[srAll])));

          end;


        end;
     if StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('order['+inttostr(i)+'].transport.Price'),'.',',',[srAll])) >0 then begin
         mRows:=mReceivedOrderBO.GetCollectionMonikerForFieldCode(mReceivedOrderBO.getfieldcode('Rows'));
           mReceivedOrderRowBO:=mRows.AddNewObject;
           mReceivedOrderRowBO.SetFieldValueAsInteger('RowType',1);
           mReceivedOrderRowBO.SetFieldValueAsString('Text',mXMLHead.getElementAsString('order['+inttostr(i)+'].transport.Name'));
           mReceivedOrderRowBO.SetFieldValueAsFloat('TotalPrice',StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('order['+inttostr(i)+'].transport.Price'),'.',',',[srAll])));
           mReceivedOrderRowBO.SetFieldValueAsFloat('VatRate',21);
           mReceivedOrderRowBO.SetFieldValueAsString('VatRate_ID','02100X0000');
           mReceivedOrderRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);
     
     end;
     if StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('order['+inttostr(i)+'].payment.Price'),'.',',',[srAll])) >0 then begin
         mRows:=mReceivedOrderBO.GetCollectionMonikerForFieldCode(mReceivedOrderBO.getfieldcode('Rows'));
           mReceivedOrderRowBO:=mRows.AddNewObject;
           mReceivedOrderRowBO.SetFieldValueAsInteger('RowType',1);
           mReceivedOrderRowBO.SetFieldValueAsString('Text',mXMLHead.getElementAsString('order['+inttostr(i)+'].payment.Name'));
           mReceivedOrderRowBO.SetFieldValueAsFloat('TotalPrice',StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('order['+inttostr(i)+'].payment.Price'),'.',',',[srAll])));
           mReceivedOrderRowBO.SetFieldValueAsFloat('VatRate',21);
           mReceivedOrderRowBO.SetFieldValueAsString('VatRate_ID','02100X0000');
           mReceivedOrderRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);

     end;
     mReceivedOrderBO.save;
     mOrder_ID:=mreceivedOrderbo.OID;//AResult :=AResult+('id_eshop:'+mXMLHead.getElementAsString('order['+inttostr(i)+'].orderdata.id')+'|id_abra:'+mReceivedOrderBO.oid+'#');
     mAccount_id:='1300000101';
        if not(NxIsEmptyOID(mAccount_id)) then begin
        //mBody:=NxSearchReplace(cCZBody,'#ExtNumber#',self.GetFieldValueAsString('ExternalNumber'),[srAll]);
        SendInternalMail(mReceivedOrderBO.ObjectSpace,mReceivedOrderBO.GetFieldValueAsString('Firm_id.ResidenceAddress_id.Email'),
                           '','',
                           mReceivedOrderBO.GetFieldValueAsString('ExternalNumber')+' '+mReceivedOrderBO.GetFieldValueAsString('U_OrderState_ID.Name') ,mReceivedOrderBO.GetFieldValueAsString('U_OrderState_ID.X_ISIRDATA'),'', mReceivedOrderBO.GetFieldValueAsString('Firm_ID'),
                           cDivision_ID,'',mAccount_id);
         mReceivedOrderBO.SetFieldValueAsBoolean('U_email1',true);
     end;
     mReceivedOrderBO.free;
     end;
     mResultList:=TStringList.Create;
     mResultList.Add(mOrder_ID);
     if not(NxIsEmptyOID(mOrder_ID)) then begin
     mFileName:='c:\eshop\Orders.xml';
      if mResultList.count>0 then begin
       CFxReportManager.ExportByIDs(NxCreateContext(mOS),mResultList,'40V53DORW3DL342X01C0CX3FCC','2Z00000101',0,'',mFileName);
        if FileExists(mFileName) then begin
         //Result:=mOutputList.Text;
          Result:=EncodeBase64(getfiletobytes(mFileName));
        end;
    end;
     end;
    End;
    

    
end;
function GetOrderInfo(Self: TNxWebServicesHelper;Order_ID: String):String;
var
 mResultList:TStringList;
 mFilename:String;

begin
     mResultList:=TStringList.Create;
     mResultList.Add(Order_ID);
     if not(NxIsEmptyOID(Order_ID)) then begin
     mFileName:='c:\eshop\Orders.xml';
      if mResultList.count>0 then begin
       CFxReportManager.ExportByIDs(NxCreateContext(self.ObjectSpace),mResultList,'40V53DORW3DL342X01C0CX3FCC','2Z00000101',0,'',mFileName);
        if FileExists(mFileName) then begin
         //Result:=mOutputList.Text;
          Result:=EncodeBase64(getfiletobytes(mFileName));
        end;
      end;
     end;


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
      mSQL:= format(conSQL1d, [IntToStr(trunc(mCreatedDate)), IntToStr(trunc(mCorrectedDate))]);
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
  mObjectSpace.SQLSelect(mSQL, mIDsList);
  if mIDsList.count>0 then begin
       NxExportByIDs(mContext,mIDsList,mDynSource,mExportID,0,'',mFileName);
        if FileExists(mFileName) then begin
        mOutputList.Clear;
          mOutputList.LoadFromFile(mFileName);
          Result:=EncodeBase64(getfiletobytes(mFileName));
        end;
  end;
  DeleteFile(mFileName);
  mContext.Free;
  mIDsList.Free;
  mOutputList.Free;

end;

function GetFileToBytes(AFileName: String;): TBytes;
var
  mMS: TMemoryStream;
  mStr: string;
begin
  mMS := TMemoryStream.Create();
  try
    mMS.LoadFromFile(AFileName);
    Result := mMS.GetBytes;
  finally
    mMS.Free;
  end;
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
       CFxReportManager.PrintByIDs(self.Context,mResultList,'40SBPEINEFD13ACM03KIU0CLP4','2550000101',rtoFile,pekPDF,'c:\wamp\www\',mFileName);
        if FileExists('c:\wamp\www\'+ mFileName) then begin
          Result:='http://aws.simonfm.cz/'+mFileName;
          //mOutputList.Clear;
          //mOutputList.LoadFromFile('E:\ABRA\PAPILLONS\ABRAG2\eshop\'+mFileName);
          //Result:=EncodeBase64(mOutputList.text);
        end;
  end;
  //DeleteFile('c:\wamp\www\images\' + mFileName);
  mContext.Free;
  mResultList.Free;
  mOutputList.Free;

end;



begin
end.