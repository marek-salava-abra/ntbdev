uses 'abra.eu.mask_import.LipoElasticjenPR.lib',
     'Synchronizace.API' ;

function ImportFile3(OS: TNxCustomObjectSpace; AFileName: string;directory: string;filename: string;msite:TDynSiteForm;rucne:boolean;chyba:boolean;index:Integer) : Boolean;
var
mID_Docqueue_iD,mID_Store_iD:string;
mObchodniPripad,mdivision_id:string;
mstore_id:string;
mBustransaction_ID:string;
mfind_string:string;
mr,mx,mrsa,mxax:tstringlist;
mStoreCard_ID:string;
mBO_adress,mbo,mBO_Sarze,mBO_PohybSarze,mdocrowbatches:TNxCustomBusinessObject;
mAdress_id:string;
mi_result:integer;
mMon,mBO_MonikerBatches:TNxCustomBusinessMonikerCollection;
mstorecard_text:string;
mbo_docqueue:TNxCustomBusinessObject;
mQunit:string;
mPacName:string;
mabraqunit:string;
mTyp_Eshopu,MID_SARZE:string;
mdocument:string;
mi:integer;
mcena:double;
mPomocCena:double;
begin
  if index=1 then begin

    if not FileExists(AFileName) then begin
      Result := False;
      //exit;
    end else begin
    mID_Division:='5O10000101';
    try
      mXMLHead := TNxScriptingXMLWrapper.Create;
        mXMLHead.loadFromFile(AFileName);


        mexistuje:='';


        mbo := TDynSiteForm(msite).CurrentObject;
        try

                        mMon := mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('ROWS'));
                             for ii := 0 to mMon.Count - 1 do begin
                                    for i := 0 to mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row') - 1 do begin
                                                       if true then begin //mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.SupplierCode')<>'' then begin
                                                          //if i=1 then NxShowSimpleMessage(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].UnitPriceWithoutVat'),nil);
                                                          if mMon.BusinessObject[ii].GetFieldValueAsString('X_ProvideRow_ID')= mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID')  then begin


                                                          // mRow.SetFieldValueAsString('X_ProvideRow_ID',);

                                                                      //NxShowSimpleMessage(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT'),nil);
                                                                     //mi:=msite.BaseObjectSpace.SQLExecute('Update storedocuments2 set unitprice=' +mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].UnitPrice')+ ' , totalprice=' +mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Tamount')+ 'where id=' + QuotedStr(mMon.BusinessObject[ii].oid)) ;


                                                                        //mMon.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].UnitPrice')))  ;
                                                                        if mMon.BusinessObject[ii].getFieldValueAsstring('Store_ID.code')='S999' then begin
                                                                            mMon.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',mMon.BusinessObject[ii].GetFieldValueAsFloat('Storecard_ID.X_cena_skladova_SK'))  ;
                                                                        end else begin
                                                                             mcena:=0;
                                                                             mcena:=NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT'));
                                                                             mMon.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',0)  ;
                                                                             mMon.BusinessObject[ii].SetFieldValueAsFloat('TotalPrice',mcena)  ;
                                                                             mPomocCena:=0;
                                                                             mPomocCena:=(mcena/mMon.BusinessObject[ii].getFieldValueAsFloat('Quantity'));
                                                                             if mcena=(mPomocCena*mMon.BusinessObject[ii].getFieldValueAsFloat('Quantity')) then
                                                                                   mMon.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',mPomocCena)  ;
                                                                           //  NxShowSimpleMessage('XML : ' + NxFloatToIBStr(mcena) + ' na řádku dokladu: '+ NxFloatToIBStr(mMon.BusinessObject[ii].getFieldValueAsFloat('TotalPrice')) ,nil);
                                                                        end;
                                                                        //mMon.BusinessObject[ii].SetFieldValueAsFloat('Tamount',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT')))  ;
                                                          end;
                                                        end;






                                    end;
                              end;


                mbo.Save;
                 NxShowSimpleMessage('Uloženo', nil);





            finally
                // mbo.free;
            end;
     finally
      mXMLHead.Free;
     end;
    Result := True;
   end;
 end;

 if index=2 then begin
        mbo := TDynSiteForm(msite).CurrentObject;

                        mMon := mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('ROWS'));
                             for ii := 0 to mMon.Count - 1 do begin
                                                                        if mMon.BusinessObject[ii].getFieldValueAsstring('Store_ID.code')='S999' then begin
                                                                            mMon.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',mMon.BusinessObject[ii].GetFieldValueAsFloat('Storecard_ID.X_cena_skladova_SK'))  ;
                                                                        end else begin
                                                                                    NxShowSimpleMessage(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT'),nil);
                                                                             mMon.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',0)  ;
                                                                                mcena:=0 ;
                                                                                mcena:=NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT'));

                                                                             mMon.BusinessObject[ii].SetFieldValueAsFloat('TotalPrice',mcena)  ;
                                                                             mPomocCena:=0;
                                                                             mPomocCena:=(mcena/mMon.BusinessObject[ii].getFieldValueAsFloat('Quantity'));
                                                                             if mcena=(mPomocCena*mMon.BusinessObject[ii].getFieldValueAsFloat('Quantity')) then
                                                                                   mMon.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',mPomocCena)  ;

                                                                        end;
                              end;


                mbo.Save;
                 NxShowSimpleMessage('Přepočet cen dokončen', nil);

 end;
end;










procedure ZpracujSouborZFronty (OS: TNxCustomObjectSpace; var ProcessContinue: Boolean; Directory: string; FileName: string;msite:TDynSiteForm);
begin
  ProcessContinue := ImportFile2(OS, Directory + '\' + FileName,Directory,filename,msite,False,false,0);
end;




function ImportFile2(OS: TNxCustomObjectSpace; AFileName: string;directory: string;filename: string;msite:TDynSiteForm;rucne:boolean;chyba:boolean;index:Integer) : Boolean;
var
mID_Docqueue_iD,mID_Store_iD:string;
mObchodniPripad,mdivision_id:string;
mstore_id:string;
mBustransaction_ID:string;
mfind_string:string;
mr,mx,mrsa,mxax:tstringlist;
mStoreCard_ID:string;
mBO_adress,mBO_Sarze,mBO_PohybSarze,mdocrowbatch:TNxCustomBusinessObject;
mAdress_id:string;
mi_result:integer;
mMon,mBO_MonikerBatches:TNxCustomBusinessMonikerCollection;
mstorecard_text:string;
mbo_docqueue:TNxCustomBusinessObject;
mQunit:string;
mPacName:string;
mabraqunit:string;
mTyp_Eshopu,MID_SARZE:string;
pocet_batches:integer;
mcena:double;
begin
    if not FileExists(AFileName) then begin
      Result := False;
      exit;
    end else begin

    try
      mXMLHead := TNxScriptingXMLWrapper.Create;
        mXMLHead.loadFromFile(AFileName);


        mexistuje:='';
 //     if mXMLHead.getElementAsString('ABRADocument.ExternalNumber')<>'' then begin
 //           if not(ErrtElementString(mXMLHead ,'ABRADocument.ExternalNumber') and (index=2)) then
 //               mexistuje:=getIDfromfield(os,'ID','ReceivedOrders','ExternalNumber',mXMLHead.getElementAsString('ABRADocument.ExternalNumber'),'','');
 //     end;
          mID_Division:='5O10000101';
          mID_Docqueue_ID:= 'H7N1000101';
          mID_odberatel:= '3010000101';
          mstore_id:='6131000101';
        mHead := TNxHeaderBusinessObject(OS.CreateObject('E03ZNUMDTCC4PDAUIEY1MBTJC0'));
        try
                if ((nxisemptyoid(mexistuje)) or ( msite.CompanyCache.GetUserID='SUPER00000')) then begin
                      //if ((msite.CompanyCache.GetUserID='SUPER00000') and (rucne)) then NxShowSimpleMessage('Doklad již existuje - prosím zmažte',nil);
                      mHead.New;
                      mHead.Prefill;
                      //if rucne and chyba then NxShowSimpleMessage('Novy',nil);



                      mHead.SetFieldValueAsString('DocQueue_ID', mID_Docqueue_ID);
                      mHead.SetFieldValueAsString('Firm_ID', mID_odberatel);
                     // if not(ErrtElementString(mXMLHead ,'ABRADocument.ExternalNumber') and (index=2)) then
                     //         mHead.SetFieldValueAsString('ExternalNumber',mXMLHead.getElementAsString('ABRADocument.ExternalNumber'));

                      if not(ErrtElementString(mXMLHead ,'ABRADocument.Description') ) then
                              mHead.SetFieldValueAsString('Description',copy(mXMLHead.getElementAsString('ABRADocument.Description'),1,50));

                      if not(ErrtElementString(mXMLHead ,'ABRADocument.U_Description') ) then
                              if ((mXMLHead.getElementAsString('ABRADocument.U_Description')<>'') and (mXMLHead.getElementAsString('ABRADocument.U_Description')<>'0')) then
                                      mHead.SetFieldValueAsString('U_Popis',mXMLHead.getElementAsString('ABRADocument.U_Description'));

                     //if msite.CompanyCache.GetUserID='SUPER00000' then NxShowSimpleMessage('Hlavička v pořádku',nil);

                      mMon := mHead.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('ROWS'));

                       for i := 0 to mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row') - 1 do begin
                        //NxShowSimpleMessage(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Posindex'),nil);
                        try
                            if strtoint(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].RowType'))  = 3 then begin

                                          mRow := mMon.AddNewObject;
                                          mRow.Prefill;
                                          mStoreCard_ID:='';
                                          mstorecard_text:='';

                                            mRow.SetFieldValueAsInteger('PosIndex',i);



                                                    mRow.SetFieldValueAsInteger('RowType',3);



                                                    mRow.SetFieldValueAsString('Store_ID',mstore_id);


                                                    mStoreCard_ID:='';
                                                        mstorecard_text:='';
                                                         if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN') ) then begin
                                                                if (mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN')<>'') then begin
                                                                         mr:=tstringlist.create;
                                                                          try
                                                                              msite.BaseObjectSpace.SQLSelect(format('select sc.id,su.code from STOREEANS SE left join StoreUnits SU on SU.id=se.Parent_id left join Storecards SC on sc.id=su.parent_id where ((se.EAN=%s ) or (sc.EAN=%s )) and (sc.hidden=%s)',
                                                                              [quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN')),quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN')),QuotedStr('N')]),mr);

                                                        //NxShowSimpleMessage('Hledání skladové karty v počtu ' + inttostr(mr.count),nil);
                                                                                   if mr.count=0 then begin


                                                                                       mStoreCard_ID:='3NQ1000101';
                                                                                       mQunit:='ks';

                                                                                       NxShowSimpleMessage('Skladová karta ' + mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.Ean') + ' - ' + mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.Name') +
                                                                                              ' nebyla dohledána. Prosím nejdřív ji synchronizujte z Lipoelastic.com. Import je přerušen.',nil);
                                                                                              exit;
                                                                                   end else begin
                                                                                       mStoreCard_ID:=copy(

                                                                                        ReplaceStr(mr.Strings[0],'"',''),1,10);

                                                                                       mStoreCard_ID:=Validate_API(msite.BaseObjectSpace,mStoreCard_ID);
                                                                                       mQunit:=copy(ReplaceStr(mr.Strings[0],'"',''),12,5);

                                                                                      // nxShowSimpleMessage(copy(mr.Strings[0],1,10),nil);

                                                                                   end;
                                                                           finally
                                                                                mr.free;
                                                                           end;
                                                                 end else begin
                                                                      mStoreCard_ID:='3NQ1000101';
                                                                      mQunit:='ks';

                                                                 end;
                                                         end;


                                                         mRow.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);

                                                          if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Quantity')) then
                                                                mRow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Quantity'))); //text bude  ...
                                                          //mRow.SetFieldValueAsstring('QUnit',mQunit);








                                                        if mstore_id='6131000101' then begin

                                                                   mcena:=0;
                                                                             mcena:=NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT'));
                                                                            mRow.SetFieldValueAsFloat('UnitPrice',(mcena/mRow.getFieldValueAsFloat('Quantity')))  ;
                                                                            mRow.SetFieldValueAsFloat('TotalPrice',mcena)  ;
                                                                            if mRow.getFieldValueAsFloat('TotalPrice') <> (mRow.getFieldValueAsFloat('UnitPrice')*(mRow.getFieldValueAsFloat('Quantity'))) then begin
                                                                                mRow.SetFieldValueAsFloat('UnitPrice',0)
                                                                            end;




                                                        end ;


                                                        if  mstore_id<>'6131000101' then begin
                                                                  // *** pokud není cena z importu používá se cena z skladové karty
                                                                  if mRow.getFieldValueAsstring('Store_ID.code')='S999'   then begin
                                                                            mRow.SetFieldValueAsFloat('UnitPrice',mRow.GetFieldValueAsFloat('Storecard_ID.X_cena_skladova_SK'))  ;
                                                                        end else begin
                                                                             mcena:=0;
                                                                             mcena:=NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT'));
                                                                             mRow.SetFieldValueAsFloat('UnitPrice',0)  ;
                                                                             mRow.SetFieldValueAsFloat('TotalPrice',mcena)  ;
                                                                             mRow.SetFieldValueAsFloat('UnitPrice',(mcena/mRow.getFieldValueAsFloat('Quantity')))  ;
                                                                             if mRow.getFieldValueAsFloat('TotalPrice') <> (mRow.getFieldValueAsFloat('UnitPrice')*(mRow.getFieldValueAsFloat('Quantity'))) then begin
                                                                                mRow.SetFieldValueAsFloat('UnitPrice',0)
                                                                            end;
                                                                             //NxShowSimpleMessage(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT'),nil);
                                                                        end;

                                                        end;





                                                mRow.SetFieldValueAsString('Division_ID',mID_Division); //text bude  ...

                                                if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Row_ID') ) then
                                                      mRow.SetFieldValueAsString('X_StoreDocuments2_ID',mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Row_ID'));

                                                if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID') ) then
                                                      mRow.SetFieldValueAsString('X_ProvideRow_ID',mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID'));









                                                            // šarže
                                                            if mRow.getFieldValueAsInteger('StoreCard_ID.Category')=2 then begin
                                                            //nxshowsimplemessage('AAA',nil);


                                                                   for ii := 0 to (mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch') - 1) do begin



                                                                       mx:=tstringlist.create;
                                                                                           try
                                                                                                msite.BaseObjectSpace.SQLSelect('SELECT ID FROM StoreBatches A WHERE name='
                                                                                                          + quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].name'))
                                                                                                          +' and Storecard_ID=' + quotedstr(mStoreCard_ID),mx);
                                                                                                if mx.count=0 then begin

                                                                                                           mBO_Sarze:=msite.BaseObjectSpace.CreateObject('C32QXZWCTVDL342W01C0CX3FCC');
                                                                                                               try
                                                                                                                     mID_Sarze:='';
                                                                                                                     mBO_Sarze.new;
                                                                                                                     mBO_Sarze.Prefill;
                                                                                                                     mBO_Sarze.SetFieldValueAsString('StoreCard_ID',mRow.GetFieldValueAsString('Storecard_ID'));



                                                                                                                     mBO_Sarze.SetFieldValueAsString('Name',mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].name'));
                                                                                                                     mBO_Sarze.SetFieldValueAsString('Specification',mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].Specification'));
                                                                                                                     if not NxIsEmptyOID(mRow.GetFieldValueAsString('Storecard_ID.X_parent_ID')) then begin
                                                                                                                         mBO_Sarze.SetFieldValueAsString('X_parent_ID',mRow.GetFieldValueAsString('Storecard_ID.X_parent_ID'));
                                                                                                                         mBO_Sarze.SetFieldValueAsString('X_Verze',mRow.GetFieldValueAsString('Storecard_ID.X_parent_ID.X_verze'));
                                                                                                                     end;
                                                                                                                     mBO_Sarze.SetFieldValueAsBoolean('SerialNumber',False);
                                                                                                                     mBO_Sarze.SetFieldValueAsDateTime('ProductionDate$DATE',Now);
                                                                                                                     mBO_Sarze.SetFieldValueAsDateTime('ExpirationDate$Date',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].ExpirationDate'))) ;   //1096



                                                                                                                    {
                                                                                                                     // **** materiálové složení  *****
                                                                                                                                                               mBO_Sarze.SetFieldValueAsString('X_MAT1',mMon.BusinessObject[i].GetFieldValueAsString('Storecard_ID.X_MAT1'));
                                                                                                                                                               mBO_Sarze.SetFieldValueAsString('X_MAT2',mMon.BusinessObject[i].GetFieldValueAsString('Storecard_ID.X_MAT2'));
                                                                                                                                                               mBO_Sarze.SetFieldValueAsString('X_MAT3',mMon.BusinessObject[i].GetFieldValueAsString('Storecard_ID.X_MAT3'));
                                                                                                                                                               mBO_Sarze.SetFieldValueAsString('X_MAT4',mMon.BusinessObject[i].GetFieldValueAsString('Storecard_ID.X_MAT4'));
                                                                                                                                                               mBO_Sarze.SetFieldValueAsString('X_MAT5',mMon.BusinessObject[i].GetFieldValueAsString('Storecard_ID.X_MAT5'));
                                                                                                                            //                                   mBO_Sarze.SetFieldValueAsString('MAT6',mMon.BusinessObject[i].GetFieldValueAsString('Storecard_ID.X_MAT6'));
                                                                                                                                                               mBO_Sarze.SetFieldValueAsInteger('X_MAT1_PROC',mMon.BusinessObject[i].GetFieldValueAsInteger('Storecard_ID.X_MAT1_PROC'));
                                                                                                                                                               mBO_Sarze.SetFieldValueAsInteger('X_MAT2_PROC',mMon.BusinessObject[i].GetFieldValueAsInteger('Storecard_ID.X_MAT2_PROC'));
                                                                                                                                                               mBO_Sarze.SetFieldValueAsInteger('X_MAT3_PROC',mMon.BusinessObject[i].GetFieldValueAsInteger('Storecard_ID.X_MAT3_PROC'));
                                                                                                                                                               mBO_Sarze.SetFieldValueAsInteger('X_MAT4_PROC',mMon.BusinessObject[i].GetFieldValueAsInteger('Storecard_ID.X_MAT4_PROC'));
                                                                                                                                                               mBO_Sarze.SetFieldValueAsInteger('X_MAT5_PROC',mMon.BusinessObject[i].GetFieldValueAsInteger('Storecard_ID.X_MAT5_PROC'));
                                                                                                                            //                                   mBO_Sarze.SetFieldValueAsInteger('X_MAT6_PROC',mMon.BusinessObject[i].GetFieldValueAsInteger('Storecard_ID.X_MAT6_PROC'));
                                                                                                                     }

                                                                                                                     mBO_Sarze.save;

                                                                                                               finally
                                                                                                                    mBO_Sarze.free;
                                                                                                               end;




                                                                                               end;
                                                                                           finally
                                                                                              mx.free;
                                                                                           end;





                                                                   END;









                                                                      mBO_MonikerBatches:=mRow.GetLoadedCollectionMonikerForFieldCode(mRow.GetFieldCode('DocRowBatches'));
                                                                      try

                                                                            for ii := 0 to (mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch') - 1) do begin

                                                                               try



                                                                                       // dohledání šarže
                                                                                           mx:=tstringlist.create;
                                                                                           try
                                                                                                msite.BaseObjectSpace.SQLSelect('SELECT ID FROM StoreBatches A WHERE name='
                                                                                                          + quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].name'))
                                                                                                          +' and Storecard_ID=' + quotedstr(mStoreCard_ID),mx);
                                                                                                if mx.count=0 then begin

                                                                                                           mBO_Sarze:=msite.BaseObjectSpace.CreateObject('C32QXZWCTVDL342W01C0CX3FCC');
                                                                                                               try
                                                                                                                     mID_Sarze:='';
                                                                                                                     mBO_Sarze.new;
                                                                                                                     mBO_Sarze.Prefill;
                                                                                                                     mBO_Sarze.SetFieldValueAsString('StoreCard_ID',mRow.GetFieldValueAsString('Storecard_ID'));



                                                                                                                     mBO_Sarze.SetFieldValueAsString('Name',mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].name'));
                                                                                                                     mBO_Sarze.SetFieldValueAsString('Specification',mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].Specification'));
                                                                                                                     if not NxIsEmptyOID(mRow.GetFieldValueAsString('Storecard_ID.X_parent_ID')) then begin
                                                                                                                         mBO_Sarze.SetFieldValueAsString('X_parent_ID',mRow.GetFieldValueAsString('Storecard_ID.X_parent_ID'));
                                                                                                                         mBO_Sarze.SetFieldValueAsString('X_Verze',mRow.GetFieldValueAsString('Storecard_ID.X_parent_ID.X_verze'));
                                                                                                                     end;
                                                                                                                     mBO_Sarze.SetFieldValueAsBoolean('SerialNumber',False);
                                                                                                                     mBO_Sarze.SetFieldValueAsDateTime('ProductionDate$DATE',Now);
                                                                                                                     mBO_Sarze.SetFieldValueAsDateTime('ExpirationDate$Date',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].ExpirationDate'))) ;   //1096



                                                                                                                    {
                                                                                                                     // **** materiálové složení  *****
                                                                                                                                                               mBO_Sarze.SetFieldValueAsString('X_MAT1',mMon.BusinessObject[i].GetFieldValueAsString('Storecard_ID.X_MAT1'));
                                                                                                                                                               mBO_Sarze.SetFieldValueAsString('X_MAT2',mMon.BusinessObject[i].GetFieldValueAsString('Storecard_ID.X_MAT2'));
                                                                                                                                                               mBO_Sarze.SetFieldValueAsString('X_MAT3',mMon.BusinessObject[i].GetFieldValueAsString('Storecard_ID.X_MAT3'));
                                                                                                                                                               mBO_Sarze.SetFieldValueAsString('X_MAT4',mMon.BusinessObject[i].GetFieldValueAsString('Storecard_ID.X_MAT4'));
                                                                                                                                                               mBO_Sarze.SetFieldValueAsString('X_MAT5',mMon.BusinessObject[i].GetFieldValueAsString('Storecard_ID.X_MAT5'));
                                                                                                                            //                                   mBO_Sarze.SetFieldValueAsString('MAT6',mMon.BusinessObject[i].GetFieldValueAsString('Storecard_ID.X_MAT6'));
                                                                                                                                                               mBO_Sarze.SetFieldValueAsInteger('X_MAT1_PROC',mMon.BusinessObject[i].GetFieldValueAsInteger('Storecard_ID.X_MAT1_PROC'));
                                                                                                                                                               mBO_Sarze.SetFieldValueAsInteger('X_MAT2_PROC',mMon.BusinessObject[i].GetFieldValueAsInteger('Storecard_ID.X_MAT2_PROC'));
                                                                                                                                                               mBO_Sarze.SetFieldValueAsInteger('X_MAT3_PROC',mMon.BusinessObject[i].GetFieldValueAsInteger('Storecard_ID.X_MAT3_PROC'));
                                                                                                                                                               mBO_Sarze.SetFieldValueAsInteger('X_MAT4_PROC',mMon.BusinessObject[i].GetFieldValueAsInteger('Storecard_ID.X_MAT4_PROC'));
                                                                                                                                                               mBO_Sarze.SetFieldValueAsInteger('X_MAT5_PROC',mMon.BusinessObject[i].GetFieldValueAsInteger('Storecard_ID.X_MAT5_PROC'));
                                                                                                                            //                                   mBO_Sarze.SetFieldValueAsInteger('X_MAT6_PROC',mMon.BusinessObject[i].GetFieldValueAsInteger('Storecard_ID.X_MAT6_PROC'));
                                                                                                                     }

                                                                                                                     mBO_Sarze.save;

                                                                               //************



                                                                                                                     mID_Sarze:=mBO_Sarze.oid;
                                                                                                               finally
                                                                                                                    mBO_Sarze.free;
                                                                                                               end;



                                                                                                         mdocrowbatch:=mBO_MonikerBatches.AddNewObject;
                                                                                                             mdocrowbatch.Prefill;
                                                                                                        //mRowDocRowBatches.SetFieldValueAsInteger('PosIndex',II);
                                                                                                        mdocrowbatch.SetFieldValueAsBoolean('NewBatch',False);
                                                                                                        mdocrowbatch.SetFieldValueAsString('StoreBatch_ID',mID_Sarze);
                                                                                                        mdocrowbatch.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(i)+'].quantity')));
                                                                                                        mID_Sarze:='';
                                                                                               end else begin
                                                                                                       mdocrowbatch:=mBO_MonikerBatches.AddNewObject;
                                                                                                      mdocrowbatch.Prefill;
                                                                                                      mdocrowbatch.setFieldValueAsboolean('NewBatch', false);
                                                                                                      mdocrowbatch.setFieldValueAsstring('StoreBatch_ID',mx.strings[0]);
                                                                                                      mdocrowbatch.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].quantity')));
                                                                                               end;
                                                                                           finally
                                                                                              mx.free;
                                                                                           end;


                                                                               finally
                                                                                   //mdocrowbatch.free;

                                                                               end;





                                                                            end;     // řádek šarže
                                                                      except
                                                                            mBO_MonikerBatches.Free;
                                                                      end;
                                                            end;   // šarže


                          end;   // není skladový řádek
                        finally
                        end;
                       end;    // cyklus řádků





                         if not(ErrtElementString(mXMLHead ,'ABRADocument.Docnumber') ) then begin
                           if not NxIsBlank(mXMLHead.getElementAsString('ABRADocument.Docnumber')) then begin
                                mhead.SetFieldValueAsString('U_EXT_cislo', copy(mXMLHead.getElementAsString('ABRADocument.Docnumber'),1,19) );
                           end;
                        end;

                        mhead.SetFieldValueAsString('Description', copy(mXMLHead.getElementAsString('ABRADocument.Description') + Afilename,1,49));
                       mhead.SetFieldValueAsString('U_popis', mXMLHead.getElementAsString('ABRADocument.Description') + Afilename);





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
                                         mSite.ShowDynFormWithNewDocument('B10I5SAOS3DL3ACU03KIU0CLP4', mSite.SiteContext, mhead);
                                         //mhead.refresh;
                                        //msite.ActiveDataSet.RefreshCurrentItemMode;
                                  end else begin
                                        mhead.Save;
                                        mhead.refresh;
                                        msite.ActiveDataSet.RefreshCurrentItemMode;

                                        if index<3 then NxShowSimpleMessage('Příjemka ' + mhead.GetFieldValueAsstring('Docqueue_ID.code') + '-' + inttostr(mhead.GetFieldValueAsinteger('Ordnumber')) + '/' +
                                                 mhead.GetFieldValueAsstring('Period_ID.code') + ' byla vytvořena',nil);
                                        result:=nxcopyfile(AFileName,Directory + '\Zpracovane\' + FileName);

                                        if result then begin
                                            DeleteFile(AFileName);
                                            if rucne and result and chyba then begin
                                                   if index<3 then NxShowSimpleMessage('Soubor ' + afilename + ' byl přesunut do zpracovaných',nil);
                                            end;
                                        end;
                                   end;





                    end else begin
                      //  if rucne then NxShowSimpleMessage('Doklad již existuje',nil);
                    end;
                end;
            finally
                 mhead.free;
            end;
     finally
      mXMLHead.Free;
     end;
    Result := True;

end;
end;



begin
end.