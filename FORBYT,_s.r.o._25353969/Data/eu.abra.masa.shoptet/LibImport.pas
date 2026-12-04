uses '.fce','.const';


procedure CheckShopet(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mWinHTTP:Variant;
 aURL:string;
 aString, mResult:string;
 mXMLHead:TNxScriptingXMLWrapper;
 i,j,z,mPOSIndex:integer;
 mORow: TNxRowBusinessObject;
 mExternalNumber, mFirmMail,mFirm_ID, mOrder_ID, mDateFrom, mDateTo, mFirmOffice_ID, mCountry,mSCName,s:string;
 mTO, mSubject, mBody, mFileName, mMessage, mStreet, mCity, mShippingName, mBillingName:string;
 mFirmBO, mOrderBO, mOrderRowBO, mOSC:TNxCustomBusinessObject;
 mRows, mFirmOffices:TNxCustomBusinessMonikerCollection;
 Logs, Errors, mPrintList, ss, ss2:TStringList;
 mImportMan:TNxDocumentImportManager;
 mInputParams:TNxParameters;
 mParam:TNxParameter;
 mTextBO, mZLVBO, mFirmOfficeBO:TNxCustomBusinessObject;
 mO: TNxHeaderBusinessObject;
 mHighVat:Boolean;
begin
  DateTimeToString(mDateFrom,'YYYY-MM-DD',Now-2);
  DateTimeToString(mDateTo,'YYYY-MM-DD',Now+1);
  aURL:='https://717370.myshoptet.com/export/orders.xml?patternId=3&dateFrom='+mDateFrom+'&partnerId=9&dateUntil='+mDateTo+'&hash=565469064d931b97e5d77e9716d0b63012a32a590012b92d312f85dbb1cb5b7e';
  mWinHTTP:= CreateOleObject('WinHttp.WinHttpRequest.5.1');
  mWinHTTP.Open('GET', aURL);
  mWinHTTP.SetRequestHeader('Content-Type', 'application/xml');
  mWinHTTP.Send('');
  aString:=TEncoding.UTF8.GetString(mWinHTTP.ResponseBody);
  mXMLHead:=TNxScriptingXMLWrapper.create;
  mXMLHead.loadFromBytes(TEncoding.UTF8.GetBytes(mWinHTTP.ResponseText));
  mResult:='';
  Logs:= TStringList.Create;
  Logs.Add(DateTimeToStr(Now)+' - Zahájení importu');
  if mXMLHead.getElementsCountInArray('ORDER')>0 then begin
    for i:=0 to mXMLHead.getElementsCountInArray('ORDER')-1 do begin
       mHighVat:=False;
       mExternalNumber:=mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CODE');
       mOrder_ID:=OS.SQLSelectFirstAsString('Select id from receivedorders where externalnumber='+QuotedStr(mExternalNumber)+' and docqueue_id='+QuotedStr(cDocQueue_ID),'');
       if not(NxIsEmptyOID(mOrder_ID)) then begin
        Logs.Add(DateTimeToStr(Now)+' - Objednávka už existuje - id_eshop:'+mExternalNumber+'|id_abra:'+mOrder_ID);
        if Trim(mXMLHead.getElementAsString('Order['+inttostr(i)+'].Status')) = 'Platba úspěšná' then begin
            Logs.Add(DateTimeToStr(Now)+' - Objednávka je v eshopu zaplacena, jdu provést kontrolu zaplacení - id_eshop:'+mExternalNumber);
            mOrderBO:=OS.CreateObject(Class_ReceivedOrder);
            mOrderBO.Load(mOrder_ID);
            if mOrderBO.GetFieldValueAsString('PMState_ID')='4000000101' then begin
              mOrderBO.SetFieldValueAsString('PMState_ID','2000000101');
              morderbo.save;
              Logs.Add(DateTimeToStr(Now)+' - Stav změněn z Čeká na platbu na Platba úspěšná');
            end;
            if mOrderBO.GetFieldValueAsString('PMState_ID')='5000000101' then begin
              mOrderBO.SetFieldValueAsString('PMState_ID','2000000101');
              morderbo.save;
              Logs.Add(DateTimeToStr(Now)+' - Stav změněn z Platba neúspěšná na Platba úspěšná');
            end;
            mOrderBO.free;
        end;
        if Trim(mXMLHead.getElementAsString('Order['+inttostr(i)+'].Status')) = 'Platba neúspěšná' then begin
            Logs.Add(DateTimeToStr(Now)+' - Objednávka je v eshopu zaplacena, jdu provést kontrolu zaplacení - id_eshop:'+mExternalNumber);
            mOrderBO:=OS.CreateObject(Class_ReceivedOrder);
            mOrderBO.Load(mOrder_ID);
            if mOrderBO.GetFieldValueAsString('PMState_ID')='4000000101' then begin
              mOrderBO.SetFieldValueAsString('PMState_ID','5000000101');
              morderbo.save;
              Logs.Add(DateTimeToStr(Now)+' - Stav změněn na Platba neúspěšná');
            end;
            mOrderBO.free;
        end;
       end;
       if NxIsEmptyOID(mOrder_ID) then begin
          Logs.Add(DateTimeToStr(Now)+' - Import objednávky - id_eshop:'+mExternalNumber);
          if Trim(mXMLHead.getElementAsString('Order['+inttostr(i)+'].Status')) = 'Stornována' then begin
            Logs.Add(DateTimeToStr(Now)+' - Objednávka je v eshopu stornována, přeskakuji - id_eshop:'+mExternalNumber);
            continue;   //přeskakuji v cyklu na další
          end;
          if Trim(mXMLHead.getElementAsString('Order['+inttostr(i)+'].Status')) = 'Vyřízena' then begin
            Logs.Add(DateTimeToStr(Now)+' - Objednávka je v eshopu vyřízena, přeskakuji - id_eshop:'+mExternalNumber);
            continue;   //přeskakuji v cyklu na další
          end;
         mFirmMail:=mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.EMAIL');
         mFirm_ID:='';
         mFirmOffice_ID:='';
         if (mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.CUSTOMERTYPE')='customerTypeRegistered') then begin
           mFirm_ID:='';
           if not(mFirmMail='hotovky@hotovky.cz') then
            mFirm_ID:=OS.SQLSelectFirstAsString('Select f.id from firms f left join addresses a on a.id=f.residenceaddress_id where f.firm_id is null and f.hidden=''N'' and a.email='+QuotedStr(mFirmMail),'');
           mFirmOffice_ID:='';
         end;
         mCountry:=mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.COUNTRY');  //Česká republika, Slovensko
         //pokud mám firmu, jdu zkontrolovat provozovnu, dle města a ulice adresa bude založena jako adresa, ne provozovna
         if not(mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.STREET')=mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.BILLING_ADDRESS.STREET'))
          and not(NxIsEmptyOID(mFirm_ID))
           then begin
             Logs.Add(DateTimeToStr(Now)+' - Objednávka má jinou dodací adresu, založíme/zkontrolujeme provozovnu');
             mCity:=mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.CITY');
             mStreet:=mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.STREET');
             mFirmOffice_ID:=OS.SQLSelectFirstAsString('Select fo.id from firmoffices fo left join addresses a on a.id=fo.address_id where fo.parent_id='
                                                        +QuotedStr(mFirm_ID)+' and a.street='+QuotedStr(mStreet)+' and a.city='+QuotedStr(mCity),'');
             if NxIsEmptyOID(mFirmOffice_ID) then begin
               mFirmBO:=OS.CreateObject(Class_Firm);
               mFirmBO.Load(mFirm_ID);
               mFirmOffices:=mFirmBO.GetLoadedCollectionMonikerForFieldCode(mFirmBO.GetFieldCode('FirmOffices'));
               mFirmOfficeBO:=mFirmOffices.AddNewObject;
               mFirmOfficeBO.SetFieldValueAsString('Name',mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.NAME'));
               if NxIsBlank(mFirmOfficeBO.GetFieldValueAsString('Name')) then
                mFirmOfficeBO.SetFieldValueAsString('Name','Provozovna');
               mFirmOfficeBO.SetFieldValueAsInteger('Category',1);
               mFirmOfficeBO.SetFieldValueAsBoolean('SynchronizeAddress',False);
               mFirmOfficeBO.SetFieldValueAsString('Address_ID.Street',AnsiLeftStr(mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.STREET'),60));
               mFirmOfficeBO.SetFieldValueAsString('Address_ID.City',mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.CITY'));
               mFirmOfficeBO.SetFieldValueAsString('Address_ID.PostCode',mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.ZIP'));
               mFirmOfficeBO.SetFieldValueAsString('Address_ID.Country',mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.COUNTRY'));
               case mCountry of
                'Slovensko'       : mFirmOfficeBO.SetFieldValueAsString('Address_ID.CountryCode','SK');
                'Česká republika' : mFirmOfficeBO.SetFieldValueAsString('Address_ID.CountryCode','CZ');
               end;
               mFirmOffice_ID:=mFirmOfficeBO.OID;
               mFirmBO.save;
             end;
          end;
         //zakládání firmy
         if NxIsEmptyOID(mFirm_ID) then begin
          try
           mFirmBO:=OS.CreateObject(Class_Firm);
           mFirmBO.new;
           mFirmBO.prefill;
           if NxIsBlank(mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.BILLING_ADDRESS.COMPANY')) then
            mFirmBO.SetFieldValueAsString('Name',mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.BILLING_ADDRESS.NAME')) else
            mFirmBO.SetFieldValueAsString('Name',mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.BILLING_ADDRESS.COMPANY'));
           mFirmBO.SetFieldValueAsString('OrgIdentNumber', mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.BILLING_ADDRESS.COMPANY_ID'));
           mFirmBO.SetFieldValueAsString('VATIdentNumber', mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.BILLING_ADDRESS.VAT_ID'));
           if not(mFirmMail='hotovky@hotovky.cz') then
            mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.Email',mFirmMail);
           mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.Street',AnsiLeftStr(mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.BILLING_ADDRESS.STREET'),60));
           mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.City',mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.BILLING_ADDRESS.CITY'));
           mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.Country',mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.BILLING_ADDRESS.COUNTRY'));
           mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.PostCode',mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.BILLING_ADDRESS.ZIP'));
           mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.PhoneNumber1',mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.PHONE'));
           case mFirmBO.GetFieldValueAsString('ResidenceAddress_ID.Country') of
                'Slovensko'       : mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.CountryCode','SK');
                'Česká republika' : mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.CountryCode','CZ');
           end;
           if {not(mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.CITY')=mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.BILLING_ADDRESS.CITY'))
             and } not(mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.STREET')=mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.BILLING_ADDRESS.STREET'))
             then begin
               mFirmOffices:=mFirmBO.GetLoadedCollectionMonikerForFieldCode(mFirmBO.GetFieldCode('FirmOffices'));
               mFirmOfficeBO:=mFirmOffices.AddNewObject;
               if not(NxIsBlank(mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.COMPANY'))) then
                 mFirmOfficeBO.SetFieldValueAsString('Name',mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.COMPANY'));
               if NxIsBlank(mFirmOfficeBO.GetFieldValueAsString('Name')) and not(NxIsBlank(mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.NAME'))) then
                mFirmOfficeBO.SetFieldValueAsString('Name',mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.NAME'));
               if NxIsBlank(mFirmOfficeBO.GetFieldValueAsString('Name')) then
                mFirmOfficeBO.SetFieldValueAsString('Name','Provozovna');
               mFirmOfficeBO.SetFieldValueAsInteger('Category',1);
               mFirmOfficeBO.SetFieldValueAsBoolean('SynchronizeAddress',False);
               mFirmOfficeBO.SetFieldValueAsString('Address_ID.Street',AnsiLeftStr(mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.STREET'),60));
               mFirmOfficeBO.SetFieldValueAsString('Address_ID.City',mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.CITY'));
               mFirmOfficeBO.SetFieldValueAsString('Address_ID.PostCode',mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.ZIP'));
               mFirmOfficeBO.SetFieldValueAsString('Address_ID.Country',mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.COUNTRY'));
               if not(mFirmBO.GetFieldValueAsString('Name')=mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.NAME')) then
                mFirmOfficeBO.SetFieldValueAsString('Address_ID.Recipient',mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.SHIPPING_ADDRESS.NAME'));
               case mCountry of
                'Slovensko'       : mFirmOfficeBO.SetFieldValueAsString('Address_ID.CountryCode','SK');
                'Česká republika' : mFirmOfficeBO.SetFieldValueAsString('Address_ID.CountryCode','CZ');
               end;
               mFirmOffice_ID:=mFirmOfficeBO.OID;
           end;
           try
            mFirmBO.save;
           except
            Logs.Add(DateTimeToStr(Now)+' - '+ExceptionMessage);
           end;
           mFirm_ID:=mFirmBO.OID;
           mFirmBO.free;
          except
           // uděláme logy pro zakládání firmy
          end;
         end;
         //konec zakládání firmy
         //zakládání OP
         Try
           mOrderBO:=OS.CreateObject(Class_ReceivedOrder);
           mOrderBO.New;
           mOrderBO.prefill;
           mOrderBO.SetFieldValueAsString('DocQueue_ID',cDocQueue_ID);
           mOrderBO.SetFieldValueAsString('Firm_ID',mFirm_ID);
           if not(NxIsEmptyOID(mFirmOffice_ID)) then mOrderBO.SetFieldValueAsString('FirmOffice_ID',mFirmOffice_ID);
           mOrderBO.SetFieldValueAsString('BankAccount_ID', cBankAccount_ID);
           mOrderBO.SetFieldValueAsString('ExternalNumber',mExternalNumber);
           mOrderBO.SetFieldValueAsString('Currency_ID', OS.SQLSelectFirstAsString('Select id from currencies where code='+QuotedStr(mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CURRENCY.CODE')),''));
           mOrderBO.SetFieldValueAsBoolean('PricesWithVAT',true);
           mOrderBO.SetFieldValueAsBoolean('Confirmed', True);
           if mCountry='Slovensko' then begin
             if not(NxIsBlank(mOrderBO.GetFieldValueAsString('Firm_ID.VATIdentNumber'))) then begin
               mOrderBO.SetFieldValueAsInteger('TradeType',2);
               mOrderBO.SetFieldValueAsString('Country_ID','00000SK000');
             end else begin
               mOrderBO.SetFieldValueAsInteger('TradeType',7);
               mOrderBO.SetFieldValueAsString('Country_ID','00000SK000');
               mOrderBO.SetFieldValueAsString('VATCountry_ID','00000CZ000');
             end;
           end;
           if not(NxIsBlank(mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].REMARK'))) then begin
             mOrderBO.SetFieldValueAsString('X_Note',mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].REMARK'));
           end;
           if not(NxIsBlank(mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].cpostZip'))) then mOrderBO.SetFieldValueAsString('X_LP_DeliveryPointID',mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].cpostZip'));
           Logs.Add(DateTimeToStr(Now)+' - Vytvořena hlavička do země '+mOrderBO.GetFieldValueAsString('Country_ID.Code')+' typ obchodu '+IntToStr(mOrderBO.GetFieldValueAsInteger('TradeType')));
           mRows:=mOrderBO.GetLoadedCollectionMonikerForFieldCode(mOrderBO.GetFieldCode('Rows'));
            for j:=0 to  mXMLHead.getElementsCountInArray('Order['+inttostr(i)+'].Order_Items.Item')-1 do begin
              if mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].type') = 'product' then begin
                mOrderRowBO:=mRows.AddNewObject;
                mOrderRowBO.Prefill;
                mOrderRowBO.SetFieldValueAsInteger('RowType',3);
                mOrderRowBO.SetFieldValueAsString('Store_ID',cStore_ID);
                mOrderRowBO.SetFieldValueAsString('StoreCard_ID',OS.SQLSelectFirstAsString('Select id from storecards where hidden=''N'' and code='+
                                       QuotedStr(mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].CODE')),''));
                mOrderRowBO.SetFieldValueAsString('VatRate_ID',GetVatRate_ID(OS,mOrderBO.GetFieldValueAsString('Country_ID'),mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Total_Price.VAT_Rate')));
                mOrderRowBO.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Amount')));
                mOrderRowBO.SetFieldValueAsFloat('UnitPrice',NxIBStrToFloat(mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Unit_Price.With_VAT')));
                if ElementExists(mXMLHead, 'Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Unit_Price.DISCOUNT.With_VAT') then begin
                  mOrderRowBO.SetFieldValueAsFloat('UnitPrice',NxIBStrToFloat(mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Unit_Price.DISCOUNT.With_VAT')));
                end;
                mOrderRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);
                if mOrderRowBO.GetFieldValueAsString('VatRate_ID')='02100X0000' then mHighVat:=True;
                if mOrderRowBO.GetFieldValueAsString('VatRate_ID')='2000000101' then mHighVat:=True;
                if mOrderBO.GetFieldValueAsInteger('TradeType')=2 then begin
                  mOrderRowBO.SetFieldValueAsString('VatRate_ID','00000X0000');
                end;
                //if mOrderBO.GetFieldValueAsInteger('TradeType')=7 then mOrderRowBO.SetFieldValueAsInteger('OSSSupplyType',2);
                Logs.Add(DateTimeToStr(Now)+' - Řádek '+IntToStr(j)+' karta '+mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].CODE')+' ID karty '+mOrderRowBO.GetFieldValueAsString('StoreCard_ID'));
              end;
              if (mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].type') = 'billing')
                 //and not(mOrderBO.GetFieldValueAsInteger('TradeType')=7)
                 //and (NxIBStrToFloat(mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Unit_price.With_vat')) >0)
                 then begin
                 mOrderRowBO:=mRows.AddNewObject;
                 mOrderRowBO.Prefill;
                 //mOrderRowBo.SetFieldValueAsInteger('RowType',0);
                 //mOrderRowBO.SetFieldValueAsString('Text',mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Name'));
                 mOrderRowBO.SetFieldValueAsInteger('RowType',2);
                 mOrderRowBO.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Amount')));
                 mOrderRowBO.SetFieldValueAsString('Text',mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Name'));
                 mOrderRowBO.SetFieldValueAsFloat('UnitPrice',NxIBStrToFloat(mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Unit_Price.With_VAT')));
                 //mOrderRowBO.SetFieldValueAsString('VatRate_ID',GetVatRate_ID(OS,mOrderBO.GetFieldValueAsString('Country_ID'),mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Total_Price.VAT_Rate')));

                 if mHighVat and (mOrderBO.GetFieldValueAsInteger('TradeType')=1) then mOrderRowBO.SetFieldValueAsString('VatRate_ID','02100X0000')
                  else mOrderRowBO.SetFieldValueAsString('VatRate_ID','01200X0000');
                 mOrderRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);
                 mBillingName:=mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].code');
                 mOrderBO.SetFieldValueAsString('PaymentType_ID',OS.SQLSelectFirstAsString('Select id from PaymentTypes where hidden=''N'' and X_ShoptetName='+QuotedStr(mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].code')),''));
                 if mOrderBO.GetFieldValueAsInteger('TradeType')=2 then begin
                  mOrderRowBO.SetFieldValueAsString('VatRate_ID','00000X0000');
                 end;
                 if mOrderBO.GetFieldValueAsInteger('TradeType')=7 then begin
                   if mHighVat then mOrderRowBO.SetFieldValueAsString('VatRate_ID','2000000101')
                   else mOrderRowBO.SetFieldValueAsString('VatRate_ID','1000000101');
                 end;
                 if mBillingName='BILLING99' then mOrderBO.SetFieldValueAsString('PaymentType_ID','1000000101');
                 if mBillingName='BILLING96' then mOrderBO.SetFieldValueAsString('PaymentType_ID','2000000101');
                 if mBillingName='BILLING97' then mOrderBO.SetFieldValueAsString('PaymentType_ID','4000000101');
                 if mBillingName='BILLING175' then mOrderBO.SetFieldValueAsString('PaymentType_ID','6000000101');
                 if mBillingName='BILLING169' then mOrderBO.SetFieldValueAsString('PaymentType_ID','6000000101');
                 if mBillingName='BILLING195' then mOrderBO.SetFieldValueAsString('PaymentType_ID','1010000101');
                 if mBillingName='BILLING189' then mOrderBO.SetFieldValueAsString('PaymentType_ID','1030000101');
                 if mBillingName='BILLING192' then mOrderBO.SetFieldValueAsString('PaymentType_ID','2030000101');
                 Logs.Add(DateTimeToStr(Now)+' - Řádek '+IntToStr(j)+' úhrada '+mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Name')+' ID platby '+mOrderBO.GetFieldValueAsString('PaymentType_ID'));
              end;
              if (mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].type') = 'shipping')
                 //and not(mOrderBO.GetFieldValueAsInteger('TradeType')=7)
                 //and (NxIBStrToFloat(mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Unit_price.With_vat')) >0)
                 then begin
                 mOrderRowBO:=mRows.AddNewObject;
                 mOrderRowBO.Prefill;
                 mOrderRowBO.SetFieldValueAsInteger('RowType',2);
                 mOrderRowBO.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Amount')));
                 mOrderRowBO.SetFieldValueAsString('Text',mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Name'));
                 mOrderRowBO.SetFieldValueAsFloat('UnitPrice',NxIBStrToFloat(mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Unit_Price.With_VAT')));
                 //mOrderRowBO.SetFieldValueAsString('VatRate_ID',GetVatRate_ID(OS,mOrderBO.GetFieldValueAsString('Country_ID'),mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Total_Price.VAT_Rate')));
                 if mHighVat and (mOrderBO.GetFieldValueAsInteger('TradeType')=1) then mOrderRowBO.SetFieldValueAsString('VatRate_ID','02100X0000')
                  else mOrderRowBO.SetFieldValueAsString('VatRate_ID','01200X0000');
                 mOrderRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);
                 mShippingName:=mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].code');
                 if mCountry='Slovensko' then mShippingName:=mShippingName+'SK';
                 mOrderBO.SetFieldValueAsString('TransportationType_ID',OS.SQLSelectFirstAsString('Select id from TransportationTypes where hidden=''N'' and X_ShoptetName='+QuotedStr(mShippingName),''));
                 if mOrderBO.GetFieldValueAsInteger('TradeType')=2 then begin
                  mOrderRowBO.SetFieldValueAsString('VatRate_ID','00000X0000');
                 end;
                 if mOrderBO.GetFieldValueAsInteger('TradeType')=7 then begin
                   if mHighVat then mOrderRowBO.SetFieldValueAsString('VatRate_ID','2000000101')
                   else mOrderRowBO.SetFieldValueAsString('VatRate_ID','1000000101');
                 end;
                 if mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].code')='SHIPPING117' then mOrderBO.SetFieldValueAsString('TransportationType_ID','2000000101'); //velkoobchod GLS domů SHIPPING108
                 if mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].code')='SHIPPING108' then mOrderBO.SetFieldValueAsString('TransportationType_ID','3000000101');
                 if mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].code')='SHIPPING98' then mOrderBO.SetFieldValueAsString('TransportationType_ID','00000O1000');
                 Logs.Add(DateTimeToStr(Now)+' - Řádek '+IntToStr(j)+' doprava '+mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Name')+' ID dopravy '+mOrderBO.GetFieldValueAsString('TransportationType_ID'));
              end;
              if (mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].type') = 'discount')
                 //and not(mOrderBO.GetFieldValueAsInteger('TradeType')=7)
                 //and (NxIBStrToFloat(mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Unit_price.With_vat')) >0)
                 then begin
                 mOrderRowBO:=mRows.AddNewObject;
                 mOrderRowBO.Prefill;
                 mOrderRowBO.SetFieldValueAsInteger('RowType',2);
                 mOrderRowBO.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Amount')));
                 mOrderRowBO.SetFieldValueAsString('Text',mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Name'));
                 mOrderRowBO.SetFieldValueAsFloat('UnitPrice',NxIBStrToFloat(mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Unit_Price.With_VAT')));
                 if mHighVat and (mOrderBO.GetFieldValueAsInteger('TradeType')=1) then mOrderRowBO.SetFieldValueAsString('VatRate_ID','02100X0000')
                  else mOrderRowBO.SetFieldValueAsString('VatRate_ID','01200X0000');
                 mOrderRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);
                 if mOrderBO.GetFieldValueAsInteger('TradeType')=2 then begin
                  mOrderRowBO.SetFieldValueAsString('VatRate_ID','00000X0000');
                 end;
                 if mOrderBO.GetFieldValueAsInteger('TradeType')=7 then begin
                   if mHighVat then mOrderRowBO.SetFieldValueAsString('VatRate_ID','2000000101')
                   else mOrderRowBO.SetFieldValueAsString('VatRate_ID','1000000101');
                 end;
                 Logs.Add(DateTimeToStr(Now)+' - Řádek '+IntToStr(j)+' sleva '+mXMLHead.getElementAsString('Order['+inttostr(i)+'].Order_Items.Item['+inttostr(j)+'].Name')+' ID platby '+mOrderBO.GetFieldValueAsString('PaymentType_ID'));
              end;
            end;
           if AnsiLeftStr(mShippingName,10) = 'SHIPPING93' then mOrderBO.SetFieldValueAsString('X_LP_DeliveryPointID',
            Copy(mXMLHead.getElementAsString('Order['+inttostr(i)+'].glsService'),5,Length(mXMLHead.getElementAsString('Order['+inttostr(i)+'].glsService'))-5));
           Logs.Add(DateTimeToStr(Now)+' - Pokus o uložení objednávky');
           mOrderBO.save;
           {Logs.Add(DateTimeToStr(Now)+' - seřazení objednávky');
            mO := TNxHeaderBusinessObject(mOrderBO);
            ss := TStringList.Create;
            ss2 := TStringList.Create;
            for z:=0 to mOrderBO.GetLoadedCollectionMonikerForFieldCode(mOrderBO.GetFieldCode('Rows')).Count-1 do begin
              mORow := TNxRowBusinessObject(mOrderBO.GetLoadedCollectionMonikerForFieldCode(mOrderBO.GetFieldCode('Rows')).BusinessObject[z]);
              mPOSIndex := mORow.GetFieldValueAsInteger('POSIndex');
              if NxIsEmptyOID(mORow.GetFieldValueAsString('StoreCard_ID')) then
                mSCName := 'Z' + IntToStr(mPOSIndex)
              else begin
                mOSC := mORow.GetMonikerForFieldCode(mORow.GetFieldCode('StoreCard_ID')).BusinessObject;
                mSCName := mOSC.GetFieldValueAsString('Code');
              end;
              ss.Values[mSCName + mORow.OID] := mORow.OID + IntToStr(mPOSIndex);
            end;
            ss.Sort;
            for z:=0 to ss.Count-1 do begin
              s := Copy(ss.ValueFromIndex(z), 1, 10);
              ss2.Values[s] := IntToStr(z+1);
            end;
            for z:=0 to mO.Rows.Count-1 do begin
              mORow := TNxRowBusinessObject(mOrderBO.GetLoadedCollectionMonikerForFieldCode(mOrderBO.GetFieldCode('Rows')).BusinessObject[z]);
              mORow.Position := StrToInt(ss2.Values[mORow.OID]);
            end;
           mOrderBO.save;
           Logs.Add(DateTimeToStr(Now)+' - konec řazení objednávky'); }
           Logs.Add(DateTimeToStr(Now)+' - Objednávka úspěšně uložena - id_eshop:'+mExternalNumber+'|id_abra:'+mOrderBO.oid);
           {if (mOrderBO.GetFieldValueAsString('PaymentType_ID')='1000000101') and not(mBillingName='BILLING99') then begin
             Logs.Add(DateTimeToStr(Now)+' - Objednávka se zálohovým listem');
              mPrintList:=TStringList.Create;
              mInputParams := TNxParameters.Create;
              mParam :=  mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
              mParam.AsString := cDepositDocQueue_ID;
              mImportMan := NxCreateDocumentImportManager(OS, Class_ReceivedOrder, Class_IssuedDepositInvoice);
              mImportMan.LoadParams(mInputParams);
              mImportMan.AddInputDocument(mOrderBO.OID);
              mImportMan.Execute;
              mImportMan.OutputDocument.SetFieldValueAsString('ReceivedOrder_ID', mOrderBO.OID);
              mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID',cDepositDocQueue_ID);
              mImportMan.OutputDocument.SetFieldValueAsString('VarSymbol',mOrderBO.GetFieldValueAsString('ExternalNumber'));
              mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID',mOrderBO.GetFieldValueAsString('Firm_ID'));
              mImportMan.OutputDocument.SetFieldValueAsString('PaymentType_ID',mOrderBO.GetFieldValueAsString('PaymentType_ID'));
              mImportMan.OutputDocument.SetFieldValueAsString('TransportationType_ID',mOrderBO.GetFieldValueAsString('TransportationType_ID'));
              mImportMan.OutputDocument.SetFieldValueAsString('Currency_ID',mOrderBO.GetFieldValueAsString('Currency_ID'));
              mImportMan.OutputDocument.SetFieldValueAsString('BankAccount_ID',mOrderBO.GetFieldValueAsString('BankAccount_ID'));
              mImportMan.OutputDocument.save;
              mZLVBO:=mImportMan.OutputDocument;
              //mImportMan.free;
              Logs.Add(DateTimeToStr(Now)+' - zálohový list založen '+mZLVBO.DisplayName+' k objednávce '+mOrderBO.DisplayName);
              mTO:=mZLVBO.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Email');
              //mTextBO:=OS.CreateObject(Class_BO_MailText);
              mtextBO.Load(cEmailText_ID,nil);
              mSubject:=mTextBO.GetFieldValueAsString('X_Subject');
              mBody:=mTextBO.GetFieldValueAsString('X_Note');
              mSubject:=NxSearchReplace(mSubject,'#CISLO#',mZLVBO.DisplayName,[srAll]);
              mBody:=NxSearchReplace(mBody,'#CISLOFAKTURY#',mZLVBO.DisplayName,[srAll]);
              mBody:=NxSearchReplace(mBody,'#VARSYMBOL#',mZLVBO.GetFieldValueAsString('VarSymbol'),[srall]);
              mBody:=NxSearchReplace(mBody,'#DATUMVYSTAVENI#',FormatDateTime('d.m.yyyy',mZLVBO.GetFieldValueAsdateTime('DocDate$Date')),[srall]);
              mBody:=NxSearchReplace(mBody,'#DATUMSPLATNOSTI#',FormatDateTime('d.m.yyyy',mZLVBO.GetFieldValueAsdateTime('DueDate$Date')),[srall]);
              mBody:=NxSearchReplace(mBody,'#CASTKA_MENA#',FormatFloat('0.00,',mZLVBO.GetFieldValueAsFloat('amount')),[srall]);
              mBody:=NxSearchReplace(mBody,'#TEMP#','',[srall]);
              mPrintList.Add(mZLVBO.OID);
              mFileName:=NxSearchReplace(mZLVBO.DisplayName,'/','-',[srAll]);
              CFxReportManager.PrintByIDs(NxCreateContext_1(mZLVBO), mPrintList, GetDynSource(OS, mTextBO.GetFieldValueAsString('X_FormIDI_ID')), mTextBO.GetFieldValueAsString('X_FormIDI_ID'), rtoFile, pekPDF, NxGetTempDir, mFileName + '.pdf');
              mMessage:=SendInternalMail(OS, mTO,'','',
                                 mSubject,mBody,
                                 NxGetTempDir+'\'+ mFileName + '.pdf',mZLVBO.GetFieldValueAsString('Firm_ID'),
                                 cDivision_ID, cEmailAccount_ID,mOrderBO.OID);
              DeleteFile(NxGetTempDir+'\'+ mFileName + '.pdf');
              Logs.Add(DateTimeToStr(Now)+' - zálohový list odeslán na email '+mTO);
              mPrintList.Free;
              mOrderBO.SetFieldValueAsString('PMState_ID','4000000101');
           end;
           if mOrderBO.GetFieldValueAsString('PaymentType_ID')='6000000101' then mOrderBO.SetFieldValueAsString('PMSTate_ID','4000000101'); //platební karta čeká na platbu
           if mOrderBO.GetFieldValueAsString('PaymentType_ID')='1010000101' then mOrderBO.SetFieldValueAsString('PMSTate_ID','4000000101'); //Google pay čeká na platbu
           if mOrderBO.GetFieldValueAsString('PaymentType_ID')='1030000101' then mOrderBO.SetFieldValueAsString('PMSTate_ID','4000000101'); //online platební karta čeká na platbu
           if mOrderBO.GetFieldValueAsString('PaymentType_ID')='2030000101' then mOrderBO.SetFieldValueAsString('PMSTate_ID','4000000101'); //Apple Pay čeká na platbu
           if mOrderBO.GetFieldValueAsString('PaymentType_ID')='2020000101' then mOrderBO.SetFieldValueAsString('PMSTate_ID','4000000101'); //online převod čeká na platbu
           if mOrderBO.GetFieldValueAsString('PaymentType_ID') = '4000000101' then mOrderBO.SetFieldValueAsString('PMSTate_ID','1000000101'); //dobírka
           if (mOrderBO.GetFieldValueAsString('PaymentType_ID') = '2000000101') and (mOrderBO.GetFieldValueAsString('TransportationType_ID') = '00000O1000')
            then mOrderBO.SetFieldValueAsString('PMSTate_ID','1000000101'); //hotově a osobní odběr
           if mBillingName='BILLING99' then mOrderBO.SetFieldValueAsString('PMSTate_ID','1000000101');  //velkoobchod převodem
           if not(NxIsBlank(mOrderBO.GetFieldValueAsString('X_Note'))) then begin
             mOrderBO.SetFieldValueAsString('PMSTate_ID','6000000101');
           if (mOrderBO.GetFieldValueAsFloat('Weight')>15) and (mOrderBO.GetFieldValueAsString('TransportationType_ID')='4000000101') then mOrderBO.SetFieldValueAsString('PMSTate_ID','6000000101');
           if (mXMLHead.getElementAsString('ORDER['+IntToStr(i)+'].CUSTOMER.CUSTOMERTYPE')='customerGroupTypeWholesale') then mOrderBO.SetFieldValueAsString('PMSTate_ID','6000000101');
           end;
           }
           if mOrderBO.NeedSave then  mOrderBO.save;
           mOrderBO.free;
         except
          Logs.Add(DateTimeToStr(Now)+' - Nespecifikovaná chyba!');
          Errors:=TStringList.Create;
          mOrderBO.GetValidateErrors(Errors);
          Logs.AddStrings(Errors);
          Logs.Add(DateTimeToStr(Now)+' '+ ExceptionMessage);
          Errors.free;
         end;
         //konec zakádání OP
       end;
    end;
  end;
  Logs.Add(DateTimeToStr(Now)+' - Ukončení importu');
  Logs.Add(NxReplicate('_',50));
  for i:=0 to Logs.Count-1 do mResult:=mResult+#13#10+Logs.strings[i];
  Success := True;
  LogInfoStr := 'výsledek '+#13#10+mResult;
end;


begin
end.