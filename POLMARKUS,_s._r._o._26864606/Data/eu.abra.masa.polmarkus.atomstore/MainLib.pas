uses '.const', '.fce';

procedure GetDataFromPortal(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
Var
 mToken, mMessage,mOrder_ID,mStoreCard_ID,mStoreCard2_ID, mEAN:string;
 mLogs:TStringList;
 i,j,k,l:Integer;
 mJSON, mJSONOrder:TJSONSuperObject;
 mJSONArray,mJSONOrderArray:TJSONSuperObjectArray;
 mOrderBO, mOrderRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
begin
  mLogs:=TStringList.create;
  mLogs.add(DateTimeToStr(Now)+' - Start import');
  mToken:=GetActualTokenPortal(OS);
  mJSON:=API_Get_PORTAL(cURLPortal+'Abra/AtomOrderList',mToken);
  mLogs.add(DateTimeToStr(Now)+' - Token: '+mToken);
  if mJSON.N['Except'].DataType<>jtNull then begin
    mLogs.add(DateTimeToStr(Now)+' - Error: '+mJSON.S['Except']);
  end else begin
    mJSONArray:=mJSON.AsArray;
    if mJSONArray.Length>0 then begin
      mLogs.Add(DateTimeToStr(Now)+' - Count of orders '+IntToStr(mJSONArray.Length));
      for i:=0 to mJSONArray.Length-1 do begin
        mLogs.Add(DateTimeToStr(Now)+'__________________________________________________________________');
        mLogs.add(DateTimeToStr(Now)+' - Order '+mJSONArray.O[i].S['orderNumber']);
        mOrder_ID:=OS.SQLSelectFirstAsString('Select id from receivedorders where externalnumber='+QuotedStr(mJSONArray.O[i].S['orderNumber'])+' and X_PPProcessed=''N'' ','');
        if not(NxIsEmptyOID(mOrder_ID)) then begin
         mOrderBO:=OS.CreateObject(Class_ReceivedOrder);
         mOrderBO.Load(mOrder_ID,nil);
         mRows:=mOrderBO.GetLoadedCollectionMonikerForFieldCode(mOrderBO.GetFieldCode('Rows'));
         mLogs.add(DateTimeToStr(Now)+' - Order Abra '+mOrderBO.Displayname);
            mJSONOrder:=API_Get_PORTAL(cURLPortal+'Abra/AtomOrder/'+mJSONArray.O[i].S['orderNumber'],mToken);
            mJSONOrderArray:=mJSONOrder.AsArray;
            mLogs.Add(DateTimeToStr(Now)+' - JSON: '+mJSONOrder.AsString);
            mLogs.add(DateTimeToStr(Now)+' - Count of rows '+IntToStr(mJSONOrderArray.Length));
            mLogs.Add(DateTimeToStr(Now)+'__________________________________________________________________');
            for k:=0 to mJSONOrderArray.Length-1 do begin
              mEAN:=mJSONOrderArray.O[k].S['ean'];
              mLogs.Add(DateTimeToStr(Now)+' item '+IntToStr(k)+'  ean '+mEAN+'  item code '+IntToStr(mJSONOrderArray.O[k].I['indexId']));
              mStoreCard_ID:=OS.SQLSelectFirstAsString('SELECT  ID FROM StoreCards A WHERE (((A.EAN LIKE '+QuotedStr(mEAN)+') OR '+
                                                       '(A.ID IN (SELECT SU.Parent_ID FROM StoreEANs SE JOIN StoreUnits SU ON SE.Parent_Id = SU.Id '+
                                                       'WHERE SU.Parent_ID = A.ID AND SE.Ean LIKE '+Quotedstr('N')+')))) AND (A.Hidden = ''N'') ','');
              if NxIsEmptyOID(mStoreCard_ID) then
               mStoreCard_ID:=OS.SQLSelectFirstAsString('Select id from storecards where code='+QuotedStr(IntToStr(mJSONOrderArray.O[k].I['indexId']))+' and hidden=''N'' ','');
              //mLogs.Add(DateTimeToStr(Now)+' AbraSCFromEAN '+mStoreCard_ID+'   AbraSCFromIndexID '+mStoreCard2_ID);
              for l:=0 to mRows.Count-1 do begin
                mOrderRowBO:=mRows.BusinessObject[l];
                if mOrderRowBO.GetFieldValueAsString('StoreCard_ID')=mStoreCard_ID then begin
                  mOrderRowBO.SetFieldValueAsString('X_WZ_Number',mJSONOrderArray.O[k].S['docNumber']);
                  mOrderRowBO.SetFieldValueAsFloat('X_WZ_Quantity',mJSONOrderArray.O[k].D['quantityEshop']);
                end;
              end;
            end;
         mOrderBO.SetFieldValueAsBoolean('X_PPProcessed',True);
         mOrderBO.save;
         mOrderBO.free;
        end else begin
         mLogs.add(DateTimeToStr(Now)+' - Order already processed or not found');
        end;
      end;
    end else begin
      mLogs.add(DateTimeToStr(Now)+' - Error, array of orders is empty');
    end;
  end;
  mLogs.add(DateTimeToStr(Now)+' - end of import');
  mLogs.SaveToFile(cLogPath+'PP_'+FormatDateTime('YYYYMMDDhhmmss',now)+'.txt');
  for i:=0 to mLogs.Count-1 do mMessage:=mMessage+#13#10+mLogs.strings[i];
  Success := True;
  LogInfoStr := ''+mMessage;
end;

procedure GetOrderFromAPI(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mToken,mTokenV3:string;
 mJSON, mJSONProduct:TJSONSuperObject;
 mDate, mID, mMessage, mItem, mItemID, mItemName, mStoreCard_ID, mCountry_ID:string;
 a,i,j,l,m,n:Integer;
 mSCBO, mFirmBO, mFirmOfficeBO, mOrderBO, mRowBO, mSupplierBO:TNxCustomBusinessObject;
 mFirmOffices, mRows, mUnits:TNxCustomBusinessMonikerCollection;
 mLogs:TStringList;
 mFirm_ID, mOrder_ID, mOrgIdentNumber, mStreet, mName, mCity, mOrderStatusName, mEAN, mCountryCode, mQunit, mEmail:string;
 mOrderStatusID, mShippingID, mPaymentID:integer;
 mKoef, mItemTax, mDeliveryDate, mKoefProduct:Extended;
begin
  mToken:='';
  mTokenV3:='';
  mMessage:='';
  mLogs:=TStringList.Create;
  mToken:=GetActualToken(OS);
  //mTokenV3:=GetActualTokenv3(OS);
  if not(NxIsBlank(mToken)) then begin
     mDate:=FormatDateTime('YYYY-MM-DD',date-2);
     //mJSON:=API_GET(cURL+'orders/index?created=2026-06-12',mToken);
     //mJSON.SaveToFile('C:\abragen\dataAPI_pokus.json');
     mJSON:=API_GET(cURL+'orders/index?created[gte]='+mDate,mToken);
     mJSON.SaveToFile('C:\abragen\dataAPI.json');
     mLogs.LoadFromFile(cCurlPath+'token.json');
     mLogs.add('Token V3 '+mTokenV3);
     try
           if mJSON.A['orders'].Length>0 then begin

             mLogs.add(DateTimeToStr(Now)+' - Start import');
             mLogs.Add(DateTimeToStr(Now)+' - Count of orders '+ IntToStr(mJSON.I['total']));
             for a:= 0 to mJSON.A['orders'].Length - 1 do begin
                mID:= inttostr(mJSON.A['orders'].O[a].I['id']);
                mOrgIdentNumber:=mJSON.A['orders'].O[a].O['payment_address'].S['nip'];
                mPaymentID:=mJSON.A['orders'].O[a].O['payment_method'].I['id'];
                mShippingID:=mJSON.A['orders'].O[a].O['shipping_method'].I['id'];
                mOrderStatusID:=mJSON.A['orders'].O[a].O['order_status'].I['id'];
                mOrderStatusName:=mJSON.A['orders'].O[a].O['order_status'].S['name'];
                mFirm_ID:='';
                mOrder_ID:=OS.SQLSelectFirstAsString('Select id from receivedorders where docqueue_id='+QuotedStr(cDocQueue_ID)+' and externalNumber='+QuotedStr(mID),'');
                //mOrder_ID:='R8V6000101';
                if not(NxIsEmptyOID(mOrder_ID)) then begin
                  mOrderBO:=OS.CreateObject(Class_ReceivedOrder);
                  mOrderBO.Load(mOrder_ID,nil);
                  mLogs.Add(DateTimeToStr(Now)+' ID order '+mID+'  DocNumber Abra '+mOrderBO.DisplayName);
                  mOrderBO.free;
                end else begin
                  try
                   mLogs.Add(DateTimeToStr(Now)+NxReplicate('_',50));
                   mLogs.Add(DateTimeToStr(Now)+' ID order '+mID+'  IČ '+mOrgIdentNumber+'  order status ID '+inttostr(mOrderStatusID)+' status name '+mOrderStatusName);
                   mLogs.Add(DateTimeToStr(Now)+' Shipping ID '+IntToStr(mShippingID)+' Payment ID '+IntToStr(mPaymentID));
                   mLogs.Add(DateTimeToStr(Now)+NxReplicate('_',50));
                   mEmail:=mJSON.A['orders'].O[a].O['user'].S['email'];
                   if Length(mJSON.A['orders'].O[a].S['date_shipment'])>6 then
                    mDeliveryDate:=mCompileDate(mJSON.A['orders'].O[a].S['date_shipment']) else
                    mDeliveryDate:=Date;
                   //hlavička začátek
                    //dohledání firmy a dodací adresy
                       if not(NxIsBlank(mOrgIdentNumber)) then begin
                          mFirm_ID:=OS.SQLSelectFirstAsString('Select id from firms where firm_id is null and hidden=''N'' and OrgIdentNumber='+QuotedStr(mOrgIdentNumber),'');
                          if NxIsEmptyOID(mFirm_ID) then mFirm_ID:=OS.SQLSelectFirstAsString('Select f.id from firms f left join addresses a on f.residenceaddress_id=a.id where '+
                                                                  'f.firm_id is null and f.hidden=''N'' and a.email='+QuotedStr(mEmail),'');
                          if NxIsEmptyOID(mFirm_ID) then begin
                            mFirmBO:=OS.CreateObject(Class_Firm);
                            mFirmBO.New;
                            mFirmBO.prefill;
                            mFirmBO.SetFieldValueAsString('Name',mJSON.A['orders'].O[a].O['payment_address'].S['company']);
                            mFirmBO.SetFieldValueAsString('OrgIdentNumber',mJSON.A['orders'].O[a].O['payment_address'].S['nip']);
                            if NxIsBlank(mJSON.A['orders'].O[a].O['payment_address'].S['street_number_2']) then
                             mStreet:=mJSON.A['orders'].O[a].O['payment_address'].S['street']+' '+mJSON.A['orders'].O[a].O['payment_address'].S['street_number_1'] else
                             mStreet:=mJSON.A['orders'].O[a].O['payment_address'].S['street']+' '+mJSON.A['orders'].O[a].O['payment_address'].S['street_number_1']+'/'+mJSON.A['orders'].O[a].O['payment_address'].S['street_number_2'];
                            mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.Street',mStreet);
                            mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.City',mJSON.A['orders'].O[a].O['payment_address'].S['city']);
                            mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.PostCode',mJSON.A['orders'].O[a].O['payment_address'].S['postcode']);
                            if not(NxIsBlank(mJSON.A['orders'].O[a].O['payment_address'].S['lastname'])) then
                             mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.Recipient',AnsiLeftStr(Trim(mJSON.A['orders'].O[a].O['payment_address'].S['firstname']+' '+mJSON.A['orders'].O[a].O['payment_address'].S['lastname']),60));
                            mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.Country',mJSON.A['orders'].O[a].O['payment_address'].O['country'].S['name']);
                            mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.CountryCode',mJSON.A['orders'].O[a].O['payment_address'].O['country'].S['code']);
                            mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.PhoneNumber1',mJSON.A['orders'].O[a].O['payment_address'].S['phone']);
                            mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.Email',mEmail);
                            mFirmBO.SetFieldValueAsString('X_BusTransaction_ID',cBusTransaction_ID);
                            mFirmBO.Save;
                            mFirm_ID:=mFirmBO.OID;
                            mFirmBO.free;
                          end;
                       end else begin
                         mName:=Trim(mJSON.A['orders'].O[a].O['payment_address'].S['firstname']+' '+mJSON.A['orders'].O[a].O['payment_address'].S['lastname']);
                         if NxIsBlank(mJSON.A['orders'].O[a].O['payment_address'].S['street_number_2']) then
                             mStreet:=mJSON.A['orders'].O[a].O['payment_address'].S['street']+' '+mJSON.A['orders'].O[a].O['payment_address'].S['street_number_1'] else
                             mStreet:=mJSON.A['orders'].O[a].O['payment_address'].S['street']+' '+mJSON.A['orders'].O[a].O['payment_address'].S['street_number_1']+'/'+mJSON.A['orders'].O[a].O['payment_address'].S['street_number_2'];
                         mCity:=mJSON.A['orders'].O[a].O['payment_address'].S['city'];
                         mFirm_ID:=OS.SQLSelectFirstAsString('Select f.id from firms f left join addresses a on f.residenceaddress_id=a.id where '+
                                                             'f.firm_id is null and f.hidden=''N'' and f.name='+QuotedStr(mName)+
                                                             ' and a.street='+QuotedStr(mStreet)+' and a.city='+QuotedStr(mCity),'');
                         if NxIsEmptyOID(mFirm_ID) then mFirm_ID:=OS.SQLSelectFirstAsString('Select f.id from firms f left join addresses a on f.residenceaddress_id=a.id where '+
                                                                  'f.firm_id is null and f.hidden=''N'' and a.email='+QuotedStr(mEmail),'');
                         if NxIsEmptyOID(mFirm_ID) then begin
                            mFirmBO:=OS.CreateObject(Class_Firm);
                            mFirmBO.New;
                            mFirmBO.prefill;
                            mFirmBO.SetFieldValueAsString('Name',mName);
                            mFirmBO.SetFieldValueAsString('OrgIdentNumber',mJSON.A['orders'].O[a].O['payment_address'].S['nip']);
                            if NxIsBlank(mJSON.A['orders'].O[a].O['payment_address'].S['street_number_2']) then
                             mStreet:=mJSON.A['orders'].O[a].O['payment_address'].S['street']+' '+mJSON.A['orders'].O[a].O['payment_address'].S['street_number_1'] else
                             mStreet:=mJSON.A['orders'].O[a].O['payment_address'].S['street']+' '+mJSON.A['orders'].O[a].O['payment_address'].S['street_number_1']+'/'+mJSON.A['orders'].O[a].O['payment_address'].S['street_number_2'];
                            mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.Street',mStreet);
                            mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.City',mJSON.A['orders'].O[a].O['payment_address'].S['city']);
                            mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.PostCode',mJSON.A['orders'].O[a].O['payment_address'].S['postcode']);
                            if not(NxIsBlank(mJSON.A['orders'].O[a].O['payment_address'].S['lastname'])) then
                             mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.Recipient',AnsiLeftStr(Trim(mJSON.A['orders'].O[a].O['payment_address'].S['firstname']+' '+mJSON.A['orders'].O[a].O['payment_address'].S['lastname']),60));
                            mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.Country',mJSON.A['orders'].O[a].O['payment_address'].O['country'].S['name']);
                            mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.CountryCode',mJSON.A['orders'].O[a].O['payment_address'].O['country'].S['code']);
                            mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.PhoneNumber1',mJSON.A['orders'].O[a].O['payment_address'].S['phone']);
                            mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.Email',mEmail);
                            mFirmBO.SetFieldValueAsString('X_BusTransaction_ID',cBusTransaction_ID);
                            mFirmBO.Save;
                            mFirm_ID:=mFirmBO.OID;
                            mFirmBO.free;
                         end;
                       end;
                    //konec dohledání firmy a adresy
                    mOrderBO:=OS.CreateObject(Class_ReceivedOrder);
                    mOrderBO.New;
                    mOrderBO.Prefill;
                    mOrderBO.SetFieldValueAsString('DocQueue_ID',cDocQueue_ID);
                    mOrderBO.SetFieldValueAsString('ExternalNumber',mID);
                    mOrderBO.SetFieldValueAsString('Description','obj. č. '+mID);
                    mOrderBO.SetFieldValueAsString('Firm_ID',mFirm_ID);
                    mOrderBO.SetFieldValueAsBoolean('PricesWithVAT',True);
                    mOrderBO.setFieldvalueAsDateTime('U_datum_dodani',mDeliveryDate);
                    mOrderBO.SetFieldValueAsString('Currency_ID',OS.SQLSelectFirstAsString('Select id from currencies where code='+QuotedStr(mJSON.A['orders'].O[a].O['currency'].S['code']),'0000CZK000'));
                    //zjištění režimu, při diagnostice země nastavujeme režim OSS
                      mCountryCode:=UpperCase(mJSON.A['orders'].O[a].O['payment_address'].O['country'].S['code']);
                      if not(NxIsBlank(mCountryCode)) and not(mCountryCode='CZ') then begin
                        mCountry_ID:=OS.SQLSelectFirstAsString('Select id from countries where code='+QuotedStr(mCountryCode)+' and hidden=''N'' ','');;
                        if not(NxIsBlank(mOrderBO.GetFieldValueAsString('Firm_ID.VATIdentNumber'))) then begin
                           mOrderBO.SetFieldValueAsInteger('TradeType',2);
                           mOrderBO.SetFieldValueAsString('Country_ID',mCountry_ID);
                         end else begin
                           mOrderBO.SetFieldValueAsInteger('TradeType',7);
                           mOrderBO.SetFieldValueAsString('Country_ID',mCountry_ID);
                           mOrderBO.SetFieldValueAsString('VATCountry_ID','00000CZ000');
                         end;
                      end;
                    //konec režimu OSS
                    //doručovací adresa je natrvdo doručovací adresa
                        mOrderBO.SetFieldValueAsInteger('DeliveryType',3);
                         if NxIsBlank(mJSON.A['orders'].O[a].O['shipping_address'].S['street_number_2']) then
                             mStreet:=mJSON.A['orders'].O[a].O['shipping_address'].S['street']+' '+mJSON.A['orders'].O[a].O['shipping_address'].S['street_number_1'] else
                             mStreet:=mJSON.A['orders'].O[a].O['shipping_address'].S['street']+' '+mJSON.A['orders'].O[a].O['shipping_address'].S['street_number_1']+'/'+mJSON.A['orders'].O[a].O['shipping_address'].S['street_number_2'];
                         mOrderBO.SetFieldValueAsString('DeliveryAddress_ID.street',mStreet);
                         mOrderBO.SetFieldValueAsString('DeliveryAddress_ID.City',mJSON.A['orders'].O[a].O['shipping_address'].S['city']);
                         mOrderBO.SetFieldValueAsString('DeliveryAddress_ID.PhoneNumber1',mJSON.A['orders'].O[a].O['shipping_address'].S['phone']);
                         mOrderBO.SetFieldValueAsString('DeliveryAddress_ID.PostCode',mJSON.A['orders'].O[a].O['shipping_address'].S['postcode']);
                         mOrderBO.SetFieldValueAsString('DeliveryAddress_ID.email',mJSON.A['orders'].O[a].O['shipping_address'].S['email']);
                         mOrderBO.SetFieldValueAsString('DeliveryAddress_ID.Country',mJSON.A['orders'].O[a].O['shipping_address'].O['country'].S['name']);
                         mOrderBO.SetFieldValueAsString('DeliveryAddress_ID.CountryCode',mJSON.A['orders'].O[a].O['shipping_address'].O['country'].S['code']);
                         if not(NxIsBlank(mJSON.A['orders'].O[a].O['shipping_address'].S['lastname'])) then
                           mOrderBO.SetFieldValueAsString('DeliveryAddress_ID.Recipient',AnsiLeftStr(Trim(mJSON.A['orders'].O[a].O['shipping_address'].S['firstname']+' '+mJSON.A['orders'].O[a].O['shipping_address'].S['lastname']),60));
                    //konec doručovací adresy
                    //začátek úhrady a dopravy
                       case mShippingID of
                        11 : mOrderBO.SetFieldValueAsString('TransportationType_ID','2100000101');   //zásilkovna
                        2  : mOrderBO.SetFieldValueAsString('TransportationType_ID','1110000101');   // DPD kurýr
                        10 : mOrderBO.SetFieldValueAsString('TransportationType_ID','00000O1000');   // DPD kurýr
                       end;
                       case mPaymentID of
                        10 : mOrderBO.SetFieldValueAsString('PaymentType_ID','6000000101');   //platba kartou
                        11 : mOrderBO.SetFieldValueAsString('PaymentType_ID','1100000101');   // PayU
                        3  : mOrderBO.SetFieldValueAsString('PaymentType_ID','4000000101');   // dobírka
                       end;
                    //konec úhrady a dopravy
                    mLogs.Add(DateTimeToStr(Now)+' Receipt number: '+mJSON.A['orders'].O[a].O['receipt'].S['number']);
                    mOrderBO.SetFieldValueAsString('X_WZString',mJSON.A['orders'].O[a].O['receipt'].S['number']);
                    mOrderBO.SetFieldValueAsString('X_WZDelimitedString',ExtractBODNumbers(mOrderBO.GetFieldValueAsString('X_WZString')));
                    mRows:=mOrderBO.GetLoadedCollectionMonikerForFieldCode(mOrderBO.GetFieldCode('Rows'));
                  //hlavička konec
                  // řádky začátek
                  for j:=0 to mJSON.A['orders'].O[a].A['products'].Length - 1 do begin
                     //práce s kartou, dohledávání, zakládání
                     mItem:=mJSON.A['orders'].O[a].A['products'].O[j].O['product'].S['code'];
                     mItemID:= mJSON.A['orders'].O[a].A['products'].O[j].O['product'].S['id'];
                     mItemTax:=mJSON.A['orders'].O[a].A['products'].O[j].O['tax'].D['rate'];
                     mQunit:=mJSON.A['orders'].O[a].A['products'].O[j].S['unit'];
                     mItemName:=mJSON.A['orders'].O[a].A['products'].O[j].S['product_name'];
                     mJSONProduct:=API_GET(cURL+'products/get/'+mItemID,mToken);
                     mJSONProduct.SaveToFile('C:\AtomStore_logs\JSON\'+mItemID+'.json');
                     mKoefProduct:=1;
                     for n:=0 to mJSONProduct.O['product'].A['attributes'].length-1 do begin
                      if mJSONProduct.O['product'].A['attributes'].O[n].I['id']=cJSONProductattributeIDforEAN then begin
                        mEAN:=mJSONProduct.O['product'].A['attributes'].O[n].A['values'].O[0].O['value'].S['pol'];
                        mLogs.Add(DateTimeToStr(Now)+' AtomStore ID: '+mItemID+' EAN: '+mEAN);
                      end;
                      if mJSONProduct.O['product'].A['attributes'].O[n].I['id']=cJSONProductattributeForKoef then begin
                        mKoefProduct:=mJSONProduct.O['product'].A['attributes'].O[n].A['values'].O[0].O['value'].D['pol'];
                        mLogs.Add(DateTimeToStr(Now)+' AtomStore ID: '+mItemID+' Koef Product: '+FloatToStr(mKoefProduct));
                      end;
                     end;
                     mStoreCard_ID:=OS.SQLSelectFirstAsString('Select id from storecards where hidden=''N'' and code='+QuotedStr(mItem),'');
                     if NxIsEmptyOID(mStoreCard_ID) then
                      mStoreCard_ID:=OS.SQLSelectFirstAsString('SELECT  ID FROM StoreCards A WHERE (((A.EAN LIKE '+QuotedStr(mEAN)+') OR '+
                                                       '(A.ID IN (SELECT SU.Parent_ID FROM StoreEANs SE JOIN StoreUnits SU ON SE.Parent_Id = SU.Id '+
                                                       'WHERE SU.Parent_ID = A.ID AND SE.Ean LIKE '+Quotedstr('N')+')))) AND (A.Hidden = ''N'') ','');
                     mLogs.Add(DateTimeToStr(Now)+' order Item: '+mItem+' '+mItemName+'   Tax: '+FloatToStr(mItemTax)+' Unit: '+mQunit);
                     if mQunit='opakowanie' then mQunit:='bal';
                     if mQunit='sztuka' then mQunit:='ks';
                     if mQunit='para' then mQunit:='pár';
                     if mQunit='komplet' then mQunit:='sada';
                     if Length(mQunit)>5 then mQunit:=AnsiLeftStr(mQunit,5);
                     mLogs.Add(DateTimeToStr(Now)+' Unit after translation: '+mQunit);
                     if not(NxIsEmptyOID(mStoreCard_ID)) then begin
                       mSCBO:=OS.CreateObject(Class_StoreCard);
                       mSCBO.Load(mStoreCard_ID,nil);
                       mLogs.Add(DateTimeToStr(Now)+' Abra item found as '+mSCBO.DisplayName);
                       mSCBO.free;
                     end else begin
                       mSCBO:=OS.CreateObject(Class_StoreCard);
                       mSCBO.new;
                       mSCBO.prefill;
                       mSCBO.SetFieldValueAsString('Code', mItem);
                       mSCBO.SetFieldValueAsString('Name', mItemName);
                       mSCBO.SetFieldValueAsString('StoreCardCategory_ID','1000000101');
                       mSCBO.SetFieldValueAsString('VatRate_ID',GetVatRate_ID(OS,mOrderBO.GetFieldValueAsString('Country_ID'), inttostr(trunc(mItemTax))));
                       mUnits:=mSCBO.GetLoadedCollectionMonikerForFieldCode(mSCBO.GetFieldCode('StoreUnits'));
                       mUnits.BusinessObject[0].SetFieldValueAsString('Code',mQunit);
                       mUnits.BusinessObject[0].SetFieldValueAsString('EAN',mEAN);
                       mSCBO.SetFieldValueAsString('MainUnitCode',mQunit);
                       mSCBO.SetFieldValueAsString('Producer_ID','2VA0000101');
                       mSCBO.SetFieldValueAsInteger('X_Category',5);
                       mSCBO.save;
                       mLogs.Add(DateTimeToStr(Now)+' Abra item created as '+mSCBO.DisplayName);
                       mStoreCard_ID:=mSCBO.OID;
                       mSCBO.free;
                       mSupplierBO:=OS.CreateObject(Class_Supplier);
                       mSupplierBO.New;
                       mSupplierBO.prefill;
                       mSupplierBO.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
                       mSupplierBO.SetFieldValueAsString('Firm_ID','2VA0000101');
                       mSupplierBO.SetFieldValueAsString('ExternalNumber', mItem);
                       mSupplierBO.Save;
                       mSupplierBO.free;
                     end;
                     //mám kartu, i založenou
                     mRowBO:=mRows.AddNewObject;
                     mrowBO.SetFieldValueAsInteger('RowType',3);
                     mRowBO.SetFieldValueAsString('Store_ID',cStore_ID);
                     mRowBo.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
                     mRowBO.SetFieldValueAsFloat('Quantity',mJSON.A['orders'].O[a].A['products'].O[j].D['quantity']*mKoefProduct);
                     mRowBO.SetFieldValueAsFloat('UnitPrice',mJSON.A['orders'].O[a].A['products'].O[j].O['price'].D['brutto']/mKoefProduct);
                     if mOrderBO.GetFieldValueAsInteger('TradeType')=7 then
                        mRowBO.SetFieldValueAsString('VatRate_ID',
                        GetVatRate_ID(OS,mOrderBO.GetFieldValueAsString('Country_ID'),
                        inttostr(trunc(mJSON.A['orders'].O[a].A['products'].O[j].O['tax'].D['rate']))));
                     if mOrderBO.GetFieldValueAsInteger('TradeType')=2 then
                        mRowBO.SetFieldValueAsString('VatRate_ID','00000X0000');
                     mRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);
                     mLogs.Add(DateTimeToStr(Now)+' StoreRow was added with VAT: '+ mRowBO.GetFieldValueAsString('VatRate_ID'));
                  end;
                  //řádky konec
                    //řádky pro dopravu
                     if mJSON.A['orders'].O[a].O['shipping_method'].D['price']>0 then begin
                     mRowBO:=mRows.AddNewObject;
                     //mrowBO.SetFieldValueAsInteger('RowType',1);
                     mRowBO.SetFieldValueAsInteger('RowType',3);
                     mRowBO.SetFieldValueAsString('Store_ID',cStore_ID);
                     mRowBO.SetFieldValueAsString('StoreCard_ID',cTransportSC_ID);
                     mRowBO.SetFieldValueAsFloat('Quantity',1);
                     mRowBO.SetFieldValueAsFloat('UnitPrice',0);
                     //mRowBO.SetFieldValueAsString('Text',mJSON.A['orders'].O[a].O['shipping_method'].S['name']);
                     //mRowBO.SetFieldValueAsString('VatRate_ID',
                     //   GetVatRate_ID(OS,mOrderBO.GetFieldValueAsString('Country_ID'),
                     //   inttostr(trunc(mJSON.A['orders'].O[a].O['shipping_method'].D['tax']))));
                     if mOrderBO.GetFieldValueAsInteger('TradeType')=2 then
                        mRowBO.SetFieldValueAsString('VatRate_ID','00000X0000');
                     //mKoef:=(100+mRowBO.GetFieldValueAsFloat('VatRate_ID.Tariff'))/100;
                     mKoef:=1;
                     mRowBO.SetFieldValueAsFloat('TotalPrice',mJSON.A['orders'].O[a].O['shipping_method'].D['price']/mKoef);
                     mRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);
                     mLogs.Add(DateTimeToStr(Now)+' DeliveryRow VAT% '+inttostr(trunc(mJSON.A['orders'].O[a].O['shipping_method'].D['tax'])));
                     mLogs.Add(DateTimeToStr(Now)+' DeliveryRow '+mRowBO.getFieldValueAsString('Text')+' was added with VAT_ID: '+ mRowBO.GetFieldValueAsString('VatRate_ID'));
                     end;
                     //řádky pro platbu
                     if mJSON.A['orders'].O[a].O['payment_method'].D['price']>0 then begin
                     mRowBO:=mRows.AddNewObject;
                     //mrowBO.SetFieldValueAsInteger('RowType',1);
                     mRowBO.SetFieldValueAsInteger('RowType',3);
                     mRowBO.SetFieldValueAsString('Store_ID',cStore_ID);
                     mRowBO.SetFieldValueAsString('StoreCard_ID',cPaymentSC_ID);
                     mRowBO.SetFieldValueAsFloat('Quantity',1);
                     mRowBO.SetFieldValueAsFloat('UnitPrice',0);
                    // mRowBO.SetFieldValueAsString('Text',mJSON.A['orders'].O[a].O['payment_method'].S['name']);
                    // mRowBO.SetFieldValueAsString('VatRate_ID',
                    //    GetVatRate_ID(OS,mOrderBO.GetFieldValueAsString('Country_ID'),
                    //    inttostr(trunc(mJSON.A['orders'].O[a].O['payment_method'].D['tax']))));
                     if mOrderBO.GetFieldValueAsInteger('TradeType')=2 then
                        mRowBO.SetFieldValueAsString('VatRate_ID','00000X0000');
                     //mKoef:=(100+mRowBO.GetFieldValueAsFloat('VatRate_ID.Tariff'))/100;
                     mKoef:=1;
                     mRowBO.SetFieldValueAsFloat('TotalPrice',mJSON.A['orders'].O[a].O['payment_method'].D['price']/mKoef);
                     mRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);
                     mLogs.Add(DateTimeToStr(Now)+' PaymentRow VAT% '+inttostr(trunc(mJSON.A['orders'].O[a].O['payment_method'].D['tax'])));
                     mLogs.Add(DateTimeToStr(Now)+' PaymentRow '+mRowBO.getFieldValueAsString('Text')+' was added with VAT_ID: '+ mRowBO.GetFieldValueAsString('VatRate_ID'));
                     end;
                      //řádky pro slevu
                     if mJSON.A['orders'].O[a].O['coupon'].D['value']>0 then begin
                       mRowBO:=mRows.AddNewObject;
                       mrowBO.SetFieldValueAsInteger('RowType',1);
                       mRowBO.SetFieldValueAsString('Text',mJSON.A['orders'].O[a].O['coupon'].S['name']);
                       mRowBO.SetFieldValueAsString('VatRate_ID',
                          GetVatRate_ID(OS,mOrderBO.GetFieldValueAsString('Country_ID'),
                          inttostr(trunc(mJSON.A['orders'].O[a].O['payment_method'].D['tax']))));
                       if mOrderBO.GetFieldValueAsInteger('TradeType')=2 then
                          mRowBO.SetFieldValueAsString('VatRate_ID','00000X0000');
                       //mKoef:=(100+mRowBO.GetFieldValueAsFloat('VatRate_ID.Tariff'))/100;
                       mKoef:=1;
                       mRowBO.SetFieldValueAsFloat('TotalPrice',-mJSON.A['orders'].O[a].O['coupon'].D['value']/mKoef);
                       mRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);
                       mLogs.Add(DateTimeToStr(Now)+' Coupon VAT% '+inttostr(trunc(mJSON.A['orders'].O[a].O['payment_method'].D['tax'])));
                       mLogs.Add(DateTimeToStr(Now)+' Coupon '+mRowBO.getFieldValueAsString('Text')+' was added with VAT_ID: '+ mRowBO.GetFieldValueAsString('VatRate_ID'));
                     end;
                  //ukládání objednávky
                   mOrderBO.SetFieldValueAsBoolean('X_FromAPI',True);
                   mOrderBO.save;
                   mLogs.Add(DateTimeToStr(Now)+NxReplicate('_',50));
                   mLogs.Add(DateTimeToStr(Now)+' ID order '+mID+' new created order Abra '+mOrderBO.DisplayName);
                   mLogs.Add(DateTimeToStr(Now)+NxReplicate('_',50));
                   mOrderBO.free;
                  //konec ukládání objednávky
               except
                   mLogs.Add(DateTimeToStr(Now)+NxReplicate('_',50));
                   mLogs.Add(DateTimeToStr(Now)+' ID order '+mID+' error: '+#13#10+ExceptionMessage);
                   mLogs.Add(DateTimeToStr(Now)+NxReplicate('_',50));
               end;
              end;
             end;
            mLogs.add(DateTimeToStr(Now)+' - end of import');
           end;
     except
       mLogs.add(DateTimeToStr(Now)+' - '+ExceptionMessage);
     end;
  end;
  mLogs.SaveToFile(cLogPath+'AS_'+FormatDateTime('YYYYMMDDhhmmss',now)+'.txt');
  for i:=0 to mLogs.Count-1 do mMessage:=mMessage+#13#10+mLogs.strings[i];
  Success := True;
  LogInfoStr := ''+mMessage;
end;



procedure  SendInvoiceToAtomStore(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mLogs, mInvoiceList, mPrintList:TStringList;
 mToken, mOrderNumber:string;
 mBO:TNxCustomBusinessObject;
 i:integer;
 mJSON, mJSONOrderStatus, mResJSON, mResJSON2, mPDFJSON, mOrderJSON, mDataJSON:TJSONSuperObject;
 mBytes:TBytes;
 mBase64String, mFileName:string;
begin
  mLogs:=TStringList.Create;
  mToken:=GetActualToken(OS);
  if not(NxIsBlank(mToken)) then begin
    mLogs.add(DateTimeToStr(Now)+' - Start export');
    mInvoiceList:=TStringList.Create;
    OS.SQLSelect('Select id from issuedinvoices where X_FromAPI=''A'' and X_SentToAtomStore=''N'' and DocDate$Date>'+NxFloatToIBStr(date-7), mInvoiceList);
    mLogs.add(DateTimeToStr(Now)+' - Count of Invoices: '+IntToStr(mInvoiceList.count));
    if mInvoiceList.count>0 then begin
     mLogs.Add(DateTimeToStr(Now)+' __________________________________________________________________');
     for i:=0 to mInvoiceList.count-1 do begin
      try
       mBO:=OS.CreateObject(Class_IssuedInvoice);
       mBO.Load(mInvoiceList.Strings[i],nil);
         mLogs.Add(DateTimeToStr(Now)+' processing invoice: '+mBO.DisplayName);
         mOrderNumber:=OS.SQLSelectFirstAsString('Select ro.externalnumber from storedocuments2 sd2 join receivedorders ro on ro.id=sd2.provide_id '+
                                                 ' join issuedinvoices2 ii2 on sd2.id=ii2.providerow_id where ii2.parent_id='+QuotedStr(mBO.OID),'');
         mLogs.Add(DateTimeToStr(Now)+' order number: '+mOrderNumber);
         mLogs.SaveToFile(cLogPath+'SI_'+mbo.GetFieldValueAsString('VarSymbol')+'.txt');
         if not(NxIsBlank(mOrderNumber)) then begin
           mPrintList:=TStringList.Create;
           mPrintList.Clear;
           mPrintList.Add(mBO.OID);
           mJSON:=TJSONSuperObject.Create;
           mJSONOrderStatus:=TJSONSuperObject.Create;
           mJSONOrderStatus.I['id']:=28;
           mJSONOrderStatus.S['invoiceNumber']:=mBO.DisplayName;
           mJSON.O['order_status']:=mJSONOrderStatus;
           mLogs.Add(DateTimeToStr(Now)+' '+mJSON.AsString);
           mResJSON:=API_PUT(cURL+'orders/status/'+mOrderNumber+'/language:cze',mToken,mJSON);
           mLogs.Add(DateTimeToStr(Now)+' '+mResJSON.AsString);
           if mResJSON.S['status']='ok' then begin
             mBO.SetFieldValueAsBoolean('X_SentToAtomStore',True);
           end else begin
             mBO.SetFieldValueAsBoolean('X_SentToAtomStore',True);
             mBO.SetFieldValueAsString('X_AtomStore_Status', AnsiLeftStr(mResJSON.S['error'],100))
           end;
           mFileName:=NxSearchReplace(mBO.DisplayName,'/','-',[srAll])+'.pdf';
           mBytes:= CFxReportManager.PrintByIDsToBytes(NxCreateContext(OS), mPrintList, GetDynSource(OS,'1FH0000101'), '1FH0000101', pekPDF);
           mBase64String:=EncodeBase64(mBytes);
           mPDFJson:=TJSONSuperObject.Create;
           mDataJSON:=TJSONSuperObject.Create;
           mDataJSON.S['name']:=mFileName;
           mDataJSON.S['content']:=mBase64String;
           mPDFJSON.S['number']:=mBO.DisplayName;
           mPDFJSON.DT8601['date_created']:=mbo.GetFieldValueAsDateTime('DocDate$Date');
           mPDFJSON.DT8601['date_sale']:=mbo.GetFieldValueAsDateTime('DocDate$Date');
           mPDFJSON.DT8601['date_payment']:=mbo.GetFieldValueAsDateTime('DocDate$Date');
           mPDFJSON.S['payment_method']:=mBO.GetFieldValueAsString('PaymentType_ID.Name');
           mPDFJSON.S['currency_id']:=mBO.GetFieldValueAsString('Currency_ID.Code');
           mPDFJSON.O['pdf']:=mDataJSON;
           mPDFJSON.SaveToFile(cLogPath+NxSearchReplace(mBO.DisplayName,'/','-',[srAll])+'.json');
           mLogs.Add(DateTimeToStr(Now)+' PDF JSON Created');
           mResJSON2:=API_POST2(cURL+'invoices/create/'+mOrderNumber+'/language:cze',mToken,mPDFJSON);
           mResJSON2.SaveToFile(clogPath+'result_'+NxSearchReplace(mBO.DisplayName,'/','-',[srAll])+'.json');
           if mResJSON2.S['status']='created' then
             mBO.SetFieldValueAsString('X_URL_AtomStore', mResJSON2.S['invoice.pdf.url'])
            else
              mBO.SetFieldValueAsString('X_AtomStore_Status', 'PDF nevytvořeno');
         end;

       if mBO.NeedSave then mBO.save;
       mBO.free;
      except
        mLogs.Add(DateTimeToStr(Now)+' '+mbo.DisplayName+' Chyba je v logu');
        CFxLog.SaveLog(NxCreateContext(OS),'ERR','Chyba odesílání faktur '+mbo.displayname,ExceptionMessage,2,Now);
      end;
     end;
     mLogs.Add(DateTimeToStr(Now)+' __________________________________________________________________');
    end;
    mLogs.add(DateTimeToStr(Now)+' - End export');
  end;
  mLogs.SaveToFile(cLogPath+'SI_'+FormatDateTime('YYYYMMDDhhmmss',now)+'.txt');
  Success := True;
  LogInfoStr := ''+#13#10+mLogs.Text;
end;


begin
end.