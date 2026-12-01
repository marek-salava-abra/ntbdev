uses '_Knihovny_ALL.head', '_Knihovny_ALL.Progress','_Knihovny_ALL.Parse','NxApiLib.lib';






Var
mTyp_obchodu:string;
  mXMLHead : TNxScriptingXMLWrapper;
  mSite : TDynSiteForm;
  mDoklad : string;
  i,ii : integer;
  mres,mres1,mr2: TStringList;
  mID: String;
  aaaaa: string;
  x:integer;
  aa:Double;
  mrResult:string;
  mfirm,mfirm_office: TNxCustomBusinessObject;
  mrow: TNxCustomBusinessObject;
  mbusorder,mbustransaction,mbusproject,mbankacount: TNxCustomBusinessObject;
  maddress: TNxCustomBusinessObject;
  mhead: TNxHeaderBusinessObject;
  mID_Store,mID_StoreCard,mIDdoklad,mID_odberatel, mID_dodavatel, mID_Docqueue, mID_BusOrder,mID_Division, mID_VatCountry,mID_Country, mID_Currency,mID_Vatrate,mID_Row: string;
  aresult:Boolean;
  mexistuje:string;
  oprava : boolean;
  mMon : TNxCustomBusinessMonikerCollection;
   mForm : TForm;
  mBtn : TButton;
  mLbl : TLabel;
  mEdtIC, mEdtDIC,mEdtName,mEdtStreet,mEdtCity,mEdtPostCode,mEdtCountry : TEdit;
  cbSrcUnits, cbDstUnits, cbStores, cbDivisions : TEdit;
  mP1, mP2, mP3 : TPanel;
  mI_modalresult:integer;
  mS_code:string;
  mList,mRowList:TStringList;
  mtext:string;
  mID_kost_symbol,mID_payment,mID_delivery:string;
  mCountryName:string;
  mtoESL:boolean;
  mcena:double;
const
    mFilter='*.xml';


    Function ErrtElementString(mXMLHead : TNxScriptingXMLWrapper;mElement:string):boolean;
var
mstring:string;
begin
result:=true;
    try
          mstring:=mXMLHead.getElementAsString(mElement);
          result:=false;
    except
          result:=true;
    end;
end;

function ImportFileDL(OS: TNxCustomObjectSpace; AFileName: string;directory: string;filename: string;msite:TDynSiteForm;rucne:boolean;chyba:boolean;index:Integer) : string;
var
mID_Docqueue_iD,mID_Store_iD:string;
mObchodniPripad,mdivision_id:string;
mstore_id:string;
mBustransaction_ID:string;
mfind_string:string;
mr,mx,mrsa,mxax:tstringlist;
mStoreCard_ID:string;
mBO_adress,mBO_Sarze,mRowDocRowBatches,mBOIssuedOrderRow:TNxCustomBusinessObject;
mAdress_id:string;
mi_result:integer;
mMon,mMonBatches:TNxCustomBusinessMonikerCollection;
mstorecard_text:string;
mbo_docqueue:TNxCustomBusinessObject;
mQunit:string;
mPacName:string;
mabraqunit:string;
mTyp_Eshopu,MID_SARZE:string;
mi:double;
mInteger:Integer;
mWorkList:Tstringlist;
mSelectedRows,mDocLists:Tstringlist;
x:integer;
mFind:Boolean;
  mImportMan: TNxDocumentImportManager;
  mOS: TNxCustomObjectSpace;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  mCollRows: TNxCustomBusinessMonikerCollection;
  xx,xxx: integer;
  mList: TStringList;
  mRow,mbatches: TNxCustomBusinessObject;
  mtext:string;
  mValidateList:tstringlist;
  mRowsOutput,mBO_MonikerBatches:TNxCustomBusinessMonikerCollection;
  msave:boolean;
  mIDoc:integer;
  mpomoc1,mpomoc2,mpomoc3,mpomoc4:string;
  price:double;
  mXStore_ID:string;
  mcena:double;
  mbo:TNxCustomBusinessObject;
  dqid:string;
  mresult:Boolean;
  mQuery:string;
  mString:string;
begin
    if not FileExists(AFileName) then begin
      NxShowSimpleMessage('Neexistuje soubor pro import',nil);
      Result := '';
      exit;
    end else begin

    try
      mXMLHead := TNxScriptingXMLWrapper.Create;
        mXMLHead.loadFromFile(AFileName);

        mSelectedRows:=TStringList.create;
        mDocLists:=TStringList.create;
         for i := 0 to mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row') - 1 do begin
             if (mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID'))<>'' then begin
                  mr:=tstringlist.create;
                  try
                  //   mi:=os.SQLExecute('update issuedorders2 set store_id=' + quotedstr('2Z00000101') + ' where id=' + quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID'))) ;
                     os.SQLSelect('select Parent_ID,ID from receivedorders2 where ID=' + quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID')),mr) ;
                     if mr.count>0 then begin

                          mFind:=false;
                          for x:=0 to mDocLists.Count-1 do begin
                              if mDocLists.Strings[x]=copy(mr.Strings[0],1,10) then mFind:=true;
                          end;
                          if not mFind then mDocLists.add(copy(mr.Strings[0],1,10));
                          mSelectedRows.add(copy(mr.Strings[0],12,10));
                     end;
                  finally
                      mr.free;
                  end;

                    {
                  for x:=0 to mDocLists.Count-1 do begin
                             mr:=TStringList.create;
                                  try
                                       os.SQLSelect('select ID from receivedorders2 where parent_ID=' + quotedstr(mDocLists.Strings[x]) + ' and RowType<>3',mr) ;
                                         if mr.count>0 then begin
                                              for i:=0 to mr.count-1 do begin
                                                    mSelectedRows.add(mr.Strings[i]);
                                              end;

                                         end;
                                  finally
                                      mr.free;
                                  end;
                          end;
                    }
                  mr:=tstringlist.create;
                  try
                  os.SQLSelect('select dq.code from receivedorders2 RO2 join receivedorders RO on ro.id=ro2.parent_ID join docqueues DQ on dq.id=ro.Docqueue_ID where ro2.ID=' + quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID')),mr) ;
                  if mr.count>0 then begin
                       dqid:=mr.Strings[0];
                  end;
                  finally
                      mr.free;
                  end;
             end;

         end;




//      nxshowsimplemessage(inttostr(mSelectedRows.count),nil);
         mID_Division:='5O10000101';

        // NxShowSimpleMessage(dqid,nil);
          if dqid='SOPE' then  mID_Docqueue_ID:= '4752000101';
          if dqid='SOPB' then  mID_Docqueue_ID:= 'J7N1000101';
          if dqid='SOPV' then  mID_Docqueue_ID:= 'L7N1000101';
          if dqid='SOPM' then  mID_Docqueue_ID:= '67Y1000101';
          mID_Docqueue_ID:= '4752000101';
          //mstore_id:='1M00000101';

             // NxShowSimpleMessage('Doklad' + inttostr(mDocLists.count),nil);
             // NxShowSimpleMessage('Rádek' + inttostr(mSelectedRows.count),nil);

                //  mOS := msite.BaseObjectSpace;
                  try
 if mSelectedRows.count=0 then begin
       nxshowsimplemessage('Není žádný záznam , který by bylo možné čerpat',nil);
       exit;
 end;
                    mInputParams := TNxParameters.Create;

                      if mID_Docqueue_ID<>'' then begin
                          mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                          mParam.AsString := mID_Docqueue_ID;
                      end;
                      if mID_odberatel<>'' then begin
                          mParam := mInputParams.GetOrCreateParam(dtString, 'Firm_ID');
                          mParam.AsString := mID_odberatel;
                      end;
                     // if mSelectedRows.count>0 then begin
                     //      mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedRows'); // jen povolene radky
                     //      mParam.AsString := mSelectedRows.Text;
                     // end;

                      mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader'); // musi se z nejake hlavicky prebirat hlavickova data
                      mParam.AsString := mDocLists.Strings[0];

//                           nxshowsimplemessage('bb',nil);
                      mImportMan := NxCreateDocumentImportManager(OS, '01CPMINJW3DL342X01C0CX3FCC', '050I5SAOS3DL3ACU03KIU0CLP4');
                      try

                        for mIDoc:=0 to mDocLists.count-1 do begin
                             mImportMan.AddInputDocument(mDocLists.Strings[mIDoc]);
                        end;

                        mImportMan.LoadParams(mInputParams);
                        mImportMan.Execute;
                       // mImportMan.CheckOutputDocument;

  //                           nxshowsimplemessage('cc',nil);


                        mHead:=TnxHeaderBusinessObject(mImportMan.OutputDocument);


                        mRowsOutput := mHead.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('Rows'));
                                for i := 0 to mRowsOutput.count - 1 do begin

                                    mBO_MonikerBatches:=mRowsOutput.BusinessObject[i].GetLoadedCollectionMonikerForFieldCode(mRowsOutput.BusinessObject[i].GetFieldCode('DocRowBatches'));
                                         for ii := 0 to mBO_MonikerBatches.count - 1 do begin
                                               mBO_MonikerBatches.BusinessObject[ii].MarkForDelete;
                                         end;
                                 end;

















                       for i := 0 to mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row') - 1 do begin
                                mFind:=false;
                              for ii := 0 to mRowsOutput.Count - 1 do begin
                                   //mRowsOutput.BusinessObject[ii].setFieldValueAsString('Store_ID','2Z00000101');
                                   mXstore_ID:=mRowsOutput.BusinessObject[ii].getFieldValueAsString('Store_ID');
                                   if mRowsOutput.BusinessObject[ii].GetFieldValueAsString('ProvideRow_ID')=mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID') then begin
                                        mFind:=true;
                                        if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Row_ID') ) then
                                                      mRowsOutput.BusinessObject[ii].SetFieldValueAsString('X_StoreDocuments2_ID',mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Row_ID'));


                                               //if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Quantity') and (index=2)) then
                                                                mRowsOutput.BusinessObject[ii].setFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Quantity'))); //text bude  ...


                                                mcena:=NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT'));
                                                                             mRowsOutput.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',0)  ;
                                                                             mRowsOutput.BusinessObject[ii].SetFieldValueAsFloat('TotalPrice',mcena)  ;
                                                                             mRowsOutput.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',(mcena/mRowsOutput.BusinessObject[ii].getFieldValueAsFloat('Quantity')))  ;










                                                 if mRowsOutput.BusinessObject[ii].getFieldValueAsInteger('Storecard_ID.category')=2 then begin
        //                                                       nxshowsimplemessage('ee',nil);
                                                            mMonBatches := mRowsOutput.BusinessObject[ii].GetLoadedCollectionMonikerForFieldCode(mRowsOutput.BusinessObject[ii].GetFieldCode('DocRowBatches'));
                                                            //mRowsOutput.BusinessObject[ii].SetFieldValueAsString('Store_ID','1M00000101');
                                                            for ii := 0 to mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch') - 1 do begin
                                                                    //if mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row.Batches.Batch')>0 then begin
                                                                    //NxShowSimpleMessage('Sarze ' + mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].name'),nil);
                                                                    if mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].name')<>'' then begin
                                                                          mr:=tstringlist.create;
                                                                           // dohledání pohybu šarže
                                                                           try
                                                                                msite.BaseObjectSpace.SQLSelect('SELECT b.ID FROM StoreBatches b where b.name=' + quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].name')) +
                                                                                                                ' and b.hidden=' + quotedstr('N')
                                                                                                                 +' and Storecard_ID=' + quotedstr(mRowsOutput.BusinessObject[ii].GetFieldValueAsString('StoreCard_ID'))
                                                                                                                ,mr) ;
                                                                                mRowDocRowBatches := mMonBatches.AddNewObject;
                                                                                if mr.count=0 then begin

                                                                                end else begin
                                                                                       mID_Sarze:=mr.Strings[0];
                                                                                             mRowDocRowBatches.Prefill;
                                                                                            //mRowDocRowBatches.SetFieldValueAsInteger('PosIndex',II);
                                                                                            mRowDocRowBatches.SetFieldValueAsBoolean('NewBatch',False);
                                                                                            mRowDocRowBatches.SetFieldValueAsString('StoreBatch_ID',mID_Sarze);
                                                                                            mRowDocRowBatches.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].quantity')));
                                                                                end;

                                                                           finally
                                                                              mr.free;
                                                                           end;
                                                                    end;
                                                            //  end;
                                                          //    end;
                                                             end;   // konec batches
                                                   end;
                                             //  end;

                                   end;     // ***** vazba na provide

                              end;  // konec prohledávacího cyklu




                       end;


                       mRowsOutput := mHead.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('Rows'));
                                  for i := 0 to mRowsOutput.Count - 1 do begin
                                    if not NxIsEmptyOID(mRowsOutput.BusinessObject[i].GetFieldValueAsString('X_Providerow_ID')) then begin

                                              mQuery:='{' + chr(10);
                                                    mQuery:=mQuery + '"X_Providerow_ID":"' + mRowsOutput.BusinessObject[i].GetFieldValueAsString('X_Providerow_ID') + '",' +chr(10);
                                                    mQuery:=mQuery + '"Storecard_ID":"' + mRowsOutput.BusinessObject[i].GetFieldValueAsString('StoreCard_ID') + '",' +chr(10);
                                                    mQuery:=mQuery + '"Firm_Name":"' + mRowsOutput.BusinessObject[i].GetFieldValueAsString('Parent_id.Firm_id.Name') + '",' +chr(10);
                                                    mQuery:=mQuery + '"X_Storedocument_ID":"' + '' + '",' +chr(10);

                                              mQuery:=mQuery + '}' + chr(10);
                                              mString:=APICallString(msite.BaseObjectSpace,'POST',mhead.GetFieldValueAsString('Firm_ID.X_API_Conect_ID.Name')  +'/script/NxApiLib/lib/APINxStorePrice',mQuery, true);
                                            //  NxShowSimpleMessage(mstring,nil);
                                              if NxIBStrToFloat(mstring)<>0 then begin
                                                 if NxIBStrToFloat(mstring)<>mRowsOutput.BusinessObject[i].GetFieldValueAsFloat('Unitprice') then begin
                                                        mRowsOutput.BusinessObject[i].SetFieldValueAsFloat('Unitprice',NxIBStrToFloat(mstring));
                                                        //NxShowSimpleMessage('Změna ceny pro ' + mMon.BusinessObject[i].GetFieldValueAsString('StoreCard_ID.DisplayName') + ' z ' + NxFloatToIBStr(mMon.BusinessObject[i].GetFieldValueAsFloat('Unitprice')) +' na ' + NxFloatToIBStr(NxIBStrToFloat(mstring)) ,nil);
                                                 end;
                                              end;
                                     end;
                                  end;








                                                       mhead.SetFieldValueAsString('Description',copy(FileName,1,49));
                                //                       mhead.SetFieldValueAsString('Description', FileName);


                                              if mRowsOutput.count>0 then begin
                                                  mhead.ClearValidateErrors;
                                                   // if true then begin
                                                  if Not mhead.Validate() then begin
                                                        mList := TStringList.Create;
                                                        try
                                                           mhead.GetValidateErrors(mList);
                                                           mText := mList.Text;
                                                           NxToken(mText, '=');
                                                           MessageDlg('Automaticky vytvořenou příjemku nelze uložit z těchto důvodů:' + #13#10 + mText,

                                                           mtWarning, [mbOK], 0);
                                                         finally
                                                           mList.Free;
                                                         end;
                                                         mSite.ShowDynFormWithNewDocument('B50I5SAOS3DL3ACU03KIU0CLP4', mSite.SiteContext, mhead);
                                                         //mhead.refresh;
                                                        //msite.ActiveDataSet.RefreshCurrentItemMode;
                                                  end else begin
                                                        mSite.ShowDynFormWithNewDocument('B50I5SAOS3DL3ACU03KIU0CLP4', mSite.SiteContext, mhead);
                                                       // mhead.Save;
                                                        result:=mhead.oid;


                                                       if index<>1 then NxShowSimpleMessage('Dodací list vytvořen',nil);

                                                       //mhead.refresh;
                                                       // msite.ActiveDataSet.RefreshCurrentItemMode;
                                                      //  if index=0 then begin
                                                      //        if rucne then NxShowSimpleMessage('Dodací líst  ' + mhead.GetFieldValueAsstring('Docqueue_ID.code') + '-' + inttostr(mhead.GetFieldValueAsinteger('Ordnumber')) + '/' +
                                                      //                 mhead.GetFieldValueAsstring('Period_ID.code') + ' byla vytvořena',nil);
                                                      //  end;
                                                             mresult:= nxcopyfile(AFileName,Directory + '\Zpracovane\' + FileName);
                                                        mresult:=false;
                                                        if mresult then begin
                                                            DeleteFile(AFileName);
                                                            if index=0 then begin
                                                                    if rucne and mresult and chyba then begin
                                                                           NxShowSimpleMessage('Soubor ' + afilename + ' byl přesunut do zpracovaných',nil);
                                                                    end;
                                                            end;
                                                        end;
                                                  end;
                                              end;

                      finally
                        mImportMan.Free;
                       // mhead.free;
                      end;
                    finally
                      mInputParams.Free;
                    end;

        finally
            mXMLHead.free;
            mDocLists.free;
            mSelectedRows.free;
        end;
     end;
  //  msite.refresh;
end;






function ImportFilePRV(OS: TNxCustomObjectSpace; AFileName: string;directory: string;filename: string;msite:TDynSiteForm;rucne:boolean;chyba:boolean;index:Integer) : string;
var
mID_Docqueue_iD,mID_Store_iD:string;
mObchodniPripad,mdivision_id:string;
mstore_id:string;
mBustransaction_ID:string;
mfind_string:string;
mr,mx,mrsa,mxax:tstringlist;
mStoreCard_ID:string;
mBO_adress,mBO_Sarze,mRowDocRowBatches,mBOIssuedOrderRow:TNxCustomBusinessObject;
mAdress_id:string;
mi_result:integer;
mMon,mMonBatches:TNxCustomBusinessMonikerCollection;
mstorecard_text:string;
mbo_docqueue:TNxCustomBusinessObject;
mQunit:string;
mPacName:string;
mabraqunit:string;
mTyp_Eshopu,MID_SARZE:string;
mi:double;
mInteger:Integer;
mWorkList:Tstringlist;
mSelectedRows,mDocLists:Tstringlist;
x,y,yy,z,zz:integer;
mFind:Boolean;
  mImportMan: TNxDocumentImportManager;
  mOS: TNxCustomObjectSpace;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  mCollRows: TNxCustomBusinessMonikerCollection;
  xx,xxx: integer;
  mList: TStringList;
  mRow,mbatches: TNxCustomBusinessObject;
  mtext:string;
  mValidateList:tstringlist;
  mRowsOutput:TNxCustomBusinessMonikerCollection;
  msave:boolean;
  mIDoc:integer;
  mpomoc1,mpomoc2,mpomoc3,mpomoc4:string;
  price:double;
  mXStore_ID:string;
begin
    if not FileExists(AFileName) then begin
      Result := '';
      exit;
    end else begin
                   //nxshowsimplemessage('00',nil);
    try
      mXMLHead := TNxScriptingXMLWrapper.Create;
        mXMLHead.loadFromFile(AFileName);

        mSelectedRows:=TStringList.create;
        mDocLists:=TStringList.create;
         for i := 0 to mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row') - 1 do begin
             if (mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID'))<>'' then begin
                  mr:=tstringlist.create;
                  try
                  //   mi:=os.SQLExecute('update issuedorders2 set store_id=' + quotedstr('2Z00000101') + ' where id=' + quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID'))) ;
                     os.SQLSelect('select Parent_ID,ID from receivedorders2 where ID=' + quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID')),mr) ;
                     if mr.count>0 then begin

                          mFind:=false;
                          for x:=0 to mDocLists.Count-1 do begin
                              if mDocLists.Strings[x]=copy(mr.Strings[0],1,10) then mFind:=true;
                          end;
                          if not mFind then mDocLists.add(copy(mr.Strings[0],1,10));
                          mSelectedRows.add(copy(mr.Strings[0],12,10));
                     end;
                  finally
                      mr.free;
                  end;
             end;

         end;

//      nxshowsimplemessage(inttostr(mSelectedRows.count),nil);
         mID_Division:='5O10000101';
          mID_Docqueue_ID:= '1010000101';
          //mstore_id:='1M00000101';
              //       nxshowsimplemessage('aa',nil);
             // NxShowSimpleMessage('Doklad' + inttostr(mDocLists.count),nil);
             // NxShowSimpleMessage('Rádek' + inttostr(mSelectedRows.count),nil);

                //  mOS := msite.BaseObjectSpace;
                  try
 if mSelectedRows.count=0 then nxshowsimplemessage('není záznam',nil);
                    mInputParams := TNxParameters.Create;

                      if mID_Docqueue_ID<>'' then begin
                          mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                          mParam.AsString := mID_Docqueue_ID;
                      end;
                      if mID_odberatel<>'' then begin
                          mParam := mInputParams.GetOrCreateParam(dtString, 'Firm_ID');
                          mParam.AsString := mID_odberatel;
                      end;
                      if mSelectedRows.count>0 then begin
                           mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedRows'); // jen povolene radky
                           mParam.AsString := mSelectedRows.Text;
                      end;

                      mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader'); // musi se z nejake hlavicky prebirat hlavickova data
                      mParam.AsString := mDocLists.Strings[0];

                  //         nxshowsimplemessage('bb',nil);
                      mImportMan := NxCreateDocumentImportManager(OS, '01CPMINJW3DL342X01C0CX3FCC', '0P0I5SAOS3DL3ACU03KIU0CLP4');
                      try

                        for mIDoc:=0 to mDocLists.count-1 do begin
                             mImportMan.AddInputDocument(mDocLists.Strings[mIDoc]);
                        end;

                        mImportMan.LoadParams(mInputParams);
                        mImportMan.Execute;
                        //           nxshowsimplemessage('cc',nil);
                       // mImportMan.CheckOutputDocument;

  //                           nxshowsimplemessage('cc',nil);
                        mHead:=TnxHeaderBusinessObject(mImportMan.OutputDocument);


                        mRowsOutput := mHead.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('Rows'));

                       for i := 0 to mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row') - 1 do begin
                                mFind:=false;
                              for ii := 0 to mRowsOutput.Count - 1 do begin
                                   //mRowsOutput.BusinessObject[ii].setFieldValueAsString('Store_ID','2Z00000101');
                                   mXstore_ID:=mRowsOutput.BusinessObject[ii].getFieldValueAsString('Store_ID');
                                   if mRowsOutput.BusinessObject[ii].GetFieldValueAsString('ProvideRow_ID')=mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID') then begin
                                        mFind:=true;
                                               //if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Quantity') and (index=2)) then
                                                                mRowsOutput.BusinessObject[ii].setFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Quantity'))); //text bude  ...
    //                                                           nxshowsimplemessage('cc2',nil);
                                                             {
                                                                if (mRowsOutput.BusinessObject[ii].GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='1700000101') or (mRowsOutput.BusinessObject[ii].GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='2H00000101') or (mRowsOutput.BusinessObject[ii].GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='1300000101') or (mRowsOutput.BusinessObject[ii].GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='A000000101') or (mRowsOutput.BusinessObject[ii].GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='1900000101') then begin
                                                                          if mRowsOutput.BusinessObject[ii].GetFieldValueAsString('Store_ID.X_Cena')='R' then begin
                                                                              price:=mRowsOutput.BusinessObject[ii].GetFieldValueAsFloat('StoreCard_ID.X_Cena_rozprac');

                                                                              if price>0 then begin
                                                                                  //mRowsOutput.BusinessObject[ii].SetFieldValueAsFloat('TotalPrice',0);
                                                                                  mRowsOutput.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',price);
                                                                               end;
                                                                          end;
                                                                          if mRowsOutput.BusinessObject[ii].GetFieldValueAsString('Store_ID.X_Cena')='S' then begin
                                                                              price:=mRowsOutput.BusinessObject[ii].GetFieldValueAsFloat('StoreCard_ID.X_Cena_skladova');
                                                                               if price>0 then begin
                                                                                  //mRowsOutput.BusinessObject[ii].SetFieldValueAsFloat('TotalPrice',0);
                                                                                  mRowsOutput.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',price);
                                                                               end;
                                                                          end;
                                                                           if mRowsOutput.BusinessObject[ii].GetFieldValueAsString('Store_ID.X_Cena')='P' then begin
                                                                              price:=mRowsOutput.BusinessObject[ii].GetFieldValueAsFloat('StoreCard_ID.X_Cena_precen');
                                                                               if price>0 then begin
                                                                                  //mRowsOutput.BusinessObject[ii].SetFieldValueAsFloat('TotalPrice',0);
                                                                                  mRowsOutput.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',price);
                                                                               end;
                                                                          end;
                                                                end;

                                                              }

      //                                                 nxshowsimplemessage('dd',nil);
                                                 // šarže
                                                // if mRow.getFieldValueAsInteger('Storecard_ID.category')=2 then begin
        //                                                       nxshowsimplemessage('ee',nil);
                                                            mMonBatches := mRowsOutput.BusinessObject[ii].GetLoadedCollectionMonikerForFieldCode(mRowsOutput.BusinessObject[ii].GetFieldCode('DocRowBatches'));
                                                            //mRowsOutput.BusinessObject[ii].SetFieldValueAsString('Store_ID','1M00000101');
                                                            for xx := 0 to mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch') - 1 do begin
                                                                    //if mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row.Batches.Batch')>0 then begin
                                                                    //NxShowSimpleMessage('Sarze ' + mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].name'),nil);
                                                                    if mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(xx)+'].name')<>'' then begin
                                                                        {  mr:=tstringlist.create;
                                                                           // dohledání pohybu šarže
                                                                           try
                                                                                msite.BaseObjectSpace.SQLSelect('SELECT b.ID FROM StoreBatches b where b.name=' + quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].name')) +
                                                                                                                ' and b.hidden=' + quotedstr('N') ,mr) ;
                                                                                mRowDocRowBatches := mMonBatches.AddNewObject;
                                                                                if mr.count=0 then begin
                                                                                              mRowDocRowBatches.Prefill;
                                                                                              //mRowDocRowBatches.SetFieldValueAsInteger('PosIndex',II);
                                                                                              mRowDocRowBatches.SetFieldValueAsBoolean('NewBatch',True);
                                                                                              //mRowDocRowBatches.SetFieldValueAsString('StoreBatch_ID ',mID_Sarze);
                                                                                              mRowDocRowBatches.SetFieldValueAsString('NewBatchComment','');
                                                                                              mRowDocRowBatches.SetFieldValueAsString('NewBatchName',mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].name'));
                                                                                              mRowDocRowBatches.SetFieldValueAsString('NewBatchSpecification',mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].Specification'));
                                                                                              mRowDocRowBatches.SetFieldValueAsDateTime('NewBatchExpirationDate$DATE',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].ExpirationDate')));
                                                                                              mRowDocRowBatches.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].quantity')));
                                                                                end else begin
                                                                                       mID_Sarze:=mr.Strings[0];
                                                                                             mRowDocRowBatches.Prefill;
                                                                                            //mRowDocRowBatches.SetFieldValueAsInteger('PosIndex',II);
                                                                                            mRowDocRowBatches.SetFieldValueAsBoolean('NewBatch',False);
                                                                                            mRowDocRowBatches.SetFieldValueAsString('StoreBatch_ID',mID_Sarze);
                                                                                            mRowDocRowBatches.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].quantity')));
                                                                                end;

                                                                           finally
                                                                              mr.free;
                                                                           end; }

                                                                           mr:=tstringlist.create;
                                                                           // dohledání pohybu šarže
                                                                           try
                                                                                msite.BaseObjectSpace.SQLSelect('SELECT b.ID FROM StoreBatches b where b.name=' + quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(xx)+'].name')) +
                                                                                                                ' and b.hidden=' + quotedstr('N')
                                                                                                                +' and Storecard_ID=' + quotedstr(mRowsOutput.BusinessObject[ii].GetFieldValueAsString('StoreCard_ID'))
                                                                                                                ,mr) ;
                                                                                mRowDocRowBatches := mMonBatches.AddNewObject;
                                                                                if mr.count=0 then begin
                                                                                            mbatches:=msite.BaseObjectSpace.CreateObject('C32QXZWCTVDL342W01C0CX3FCC');
                                                                                            try
                                                                                                 mbatches.new;
                                                                                                              mbatches.Prefill;
                                                                                                              mbatches.SetFieldValueAsString('Storecard_ID',mRowsOutput.BusinessObject[ii].GetFieldValueAsString('Storecard_ID'));
                                                                                                              mbatches.SetFieldValueAsString('Name',mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].name'));
                                                                                                              mbatches.SetFieldValueAsString('Specification',mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].Specification'));
                                                                                                              mbatches.SetFieldValueAsDateTime('ExpirationDate$DATE',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].ExpirationDate')));
                                                                                                 mbatches.save;
                                                                                                 mID_Sarze:=mbatches.oid;
                                                                                                  mRowDocRowBatches.Prefill;
                                                                                            //mRowDocRowBatches.SetFieldValueAsInteger('PosIndex',II);
                                                                                            mRowDocRowBatches.SetFieldValueAsBoolean('NewBatch',False);
                                                                                            mRowDocRowBatches.SetFieldValueAsString('StoreBatch_ID',mID_Sarze);
                                                                                            mRowDocRowBatches.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].quantity')));

                                                                                            finally
                                                                                                mbatches.free;
                                                                                            end;



                                                                                end else begin
                                                                                       mID_Sarze:=mr.Strings[0];
                                                                                             mRowDocRowBatches.Prefill;
                                                                                            //mRowDocRowBatches.SetFieldValueAsInteger('PosIndex',II);
                                                                                            mRowDocRowBatches.SetFieldValueAsBoolean('NewBatch',False);
                                                                                            mRowDocRowBatches.SetFieldValueAsString('StoreBatch_ID',mID_Sarze);
                                                                                            mRowDocRowBatches.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].quantity')));
                                                                                end;

                                                                           finally
                                                                              mr.free;
                                                                           end;
                                                                    end;
                                                            //  end;
                                                          //    end;
                                                             end;   // konec batches
                                             //  end;

                                   end;     // ***** vazba na provide

                              end;  // konec prohledávacího cyklu


                              // *** nenalezeno , zakládá řádek
                                   if not (mFind) and nxisemptyoid(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID'))  then begin
                                      //NxShowSimpleMessage('Přidání řádku',nil);
                                      mRow := mRowsOutput.AddNewObject;
                                          mRow.Prefill;
                                          mStoreCard_ID:='';
                                          mstorecard_text:='';
                                          mRow.SetFieldValueAsString('Store_ID',mXstore_ID);
                                                    mStoreCard_ID:='';
                                                        mstorecard_text:='';
                                                         if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN') and (index=2)) then begin
                                                                if (mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN')<>'') then begin
                                                                         mr:=tstringlist.create;
                                                                          try
                                                                              msite.BaseObjectSpace.SQLSelect(format('select sc.id||su.code from STOREEANS SE left join StoreUnits SU on SU.id=se.Parent_id left join Storecards SC on sc.id=su.parent_id where ((se.EAN=%s ) or (sc.EAN=%s )) and (sc.hidden=%s)',
                                                                              [quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN')),quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN')),QuotedStr('N')]),mr);

                                                                                   if mr.count=0 then begin
                                                                                       //mstorecard_text:=mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.Ean') + ' - ' + mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.Name');
                                                                                       mStoreCard_ID:='3NQ1000101';
                                                                                       mQunit:='ks';
                                                                                   end else begin
                                                                                       mStoreCard_ID:=copy(
                                                                                        ReplaceStr(mr.Strings[0],'"',''),1,10);
                                                                                       mQunit:=copy(ReplaceStr(mr.Strings[0],'"',''),11,5);
                                                                                   end;
                                                                           finally
                                                                                mr.free;
                                                                           end;
                                                                 end else begin
                                                                      mStoreCard_ID:='3NQ1000101';
                                                                      mQunit:='ks';

                                                                 end;
                                                         end;
                                                         mRow.SetFieldValueAsString('Storecard_ID',mStoreCard_ID);
                                                          if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Quantity') and (index=2)) then begin
                                                                mRow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Quantity'))); //text bude  ...
                                                                mRow.SetFieldValueAsString('Store_ID',mXSTORE_ID);
                                                                mRow.SetFieldValueAsString('Division_ID',mID_Division); //text bude  ...
                                                          end;
                                                  if not NxIsEmptyOID((mRow.GetFieldValueAsString('StoreCard_id.X_BusTransaction_ID'))) then begin
                                                                             mBustransaction_ID:=(mRow.GetFieldValueAsString('StoreCard_id.X_BusTransaction_ID'));
                                                                             mRow.SetFieldValueAsString('BusTransaction_id',mBustransaction_ID );
                                                  end;

                                               {    if (mRow.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='1700000101') or (mRow.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='2H00000101') or (mRow.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='1300000101') or (mRow.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='A000000101') or (mRow.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='1900000101') then begin
                                                                          if mRow.GetFieldValueAsString('Store_ID.X_Cena')='R' then begin
                                                                              price:=mRow.GetFieldValueAsFloat('StoreCard_ID.X_Cena_rozprac');
                                                                              if price>0 then mRow.SetFieldValueAsFloat('UnitPrice',price);
                                                                          end;
                                                                          if mRow.GetFieldValueAsString('Store_ID.X_Cena')='S' then begin
                                                                              price:=mRow.GetFieldValueAsFloat('StoreCard_ID.X_Cena_skladova');
                                                                               if price>0 then mRow.SetFieldValueAsFloat('UnitPrice',price);
                                                                          end;
                                                                           if mRow.GetFieldValueAsString('Store_ID.X_Cena')='P' then begin
                                                                              price:=mRow.GetFieldValueAsFloat('StoreCard_ID.X_Cena_precen');
                                                                               if price>0 then mRow.SetFieldValueAsFloat('UnitPrice',price);
                                                                          end;
                                                                end;
                                               }

                                               if mRow.getFieldValueAsInteger('Storecard_ID.category')=2 then begin
                                                  // šarže
                                                            mMonBatches := mrow.GetLoadedCollectionMonikerForFieldCode(mrow.GetFieldCode('DocRowBatches'));

                                                            for ii := 0 to mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch') - 1 do begin
                                                                    //if mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row.Batches.Batch')>0 then begin
                                                                    //NxShowSimpleMessage('Sarze ' + mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].name'),nil);
                                                                    if mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].name')<>'' then begin
                                                                           mr:=tstringlist.create;
                                                                           // dohledání pohybu šarže
                                                                           try
                                                                                msite.BaseObjectSpace.SQLSelect('SELECT b.ID FROM StoreBatches b where b.name=' + quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].name')) +
                                                                                                                ' and b.hidden=' + quotedstr('N') ,mr) ;
                                                                                mRowDocRowBatches := mMonBatches.AddNewObject;
                                                                                if mr.count=0 then begin
                                                                                            mbatches:=msite.BaseObjectSpace.CreateObject('C32QXZWCTVDL342W01C0CX3FCC');
                                                                                            try
                                                                                                 mbatches.new;
                                                                                                              mbatches.Prefill;
                                                                                                              mbatches.SetFieldValueAsString('Storecard_ID',mRowsOutput.BusinessObject[ii].GetFieldValueAsString('Storecard_ID'));
                                                                                                              mbatches.SetFieldValueAsString('Name',mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].name'));
                                                                                                              mbatches.SetFieldValueAsString('Specification',mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].Specification'));
                                                                                                              mbatches.SetFieldValueAsDateTime('ExpirationDate$DATE',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].ExpirationDate')));
                                                                                                 mbatches.save;
                                                                                                 mID_Sarze:=mbatches.oid;
                                                                                                 mRowDocRowBatches.Prefill;
                                                                                            //mRowDocRowBatches.SetFieldValueAsInteger('PosIndex',II);
                                                                                            mRowDocRowBatches.SetFieldValueAsBoolean('NewBatch',False);
                                                                                            mRowDocRowBatches.SetFieldValueAsString('StoreBatch_ID',mID_Sarze);
                                                                                            mRowDocRowBatches.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].quantity')));

                                                                                            finally
                                                                                                mbatches.free;
                                                                                            end;



                                                                                end else begin
                                                                                       mID_Sarze:=mr.Strings[0];
                                                                                             mRowDocRowBatches.Prefill;
                                                                                            //mRowDocRowBatches.SetFieldValueAsInteger('PosIndex',II);
                                                                                            mRowDocRowBatches.SetFieldValueAsBoolean('NewBatch',False);
                                                                                            mRowDocRowBatches.SetFieldValueAsString('StoreBatch_ID',mID_Sarze);
                                                                                            mRowDocRowBatches.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(ii)+'].quantity')));
                                                                                end;

                                                                           finally
                                                                              mr.free;
                                                                           end;
                                                                    end;
                                                             end;   // konec batches
                                               end;
                                   end;



                       end;

try
                       mhead.SetFieldValueAsString('Description',FileName);
//                       mhead.SetFieldValueAsString('Description', FileName);
finally
end;

                                              if mRowsOutput.count>0 then begin
                                                  mhead.ClearValidateErrors;
                                                   // if true then begin
                                                  if Not mhead.Validate() then begin
                                                        mList := TStringList.Create;
                                                        try
                                                           mhead.GetValidateErrors(mList);
                                                           mText := mList.Text;
                                                           NxToken(mText, '=');
                                                           MessageDlg('Automaticky vytvořenou příjemku nelze uložit z těchto důvodů:' + #13#10 + mText,

                                                           mtWarning, [mbOK], 0);
                                                         finally
                                                           mList.Free;
                                                         end;
                                                         mSite.ShowDynFormWithNewDocument('BD0I5SAOS3DL3ACU03KIU0CLP4', mSite.SiteContext, mhead);
                                                         //mhead.refresh;
                                                        //msite.ActiveDataSet.RefreshCurrentItemMode;
                                                  end else begin
                                                        mhead.Save;
                                                        result:=mhead.oid;
                                                        mhead.refresh;
                                                        msite.ActiveDataSet.RefreshCurrentItemMode;
                                                        if index=0 then begin
                                                              if rucne then NxShowSimpleMessage('Převodka výdej líst  ' + mhead.GetFieldValueAsstring('Docqueue_ID.code') + '-' + inttostr(mhead.GetFieldValueAsinteger('Ordnumber')) + '/' +
                                                                       mhead.GetFieldValueAsstring('Period_ID.code') + ' byla vytvořena',nil);
                                                        end;
                                                      //        result:=nxcopyfile(AFileName,Directory + '\Zpracovane\' + FileName);

                                                      //  if result then begin
                                                      //      DeleteFile(AFileName);
                                                      //      if index=0 then begin
                                                      //              if rucne and result and chyba then begin
                                                      //                     NxShowSimpleMessage('Soubor ' + afilename + ' byl přesunut do zpracovaných',nil);
                                                      //              end;
                                                      //      end;
                                                     //   end;
                                                  end;
                                              end;

                      finally
                        mImportMan.Free;
                        mhead.free;
                      end;
                    finally
                      mInputParams.Free;
                    end;

        finally
            mXMLHead.free;
            mDocLists.free;
        end;
   end;
    msite.refresh;
end;



    function ImportFilePR(OS: TNxCustomObjectSpace; AFileName: string;directory: string;filename: string;msite:TDynSiteForm;rucne:boolean;chyba:boolean;index:Integer) : string;
var
mID_Docqueue_iD,mID_Store_iD:string;
mObchodniPripad,mdivision_id:string;
mstore_id:string;
mBustransaction_ID:string;
mfind_string:string;
mr,mx,mrsa,mxax:tstringlist;
mStoreCard_ID:string;
mBO_adress,mBO_Sarze,mRowDocRowBatches,mBOIssuedOrderRow:TNxCustomBusinessObject;
mAdress_id:string;
mi_result:integer;
mMon,mMonBatches:TNxCustomBusinessMonikerCollection;
mstorecard_text:string;
mbo_docqueue:TNxCustomBusinessObject;
mQunit:string;
mPacName:string;
mabraqunit:string;
mTyp_Eshopu,MID_SARZE:string;
mi:double;
mInteger:Integer;
mWorkList:Tstringlist;
mSelectedRows,mDocLists:Tstringlist;
x,iii:integer;
mFind:Boolean;
  mImportMan: TNxDocumentImportManager;
  mOS: TNxCustomObjectSpace;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  mCollRows: TNxCustomBusinessMonikerCollection;
  xx,xxx: integer;
  mList: TStringList;
  mRow,mbatches: TNxCustomBusinessObject;
  mtext:string;
  mValidateList:tstringlist;
  mRowsOutput:TNxCustomBusinessMonikerCollection;
  msave:boolean;
  mIDoc:integer;
  mpomoc1,mpomoc2,mpomoc3,mpomoc4:string;
  price:double;
  mXStore_ID:string;
  mbo:TNxCustomBusinessObject;
  mrx:tstringlist;
begin
    if not FileExists(AFileName) then begin
      Result := '';
      exit;
    end else begin

    try
      mXMLHead := TNxScriptingXMLWrapper.Create;
        mXMLHead.loadFromFile(AFileName);

        mSelectedRows:=TStringList.create;
        mDocLists:=TStringList.create;
         for i := 0 to mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row') - 1 do begin
             if (mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID'))<>'' then begin
                  mr:=tstringlist.create;
                  try
                  //   mi:=os.SQLExecute('update issuedorders2 set store_id=' + quotedstr('2Z00000101') + ' where id=' + quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID'))) ;
                     os.SQLSelect('select Parent_ID,ID  @{COLLATEUNICODE} from issuedorders2 where (Quantity>DeliveredQuantity) and ID=' + quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID')),mr) ;
                     if mr.count>0 then begin

                          mFind:=false;
                          for x:=0 to mDocLists.Count-1 do begin
                              if mDocLists.Strings[x]=copy(mr.Strings[0],1,10) then mFind:=true;
                          end;
                          if not mFind then mDocLists.add(copy(mr.Strings[0],1,10));

                          mSelectedRows.add(copy(mr.Strings[0],12,10));
                     end else begin
                          mrx:=tstringlist.create;
                                  try
                                //   mi:=os.SQLExecute('update issuedorders2 set store_id=' + quotedstr('2Z00000101') + ' where id=' + quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID'))) ;
                                   os.SQLSelect('select Parent_ID,ID  @{COLLATEUNICODE} from issuedorders2 where (Quantity>DeliveredQuantity) and X_ProvideRow_ID=' + quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID')),mrx) ;
                                   if mrx.count>0 then begin

                                        mFind:=false;
                                        for x:=0 to mDocLists.Count-1 do begin
                                            if mDocLists.Strings[x]=copy(mrx.Strings[0],1,10) then mFind:=true;
                                        end;
                                        if not mFind then mDocLists.add(copy(mrx.Strings[0],1,10));

                                        mSelectedRows.add(copy(mrx.Strings[0],12,10));
                                    end;
                                    finally
                                    mrx.free;
                                   end;
                     end;
                  finally
                      mr.free;
                  end;
             end;

         end;

      //nxshowsimplemessage('Počet řádků ' + inttostr(mSelectedRows.count),nil);
         mID_Division:='5O10000101';


          if not(ErrtElementString(mXMLHead ,'ABRADocument.Description') ) then begin
             case trim(copy(mXMLHead.getElementAsString('ABRADocument.Description'),1,4)) of
                  'DPPO': mID_Docqueue_ID:= 'H7N1000101';                     // dppo
                  'DMA-': mID_Docqueue_ID:= 'H7N1000101';                      //dma
             else
                 mID_Docqueue_ID:= 'G7N1000101';
             end;
          end;

          mID_odberatel:= '3010000101';
          //mstore_id:='1M00000101';

    //          NxShowSimpleMessage('Dokladu : ' + inttostr(mDocLists.count),nil);
    //          NxShowSimpleMessage('Rádku : ' + inttostr(mSelectedRows.count),nil);

                //  mOS := msite.BaseObjectSpace;
                  try
 if mSelectedRows.count=0 then nxshowsimplemessage('není záznam',nil);

                        //   nxshowsimplemessage('bb',nil);
                      mImportMan := NxCreateDocumentImportManager(OS, 'CDMK5QAWZZDL342X01C0CX3FCC', 'E03ZNUMDTCC4PDAUIEY1MBTJC0');
                      try
                      mInputParams := TNxParameters.Create;


                      if mID_odberatel<>'' then begin
                          mParam := mInputParams.GetOrCreateParam(dtString, 'Firm_ID');
                          mParam.AsString := mID_odberatel;
                      end;
                       //nxshowsimplemessage('cc',nil);
                      if mDocLists.count>0 then begin
                        for mIDoc:=0 to mDocLists.count-1 do begin
                             if mIDoc=0 then begin
                                  mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader'); // musi se z nejake hlavicky prebirat hlavickova data
                                  mParam.AsString := mDocLists.Strings[mIDoc];
                             end;
                             mImportMan.AddInputDocument(mDocLists.Strings[mIDoc]);
                        end;
                       end;

                       if mID_Docqueue_ID<>'' then begin
                          mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                          mParam.AsString := mID_Docqueue_ID;
                      end;


                         if mSelectedRows.count>0 then mInputParams.GetOrCreateParam(dtString, 'SelectedRows').AsString := mSelectedRows.Text;

                         //nxshowsimplemessage(mSelectedRows.Text,nil);

                        mImportMan.LoadParams(mInputParams);
                        mImportMan.Execute;
                       // mImportMan.CheckOutputDocument;

                      //       nxshowsimplemessage('dd',nil);
                        mHead:=TnxHeaderBusinessObject(mImportMan.OutputDocument);
                        mRowsOutput := mHead.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('Rows'));
                        //nxshowsimplemessage(inttostr(mSelectedRows.count) + ' / ' + IntToStr(mRowsOutput.count) ,nil);




                         if mRowsOutput.Count>0 then begin
                            for ii := 0 to mRowsOutput.Count - 1 do begin
                                mMonBatches := mRowsOutput.BusinessObject[ii].GetLoadedCollectionMonikerForFieldCode(mRowsOutput.BusinessObject[ii].GetFieldCode('DocRowBatches'));
                                  if mMonBatches.Count>0 then begin
                                     for iii := 0 to mMonBatches.Count - 1 do begin
                                           mMonBatches.BusinessObject[iii].MarkForDelete;
                                     end;
                                  end;

                            end;
                         end;


                     //   nxshowsimplemessage('ee',nil);
                       for ii := 0 to mRowsOutput.Count - 1 do begin

                                mFind:=false;
                              //nxshowsimplemessage('cc2',nil);
                              for i := 0 to mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row') - 1 do begin
                                 // nxshowsimplemessage(IntToStr(i) + ' / ' +  inttostr(ii) + ' / ' +   mRowsOutput.BusinessObject[ii].GetFieldValueAsString('X_ProvideRow_ID') + ' / ' + mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID') ,nil);
                                   //mRowsOutput.BusinessObject[ii].setFieldValueAsString('Store_ID','2Z00000101');
                                   mXstore_ID:=mRowsOutput.BusinessObject[ii].getFieldValueAsString('Store_ID');
                                   if mRowsOutput.BusinessObject[ii].GetFieldValueAsString('X_ProvideRow_ID')=mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID') then begin
                                        mFind:=true;
                                    //    nxshowsimplemessage('cc222',nil);
                                               //if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Quantity') and (index=2)) then
                                                                mRowsOutput.BusinessObject[ii].setFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Quantity'))); //text bude  ...

                                                             {
                                                                if (mRowsOutput.BusinessObject[ii].GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='1700000101') or (mRowsOutput.BusinessObject[ii].GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='2H00000101') or (mRowsOutput.BusinessObject[ii].GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='1300000101') or (mRowsOutput.BusinessObject[ii].GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='A000000101') or (mRowsOutput.BusinessObject[ii].GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='1900000101') then begin
                                                                          if mRowsOutput.BusinessObject[ii].GetFieldValueAsString('Store_ID.X_Cena')='R' then begin
                                                                              price:=mRowsOutput.BusinessObject[ii].GetFieldValueAsFloat('StoreCard_ID.X_Cena_rozprac');

                                                                              if price>0 then begin
                                                                                  //mRowsOutput.BusinessObject[ii].SetFieldValueAsFloat('TotalPrice',0);
                                                                                  mRowsOutput.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',price);
                                                                               end;
                                                                          end;
                                                                          if mRowsOutput.BusinessObject[ii].GetFieldValueAsString('Store_ID.X_Cena')='S' then begin
                                                                              price:=mRowsOutput.BusinessObject[ii].GetFieldValueAsFloat('StoreCard_ID.X_Cena_skladova');
                                                                               if price>0 then begin
                                                                                  //mRowsOutput.BusinessObject[ii].SetFieldValueAsFloat('TotalPrice',0);
                                                                                  mRowsOutput.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',price);
                                                                               end;
                                                                          end;
                                                                           if mRowsOutput.BusinessObject[ii].GetFieldValueAsString('Store_ID.X_Cena')='P' then begin
                                                                              price:=mRowsOutput.BusinessObject[ii].GetFieldValueAsFloat('StoreCard_ID.X_Cena_precen');
                                                                               if price>0 then begin
                                                                                  //mRowsOutput.BusinessObject[ii].SetFieldValueAsFloat('TotalPrice',0);
                                                                                  mRowsOutput.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',price);
                                                                               end;
                                                                          end;
                                                                end;

                                                              }


                                                              if mMon.BusinessObject[ii].getFieldValueAsstring('Store_ID.code')='S999' then begin
                                                                        mMon.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',mMon.BusinessObject[ii].GetFieldValueAsFloat('Storecard_ID.X_cena_skladova_SK'))  ;
                                                              end else begin
                                                                   mcena:=0;
                                                                   mcena:=NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT'));
                                                                   mMon.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',0)  ;
                                                                   mMon.BusinessObject[ii].SetFieldValueAsFloat('TotalPrice',mcena)  ;
                                                                   mMon.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',(mcena/mMon.BusinessObject[ii].getFieldValueAsFloat('Quantity')))  ;
                                                                   //NxShowSimpleMessage(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT'),nil);
                                                              end;


      //                                                 nxshowsimplemessage('dd',nil);
                                                 // šarže
                                                // if mRow.getFieldValueAsInteger('Storecard_ID.category')=2 then begin
                                                          //     nxshowsimplemessage('ee',nil);
                                                            mMonBatches := mRowsOutput.BusinessObject[ii].GetLoadedCollectionMonikerForFieldCode(mRowsOutput.BusinessObject[ii].GetFieldCode('DocRowBatches'));
                                                            //mRowsOutput.BusinessObject[ii].SetFieldValueAsString('Store_ID','1M00000101');
                                                            for iii := 0 to mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch') - 1 do begin
                                                                    //if mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row.Batches.Batch')>0 then begin
                                                                    //NxShowSimpleMessage('Sarze ' + mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(iii)+'].name'),nil);
                                                                    if mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(iii)+'].name')<>'' then begin
                                                                            mr:=tstringlist.create;
                                                                           // dohledání pohybu šarže
                                                                           try
                                                                                msite.BaseObjectSpace.SQLSelect('SELECT b.ID FROM StoreBatches b where b.name=' + quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(iii)+'].name')) +
                                                                                                                ' and b.hidden=' + quotedstr('N') + ' and b.Storecard_ID=' + quotedstr(mRowsOutput.BusinessObject[ii].GetFieldValueAsString('Storecard_ID')) ,mr) ;
                                                                                mRowDocRowBatches := mMonBatches.AddNewObject;
                                                                                if mr.count=0 then begin
                                                                                            mBO_Sarze:=msite.BaseObjectSpace.CreateObject('C32QXZWCTVDL342W01C0CX3FCC');
                                                                                                               try
                                                                                                                     mID_Sarze:='';
                                                                                                                     mBO_Sarze.new;
                                                                                                                     mBO_Sarze.Prefill;
                                                                                                                     mBO_Sarze.SetFieldValueAsString('StoreCard_ID',mRowsOutput.BusinessObject[ii].GetFieldValueAsString('Storecard_ID'));



                                                                                                                     mBO_Sarze.SetFieldValueAsString('Name',mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(iii)+'].name'));
                                                                                                                     mBO_Sarze.SetFieldValueAsString('Specification',mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(iii)+'].Specification'));
                                                                                                                     if not NxIsEmptyOID(mRowsOutput.BusinessObject[ii].GetFieldValueAsString('Storecard_ID.X_parent_ID')) then begin
                                                                                                                         mBO_Sarze.SetFieldValueAsString('X_parent_ID',mRowsOutput.BusinessObject[ii].GetFieldValueAsString('Storecard_ID.X_parent_ID'));
                                                                                                                         mBO_Sarze.SetFieldValueAsString('X_Verze',mRowsOutput.BusinessObject[ii].GetFieldValueAsString('Storecard_ID.X_parent_ID.X_verze'));
                                                                                                                     end;
                                                                                                                     mBO_Sarze.SetFieldValueAsBoolean('SerialNumber',False);
                                                                                                                     mBO_Sarze.SetFieldValueAsDateTime('ProductionDate$DATE',Now);
                                                                                                                     mBO_Sarze.SetFieldValueAsDateTime('ExpirationDate$Date',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(iii)+'].ExpirationDate'))) ;   //1096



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
                                                                                                                     mID_Sarze:=mBO_Sarze.oid;
                                                                                                               finally
                                                                                                                    mBO_Sarze.free;
                                                                                                               end;




                                                                                                 mRowDocRowBatches.Prefill;
                                                                                            //mRowDocRowBatches.SetFieldValueAsInteger('PosIndex',II);
                                                                                            mRowDocRowBatches.SetFieldValueAsBoolean('NewBatch',False);
                                                                                            mRowDocRowBatches.SetFieldValueAsString('StoreBatch_ID',mID_Sarze);
                                                                                            mRowDocRowBatches.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(iii)+'].quantity')));





                                                                                end else begin
                                                                                       if mr.count>0 then begin
                                                                                          mID_Sarze:=mr.Strings[0];
                                                                                             mRowDocRowBatches.Prefill;
                                                                                           // NxShowSimpleMessage('Sarze dohledána ' ,nil);
                                                                                            //mRowDocRowBatches.SetFieldValueAsInteger('PosIndex',II);
                                                                                            mRowDocRowBatches.SetFieldValueAsBoolean('NewBatch',False);
                                                                                            mRowDocRowBatches.SetFieldValueAsString('StoreBatch_ID',mID_Sarze);
                                                                                            mRowDocRowBatches.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(iii)+'].quantity')));
                                                                                          end;
                                                                                end;

                                                                           finally
                                                                              mr.free;
                                                                           end;
                                                                    end;
                                                            //  end;
                                                          //    end;
                                                             end;   // konec batches
                                             //  end;

                                   end;     // ***** vazba na provide

                              end;  // konec prohledávacího cyklu

                              // if not mfind then mRowsOutput.BusinessObject[ii].MarkForDelete;


                              // *** nenalezeno , zakládá řádek
                                   if not (mFind) and nxisemptyoid(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID'))  then begin
                                      //NxShowSimpleMessage('Přidání řádku',nil);
                                      mRow := mRowsOutput.AddNewObject;
                                          mRow.Prefill;
                                          mStoreCard_ID:='';
                                          mstorecard_text:='';
                                          mRow.SetFieldValueAsString('Store_ID',mXstore_ID);
                                                    mStoreCard_ID:='';
                                                        mstorecard_text:='';
                                                         if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN') and (index=2)) then begin
                                                                if (mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN')<>'') then begin
                                                                         mr:=tstringlist.create;
                                                                          try
                                                                              msite.BaseObjectSpace.SQLSelect(format('select sc.id||su.code from STOREEANS SE left join StoreUnits SU on SU.id=se.Parent_id left join Storecards SC on sc.id=su.parent_id where ((se.EAN=%s ) or (sc.EAN=%s )) and (sc.hidden=%s)',
                                                                              [quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN')),quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN')),QuotedStr('N')]),mr);

                                                                                   if mr.count=0 then begin
                                                                                       //mstorecard_text:=mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.Ean') + ' - ' + mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.Name');
                                                                                       mStoreCard_ID:='3NQ1000101';
                                                                                       mQunit:='ks';
                                                                                   end else begin
                                                                                       mStoreCard_ID:=copy(
                                                                                        ReplaceStr(mr.Strings[0],'"',''),1,10);
                                                                                       mQunit:=copy(ReplaceStr(mr.Strings[0],'"',''),11,5);
                                                                                   end;
                                                                           finally
                                                                                mr.free;
                                                                           end;
                                                                 end else begin
                                                                      mStoreCard_ID:='3NQ1000101';
                                                                      mQunit:='ks';

                                                                 end;
                                                         end;
                                                         mRow.SetFieldValueAsString('Storecard_ID',mStoreCard_ID);
                                                          if not(ErrtElementString(mXMLHead ,'AbraDocument.Rows.Row['+inttostr(i)+'].Quantity') and (index=2)) then begin
                                                                mRow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Quantity'))); //text bude  ...
                                                                mRow.SetFieldValueAsString('Store_ID','5131000101');
                                                                mRow.SetFieldValueAsString('Division_ID',mID_Division); //text bude  ...
                                                          end;
                                                  if not NxIsEmptyOID((mRow.GetFieldValueAsString('StoreCard_id.X_BusTransaction_ID'))) then begin
                                                                             mBustransaction_ID:=(mRow.GetFieldValueAsString('StoreCard_id.X_BusTransaction_ID'));
                                                                             mRow.SetFieldValueAsString('BusTransaction_id',mBustransaction_ID );
                                                  end;



                                               if mRow.getFieldValueAsInteger('Storecard_ID.category')=2 then begin
                                                  // šarže
                                                            mMonBatches := mrow.GetLoadedCollectionMonikerForFieldCode(mrow.GetFieldCode('DocRowBatches'));

                                                            for iii := 0 to mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch') - 1 do begin
                                                                    //if mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row.Batches.Batch')>0 then begin
                                                                    //NxShowSimpleMessage('Sarze ' + mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(iii)+'].name'),nil);
                                                                    if mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(iii)+'].name')<>'' then begin
                                                                            mr:=tstringlist.create;
                                                                           // dohledání pohybu šarže
                                                                           try
                                                                                msite.BaseObjectSpace.SQLSelect('SELECT b.ID FROM StoreBatches b where b.name=' + quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(iii)+'].name')) +
                                                                                                                ' and b.hidden=' + quotedstr('N') ,mr) ;
                                                                                mRowDocRowBatches := mMonBatches.AddNewObject;
                                                                                if mr.count=0 then begin
                                                                                            mbatches:=msite.BaseObjectSpace.CreateObject('C32QXZWCTVDL342W01C0CX3FCC');
                                                                                            try
                                                                                                 mbatches.new;
                                                                                                              mbatches.Prefill;
                                                                                                              mbatches.SetFieldValueAsString('Storecard_ID',mRowsOutput.BusinessObject[iii].GetFieldValueAsString('Storecard_ID'));
                                                                                                              mbatches.SetFieldValueAsString('Name',mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(iii)+'].name'));
                                                                                                              mbatches.SetFieldValueAsString('Specification',mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(iii)+'].Specification'));
                                                                                                              mbatches.SetFieldValueAsDateTime('ExpirationDate$DATE',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(iii)+'].ExpirationDate')));
                                                                                                 mbatches.save;
                                                                                                 mID_Sarze:=mbatches.oid;
                                                                                                 mRowDocRowBatches.Prefill;
                                                                                            //mRowDocRowBatches.SetFieldValueAsInteger('PosIndex',II);
                                                                                            mRowDocRowBatches.SetFieldValueAsBoolean('NewBatch',False);
                                                                                            mRowDocRowBatches.SetFieldValueAsString('StoreBatch_ID',mID_Sarze);
                                                                                            mRowDocRowBatches.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(iii)+'].quantity')));

                                                                                            finally
                                                                                                mbatches.free;
                                                                                            end;



                                                                                end else begin
                                                                                       mID_Sarze:=mr.Strings[0];
                                                                                             mRowDocRowBatches.Prefill;
                                                                                            //mRowDocRowBatches.SetFieldValueAsInteger('PosIndex',II);
                                                                                            mRowDocRowBatches.SetFieldValueAsBoolean('NewBatch',False);
                                                                                            mRowDocRowBatches.SetFieldValueAsString('StoreBatch_ID',mID_Sarze);
                                                                                            mRowDocRowBatches.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Batches.Batch['+inttostr(iii)+'].quantity')));
                                                                                end;

                                                                           finally
                                                                              mr.free;
                                                                           end;
                                                                    end;
                                                             end;   // konec batches
                                               end;
                                   end;



                       end;

                        if not(ErrtElementString(mXMLHead ,'ABRADocument.Docnumber') ) then begin
                           if not NxIsBlank(mXMLHead.getElementAsString('ABRADocument.Docnumber')) then begin
                                mhead.SetFieldValueAsString('U_EXT_cislo', copy(mXMLHead.getElementAsString('ABRADocument.Docnumber'),1,20) );
                           end;
                        end;





                       mhead.SetFieldValueAsString('Description',copy((mImportMan.InputDocument.GetFieldValueAsString('Description') ),1,50));
                       mhead.SetFieldValueAsString('U_popis', mImportMan.InputDocument.GetFieldValueAsString('Description')  + chr(10) + chr(13) + chr(10) + chr(13) +  filename);

                                          //    NxShowSimpleMessage('Ukládání',nil);

                                              if mRowsOutput.count>0 then begin
                                                  mhead.ClearValidateErrors;
                                                   // if true then begin
                                                  if Not mhead.Validate() then begin
                                                        mList := TStringList.Create;
                                                        try
                                                           mhead.GetValidateErrors(mList);
                                                           mText := mList.Text;
                                                           NxToken(mText, '=');
                                                           MessageDlg('Automaticky vytvořenou příjemku nelze uložit z těchto důvodů:' + #13#10 + mText,

                                                           mtWarning, [mbOK], 0);
                                                         finally
                                                           mList.Free;
                                                         end;
                                                         //NxShowSimpleMessage('Ukládání s chybou ',nil);
                                                         mSite.ShowDynFormWithNewDocument('B10I5SAOS3DL3ACU03KIU0CLP4', mSite.SiteContext, mhead);
                                                         //mhead.refresh;
                                                        //msite.ActiveDataSet.RefreshCurrentItemMode;
                                                  end else begin
                                                       // NxShowSimpleMessage('Ukládání automatické ',nil);
                                                        mhead.Save;
                                                        result:=mhead.oid + mhead.GetFieldValueAsString('Docqueue_ID');
                                                        //mhead.refresh;


                                                                // xxx?????
                                                        mbo := mhead;


                                                                                    mMon := mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('ROWS'));
                                                                                         for ii := 0 to mMon.Count - 1 do begin
                                                                                                for i := 0 to mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row') - 1 do begin
                                                                                                                   if true then begin //mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.SupplierCode')<>'' then begin
                                                                                                                      //if i=1 then NxShowSimpleMessage(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].UnitPriceWithoutVat'),nil);
                                                                                                                      if mMon.BusinessObject[ii].getFieldValueAsstring('Storecard_ID.EAN')= mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN') then begin
                                                                                                                                  //NxShowSimpleMessage(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].UnitPriceWithoutVat'),nil);
                                                                                                                                 //mi:=msite.BaseObjectSpace.SQLExecute('Update storedocuments2 set unitprice=' +mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].UnitPrice')+ ' , totalprice=' +mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Tamount')+ 'where id=' + QuotedStr(mMon.BusinessObject[ii].oid)) ;


                                                                                                                                    //mMon.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].UnitPrice')))  ;
                                                                                                                                    if mMon.BusinessObject[ii].getFieldValueAsstring('Store_ID.code')='S999' then begin
                                                                                                                                        mMon.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',mMon.BusinessObject[ii].GetFieldValueAsFloat('Storecard_ID.X_cena_skladova_SK'))  ;
                                                                                                                                    end else begin
                                                                                                                                         mcena:=0;
                                                                                                                                         mcena:=NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT'));
                                                                                                                                         mMon.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',0)  ;
                                                                                                                                         mMon.BusinessObject[ii].SetFieldValueAsFloat('TotalPrice',mcena)  ;
                                                                                                                                         mMon.BusinessObject[ii].SetFieldValueAsFloat('UnitPrice',(mcena/mMon.BusinessObject[ii].getFieldValueAsFloat('Quantity')))  ;
                                                                                                                                         //NxShowSimpleMessage(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT'),nil);
                                                                                                                                    end;
                                                                                                                                    //mMon.BusinessObject[ii].SetFieldValueAsFloat('Tamount',NxIBStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT')))  ;
                                                                                                                      end;
                                                                                                                    end;






                                                                                                end;
                                                                                          end;


                                                                            mbo.Save;











                                                        if index=0 then begin
                                                              if rucne then NxShowSimpleMessage('Prijemka ' + mhead.GetFieldValueAsstring('Docqueue_ID.code') + '-' + inttostr(mhead.GetFieldValueAsinteger('Ordnumber')) + '/' +
                                                                       mhead.GetFieldValueAsstring('Period_ID.code') + ' byla vytvořena',nil);
                                                        end;
                                                              nxcopyfile(AFileName,Directory + '\Zpracovane\' + FileName);

                                                        if True then begin
                                                            DeleteFile(AFileName);
                                                            if index=0 then begin
                                                                    if rucne  and chyba then begin
                                                                           NxShowSimpleMessage('Soubor ' + afilename + ' byl přesunut do zpracovaných',nil);
                                                                    end;
                                                            end;
                                                        end;
                                                  end;
                                              end;

                      finally
                        mImportMan.Free;
                        mhead.free;
                      end;
                    finally
                      mInputParams.Free;
                    end;

        finally
            mXMLHead.free;
            mDocLists.free;
        end;
   end;
    msite.refresh;
end;







{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
  mMAction: TMultiAction;
  mAction: TBasicAction;
  mAList: TActionList;
  i: integer;
  mAct: TBasicAction;
begin
  mMAction := Self.GetNewMultiAction;
          mMAction.ShowControl := True;
          mMAction.ShowMenuItem := True;
          mMAction.Hint := 'Import z CZ LipoElastic z OV';
          mMAction.Caption := 'Import z CZ LipoElastic z OV';
          mMAction.Items.Add('Import z CZ LipoElastic');
          mMAction.Items.Add('Hromadný import prodůktů');
          mMAction.Items.Add('Hromadný import DPPO');
          mMAction.Items.Add('Hromadný import DMA');
          mMAction.Category := 'tabList';
          mMAction.OnExecuteItem := @OnExec;


    //      mMAction := Self.GetNewMultiAction;
    //      mMAction.ShowControl := True;
    //      mMAction.ShowMenuItem := True;
    //      mMAction.Hint := 'Aktivace výrobou';
    //      mMAction.Caption := 'Aktivace výrobou';
    //      mMAction.Items.Add('Aktivace výrobou');
    //      mMAction.Category := 'tabList';
    //      mMAction.OnExecuteItem := @AdditionalCostOnExec;

end;



procedure _SetReadOnlyForDetail_Hook(Self: TDynSiteForm; AReadOnly: Boolean);
begin

end;

procedure AdditionalCostOnExec(Sender: TComponent;index:integer);
var
mBO, mRow:TNxCustomBusinessObject;
mMon,mMonAdditionalCost:TNxCustomBusinessMonikerCollection;
mprice:double;
begin
  msite:=TComponent(Sender).DynSite;
  mbo:=TDynSiteForm(msite).CurrentObject;
       mMon := mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('ROWS'));
            if mMon.count>0 then begin
                 try
                    for i:=0 to mmon.Count-1 do begin
                       // mRow:=mMon.BusinessObject[i];
                          mprice:=0;
                          mprice:=mMon.BusinessObject[i].GetFieldValueAsFloat('quantity') * mMon.BusinessObject[i].GetFieldValueAsFloat('Unitrate') *
                                  (mMon.BusinessObject[i].GetFieldValueAsFloat('storecard_ID.X_cena_skladova') -
                                  mMon.BusinessObject[i].GetFieldValueAsFloat('storecard_ID.X_cena_rozprac')
                                  )    ;
                          mMon.BusinessObject[i].SetFieldValueAsBoolean('AdditionalCosts_ID.OtherCostUsed',true);
                          mMon.BusinessObject[i].SetFieldValueAsBoolean('AdditionalCosts_ID.OtherCostIsLocal',false);
                          mMon.BusinessObject[i].SetFieldValueAsFloat('AdditionalCosts_ID.OtherCostAmount',mprice);
                          mMon.BusinessObject[i].SetFieldValueAsFloat('AdditionalCosts_ID.OtherCostTariff',mprice);






                        //  NxShowSimpleMessage('AAAA',nil);
                    end;




                 finally

                 end;
            end;
        mbo.save;
     //   NxShowSimpleMessage('ulozeno',nil);
  msite.activedataset.RefreshCurrentItem;
end;






procedure OnExec(Sender: TComponent;index:integer);
var

  zadej:string;
  mfilename:string;
  mdir,mfile:string;
  mFileList:TStringList;
  mI_Result99:integer;
  mImportMan:TNxDocumentImportManager ;
  mDocument_ID:string;
  x : TNxParameters;
  mParam: TNxParameter;
  mbo:TNxCustomBusinessObject;
  mDocQueue_ID:string;
begin
  //mSite := NxFinddySiteForm(Sender);
  mDocument_ID:='';
  msite:=TComponent(Sender).DynSite;
  if index=0 then begin
         if PromptForFileName(mFileName, mfilter, '', 'Soubor ESHOP TOP', '\\CZVS0006\Slovensko\DL', False) then begin
              mdir:=copy(mfilename,0,NxCharPosR('\',mfilename));
              mFile:=copy(mfilename,1+NxCharPosR('\',mfilename),Length(mfilename));

         end;
         mDocument_ID:=ImportFilePR(TDynSiteForm(mSite).BaseObjectSpace, mfilename, mdir,mfile,msite,true,false,index);
         mDocQueue_ID:=copy(mDocument_ID,11,10);
         mDocument_ID:=copy(mDocument_ID,1,10);

         //NxShowSimpleMessage('PR hotovo  ' + mDocument_ID,nil);

        if mDocQueue_ID<>'H7N1000101' then begin
        //   ****** volba zda dělat doklad
        mI_Result99:=0;

        mI_Result99:=mForm_Function(msite,0,0,360,480,'Vytvořit následný doklad','Byl vytvořen doklad','Příjemka'  ,
                                 'Dodací list','','','','','','','','','Nevytvářet nic');
               if (mI_Result99=1) then begin
                               // nxshowsimplemessage('DL',nil);
                                mDocument_ID:=ImportFileDL(TDynSiteForm(mSite).BaseObjectSpace,  '\\CZVS0006\Slovensko\DL\zpracovane\' + mfile, '\\CZVS0006\Slovensko\DL\zpracovane\',mfile,msite,true,false,index);

                        //    mbo:=TDynSiteForm(msite).CurrentObject;
                        //    mbo.load(mDocument_ID,nil);

                        //    mDocument_ID:= mIportmanager(mSite,mbo,'R7N1000101',0);

                end;

                            {
                            if (mI_Result99=2) then begin    // ****** převodka výdej
                                   //nxshowsimplemessage('PRV',nil);
                                   x := TNxParameters.Create;
                                        mParam := x.GetOrCreateParam(dtString, 'DocQueue_ID');
                                        mParam.AsString := 'R7N1000101';
                                        mParam := x.GetOrCreateParam(dtString, 'SelectedHeader'); // musi se z nejake hlavicky prebirat hlavickova data
                                        mParam.AsString := mDocument_ID;
                                 mImportMan := NxCreateDocumentImportManager(msite.baseobjectspace, 'E03ZNUMDTCC4PDAUIEY1MBTJC0', '0P0I5SAOS3DL3ACU03KIU0CLP4');
                                        x := TNxParameters.Create;
                                        mParam := x.GetOrCreateParam(dtString, 'DocQueue_ID');
                                        mParam.AsString := 'R7N1000101';
                                        mParam := x.GetOrCreateParam(dtString, 'SelectedHeader'); // musi se z nejake hlavicky prebirat hlavickova data
                                        mParam.AsString := mDocument_ID;
                                         mImportMan.AddInputDocument(mDocument_ID);
                                            try
                                             //nxshowsimplemessage('PRV x1',nil);
                                              mImportMan.Execute;
                                              mImportMan.outputdocument.ClearValidateErrors;
                                                   // if true then begin
                                                  if Not mImportMan.outputdocument.Validate() then begin
                                                        mList := TStringList.Create;
                                                        try
                                                           mImportMan.outputdocument.GetValidateErrors(mList);
                                                           mText := mList.Text;
                                                           NxToken(mText, '=');
                                                           MessageDlg('Automaticky vytvořenou Převodku výdej nelze uložit z těchto důvodů:' + #13#10 + mText,
                                                           mtWarning, [mbOK], 0);
                                                         finally
                                                           mList.Free;
                                                         end;
                                                         mSite.ShowDynFormWithNewDocument('BD0I5SAOS3DL3ACU03KIU0CLP4', mSite.SiteContext, mImportMan.outputdocument);
                                                         //mhead.refresh;
                                                        //msite.ActiveDataSet.RefreshCurrentItemMode;
                                                  end else begin
                                                        mSite.ShowDynFormWithNewDocument('BD0I5SAOS3DL3ACU03KIU0CLP4', mSite.SiteContext, mImportMan.outputdocument);
                                                        //mhead.Save;
                                                        //mImportMan.outputdocument.refresh;
                                                        msite.ActiveDataSet.RefreshCurrentItemMode;

                                                        NxShowSimpleMessage('Převodka výdej ' + mImportMan.outputdocument.GetFieldValueAsstring('Docqueue_ID.code') + '-' + inttostr(mImportMan.outputdocument.GetFieldValueAsinteger('Ordnumber')) + '/' +
                                                                       mImportMan.outputdocument.GetFieldValueAsstring('Period_ID.code') + ' byla vytvořena',nil);
                                                  end;

                                            finally

                                                mImportMan.free;
                                            end;
                                          x.Free;

                               //mDocument_ID:= ImportFilePRV(TDynSiteForm(mSite).BaseObjectSpace,  mdir+'zpracovane\' + mfile, mdir+'zpracovane\',mfile,msite,true,false,index);

                            end;
                            if (mI_Result99=2) then begin           //***** převodka příjem
                                         mImportMan := NxCreateDocumentImportManager(msite.baseobjectspace, '0P0I5SAOS3DL3ACU03KIU0CLP4', '1D0I5SAOS3DL3ACU03KIU0CLP4');
                                         mImportMan.AddInputDocument(mDocument_ID);
                                            x := TNxParameters.Create;
                                            try
                                            x.GetOrCreateParam(dtString, 'DocQueue_ID', pkInput).AsString := '2010000101' ;
                                              x.GetOrCreateParam(dtString, 'StoreID', pkInput).AsString := '7161000101' ;
                                              mImportMan.Execute;
                                              mImportMan.outputdocument.ClearValidateErrors;
                                                   // if true then begin
                                                  if Not mhead.Validate() then begin
                                                        mList := TStringList.Create;
                                                        try
                                                           mImportMan.outputdocument.GetValidateErrors(mList);
                                                           mText := mList.Text;
                                                           NxToken(mText, '=');
                                                           MessageDlg('Automaticky vytvořenou příjemku nelze uložit z těchto důvodů:' + #13#10 + mText,

                                                           mtWarning, [mbOK], 0);
                                                         finally
                                                           mList.Free;
                                                         end;
                                                         mSite.ShowDynFormWithNewDocument('B10I5SAOS3DL3ACU03KIU0CLP4', mSite.SiteContext, mImportMan.outputdocument);
                                                         //mhead.refresh;
                                                        //msite.ActiveDataSet.RefreshCurrentItemMode;
                                                  end else begin
                                                        mSite.ShowDynFormWithNewDocument('B10I5SAOS3DL3ACU03KIU0CLP4', mSite.SiteContext, mImportMan.outputdocument);
                                                        //mhead.Save;
                                                        //mhead.refresh;
                                                        msite.ActiveDataSet.RefreshCurrentItemMode;

                                                        NxShowSimpleMessage('Převodka příjem ' + mImportMan.outputdocument.GetFieldValueAsstring('Docqueue_ID.code') + '-' + inttostr(mImportMan.outputdocument.GetFieldValueAsinteger('Ordnumber')) + '/' +
                                                                       mImportMan.outputdocument.GetFieldValueAsstring('Period_ID.code') + ' byla vytvořena',nil);
                                                  end;
                                            finally
                                               x.Free;
                                                mImportMan.free;
                                            end;

                          end; }
               end;
       end;
    if index=1 then begin
        mFileList:=TStringList.create;
        try
                mdir:= '\\CZVS0006\Slovensko\DL\Hromadne';
                NxGetFileList(mdir,mfilelist,'*.xml',true);
                     ProgressInit(msite, 'Načtení souboru ' + '', 100);
                                for i:=0 to mFileList.count-1 do begin
                                     ProgressSetPos(1+NxFloor(i/mfilelist.Count*99), inttostr(i) +' z '+inttostr(mfilelist.Count));

                                     mFile:=copy(mFileList.Strings[i],1+NxCharPosR('\',mFileList.Strings[i]),Length(mFileList.Strings[i]))+'.xml';
                                     mfilename:=mdir+'\' + mfile;
                                     //NxShowSimpleMessage(mfilename + ' - '+ mdir+' - ' +mfile,nil);
                                     mDocument_ID:=ImportFilePR(TDynSiteForm(mSite).BaseObjectSpace, mfilename, mdir,mfile,msite,true,false,index);
                                    mDocQueue_ID:=copy(mDocument_ID,11,10);
                                    mDocument_ID:=copy(mDocument_ID,1,10);


                                                 //NxShowSimpleMessage('PR hotovo  ' + mDocument_ID,nil);

                                    if mDocQueue_ID<>'H7N1000101' then begin
                                                //   ****** volba zda dělat doklad
                                                mI_Result99:=0;

                                                mI_Result99:=mForm_Function(msite,0,0,360,480,'Vytvořit následný doklad','Byl vytvořen doklad','Příjemka'  ,
                                                                         'Dodací list','','','','','','','','','Nevytvářet nic');
                                                       if (mI_Result99=1) then begin
                                                                       // nxshowsimplemessage('DL',nil);
                                                                        mDocument_ID:=ImportFileDL(TDynSiteForm(mSite).BaseObjectSpace,  '\\CZVS0006\Slovensko\DL\Hromadne\Zpracovane\' + mfile, '\\CZVS0006\Slovensko\DL\Hromadne\Zpracovane\',mfile,msite,true,false,index);

                                                                //    mbo:=TDynSiteForm(msite).CurrentObject;
                                                                //    mbo.load(mDocument_ID,nil);

                                                                //    mDocument_ID:= mIportmanager(mSite,mbo,'R7N1000101',0);

                                                        end;
                                    end;
                                end;
                     ProgressDispose()   ;
        finally
            mFileList.free;

        end;

    end;



    if index=2 then begin
        mFileList:=TStringList.create;
        try
                mdir:= '\\CZVS0006\Slovensko\DL\Hromadne\DPPO';
                NxGetFileList(mdir,mfilelist,'*.xml',true);
                     ProgressInit(msite, 'Načtení souboru ' + '', 100);
                                for i:=0 to mFileList.count-1 do begin
                                     ProgressSetPos(1+NxFloor(i/mfilelist.Count*99), inttostr(i) +' z '+inttostr(mfilelist.Count));

                                     mFile:=copy(mFileList.Strings[i],1+NxCharPosR('\',mFileList.Strings[i]),Length(mFileList.Strings[i]))+'.xml';
                                     mfilename:=mdir+'\' + mfile;
                                     //NxShowSimpleMessage(mfilename + ' - '+ mdir+' - ' +mfile,nil);
                                     mDocument_ID:=ImportFilePR(TDynSiteForm(mSite).BaseObjectSpace, mfilename, mdir,mfile,msite,true,false,index);
                                    mDocQueue_ID:=copy(mDocument_ID,11,10);
                                    mDocument_ID:=copy(mDocument_ID,1,10);


                                end;
                     ProgressDispose()   ;
        finally
            mFileList.free;

        end;

    end;

    if index=3 then begin
        mFileList:=TStringList.create;
        try
                mdir:= '\\CZVS0006\Slovensko\DL\Hromadne\DMA';
                NxGetFileList(mdir,mfilelist,'*.xml',true);
                     ProgressInit(msite, 'Načtení souboru ' + '', 100);
                                for i:=0 to mFileList.count-1 do begin
                                     ProgressSetPos(1+NxFloor(i/mfilelist.Count*99), inttostr(i) +' z '+inttostr(mfilelist.Count));

                                     mFile:=copy(mFileList.Strings[i],1+NxCharPosR('\',mFileList.Strings[i]),Length(mFileList.Strings[i]))+'.xml';
                                     mfilename:=mdir+'\' + mfile;
                                     //NxShowSimpleMessage(mfilename + ' - '+ mdir+' - ' +mfile,nil);
                                     mDocument_ID:=ImportFilePR(TDynSiteForm(mSite).BaseObjectSpace, mfilename, mdir,mfile,msite,true,false,index);
                                    mDocQueue_ID:=copy(mDocument_ID,11,10);
                                    mDocument_ID:=copy(mDocument_ID,1,10);


                                end;
                     ProgressDispose()   ;
        finally
            mFileList.free;

        end;

    end;


//  if index=1 then begin
//      ShowMessage(Format('Bude importován soubor %s%s', [mdir,mfile]));
//      ImportFilePR(TDynSiteForm(mSite).BaseObjectSpace, mfilename, mdir,mfile,msite,true,true,index);
//  end;

//  if index=2 then begin
//      ShowMessage(Format('Bude importován soubor %s%s, chyby budou ignorovány', [mdir,mfile]));
//      ImportFilePR(TDynSiteForm(mSite).BaseObjectSpace, mfilename, mdir,mfile,msite,true,true,index);
//  end;
  //TDynSiteForm(mSite).Refreshdata;
//  msite.activedataset.RefreshCurrentItem;
end;

  function mIportmanager(mSite:tdynsiteform;Self: TNxCustomBusinessObject;mDocQueue_ID:string;index:integer):string;
Var
mresult:Boolean;
mOP_ID: string;
  mParams, mP : TNxParameters;
  mPar : TNxParameter;
  mManager : TNxDocumentImportManager ;
  mRow,mbo, mRow_OP, mOP ,mRowDocRowBatches: TNxCustomBusinessObject;
  mRows, mRows_OP : TNxCustomBusinessMonikerCollection;
  mRowsInput, mRowsOutput:TNxCustomBusinessMonikerCollection;
  mRowsInputBatch, mRowsOutputBatch:TNxCustomBusinessMonikerCollection;
  ii,jj,iib,jjb:integer;
  mmesage:string;
  mValidateList:tstringlist;
  mText:string;
begin

                mManager := NxCreateDocumentImportManager(self.ObjectSpace,'E03ZNUMDTCC4PDAUIEY1MBTJC0', '0P0I5SAOS3DL3ACU03KIU0CLP4');

                mParams := TNxParameters.Create();
                try
                  mManager.AddInputDocument(self.OID);
                  mParams.GetOrCreateParam(dtString, 'DocQueue_ID').AsString := mDocQueue_ID;


                  mManager.LoadParams(mParams);
                  mManager.Execute;
                  mManager.OutputDocument.SetFieldValueAsString('Description',copy(mManager.InputDocument.GetFieldValueAsString('Description'),1,49));



                  //mManager.OutputDocument.SetFieldValueAsDateTime('DocDate$DATE', mDate);
                  //mRows := mManager.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mManager.OutputDocument.GetFieldCode('Rows'));
                  //for ii:=0 to mRows.Count-1 do begin
                  //    mRows.BusinessObject[ii].SetFieldValueAsstring('Store_ID',0);
                  //end;


                  mRowsInput := mManager.InputDocument.GetLoadedCollectionMonikerForFieldCode(mManager.InputDocument.GetFieldCode('Rows'));
                  mRowsOutput := mManager.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mManager.OutputDocument.GetFieldCode('Rows'));

                   for ii:=0 to mRowsOutput.Count-1 do begin
                                     for jj:=0 to mRowsinput.Count-1 do begin
                                          if mRowsOutput.BusinessObject[ii].getFieldValueAsString('Storecard_ID') = mrowsinput.BusinessObject[jj].getFieldValueAsString('Storecard_ID')  then begin



                                                 // ** šarže
                                                if mRowsOutput.BusinessObject[ii].getFieldValueAsinteger('Storecard_ID.Category')=2 then begin
                                                           mRowsInputBatch := mRowsInput.BusinessObject[ii].GetLoadedCollectionMonikerForFieldCode(mRowsInput.BusinessObject[ii].GetFieldCode('DocRowBatches'));
                                                           mRowsOutputBatch := mRowsOutput.BusinessObject[ii].GetLoadedCollectionMonikerForFieldCode(mRowsOutput.BusinessObject[ii].GetFieldCode('DocRowBatches'));

                                                          // for iib:=0 to mRowsOutputBatch.Count-1 do begin
                                                                  for jjb:=0 to mRowsInputBatch.Count-1 do begin
                                                                      // if mRowsOutputBatch.BusinessObject[iib].getFieldValueAsString('StoreBatch_ID') = mRowsInputBatch.BusinessObject[jjb].getFieldValueAsString('StoreBatch_ID')  then begin
                                                                            mRowDocRowBatches := mRowsOutputBatch.AddNewObject;
                                                                            mRowDocRowBatches.Prefill;
                                                                                mRowDocRowBatches.SetFieldValueAsInteger('PosIndex',jjb);
                                                                                mRowDocRowBatches.SetFieldValueAsBoolean('NewBatch',False);
                                                                                mRowDocRowBatches.SetFieldValueAsString('StoreBatch_ID',mRowsInputBatch.BusinessObject[jjb].getFieldValueAsString('StoreBatch_ID'));
                                                                                mRowDocRowBatches.SetFieldValueAsFloat('Quantity',mRowsInputBatch.BusinessObject[jjb].GetFieldValueAsFloat('quantity'));
                                                                      // end;
                                                                  end;
                                                           //end;

                                                            //mRowsOutput.BusinessObject[ii].SetFieldValueAsFloat('Quantity',mRowsinput.BusinessObject[jj].getFieldValueAsFloat('X_vychystano'));
                                                  end;




                                          end;
                                    end;
                  end;





                            mManager.OutputDocument.ClearValidateErrors;
                                      if Not mManager.OutputDocument.Validate() then begin
                                            mValidateList := TStringList.Create;
                                            try
                                               mManager.OutputDocument.GetValidateErrors(mValidateList);
                                               mText := mValidateList.Text;
                                               NxToken(mText, '=');
                                               MessageDlg('Automaticky vytvořený doklad nelze uložit z těchto důvodů:' + #13#10 + mText,

                                               mtWarning, [mbOK], 0);
                                             finally
                                               mValidateList.Free;
                                             end;
                                             //NxShowSimpleMessage('Chyba',nil);

                                             TDynSiteForm(mSite).ShowDynFormWithNewDocument('BD0I5SAOS3DL3ACU03KIU0CLP4', TDynSiteForm(mSite).SiteContext, mManager.OutputDocument);    // ov

                                             result:='Chyba';
                                      end else begin
                                          TDynSiteForm(mSite).ShowDynFormWithNewDocument('BD0I5SAOS3DL3ACU03KIU0CLP4', TDynSiteForm(mSite).SiteContext, mManager.OutputDocument);    // ov
                                          //mManager.OutputDocument.Save;
                                           //NxShowSimpleMessage('Doklad uložen',nil);
                                      end;


                  result:= inttostr(mManager.OutputDocument.GetFieldValueAsInteger('Ordnumber'));



                 finally
                  mManager.Free;
                  mParams.free;
                 end;


end;



begin
end.
