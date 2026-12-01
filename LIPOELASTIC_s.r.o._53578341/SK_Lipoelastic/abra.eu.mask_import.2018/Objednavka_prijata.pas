uses 'abra.eu.mask.2017.predvyplneni.funkce','Synchronizace.API',
       'EU.Aabra.Mask.Validace.lib',
       'abra.eu.mask_import.2018.lib',
          '_Knihovny_ALL.Komunikace';






procedure ZpracujSouborZFronty (OS: TNxCustomObjectSpace; var ProcessContinue: Boolean; Directory: string; FileName: string;msite:TDynSiteForm);
var
mOutputDocument:TNxCustomBusinessObject;
begin

  mOutputDocument:=ImportFile2(OS, Directory + '\' + FileName,Directory,filename,msite,False,false,0,'1000000301');


  if mOutputDocument.oid<>'' then begin
     // mOutputDocument.save;
      ProcessContinue:=true;
      //  iSendmsg(OS, mOutputDocument , '01CPMINJW3DL342X01C0CX3FCC',
      //                                                                mOutputDocument.DisplayName  + ' -  byl vytvořen novy doklad ',     // popis
      //                                                                'Nový import: ' + mOutputDocument.DisplayName + ' pro ' + mOutputDocument.GetFieldValueAsString('Firm_ID.Name'),                          // tělo
      //                                                                '1000000301' ,                      // komu
      //                                                                mOutputDocument.getFieldValueAsString('CreatedBy_ID')); // kdo
  end;
end;






function ImportFile2(OS: TNxCustomObjectSpace; AFileName: string;directory: string;filename: string;msite:TDynSiteForm;rucne:boolean;chyba:boolean;index:Integer;mUser_ID:string) : TNxCustomBusinessObject;
var
mID_Docqueue_iD,mID_Store_iD:string;
mObchodniPripad,mdivision_id:string;
mstore_id:string;
mBustransaction_ID:string;
mfind_string:string;
mr,mrsa,mxax:tstringlist;
mStoreCard_ID:string;
mBO_adress:TNxCustomBusinessObject;
mAdress_id:string;
mi_result:integer;
mMon:TNxCustomBusinessMonikerCollection;
mstorecard_text:string;
mbo_docqueue:TNxCustomBusinessObject;
mQunit:string;
mPacName:string;
mabraqunit:string;
mTyp_Eshopu:string;
mUnicodeName,mUnicodeCity,mUnicodeStreet,mUnicodeLocation,mUnicodeFullName,mID_BankAccount:string;
mCode: integer;
mBusOrder_ID,mBusProject_ID,mbo_id:string;
mTariff: String;
mcenabezdph,bcenasdph:boolean;
mboolean:boolean;
mValidate:boolean;
begin
    mValidate:=false;
    mUnicodeName:='';
    mUnicodeCity:='';
    mUnicodeStreet:= '';
    mUnicodeLocation:='';
    mUnicodeFullName:='';
    if not FileExists(AFileName) then begin
      //Result := False;
      exit;
    end else begin

    try
      mXMLHead := TNxScriptingXMLWrapper.Create;
        mXMLHead.loadFromFile(AFileName);


                      if ErrtElementString(mXMLHead ,'ABRADocuments') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments" nebyl nalezen',nil) ;
                      //if ErrtElementString(mXMLHead ,'ABRADocument.Docid') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Docid" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Docname') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Docname" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Docqueue') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Docqueue" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Ordnumber') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Ordnumber" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Period') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Period" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Division') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Division" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Bank_code') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Bank_code" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Obchod') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Obchod" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Obchodnik') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Obchodnik" nebyl nalezen',nil) ;

                      if ErrtElementString(mXMLHead ,'ABRADocument.Customer.VATPayor') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.VATPayor" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Customer.Name') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.Name" nebyl nalezen',nil) ;
                      //if ErrtElementString(mXMLHead ,'ABRADocument.Customer.AllName') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.AllName" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Customer.OrgIdentNumber') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.OrgIdentNumber" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Customer.VATOrgIdentNumber') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.VATOrgIdentNumber" nebyl nalezen',nil) ;

                      if ErrtElementString(mXMLHead ,'ABRADocument.Customer.ResidenceAddress') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.ResidenceAddress" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Customer.ResidenceAddress.Street') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.ResidenceAddress.Street" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Customer.ResidenceAddress.City') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.ResidenceAddress.City" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Customer.ResidenceAddress.PostCode') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.ResidenceAddress.PostCode" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Customer.ResidenceAddress.CountryCode') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.ResidenceAddress.CountryCode" nebyl nalezen',nil) ;
                      //if ErrtElementString(mXMLHead ,'ABRADocument.Customer.ResidenceAddress.Tel1') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.ResidenceAddress.Tel1" nebyl nalezen',nil) ;
                      //if ErrtElementString(mXMLHead ,'ABRADocument.Customer.ResidenceAddress.Tel2') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.ResidenceAddress.Tel2" nebyl nalezen',nil) ;
                     // if ErrtElementString(mXMLHead ,'ABRADocument.Customer.ResidenceAddress.email') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.ResidenceAddress.email" nebyl nalezen',nil) ;
                     // if ErrtElementString(mXMLHead ,'ABRADocument.Customer.AcceptOrderEmail') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.AcceptOrderEmail" nebyl nalezen',nil) ;


                      if ErrtElementString(mXMLHead ,'ABRADocument.Customer.FirmOffice') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.FirmOffice" nebyl nalezen',nil) ;


                      if ErrtElementString(mXMLHead ,'ABRADocument.Customer.DeliveryAddress') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.DeliveryAddress" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Customer.DeliveryAddress.Name') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.DeliveryAddress.Name" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Customer.DeliveryAddress.Location') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.DeliveryAddress.Location" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Customer.DeliveryAddress.Street') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.DeliveryAddress.Street" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Customer.DeliveryAddress.City') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.DeliveryAddress.City" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Customer.DeliveryAddress.PostCode') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.DeliveryAddress.PostCode" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Customer.DeliveryAddress.Country') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.DeliveryAddress.Country" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Customer.DeliveryAddress.Tel1') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.DeliveryAddress.Tel1" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Customer.DeliveryAddress.Tel2') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Customer.DeliveryAddress.Tel2" nebyl nalezen',nil) ;
                     // if ErrtElementString(mXMLHead ,'ABRADocument.Personid') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Personid" nebyl nalezen',nil) ;

                      if ErrtElementString(mXMLHead ,'ABRADocument.Description') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Description" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.VATDocument') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.VATDocument" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.VATRounding') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.VATRounding" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.TotalRounding') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.TotalRounding" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.RoundingAmount') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.RoundingAmount" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Author') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Author" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.ExternalNumber') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.ExternalNumber" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.TradeType') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.TradeType" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.CurrencyCode') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.CurrencyCode" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.CountryCode') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.CountryCode" nebyl nalezen',nil) ;
                      //if ErrtElementString(mXMLHead ,'ABRADocument.CurrRate') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.CurrRate" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.AmountWithoutVAT') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.AmountWithoutVAT" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Amount') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Amount" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.LocalTAmountWithoutVAT') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.LocalTAmountWithoutVAT" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.LocalTAmount') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.LocalTAmount" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.PricesWithVAT') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.PricesWithVAT" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.IntrastatDeliveryTerm') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.IntrastatDeliveryTerm" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.IntrastatTransactionType') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.IntrastatTransactionType" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.IntrastatTransportationType') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.IntrastatTransportationType" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.DeliveryType') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.DeliveryType" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.PaymentType') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.PaymentType" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.KonstSymbol') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.KonstSymbol" nebyl nalezen',nil) ;
                      if ErrtElementString(mXMLHead ,'ABRADocument.Voucher') and (chyba) then NxShowSimpleMessage('Element "ABRADocuments.Voucher" nebyl nalezen',nil) ;


        if ErrtElementString(mXMLHead ,'ABRADocument') and (index=2) then mDoklad := mXMLHead.getElementAsString('ABRADocument');

        //if ErrtElementString(mXMLHead ,'ABRADocument') and (index<>2) then
        mXMLHead.getElementAsString('ABRADocument.Customer');

       mObchodniPripad:='';
       mdivision_id:='';

       mtoESL:=False;
       mID_odberatel:='';
       mID_dodavatel:='';
       mID_Docqueue:='';
       mID_BusOrder:='';
       mID_Division:='';
       mID_Country:='';
       mID_VatCountry:='';
       mID_Currency:='';
       mID_row:='';
       mexistuje:='';
       mTyp_obchodu:='';
       oprava:=false;
       mID_kost_symbol:='';
       mID_payment:='';
       mID_delivery:='';
       mCountryName:='';
       mstore_id:='';
       mBustransaction_ID:='';
       mID_odberatel:='';
       mTyp_Eshopu:='';
       mPacName := '';
       if not(ErrtElementString(mXMLHead ,'ABRADocument.Docqueue') and (index=3)) then mID_Docqueue:=getIDfromfield(os,'ID','Docqueues','Code',mXMLHead.getElementAsString('ABRADocument.Docqueue'),'Hidden','N');
       mTyp_Eshopu:=mXMLHead.getElementAsString('ABRADocument.Docqueue');

       mbo_docqueue:=OS.CreateObject('OFTMKVQH3ZD13ACL03KIU0CLP4');
       try
          mbo_docqueue.load(mID_Docqueue,nil);
                    mTyp_obchodu:=mbo_docqueue.GetFieldValueAsString('X_Typ_pripadu');
                    mID_Docqueue_iD :=mbo_docqueue.GetFieldValueAsString('X_Import_Docqueue_ID');
                    mstore_id:= mbo_docqueue.GetFieldValueAsString('X_Store_ID');
       finally
           mbo_docqueue.free;;
       end;

      if not(ErrtElementString(mXMLHead ,'ABRADocument.ExternalNumber') and (index=3)) then
      mexistuje:=getIDfromfield(os,'ID','ReceivedOrders','ExternalNumber',mXMLHead.getElementAsString('ABRADocument.ExternalNumber'),'','');

      if not(ErrtElementString(mXMLHead ,'ABRADocument.Division') and (index=3)) then begin
          mdivision_id:=getIDfromfield(os,'ID','Divisions','Code',mXMLHead.getElementAsString('ABRADocument.Division'),'Hidden','N');
          if mdivision_id='' then mdivision_id:='5O10000101';
       end;



     if not(ErrtElementString(mXMLHead ,'ABRADocument.Bank_code') and (index=3)) then begin
          mID_BankAccount:=getIDfromfield(os,'ID','BankAccounts','ID',mXMLHead.getElementAsString('ABRADocument.Bank_code'),'Hidden','N');
          if mID_BankAccount='' then mID_BankAccount:='1010000301';
       end;

      if not(ErrtElementString(mXMLHead ,'ABRADocument.CountryCode') and (index=3)) then
      mID_Country:=getIDfromfield(os,'ID','Countries','Code',mXMLHead.getElementAsString('ABRADocument.CountryCode'),'Hidden','N');
      if not ErrtElementString(mXMLHead ,'ABRADocument.CurrencyCode') and (index<>2) then
      mID_Currency:=getIDfromfield(os,'ID','Currencies','Code',mXMLHead.getElementAsString('ABRADocument.CurrencyCode'),'Hidden','N');


         if not(ErrtElementString(mXMLHead ,'ABRADocument.PaymentType') and (index=3)) then
          mID_payment:=getIDfromfield(os,'ID','PaymentTypes','Code',mXMLHead.getElementAsString('ABRADocument.PaymentType'),'Hidden','N');
          if not(ErrtElementString(mXMLHead ,'ABRADocument.DeliveryType') and (index=3)) then
          mID_delivery:=getIDfromfield(os,'ID','TransportationTypes','Code',mXMLHead.getElementAsString('ABRADocument.DeliveryType'),'Hidden','N');
         // if not(ErrtElementString(mXMLHead ,'ABRADocument.KonstSymbol') and (index=3)) then
         // mID_kost_symbol:=getIDfromfield(os,'ID','ConstantSymbols','Code',mXMLHead.getElementAsString('ABRADocument.KonstSymbol'),'Hidden','N');


      if mTyp_obchodu='TOP' then mID_odberatel:=GetFirmID_TOP(os,mXMLHead,msite,mID_Country,mTyp_Eshopu);
      if (mTyp_obchodu='MAR') then mID_odberatel:=GetFirmID_TOP(os,mXMLHead,msite,mID_Country,mTyp_Eshopu);
     // if mTyp_obchodu='B2C' then mID_odberatel:=GetFirmID_B2C(os,mXMLHead,msite);


      if mID_odberatel='' then
           if (mTyp_obchodu<>'B2B') and (mTyp_obchodu<>'MAR') and (mTyp_obchodu<>'GMBH') then mID_odberatel:=GetFirmID_B2C(os,mXMLHead,msite);

        mHead := TNxHeaderBusinessObject(OS.CreateObject('01CPMINJW3DL342X01C0CX3FCC'));
        try
                if ((nxisemptyoid(mexistuje)) or ( mUser_ID='SUPER00000')) then begin
                      // if ((mUser_ID='SUPER00000') and (rucne)) then NxShowSimpleMessage('Doklad již existuje - prosím zmažte',nil);
                      mHead.New;
                      mHead.Prefill;
                      mHead.SetFieldValueAsString('DocQueue_ID', mID_Docqueue_ID);
                      //mHead.SetFieldValueAsInteger('VATRounding',(-33554175)) ;
                      //mHead.SetFieldValueAsInteger('TotalRounding',(-33554175)) ;
                      mHead.SetFieldValueAsString('X_source', mTyp_obchodu);
                      mhead.SetFieldValueAsString('Firm_ID',mID_odberatel);
                   //   if rucne and chyba then NxShowSimpleMessage('Novy',nil);
                     if not(ErrtElementString(mXMLHead ,'ABRADocument.VATDocument') and (index=3)) then begin
                                   if mXMLHead.getElementAsstring('ABRADocument.VATDocument') ='A' then mHead.SetFieldValueAsBoolean('VATDocument',true) else mHead.SetFieldValueAsBoolean('VATDocument',false) ;
                     end;
                     if not(ErrtElementString(mXMLHead ,'ABRADocument.PricesWithVAT') and (index=3)) then begin
                                  if mXMLHead.getElementAsstring('ABRADocument.PricesWithVAT') ='A' then begin
                                        mHead.SetFieldValueAsBoolean('PricesWithVAT',True);
                                   end else begin
                                       mHead.SetFieldValueAsBoolean('PricesWithVAT',False) ;
                                   end;
                      end;
                       mHead.SetFieldValueAsBoolean('PricesWithVAT',mHead.getFieldValueAsBoolean('DocQueue_ID.X_PricesWithVAT'));



                             // if not(ErrtElementString(mXMLHead ,'ABRADocument.TradeType') and (index=3)) then begin
                                  //mHead.SetFieldValueAsInteger('Tradetype',mXMLHead.getElementAsinteger('ABRADocument.TradeType'));
                                           //  if mHead.getFieldValueAsInteger('Tradetype')>1 then mID_VATcountry:='00000SK000' else mID_VATcountry:=getIDfromfield(os,'ID','Countries','Code',mXMLHead.getElementAsString('ABRADocument.CountryCode'),'Hidden','N');
                                           //  if mHead.getFieldValueAsInteger('Tradetype')= 5 then mID_VATcountry:=getIDfromfield(os,'ID','Countries','Code',mXMLHead.getElementAsString('ABRADocument.CountryCode'),'Hidden','N');
//                                             if ((mHead.getFieldValueAsInteger('Tradetype')>1) and (mID_VATCountry<>'')) then mHead.SetFieldValueAsString('VATCountry_ID',mID_VATCountry) ;
                                           //  if mHead.getFieldValueAsInteger('Tradetype')>1 then mID_country:=getIDfromfield(os,'ID','Countries','Code',mXMLHead.getElementAsString('ABRADocument.CountryCode'),'Hidden','N');
                                           //  if mHead.getFieldValueAsInteger('Tradetype')>1 then begin
                                           //       mhead.SetFieldValueAsString('TransportationType_ID',mID_delivery);

                                           //  end;
                                           //  if mHead.getFieldValueAsInteger('Tradetype')= 4 then mID_country:=getIDfromfield(os,'ID','Countries','Code',mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Country'),'Hidden','N');
                              //    mhead.SetFieldValueAsString('Firm_ID',mID_odberatel);


                            //  end;




                            mAdress_id:='';
                          if not(ErrtElementString(mXMLHead ,'ABRADocument.Customer.DeliveryAddress.Name') and (index=3)) then begin


                                     if mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Name')<>'' then begin
                                            mxax:=TStringList.Create;

                                            try

                                               if isTagExist(mXMLHead ,'ABRADocument.Customer.DeliveryAddress.PickupPointID') then begin
                                                 os.SQLSelect(format('select id from Addresses where Recipient=%s and City=%s and Street=%s and Location=%s and X_PickupPoint=%s',[
                                                 quotedstr(copy(TranslateUnicode(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Name')),1,30)),
                                                 quotedstr(copy(TranslateUnicode(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.City')),1,60)),
                                                 quotedstr(copy(TranslateUnicode(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Street')),1,60)),
                                                 quotedstr(copy(TranslateUnicode(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Location')),1,60)),
                                                 quotedstr(copy(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.PickupPointID'),1,10))
                                                 ]),mxax);
                                               end else begin
                                                 os.SQLSelect(format('select id from Addresses where Recipient=%s and City=%s and Street=%s and Location=%s',[
                                                 quotedstr(copy(TranslateUnicode(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Name')),1,30)),
                                                 quotedstr(copy(TranslateUnicode(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.City')),1,60)),
                                                 quotedstr(copy(TranslateUnicode(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Street')),1,60)),
                                                 quotedstr(copy(TranslateUnicode(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Location')),1,60))
                                                 ]),mxax);
                                               end ;
                                               if mxax.count>0 then begin
                                                      mAdress_id:=mxax.Strings[0];
                                               end else begin
                                                   mBO_adress:=os.CreateObject('4C3EXM5PQBCL35CH000ILPWJF4');
                                                   try
                                                          mBO_adress.new;
                                                          mBO_adress.Prefill;
                                                          mBO_adress.SetFieldValueAsString('X_Name',copy(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Name'),1,30));
                                                          mBO_adress.SetFieldValueAsString('Recipient',copy(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Name'),1,30));
                                                          mBO_adress.SetFieldValueAsString('X_Location',copy(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Location'),1,60));
                                                          mBO_adress.SetFieldValueAsString('Location',copy(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Location'),1,60));
                                                       //   if nxIsBlank(mBO_adress.GetFieldValueAsString('Location')) then
                                                       //      mBO_adress.SetFieldValueAsString('Location',copy(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Name'),1,30));
                                                          mBO_adress.SetFieldValueAsString('X_City',copy(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.City'),1,60));
                                                          mBO_adress.SetFieldValueAsString('City',copy(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.City'),1,60));

                                                          if (mXMLHead.getElementAsString('ABRADocument.Customer.ResidenceAddress.Street')= mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Street')) then begin
                                                                     mBO_adress.SetFieldValueAsString('X_Street',mHead.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Street')) ;
                                                                     mBO_adress.SetFieldValueAsString('Street',mHead.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Street'));
                                                          end else begin

                                                              if ((mXMLHead.getElementAsString('ABRADocument.Customer.ResidenceAddress.CountryCode')<>'CZ') and
                                                                  (mXMLHead.getElementAsString('ABRADocument.Customer.ResidenceAddress.CountryCode')<>'') and
                                                                  (mXMLHead.getElementAsString('ABRADocument.Customer.ResidenceAddress.CountryCode')<>'SK')) and
                                                                  (((isTagExist(mXMLHead ,'ABRADocument.Customer.DeliveryAddress.PickupPointID'))) and (mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.PickupPointID')<>''))
                                                                  then begin
                                                                  mBO_adress.SetFieldValueAsString('X_Street',mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Street')) ;
                                                                  mBO_adress.SetFieldValueAsString('Street',mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Street'));
                                                              end else begin
                                                                    mStringCisloPopisne:='';
                                                                    mStringCisloPopisne:=copy(trim(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Street')),NxAtR(' ',trim(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Street'))),100);
                                                                    mStringCisloPopisne:=NxSearchReplace(mStringCisloPopisne,'/','',[srCase,srAll]);
                                                                    mStringCisloPopisne:=NxSearchReplace(mStringCisloPopisne,'\','',[srCase,srAll]);
                                                                    try
                                                                           if NxIBStrToFloat(mStringCisloPopisne)>0 then begin
                            //                                                  NxShowSimpleMessage(mStringCisloPopisne,nil);
                                                                           end else begin
                                                                               mStringCisloPopisne:=trim(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Street'));
                                                                                 if (mUser_ID<>'SUPER00000') then begin
                                                                                       if rucne then begin
                                                                                             if InputQuery('Možný problém v importu' + mXMLHead.getElementAsString('ABRADocument.ExternalNumber') +chr(10), 'Adresa ' + trim(mXMLHead.getElementAsString('ABRADocument.Customer.Name')) + ' / '+ trim(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Tel1'))  +' je:', mStringCisloPopisne) then begin
                                                                                                mBO_adress.SetFieldValueAsString('X_Street',mStringCisloPopisne);
                                                                                                mBO_adress.SetFieldValueAsString('Street',mStringCisloPopisne);
                                                                                             end;
                                                                                       end;
                                                                                 end else begin
                                                                                       mBO_adress.SetFieldValueAsString('X_Street',mStringCisloPopisne);
                                                                                       mBO_adress.SetFieldValueAsString('Street',mStringCisloPopisne);
                                                                                 end;
                                                                           end;
                                                                     finally

                                                                     end;
                                                              end;
                                                           end;
                                                          mBO_adress.SetFieldValueAsString('PostCode',mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.PostCode'));
                                                          mBO_adress.SetFieldValueAsString('Country',NxSearchReplace(copy(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Country'),1,40),'"','',[srCase,srAll]));
                                                          mBO_adress.SetFieldValueAsString('PhoneNumber1',copy(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Tel1'),1,30));
                                                          mBO_adress.SetFieldValueAsString('PhoneNumber2',copy(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Tel2'),1,30));
                                                          if isTagExist(mXMLHead ,'ABRADocument.Customer.DeliveryAddress.PickupPointID') then
                                                            mBO_adress.SetFieldValueAsString('X_PickupPoint', copy(mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.PickupPointID'),1,10));
                                                       mBO_adress.save;
                                                       mAdress_id:=mBO_adress.oid;
                                                   finally
                                                        mBO_adress.free;
                                                   end;
                                               end;
                                               mHead.SetFieldValueAsString('X_Delivery_adress_id',mAdress_id);

                                               mHead.SetFieldValueAsinteger('DeliveryType',3);
                                               mHead.SetFieldValueAsString('DeliveryAddress_ID',mAdress_id);
                                            finally
                                               mxax.free;
                                            end;
                                     end;
                         end;


                          if not(ErrtElementString(mXMLHead ,'ABRADocument.Personid') and (index=3)) then begin
                                    if (mXMLHead.getElementAsString('ABRADocument.Personid')<>'') and (mXMLHead.getElementAsString('ABRADocument.Personid')<>'-1') then begin
                                         mr:=tstringlist.create;
                                         try
                                             os.SQLSelect('select id from persons where id=' +quotedstr(mXMLHead.getElementAsString('ABRADocument.Personid')) + ' and hidden=' + quotedstr('N'),mr);
                                             if mr.count>0 then begin
                                                mhead.SetFieldValueAsString('Person_ID',mr.Strings[0]);
                                             end  ;
                                         finally
                                            mr.free;
                                         end;
                                    end;
                          end;


                              if not(ErrtElementString(mXMLHead ,'ABRADocument.ExternalNumber') and (index=3)) then
                              mHead.SetFieldValueAsString('ExternalNumber',mXMLHead.getElementAsString('ABRADocument.ExternalNumber'));
                              if not(ErrtElementString(mXMLHead ,'ABRADocument.ExternalNumber') and (index=3)) then
                              mHead.SetFieldValueAsString('X_VarSymbol',mXMLHead.getElementAsString('ABRADocument.ExternalNumber'));

                              mhead.SetFieldValueAsString('BankAccount_ID',mID_BankAccount);


                              if mID_Country<>'' then mHead.SetFieldValueAsString('Country_id', mID_Country);

                             //                 if mHead.getFieldValueAsInteger('Tradetype')= 4 then begin
                             //                       mID_country:=getIDfromfield(os,'ID','Countries','Code',mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Country'),'Hidden','N');
  //                         //                         if mID_Country<>'' then mHead.SetFieldValueAsString('Country_id', mID_Country);
                             //                 end;



                              if not(ErrtElementString(mXMLHead ,'ABRADocument.Description') and (index=3)) then
                              mHead.SetFieldValueAsString('Description', copy(mXMLHead.getElementAsString('ABRADocument.Description') +' - ' + mHead.getFieldValueAsString('Firm_ID.NAme'),1,49));

                              if isTagExist(mXMLHead ,'ABRADocument.CustomerDesc') then
                              mHead.SetFieldValueAsString('X_Poznamka', mXMLHead.getElementAsString('ABRADocument.CustomerDesc'));

                              if mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Name')<>'' then begin
                                    mHead.SetFieldValueAsString('X_Poznamka','SK e-shop: ' + trim(mHead.getFieldValueAsString('X_Poznamka')) +  ', ' +

                                   mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Name') +  ', ' +
                                                 mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.City') +  ', ' +
                                                 mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Street') +  ', ' +
                                                mXMLHead.getElementAsString('ABRADocument.Customer.DeliveryAddress.Location')) ;
                              end;





                              if mID_Currency<>'' then
                              mHead.SetFieldValueAsString('Currency_ID', mID_Currency);

                             // if not(ErrtElementString(mXMLHead ,'ABRADocument.VATRounding') and (index=3)) then
                              //mHead.SetFieldValueAsString('VATRounding', mXMLHead.getElementAsinteger('ABRADocument.VATRounding'));

                              //if not(ErrtElementString(mXMLHead ,'ABRADocument.TotalRounding') and (index=3)) then
                              //mHead.SetFieldValueAsString('TotalRounding', mXMLHead.getElementAsinteger('ABRADocument.TotalRounding'));

                              if not(ErrtElementString(mXMLHead ,'ABRADocument.RoundingAmount') and (index=3)) then
                              if NxIBStrToFloat(mXMLHead.getElementAsstring('ABRADocument.RoundingAmount'))<> 0 then begin
                                  mHead.SetFieldValueAsfloat('RoundingAmount', NxIBStrToFloat(mXMLHead.getElementAsstring('ABRADocument.RoundingAmount')));
                                  mHead.SetFieldValueAsinteger('TotalRounding',0) ;
                              end;
                                                                //NxShowSimpleMessage(
                                 if mHead.getFieldValueAsString('Currency_ID')= '0000EUR000' then   begin
                                    //NxShowSimpleMessage( avalue.AsString + ' - zaokrouhlit',nil);
                                     //mHead.SetFieldValueAsinteger('TotalRounding',(257))
                                     end else begin
                                     if not(ErrtElementString(mXMLHead ,'ABRADocument.CurrRate') and (index=3)) then
                                            if ((nxibstrtofloat(mXMLHead.getElementAsstring('ABRADocument.CurrRate'))<>0) and (nxibstrtofloat(mXMLHead.getElementAsstring('ABRADocument.CurrRate'))<>1))  then
                                             //   mHead.SetFieldValueAsfloat('CurrRate', nxibstrtofloat(mXMLHead.getElementAsstring('ABRADocument.CurrRate')));
                                             //   mHead.SetFieldValueAsinteger('TotalRounding',(0)) ;
                                     //NxShowSimpleMessage( avalue.AsString + ' - nezaokrouhlovat',nil);
                                 end;


                              if mID_payment<>'' then mhead.SetFieldValueAsString('PaymentType_ID',mID_payment);
                              if mID_delivery<>'' then mhead.SetFieldValueAsString('TransportationType_ID',mID_delivery);


                    //              if mID_kost_symbol<>'' then mhead.SetFieldValueAsString('ConstSymbol_ID',mID_kost_symbol);

                     mHead.SetFieldValueAsBoolean('IsRowDiscount',True);



                     if mTyp_obchodu='MAR' then begin
                                  mRow := mHead.Rows.AddNewObject;
                                  mRow.Prefill;
                                  mRow.SetFieldValueAsInteger('PosIndex',-1);
                                  mRow.SetFieldValueAsInteger('RowType',0);
                                  mRow.SetFieldValueAsstring('Text','Marketing Discount');
                                  mRow.SetFieldValueAsString('Division_ID',mdivision_id); //text bude  ...
                              end;



                      //if strtoint(mXMLHead.getElementAsString('ABRADocument.TradeType'))<>1 then mtoESL:=True;
                            // **********
                        //    mSite.ShowDynFormWithNewDocument('O2XDU14IW3DL342X01C0CX3FCC', mSite.SiteContext, mhead);
                                  //  if mUser_ID='SUPER00000' then NxShowSimpleMessage('Hlavička v pořádku',nil);
                              for i := 0 to mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row') - 1 do begin
                                 //    if ((mUser_ID='SUPER00000') and (rucne)) then NxShowSimpleMessage(inttostr(i),nil);
                                    mQunit:='';
                                    mabraqunit:='';
                                        if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].PosIndex') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].PosIndex" nebyl nalezen',nil) ;
                                        if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].RowType') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].RowType" nebyl nalezen',nil) ;
                                        if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Text') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].Text" nebyl nalezen',nil) ;
                                        if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].AcceptPrices') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].AcceptPrices" nebyl nalezen',nil) ;
                                        if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Packed') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].Packed" nebyl nalezen',nil) ;
                                        if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Commodity') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].Commodity" nebyl nalezen',nil) ;
                                        if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN" nebyl nalezen',nil) ;
                                        if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.Name') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.Name" nebyl nalezen',nil) ;
                                        if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.ForeignName') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.ForeignName" nebyl nalezen',nil) ;
                                        if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].UnitRate') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].UnitRate" nebyl nalezen',nil) ;
                                        if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Note') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].Note" nebyl nalezen',nil) ;
                                        if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Quantity') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].Quantity" nebyl nalezen',nil) ;
                                        if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].QUnit') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].QUnit" nebyl nalezen',nil) ;
                                        if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].UnitPrice') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].UnitPrice" nebyl nalezen',nil) ;
                                        if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].TotalPrice') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].TotalPrice" nebyl nalezen',nil) ;

                                         if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].LocalTAmountWithoutVAT') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].LocalTAmountWithoutVAT" nebyl nalezen',nil) ;
                                         if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].LocalTAmount') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].LocalTAmount" nebyl nalezen',nil) ;

                                        if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Discount') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].Discount" nebyl nalezen',nil) ;
                                        if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].VATRate') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].VATRate" nebyl nalezen',nil) ;
                                        if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT" nebyl nalezen',nil) ;
                                        if ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].TAmount') then NxShowSimpleMessage('Element "AbraDocument.Rows.Row['+inttostr(i)+'].TAmount" nebyl nalezen',nil) ;


                                                mID_Vatrate:='';
                                   //      if mUser_ID='SUPER00000' then NxShowSimpleMessage(inttostr(i) + '- 001',nil);
                                          if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Vatrate') and (index=3)) then begin
                                                if (mHead.getFieldValueAsInteger('Tradetype')= 7) then begin
                                                              mr:= tstringlist.create;
                                                              try
                                                                  mTariff := mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Vatrate');
                                                                  if mTariff = '' then mTariff := '0' ;
                                                                  os.SQLSelect('select id from VATRates where Country_ID=' + quotedstr(mID_country) +' and Tariff=' + mTariff + ' and hidden=' + quotedstr('N'),mr);

                                                                   if mr.count>0 then begin
                                                                        mID_Vatrate:=mr.strings[0];
                                                                   end else begin
                                                                        NxShowSimpleMessage('Pro uvedenou zemi není možné požít daň ' + mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Vatrate') + '%', nil);
                                                                        exit;
                                                                   end;
                                                              finally
                                                                  mr.free;
                                                              end;
                                                 end else begin
                                                          if mID_Vatrate='' then begin
                                                              if mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Vatrate')='21' then mID_Vatrate:='02100X0000';
                                                              if mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Vatrate')='15' then mID_Vatrate:='01500X0000';
                                                              if mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Vatrate')='20' then mID_Vatrate:='02000X0000';
                                                              if mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Vatrate')='14' then mID_Vatrate:='01400X0000';
                                                              if mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Vatrate')='0' then  mID_Vatrate:='00000X0000';
                                                          end;
                                                 end;
                                          end;

                                          mRow := mHead.Rows.AddNewObject;
                                             mRow.Prefill;
                                                     if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Posindex') and (index=3)) then
                                                        mRow.SetFieldValueAsInteger('PosIndex',i);
                                                        mRow.SetFieldValueAsInteger('RowType',3);
                                                    //mstore_id:='2G10000101';
                                                        mRow.SetFieldValueAsString('Store_ID',mstore_id);

                                                            if not(ErrtElementString(mXMLHead ,'ABRADocument.Obchod') and (index=3)) then
                                                               mRow.SetFieldValueAsstring('BusProject_id',mXMLHead.getElementAsString('ABRADocument.Obchod'));
                                                            if not(ErrtElementString(mXMLHead ,'ABRADocument.Obchodnik') and (index=3)) then
                                                               mRow.SetFieldValueAsstring('BusOrder_id',mXMLHead.getElementAsString('ABRADocument.Obchodnik'));
                                                           // if IsTagExist(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].PrintLink') then
                                                           //    mHead.SetFieldValueAsString('U_PrintLink', mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].PrintLink'));


                                                            mStoreCard_ID:='';
                                                            mstorecard_text:='';
                                                                         if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN') and (index=3)) then begin
                                                                                if (mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN')<>'') then begin
                                                                                         mr:=tstringlist.create;
                                                                                          try
                                                                                              os.SQLSelect(format('select sc.id,su.code from STOREEANS SE left join StoreUnits SU on SU.id=se.Parent_id left join Storecards SC on sc.id=su.parent_id where ((se.EAN=%s ) or (sc.EAN=%s )) and (sc.hidden=%s)',
                                                                                              [quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN')),quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN')),QuotedStr('N')]),mr);

                                                                                                   if mr.count=0 then begin
                                                                                                       mstorecard_text:=mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.Ean') + ' - ' + mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.Name');

                                                                                                       mStoreCard_ID:='3NQ1000101';
                                                                                                       mQunit:='ks';
                                                                                                   end else begin
                                                                                                       mStoreCard_ID:=copy(

                                                                                                        ReplaceStr(mr.Strings[0],'"',''),1,10);
                                                                                                        //mStoreCard_ID:=Validate_API(msite.BaseObjectSpace,mStoreCard_ID);
                                                                                                       mQunit:=copy(ReplaceStr(mr.Strings[0],'"',''),12,5);

                                                                                                   end;
                                                                                           finally
                                                                                                mr.free;
                                                                                           end;
                                                                                 end else begin
                                                                                      mStoreCard_ID:='3NQ1000101';
                                                                                      mQunit:='ks';
                                                                                      mstorecard_text:=mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.Ean') + ' - ' + mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.Name');
                                                                                 end;
                                                                         end;


                                                                                      // mabraqunit :='';
                                                                                      // mr:=tstringlist.create;
                                                                                      // try
                                                                                      //      os.SQLSelect('SELECT ID FROM DefRollData A WHERE A.CLSID = ''TE4DZNKNND34R3SQOPGPEE1TU4'' and code=' + quotedstr(mQunit),mr) ;
                                                                                      //      if mr.count>0 then begin
                                                                                      //         mAbraQunit:=copy(mr.Strings[0],1,10);
                                                                                      //      end;
                                                                                      // finally

                                                                                      // end;
                                                            mRow.SetFieldValueAsString('Storecard_ID',mStoreCard_ID);
                                                            if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Quantity') and (index=3)) then
                                                               mRow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Quantity'))); //text bude  ...
                                                            mRow.SetFieldValueAsstring('QUnit',mQunit);
                                                                if mStoreCard_ID='3NQ1000101'then mRow.SetFieldValueAsString('X_note',mstorecard_text);
                                                           mRow.SetFieldValueAsString('Division_ID','5O10000101'); //text bude  ...




                                                               //************************


                                                                if not nxisemptyoid(mRow.getFieldValueAsString('Storecard_ID')) then begin
                                                                       mrsa:=TStringList.create;
                                                                       try
                                                                            os.SQLSelect('select max(X_Specifikace_id) from Subscribers where StoreCard_ID=' + quotedstr(mRow.getFieldValueAsString('Storecard_ID')) + ' and  Firm_ID=' +
                                                                            quotedstr(mRow.GetFieldValueAsString('parent_id.Firm_id')),mrsa);
                                                                            if mrsa.count=1 then  begin
                                                                               if (trim(mrsa.Strings[0])<>'') and (trim(mrsa.Strings[0])<>'""')  then begin
                                                                                   //NxShowSimpleMessage(mr.Strings[0],nil);
                                                                                   mRow.SetFieldValueAsString('X_specifikace_id',mrsa.Strings[0]);
                                                                               end;
                                                                            end else begin
                                                                              mRow.SetFieldValueAsString('X_specifikace_id','');
                                                                            end;;
                                                                       finally
                                                                          mrsa.free;
                                                                       end;

                                                                       mrsa:=TStringList.create;
                                                                       try
                                                                            os.SQLSelect('select ExternalSpecification from Subscribers where StoreCard_ID=' +
                                                                                quotedstr(mRow.getFieldValueAsString('Storecard_ID')) + ' and Firm_ID=' +quotedstr(mRow.GetFieldValueAsString('parent_id.Firm_ID')),mrsa) ;
                                                                            if mrsa.count=1 then  begin
                                                                                    if mrsa.Strings[0]='""' then mRow.SetFieldValueAsString('X_ExternalSpecification', '') else
                                                                                          mRow.SetFieldValueAsString('X_ExternalSpecification', mrsa.Strings[0]);
                                                                            end else begin
                                                                              mRow.SetFieldValueAsString('X_ExternalSpecification', '');
                                                                            end;;
                                                                       finally
                                                                          mrsa.free;
                                                                       end;


                                                                     if not(ErrtElementString(mXMLHead ,'ABRADocument.Obchod') and (index=3)) then
                                                                           mRow.SetFieldValueAsstring('BusProject_id',mXMLHead.getElementAsString('ABRADocument.Obchod'));
                                                                     if not(ErrtElementString(mXMLHead ,'ABRADocument.Obchodnik') and (index=3)) then
                                                                           mRow.SetFieldValueAsstring('BusOrder_id',mXMLHead.getElementAsString('ABRADocument.Obchodnik'));
                                                                     if IsTagExist(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].PrintLink') then
                                                                           mHead.SetFieldValueAsString('U_PrintLink', mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].PrintLink'));





                                                                       if not NxIsEmptyOID((mRow.GetFieldValueAsString('StoreCard_id.X_BusTransaction_ID'))) then begin
                                                                                         mBustransaction_ID:=(mRow.GetFieldValueAsString('StoreCard_id.X_BusTransaction_ID'));
                                                                                         mRow.SetFieldValueAsString('BusTransaction_id',mBustransaction_ID );
                                                                       end;
                                                                       if not NxIsEmptyOID(mRow.getFieldValueAsstring('Store_id.X_BusDivision_ID')) then begin
                                                                             mdivision_id:=mRow.getFieldValueAsstring('Store_id.X_BusDivision_ID');
                                                                             mRow.SetFieldValueAsstring('Division_ID',mdivision_id);
                                                                       end;
                                                                end;

                                                                if Trim(NxRemoveDiacritics(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Note')))<>'' then begin
                                                                   mRow.SetFieldValueAsstring('X_Note',NxRemoveDiacritics(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Note')));
                                                                end;

                                                               if mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].AcceptPrices')='1' then begin
                                                                         if mhead.getFieldValueAsBoolean('PricesWithVAT') then begin
                                                                                   if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].UnitPrice') and (index=3)) then
                                                                                      mRow.SetFieldValueAsFloat('Unitprice',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmount'))/(mRow.getFieldValueAsFloat('Quantity')/mRow.getFieldValueAsFloat('unitrate') ));
                                                                                 if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].TotalPrice') and (index=3)) then
                                                                                      mRow.SetFieldValueAsFloat('Totalprice',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmount')));
                                                                                 if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT') and (index=3)) then
                                                                                      mRow.SetFieldValueAsfloat('TAmountWithoutVAT',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT')));
                                                                                if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].TAmount') and (index=3)) then
                                                                                      mRow.SetFieldValueAsfloat('TAmount',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmount')));
                                                                                if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].LocalTAmountWithoutVAT') and (index=3)) then
                                                                                if NxIBStrToFloat( mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].LocalTAmountWithoutVAT'))<>0 then
                                                                                      mRow.SetFieldValueAsFloat('LocalTAmountWithoutVAT',NxIBStrToFloat( mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].LocalTAmountWithoutVAT')));
                                                                                if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].localtamount') and (index=3)) then
                                                                                if NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].localtamount'))<>0 then
                                                                                      mRow.SetFieldValueAsFloat('localTamount',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].localtamount'))); //text bude  ...
                                                                          end else begin
                                                                          if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].UnitPrice') and (index=3)) then
                                                                                      mRow.SetFieldValueAsFloat('Unitprice',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT'))/((mRow.getFieldValueAsFloat('Quantity') / mRow.getFieldValueAsFloat('unitrate'))));
                                                                                if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].TotalPrice') and (index=3)) then
                                                                                      mRow.SetFieldValueAsFloat('Totalprice',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT')));
                                                                                if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].localtamount') and (index=3)) then
                                                                                if NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].localtamount'))<>0 then
                                                                                      mRow.SetFieldValueAsFloat('localTamount',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].localtamount'))); //text bude  ...
                                                                                if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].LocalTAmountWithoutVAT') and (index=3)) then
                                                                                if NxIBStrToFloat( mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].LocalTAmountWithoutVAT'))<>0 then
                                                                                      mRow.SetFieldValueAsFloat('LocalTAmountWithoutVAT',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].LocalTAmountWithoutVAT')));
                                                                          end;
                                                                              if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].TAmount') and (index=3)) then
                                                                                 mRow.SetFieldValueAsfloat('TAmount',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmount')));
                                                                              if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT') and (index=3)) then
                                                                                 mRow.SetFieldValueAsFloat('TAmountWithoutVAT',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT')));
                                                                              if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].localtamount') and (index=3)) then
                                                                                if NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].localtamount'))<>0 then
                                                                                    mRow.SetFieldValueAsFloat('localTamount',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].localtamount'))); //text bude  ...
                                                                                 if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].LocalTAmountWithoutVAT') and (index=3)) then
                                                                                if NxIBStrToFloat( mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].LocalTAmountWithoutVAT'))<>0 then
                                                                                    mRow.SetFieldValueAsFloat('LocalTAmountWithoutVAT',NxIBStrToFloat( mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].LocalTAmountWithoutVAT')));
                                                                 end else begin
                                                                 //NxShowSimpleMessage('Ceny neakceptovany',nil);
                                                                 end;




                               if isTagExist(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].ExternalSpecification') then begin
                                  mPacName:=mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].ExternalSpecification');
                                  if mPacName<>'' then
                                     mRow.SetFieldValueAsstring('X_ExternalSpecification',mPacName);
                                end ;

                              if NxIsEmptyOID(mRow.GetFieldValueAsString('BusTransaction_id')) then begin
                                      if not NxIsEmptyOID((mRow.GetFieldValueAsString('StoreCard_id.X_BusTransaction_ID'))) then begin
                                                   mBustransaction_ID:=(mRow.GetFieldValueAsString('StoreCard_id.X_BusTransaction_ID'));
                                                   mRow.SetFieldValueAsString('BusTransaction_id',mBustransaction_ID );
                                      end;
                              end;

                              if NxIsEmptyOID(mRow.GetFieldValueAsString('BusOrder_id')) then begin
                                        mBusOrder_ID:=GetBusOrder_ID(mRow);
                                        if not nxisblank(mBusOrder_ID) then mRow.SetFieldValueAsString('BusOrder_id',mBusOrder_ID);
                              end;

                              if NxIsEmptyOID(mRow.GetFieldValueAsString('BusProject_id')) then begin
                                  mBusProject_ID:=GetProject_ID(mRow);
                                  if not nxisblank(mBusProject_ID) then mRow.SetFieldValueAsString('BusProject_id',mBusProject_ID);
                              end;

                                //***********

                              end;    // cyklus řádků
                              //if (mID_Docqueue='1710000101') or (mID_Docqueue='2U20000101') or (mID_Docqueue='1020000101') then begin
                               //   mHead.SetFieldValueAsInteger('VATRounding',(-33554175)) ;
                                  //mHead.SetFieldValueAsInteger('TotalRounding',(-33554175))  ;

                              //end;

                              //if mXMLHead.getElementAsString('AbraDocument.Rows.Row[0].AcceptPrices')='1' then begin
                             // if (mTyp_obchodu='B2B') then mHEAD.SetFieldValueAsString('FIRM_ID','1WD1000101');

                              //end;

                              if false then begin
                              //mHead.getFieldValueAsfloat('Amount') <> NxIBStrToFloat(mXMLHead.getElementAsstring('ABRADocument.Amount')) then begin
                                          mHead.SetFieldValueAsInteger('VATRounding',(-33554175)) ;
                                          mRow.SetFieldValueAsfloat('TAmountWithoutVAT',mRow.getFieldValueAsfloat('TAmountWithoutVAT') + (NxIBStrToFloat(mXMLHead.getElementAsstring('ABRADocument.Amount'))/((mRow.getFieldValueAsfloat('VATRate') /100) +1))-
                                 mHead.getFieldValueAsfloat('AmountWithoutVAT'));

                                 mHead.SetFieldValueAsfloat('Amount',NxIBStrToFloat(mXMLHead.getElementAsstring('ABRADocument.Amount')));
                                 mHead.SetFieldValueAsfloat('LocalAmount',NxIBStrToFloat(mXMLHead.getElementAsstring('ABRADocument.LocalTAmount')));

                                 mHead.SetFieldValueAsfloat('VATAmount',mHead.getFieldValueAsfloat('Amount')-mHead.getFieldValueAsfloat('AmountWithoutVAT'));


                              end;

                              if true then begin
                                  mhead.ClearValidateErrors;
                                  if Not mhead.Validate() then begin

                                        mList := TStringList.Create;
                                        try
                                           mhead.GetValidateErrors(mList);
                                           mText := mList.Text;
                                           NxToken(mText, '=');
                                           MessageDlg('Automaticky vytvořenou objednávku nelze uložit z těchto důvodů:' + #13#10 + mText,
                                           mtWarning, [mbOK], 0);
                                         finally
                                           mList.Free;
                                         end;
                                         mValidate:=False;
                                         if rucne then begin
                                              mSite.ShowDynFormWithNewDocument('O2XDU14IW3DL342X01C0CX3FCC', mSite.SiteContext, mhead);
                                         end else begin
                                            exit;
                                         end;

                                  end else begin
                                        mhead.Save;
                                        mValidate:=true;

                                 end;
                              end else begin
                                      if rucne then begin
                                           mSite.ShowDynFormWithNewDocument('O2XDU14IW3DL342X01C0CX3FCC', mSite.SiteContext, mhead);
                                      end;
                                      mhead.Save;
                                      mValidate:=true;


                              end;

                              if mValidate then begin
                                       mexistuje:='';

                                                   mexistuje:=getIDfromfield(os,'ID','ReceivedOrders','ExternalNumber',mXMLHead.getElementAsString('ABRADocument.ExternalNumber'),'','');
                                                   if (mexistuje<>'') then begin
                                                            if index=1 then begin
                                                                 mboolean:=nxcopyfile(AFileName,'\\CZVS0006\Import\Zpracovane\' + FileName);
                                                                 //NxShowSimpleMessage('Přesun  ' + AFileName + '  - '   + '\\CZVS0006\Import\Zpracovane\' + FileName ,nil);
                                                            end else begin
                                                                 mboolean:=nxcopyfile(AFileName,'\\CZVS0006\Import\Zpracovane\' + FileName);
                                                            end;
                                                            if mboolean then begin
                                                                //NxShowSimpleMessage('mazaání',nil);
                                                                DeleteFile(AFileName);
                                                                if rucne and mboolean and chyba then begin
                                                                       NxShowSimpleMessage('Soubor ' + afilename + ' byl přesunut do zpracovaných',nil);
                                                                end;
                                                            end;
                                                    end;
                                          end;

                                      if (rucne) and (index<>1) then NxShowSimpleMessage('Objednávka ' + mhead.GetFieldValueAsstring('Docqueue_ID.code') + '-' + inttostr(mhead.GetFieldValueAsinteger('Ordnumber')) + '/' +
                                                                                mhead.GetFieldValueAsstring('Period_ID.code') + ' byla vytvořena',nil);







                    end else begin
                        if rucne then NxShowSimpleMessage('Doklad již existuje',nil);
                    end;
                    Result := mhead;
            finally

                 mhead.free;
            end;
     finally
      mXMLHead.Free;
     end;


end;
end;



begin
end.