 uses  '_Knihovny_ALL.Progress',
      '_Knihovny_ALL.Parse';





const
mShowDebug=False;
var
     mBookmark : TBookmarkList;
     index:integer;






function CreateAllDocFromWorkListImportPR(msite:tSiteform;mCLSIDInput:string;mCLSIDOuput:string;mAgenda:string;mDocqueue_ID:string;mFirm_id:string;mDivision_ID:string;mStore_ID:string;mDocList:tstringlist;mRowList:tstringlist;index:integer;mbatchlist:TStringList;mWorkBatchList:tstringlist):string;
var
  mImportMan: TNxDocumentImportManager;
  mOS: TNxCustomObjectSpace;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  mCollRows: TNxCustomBusinessMonikerCollection;
  x,xx,xxx,y: integer;
  mList,mxx: TStringList;
  mRow: TNxCustomBusinessObject;
  mtext:string;
  mValidateList:tstringlist;
  mRowsOutput,mRows,mMonBatches:TNxCustomBusinessMonikerCollection;
  msave,mFind:boolean;
  mIDoc:integer;
  mVratka,mr:TStringList;
  mi:integer;
  msearch:boolean;
  i:integer;
  mBOVratka,mDefRoll,mBillOfDeliveryRowBO:TNxCustomBusinessObject;
  mpocet:double;
  mMonbatch:TNxCustomBusinessObject;
  mboolean:Boolean;
begin
  mOS := msite.BaseObjectSpace;
  try
       mInputParams := TNxParameters.Create;
       mImportMan := NxCreateDocumentImportManager(mOS, 'E03ZNUMDTCC4PDAUIEY1MBTJC0', '3OKSI2XXYK2OB2JRPZ3U4UXTGK');
      try


        //for mIDoc:=0 to mDocList.count-1 do begin
            // NxShowSimpleMessage('Dokladů ' + inttostr(mdoclist.count)  + ' - ' + mdoclist.Strings[0],nil);
             mImportMan.AddInputDocument(mDocList.Strings[0]);
        //end;
        mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader'); // musi se z nejake hlavicky prebirat hlavickova data
                      mParam.AsString := mDocList.Strings[0];

        mParam := mInputParams.GetOrCreateParam(dtBoolean, 'ImportBatches');
                          mParam.AsBoolean := True;


        mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                          mParam.AsString := 'Q7N1000101';


        mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedRows'); // jen povolene radky
        //NxShowSimpleMessage(IntToStr(mRowList.count),nil);
        mParam.AsString := mRowList.Text;






        mImportMan.LoadParams(mInputParams);

        mImportMan.Execute;
        mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', 'Q7N1000101' ); // musi byt...          '2781000101'
          //mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID', '3010000101');
          //mImportMan.OutputDocument.SetFieldValueAsDateTime('Docdate$date', TBusRollSiteForm(msite).CurrentObject.GetFieldValueAsDateTime('X_ABRADate'));



        if Assigned(mImportMan.OutputDocument) then begin
                 mRowsOutput := mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));


                        NxShowSimpleMessage('Importovano radků ' + inttostr(mRowsOutput.count),nil);
                        for xx:=0 to mRowsOutput.Count-1 do begin
                              mRowsOutput.BusinessObject[xx].SetFieldValueAsBoolean('X_MArkForDelete',true);
                              mMonBatches :=  mRowsOutput.BusinessObject[xx].GetLoadedCollectionMonikerForFieldCode( mRowsOutput.BusinessObject[xx].GetFieldCode('DocRowBatches'));
                                     for xxx := 0 to mMonBatches.Count - 1 do begin
                                                  mMonBatches.BusinessObject[xxx].SetFieldValueAsBoolean('X_MArkForDelete',true);
                                     end;
                        end;
                        msave:=false;


                              for xx:=0 to mRowsOutput.Count-1 do begin
                                   mFind:=false;
                                   for xxx:=0 to mWorkBatchList.Count-1 do begin

                  NxShowSimpleMessage(mRowsOutput.BusinessObject[xx].GetFieldValueAsString('RDocumentRow_ID')+' = ' + copy(mWorkBatchList.Strings[xxx],50,10),nil);
                                   if mRowsOutput.BusinessObject[xx].GetFieldValueAsString('RDocumentRow_ID')=copy(mWorkBatchList.Strings[xxx],50,10) then begin
                                      mRowsOutput.BusinessObject[xx].SetFieldValueAsBoolean('X_MArkForDelete',false);
                                      // NxShowSimpleMessage('Nalezeno',nil);


                                       mRowsOutput.BusinessObject[xx].SetFieldValueAsstring('Store_ID','51C1000101');
                                       //mRowsOutput.BusinessObject[xx].SetFieldValueAsFloat('quantity',1);

                                       if mRowsOutput.BusinessObject[xx].GetFieldValueAsinteger('StoreCard_ID.category')=2 then begin
                                                                                          mpocet:=0;
                                                                                               mxx:=tstringlist.create;



                                                                                          mMonBatches :=  mRowsOutput.BusinessObject[xx].GetLoadedCollectionMonikerForFieldCode( mRowsOutput.BusinessObject[xx].GetFieldCode('DocRowBatches'));
                                                                                             for y := 0 to mMonBatches.Count - 1 do begin

                                                                                                         if mMonBatches.BusinessObject[y].getFieldValueAsString('StoreBatch_ID')= copy(mWorkBatchList.Strings[xxx],71,10) then begin
                                                                                                             mMonBatches.BusinessObject[y].SetFieldValueAsBoolean('X_MArkForDelete',false);
                                                                                                             if NxIBStrToFloat(copy(mWorkBatchList.Strings[xxx],101,10))>0 then begin
                                                                                                                 // NxShowSimpleMessage('Nalezeno ' + (copy(mbatchlist.Strings[y],11,10)),nil);




                                                                                                                      mDefRoll:= msite.BaseObjectSpace.CreateObject('45D1XVW5EY24JBXTOE01EHYRSG');

                                                                                                                      try


                                                                                                                                mDefRoll.load(copy(mbatchlist.Strings[xxx],21,10),nil);



                                                                                                                                   mMonBatches.BusinessObject[y].setFieldValueAsFloat('X_Quantity',mMonBatches.BusinessObject[y].getFieldValueAsFloat('X_Quantity') + mDefRoll.GetFieldValueAsFloat('X_vychystano'));
                                                                                                                                   //mMonBatches.BusinessObject[xxx].setFieldValueAsFloat('Quantity', mMonBatches.BusinessObject[y].getFieldValueAsFloat('Quantity')+ mDefRoll.GetFieldValueAsFloat('X_vychystano'));
                                                                                                                                   //mRowsOutput.BusinessObject[xx].setFieldValueAsFloat('Quantity', mMonBatches.BusinessObject[y].getFieldValueAsFloat('Quantity')+ mDefRoll.GetFieldValueAsFloat('X_vychystano'));
                                                                                                                                   mDefRoll.setFieldValueAsFloat('X_dodano',mDefRoll.getFieldValueAsFloat('X_dodano') + mDefRoll.GetFieldValueAsFloat('X_vychystano'));
                                                                                                                                   mDefRoll.SetFieldValueAsString('X_EN_nazev',mMonBatches.BusinessObject[y].GetFieldValueAsString('ID'));


                                                                                                                                   //mMonBatches.BusinessObject[xxx].setFieldValueAsFloat('Quantity',mDefRoll.GetFieldValueAsFloat('X_vychystano'));
                                                                                                                                    //mrows.BusinessObject[xx].setFieldValueAsFloat('Quantity',(mrows.BusinessObject[xx].getFieldValueAsFloat('Quantity')-mpocet));
                                                                                                                                    //if not NxIsBlank(mDefRoll.GetFieldValueAsString('X_Parametr')) then
                                                                                                                                    //mRowsOutput.BusinessObject[xx].SetFieldValueAsString('Store_ID',mDefRoll.GetFieldValueAsString('X_Parametr'));


                                                                                                                                    //NxShowSimpleMessage('Save temp',nil);
                                                                                                                                    mDefRoll.save;


                                                                                                                      finally

                                                                                                                          mDefRoll.free;
                                                                                                                      end;




                                                                                                                  //mMonBatches.BusinessObject[xxx].setFieldValueAsFloat('Quantity',NxIBStrToFloat(copy(mbatchlist.Strings[y],11,10)));
                                                                                                                  //mRowsOutput.BusinessObject[xx].setFieldValueAsFloat('Quantity',NxIBStrToFloat(copy(mbatchlist.Strings[y],11,10)));
                                                                                                             end;

                                                                                                   end;


                                                                                              end;

                                                                                            //  mMonbatch:=mMonBatches.AddNewObject;
                                                                                            //        mMonbatch.SetFieldValueAsString('StoreBatch_ID','J600000S01');
                                                                                   end;


                                       mFind:=true;
                                   end;
                             end;


                        end;
             msave:=false;

    mRowsOutput := mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
    for xx:=0 to mRowsOutput.count-1 do begin   // řádek
                                                                  if mRowsOutput.BusinessObject[xx].GetFieldValueAsinteger('rowtype')=3 then begin   // skladový řádek
                                                                      if mRowsOutput.BusinessObject[xx].GetFieldValueAsinteger('StoreCard_ID.category')=2 then begin
                                                                             mpocet:=0;
                                                                             mMonBatches :=  mRowsOutput.BusinessObject[xx].GetLoadedCollectionMonikerForFieldCode( mRowsOutput.BusinessObject[xx].GetFieldCode('DocRowBatches'));
                                                                                  for xxx := 0 to mMonBatches.Count - 1 do begin
                                                                                      mMonBatches.BusinessObject[xxx].setFieldValueAsFloat('Quantity',mMonBatches.BusinessObject[xxx].getFieldValueAsFloat('X_Quantity'));
                                                                                      mpocet:=mpocet+mMonBatches.BusinessObject[xxx].getFieldValueAsFloat('X_Quantity');
                                                                                      if (mMonBatches.BusinessObject[xxx].getFieldValueAsFloat('X_Quantity')=0)
                                                                                      //or mMonBatches.BusinessObject[xxx].GetFieldValueAsBoolean('X_Markfordelete')
                                                                                      then begin
                                                                                            mMonBatches.BusinessObject[xxx].MarkForDelete;
                                                                                      end else begin
                                                                                          msave:=true;
                                                                                      end;
                                                                                  end;
                                                                                  mRowsOutput.BusinessObject[xx].setFieldValueAsFloat('Quantity',mpocet);
                                                                                  if (mRowsOutput.BusinessObject[xx].getFieldValueAsFloat('Quantity')= 0)
                                                                                  // or (mRowsOutput.BusinessObject[xx].GetFieldValueAsBoolean('X_markfordelete'))
                                                                                  then begin
                                                                                       mRowsOutput.BusinessObject[xx].MarkForDelete;
                                                                                  end else begin
                                                                                      msave:=true;
                                                                                  end;
                                                                      end;
                                                                  end;
                                                                  if (mRowsOutput.BusinessObject[xx].GetFieldValueAsFloat('Quantity')=0)
                                                                        or (mRowsOutput.BusinessObject[xx].GetFieldValueAsBoolean('X_markfordelete')) then mRowsOutput.BusinessObject[xx].MarkForDelete;
                                                               end;


   end;

      msave:=true;

         if msave then begin
              mImportMan.CheckOutputDocument;
                            // NxShowSimpleMessage('Ukladani',nil);
                            mImportMan.OutputDocument.ClearValidateErrors;
                                      if Not mImportMan.OutputDocument.Validate() then begin
                                            mValidateList := TStringList.Create;
                                            try
                                               mImportMan.OutputDocument.GetValidateErrors(mValidateList);
                                               mText := mValidateList.Text;
                                               NxToken(mText, '=');
                                               MessageDlg('Automaticky vytvořendoklad nelze uložit z těchto důvodů:' + #13#10 + mText,

                                               mtWarning, [mbOK], 0);
                                             finally
                                               mValidateList.Free;
                                             end;
                                             //NxShowSimpleMessage('Chyba',nil);
                                             TDynSiteForm.ShowDynFormWithNewDocument('NN20CW0TDQSODH2FPC5IVSYIKW', TBusRollSiteForm(msite).SiteContext, mImportMan.OutputDocument);
                                             result:='Chyba';
                                      end else begin
                                          // TDynSiteForm.ShowDynFormWithNewDocument('NN20CW0TDQSODH2FPC5IVSYIKW', TBusRollSiteForm(mSite).SiteContext, mImportMan.OutputDocument);
                                           mImportMan.OutputDocument.Save;
                                           //NxShowSimpleMessage('Doklad uložen',nil);
                                           result:=mImportMan.OutputDocument.oid;
                                          //NxShowSimpleMessage('Byl vytvořen doklad',nil);


                                      end;

                      end else begin
                          result:='Bez řádků , neuloženo';
                      end;
         //result:=mImportMan.OutputDocument.oid;
      finally
        mImportMan.Free;
      end;
    finally
      mInputParams.Free;
      //mValidateList.Free;
    end;
   result:='ok';
end;




     procedure ShowSelectedDynForm1(AForm: TSiteForm; AOIDs: TStrings; AFormCLSID: string; ASelCaption: string);
var
  mPars: TNxParameters;
  mParameter: TNxParameter;
begin
  if AOIDs.Count> 0 then begin
    mPars := TNxParameters.Create;
    try
      mPars.NewFromDataType(dtString, '_SelectionCaption', pkUnknown).AsString := ASelCaption;
      mParameter := mPars.NewFromDataType(dtList, '_DefaultSelection', pkUnknown);
      mParameter := mParameter.AsList.NewFromDataType(dtList, 'CONDITIONS', pkUnknown) ;
      mParameter := mParameter.AsList.NewFromDataType(dtList, 'ID', pkUnknown);
      mParameter.AsList.NewFromDataType(dtInteger, 'USEDKIND', pkUnknown).AsInteger := 3;
      mParameter.AsList.NewFromDataType(dtString, 'VALUELIST', pkUnknown).AsString := NxStringsTockListStr(AOIDs);
      AForm.ShowDynForm(AFormCLSID, mPars, nil, True, '');
    finally
      mPars.Free;
    end;
  end ;
end ;


procedure ShowSelectedDynForm(AForm: TDynSiteForm; AOIDs: TStrings; AFormCLSID: string; ASelCaption: string);
var
  mPars: TNxParameters;
  mParameter: TNxParameter;
begin
  if AOIDs.Count> 0 then begin
    mPars := TNxParameters.Create;
    try
      mPars.NewFromDataType(dtString, '_SelectionCaption', pkUnknown).AsString := ASelCaption;
      mParameter := mPars.NewFromDataType(dtList, '_DefaultSelection', pkUnknown);
      mParameter := mParameter.AsList.NewFromDataType(dtList, 'CONDITIONS', pkUnknown) ;
      mParameter := mParameter.AsList.NewFromDataType(dtList, 'ID', pkUnknown);
      mParameter.AsList.NewFromDataType(dtInteger, 'USEDKIND', pkUnknown).AsInteger := 3;
      mParameter.AsList.NewFromDataType(dtString, 'VALUELIST', pkUnknown).AsString := NxStringsTockListStr(AOIDs);
      AForm.ShowDynForm(AFormCLSID, mPars, nil, True, '');
    finally
      mPars.Free;
    end;
  end ;
end ;

procedure ShowSelectedROLLForm(AForm: TSiteForm; AOIDs: TStrings; AFormCLSID: string; ASelCaption: string);
var
  mPars: TNxParameters;
  mParameter: TNxParameter;
begin
  if AOIDs.Count> 0 then begin
    mPars := TNxParameters.Create;
    try
      mPars.NewFromDataType(dtString, '_SelectionCaption', pkUnknown).AsString := ASelCaption;
      mParameter := mPars.NewFromDataType(dtList, '_DefaultSelection', pkUnknown);
      mParameter := mParameter.AsList.NewFromDataType(dtList, 'CONDITIONS', pkUnknown) ;
      mParameter := mParameter.AsList.NewFromDataType(dtList, 'ID', pkUnknown);
      mParameter.AsList.NewFromDataType(dtInteger, 'USEDKIND', pkUnknown).AsInteger := 3;
      mParameter.AsList.NewFromDataType(dtString, 'VALUELIST', pkUnknown).AsString := NxStringsTockListStr(AOIDs);
//      AForm.(AFormCLSID, mPars, nil, True, '');
//      NxShowRoll(aform.obj; ARollClassID: String; mPars; 0; ''; aform): Boolean
NxShowRoll(NxCreateContext(aform.BaseObjectSpace), AFormCLSID, mPars, 0, '', nil);

    finally
      mPars.Free;
    end;
  end ;
end ;



procedure ShowDocExecuteItem(Sender: Tcomponent; Index: integer);
var
 L : TStringList;
 mid:string;
 mPars:TNxParameters;
 mPar:TNxParameter;
 msite:TBusRollSiteForm;
 mr2:TStringList;
 mMon : TNxCustomBusinessMonikerCollection;
 mStrings:string;
 i:integer;
 mtext:string;
 mfilter:string;
 MBO:TNxCustomBusinessObject;
begin
 mSite := TComponent(sender).BusRollSite;
 mbo:= TBusRollSiteForm(msite).CurrentObject;


                                          mtext:='Pohyby'  ;

                                                //    mMon := mbo_ServiceAssembyForms.GetLoadedCollectionMonikerForFieldCode(mbo_ServiceAssembyForms.GetFieldCode('ROWS'));
                                                //           mStrings:='(';
                                                //           for i := 0 to mMon.Count - 1 do begin
                                                //              if i>0 then mStrings:= mStrings + ',';
                                                //              mStrings:= mStrings + quotedstr(mMon.BusinessObject[i].OID);
                                                //           end;
                                                //           mStrings:= mStrings +')';
                                           mr2:=TStringList.create;
                                           try
                                                if index=0 then  msite.BaseObjectSpace.SQLSelect('select distinct H.id from ServiceAssemblyForms H left join ServiceAssemblyForms2 R on r.parent_id=H.id where r.id=' + quotedstr(mbo.oid),mr2);
                                                if index=1 then   msite.BaseObjectSpace.SQLSelect('select distinct SD.id from ServiceDocuments SD where sd.id=' + quotedstr(mbo.oid),mr2);
                                                if index=2 then   msite.BaseObjectSpace.SQLSelect('select distinct SO.id from ServicedObjects SO left join ServiceDocuments SD on sd.ServicedObject_ID=so.id where sd.id=' + quotedstr(mbo.oid),mr2);
                                                //if index=3 then  mbo_ServiceAssembyForms.ObjectSpace.SQLSelect('select distinct H.id from issuedinvoices H left join issuedinvoices2 R on r.parent_id=H.id where r.X_parent_id=' + quotedstr(mbo_CRM_activities.GetFieldValueAsString('X_parent_ID')),mr2);
                                                //if index=4 then  mbo_ServiceAssembyForms.ObjectSpace.SQLSelect('select distinct H.id from IssuedOffers H left join IssuedOffers2 R on r.parent_id=H.id where r.X_parent_id in' + (mStrings),mr2);
                                                //if index=5 then  mbo_ServiceAssembyForms.ObjectSpace.SQLSelect('select distinct H.id from IssuedOrders H left join IssuedOrders2 R on r.parent_id=H.id where ((H.docqueue_Id= ' + quotedstr('1Q10000101') + ') or (H.docqueue_Id= ' + quotedstr('2G20000101') +')) and r.X_parent_id in ' + (mStrings),mr2);
                                                //if index=6 then  mbo_ServiceAssembyForms.ObjectSpace.SQLSelect('select distinct H.id from IssuedOrders H left join IssuedOrders2 R on r.parent_id=H.id where H.docqueue_Id<> ' + quotedstr('1Q10000101') + ' and r.X_parent_id in ' + (mStrings),mr2);
                                                //if index=7 then  mbo_ServiceAssembyForms.ObjectSpace.SQLSelect('select distinct H.id from StoreDocuments H left join StoreDocuments2 R on r.parent_id=H.id where DocumentType=' + quotedstr('21') + ' and r.X_parent_id in ' + (mStrings),mr2);
                                                //if index=8 then  mbo_ServiceAssembyForms.ObjectSpace.SQLSelect('select distinct H.id from issuedinvoices H left join issuedinvoices2 R on r.parent_id=H.id where r.X_parent_id in ' + (mStrings),mr2);
                                                //if index=9 then  mbo_ServiceAssembyForms.ObjectSpace.SQLSelect('select distinct H.id from StoreDocuments H left join StoreDocuments2 R on r.parent_id=H.id where DocumentType=' + quotedstr('20') + ' and r.X_parent_id in ' + (mStrings),mr2);
                                                //if index=10 then  mbo_ServiceAssembyForms.ObjectSpace.SQLSelect('select distinct H.id from StoreDocuments H left join StoreDocuments2 R on r.parent_id=H.id where DocumentType=' + quotedstr('22') + ' and r.X_parent_id in ' + (mStrings),mr2);

                                                //if index=12 then   msite.BaseObjectSpace.SQLSelect('select distinct H.id from StoreDocuments H left join StoreDocuments2 R on r.parent_id=H.id where DocumentType=' + quotedstr('22') + ' and r.X_parent_id in ' + (mStrings),mr2);
                                                //'SELECT id  FROM DefRollData A where CLSID=' + nxquotedstr('L5NKMYE3ZLSOLEBABM5CCHGOIC') + ' and X_ServicedObject_ID='+nxquotedstr(ID)  +' and X_field5='+nxquotedstr('O') + ' order by X_posindex'




                                                //if index=13 then   msite.BaseObjectSpace.SQLSelect('select distinct H.id from StoreDocuments H left join StoreDocuments2 R on r.parent_id=H.id where DocumentType=' + quotedstr('22') + ' and r.X_parent_id in ' + (mStrings),mr2);

                                                //'SELECT Code as Poradi,Name as Parametr,X_field2 as hodnota FROM DefRollData A where CLSID=' + nxquotedstr('L5NKMYE3ZLSOLEBABM5CCHGOIC') + ' and X_ServicedObject_ID='+nxquotedstr(ID) +' and X_field5='+nxquotedstr('V') + ' order by X_posindex'




                                               mtext:='Připojené doklady k ' ;
                                                if mr2.count>0 then begin
                                                   //if index=0 then ShowSelectedDynForm(msite, mr2, '5H5Q1YT0BNE45EFK3SPKR4AD4S', mtext);// montážní
                                                   //if index=1 then ShowSelectedDynForm(msite, mr2, 'NHT5Z3GSFFQ4F024JRFLUNOS30', mtext);// servisní
                                                  // if index=2 then ShowSelectedDynForm(msite, mr2, '2PFD3PM4JRR4V1SDHPQO0MKND4', mtext);  // servisovaný předmět
                                                   //if index=2 then msite.ShowSite('2PFD3PM4JRR4V1SDHPQO0MKND4',true,'FilterByUserDynsqlCondition;a.id='+Quotedstr(mr2.strings[0])+';Omezeni ' + mtext);
                                                   if index=0 then begin
                                                         mFilter:= '';
                                                         for i:= 0 to mr2.Count - 1 do
                                                            mFilter:= mFilter + Format('''%s'',', [mr2[i]]);

                                                          if mFilter <> '' then begin
                                                            mFilter:= copy(mFilter, 1, Length(mFilter) - 1);
                                                            msite.ShowSite('2PFD3PM4JRR4V1SDHPQO0MKND4',true,'FilterByUserDynSQLCondition;A.ID in (' + mFilter + ') ');
                                                          end;
                                                    end;
                                                    if index=1 then begin
                                                         mFilter:= '';
                                                         for i:= 0 to mr2.Count - 1 do
                                                            mFilter:= mFilter + Format('''%s'',', [mr2[i]]);
                                                          if mFilter <> '' then begin
                                                            mFilter:= copy(mFilter, 1, Length(mFilter) - 1);
                                                            msite.ShowSite('2PFD3PM4JRR4V1SDHPQO0MKND4',true,'FilterByUserDynSQLCondition;A.ID in (' + mFilter + ') ');
                                                          end;
                                                     end;


                                                end;
                                                   //if index=3 then ShowSelectedDynForm(msite, mr2, '5H5Q1YT0BNE45EFK3SPKR4AD4S', mtext);
                                                   //if index=4 then ShowSelectedDynForm(msite, mr2, 'O1C4ERBIVNIOT4WASH5MYY14CK', mtext);    // cenová nabídka
                                                   //if index=5 then ShowSelectedDynForm(msite, mr2, 'GF53HAH3WBDL3C5P00CA141B44', mtext);    // objednávka
                                                   //if index=6 then ShowSelectedDynForm(msite, mr2, 'GF53HAH3WBDL3C5P00CA141B44', mtext);    // objednávka
                                                   //if index=7 then ShowSelectedDynForm(msite, mr2, 'B50I5SAOS3DL3ACU03KIU0CLP4', mtext);    // vyskladnění
                                                   //if index=8 then ShowSelectedDynForm(msite, mr2, 'PLC2EX0BUJD13ACP03KIU0CLP4', mtext);    // faktury vydané
                                                   //if index=9 then ShowSelectedDynForm(msite, mr2, 'B10I5SAOS3DL3ACU03KIU0CLP4', mtext);    // příjemky
                                                   //if index=10 then ShowSelectedDynForm(msite, mr2, 'BD0I5SAOS3DL3ACU03KIU0CLP4',mtext);   // převodky výdek



                                           finally
                                              mr2.free;
                                           end;




end;




procedure Rucne(Sender: TAction; Index: integer);
var
 mbo:TNxCustomBusinessObject;
 mSite: TSiteForm;
 mDBGrid : TDBGrid;
 mTabList: TTabSheet;
 x,i:integer;
 mtext:string;
 mpocet:double;
 mbonew:TNxCustomBusinessObject;
begin
   mSite := NxFindSiteForm(Sender);
    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');
     mtext:=InputBox('Zadej zdrohový doklad','ID Dokladu',mtext);

     mpocet:=NxIBStrToFloat(InputBox('Zadej počet v jednotkach','Počet',NxFloatToIBStr(TBusRollSiteForm(msite).CurrentObject.getFieldValueAsFloat('X_Quantity'))));
     if mpocet<>TBusRollSiteForm(msite).CurrentObject.getFieldValueAsFloat('X_Quantity') then begin

     mbonew:=TBusRollSiteForm(mSite).CurrentObject;
     mbonew.new;
     mbonew.prefill;
        mbonew.SetFieldValueAsString('Code',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('Code'));
                                                TBusRollSiteForm(msite).CurrentObject.SetFieldValueAsString('X_DE_NAZEV',copy(mtext,1,10));
                                                TBusRollSiteForm(msite).CurrentObject.SetFieldValueAsString('X_Parent2_ID',copy(mtext,12,10));
                                                TBusRollSiteForm(msite).CurrentObject.SetFieldValueAsString('X_Parent_ID',copy(mtext,23,10));
                                                TBusRollSiteForm(msite).CurrentObject.SetFieldValueAsFloat('X_Quantity',NxIBStrToFloat(copy(mtext,34,10)));
                                                mbonew.SetFieldValueAsString('Name',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('name'));
                                                mbonew.SetFieldValueAsString('X_firm_ID',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'));
                                                mbonew.SetFieldValueAsString('X_Storecard_ID',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID'));
                                                mbonew.SetFieldValueAsString('X_Batches',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'));
                                                mbonew.SetFieldValueAsFloat('X_quantity',mpocet);
                                                mbonew.SetFieldValueAsDateTime('X_ABRADate',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsDateTime('X_ABRADate'));
                                                mbonew.SetFieldValueAsFloat('X_vychystano',mpocet);
                                                mbonew.SetFieldValueAsString('X_PM_State','2020000101');
                                                mbonew.SetFieldValueAsString('X_CLSID','O3BDOKTWEFD13ACM03KIU0CLP4');

                                                mbonew.save;

      TBusRollSiteForm(msite).CurrentObject.SetFieldValueAsFloat('X_Quantity',(TBusRollSiteForm(msite).CurrentObject.getFieldValueAsFloat('X_Quantity') -mpocet)) ;
      TBusRollSiteForm(msite).CurrentObject.save;

     end else begin
        TBusRollSiteForm(msite).CurrentObject.SetFieldValueAsString('X_DE_NAZEV',copy(mtext,1,10));
        TBusRollSiteForm(msite).CurrentObject.SetFieldValueAsString('X_Parent2_ID',copy(mtext,12,10));
        TBusRollSiteForm(msite).CurrentObject.SetFieldValueAsString('X_Parent_ID',copy(mtext,23,10));
        TBusRollSiteForm(msite).CurrentObject.SetFieldValueAsFloat('X_vychystano',mpocet);

     TBusRollSiteForm(msite).CurrentObject.save;
     end;



  TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;

end;

procedure CreateDocumentImportSC(Sender: TAction; Index: integer);
var
 mbo,mRowDocBatchTarget:TNxCustomBusinessObject;
 mSite: TSiteForm;
 mDBGrid : TDBGrid;
 mTabList: TTabSheet;
 x,i:integer;
   mForm: TBusRollSiteForm;
   mtext:string;
   mB_Result:boolean;
   mi:integer;
   mr,mx,mpomoclist:tstringlist;
   mVolne,mNaDokladu,mNaVratce,mquantity:double;
   mbonew:TNxCustomBusinessObject;
   mImportMan: TNxDocumentImportManager;
  mOS: TNxCustomObjectSpace;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  mCollRows: TNxCustomBusinessMonikerCollection;
  iSource,iTarget: integer;
  mList: TStringList;
  mRow: TNxCustomBusinessObject;
  mValidateList:tstringlist;
  mRowsOutput:TNxCustomBusinessMonikerCollection;
  msave,mFind:boolean;
  mMonBatches:TNxCustomBusinessMonikerCollection;
  mSelectedRows:TStrings;
mListError,mWorkList:tstringlist;
  mListNoBatches:tstringlist;
   mstringlist,mxlist:tstringlist;
  mnote:string;
  mSTR:string;
  mCLSID:string;
  mpocetdokladu, mpocetradku,mpocetsarzi:integer;
  mIWorklist,mIšarže:integer;
  mHead:TNxHeaderBusinessObject;
  mRows,mBatches:TNxCustomBusinessMonikerCollection;
  mDocqueue_ID,mStore_ID,mFirm_id,mDivision_ID:string;
  mDocList,mRowList,mRowList2:TStringList;
  mAgenda:string;
  msearch:boolean;
  mString:string;
  mTempWorkList,mTempRowslist:tstringlist;
begin

  mSite := NxFindSiteForm(Sender);
    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');
    mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu


  mDocqueue_ID:='PA10000101';
  mFirm_id:=TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Firm_ID');
  mDivision_ID:='4O10000101';
  mStore_ID:='3D30000101';


    //mB_Result:=InputQuery('Zadaj parametry', 'Změna ', mtext);
    ProgressInit(msite, 'Načtení souboru ' + '', 100);

    mWorkList:=tstringlist.create;
    mDocList:=TStringList.create;
    mRowList:=TStringList.create;
     mRowList2:=TStringList.create;
    try
                      if mBookmark.count=0 then begin
                       if index=5 then begin
                                    TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_dodano',0);
                                    TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_EN_NAZEV','');
                                    TBusRollSiteForm(mSite).CurrentObject.save;
                                    TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
                        end else begin
                                                                  mWorkList.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Firm_ID') +
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent_id') +
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id') +
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_StoreCard_ID') +
                                                                                 //TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Batches') +
                                                                                 //TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Parametr') +
                                                                                 NxFloatToIBStr(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsFloat('X_vychystano')));

                                                                                 msearch:=false;
                                                                                 for i:=0 to mDocList.count-1 do begin
                                                                                        if mdoclist.strings[i]=TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent_id') then msearch:=true;
                                                                                 end;
                                                                                 if not msearch then mdoclist.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent_id'));


                                                                                 msearch:=false;
                                                                                 for i:=0 to mRowList.count-1 do begin
                                                                                        if mRowList.strings[i]=TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id') then msearch:=true;
                                                                                 end;
                                                                                 if not msearch then begin
                                                                                      mRowList.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id'));
                                                                                      mRowList2.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id')+NxFloatToIBStr(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsFloat('X_vychystano')));
                                                                                 end;

                       end;
                      end else begin
                           for x := 0 to mBookmark.Count- 1 do begin
                                            mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(x));
                                            ProgressSetPos(1+NxFloor(x/mBookmark.Count*99), inttostr(x) +' z '+inttostr(mBookmark.Count));
                                   if index=5 then begin
                                       TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_dodano',0);
                                       TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_EN_NAZEV','');
                                       TBusRollSiteForm(mSite).CurrentObject.save;
                                       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
                                   end else begin
                                                          mWorkList.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Firm_ID') +
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent_id') +
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id') +
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_StoreCard_ID') +
                                                                                 //TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Batches') +
                                                                                 //TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Parametr') +
                                                                                 NxFloatToIBStr(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsFloat('X_vychystano')));






                                   end;
                           end;

                  end;
                  ProgressDispose()   ;



                 mWorkList.Sort;
                  ProgressInit(msite, 'Zpracování dat', 100);


               //   mDocList
               //   mRowList

                  for mIWorklist:=0 to mWorkList.count-1 do begin
                      ProgressSetPos(1+NxFloor(mIWorklist/(mWorkList.count)*99), inttostr(mIWorklist) +' z '+inttostr(mWorkList.count));



                     if mIWorklist=0 then begin    // první záznam
                                     msearch:=false;
                                         //mdoclist.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent_id'));
                                         mRowList.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id'));
                                         mRowList2.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id')+NxFloatToIBStr(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsFloat('X_vychystano')));

                                   mpocetdokladu:=mpocetdokladu+1;



                     end else begin            // kromě prvního záznamu
                        if copy(mWorkList.Strings[mIWorklist-1],1,20)=copy(mWorkList.Strings[mIWorklist],1,20) then begin   // stejny doklad

                              if copy(mWorkList.Strings[mIWorklist-1],1,30)=copy(mWorkList.Strings[mIWorklist],1,30) then begin    // stejný řádek
                                    mpocetradku:=mpocetradku+1;


                                     msearch:=false;
                                         for i:=0 to mDocList.count-1 do begin
                                                if mdoclist.strings[i]=copy(mWorkList.Strings[mIWorklist],11,10) then msearch:=true;
                                         end;
                                         if not msearch then mdoclist.add(copy(mWorkList.Strings[mIWorklist],11,10));


                                         msearch:=false;
                                         for i:=0 to mRowList.count-1 do begin
                                                if mRowList.strings[i]=copy(mWorkList.Strings[mIWorklist],21,10) then msearch:=true;
                                         end;

                                         msearch:=false;
                                         if not msearch then begin
                                             mRowList2.add(copy(mWorkList.Strings[mIWorklist-1],21,10) +(copy(mWorkList.Strings[mIWorklist],41,10)) );
                                         end;












                                          // založení šarže

                              end else begin    // rozdílný řádek
                                   // založení řádku

                                         msearch:=false;
                                         for i:=0 to mDocList.count-1 do begin
                                                if mdoclist.strings[i]=copy(mWorkList.Strings[mIWorklist],11,10) then msearch:=true;
                                         end;
                                         if not msearch then mdoclist.add(copy(mWorkList.Strings[mIWorklist],11,10));


                                         msearch:=false;
                                         for i:=0 to mRowList.count-1 do begin
                                                if mRowList.strings[i]=copy(mWorkList.Strings[mIWorklist],21,10) then msearch:=true;
                                         end;

                                         msearch:=false;
                                         if not msearch then begin
                                             mRowList2.add(copy(mWorkList.Strings[mIWorklist],21,10) +(copy(mWorkList.Strings[mIWorklist],41,10) ));
                                         end;



                              end;
                        end else begin   // rozdílný doklad
                             // uložení dokladu
                            //NxShowSimpleMessage(inttostr(mpocetradku),nil);
                           msearch:=false;
                                         for i:=0 to mDocList.count-1 do begin
                                                if mdoclist.strings[i]=copy(mWorkList.Strings[mIWorklist],11,10) then msearch:=true;
                                         end;
                                         if not msearch then mdoclist.add(copy(mWorkList.Strings[mIWorklist],11,10));



                            //NxShowSimpleMessage('nový doklad',nil);
                             mstring:= CreateAllDocFromWorkListImportsc(msite,'01CPMINJW3DL342X01C0CX3FCC','CDMK5QAWZZDL342X01C0CX3FCC',mAgenda,mDocqueue_ID,mFirm_id,mDivision_ID,mStore_ID,mDocList,mRowList,index,mrowlist2);

                                 mpocetradku:=mpocetradku+1;

                                 mDocList.free;
                                 mRowList.free;
                                 mRowList2.free;
                                 mDocList:=TStringList.Create;
                                 mRowList:=TStringList.Create;
                                  mRowList2:=TStringList.Create;

                                        msearch:=false;
                                         for i:=0 to mDocList.count-1 do begin
                                                if mdoclist.strings[i]=copy(mWorkList.Strings[mIWorklist],11,10) then msearch:=true;
                                         end;
                                         if not msearch then mdoclist.add(copy(mWorkList.Strings[mIWorklist],11,10));


                                         msearch:=false;
                                         for i:=0 to mRowList.count-1 do begin
                                                if mRowList.strings[i]=copy(mWorkList.Strings[mIWorklist],21,10) then msearch:=true;
                                         end;

                                         msearch:=false;
                                         if not msearch then begin
                                             mRowList2.add(copy(mWorkList.Strings[mIWorklist-1],21,10) +(copy(mWorkList.Strings[mIWorklist],41,10)) );
                                         end;



                             //založení nového dokladu
                                    mpocetdokladu:=mpocetdokladu+1;
                             // založení nového řádku
                                          mpocetradku:=mpocetradku+1;
                        end;
                     end;





                  end;




                  // uložení posledního dokladu

                  // odeslani do importmanaegra;        }

                       ProgressDispose();

                        //   NxShowSimpleMessage('dokladu' +
                        //                          IntToStr(mDocList.count) + ', Řádků ' + IntToStr(mRowList.count) ,nil);

                                     mstring:= CreateAllDocFromWorkListImportSC(msite,'01CPMINJW3DL342X01C0CX3FCC','CDMK5QAWZZDL342X01C0CX3FCC',mAgenda,mDocqueue_ID,mFirm_id,mDivision_ID,mStore_ID,mDocList,mRowList,index,mrowlist2);


                   mpocetdokladu:=mDocList.count;
                   mpocetradku:=mRowList.count;
                   mpocetSarzi:=mRowList.count;

                 //       NxShowSimpleMessage('Dokladů : ' + inttostr(mpocetdokladu) + ',' + chr(13)+
                 //                     'řádků : ' + inttostr(mpocetradku) + ',' + chr(13)+
                 //                     'šarží : ' + inttostr(mpocetsarzi) + ',' + chr(13),
                 //                     nil);



                    // mhead.save;

        finally
          mWorkList.free;
          mDocList.free;
          mRowList.free;
          mRowList2.free;
        end;
TBusRollSiteForm(mSite).RefreshData;
TBusRollSiteForm(mSite).Refresh;

NxShowSimpleMessage('Dokončeno', nil);
end;





function CreateAllDocFromWorkListImportSC(msite:tSiteform;mCLSIDInput:string;mCLSIDOuput:string;mAgenda:string;mDocqueue_ID:string;mFirm_id:string;mDivision_ID:string;mStore_ID:string;mDocList:tstringlist;mRowList:tstringlist;index:integer;mrowlist2:tstringlist):string;
var
  mImportMan: TNxDocumentImportManager;
  mOS: TNxCustomObjectSpace;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  mCollRows: TNxCustomBusinessMonikerCollection;
  x,xx,xxx: integer;
  mList: TStringList;
  mRow: TNxCustomBusinessObject;
  mtext:string;
  mValidateList:tstringlist;
  mRowsOutput,mRows,mMonBatches:TNxCustomBusinessMonikerCollection;
  msave,mFind:boolean;
  mIDoc:integer;
  mVratka,mr:TStringList;
  mi:integer;
  msearch:boolean;
  i:integer;
  mBOVratka,mDefRoll,mBillOfDeliveryRowBO:TNxCustomBusinessObject;
  mpocet:double;
begin
  mOS := msite.BaseObjectSpace;
  try
       mInputParams := TNxParameters.Create;
       mImportMan := NxCreateDocumentImportManager(mOS, 'O3BDOKTWEFD13ACM03KIU0CLP4', 'W402MSU3BBDL3ACR03KIU0CLP4');
      try
        //for mIDoc:=0 to mDocList.count-1 do begin
            // NxShowSimpleMessage('Dokladů ' + inttostr(mdoclist.count)  + ' - ' + mdoclist.Strings[0],nil);
             mImportMan.AddInputDocument(mDocList.Strings[0]);
        //end;

        mImportMan.LoadParams(mInputParams);

        //NxShowSimpleMessage('AA',nil);
        mImportMan.Execute;
        //NxShowSimpleMessage('bb',nil);
        mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', '2781000101' ); // musi byt...          '2781000101'
          mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID', mfirm_ID);
          mImportMan.OutputDocument.SetFieldValueAsDateTime('Docdate$date', TBusRollSiteForm(msite).CurrentObject.GetFieldValueAsDateTime('X_ABRADate'));
          mImportMan.OutputDocument.SetFieldValueAsString('StoreDocQueue_ID', 'PA10000101'); // musi byt...
          //NxShowSimpleMessage('CC',nil);
          mImportMan.OutputDocument.SetFieldValueAsinteger('Acknowledge',0); // musi byt...
          mImportMan.OutputDocument.SetFieldValueAsString('ReasonDescription', 'Vraceni'); // musi byt...
          mImportMan.OutputDocument.SetFieldValueAsString('TransportationType_ID', '3000000101'); // musi byt...
       // NxShowSimpleMessage('dd',nil);



        if Assigned(mImportMan.OutputDocument) then begin
                 mRowsOutput := mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));


                        //NxShowSimpleMessage('Importovano radků ' + inttostr(mRowsOutput.count),nil);
                        for xx:=0 to mRowsOutput.Count-1 do begin
                              mRowsOutput.BusinessObject[xx].SetFieldValueAsBoolean('X_MArkForDelete',true);
                        end;
                        msave:=false;

                        for xxx:=0 to mRowList2.Count-1 do begin
                              mFind:=false;
                              for xx:=0 to mRowsOutput.Count-1 do begin

                                   //NxShowSimpleMessage(mRowsOutput.BusinessObject[xx].GetFieldValueAsString('RSource_ID')+' = ' + mRowList.Strings[xxx],nil);
                                   if mRowsOutput.BusinessObject[xx].GetFieldValueAsString('RSource_ID')=copy(mRowList2.Strings[xxx],1,10) then begin
                                      // NxShowSimpleMessage('Nalezeno',nil);
                                       mRowsOutput.BusinessObject[xx].SetFieldValueAsstring('Store_ID',mstore_ID);
                                       // ***** smazat
                                       //NxShowSimpleMessage(mRowList.Strings[xxx],nil) ;
                                       mRowsOutput.BusinessObject[xx].SetFieldValueAsFloat('Quantity',NxIBStrToFloat(copy(mRowList2.Strings[xxx],11,10)));
                                       if mRowsOutput.BusinessObject[xx].getFieldValueAsFloat('quantity')<>0
                                              then
                                               mRowsOutput.BusinessObject[xx].SetFieldValueAsBoolean('X_MArkForDelete',false);

                                      // mRowsOutput.BusinessObject[xx].SetFieldValueAsstring('Store_ID','2G10000101');




                                       //msave:=true;
                                       mFind:=true;
                                   end;
                             end;
                            // if not mFind then mxList.add(mRowList.Strings[xxx]);

                        end;

                       for xx:=0 to mRowsOutput.Count-1 do begin
                              if mRowsOutput.BusinessObject[xx].GetFieldValueAsBoolean('X_MarkForDelete') then begin
                                    mRowsOutput.BusinessObject[xx].MarkForDelete;
                              end else begin
                                  msave:=true;
                              end;
                       end;
                   mRowsOutput := mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
                  if mRowsOutput.Count=0 then msave:=false;

                //  NxShowSimpleMessage('K ulození radků  ' + inttostr(mRowsOutput.count),nil);

   end;



         if msave then begin
              mImportMan.CheckOutputDocument;
                            // NxShowSimpleMessage('Ukladani',nil);
                            mImportMan.OutputDocument.ClearValidateErrors;
                                      if Not mImportMan.OutputDocument.Validate() then begin
                                            mValidateList := TStringList.Create;
                                            try
                                               mImportMan.OutputDocument.GetValidateErrors(mValidateList);
                                               mText := mValidateList.Text;
                                               NxToken(mText, '=');
                                               MessageDlg('Automaticky vytvořendoklad nelze uložit z těchto důvodů:' + #13#10 + mText,

                                               mtWarning, [mbOK], 0);
                                             finally
                                               mValidateList.Free;
                                             end;
                                             //NxShowSimpleMessage('Chyba',nil);

                                             TDynSiteForm.ShowDynFormWithNewDocument('T1C2EX0BUJD13ACP03KIU0CLP4', msite.SiteContext, mImportMan.OutputDocument);

                                             //result:='Chyba';
                                      end else begin
                                           mImportMan.OutputDocument.Save;

                                          {
                                           mRowsOutput := mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
                                           for xx:=0 to mRowsOutput.Count-1 do begin

                                                mr:=tstringlist.create;
                                                try
                                                     msite.BaseObjectSpace.SQLSelect('SELECT a.id FROM DefRollData A WHERE A.CLSID = ''45D1XVW5EY24JBXTOE01EHYRSG''  '
                                                      +' AND  A.X_Parent2_ID=' + quotedstr(mRowsOutput.BusinessObject[xxx].oid) + ' and a.hidden=' + quotedstr('N'),mr);
                                                     if mr.count>0 then begin
                                                          mDefRoll.load(mr.strings[0],nil);
                                                             mDefRoll.setFieldValueAsFloat('X_dodano',mDefRoll.GetFieldValueAsFloat('X_vychystano'));
                                                             //mDefRoll.SetFieldValueAsString('X_EN_nazev',mMonBatches.BusinessObject[xxx].OID);
                                                             mDefRoll.save;
                                                      end;
                                                 finally
                                                     mr.free;
                                                 end;


                                             end; }

                                           //NxShowSimpleMessage('Doklad uložen',nil);
                                           result:=mImportMan.OutputDocument.oid;
                                          //NxShowSimpleMessage('Byl vytvořen doklad',nil);


                                      end;

         end else begin
              result:='Bez řádků , neuloženo';
         end;
         //result:=mImportMan.OutputDocument.oid;
      finally

      end;
    finally
        mInputParams.Free;
          mImportMan.Free;
    end;
   result:='ok';
end;



 procedure testnew(Sender: TAction; Index: integer);
var
 mbo:TNxCustomBusinessObject;
 mSite: TSiteForm;
 mDBGrid : TDBGrid;
 mTabList: TTabSheet;
 x,i:integer;
 mtext:string;
 mpocet:double;
 mTMPBO:TNxCustomBusinessObject;
 mr:tstringlist;
begin
   mSite := NxFindSiteForm(Sender);
    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');


         mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu

    ProgressInit(msite, 'Hledání souborů ' + '', 100);
    if mBookmark.count=0 then begin
            if index=5 then begin
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_Parent_ID','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_Parent2_ID','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_vychystano',0);
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_dodano',0);
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_PM_State','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_CLSID','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_EN_NAZEV','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_DE_NAZEV','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_DEVENOLUX','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_MX_NAZEV','');
                  TBusRollSiteForm(mSite).CurrentObject.save;
                  //TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
           end else begin
                 mTMPBO:=TBusRollSiteForm(mSite).CurrentObject;
                  mpocet:=TBusRollSiteForm(msite).CurrentObject.getFieldValueAsFloat('X_Quantity') ;
                 if (index=0) then begin
                             if mpocet>0 then begin
                                  mpocet:=FindStoreBatchFV(msite,mTMPBO,mpocet,index);
                                  if mShowDebug then NxShowSimpleMessage('po dobropisech zvývá ' + NxFloatToIBStr(mpocet),nil);
                             end;

                             if mpocet>0 then begin
                                  mpocet:=FindStoreBatchDL(msite,mTMPBO,mpocet,index);
                                  if mShowDebug then NxShowSimpleMessage('po vratkách zvývá ' + NxFloatToIBStr(mpocet),nil);
                             end;


                  end;


                  if index=1 then begin
                            if mpocet>0 then begin
                                mpocet:=FindStoreCardFV(msite,mTMPBO,mpocet,index);
                                if mShowDebug then NxShowSimpleMessage('po dobropisech zvývá ' + NxFloatToIBStr(mpocet),nil);
                           end;

                          // if mpocet>0 then begin
                          //      mpocet:=FindStoreCArdDL(msite,mTMPBO,mpocet);
                          //      if mShowDebug then NxShowSimpleMessage('po vratkách zvývá ' + NxFloatToIBStr(mpocet),nil);
                          // end;
                  end;

                  if (index=2) then begin
                             if mpocet>0 then begin
                                  mpocet:=FindStoreBatchFV(msite,mTMPBO,mpocet,index);
                                  if mShowDebug then NxShowSimpleMessage('po dobropisech zvývá ' + NxFloatToIBStr(mpocet),nil);
                             end;




                  end;
            end;
    end else begin
        for x := 0 to mBookmark.Count- 1 do begin
                          mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(x));
                          ProgressSetPos(1+NxFloor(x/mBookmark.Count*99), inttostr(x) +' z '+inttostr(mBookmark.Count));
          if index=5 then begin
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_Parent_ID','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_Parent2_ID','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_vychystano',0);
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_dodano',0);
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_PM_State','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_CLSID','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_EN_NAZEV','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_DE_NAZEV','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_DEVENOLUX','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_MX_NAZEV','');

                  TBusRollSiteForm(mSite).CurrentObject.save;
                  //TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
           end else begin
                 mTMPBO:=TBusRollSiteForm(mSite).CurrentObject;
                  mpocet:=mTMPBO.getFieldValueAsFloat('X_Quantity') ;
                 if (index=0) then begin
                             if mpocet>0 then begin
                                  mpocet:=FindStoreBatchFV(msite,mTMPBO,mpocet,index);
                                  if mShowDebug then NxShowSimpleMessage('po dobropisech zvývá ' + NxFloatToIBStr(mpocet),nil);
                             end;

                          //   if mpocet>0 then begin
                          //        mpocet:=FindStoreBatchDL(msite,mTMPBO,mpocet,index);
                          //        if mShowDebug then NxShowSimpleMessage('po vratkách zvývá ' + NxFloatToIBStr(mpocet),nil);
                          //   end;

                             if mpocet>0 then begin
                                    if mTMPBO.getfieldvalueasstring('X_Parent_ID')<>'' then begin
                                      //  novyzaznam(msite,mTMPBO,mpocet);
                                    end;
                              end;

                  end;
                  if index=1 then begin
                            if mpocet>0 then begin
                                mpocet:=FindStoreCardFV(msite,mTMPBO,mpocet,index);
                                if mShowDebug then NxShowSimpleMessage('po dobropisech zvývá ' + NxFloatToIBStr(mpocet),nil);
                           end;

                          // if mpocet>0 then begin
                          //      mpocet:=FindStoreCArdDL(msite,mTMPBO,mpocet,index);
                          //      if mShowDebug then NxShowSimpleMessage('po vratkách zvývá ' + NxFloatToIBStr(mpocet),nil);
                          // end;
                  end;

                  if (index=2) then begin
                             if mpocet>0 then begin
                                  mpocet:=FindStoreBatchFV(msite,mTMPBO,mpocet,index);
                                  if mShowDebug then NxShowSimpleMessage('po dobropisech zvývá ' + NxFloatToIBStr(mpocet),nil);
                             end;




                  end;
            end;
        end;
        //**** korekce



      end;

ProgressDispose()   ;
end;





 procedure Correct(Sender: TAction; Index: integer);
var
 mbo:TNxCustomBusinessObject;
 mSite: TSiteForm;
 mDBGrid : TDBGrid;
 mTabList: TTabSheet;
 x,i:integer;
 mtext:string;
 mpocet:double;
 mTMPBO,mbonew:TNxCustomBusinessObject;
 mr:tstringlist;
begin
   mSite := NxFindSiteForm(Sender);
    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');


         mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu

    ProgressInit(msite, 'Hledání souborů ' + '', 100);
    if mBookmark.count=0 then begin

          mr:=tstringlist.create;
                           try
                              msite.BaseObjectSpace.SQLSelect('select sum(quantity) from DocRowBatches where id=' + QuotedStr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsstring('X_EN_NAZEV')),mr);
                              if mr.count>0 then begin


                                    if NxIBStrToFloat(mr.Strings[0])<> TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsFloat('X_Quantity') then begin
                                        if TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsstring('X_EN_NAZEV') <>'' then begin

                                                      mpocet:=TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsFloat('X_Quantity')-NxIBStrToFloat(mr.Strings[0]);

                                                       TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_Quantity',(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsFloat('X_Quantity') - mpocet))   ;
                                                       TBusRollSiteForm(mSite).CurrentObject.save;

                                                       mbonew:=TBusRollSiteForm(mSite).BaseObjectSpace.CreateObject('45D1XVW5EY24JBXTOE01EHYRSG');

                                                            try
                                                            mbonew.new;
                                                                 mbonew.prefill;
                                                                    mbonew.SetFieldValueAsString('Code',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('Code'));
                                                                    mbonew.SetFieldValueAsString('Name',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('name'));
                                                                    mbonew.SetFieldValueAsString('X_firm_ID',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'));
                                                                    mbonew.SetFieldValueAsString('X_Storecard_ID',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID'));
                                                                    mbonew.SetFieldValueAsString('X_Batches',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'));

                                                                    mbonew.SetFieldValueAsDateTime('X_ABRADate',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsDateTime('X_ABRADate'));
                                                                    mbonew.SetFieldValueAsString('X_PM_State','2020000101');
                                                                    mbonew.SetFieldValueAsFloat('X_quantity',mpocet);
                                                                    mbonew.save;
                                                                  //  NxShowSimpleMessage(NxFloatToIBStr(mpocet),nil);
                                                            finally
                                                                mbonew.free;
                                                            end;
                                        end else begin
                                                     TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_parent_ID','');
                                                     TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_parent2_id','');
                                                     TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_DE_NAZEV','');
                                                     TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_DEVENOLUX','');
                                                     TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_MX_NAZEV','');
                                                     TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_vychystano',0);
                                                     TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_PM_State','');
                                                     TBusRollSiteForm(mSite).CurrentObject.save ;
                                        end;

                                    end;
                               end;
                           finally
                               mr.free;
                           end;

    end else begin
        for x := 0 to mBookmark.Count- 1 do begin
                          mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(x));
                          ProgressSetPos(1+NxFloor(x/mBookmark.Count*99), inttostr(x) +' z '+inttostr(mBookmark.Count));

                             mr:=tstringlist.create;
                           try
                              msite.BaseObjectSpace.SQLSelect('select sum(quantity) from DocRowBatches where id=' + QuotedStr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsstring('X_EN_NAZEV')),mr);
                              if mr.count>0 then begin


                                    if NxIBStrToFloat(mr.Strings[0])<> TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsFloat('X_Quantity') then begin
                                        if TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsstring('X_EN_NAZEV') <>'' then begin

                                                      mpocet:=TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsFloat('X_Quantity')-NxIBStrToFloat(mr.Strings[0]);

                                                       TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_Quantity',(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsFloat('X_Quantity') - mpocet))   ;
                                                       TBusRollSiteForm(mSite).CurrentObject.save;

                                                       mbonew:=TBusRollSiteForm(mSite).BaseObjectSpace.CreateObject('45D1XVW5EY24JBXTOE01EHYRSG');

                                                            try
                                                            mbonew.new;
                                                                 mbonew.prefill;
                                                                    mbonew.SetFieldValueAsString('Code',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('Code'));
                                                                    mbonew.SetFieldValueAsString('Name',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('name'));
                                                                    mbonew.SetFieldValueAsString('X_firm_ID',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'));
                                                                    mbonew.SetFieldValueAsString('X_Storecard_ID',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID'));
                                                                    mbonew.SetFieldValueAsString('X_Batches',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'));

                                                                    mbonew.SetFieldValueAsDateTime('X_ABRADate',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsDateTime('X_ABRADate'));
                                                                    mbonew.SetFieldValueAsString('X_PM_State','2020000101');
                                                                    mbonew.SetFieldValueAsFloat('X_quantity',mpocet);
                                                                    mbonew.save;
                                                                    //NxShowSimpleMessage(NxFloatToIBStr(mpocet),nil);
                                                            finally
                                                                mbonew.free;
                                                            end;
                                        end else begin
                                                     TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_parent_ID','');
                                                     TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_parent2_id','');
                                                     TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_DE_NAZEV','');
                                                     TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_DEVENOLUX','');
                                                     TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_MX_NAZEV','');
                                                     TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_vychystano',0);
                                                     TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_PM_State','');
                                                     TBusRollSiteForm(mSite).CurrentObject.save ;
                                        end;

                                    end;
                               end;
                           finally
                               mr.free;
                           end;
        end;
        //**** korekce


      end;

ProgressDispose()   ;
end;








function FindStoreCardDL(msite:tSiteform;mTMPBO:TNxCustomBusinessObject;mquantity:double;index:integer):double;
 var
 i,x:integer;
 mtext:string;
   mB_Result:boolean;
   mi:integer;
   mr,mx:tstringlist;
   mVolne,mNaDokladu,mNaVratce:double;
   msave:Boolean;
   mQuantityTemp,mQuantityVratka,mQuantityDoc, mQuantityPomoc, mQuantitySource:double;
   mBoolean:boolean;
   maPocet:double;
begin
mr:=tstringlist.create;
try
    mQuantityPomoc:= mquantity;

                                                   mSite.BaseObjectSpace.SQLSelect('SELECT  SD.id||SD2.id||SD.id||SD.id||SD2.id||CAST(sd2.quantity AS VARCHAR(10)) '+
                                                                                         '  FROM  Storedocuments2 SD2 '+
                                                                                         '       join Storedocuments SD  ON sd.ID=sd2.parent_ID '+

                                                                                          '      join Firms F on f.id=sd.Firm_ID '+
                                                                                          '      WHERE SD.DocumentType=' + quotedstr('21') + ' and (F.ID=' +quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID')) + ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) ) and  (SD2.Storecard_ID = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID')) +')  '+
                                                                                          '      and (not exists (SELECT 1 FROM Docrowbatches where Parent_ID=SD2.ID )) ' +
                                                                                          '     order by sd.docdate$date desc ',mr) ;
                                      for i:=0 to mr.count-1 do begin
                                            if mShowDebug then NxShowSimpleMessage(mr.Strings[i],nil);

                                            mQuantityDoc:=NxIBStrToFloat(copy(mr.Strings[0],51,10));

                                             if mShowDebug then NxShowSimpleMessage(' Množství na zdrojovém pohybu šarže' + NxFloatToIBStr(mQuantityDoc),nil);
                                             if mShowDebug then NxShowSimpleMessage(' je potřeba vrátit pomoc k vrácení' + NxFloatToIBStr(mQuantityPomoc),nil);

                                                              if mQuantityPomoc>0  then begin

                                                                    mQuantityVratka:=0;
                                                                    try
                                                                          if index=0 then begin
                                                                          // ******** již vráceno

                                                                                        mx:=tstringlist.create;
                                                                                         try
                                                                                              // msite.BaseObjectSpace.SQLSelect('select sum(x.quantity) from IssuedCreditNotes2 x where x.RSource_ID=' + QuotedStr(copy(mr.Strings[i],11,10)),mx);
                                                                                              msite.BaseObjectSpace.SQLSelect('select sum(drb.quantity) from storedocuments2 SD2 left join storedocuments2 nSD2 on nsd2.RdocumentRow_ID=sd2.id left join docrowbatches DRB on drb.Parent_ID=nsd2.id '
                                                                                              + ' where sd2.id=' + QuotedStr(copy(mr.Strings[i],41,10))   + ' and drb.StoreBatch_ID=' + quotedstr(mTMPBO.GetFieldValueAsString('X_Batches')),mx);
                                                                                               if mx.count>0 then mQuantityVratka:=NxIBStrToFloat(mx.Strings[0]) else mQuantityVratka:=0;
                                                                                               if mShowDebug then nxShowSimpleMessage('z ' + copy(mr.Strings[i],51,10) + ' vráceno ' +  NxFloatToIBStr(mQuantityVratka),nil);

                                                                                         finally
                                                                                             mx.free;
                                                                                         end;
                                                                           end;
                                                                     finally

                                                                     end;
                                                                         //   ***** v temp již použito
                                                                         mx:=tstringlist.create;
                                                                         try
                                                                               msite.BaseObjectSpace.SQLSelect('select sum(x.X_vychystano) FROM DefRollData X WHERE X.CLSID = ' + QuotedStr('45D1XVW5EY24JBXTOE01EHYRSG') + ' AND x.X_DE_NAZEV=' +
                                                                                                               quotedstr(copy(mr.Strings[0],21,10)) ,mx);
                                                                                        if mx.count>0 then mQuantityTemp:=NxIBStrToFloat(mx.Strings[0]) else mQuantityTemp:=0;
                                                                                      if mShowDebug then nxShowSimpleMessage('z ' + copy(mr.Strings[0],51,10) + ' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp),nil);
                                                                         finally
                                                                             mx.free;
                                                                         end;



                                                                                     if mQuantityDoc-mQuantityVratka-mQuantityTemp>0 then begin    /// je možné čerpat
                                                                                                     //mTMPBO.SetFieldValueAsString('X_parent_ID',copy(mr.Strings[i],1,10));
                                                                                                     //mTMPBO.SetFieldValueAsString('X_parent2_id',copy(mr.Strings[i],11,10));
                                                                                                     if copy(mr.Strings[i],11,10)<> copy(mr.Strings[i],21,10) then
                                                                                                            mTMPBO.SetFieldValueAsString('X_DE_NAZEV',copy(mr.Strings[i],21,10));
                                                                                                            mTMPBO.SetFieldValueAsString('X_DEVENOLUX',copy(mr.Strings[i],31,10));
                                                                                                            mTMPBO.SetFieldValueAsString('X_MX_NAZEV',copy(mr.Strings[i],41,10));


                                                                                               if mQuantityPomoc>(mQuantityDoc-mQuantityVratka-mQuantityTemp) then begin
                                                                                                     mTMPBO.SetFieldValueAsFloat('X_vychystano',mQuantityDoc-mQuantityVratka-mQuantityTemp);

                                                                                                     if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                                           ' bude použito ' +  NxFloatToIBStr(mQuantityDoc-mQuantityVratka-mQuantityTemp) ,nil);
                                                                                                           mQuantityPomoc:=mQuantityPomoc-(mQuantityDoc-mQuantityVratka-mQuantityTemp);
                                                                                               end else begin
                                                                                                    mTMPBO.SetFieldValueAsFloat('X_vychystano',mQuantityPomoc);
                                                                                                      if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                                           ' bude použito ' +  NxFloatToIBStr(mQuantityPomoc) ,nil);
                                                                                                     mQuantityPomoc:=mQuantityPomoc-(mQuantityPomoc);
                                                                                               end;

                                                                                                mTMPBO.SetFieldValueAsString('X_PM_State','4060000101');
                                                                                                if index=0 then mTMPBO.SetFieldValueAsString('X_CLSID','050I5SAOS3DL3ACU03KIU0CLP4');

                                                                                                mTMPBO.save;

                                                                                     end else begin
                                                                                           if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                                           ' nelze použít ' ,nil);
                                                                                                           mTMPBO.save;
                                                                                     end;
                                                              end;


                                      end;

                                        result:=mQuantityPomoc;
                              finally

                                 mr.free;
                              end;
end;

function FindStoreCardFV(msite:tSiteform;mTMPBO:TNxCustomBusinessObject;mquantity:double;index:integer):double;
 var
 i,x:integer;
 mtext:string;
   mB_Result:boolean;
   mi:integer;
   mr,mx:tstringlist;
   mVolne,mNaDokladu,mNaVratce:double;
   msave:Boolean;
   mQuantityTemp,mQuantityVratka,mQuantityDoc, mQuantityPomoc, mQuantitySource:double;
   mBoolean:boolean;
   maPocet:double;
begin
mr:=tstringlist.create;
try
    mQuantityPomoc:= mquantity;

                                                                            mSite.BaseObjectSpace.SQLSelect('SELECT  ii.id||ii2.id||ii2.id||SD.id||SD2.id||CAST(ii2.quantity AS VARCHAR(10)) '+
                                                                                         '  FROM  Storedocuments2 SD2 '+
                                                                                         '       join Storedocuments SD  ON sd.ID=sd2.parent_ID '+
                                                                                          '      left join IssuedInvoices2 ii2  on ii2.Providerow_ID=sd2.id '+
                                                                                          '      join IssuedInvoices ii  ON ii2.Parent_ID=ii.ID '+
                                                                                          '      join Firms F on f.id=ii.Firm_ID '+
                                                                                          '      WHERE SD.DocumentType=' + quotedstr('21') + ' and (F.ID=' +quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID')) + ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) ) and  (SD2.Storecard_ID = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID')) +')  '+
                                                                                          '      and (not exists (SELECT 1 FROM Docrowbatches where Parent_ID=SD2.ID )) '
                                                                                          + '     order by ii.docdate$date desc '
                                                                                          ,mr) ;
                                      for i:=0 to mr.count-1 do begin
                                            if mShowDebug then NxShowSimpleMessage(mr.Strings[i],nil);

                                            mQuantityDoc:=NxIBStrToFloat(copy(mr.Strings[0],51,10));

                                             if mShowDebug then NxShowSimpleMessage(' Množství na zdrojovém pohybu šarže' + NxFloatToIBStr(mQuantityDoc),nil);
                                             if mShowDebug then NxShowSimpleMessage(' je potřeba vrátit pomoc k vrácení' + NxFloatToIBStr(mQuantityPomoc),nil);

                                                              if mQuantityPomoc>0  then begin

                                                                    mQuantityVratka:=0;
                                                                    try
                                                                          if index=0 then begin
                                                                          // ******** již vráceno

                                                                                        mx:=tstringlist.create;
                                                                                         try

                                                                                              msite.BaseObjectSpace.SQLSelect('select sum(nsd2.quantity)  from storedocuments2 SD2 left join storedocuments2 nSD2 on nsd2.RdocumentRow_ID=sd2.id left join docrowbatches DRB on drb.Parent_ID=nsd2.id '
                                                                                              + ' where sd2.id=' + QuotedStr(copy(mr.Strings[i],41,10)) ,mx);
                                                                                               if mx.count>0 then mQuantityVratka:=NxIBStrToFloat(mx.Strings[0]) else mQuantityVratka:=0;
                                                                                               if mShowDebug then nxShowSimpleMessage('z ' + copy(mr.Strings[i],51,10) + ' vráceno ' +  NxFloatToIBStr(mQuantityVratka),nil);

                                                                                         finally
                                                                                             mx.free;
                                                                                         end;
                                                                           end;
                                                                     finally

                                                                     end;
                                                                         //   ***** v temp již použito
                                                                         mx:=tstringlist.create;
                                                                         try
                                                                               msite.BaseObjectSpace.SQLSelect('select sum(x.X_vychystano) FROM DefRollData X WHERE X.CLSID = ' + QuotedStr('45D1XVW5EY24JBXTOE01EHYRSG') + ' AND x.X_DE_NAZEV=' +
                                                                                                               quotedstr(copy(mr.Strings[0],21,10)) ,mx);
                                                                                        if mx.count>0 then mQuantityTemp:=NxIBStrToFloat(mx.Strings[0]) else mQuantityTemp:=0;
                                                                                      if mShowDebug then nxShowSimpleMessage('z ' + copy(mr.Strings[0],51,10) + ' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp),nil);
                                                                         finally
                                                                             mx.free;
                                                                         end;



                                                                                     if mQuantityDoc-mQuantityVratka-mQuantityTemp>0 then begin    /// je možné čerpat
                                                                                                     mTMPBO.SetFieldValueAsString('X_parent_ID',copy(mr.Strings[i],1,10));
                                                                                                     mTMPBO.SetFieldValueAsString('X_parent2_id',copy(mr.Strings[i],11,10));





                                                                                                     if copy(mr.Strings[i],11,10)<> copy(mr.Strings[i],21,10) then
                                                                                                            mTMPBO.SetFieldValueAsString('X_DE_NAZEV',copy(mr.Strings[i],21,10));
                                                                                                            mTMPBO.SetFieldValueAsString('X_DEVENOLUX',copy(mr.Strings[i],31,10));
                                                                                                            mTMPBO.SetFieldValueAsString('X_MX_NAZEV',copy(mr.Strings[i],41,10));


                                                                                               if mQuantityPomoc>(mQuantityDoc-mQuantityVratka-mQuantityTemp) then begin
                                                                                                     mTMPBO.SetFieldValueAsFloat('X_vychystano',mQuantityDoc-mQuantityVratka-mQuantityTemp);

                                                                                                     if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                                           ' bude použito ' +  NxFloatToIBStr(mQuantityDoc-mQuantityVratka-mQuantityTemp) ,nil);
                                                                                                           mQuantityPomoc:=mQuantityPomoc-(mQuantityDoc-mQuantityVratka-mQuantityTemp);
                                                                                               end else begin
                                                                                                    mTMPBO.SetFieldValueAsFloat('X_vychystano',mQuantityPomoc);
                                                                                                      if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                                           ' bude použito ' +  NxFloatToIBStr(mQuantityPomoc) ,nil);
                                                                                                     mQuantityPomoc:=mQuantityPomoc-(mQuantityPomoc);
                                                                                               end;

                                                                                                mTMPBO.SetFieldValueAsString('X_PM_State','2050000101');
                                                                                                if index=0 then mTMPBO.SetFieldValueAsString('X_CLSID','O3BDOKTWEFD13ACM03KIU0CLP4');

                                                                                                mTMPBO.save;

                                                                                     end else begin
                                                                                           if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                                           ' nelze použít ' ,nil);
                                                                                                           mTMPBO.save;
                                                                                     end;
                                                              end;


                                      end;

                                        result:=mQuantityPomoc;
                              finally

                                 mr.free;
                              end;
end;




























function FindStoreBatchDL(msite:tSiteform;mTMPBO:TNxCustomBusinessObject;mquantity:double;index:integer):double;
 var
 i,x:integer;
 mtext:string;
   mB_Result:boolean;
   mi:integer;
   mr,mx:tstringlist;
   mVolne,mNaDokladu,mNaVratce:double;
   msave:Boolean;
   mQuantityTemp,mQuantityVratka,mQuantityDoc, mQuantityPomoc, mQuantitySource:double;
   mBoolean:boolean;
   maPocet:double;
begin
mr:=tstringlist.create;
try
    mQuantityPomoc:=0;
    mQuantityPomoc:= mquantity;

                                   mTMPBO.ObjectSpace.SQLSelect('select ii2.parent_ID,ii2.Parent_id,sd.id,sd2.id,drb.id,DRB.Quantity-DRBn.Quantity'
                                      +' from docrowbatches DRB'
                                      +' join storedocuments2 sd2 on sd2.id=drb.parent_ID'
                                      + ' join storedocuments sd on sd.id=Sd2.parent_ID'
                                      +' join Firms F on f.id=ii.Firm_ID '
                                      + ' left join storedocuments2 sd2x on  sd2x.RDocumentRow_ID=sd2.id'
                                      + ' left join docrowbatches DRBn on sd2x.id=drbn.parent_ID and drb.StoreBatch_ID=drbn.StoreBatch_ID'
                                      + ' left join issuedinvoices2 ii2 on sd2.id=ii2.Providerow_ID'
                                      + ' where'
                                      +' (F.ID='+quotedstr(mTMPBO.GetFieldValueAsString('X_Firm_ID'))+
                                                                                    ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(mTMPBO.GetFieldValueAsString('X_Firm_ID'))+')) )'
                                      + ' and drb.StoreBatch_ID='+ quotedstr(mTMPBO.GetFieldValueAsString('X_Batches'))
                                      + ' and sd.documenttype='+ quotedstr('21')
                                      + ' and exists (select 1 from storedocuments2 sd2x left join docrowbatches DRBn on sd2x.id=drbn.parent_ID and drb.StoreBatch_ID=drbn.StoreBatch_ID where sd2x.RDocumentRow_ID=sd2.id)'
                               +' union '
                                     +' select ii2.parent_ID,ii2.Parent_id,sd.id,sd2.id,drb.id,DRB.Quantity-0'
                                     +'  from docrowbatches DRB '
                                     +'  join storedocuments2 sd2 on sd2.id=drb.parent_ID'
                                     +'  join storedocuments sd on sd.id=Sd2.parent_ID'
                                     +' join Firms F on f.id=ii.Firm_ID '
                                     +'  left join issuedinvoices2 ii2 on sd2.id=ii2.Providerow_ID'
                                     +'  where '
                                     +' (F.ID='+quotedstr(mTMPBO.GetFieldValueAsString('X_Firm_ID'))+
                                                                                    ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(mTMPBO.GetFieldValueAsString('X_Firm_ID'))+')) )'
                                      +' and not exists (select 1 from storedocuments2 sd2x left join docrowbatches DRBn on sd2x.id=drbn.parent_ID and drb.StoreBatch_ID=drbn.StoreBatch_ID where sd2x.RDocumentRow_ID=sd2.id)'
                                     +' and  drb.StoreBatch_ID='+ quotedstr(mTMPBO.GetFieldValueAsString('X_Batches'))
                                     +'   and sd.documenttype='+ quotedstr('21')
                                     ,mr) ;

                                      for i:=0 to mr.count-1 do begin
                                            if mShowDebug then NxShowSimpleMessage(mr.Strings[i],nil);

                                            mQuantityDoc:=NxIBStrToFloat(copy(mr.Strings[0],51,10));

                                             if mShowDebug then NxShowSimpleMessage(' Množství na zdrojovém pohybu šarže' + NxFloatToIBStr(mQuantityDoc),nil);
                                             if mShowDebug then NxShowSimpleMessage(' je potřeba vrátit pomoc k vrácení' + NxFloatToIBStr(mQuantityPomoc),nil);

                                                              if mQuantityPomoc>0  then begin

                                                                    mQuantityVratka:=0;
                                                                    try
                                                                          if index=0 then begin
                                                                          // ******** již vráceno

                                                                                        mx:=tstringlist.create;
                                                                                         try
                                                                                              // msite.BaseObjectSpace.SQLSelect('select sum(x.quantity) from IssuedCreditNotes2 x where x.RSource_ID=' + QuotedStr(copy(mr.Strings[i],11,10)),mx);
                                                                                              msite.BaseObjectSpace.SQLSelect('select sum(drb.quantity) from storedocuments2 SD2 left join storedocuments2 nSD2 on nsd2.RdocumentRow_ID=sd2.id left join docrowbatches DRB on drb.Parent_ID=nsd2.id '
                                                                                              + ' where sd2.id=' + QuotedStr(copy(mr.Strings[i],41,10))   + ' and drb.StoreBatch_ID=' + quotedstr(mTMPBO.GetFieldValueAsString('X_Batches')),mx);
                                                                                               if mx.count>0 then mQuantityVratka:=NxIBStrToFloat(mx.Strings[0]) else mQuantityVratka:=0;
                                                                                               if mShowDebug then nxShowSimpleMessage('z ' + copy(mr.Strings[i],51,10) + ' vráceno ' +  NxFloatToIBStr(mQuantityVratka),nil);

                                                                                         finally
                                                                                             mx.free;
                                                                                         end;
                                                                           end;
                                                                     finally

                                                                     end;
                                                                         //   ***** v temp již použito
                                                                         mx:=tstringlist.create;
                                                                         try
                                                                               msite.BaseObjectSpace.SQLSelect('select sum(x.X_vychystano) FROM DefRollData X WHERE X.CLSID = ' + QuotedStr('45D1XVW5EY24JBXTOE01EHYRSG') + ' AND x.X_DE_NAZEV=' +
                                                                                                               quotedstr(copy(mr.Strings[0],21,10)) ,mx);
                                                                                        if mx.count>0 then mQuantityTemp:=NxIBStrToFloat(mx.Strings[0]) else mQuantityTemp:=0;
                                                                                      if mShowDebug then nxShowSimpleMessage('z ' + copy(mr.Strings[0],51,10) + ' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp),nil);
                                                                         finally
                                                                             mx.free;
                                                                         end;



                                                                                     if mQuantityDoc-mQuantityVratka-mQuantityTemp>0 then begin    /// je možné čerpat
                                                                                                     //mTMPBO.SetFieldValueAsString('X_parent_ID',copy(mr.Strings[i],1,10));
                                                                                                     //mTMPBO.SetFieldValueAsString('X_parent2_id',copy(mr.Strings[i],11,10));
                                                                                                     if copy(mr.Strings[i],11,10)<> copy(mr.Strings[i],21,10) then begin
                                                                                                            mTMPBO.SetFieldValueAsString('X_DE_NAZEV',copy(mr.Strings[i],21,10));
                                                                                                            mTMPBO.SetFieldValueAsString('X_DEVENOLUX',copy(mr.Strings[i],31,10));
                                                                                                            mTMPBO.SetFieldValueAsString('X_MX_NAZEV',copy(mr.Strings[i],41,10));
                                                                                                      end;

                                                                                               if mQuantityPomoc>(mQuantityDoc-mQuantityVratka-mQuantityTemp) then begin
                                                                                                     mTMPBO.SetFieldValueAsFloat('X_vychystano',mQuantityDoc-mQuantityVratka-mQuantityTemp);

                                                                                                     if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                                           ' bude použito ' +  NxFloatToIBStr(mQuantityDoc-mQuantityVratka-mQuantityTemp) ,nil);
                                                                                                           mQuantityPomoc:=mQuantityPomoc-(mQuantityDoc-mQuantityVratka-mQuantityTemp);
                                                                                               end else begin
                                                                                                    mTMPBO.SetFieldValueAsFloat('X_vychystano',mQuantityPomoc);
                                                                                                      if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                                           ' bude použito ' +  NxFloatToIBStr(mQuantityPomoc) ,nil);
                                                                                                     mQuantityPomoc:=mQuantityPomoc-(mQuantityPomoc);
                                                                                               end;

                                                                                                mTMPBO.SetFieldValueAsString('X_PM_State','3060000101');
                                                                                                if index=0 then mTMPBO.SetFieldValueAsString('X_CLSID','050I5SAOS3DL3ACU03KIU0CLP4');

                                                                                                mTMPBO.save;

                                                                                     end else begin
                                                                                           if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                                           ' nelze použít ' ,nil);
                                                                                                           mTMPBO.save;
                                                                                     end;
                                                              end;


                                      end;

                                        result:=mQuantityPomoc;
                              finally

                                 mr.free;
                              end;
                              result:=mQuantityPomoc;
end;

function FindStoreBatchFV(msite:tSiteform;mTMPBO:TNxCustomBusinessObject;mquantity:double;index:integer):double;
 var
 i,x:integer;
 mtext:string;
   mB_Result:boolean;
   mi:integer;
   mr,mx:tstringlist;
   mVolne,mNaDokladu,mNaVratce:double;
   msave:Boolean;
   mQuantityTemp,mQuantityVratka,mQuantityDoc, mQuantityPomoc, mQuantitySource:double;
   mBoolean:boolean;
   maPocet:double;
   mbonew:TNxCustomBusinessObject;
begin
mr:=tstringlist.create;
try
    mQuantityPomoc:=0;
    mQuantityPomoc:= mquantity;
        if index=0 then begin

             mTMPBO.ObjectSpace.SQLSelect('select ii2.parent_ID,ii2.Parent_id,sd.id,sd2.id,drb.id,(DRB.Quantity-DRBn.Quantity)'
                                      +' from docrowbatches DRB'
                                      +' join storedocuments2 sd2 on sd2.id=drb.parent_ID'
                                      + ' join storedocuments sd on sd.id=Sd2.parent_ID'
                                      +' join Firms F on f.id=sd.Firm_ID '
                                      + ' left join storedocuments2 sd2x on  sd2x.RDocumentRow_ID=sd2.id'
                                      + ' left join docrowbatches DRBn on sd2x.id=drbn.parent_ID and drb.StoreBatch_ID=drbn.StoreBatch_ID'
                                      + ' left join issuedinvoices2 ii2 on sd2.id=ii2.Providerow_ID'
                                      + ' where'
                                      +' (F.ID='+quotedstr(mTMPBO.GetFieldValueAsString('X_Firm_ID'))+
                                                                                    ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(mTMPBO.GetFieldValueAsString('X_Firm_ID'))+')) )'
                                      + ' and drb.StoreBatch_ID='+ quotedstr(mTMPBO.GetFieldValueAsString('X_Batches'))
                                      + ' and sd.documenttype='+ quotedstr('21')
                                      + ' and exists (select 1 from storedocuments2 sd2x left join docrowbatches DRBn on sd2x.id=drbn.parent_ID and drb.StoreBatch_ID=drbn.StoreBatch_ID where sd2x.RDocumentRow_ID=sd2.id)'
                               +' union '
                                     +' select ii2.parent_ID,ii2.Parent_id,sd.id,sd2.id,drb.id,(DRB.Quantity-0)'
                                     +'  from docrowbatches DRB '
                                     +'  join storedocuments2 sd2 on sd2.id=drb.parent_ID'
                                     +'  join storedocuments sd on sd.id=Sd2.parent_ID'
                                     +' join Firms F on f.id=sd.Firm_ID '
                                     +'  left join issuedinvoices2 ii2 on sd2.id=ii2.Providerow_ID'
                                     +'  where '
                                     +' (F.ID='+quotedstr(mTMPBO.GetFieldValueAsString('X_Firm_ID'))+
                                                                                    ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(mTMPBO.GetFieldValueAsString('X_Firm_ID'))+')) )'
                                      +' and not exists (select 1 from storedocuments2 sd2x left join docrowbatches DRBn on sd2x.id=drbn.parent_ID and drb.StoreBatch_ID=drbn.StoreBatch_ID where sd2x.RDocumentRow_ID=sd2.id)'
                                     +' and  drb.StoreBatch_ID='+ quotedstr(mTMPBO.GetFieldValueAsString('X_Batches'))
                                     +'   and sd.documenttype='+ quotedstr('21')
                                     ,mr) ;


    end;
    if index=2 then begin
         mTMPBO.ObjectSpace.SQLSelect('select sd.id as g,sd2.id as h,sd.id,sd2.id,drb.id,(DRB.Quantity-DRBn.Quantity)'
                                      +' from docrowbatches DRB'
                                      +' join storedocuments2 sd2 on sd2.id=drb.parent_ID'
                                      + ' join storedocuments sd on sd.id=Sd2.parent_ID'
                                      +' join Firms F on f.id=sd.Firm_ID '
                                      //+ ' left join StoreSubCards ssc on ssc.Storecard_ID=sd2.Storecard_ID and ssc.Store_ID=sd2.Store_ID'
                                      + ' left join storedocuments2 sd2x on  sd2x.RDocumentRow_ID=sd2.id'

                                      + ' left join docrowbatches DRBn on sd2x.id=drbn.parent_ID and drb.StoreBatch_ID=drbn.StoreBatch_ID'
                                      //+ ' left join receivedinvoices2 ii2 on sd2.id=ii2.Providerow_ID'
                                      + ' where'
                                      +' (F.ID='+quotedstr(mTMPBO.GetFieldValueAsString('X_Firm_ID'))+
                                                                                    ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(mTMPBO.GetFieldValueAsString('X_Firm_ID'))+')) )'
                                      + ' and drb.StoreBatch_ID='+ quotedstr(mTMPBO.GetFieldValueAsString('X_Batches'))
                                      + ' and sd.documenttype='+ quotedstr('20')
                                      //+ ' and ssc.quantity>0 '
                                      + ' and exists (select 1 from storedocuments2 sd2x left join docrowbatches DRBn on sd2x.id=drbn.parent_ID and drb.StoreBatch_ID=drbn.StoreBatch_ID where sd2x.RDocumentRow_ID=sd2.id)'
                               +' union '
                                     +' select sd.id as g,sd2.id as h,sd.id,sd2.id,drb.id,(DRB.Quantity)'
                                     +'  from docrowbatches DRB '
                                     +'  join storedocuments2 sd2 on sd2.id=drb.parent_ID'
                                     +'  join storedocuments sd on sd.id=Sd2.parent_ID'
                                     +' join Firms F on f.id=sd.Firm_ID '
                                     //+ ' left join StoreSubCards ssc on ssc.Storecard_ID=sd2.Storecard_ID and ssc.Store_ID=sd2.Store_ID'
                                     //+'  left join receivedinvoices2 ii2 on sd2.id=ii2.Providerow_ID'
                                     +'  where '
                                     +' (F.ID='+quotedstr(mTMPBO.GetFieldValueAsString('X_Firm_ID'))+
                                                                                    ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(mTMPBO.GetFieldValueAsString('X_Firm_ID'))+')) )'
                                      +' and not exists (select 1 from storedocuments2 sd2x left join docrowbatches DRBn on sd2x.id=drbn.parent_ID and drb.StoreBatch_ID=drbn.StoreBatch_ID where sd2x.RDocumentRow_ID=sd2.id)'
                                     +' and  drb.StoreBatch_ID='+ quotedstr(mTMPBO.GetFieldValueAsString('X_Batches'))
                                     +'   and sd.documenttype='+ quotedstr('20')
                                     //+ ' and ssc.quantity>0 '
                                     ,mr) ;


    end;




                                           //  NxShowSimpleMessage(copy(mr.Strings[i],1,10),nil);
                                           //  NxShowSimpleMessage(copy(mr.Strings[i],12,10),nil);
                                           //  NxShowSimpleMessage(copy(mr.Strings[i],23,10),nil);
                                           //  NxShowSimpleMessage(copy(mr.Strings[i],34,10),nil);
                                            // NxShowSimpleMessage(copy(mr.Strings[i],45,10),nil);
                                            // NxShowSimpleMessage(copy(mr.Strings[i],56,10),nil);


                                      for i:=0 to mr.count-1 do begin
                                            if mShowDebug then NxShowSimpleMessage(mr.Strings[i],nil);

                                            mQuantityDoc:=NxIBStrToFloat(copy(mr.Strings[i],56,10));

                                             if mShowDebug then NxShowSimpleMessage(' Množství na zdrojovém pohybu šarže' + NxFloatToIBStr(mQuantityDoc),nil);
                                             if mShowDebug then NxShowSimpleMessage(' je potřeba vrátit pomoc k vrácení' + NxFloatToIBStr(mQuantityPomoc),nil);

                                                              if mQuantityPomoc>0  then begin

                                                                    mQuantityVratka:=0;

                                                                         //   ***** v temp již použito
                                                                         mQuantityTemp:=0;
                                                                         mx:=tstringlist.create;
                                                                         try
                                                                               msite.BaseObjectSpace.SQLSelect('select sum(x.X_vychystano) FROM DefRollData X WHERE X.CLSID = ' + QuotedStr('45D1XVW5EY24JBXTOE01EHYRSG') + ' AND x.X_DE_NAZEV=' +
                                                                                                               quotedstr(copy(mr.Strings[0],45,10)) + ' and x.hidden=' + quotedstr('N') ,mx);
                                                                                        if mx.count>0 then mQuantityTemp:=NxIBStrToFloat(mx.Strings[0]) else mQuantityTemp:=0;
                                                                                      if mShowDebug then nxShowSimpleMessage('z ' + copy(mr.Strings[0],56,10) + ' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp),nil);
                                                                         finally
                                                                             mx.free;
                                                                         end;



                                                                                     if mQuantityDoc-mQuantityVratka-mQuantityTemp>0 then begin    /// je možné čerpat


                                                                                               if mQuantityPomoc>(mQuantityDoc-mQuantityVratka-mQuantityTemp) then begin
                                                                                                     mTMPBO.SetFieldValueAsFloat('X_vychystano',mQuantityDoc-mQuantityVratka-mQuantityTemp);

                                                                                                     if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                                           ' bude použito ' +  NxFloatToIBStr(mQuantityDoc-mQuantityVratka-mQuantityTemp) ,nil);

                                                                                                           mbonew:=TBusRollSiteForm(mSite).BaseObjectSpace.CreateObject('45D1XVW5EY24JBXTOE01EHYRSG');
                                                                                                                         mbonew.new;
                                                                                                                         mbonew.prefill;
                                                                                                                            mbonew.SetFieldValueAsString('Code',mTMPBO.GetFieldValueAsString('Code'));
                                                                                                                                                                    mbonew.SetFieldValueAsString('X_Parent2_ID',copy(mr.Strings[i],12,10));
                                                                                                                                                                    mbonew.SetFieldValueAsString('X_Parent_ID',copy(mr.Strings[i],1,10));

                                                                                                                                                                    mbonew.SetFieldValueAsString('X_DEVENOLUX',copy(mr.Strings[i],1,10));
                                                                                                                                                                    mbonew.SetFieldValueAsString('X_MX_NAZEV',copy(mr.Strings[i],12,10));
                                                                                                                                                                    mbonew.SetFieldValueAsString('X_DE_NAZEV',copy(mr.Strings[i],45,10));
                                                                                                                                                                    mbonew.SetFieldValueAsFloat('X_Quantity',mQuantityDoc-mQuantityVratka-mQuantityTemp);
                                                                                                                                                                    mbonew.SetFieldValueAsString('Name',mTMPBO.GetFieldValueAsString('name'));
                                                                                                                                                                    mbonew.SetFieldValueAsString('X_firm_ID',mTMPBO.GetFieldValueAsString('X_Firm_ID'));
                                                                                                                                                                    mbonew.SetFieldValueAsString('X_Storecard_ID',mTMPBO.GetFieldValueAsString('X_Storecard_ID'));
                                                                                                                                                                    mbonew.SetFieldValueAsString('X_Batches',mTMPBO.GetFieldValueAsString('X_Batches'));
                                                                                                                                                                    mbonew.SetFieldValueAsFloat('X_quantity',mQuantityDoc-mQuantityVratka-mQuantityTemp);
                                                                                                                                                                    mbonew.SetFieldValueAsDateTime('X_ABRADate',mTMPBO.GetFieldValueAsDateTime('X_ABRADate'));
                                                                                                                                                                    mbonew.SetFieldValueAsFloat('X_vychystano',mQuantityDoc-mQuantityVratka-mQuantityTemp);
                                                                                                                                                                    mbonew.SetFieldValueAsString('X_PM_State','1050000101');

                                                                                                                                                                    //mTMPBO.SetFieldValueAsString('X_PM_State','2020000101');
                                                                                                                                   mbonew.save;
                                                                                                                                  mQuantityPomoc:=mQuantityPomoc-(mQuantityDoc-mQuantityVratka-mQuantityTemp);
                                                                                                                                    mTMPBO.SetFieldValueAsFloat('X_Quantity',mQuantityPomoc);
                                                                                                                                    mTMPBO.SetFieldValueAsFloat('X_vychystano',0);
                                                                                                                                    mbonew.SetFieldValueAsString('X_Parent2_ID','');
                                                                                                                                    mbonew.SetFieldValueAsString('X_Parent_ID','');

                                                                                                                                    mbonew.SetFieldValueAsString('X_DEVENOLUX','');
                                                                                                                                    mbonew.SetFieldValueAsString('X_MX_NAZEV','');
                                                                                                                                    mbonew.SetFieldValueAsString('X_DE_NAZEV','');
                                                                                                                                    mTMPBO.SetFieldValueAsString('X_PM_State','2020000101');
                                                                                                                                    mTMPBO.save;
                                                                                                                                    //  NxShowSimpleMessage(copy(mr.Strings[i],1,10),nil);
                                           //  NxShowSimpleMessage(copy(mr.Strings[i],12,10),nil);
                                           //  NxShowSimpleMessage(copy(mr.Strings[i],23,10),nil);
                                           //  NxShowSimpleMessage(copy(mr.Strings[i],34,10),nil);
                                            // NxShowSimpleMessage(copy(mr.Strings[i],45,10),nil);
                                            // NxShowSimpleMessage(copy(mr.Strings[i],56,10),nil);



                                                                                               end else begin
                                                                                                          mTMPBO.SetFieldValueAsString('X_Parent2_ID',copy(mr.Strings[i],12,10));
                                                                                                          mTMPBO.SetFieldValueAsString('X_Parent_ID',copy(mr.Strings[i],1,10));
                                                                                                          mTMPBO.SetFieldValueAsString('X_Devenolux',copy(mr.Strings[i],1,10));   // skladový doklad

                                                                                                          mTMPBO.SetFieldValueAsString('X_DEVENOLUX',copy(mr.Strings[i],1,10));
                                                                                                          mbonew.SetFieldValueAsString('X_MX_NAZEV',copy(mr.Strings[i],12,10));
                                                                                                          mTMPBO.SetFieldValueAsString('X_DE_NAZEV',copy(mr.Strings[i],45,10));
                                                                                                          mTMPBO.SetFieldValueAsFloat('X_Quantity',mQuantityPomoc);
                                                                                                          mTMPBO.SetFieldValueAsString('X_firm_ID',mTMPBO.GetFieldValueAsString('X_Firm_ID'));
                                                                                                          mTMPBO.SetFieldValueAsFloat('X_vychystano',mQuantityDoc-mQuantityVratka-mQuantityTemp);
                                                                                                          mTMPBO.SetFieldValueAsString('X_PM_State','1050000101');




                                                                                                    mTMPBO.SetFieldValueAsFloat('X_vychystano',mQuantityPomoc);
                                                                                                      if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                                           ' bude použito ' +  NxFloatToIBStr(mQuantityPomoc) ,nil);
                                                                                                     mQuantityPomoc:=mQuantityPomoc-(mQuantityPomoc);
                                                                                                     mTMPBO.save;
                                                                                               end;


                                                                                               // if index=0 then mTMPBO.SetFieldValueAsString('X_CLSID','O3BDOKTWEFD13ACM03KIU0CLP4');




                                                                                     end else begin
                                                                                           if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                                           ' nelze použít ' ,nil);

                                                                                     end;
                                                              end;


                                      end;
                                       // mTMPBO.SetFieldValueAsFloat('X_Quantity',mQuantityPomoc);
                                       // mTMPBO.save;
                                        result:=mQuantityPomoc;
                              finally

                                 mr.free;
                              end;
                              result:=mQuantityPomoc;
end;









procedure Dobropis(Sender: TAction; Index: integer);
var
 mbo:TNxCustomBusinessObject;
 mSite: TSiteForm;
 mDBGrid : TDBGrid;
 mTabList: TTabSheet;
 x,i:integer;
   mForm: TSiteForm;
   mtext:string;
   mB_Result:boolean;
   mi:integer;
   mr,mx,mpomoclist:tstringlist;
   mVolne,mNaDokladu,mNaVratce,mquantity:double;
   mbonew:TNxCustomBusinessObject;
   mImportMan: TNxDocumentImportManager;
  mOS: TNxCustomObjectSpace;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  mCollRows: TNxCustomBusinessMonikerCollection;
  xx,xxx: integer;
  mList: TStringList;
  mRow: TNxCustomBusinessObject;

  mValidateList:tstringlist;
  mRowsOutput:TNxCustomBusinessMonikerCollection;
  msave,mFind:boolean;

  mMonBatches:TNxCustomBusinessMonikerCollection;
  mSelectedRows:TStrings;
mListError:tstringlist;
  mpocetdokladu:integer;
  mListNoBatches:tstringlist;
   mstringlist,mxlist,mxxx:tstringlist;
  mnote:string;
  mSTR:string;
  mFaktura:tstringlist;
  msearch:Boolean;
begin
   mSite := NxFindSiteForm(Sender);
    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');
    mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu
    mFaktura:=TStringList.create;




    //mB_Result:=InputQuery('Zadaj parametry', 'Změna ', mtext);
    ProgressInit(msite, 'Načtení souboru ' + '', 100);

                      if mBookmark.count=0 then begin



                      end else begin
                           for x := 0 to mBookmark.Count- 1 do begin
                                            mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(x));
                                            ProgressSetPos(1+NxFloor(x/mBookmark.Count*99), inttostr(x) +' z '+inttostr(mBookmark.Count));
                                            //if x=0 then begin
                                                  //mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader'); // musi se z nejake hlavicky prebirat hlavickova data

                                                   msearch:=false;
                                                                                 for i:=0 to mFaktura.count-1 do begin
                                                                                        if copy(mFaktura.strings[i],1,10)=TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Parent_ID') then msearch:=true;
                                                                                 end;
                                                                                 if not msearch then begin

                                                                                       mFaktura.add(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Parent_ID') + NxFloatToIBStr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsDateTime('X_ABRADate')));

                                                                                 end;






//                                                  mParam.AsString := TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Parent_ID');
                                            //end;

                           end;
                      end;

                  ProgressDispose()   ;







    mFaktura.sort;
         for x := 0 to mFaktura.Count- 1 do begin

                          mInputParams := TNxParameters.Create;
                          mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                              mParam.AsString := '2781000101';
                          mParam := mInputParams.GetOrCreateParam(dtString, 'StoreDocQueue_ID');
                              mParam.AsString := 'PA10000101';
                          mParam := mInputParams.GetOrCreateParam(dtBoolean, 'DoNotImportRowTypeText');
                              mParam.AsBoolean := True;
                          mParam := mInputParams.GetOrCreateParam(dtBoolean, 'DoNotImportChargesSerialNumbers');
                              mParam.AsBoolean := True;
                         // mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader'); // musi se z nejake hlavicky prebirat hlavickova data
                        //      mParam.AsString := copy(mFaktura.strings[x],1,10);


                      mImportMan := NxCreateDocumentImportManager(TBusRollSiteForm(mSite).BaseObjectSpace, 'O3BDOKTWEFD13ACM03KIU0CLP4', 'W402MSU3BBDL3ACR03KIU0CLP4');
                      try
                         mImportMan.AddInputDocument(copy(mFaktura.strings[x],1,10));
                                   mImportMan.LoadParams(mInputParams);
                                   //mImportMan.AddInputDocument(copy(mFaktura.strings[x],1,10));
                                   mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader'); // musi se z nejake hlavicky prebirat hlavickova data
                                   mParam.AsString := copy(mFaktura.strings[x],1,10);

                                                                        mImportMan.Execute;
                                                                       // mImportMan.CheckOutputDocument;




                                                               mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID','2781000101');
                                                               mImportMan.OutputDocument.SetFieldValueAsDateTime('DocDate$Date', TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsDateTime('X_ABRADate'));
                                                               mImportMan.OutputDocument.SetFieldValueAsInteger('Acknowledge',1) ;
                                                               mImportMan.OutputDocument.SetFieldValueAsString('ReasonDescription','Reklamace' + FormatDateTime('YYYY/MM',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsDateTime('X_ABRADate')));
                                                               mImportMan.OutputDocument.SetFieldValueAsString('Description','Reklamace' + FormatDateTime('YYYY/MM',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsDateTime('X_ABRADate')));

                                                               mImportMan.OutputDocument.SetFieldValueAsString('IntrastatDeliveryTerm_ID','3001000000')  ;
                                                               mImportMan.OutputDocument.SetFieldValueAsString('IntrastatTransportationType_ID','4000000000')  ;
                                                               mImportMan.OutputDocument.SetFieldValueAsString('IntrastatTransactionType_ID','6001000000')  ;


//
                                                                       mRowsOutput := mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));

                                                                       for i:=0 to mRowsOutput.count-1 do begin
                                                                           // if mRowsOutput.BusinessObject[i].GetFieldValueAsString('ProvideRowDisplayName')='Bez čísla' then begin
                                                                                  mRowsOutput.BusinessObject[i].MarkForDelete;
                                                                           // end;
                                                                       end;





                                                                       mImportMan.OutputDocument.ClearValidateErrors;
                                                                                      if false then begin // Not mImportMan.OutputDocument.Validate() then begin
                                                                                            mValidateList := TStringList.Create;
                                                                                            try
                                                                                               mImportMan.OutputDocument.GetValidateErrors(mValidateList);
                                                                                               mText := mValidateList.Text;
                                                                                               NxToken(mText, '=');
                                                                                               MessageDlg('Automaticky vytvořendoklad nelze uložit z těchto důvodů:' + #13#10 + mText,

                                                                                               mtWarning, [mbOK], 0);
                                                                                             finally
                                                                                               mValidateList.Free;
                                                                                             end;
                                                                                             //NxShowSimpleMessage('Chyba',nil);
                                                                                             TDynSiteForm.ShowDynFormWithNewDocument('T1C2EX0BUJD13ACP03KIU0CLP4', TBusRollSiteForm(msite).SiteContext, mImportMan.OutputDocument);
                                                                                      end else begin
                                                                                           TDynSiteForm.ShowDynFormWithNewDocument('T1C2EX0BUJD13ACP03KIU0CLP4', TBusRollSiteForm(msite).SiteContext, mImportMan.OutputDocument);
                                                                                           //mImportMan.OutputDocument.Save;
                                                                                           //NxShowSimpleMessage('Doklad uložen',nil);
                                                                                          //NxShowSimpleMessage('Byl vytvořen doklad',nil);

                                                                                      end;

             finally
                mInputParams.free;
                mImportMan.free;
             end;
         end;

       mFaktura.free;
       TBusRollSiteForm(mSite).RefreshData;
       TBusRollSiteForm(mSite).Refresh;
end;








     procedure CheckDocumentSC(Sender: TAction; Index: integer);
var
 mbo,mboNew:TNxCustomBusinessObject;
 mSite: TSiteForm;
 mDBGrid : TDBGrid;
 mTabList: TTabSheet;
 x,i:integer;
   mForm: TBusRollSiteForm;
   mtext:string;
   mB_Result:boolean;
   mi:integer;
   mr,mx:tstringlist;
   mVolne,mNaDokladu,mNaVratce,mquantity:double;
   msave:Boolean;
   mQuantityTemp,mQuantityVratka,mQuantityDoc, mQuantityPomoc, mQuantitySource:double;
   mBoolean:boolean;
begin
  msite:=TComponent(Sender).Site;
    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');
    mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu
    mbo:= TBusRollSiteForm(mSite).CurrentObject;
    //mB_Result:=InputQuery('Zadaj parametry', 'Změna ', mtext);

    ProgressInit(msite, 'Hledání souborů ' + '', 100);
    if mBookmark.count=0 then begin
           if index=5 then begin
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_Parent_ID','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_Parent2_ID','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_vychystano',0);
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_dodano',0);
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_PM_State','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_CLSID','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_EN_NAZEV','');

                  TBusRollSiteForm(mSite).CurrentObject.save;
                  TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
           end else begin
                              mQuantitySource:=0;
                              mQuantitySource:= TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsFloat('X_Quantity');
                              mQuantityPomoc:=mQuantitySource-TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsFloat('X_vychystano');
                              mr:=TStringList.create;
                              try

                              if index=0 then begin
//                                                 if ((not NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'))) and
//                                                    (TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsinteger('X_Storecard_ID.Category')=2)) then


                                                   mSite.BaseObjectSpace.SQLSelect('SELECT  ii.id||ii2.id||CAST(ii2.quantity AS VARCHAR(10)) '+
                                                                                         '  FROM  Storedocuments2 SD2 '+
                                                                                         '       join Storedocuments SD  ON sd.ID=sd2.parent_ID '+
                                                                                          '      left join IssuedInvoices2 ii2  on ii2.Providerow_ID=sd2.id '+
                                                                                          '      join IssuedInvoices ii  ON ii2.Parent_ID=ii.ID '+
                                                                                          '      join Firms F on f.id=ii.Firm_ID '+
                                                                                          '      WHERE SD.DocumentType=' + quotedstr('21') + ' and (F.ID=' +quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID')) + ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) ) and  (SD2.Storecard_ID = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID')) +')  '+
                                                                                          '      and (not exists (SELECT 1 FROM Docrowbatches where Parent_ID=SD2.ID )) ' +
                                                                                          '     order by ii2.quantity desc ',mr) ;
                              end;

                              if index=1 then begin
//                                                 if ((not NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'))) and
//                                                    (TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsinteger('X_Storecard_ID.Category')=2)) then
                                                   mSite.BaseObjectSpace.SQLSelect('SELECT  sd.id||sd2.id||CAST(sd2.quantity AS VARCHAR(10)) '+
                                                                                    ' FROM StoreDocuments2 sd2  '+
                                                                                    ' join StoreDocuments sd ON sd2.Parent_ID=sd.ID '+
                                                                                    ' join Firms F on f.id=SD.Firm_ID ' +
                                                                                    ' left join DocRowBatches DRB on DRB.Parent_ID= ii2.ProvideRow_ID' +
                                                                                    ' WHERE (F.ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+
                                                                                    ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) )'+
                                                                                    ' and  (SD.Storecard_ID = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID')) +
                                                                                    ' and sd.DocumentType= ' + quotedstr('20') + ') order by sd2.quantity desc',mr) ;

                              end;


                              if index=4 then begin
                                                 if ((not NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'))) and
                                                    (TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsinteger('X_Storecard_ID.Category')=2)) then
                                                   mSite.BaseObjectSpace.SQLSelect('SELECT  sd.id||sd2.id||CAST(sd2.quantity AS VARCHAR(10)) '+
                                                                                         '  FROM  Storedocuments2 SD2 '+
                                                                                         '       join Storedocuments SD  ON sd.ID=sd2.parent_ID '+

                                                                                          '      join Firms F on f.id=sd.Firm_ID '+
                                                                                          '      WHERE SD.DocumentType=' + quotedstr('21') + ' and (F.ID=' +quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID')) + ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) ) and  (SD2.Storecard_ID = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID')) +')  '+
                                                                                          '      and (not exists (SELECT 1 FROM Docrowbatches where Parent_ID=SD2.ID )) ' +
                                                                                          '     order by sd2.quantity desc ',mr) ;







                              end;



                                    if mShowDebug then  NxShowSimpleMessage('Počet nálezů ' +  inttostr(mr.count),nil);
                                    for i:=0 to mr.count-1 do begin
                                            if mShowDebug then NxShowSimpleMessage(mr.Strings[i],nil);

                                            mQuantityDoc:=NxIBStrToFloat(copy(mr.Strings[0],21,10));
                                             if mShowDebug then NxShowSimpleMessage(' Množství ' + NxFloatToIBStr(mQuantityDoc),nil);
                                             if mShowDebug then NxShowSimpleMessage(' mQuantity pomoc ' + NxFloatToIBStr(mQuantityPomoc),nil);

                                      if mQuantityPomoc>0  then begin

                                            mQuantityVratka:=0;
                                            try
                                            if index=0 then begin
                                            // ******** již vráceno

                                                          mx:=tstringlist.create;
                                                           try
                                                                 msite.BaseObjectSpace.SQLSelect('select sum(x.quantity) from IssuedCreditNotes2 x where x.RSource_ID=' + QuotedStr(copy(mr.Strings[0],11,10)),mx);
                                                                 if mx.count>0 then mQuantityVratka:=NxIBStrToFloat(mx.Strings[0]) else mQuantityVratka:=0;
                                                                 if mShowDebug then nxShowSimpleMessage('z ' + copy(mr.Strings[0],21,10) + ' vráceno ' +  NxFloatToIBStr(mQuantityVratka),nil);

                                                           finally
                                                               mx.free;
                                                           end;
                                             end;
                                             finally

                                             end;
                                                 //   ***** v temp již použito
                                                 mx:=tstringlist.create;
                                                 try
                                                       msite.BaseObjectSpace.SQLSelect('select sum(x.X_quantity) FROM DefRollData X WHERE X.CLSID = ' + QuotedStr('45D1XVW5EY24JBXTOE01EHYRSG') + ' AND x.X_parent2_id=' +
                                                                                       quotedstr(copy(mr.Strings[0],11,10)),mx);
                                                                if mx.count>0 then mQuantityTemp:=NxIBStrToFloat(mx.Strings[0]) else mQuantityTemp:=0;
                                                              if mShowDebug then nxShowSimpleMessage('z ' + copy(mr.Strings[0],21,10) + ' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp),nil);
                                                 finally
                                                     mx.free;
                                                 end;



                                                             if mQuantityDoc-mQuantityVratka-mQuantityTemp>0 then begin    /// je možné čerpat
                                                                             TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_parent_ID',copy(mr.Strings[i],1,10));
                                                                             TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_parent2_id',copy(mr.Strings[i],11,10));
                                                                       if mQuantityPomoc>(mQuantityDoc-mQuantityVratka-mQuantityTemp) then begin
                                                                             TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_vychystano',mQuantityDoc-mQuantityVratka-mQuantityTemp);

                                                                             if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                   ' bude použito ' +  NxFloatToIBStr(mQuantityDoc-mQuantityVratka-mQuantityTemp) ,nil);
                                                                                   mQuantityPomoc:=mQuantityPomoc-(mQuantityDoc-mQuantityVratka-mQuantityTemp);
                                                                       end else begin
                                                                             TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_vychystano',mQuantityPomoc);
                                                                              if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                   ' bude použito ' +  NxFloatToIBStr(mQuantityPomoc) ,nil);
                                                                             mQuantityPomoc:=mQuantityPomoc-(mQuantityPomoc);
                                                                       end;

                                                                        TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_PM_State','2050000101');
                                                                        if index=0 then TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_CLSID','O3BDOKTWEFD13ACM03KIU0CLP4');
                                                                        if index=1 then TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_CLSID','42HE04FZGJD13ACM03KIU0CLP4');
                                                                        if index=4 then TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_CLSID','050I5SAOS3DL3ACU03KIU0CLP4');
                                                                        TBusRollSiteForm(mSite).CurrentObject.save;

                                                             end else begin
                                                                   if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                   ' nelze použít ' ,nil);
                                                                                   TBusRollSiteForm(mSite).CurrentObject.save;
                                                             end;
                                     end;
                                    end;
                                      if mQuantityPomoc>0 then begin
                                        if NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id')) then begin
                                                 if mShowDebug then NxShowSimpleMessage('nedohledáno',nil);
                                                 TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_PM_State','3020000101');
                                                 TBusRollSiteForm(mSite).CurrentObject.save;
                                                 TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
                                        end else begin

                                        end;
                                    end;
                              finally

                                 mr.free;
                              end;
                            TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
                            msite.Refresh;

         end
    end else begin
         for x := 0 to mBookmark.Count- 1 do begin
                          mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(x));
                          ProgressSetPos(1+NxFloor(x/mBookmark.Count*99), inttostr(x) +' z '+inttostr(mBookmark.Count));
                     if index=5 then begin
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_Parent_ID','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_Parent2_ID','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_vychystano',0);
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_dodano',0);
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_PM_State','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_CLSID','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_EN_NAZEV','');

                  TBusRollSiteForm(mSite).CurrentObject.save;
                  TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
           end else begin
                              mQuantitySource:=0;
                              mQuantitySource:= TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsFloat('X_Quantity');
                              mQuantityPomoc:=mQuantitySource-TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsFloat('X_vychystano');
                              mr:=TStringList.create;
                              try

                              if index=0 then begin
                                                 mSite.BaseObjectSpace.SQLSelect('SELECT  ii.id||ii2.id||CAST(ii2.quantity AS VARCHAR(10)) '+
                                                                                         '  FROM  Storedocuments2 SD2 '+
                                                                                         '       join Storedocuments SD  ON sd.ID=sd2.parent_ID '+
                                                                                          '      left join IssuedInvoices2 ii2  on ii2.Providerow_ID=sd2.id '+
                                                                                          '      join IssuedInvoices ii  ON ii2.Parent_ID=ii.ID '+
                                                                                          '      join Firms F on f.id=ii.Firm_ID '+
                                                                                          '      WHERE SD.DocumentType=' + quotedstr('21') + ' and (F.ID=' +quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID')) + ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) ) and  (SD2.Storecard_ID = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID')) +')  '+
                                                                                          '      and (not exists (SELECT 1 FROM Docrowbatches where Parent_ID=SD2.ID )) ' +
                                                                                          '     order by ii2.quantity desc ',mr) ;



                              end;

                              if index=1 then begin
//                                                 if ((not NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'))) and
//                                                    (TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsinteger('X_Storecard_ID.Category')=2)) then
                                                   mSite.BaseObjectSpace.SQLSelect('SELECT  sd.id||sd2.id||CAST(sd2.quantity AS VARCHAR(10)) '+
                                                                                    ' FROM StoreDocuments2 sd2  '+
                                                                                    ' join StoreDocuments sd ON sd2.Parent_ID=sd.ID '+
                                                                                    ' join Firms F on f.id=SD.Firm_ID ' +
                                                                                    ' left join DocRowBatches DRB on DRB.Parent_ID= ii2.ProvideRow_ID' +
                                                                                    ' WHERE (F.ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+
                                                                                    ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) )'+
                                                                                    ' and  (SD.Storecard_ID = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID')) +
                                                                                    ' and sd.DocumentType= ' + quotedstr('20') + ') order by sd2.quantity desc',mr) ;

                              end;


                              if index=4 then begin
                                                  if ((not NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'))) and
                                                    (TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsinteger('X_Storecard_ID.Category')=2)) then
                                                   mSite.BaseObjectSpace.SQLSelect('SELECT  sd.id||sd2.id||CAST(sd2.quantity AS VARCHAR(10)) '+
                                                                                         '  FROM  Storedocuments2 SD2 '+
                                                                                         '       join Storedocuments SD  ON sd.ID=sd2.parent_ID '+

                                                                                          '      join Firms F on f.id=sd.Firm_ID '+
                                                                                          '      WHERE SD.DocumentType=' + quotedstr('21') + ' and (F.ID=' +quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID')) + ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) ) and  (SD2.Storecard_ID = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID')) +')  '+
                                                                                          '      and (not exists (SELECT 1 FROM Docrowbatches where Parent_ID=SD2.ID )) ' +
                                                                                          '     order by sd2.quantity desc ',mr) ;



                              end;



                                    if mShowDebug then  NxShowSimpleMessage('Počet nálezů ' +  inttostr(mr.count),nil);
                                    for i:=0 to mr.count-1 do begin
                                            if mShowDebug then NxShowSimpleMessage(mr.Strings[i],nil);

                                            mQuantityDoc:=NxIBStrToFloat(copy(mr.Strings[0],21,10));
                                             if mShowDebug then NxShowSimpleMessage(' Množství ' + NxFloatToIBStr(mQuantityDoc),nil);
                                             if mShowDebug then NxShowSimpleMessage(' mQuantity pomoc ' + NxFloatToIBStr(mQuantityPomoc),nil);

                                      if mQuantityPomoc>0  then begin

                                            mQuantityVratka:=0;
                                            try
                                            if index=0 then begin
                                            // ******** již vráceno

                                                          mx:=tstringlist.create;
                                                           try
                                                                 msite.BaseObjectSpace.SQLSelect('select sum(x.quantity) from IssuedCreditNotes2 x where x.RSource_ID=' + QuotedStr(copy(mr.Strings[0],11,10)),mx);
                                                                 if mx.count>0 then mQuantityVratka:=NxIBStrToFloat(mx.Strings[0]) else mQuantityVratka:=0;
                                                                 if mShowDebug then nxShowSimpleMessage('z ' + copy(mr.Strings[0],21,10) + ' vráceno ' +  NxFloatToIBStr(mQuantityVratka),nil);

                                                           finally
                                                               mx.free;
                                                           end;
                                             end;
                                             finally

                                             end;
                                                 //   ***** v temp již použito
                                                 mx:=tstringlist.create;
                                                 try
                                                       msite.BaseObjectSpace.SQLSelect('select sum(x.X_quantity) FROM DefRollData X WHERE X.CLSID = ' + QuotedStr('45D1XVW5EY24JBXTOE01EHYRSG') + ' AND x.X_parent2_id=' +
                                                                                       quotedstr(copy(mr.Strings[0],11,10)),mx);
                                                                if mx.count>0 then mQuantityTemp:=NxIBStrToFloat(mx.Strings[0]) else mQuantityTemp:=0;
                                                              if mShowDebug then nxShowSimpleMessage('z ' + copy(mr.Strings[0],21,10) + ' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp),nil);
                                                 finally
                                                     mx.free;
                                                 end;



                                                             if mQuantityDoc-mQuantityVratka-mQuantityTemp>0 then begin    /// je možné čerpat
                                                                             TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_parent_ID',copy(mr.Strings[i],1,10));
                                                                             TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_parent2_id',copy(mr.Strings[i],11,10));
                                                                       if mQuantityPomoc>(mQuantityDoc-mQuantityVratka-mQuantityTemp) then begin
                                                                             TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_vychystano',mQuantityDoc-mQuantityVratka-mQuantityTemp);

                                                                             if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                   ' bude použito ' +  NxFloatToIBStr(mQuantityDoc-mQuantityVratka-mQuantityTemp) ,nil);
                                                                                   mQuantityPomoc:=mQuantityPomoc-(mQuantityDoc-mQuantityVratka-mQuantityTemp);
                                                                       end else begin
                                                                             TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_vychystano',mQuantityPomoc);
                                                                              if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                   ' bude použito ' +  NxFloatToIBStr(mQuantityPomoc) ,nil);
                                                                             mQuantityPomoc:=mQuantityPomoc-(mQuantityPomoc);
                                                                       end;

                                                                        TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_PM_State','2050000101');
                                                                        if index=0 then TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_CLSID','O3BDOKTWEFD13ACM03KIU0CLP4');
                                                                        if index=1 then TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_CLSID','42HE04FZGJD13ACM03KIU0CLP4');
                                                                        if index=4 then TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_CLSID','050I5SAOS3DL3ACU03KIU0CLP4');
                                                                        TBusRollSiteForm(mSite).CurrentObject.save;

                                                             end else begin
                                                                   if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                   ' nelze použít ' ,nil);
                                                                                   TBusRollSiteForm(mSite).CurrentObject.save;
                                                             end;
                                     end;
                                    end;
                                      if mQuantityPomoc>0 then begin
                                        if NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id')) then begin
                                                 if mShowDebug then NxShowSimpleMessage('nedohledáno',nil);
                                                 TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_PM_State','3020000101');
                                                 TBusRollSiteForm(mSite).CurrentObject.save;
                                                 TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
                                        end else begin

                                        end;
                                    end;
                              finally

                                 mr.free;
                              end;
                            TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
                            msite.Refresh;

         end



         end;

    end;


ProgressDispose()   ;



end;



function CreateAllDocFromWorkListImport(msite:tSiteform;mCLSIDInput:string;mCLSIDOuput:string;mAgenda:string;mDocqueue_ID:string;mFirm_id:string;mDivision_ID:string;mStore_ID:string;mDocList:tstringlist;mRowList:tstringlist;index:integer;mbatchlist:tstringlist;mBatchworklist:tstringlist):string;
var
  mImportMan: TNxDocumentImportManager;
  mOS: TNxCustomObjectSpace;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  mCollRows: TNxCustomBusinessMonikerCollection;
  x,xx,xxx: integer;
  mList: TStringList;
  mRow: TNxCustomBusinessObject;
  mtext:string;
  mValidateList:tstringlist;
  mRowsOutput,mRows,mMonBatches:TNxCustomBusinessMonikerCollection;
  msave,mFind:boolean;
  mIDoc:integer;
  mVratka,mr:TStringList;
  mi:integer;
  msearch:boolean;
  i,yyy:integer;
  mBOVratka,mDefRoll,mBillOfDeliveryRowBO:TNxCustomBusinessObject;
  mpocet:double;
begin
  mOS := msite.BaseObjectSpace;
  try
       mInputParams := TNxParameters.Create;
       mImportMan := NxCreateDocumentImportManager(mOS, 'O3BDOKTWEFD13ACM03KIU0CLP4', 'W402MSU3BBDL3ACR03KIU0CLP4');
      try
        //for mIDoc:=0 to mDocList.count-1 do begin
            // NxShowSimpleMessage('Dokladů ' + inttostr(mdoclist.count)  + ' - ' + mdoclist.Strings[0],nil);
             mImportMan.AddInputDocument(mDocList.Strings[0]);
        //end;

        mImportMan.LoadParams(mInputParams);

        //NxShowSimpleMessage('AA',nil);
        mImportMan.Execute;
        //NxShowSimpleMessage('bb',nil);
        mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', '2781000101' ); // musi byt...          '2781000101'
          mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID', mfirm_ID);
          mImportMan.OutputDocument.SetFieldValueAsDateTime('Docdate$date', TBusRollSiteForm(msite).CurrentObject.GetFieldValueAsDateTime('X_ABRADate'));
          mImportMan.OutputDocument.SetFieldValueAsString('StoreDocQueue_ID', 'PA10000101'); // musi byt...
          //NxShowSimpleMessage('CC',nil);
          mImportMan.OutputDocument.SetFieldValueAsinteger('Acknowledge',0); // musi byt...
          mImportMan.OutputDocument.SetFieldValueAsString('ReasonDescription', 'Vraceni'); // musi byt...
       // NxShowSimpleMessage('dd',nil);



        if Assigned(mImportMan.OutputDocument) then begin
                 mRowsOutput := mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));


                        //NxShowSimpleMessage('Importovano radků ' + inttostr(mRowsOutput.count),nil);
                        for xx:=0 to mRowsOutput.Count-1 do begin
                              mRowsOutput.BusinessObject[xx].SetFieldValueAsBoolean('X_MArkForDelete',true);
                        end;
                        msave:=false;

                        for xx:=0 to mRowsOutput.Count-1 do begin

                              mFind:=false;
                                 for xxx:=0 to mRowList.Count-1 do begin

                                   //NxShowSimpleMessage(mRowsOutput.BusinessObject[xx].GetFieldValueAsString('RSource_ID')+' = ' + mRowList.Strings[xxx],nil);
                                   if mRowsOutput.BusinessObject[xx].GetFieldValueAsString('RSource_ID')=mRowList.Strings[xxx] then begin
                                      // NxShowSimpleMessage('Nalezeno',nil);
                                       mRowsOutput.BusinessObject[xx].SetFieldValueAsstring('Store_ID',mstore_ID);
                                       if mRowsOutput.BusinessObject[xx].getFieldValueAsFloat('quantity')<>0
                                              then mRowsOutput.BusinessObject[xx].SetFieldValueAsBoolean('X_MArkForDelete',false);
                                       //mRowsOutput.BusinessObject[xx].SetFieldValueAsFloat('Quantity',NxIBStrToFloat(copy(mRowList.Strings[xxx],51,10)));
                                      // mRowsOutput.BusinessObject[xx].SetFieldValueAsstring('Store_ID','2G10000101');




                                       msave:=true;
                                       mFind:=true;
                                   end;
                             end;
                            // if not mFind then mxList.add(mRowList.Strings[xxx]);

                        end;

                       for xx:=0 to mRowsOutput.Count-1 do begin
                              if mRowsOutput.BusinessObject[xx].GetFieldValueAsBoolean('X_MarkForDelete') then begin
                                    mRowsOutput.BusinessObject[xx].MarkForDelete;
                              end else begin
                                  msave:=true;
                              end;
                       end;
                  // mRowsOutput := mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
                //  NxShowSimpleMessage('K ulození radků  ' + inttostr(mRowsOutput.count),nil);

   end;



         if msave then begin
              mImportMan.CheckOutputDocument;
                            // NxShowSimpleMessage('Ukladani',nil);
                            mImportMan.OutputDocument.ClearValidateErrors;
                                      if Not mImportMan.OutputDocument.Validate() then begin
                                            mValidateList := TStringList.Create;
                                            try
                                               mImportMan.OutputDocument.GetValidateErrors(mValidateList);
                                               mText := mValidateList.Text;
                                               NxToken(mText, '=');
                                               MessageDlg('Automaticky vytvořendoklad nelze uložit z těchto důvodů:' + #13#10 + mText,

                                               mtWarning, [mbOK], 0);
                                             finally
                                               mValidateList.Free;
                                             end;
                                             //NxShowSimpleMessage('Chyba',nil);
                                             TDynSiteForm(msite).ShowDynFormWithNewDocument('T1C2EX0BUJD13ACP03KIU0CLP4', TDynSiteForm(mSite).SiteContext, mImportMan.OutputDocument);
                                             result:='Chyba';
                                      end else begin
                                           mImportMan.OutputDocument.Save;
                                           //NxShowSimpleMessage('Doklad uložen',nil);
                                           result:=mImportMan.OutputDocument.oid;
                                          NxShowSimpleMessage('Byl vytvořen doklad ' + mImportMan.OutputDocument.DisplayName,nil);









                                          mvratka:=tstringlist.create;

                                          try
                                          mRowsOutput := mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
                                                      NxShowSimpleMessage('Importovano radků ' + inttostr(mRowsOutput.count),nil);
                                                      //for xxx:=0 to mRowList.Count-1 do begin
                                                            for xx:=0 to mRowsOutput.Count-1 do begin
                                                                 //if mRowsOutput.BusinessObject[xx].GetFieldValueAsString('RSource_ID')=mRowList.Strings[xxx] then begin
                                                                                 msearch:=false;
                                                                                 for i:=0 to mvratka.count-1 do begin
                                                                                        if mvratka.strings[i]=mRowsOutput.BusinessObject[xx].GetFieldValueAsString('Provide_ID') then msearch:=true;
                                                                                 end;
                                                                                 if not msearch then mvratka.add(mRowsOutput.BusinessObject[xx].GetFieldValueAsString('Provide_ID'));
                                                                 //end;
                                                            end;
//                                                           if not mFind then mxList.add(mRowList.Strings[xxx]);

                                                      //end;
                                                      mImportMan.OutputDocument.Delete;


                                                      // dobropis smazán , uvolněny šarže



                                                mBOVratka:=msite.BaseObjectSpace.CreateObject('1T0I5SAOS3DL3ACU03KIU0CLP4');
                                                   mDefRoll:= msite.BaseObjectSpace.CreateObject('45D1XVW5EY24JBXTOE01EHYRSG');
                                                   try
                                                        for i:=0 to mVratka.count-1 do begin   // doklad
                                                            mBOVratka.load(mVratka.Strings[i],nil);
                                                                  mRows := mBOVratka.GetLoadedCollectionMonikerForFieldCode(mBOVratka.GetFieldCode('Rows'));
                                                                      for xx:=0 to mrows.count-1 do begin   // řádek
                                                                           if mrows.BusinessObject[xx].GetFieldValueAsinteger('rowtype')=3 then begin   // skladový řádek

                                                                                   if mrows.BusinessObject[xx].GetFieldValueAsinteger('StoreCard_ID.category')=2 then begin
                                                                                          mpocet:=0;

                                                                                          mMonBatches :=  mrows.BusinessObject[xx].GetLoadedCollectionMonikerForFieldCode(mrows.BusinessObject[xx].GetFieldCode('DocRowBatches'));
                                                                                              for xxx := 0 to mMonBatches.Count - 1 do begin


                                                                                                  for yyy:=0 to mbatchworklist.count-1 do begin

                                                                                                    if  (mMonBatches.BusinessObject[xxx].GetFieldValueAsstring('Parent_ID.RDocumentRow_ID')= copy(mbatchworklist.strings[yyy],51,10)) and
                                                                                                         (mMonBatches.BusinessObject[xxx].GetFieldValueAsstring('StoreBatch_ID')= copy(mbatchworklist.strings[yyy],71,10)) then begin
                                                                                                         // správná doklad a správná šarže

                                                                                                         mDefRoll.load(copy(mbatchworklist.strings[yyy],91,10),nil);
                                                                                                              mpocet:=mMonBatches.BusinessObject[xxx].GetFieldValueAsFloat('Quantity')-mDefRoll.GetFieldValueAsFloat('X_vychystano');
                                                                                                              if mDefRoll.GetFieldValueAsFloat('X_vychystano')<=mMonBatches.BusinessObject[xxx].getFieldValueAsFloat('Quantity') then begin
                                                                                                                  //mMonBatches.BusinessObject[xxx].setFieldValueAsFloat('Quantity',mDefRoll.GetFieldValueAsFloat('X_vychystano'));
                                                                                                                  mMonBatches.BusinessObject[xxx].setFieldValueAsFloat('X_Quantity',mDefRoll.GetFieldValueAsFloat('X_vychystano'));
                                                                                                                  if not NxIsBlank(mDefRoll.GetFieldValueAsString('X_Parametr')) then
                                                                                                                  mrows.BusinessObject[xx].SetFieldValueAsString('Store_ID',mDefRoll.GetFieldValueAsString('X_Parametr'));
                                                                                                                 // mrows.BusinessObject[xx].setFieldValueAsFloat('Quantity',(mrows.BusinessObject[xx].getFieldValueAsFloat('Quantity')-mpocet));
                                                                                                                 mDefRoll.setFieldValueAsFloat('X_dodano',mDefRoll.getFieldValueAsFloat('X_dodano') + mMonBatches.BusinessObject[xxx].getFieldValueAsFloat('Quantity'));
                                                                                                                 mDefRoll.SetFieldValueAsString('X_EN_nazev',mMonBatches.BusinessObject[xxx].OID);
                                                                                                                 mDefRoll.save;
                                                                                                               end else begin
                                                                                                                 //mMonBatches.BusinessObject[xxx].setFieldValueAsFloat('Quantity',mDefRoll.GetFieldValueAsFloat('X_vychystano'));
                                                                                                                  //mrows.BusinessObject[xx].setFieldValueAsFloat('Quantity',(mrows.BusinessObject[xx].getFieldValueAsFloat('Quantity')-mpocet));
                                                                                                                  if not NxIsBlank(mDefRoll.GetFieldValueAsString('X_Parametr')) then
                                                                                                                  mrows.BusinessObject[xx].SetFieldValueAsString('Store_ID',mDefRoll.GetFieldValueAsString('X_Parametr'));
                                                                                                                  mDefRoll.SetFieldValueAsString('X_EN_nazev',mMonBatches.BusinessObject[xxx].OID);
                                                                                                                  mDefRoll.setFieldValueAsFloat('X_dodano',mMonBatches.BusinessObject[xxx].getFieldValueAsFloat('Quantity'));
                                                                                                                  mDefRoll.save;

                                                                                                              end;

                                                                                                    end;
                                                                                                  end;
                                                                                              end;

                                                                                   end;
                                                                           end;
                                                                      end;
                                                              mBOVratka.SetFieldValueAsString('Description','Reklamace ' + FormatDateTime('MM', now()) + '/' +  FormatDateTime('YYYY', now()) + );


                                                               for xx:=0 to mrows.count-1 do begin   // řádek
                                                                  if mrows.BusinessObject[xx].GetFieldValueAsinteger('rowtype')=3 then begin   // skladový řádek
                                                                      if mrows.BusinessObject[xx].GetFieldValueAsinteger('StoreCard_ID.category')=2 then begin
                                                                             mpocet:=0;
                                                                             mMonBatches :=  mrows.BusinessObject[xx].GetLoadedCollectionMonikerForFieldCode( mrows.BusinessObject[xx].GetFieldCode('DocRowBatches'));
                                                                                  for xxx := 0 to mMonBatches.Count - 1 do begin
                                                                                      if mMonBatches.BusinessObject[xxx].getFieldValueAsFloat('X_Quantity')>0 then begin
                                                                                         mMonBatches.BusinessObject[xxx].setFieldValueAsFloat('Quantity',mMonBatches.BusinessObject[xxx].getFieldValueAsFloat('X_Quantity'));
                                                                                         mpocet:=mpocet+mMonBatches.BusinessObject[xxx].getFieldValueAsFloat('X_Quantity');
                                                                                      end else mMonBatches.BusinessObject[xxx].MarkForDelete;
                                                                                  end;
                                                                                  mrows.BusinessObject[xx].setFieldValueAsFloat('Quantity',mpocet);
                                                                                  if mrows.BusinessObject[xx].getFieldValueAsFloat('Quantity')= 0 then mrows.BusinessObject[xx].MarkForDelete;
                                                                      end;
                                                                  end;
                                                                  if mrows.BusinessObject[xx].GetFieldValueAsFloat('Quantity')=0 then mrows.BusinessObject[xx].MarkForDelete;
                                                               end;
                                                            mBOVratka.ClearValidateErrors;
                                                                        if Not mBOVratka.Validate() then begin
                                                                              mValidateList := TStringList.Create;
                                                                              try
                                                                                 mBOVratka.GetValidateErrors(mValidateList);
                                                                                 mText := mValidateList.Text;
                                                                                 NxToken(mText, '=');
                                                                                 MessageDlg('Automaticky vytvořený doklad nelze uložit z těchto důvodů:' + #13#10 + mText,

                                                                                 mtWarning, [mbOK], 0);
                                                                               finally
                                                                                 mValidateList.Free;
                                                                               end;
                                                                               //NxShowSimpleMessage('Chyba',nil);
                                                                               TDynSiteForm(msite).ShowDynFormWithNewDocument('BL0I5SAOS3DL3ACU03KIU0CLP4', TDynSiteForm(mSite).SiteContext, mBOVratka);
                                                                               result:='Chyba';
                                                                        end else begin
                                                                             mBOVratka.save;
                                                                             //NxShowSimpleMessage('Doklad uložen',nil);
                                                                             result:=mImportMan.OutputDocument.oid;
                                                                            //NxShowSimpleMessage('Byl vytvořen doklad',nil);
                                                                            mRowsOutput := mBOVratka.GetLoadedCollectionMonikerForFieldCode(mBOVratka.GetFieldCode('Rows'));
                                                                            if mRowsOutput.Count=0 then mBOVratka.delete;
                                                                       end;
                                                        end;

                                                   finally
                                                       mBOVratka.free;
                                                       mDefRoll.free;
                                                   end;
                                          finally
                                             mvratka.free;
                                          end;


                                      end;

                      end else begin
                          result:='Bez řádků , neuloženo';
                      end;
         //result:=mImportMan.OutputDocument.oid;
      finally
        mImportMan.Free;
      end;
    finally
      mInputParams.Free;
      //mValidateList.Free;
    end;
   result:='ok';
end;


procedure CreateDocument(Sender: TAction; Index: integer);
var
 mbo,mRowDocBatchTarget:TNxCustomBusinessObject;
 mSite: TSiteForm;
 mDBGrid : TDBGrid;
 mTabList: TTabSheet;
 x,i:integer;
   mForm: TBusRollSiteForm;
   mtext:string;
   mB_Result:boolean;
   mi:integer;
   mr,mx,mpomoclist:tstringlist;
   mVolne,mNaDokladu,mNaVratce,mquantity:double;
   mbonew:TNxCustomBusinessObject;
   mImportMan: TNxDocumentImportManager;
  mOS: TNxCustomObjectSpace;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  mCollRows: TNxCustomBusinessMonikerCollection;
  xx,xxx: integer;
  mList: TStringList;
  mRow: TNxCustomBusinessObject;
  mValidateList:tstringlist;
  mRowsOutput:TNxCustomBusinessMonikerCollection;
  msave,mFind:boolean;
  mMonBatches:TNxCustomBusinessMonikerCollection;
  mSelectedRows:TStrings;
mListError,mWorkList:tstringlist;
  mListNoBatches:tstringlist;
   mstringlist,mxlist:tstringlist;
  mnote:string;
  mSTR:string;
  mCLSID:string;
  mpocetdokladu, mpocetradku,mpocetsarzi:integer;
  mIWorklist,mIšarže:integer;
  mHead:TNxHeaderBusinessObject;
  mRows,mBatches:TNxCustomBusinessMonikerCollection;
  mDocqueue_ID,mStore_ID,mFirm_id,mDivision_ID:string;
  mDocList:TStringList;
  mAgenda:string;
  mCLSIDInput,mCLSIDOuput:string;

begin

  mSite := NxFindSiteForm(Sender);
    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');
    mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu


  if index=0 then begin                 // op
      mCLSID:='01CPMINJW3DL342X01C0CX3FCC';
      mAgenda:='O2XDU14IW3DL342X01C0CX3FCC' ;
      mDocqueue_ID:='9400000101';
      mFirm_id:=TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Firm_ID');
      mDivision_ID:='4O10000101';
      mStore_ID:='4B30000101';
  end;
  if index=1 then begin                // ov
      mCLSID:='CDMK5QAWZZDL342X01C0CX3FCC';
      mAgenda:='GF53HAH3WBDL3C5P00CA141B44' ;
      mDocqueue_ID:='7B10000101';
      mFirm_id:=TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Firm_ID');
      mDivision_ID:='4O10000101';
      mStore_ID:='4B30000101';
  end;
  if index=2 then begin               // pr
      mCLSID:='E03ZNUMDTCC4PDAUIEY1MBTJC0';
      mAgenda:='B10I5SAOS3DL3ACU03KIU0CLP4' ;
      mDocqueue_ID:='1910000101';
      mFirm_id:=TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Firm_ID');
      mDivision_ID:='4O10000101';
      mStore_ID:='4B30000101';
  end;
  if index=3 then begin              // dl
      mCLSID:='050I5SAOS3DL3ACU03KIU0CLP4';
      mAgenda:='B50I5SAOS3DL3ACU03KIU0CLP4' ;
      mDocqueue_ID:='8A10000101';
      mFirm_id:=TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Firm_ID');
      mDivision_ID:='4O10000101';
      mStore_ID:='4B30000101';
  end;
  if index=4 then begin              // prv
      mCLSID:='0P0I5SAOS3DL3ACU03KIU0CLP4';
      mAgenda:='BD0I5SAOS3DL3ACU03KIU0CLP4' ;
      mDocqueue_ID:='RA10000101';
      mFirm_id:=TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Firm_ID');
      mDivision_ID:='4O10000101';
      mStore_ID:='4B30000101';
  end;

    //mB_Result:=InputQuery('Zadaj parametry', 'Změna ', mtext);
    ProgressInit(msite, 'Načtení souboru ' + '', 100);

    mWorkList:=tstringlist.create;
    try
                      if mBookmark.count=0 then begin
                                                    if index=5 then begin
                                                            TBusRollSiteForm(mSite).CurrentObject.setFieldValueAsFloat('X_dodano',0);
                                                            TBusRollSiteForm(mSite).CurrentObject.setFieldValueAsstring('X_En_nazev','');


                                                    end else begin
                                                                  mWorkList.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Firm_ID') +
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent_id') +
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id') +
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_StoreCard_ID') +
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Batches') +
                                                                                 NxFloatToIBStr(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsFloat('X_quantity')));
                                                    end;


                      end else begin
                           for x := 0 to mBookmark.Count- 1 do begin
                                            mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(x));
                                            ProgressSetPos(1+NxFloor(x/mBookmark.Count*99), inttostr(x) +' z '+inttostr(mBookmark.Count));

                                                          mWorkList.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Firm_ID') +
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent_id') +
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id') +
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_StoreCard_ID') +
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Batches') +
                                                                                 NxFloatToIBStr(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsFloat('X_quantity')));



                           end;

                  end;
                  ProgressDispose()   ;


                     mDocList:=TStringList.create;
                   try

                   mDocList:=CreateAllDocFromWorkList(msite,mCLSID,mAgenda,mDocqueue_ID,mFirm_id,mDivision_ID,mStore_ID,mWorkList,index);



                   //mhead:=CreateAllDocFromWorkListImport(tdynsiteform(msite),mCLSIDInput,mCLSIDOuput,mAgenda,mDocqueue_ID,mFirm_id,mDivision_ID,mStore_ID,mDocList,mRowList);


                       if mShowDebug then NxShowSimpleMessage('Počet dokladů: ' + inttostr(mdocList.count),nil);
                   finally
                       mDocList.free;
                   end;


        finally
           mWorkList.free;
        end;


end;


procedure CreateDocumentImport(Sender: TAction; Index: integer);
var
 mbo,mRowDocBatchTarget:TNxCustomBusinessObject;
 mSite: TSiteForm;
 mDBGrid : TDBGrid;
 mTabList: TTabSheet;
 x,i:integer;
   mForm: TBusRollSiteForm;
   mtext:string;
   mB_Result:boolean;
   mi:integer;
   mr,mx,mpomoclist:tstringlist;
   mVolne,mNaDokladu,mNaVratce,mquantity:double;
   mbonew:TNxCustomBusinessObject;
   mImportMan: TNxDocumentImportManager;
  mOS: TNxCustomObjectSpace;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  mCollRows: TNxCustomBusinessMonikerCollection;
  iSource,iTarget: integer;
  mList: TStringList;
  mRow: TNxCustomBusinessObject;
  mValidateList:tstringlist;
  mRowsOutput:TNxCustomBusinessMonikerCollection;
  msave,mFind:boolean;
  mMonBatches:TNxCustomBusinessMonikerCollection;
  mSelectedRows:TStrings;
mListError,mWorkList,mBatchList:tstringlist;
  mListNoBatches:tstringlist;
   mstringlist,mxlist:tstringlist;
  mnote:string;
  mSTR:string;
  mCLSID:string;
  mpocetdokladu, mpocetradku,mpocetsarzi:integer;
  mIWorklist,mIšarže:integer;
  mHead:TNxHeaderBusinessObject;
  mRows,mBatches:TNxCustomBusinessMonikerCollection;
  mDocqueue_ID,mStore_ID,mFirm_id,mDivision_ID:string;
  mDocList,mRowList:TStringList;
  mAgenda:string;
  msearch:boolean;
  mString:string;
  mTempWorkList,mTempRowslist:tstringlist;
  mBatchWorklist:tstringlist;
  mNaSklade:boolean;
begin

  mSite := NxFindSiteForm(Sender);
    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');
    mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu
 mNaSklade:=true;
if index=0 then begin
  mDocqueue_ID:='PA10000101';
  mFirm_id:=TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Firm_ID');
  mDivision_ID:='4O10000101';
  mStore_ID:='3D30000101';
end;

if index=2 then begin
  mDocqueue_ID:='Q7N1000101';
  mFirm_id:=TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Firm_ID');
  mDivision_ID:='5O10000101';
  mStore_ID:='5131000101';
end;

    //mB_Result:=InputQuery('Zadaj parametry', 'Změna ', mtext);
    ProgressInit(msite, 'Načtení souboru ' + '', 100);

    mWorkList:=tstringlist.create;
    mDocList:=TStringList.create;
    mRowList:=TStringList.create;
    mBatchList:=TStringList.create;
    mBatchWorklist:=TStringList.create;
    try
                      if mBookmark.count=0 then begin
                       if index=5 then begin
                                    TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_dodano',0);
                                    TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_EN_NAZEV','');
                                    TBusRollSiteForm(mSite).CurrentObject.save;
                                    TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
                        end else begin
                                         if index= 2 then begin
                                             mNaSklade:=false;
                                             mr:=tstringlist.create;
                                             try
                                                  msite.BaseObjectSpace.SQLSelect('Select quantity from StoreSubBatches SSB where ssb.Storecard_id=' + QuotedStr(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_StoreCard_ID'))
                                                                                                                          + ' and ssb.StoreBatch_ID=' + QuotedStr(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Batches'))
                                                                                                                          + ' and ssb.Store_ID=' + QuotedStr(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Parametr')),mr);
                                                    if mr.count>0 then begin
                                                        if NxIBStrToFloat(mr.Strings[0])>= TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsFloat('X_vychystano') then begin
                                                            mNaSklade:=true;
                                                        end;
                                                    end;
                                             finally
                                                 mr.free;
                                             end;
                                         end;

                                          if mNaSklade then
                                                                  mWorkList.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Firm_ID') +       //              1-10
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent_id') +    //  ii.id      11-20
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id') +   // ii2.id      21-30
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_StoreCard_ID') + //  sc.id      31-40

                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Devenolux') + //  sd.id      41-50
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_MX_NAZEV') +      // sd2.id      51-60
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_DE_NAZEV') +      // drb.id      61-70

                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Batches') +      //   b.id      71-80
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Parametr') +     // ?           81-90
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('ID') +             // a.id        91-100
                                                                                 NxFloatToIBStr(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsFloat('X_vychystano'))); // quantity  101

                                                                               {
                                                                                 msearch:=false;
                                                                                 for i:=0 to mDocList.count-1 do begin
                                                                                        if mdoclist.strings[i]=TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent_id') then msearch:=true;
                                                                                 end;
                                                                                 if not msearch then mdoclist.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent_id'));


                                                                                 msearch:=false;
                                                                                 for i:=0 to mRowList.count-1 do begin
                                                                                        if mRowList.strings[i]=TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id') then msearch:=true;
                                                                                 end;
                                                                                 if not msearch then begin
                                                                                     mRowList.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id'));
                                                                                     mbatchlist.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id')+TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Batches') +TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('id')+NxFloatToIBStr(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsFloat('X_vychystano')) );

                                                                                 end; }

                       end;
                      end else begin
                           for x := 0 to mBookmark.Count- 1 do begin
                                            mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(x));
                                            ProgressSetPos(1+NxFloor(x/mBookmark.Count*99), inttostr(x) +' z '+inttostr(mBookmark.Count));
                                   if index=5 then begin
                                       TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_dodano',0);
                                       TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_EN_NAZEV','');
                                       TBusRollSiteForm(mSite).CurrentObject.save;
                                       TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
                                   end else begin
                                            if index= 2 then begin
                                             mNaSklade:=false;
                                             mr:=tstringlist.create;
                                             try
                                                  msite.BaseObjectSpace.SQLSelect('Select quantity from StoreSubBatches SSB where ssb.Storecard_id=' + QuotedStr(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_StoreCard_ID'))
                                                                                                                          + ' and ssb.StoreBatch_ID=' + QuotedStr(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Batches'))
                                                                                                                          + ' and ssb.Store_ID=' + QuotedStr(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Parametr')),mr);
                                                    if mr.count>0 then begin
                                                        if NxIBStrToFloat(mr.Strings[0])>= TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsFloat('X_vychystano') then begin
                                                            mNaSklade:=true;
                                                        end;
                                                    end;
                                             finally
                                                 mr.free;
                                             end;
                                         end;

                                          if mNaSklade then              mWorkList.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Firm_ID') +       //              1-10
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent_id') +    //  ii.id      11-20
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id') +   // ii2.id      21-30
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_StoreCard_ID') + //  sc.id      31-40

                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Devenolux') + //  sd.id      41-50
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_MX_NAZEV') +      // sd2.id      51-60
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_DE_NAZEV') +      // drb.id      61-70

                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Batches') +      //   b.id      71-80
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Parametr') +     // ?           81-90
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('ID') +             // a.id        91-100
                                                                                 NxFloatToIBStr(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsFloat('X_vychystano'))); // quantity  101
                                                                               {
                                                                                 msearch:=false;
                                                                                 for i:=0 to mDocList.count-1 do begin
                                                                                        if mdoclist.strings[i]=TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent_id') then msearch:=true;
                                                                                 end;
                                                                                 if not msearch then mdoclist.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent_id'));


                                                                                 msearch:=false;
                                                                                 for i:=0 to mRowList.count-1 do begin
                                                                                        if mRowList.strings[i]=TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id') then msearch:=true;
                                                                                 end;
                                                                                 if not msearch then begin
                                                                                     mRowList.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id'));
                                                                                     mbatchlist.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id')+TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Batches') +TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('id')+NxFloatToIBStr(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsFloat('X_vychystano')) );

                                                                                 end;

                                                                                }

                                   end;
                           end;

                  end;
                  ProgressDispose()   ;



                 mWorkList.Sort;
                  ProgressInit(msite, 'Zpracování dat', 100);


               //   mDocList
               //   mRowList

                  for mIWorklist:=0 to mWorkList.count-1 do begin
                      ProgressSetPos(1+NxFloor(mIWorklist/(mWorkList.count)*99), inttostr(mIWorklist) +' z '+inttostr(mWorkList.count));



                     if mIWorklist=0 then begin    // první záznam
                                     msearch:=false;
                                         mdoclist.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent_id'));
                                         mRowList.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id'));
                                         mbatchlist.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id')+TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Batches') +TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('id')+NxFloatToIBStr(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsFloat('X_vychystano')) );
                                         mbatchworklist.add(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Firm_ID') +       //              1-10
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent_id') +    //  ii.id      11-20
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id') +   // ii2.id      21-30
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_StoreCard_ID') + //  sc.id      31-40

                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Devenolux') + //  sd.id      41-50
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_MX_NAZEV') +      // sd2.id      51-60
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_DE_NAZEV') +      // drb.id      61-70

                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Batches') +      //   b.id      71-80
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_Parametr') +     // ?           81-90
                                                                                 TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('ID') +             // a.id        91-100
                                                                                 NxFloatToIBStr(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsFloat('X_vychystano'))); // quantity  101


                                  if index=0 then mstring:= CreateAllDocFromWorkListImport(msite,'01CPMINJW3DL342X01C0CX3FCC','CDMK5QAWZZDL342X01C0CX3FCC',mAgenda,mDocqueue_ID,mFirm_id,mDivision_ID,mStore_ID,mDocList,mRowList,index,mbatchlist,mbatchworklist);
                                  if index=2 then mstring:= CreateAllDocFromWorkListImportpr(msite,'E03ZNUMDTCC4PDAUIEY1MBTJC0','3OKSI2XXYK2OB2JRPZ3U4UXTGK',mAgenda,mDocqueue_ID,mFirm_id,mDivision_ID,mStore_ID,mDocList,mRowList,index,mbatchlist,mbatchworklist);

                                 mpocetradku:=mpocetradku+1;

                                 mDocList.free;
                                 mRowList.free;
                                 mbatchlist.free;
                                 mbatchworklist.free;

                                   mpocetdokladu:=mpocetdokladu+1;



                     end else begin            // kromě prvního záznamu
                        if copy(mWorkList.Strings[mIWorklist-1],1,20)=copy(mWorkList.Strings[mIWorklist],1,20) then begin   // stejny doklad

                              if copy(mWorkList.Strings[mIWorklist-1],1,30)=copy(mWorkList.Strings[mIWorklist],1,30) then begin    // stejný řádek
                                    mpocetradku:=mpocetradku+1;
                                    if copy(mWorkList.Strings[mIWorklist-1],1,70)=copy(mWorkList.Strings[mIWorklist],1,70) then begin   // stejná šarže doklad
                                          // dohledání šarže a navýšení
                                              mRowList.add(copy(mWorkList.Strings[mIWorklist],21,10) );
                                              mbatchlist.add(copy(mWorkList.Strings[mIWorklist],21,10)+copy(mWorkList.Strings[mIWorklist],41,10) +copy(mWorkList.Strings[mIWorklist],61,10)+copy(mWorkList.Strings[mIWorklist],71,10) );
                                              mbatchworklist.add(mWorkList.Strings[mIWorklist]);
                                              mpocetsarzi:=mpocetsarzi+1

                                    end else begin    // rozdílná šarže
                                         mRowList.add(copy(mWorkList.Strings[mIWorklist],21,10));
                                         mbatchlist.add(copy(mWorkList.Strings[mIWorklist],21,10)+copy(mWorkList.Strings[mIWorklist],41,10) +copy(mWorkList.Strings[mIWorklist],61,10)+copy(mWorkList.Strings[mIWorklist],71,10) );
                                         mbatchworklist.add(mWorkList.Strings[mIWorklist]);
                                              mpocetsarzi:=mpocetsarzi+1


                                          // založení šarže
                                    end;
                              end else begin    // rozdílný řádek
                                   // založení řádku
                                                                            mRowList.add(copy(mWorkList.Strings[mIWorklist],21,10));
                                                                            mbatchlist.add(copy(mWorkList.Strings[mIWorklist],21,10)+copy(mWorkList.Strings[mIWorklist],41,10) +copy(mWorkList.Strings[mIWorklist],61,10)+copy(mWorkList.Strings[mIWorklist],71,10) );
                                                                            mbatchworklist.add(mWorkList.Strings[mIWorklist]);
                                                                            mpocetradku:=mpocetradku+1;

                              end;
                        end else begin   // rozdílný doklad
                             // uložení dokladu
                            //NxShowSimpleMessage(inttostr(mpocetradku),nil);


                             if index=0 then mstring:= CreateAllDocFromWorkListImport(msite,'01CPMINJW3DL342X01C0CX3FCC','CDMK5QAWZZDL342X01C0CX3FCC',mAgenda,mDocqueue_ID,mFirm_id,mDivision_ID,mStore_ID,mDocList,mRowList,index,mbatchlist,mbatchworklist);
                             if index=2 then mstring:= CreateAllDocFromWorkListImportpr(msite,'E03ZNUMDTCC4PDAUIEY1MBTJC0','3OKSI2XXYK2OB2JRPZ3U4UXTGK',mAgenda,mDocqueue_ID,mFirm_id,mDivision_ID,mStore_ID,mDocList,mRowList,index,mbatchlist,mbatchworklist);

                                 mpocetradku:=mpocetradku+1;

                                 mDocList.free;
                                 mRowList.free;
                                 mbatchlist.free;
                                 mbatchworklist.free;
                                 mDocList:=TStringList.Create;
                                 mRowList:=TStringList.Create;
                                 mbatchlist:=TStringList.Create;
                                 mbatchworklist:=TStringList.Create;

                                         mdoclist.add(copy(mWorkList.Strings[mIWorklist],11,10));
                                         mRowList.add(copy(mWorkList.Strings[mIWorklist],21,10));
                                         mbatchlist.add(copy(mWorkList.Strings[mIWorklist],21,10)+copy(mWorkList.Strings[mIWorklist],41,10) + copy(mWorkList.Strings[mIWorklist],61,10) +copy(mWorkList.Strings[mIWorklist],71,10) );
                                         mbatchworklist.add(mWorkList.Strings[mIWorklist]);


                             //založení nového dokladu
                                    mpocetdokladu:=mpocetdokladu+1;
                             // založení nového řádku
                                          mpocetradku:=mpocetradku+1;
                        end;
                     end;


                  end;
                  // uložení posledního dokladu

                  // odeslani do importmanaegra;        }

                       ProgressDispose();


                                if index=0 then      mstring:= CreateAllDocFromWorkListImport(msite,'01CPMINJW3DL342X01C0CX3FCC','CDMK5QAWZZDL342X01C0CX3FCC',mAgenda,mDocqueue_ID,mFirm_id,mDivision_ID,mStore_ID,mDocList,mRowList,index,mbatchlist,mbatchworklist);
                                if index=2 then mstring:= CreateAllDocFromWorkListImportPR(msite,'E03ZNUMDTCC4PDAUIEY1MBTJC0','3OKSI2XXYK2OB2JRPZ3U4UXTGK',mAgenda,mDocqueue_ID,mFirm_id,mDivision_ID,mStore_ID,mDocList,mRowList,index,mbatchlist,mbatchworklist);

                   mpocetdokladu:=mDocList.count;
                   mpocetradku:=mRowList.count;
                   mpocetSarzi:=mRowList.count;

                 //       NxShowSimpleMessage('Dokladů : ' + inttostr(mpocetdokladu) + ',' + chr(13)+
                 //                     'řádků : ' + inttostr(mpocetradku) + ',' + chr(13)+
                 //                     'šarží : ' + inttostr(mpocetsarzi) + ',' + chr(13),
                 //                     nil);



                    // mhead.save;

        finally
          mWorkList.free;
          mDocList.free;
          mRowList.free;
          mbatchlist.free;
          mbatchworklist.free;
        end;
TBusRollSiteForm(mSite).RefreshData;
TBusRollSiteForm(mSite).Refresh;

NxShowSimpleMessage('Dokončeno', nil);
end;






function CreateAllDocFromWorkList(msite:tsiteform;mCLSID:string;mAgenda:string;mDocqueue_ID:string;mFirm_id:string;mDivision_ID:string;mStore_ID:string;mWorkList:tstringlist;index:integer):TStringList;
var
  mHead:TNxHeaderBusinessObject;
  mRows,mBatches:TNxCustomBusinessMonikerCollection;
   mpocetdokladu, mpocetradku,mpocetsarzi:integer;
   mIWorklist,mIšarže:integer;
   mRow,mRowDocBatchTarget:TNxCustomBusinessObject;
   mList:TStringList;
   Mtext:string;
begin
           result:=tstringlist.create;
                  mpocetdokladu:=0;
                  mpocetradku:=0;
                  mpocetsarzi:=0;
                  mWorkList.sort;
                  mhead:=TNxHeaderBusinessObject(msite.BaseObjectSpace.CreateObject(mCLSID));
                  try
                  ProgressInit(msite, 'Zpracování dat', 100);
                  for mIWorklist:=0 to mWorkList.count-1 do begin
                      ProgressSetPos(1+NxFloor(mIWorklist/(mWorkList.count)*99), inttostr(mIWorklist) +' z '+inttostr(mWorkList.count));
                     if mIWorklist=0 then begin    // první záznam

                                    mHead.new;
                                    mHead.Prefill;
                                    mHead.setfieldvalueasstring('Docqueue_ID',mDocqueue_ID);
                                    mHead.setfieldvalueasstring('Firm_ID',copy(mWorkList.Strings[mIWorklist],1,10));
                                    mpocetdokladu:=mpocetdokladu+1;

                                          mRow := mhead.Rows.AddNewObject;
                                          mrow.SetFieldValueAsInteger('rowtype',3);
                                          mrow.SetFieldValueAsString('Store_ID',mStore_ID);
                                          mrow.SetFieldValueAsString('StoreCard_ID',copy(mWorkList.Strings[mIWorklist],31,10));
                                          mrow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(copy(mWorkList.Strings[mIWorklist],51,10)));
                                          mrow.SetFieldValueAsString('Division_ID',mDivision_ID);
                                          mpocetradku:=mpocetradku+1;

                                // kontrola a založení šarže
                                          if false then begin   // (mrow.getFieldValueAsInteger('StoreCard_ID.category')=2) and (copy(mWorkList.Strings[mIWorklist],41,10)<>'0000000000') then begin
                                                 mBatches := mrow.GetLoadedCollectionMonikerForFieldCode(mrow.GetFieldCode('DocRowBatches'));
                                                          mRowDocBatchTarget := mBatches.AddNewObject;
                                                          mRowDocBatchTarget.Prefill;
                                                          mRowDocBatchTarget.SetFieldValueAsBoolean('NewBatch',false);
                                                          mRowDocBatchTarget.SetFieldValueAsString('StoreBatch_ID',copy(mWorkList.Strings[mIWorklist],41,10));
                                                          mRowDocBatchTarget.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(copy(mWorkList.Strings[mIWorklist],51,10)));
                                                          //                    for mIbatches := 0 to mBatches.Count - 1 do begin
                                                          //                    end;
                                                          mpocetsarzi:=mpocetsarzi+1;

                                           end;


                     end else begin            // kromě prvního záznamu
                        if copy(mWorkList.Strings[mIWorklist-1],1,20)=copy(mWorkList.Strings[mIWorklist],1,20) then begin   // stejny doklad
                              if copy(mWorkList.Strings[mIWorklist-1],1,40)=copy(mWorkList.Strings[mIWorklist],1,40) then begin    // stejný řádek
                                    if copy(mWorkList.Strings[mIWorklist-1],1,50)=copy(mWorkList.Strings[mIWorklist],1,50) then begin   // stejná šarže doklad
                                          // dohledání šarže a navýšení
                                                      if (mrow.getFieldValueAsInteger('StoreCard_ID.category')=2) and (copy(mWorkList.Strings[mIWorklist],41,10)<>'0000000000') then begin
                                                           mrow.SetFieldValueAsFloat('Quantity',mrow.getFieldValueAsFloat('Quantity') + NxIBStrToFloat(copy(mWorkList.Strings[mIWorklist],51,10)));
                                                           mRowDocBatchTarget.SetFieldValueAsFloat('Quantity',mRowDocBatchTarget.getFieldValueAsFloat('Quantity') + NxIBStrToFloat(copy(mWorkList.Strings[mIWorklist],51,10)));
                                                           //NxShowSimpleMessage(NxFloatToIBStr(mrow.getFieldValueAsFloat('Quantity')),nil);
                                                      end;

                                    end else begin    // rozdílná šarže
                                          // založení šarže
                                          if false  then begin
                                          //(mrow.getFieldValueAsInteger('StoreCard_ID.category')=2) and (copy(mWorkList.Strings[mIWorklist],41,10)<>'0000000000') then begin
                                                 mBatches := mrow.GetLoadedCollectionMonikerForFieldCode(mrow.GetFieldCode('DocRowBatches'));
                                                          mRowDocBatchTarget := mBatches.AddNewObject;
                                                          mRowDocBatchTarget.Prefill;
                                                          mRowDocBatchTarget.SetFieldValueAsBoolean('NewBatch',false);
                                                          mRowDocBatchTarget.SetFieldValueAsString('StoreBatch_ID',copy(mWorkList.Strings[mIWorklist],41,10));
                                                          mRowDocBatchTarget.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(copy(mWorkList.Strings[mIWorklist],51,10)));
                                                          mrow.SetFieldValueAsFloat('Quantity',mrow.getFieldValueAsFloat('Quantity') + NxIBStrToFloat(copy(mWorkList.Strings[mIWorklist],51,10)));
                                                          mpocetsarzi:=mpocetsarzi+1;
                                           end;
                                    end;
                              end else begin    // rozdílný řádek
                                   // založení řádku
                                   mRow := mhead.Rows.AddNewObject;
                                          mrow.SetFieldValueAsInteger('rowtype',3);
                                          mrow.SetFieldValueAsString('Store_ID',mStore_ID);
                                          mrow.SetFieldValueAsString('StoreCard_ID',copy(mWorkList.Strings[mIWorklist],31,10));
                                          mrow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(copy(mWorkList.Strings[mIWorklist],51,10)));
                                          mrow.SetFieldValueAsString('Division_ID',mDivision_ID);
                                          mpocetradku:=mpocetradku+1;
                                   // kontrola a založení šarže
                                                 if false then begin

//                                                 (mrow.getFieldValueAsInteger('StoreCard_ID.category')=2) and (copy(mWorkList.Strings[mIWorklist],41,10)<>'0000000000') then begin
                                                 mBatches := mrow.GetLoadedCollectionMonikerForFieldCode(mrow.GetFieldCode('DocRowBatches'));
                                                          mRowDocBatchTarget := mBatches.AddNewObject;
                                                          mRowDocBatchTarget.Prefill;
                                                          mRowDocBatchTarget.SetFieldValueAsBoolean('NewBatch',false);
                                                          mRowDocBatchTarget.SetFieldValueAsString('StoreBatch_ID',copy(mWorkList.Strings[mIWorklist],41,10));
                                                          mRowDocBatchTarget.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(copy(mWorkList.Strings[mIWorklist],51,10)));
                                                          mpocetsarzi:=mpocetsarzi+1;

                                           end;

                              end;
                        end else begin   // rozdílný doklad
                             // uložení dokladu
                             mhead.save;
                             result.add(mhead.oid);
                             //založení nového dokladu
                             mHead.new;
                                    mHead.Prefill;
                                    mHead.setfieldvalueasstring('Docqueue_ID',mDocqueue_ID);
                                    mHead.setfieldvalueasstring('Firm_ID',mfirm_ID);
                                    mpocetdokladu:=mpocetdokladu+1;
                             // založení nového řádku
                                          mRow := mhead.Rows.AddNewObject;
                                          mrow.SetFieldValueAsInteger('rowtype',3);
                                          mrow.SetFieldValueAsString('Store_ID',mStore_ID);
                                          mrow.SetFieldValueAsString('StoreCard_ID',copy(mWorkList.Strings[mIWorklist],31,10));
                                          mrow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(copy(mWorkList.Strings[mIWorklist],51,10)));
                                          mrow.SetFieldValueAsString('Division_ID',mDivision_ID);
                                          mpocetradku:=mpocetradku+1;
                             // založení nové šarže
                             if false then begin
                             //(mrow.getFieldValueAsInteger('StoreCard_ID.category')=2) and (copy(mWorkList.Strings[mIWorklist],41,10)<>'0000000000') then begin
                                                 mBatches := mrow.GetLoadedCollectionMonikerForFieldCode(mrow.GetFieldCode('DocRowBatches'));
                                                          mRowDocBatchTarget := mBatches.AddNewObject;
                                                          mRowDocBatchTarget.Prefill;
                                                          mRowDocBatchTarget.SetFieldValueAsBoolean('NewBatch',false);
                                                          mRowDocBatchTarget.SetFieldValueAsString('StoreBatch_ID',copy(mWorkList.Strings[mIWorklist],41,10));
                                                          mRowDocBatchTarget.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(copy(mWorkList.Strings[mIWorklist],51,10)));
                                                          mpocetsarzi:=mpocetsarzi+1;

                                           end;


                        end;
                     end;


                  end;
                  // uložení posledního dokladu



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
                                         TDynSiteForm(msite).ShowDynFormWithNewDocument('B10I5SAOS3DL3ACU03KIU0CLP4', mSite.SiteContext, mhead);
                                         result.add(mhead.oid);
                                         mhead.refresh;
                                        //msite.ActiveDataSet.RefreshCurrentItemMode;
                              end else begin
                                        mhead.Save;
                                        result.add(mhead.oid);
                                        mhead.refresh;
                                        //msite.ActiveDataSet.RefreshCurrentItemMode;

                             end;
















                  finally
                       ProgressDispose();
                       mhead.free;
                        NxShowSimpleMessage('Dokladů : ' + inttostr(mpocetdokladu) + ',' + chr(13)+
                                      'řádků : ' + inttostr(mpocetradku) + ',' + chr(13)+
                                      'šarží : ' + inttostr(mpocetsarzi) + ',' + chr(13),
                                      nil);
                  end;


end;





{
Vyvolává se po provedení metody CloseQuery. Pomocí tohoto háčku je možné ovlivnit, zda je možné agendu/formulář zavřít.
}
procedure FormCloseQuery_Hook(Self: TSiteForm; var CanClose: Boolean);
begin

end;

procedure CheckDocumentBatch(Sender: TAction; Index: integer);
var
 mbo,mboNew:TNxCustomBusinessObject;
 mSite: TSiteForm;
 mDBGrid : TDBGrid;
 mTabList: TTabSheet;
 x,i:integer;
   mForm: TBusRollSiteForm;
   mtext:string;
   mB_Result:boolean;
   mi:integer;
   mr,mx:tstringlist;
   mVolne,mNaDokladu,mNaVratce,mquantity:double;
   msave:Boolean;
   mQuantityTemp,mQuantityVratka,mQuantityDoc, mQuantityPomoc, mQuantitySource:double;
   mBoolean:boolean;
   maPocet:double;
begin
  msite:=TComponent(Sender).Site;
    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');
    mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu
    mbo:= TBusRollSiteForm(mSite).CurrentObject;
    //mB_Result:=InputQuery('Zadaj parametry', 'Změna ', mtext);

    ProgressInit(msite, 'Hledání souborů ' + '', 100);
    if mBookmark.count=0 then begin
           if index=5 then begin
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_Parent_ID','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_Parent2_ID','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_vychystano',0);
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_dodano',0);
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_PM_State','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_CLSID','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_EN_NAZEV','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_DE_NAZEV','');

                  TBusRollSiteForm(mSite).CurrentObject.save;
                  TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
           end else begin
                              mQuantitySource:=0;
                              mQuantitySource:= TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsFloat('X_Quantity');
                              mQuantityPomoc:=mQuantitySource-TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsFloat('X_vychystano');
                              mr:=TStringList.create;
                              try

                              if index=0 then begin
                                                 if ((not NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'))) and
                                                    (TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsinteger('X_Storecard_ID.Category')=2)) then begin
                                                   mSite.BaseObjectSpace.SQLSelect('SELECT  ii.id||ii2.id||drb.id||CAST(drb.quantity AS VARCHAR(10)) '+
                                                                                    ' FROM StoreBatches B  join DocRowBatches DRB on b.id=DRB.StoreBatch_ID '+
                                                                                    ' join IssuedInvoices2 ii2 on DRB.Parent_ID=ii2.ProvideRow_ID '+
                                                                                    ' join IssuedInvoices ii ON ii2.Parent_ID=ii.ID '+
                                                                                    ' join Firms F on f.id=ii.Firm_ID ' +
                                                                                    ' WHERE (F.ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+
                                                                                    ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) )'+
                                                                                    ' and  (b.id = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches')) +
                                                                                    ') order by ii2.quantity desc',mr) ;

                                                  end else begin
                                                           if ((NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'))))  then
                                                             mSite.BaseObjectSpace.SQLSelect('SELECT  ii.id||ii2.id||ii2.id||CAST(ii2.quantity AS VARCHAR(10)) '+
                                                                                              ' FROM IssuedInvoices2 ii2 '+
                                                                                              ' join IssuedInvoices ii ON ii2.Parent_ID=ii.ID '+
                                                                                              ' join Firms F on f.id=ii.Firm_ID ' +
                                                                                              ' WHERE (F.ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+
                                                                                              ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) )'+
                                                                                              ' and  (II2.Storecard_ID = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID')) +
                                                                                              ') and (not exists (SELECT 1 FROM Docrowbatches DRB where DRB.Parent_ID=ii2.ProvideRow_ID )) ' +
                                                                                              ' order by ii2.quantity desc',mr) ;
                                                  end;

                              end;
                              if mShowDebug then
                              mboolean:=InputQuery('','','SELECT  ii.id||ii2.id||drb.id||CAST(drb.quantity AS VARCHAR(10)) '+
                                                                                    ' FROM StoreBatches B  join DocRowBatches DRB on b.id=DRB.StoreBatch_ID '+
                                                                                    ' join IssuedInvoices2 ii2 on DRB.Parent_ID=ii2.ProvideRow_ID '+
                                                                                    ' join IssuedInvoices ii ON ii2.Parent_ID=ii.ID '+
                                                                                    ' join Firms F on f.id=ii.Firm_ID ' +
                                                                                    ' WHERE (F.ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+
                                                                                    ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) )'+
                                                                                    ' and  (b.id = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches')) +
                                                                                    ') order by ii2.quantity desc') ;
                              if index=1 then begin
                                                 if ((not NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'))) and
                                                    (TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsinteger('X_Storecard_ID.Category')=2)) then
                                                   mSite.BaseObjectSpace.SQLSelect('SELECT  sd.id||sd2.id||drb.id||CAST(drb.quantity AS VARCHAR(10)) '+
                                                                                    ' FROM StoreBatches B  join DocRowBatches DRB on b.id=DRB.StoreBatch_ID '+
                                                                                    ' join StoreDocuments2 sd2 on DRB.Parent_ID=sd2.ID '+
                                                                                    ' join StoreDocuments sd ON sd2.Parent_ID=sd.ID '+
                                                                                    ' join Firms F on f.id=SD.Firm_ID ' +
                                                                                    ' WHERE (F.ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+
                                                                                    ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) )'+
                                                                                    ' and  (b.id = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches')) +
                                                                                    ' and sd.DocumentType= ' + quotedstr('20') + ') order by sd2.quantity desc',mr) ;

                                                 if ((NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'))) and
                                                    (TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsinteger('X_Storecard_ID.Category')<>2)) then
                                                   mSite.BaseObjectSpace.SQLSelect('SELECT  sd.id||sd2.id||sd2.id||CAST(sd2.quantity AS VARCHAR(10)) '+
                                                                                    ' FROM StoreDocuments2 sd2 '+
                                                                                    ' join StoreDocuments sd ON sd2.Parent_ID=sd.ID '+
                                                                                    ' join Firms F on f.id=SD.Firm_ID ' +
                                                                                    ' WHERE (F.ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+
                                                                                    ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) )'+
                                                                                    ' and  (sd2.Storecard_ID = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID')) +
                                                                                    ') order by sd2.quantity desc',mr) ;

                              end;


                              if index=4 then begin
                                                 if ((not NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'))) and
                                                    (TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsinteger('X_Storecard_ID.Category')=2)) then
                                                   mSite.BaseObjectSpace.SQLSelect('SELECT  sd.id||sd2.id||DRB.id||CAST(drb.quantity AS VARCHAR(10)) '+
                                                                                    ' FROM StoreBatches B  join DocRowBatches DRB on b.id=DRB.StoreBatch_ID '+
                                                                                    ' join StoreDocuments2 sd2 on DRB.Parent_ID=sd2.ID '+
                                                                                    ' join StoreDocuments sd ON sd2.Parent_ID=sd.ID '+
                                                                                    ' join Firms F on f.id=sd.Firm_ID ' +
                                                                                    ' WHERE (F.ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+
                                                                                    ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) )'+
                                                                                    ' and  (b.id = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches')) +
                                                                                    ' and sd.DocumentType= ' + quotedstr('21') + ') order by sd2.quantity desc',mr) ;

                                                 if ((NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'))) and
                                                    (TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsinteger('X_Storecard_ID.Category')<>2)) then
                                                   mSite.BaseObjectSpace.SQLSelect('SELECT  sd.id||sd2.id||sd2.id||CAST(sd2.quantity AS VARCHAR(10)) '+
                                                                                    ' FROM StoreDocuments2 sd2 '+
                                                                                    ' join StoreDocuments sd ON sd2.Parent_ID=sd.ID '+
                                                                                    ' join Firms F on f.id=SD.Firm_ID ' +
                                                                                    ' WHERE (F.ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+
                                                                                    ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) )'+
                                                                                    ' and  (sd2.Storecard_ID = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID')) +
                                                                                    ') order by sd2.quantity desc',mr) ;

                              end;



                                   // if mShowDebug then  NxShowSimpleMessage('Počet nálezů ' +  inttostr(mr.count),nil);
                                    for i:=0 to mr.count-1 do begin
                                            if mShowDebug then NxShowSimpleMessage(mr.Strings[i],nil);

                                            mQuantityDoc:=NxIBStrToFloat(copy(mr.Strings[0],31,10));

                                             if mShowDebug then NxShowSimpleMessage(' Množství na zdrojovém pohybu šarže' + NxFloatToIBStr(mQuantityDoc),nil);
                                             if mShowDebug then NxShowSimpleMessage(' je potřeba vrátit pomoc k vrácení' + NxFloatToIBStr(mQuantityPomoc),nil);

                                      if mQuantityPomoc>0  then begin

                                            mQuantityVratka:=0;
                                            try
                                            if index=0 then begin
                                            // ******** již vráceno

                                                          mx:=tstringlist.create;
                                                           try
                                                                // msite.BaseObjectSpace.SQLSelect('select sum(x.quantity) from IssuedCreditNotes2 x where x.RSource_ID=' + QuotedStr(copy(mr.Strings[i],11,10)),mx);
                                                                msite.BaseObjectSpace.SQLSelect('select sum(drb.quantity)  from issuedinvoices2 ii2 left join storedocuments2 SD2 on sd2.id=ii2.ProvideRow_ID left join storedocuments2 nSD2 on nsd2.RdocumentRow_ID=sd2.id left join docrowbatches DRB on drb.Parent_ID=nsd2.id '
                                                                + ' where ii2.id=' + QuotedStr(copy(mr.Strings[i],11,10))   + ' and drb.StoreBatch_ID=' + quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches')),mx);
                                                                 if mx.count>0 then mQuantityVratka:=NxIBStrToFloat(mx.Strings[0]) else mQuantityVratka:=0;
                                                                 if mShowDebug then nxShowSimpleMessage('z ' + copy(mr.Strings[i],31,10) + ' vráceno ' +  NxFloatToIBStr(mQuantityVratka),nil);

                                                           finally
                                                               mx.free;
                                                           end;
                                             end;
                                             finally

                                             end;
                                                 //   ***** v temp již použito
                                                 mx:=tstringlist.create;
                                                 try
                                                       msite.BaseObjectSpace.SQLSelect('select sum(x.X_vychystano) FROM DefRollData X WHERE X.CLSID = ' + QuotedStr('45D1XVW5EY24JBXTOE01EHYRSG') + ' AND x.X_DE_NAZEV=' +
                                                                                       quotedstr(copy(mr.Strings[0],21,10)) ,mx);
                                                                if mx.count>0 then mQuantityTemp:=NxIBStrToFloat(mx.Strings[0]) else mQuantityTemp:=0;
                                                              if mShowDebug then nxShowSimpleMessage('z ' + copy(mr.Strings[0],31,10) + ' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp),nil);
                                                 finally
                                                     mx.free;
                                                 end;



                                                             if mQuantityDoc-mQuantityVratka-mQuantityTemp>0 then begin    /// je možné čerpat
                                                                             TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_parent_ID',copy(mr.Strings[i],1,10));
                                                                             TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_parent2_id',copy(mr.Strings[i],11,10));
                                                                             if copy(mr.Strings[i],11,10)<> copy(mr.Strings[i],21,10) then
                                                                                    TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_DE_NAZEV',copy(mr.Strings[i],21,10));
                                                                       if mQuantityPomoc>(mQuantityDoc-mQuantityVratka-mQuantityTemp) then begin
                                                                             TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_vychystano',mQuantityDoc-mQuantityVratka-mQuantityTemp);

                                                                             if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                   ' bude použito ' +  NxFloatToIBStr(mQuantityDoc-mQuantityVratka-mQuantityTemp) ,nil);
                                                                                   mQuantityPomoc:=mQuantityPomoc-(mQuantityDoc-mQuantityVratka-mQuantityTemp);
                                                                       end else begin
                                                                             TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_vychystano',mQuantityPomoc);
                                                                              if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                   ' bude použito ' +  NxFloatToIBStr(mQuantityPomoc) ,nil);
                                                                             mQuantityPomoc:=mQuantityPomoc-(mQuantityPomoc);
                                                                       end;

                                                                        TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_PM_State','1050000101');
                                                                        if index=0 then TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_CLSID','O3BDOKTWEFD13ACM03KIU0CLP4');
                                                                        if index=1 then TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_CLSID','42HE04FZGJD13ACM03KIU0CLP4');
                                                                        if index=4 then TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_CLSID','050I5SAOS3DL3ACU03KIU0CLP4');
                                                                        TBusRollSiteForm(mSite).CurrentObject.save;

                                                             end else begin
                                                                   if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                   ' nelze použít ' ,nil);
                                                                                   TBusRollSiteForm(mSite).CurrentObject.save;
                                                             end;
                                     end;


                                    end;



                                      if mQuantityPomoc>0 then begin
                                        if NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id')) then begin
                                                 if mShowDebug then NxShowSimpleMessage('nedohledáno',nil);
                                                 TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_PM_State','3020000101');
                                                 TBusRollSiteForm(mSite).CurrentObject.save;
                                                 TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
                                        end else begin
                                            mbonew:=msite.BaseObjectSpace.CreateObject('45D1XVW5EY24JBXTOE01EHYRSG');
                                            try
                                            mboNew.new;
                                                mboNew.Prefill;
                                                if mShowDebug then   NxShowSimpleMessage('Založen na zbytek',nil);
                                                mbonew.SetFieldValueAsString('Code',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('Code'));
                                                mbonew.SetFieldValueAsString('Name',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('name'));
                                                mbonew.SetFieldValueAsString('X_firm_ID',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'));
                                                mbonew.SetFieldValueAsString('X_Storecard_ID',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID'));
                                                mbonew.SetFieldValueAsString('X_Batches',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'));
                                                mbonew.SetFieldValueAsFloat('X_quantity',mQuantityPomoc);
                                                mbonew.SetFieldValueAsDateTime('X_ABRADate',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsDateTime('X_ABRADate'));
                                                mbonew.SetFieldValueAsFloat('X_vychystano',mQuantityPomoc);
                                                mbonew.SetFieldValueAsString('X_PM_State','2020000101');
                                                if index=0 then mbonew.SetFieldValueAsString('X_CLSID','O3BDOKTWEFD13ACM03KIU0CLP4');
                                                if index=1 then mbonew.SetFieldValueAsString('X_CLSID','42HE04FZGJD13ACM03KIU0CLP4');
                                                if index=4 then mbonew.SetFieldValueAsString('X_CLSID','050I5SAOS3DL3ACU03KIU0CLP4');
                                                //NxShowSimpleMessage('Příprava uložení zbtku',nil);
                                                mbonew.save;
                                                mapocet:= TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsFloat('X_quantity')-mQuantityPomoc;
                                                TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_quantity',mapocet);
                                                TBusRollSiteForm(mSite).CurrentObject.save;

                                                if mShowDebug then  NxShowSimpleMessage('Zbytek Uložen',nil);
                                                mQuantityPomoc:=mQuantityPomoc-mQuantityPomoc;
                                             finally
                                                mbonew.free;
                                             end;
                                        end;
                                    end;
                              finally

                                 mr.free;
                              end;
                            TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
                            msite.Refresh;

         end
    end else begin
         for x := 0 to mBookmark.Count- 1 do begin
                          mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(x));
                          ProgressSetPos(1+NxFloor(x/mBookmark.Count*99), inttostr(x) +' z '+inttostr(mBookmark.Count));
                  if index=5 then begin
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_Parent_ID','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_Parent2_ID','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_vychystano',0);
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_dodano',0);
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_PM_State','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_CLSID','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_EN_NAZEV','');
                  TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_DE_NAZEV','');

                  TBusRollSiteForm(mSite).CurrentObject.save;
                  TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
           end else begin
                              mQuantitySource:=0;
                              mQuantitySource:= TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsFloat('X_Quantity');
                              mQuantityPomoc:=mQuantitySource-TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsFloat('X_vychystano');
                              mr:=TStringList.create;
                              try

                              if index=0 then begin
                                                 if ((not NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'))) and
                                                    (TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsinteger('X_Storecard_ID.Category')=2)) then begin
                                                   mSite.BaseObjectSpace.SQLSelect('SELECT  ii.id||ii2.id||drb.id||CAST(drb.quantity AS VARCHAR(10)) '+
                                                                                    ' FROM StoreBatches B  join DocRowBatches DRB on b.id=DRB.StoreBatch_ID '+
                                                                                    ' join IssuedInvoices2 ii2 on DRB.Parent_ID=ii2.ProvideRow_ID '+
                                                                                    ' join IssuedInvoices ii ON ii2.Parent_ID=ii.ID '+
                                                                                    ' join Firms F on f.id=ii.Firm_ID ' +
                                                                                    ' WHERE (F.ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+
                                                                                    ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) )'+
                                                                                    ' and  (b.id = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches')) +
                                                                                    ') order by ii2.quantity desc',mr) ;

                                                  end else begin
                                                           if ((NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'))))  then
                                                             mSite.BaseObjectSpace.SQLSelect('SELECT  ii.id||ii2.id||ii2.id||CAST(ii2.quantity AS VARCHAR(10)) '+
                                                                                              ' FROM IssuedInvoices2 ii2 '+
                                                                                              ' join IssuedInvoices ii ON ii2.Parent_ID=ii.ID '+
                                                                                              ' join Firms F on f.id=ii.Firm_ID ' +
                                                                                              ' WHERE (F.ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+
                                                                                              ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) )'+
                                                                                              ' and  (II2.Storecard_ID = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID')) +
                                                                                              ') and (not exists (SELECT 1 FROM Docrowbatches DRB where DRB.Parent_ID=ii2.ProvideRow_ID )) ' +
                                                                                              ' order by ii2.quantity desc',mr) ;
                                                  end;

                              end;
                              if mShowDebug then
                              mboolean:=InputQuery('','','SELECT  ii.id||ii2.id||drb.id||CAST(drb.quantity AS VARCHAR(10)) '+
                                                                                    ' FROM StoreBatches B  join DocRowBatches DRB on b.id=DRB.StoreBatch_ID '+
                                                                                    ' join IssuedInvoices2 ii2 on DRB.Parent_ID=ii2.ProvideRow_ID '+
                                                                                    ' join IssuedInvoices ii ON ii2.Parent_ID=ii.ID '+
                                                                                    ' join Firms F on f.id=ii.Firm_ID ' +
                                                                                    ' WHERE (F.ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+
                                                                                    ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) )'+
                                                                                    ' and  (b.id = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches')) +
                                                                                    ') order by ii2.quantity desc') ;
                              if index=1 then begin
                                                 if ((not NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'))) and
                                                    (TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsinteger('X_Storecard_ID.Category')=2)) then
                                                   mSite.BaseObjectSpace.SQLSelect('SELECT  sd.id||sd2.id||drb.id||CAST(drb.quantity AS VARCHAR(10)) '+
                                                                                    ' FROM StoreBatches B  join DocRowBatches DRB on b.id=DRB.StoreBatch_ID '+
                                                                                    ' join StoreDocuments2 sd2 on DRB.Parent_ID=sd2.ID '+
                                                                                    ' join StoreDocuments sd ON sd2.Parent_ID=sd.ID '+
                                                                                    ' join Firms F on f.id=SD.Firm_ID ' +
                                                                                    ' WHERE (F.ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+
                                                                                    ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) )'+
                                                                                    ' and  (b.id = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches')) +
                                                                                    ' and sd.DocumentType= ' + quotedstr('20') + ') order by sd2.quantity desc',mr) ;

                                                 if ((NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'))) and
                                                    (TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsinteger('X_Storecard_ID.Category')<>2)) then
                                                   mSite.BaseObjectSpace.SQLSelect('SELECT  sd.id||sd2.id||sd2.id||CAST(sd2.quantity AS VARCHAR(10)) '+
                                                                                    ' FROM StoreDocuments2 sd2 '+
                                                                                    ' join StoreDocuments sd ON sd2.Parent_ID=sd.ID '+
                                                                                    ' join Firms F on f.id=SD.Firm_ID ' +
                                                                                    ' WHERE (F.ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+
                                                                                    ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) )'+
                                                                                    ' and  (sd2.Storecard_ID = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID')) +
                                                                                    ') order by sd2.quantity desc',mr) ;

                              end;


                              if index=4 then begin
                                                 if ((not NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'))) and
                                                    (TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsinteger('X_Storecard_ID.Category')=2)) then
                                                   mSite.BaseObjectSpace.SQLSelect('SELECT  sd.id||sd2.id||DRB.id||CAST(drb.quantity AS VARCHAR(10)) '+
                                                                                    ' FROM StoreBatches B  join DocRowBatches DRB on b.id=DRB.StoreBatch_ID '+
                                                                                    ' join StoreDocuments2 sd2 on DRB.Parent_ID=sd2.ID '+
                                                                                    ' join StoreDocuments sd ON sd2.Parent_ID=sd.ID '+
                                                                                    ' join Firms F on f.id=sd.Firm_ID ' +
                                                                                    ' WHERE (F.ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+
                                                                                    ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) )'+
                                                                                    ' and  (b.id = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches')) +
                                                                                    ' and sd.DocumentType= ' + quotedstr('21') + ') order by sd2.quantity desc',mr) ;

                                                 if ((NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'))) and
                                                    (TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsinteger('X_Storecard_ID.Category')<>2)) then
                                                   mSite.BaseObjectSpace.SQLSelect('SELECT  sd.id||sd2.id||sd2.id||CAST(sd2.quantity AS VARCHAR(10)) '+
                                                                                    ' FROM StoreDocuments2 sd2 '+
                                                                                    ' join StoreDocuments sd ON sd2.Parent_ID=sd.ID '+
                                                                                    ' join Firms F on f.id=SD.Firm_ID ' +
                                                                                    ' WHERE (F.ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+
                                                                                    ' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'))+')) )'+
                                                                                    ' and  (sd2.Storecard_ID = '+ quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID')) +
                                                                                    ') order by sd2.quantity desc',mr) ;

                              end;



                                   // if mShowDebug then  NxShowSimpleMessage('Počet nálezů ' +  inttostr(mr.count),nil);
                                    for i:=0 to mr.count-1 do begin
                                            if mShowDebug then NxShowSimpleMessage(mr.Strings[i],nil);

                                            mQuantityDoc:=NxIBStrToFloat(copy(mr.Strings[0],31,10));

                                             if mShowDebug then NxShowSimpleMessage(' Množství na zdrojovém pohybu šarže' + NxFloatToIBStr(mQuantityDoc),nil);
                                             if mShowDebug then NxShowSimpleMessage(' je potřeba vrátit pomoc k vrácení' + NxFloatToIBStr(mQuantityPomoc),nil);

                                      if mQuantityPomoc>0  then begin

                                            mQuantityVratka:=0;
                                            try
                                            if index=0 then begin
                                            // ******** již vráceno

                                                          mx:=tstringlist.create;
                                                           try
                                                                // msite.BaseObjectSpace.SQLSelect('select sum(x.quantity) from IssuedCreditNotes2 x where x.RSource_ID=' + QuotedStr(copy(mr.Strings[i],11,10)),mx);
                                                                msite.BaseObjectSpace.SQLSelect('select sum(drb.quantity)  from issuedinvoices2 ii2 left join storedocuments2 SD2 on sd2.id=ii2.ProvideRow_ID left join storedocuments2 nSD2 on nsd2.RdocumentRow_ID=sd2.id left join docrowbatches DRB on drb.Parent_ID=nsd2.id '
                                                                + ' where ii2.id=' + QuotedStr(copy(mr.Strings[i],11,10))   + ' and drb.StoreBatch_ID=' + quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches')),mx);
                                                                 if mx.count>0 then mQuantityVratka:=NxIBStrToFloat(mx.Strings[0]) else mQuantityVratka:=0;
                                                                 if mShowDebug then nxShowSimpleMessage('z ' + copy(mr.Strings[i],31,10) + ' vráceno ' +  NxFloatToIBStr(mQuantityVratka),nil);

                                                           finally
                                                               mx.free;
                                                           end;
                                             end;
                                             finally

                                             end;
                                                 //   ***** v temp již použito
                                                 mx:=tstringlist.create;
                                                 try
                                                       msite.BaseObjectSpace.SQLSelect('select sum(x.X_vychystano) FROM DefRollData X WHERE X.CLSID = ' + QuotedStr('45D1XVW5EY24JBXTOE01EHYRSG') + ' AND x.X_DE_NAZEV=' +
                                                                                       quotedstr(copy(mr.Strings[0],21,10)) ,mx);
                                                                if mx.count>0 then mQuantityTemp:=NxIBStrToFloat(mx.Strings[0]) else mQuantityTemp:=0;
                                                              if mShowDebug then nxShowSimpleMessage('z ' + copy(mr.Strings[0],31,10) + ' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp),nil);
                                                 finally
                                                     mx.free;
                                                 end;



                                                             if mQuantityDoc-mQuantityVratka-mQuantityTemp>0 then begin    /// je možné čerpat
                                                                             TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_parent_ID',copy(mr.Strings[i],1,10));
                                                                             TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_parent2_id',copy(mr.Strings[i],11,10));
                                                                             if copy(mr.Strings[i],11,10)<> copy(mr.Strings[i],21,10) then
                                                                                    TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_DE_NAZEV',copy(mr.Strings[i],21,10));
                                                                       if mQuantityPomoc>(mQuantityDoc-mQuantityVratka-mQuantityTemp) then begin
                                                                             TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_vychystano',mQuantityDoc-mQuantityVratka-mQuantityTemp);

                                                                             if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                   ' bude použito ' +  NxFloatToIBStr(mQuantityDoc-mQuantityVratka-mQuantityTemp) ,nil);
                                                                                   mQuantityPomoc:=mQuantityPomoc-(mQuantityDoc-mQuantityVratka-mQuantityTemp);
                                                                       end else begin
                                                                             TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_vychystano',mQuantityPomoc);
                                                                              if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                   ' bude použito ' +  NxFloatToIBStr(mQuantityPomoc) ,nil);
                                                                             mQuantityPomoc:=mQuantityPomoc-(mQuantityPomoc);
                                                                       end;

                                                                        TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_PM_State','1050000101');
                                                                        if index=0 then TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_CLSID','O3BDOKTWEFD13ACM03KIU0CLP4');
                                                                        if index=1 then TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_CLSID','42HE04FZGJD13ACM03KIU0CLP4');
                                                                        if index=4 then TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_CLSID','050I5SAOS3DL3ACU03KIU0CLP4');
                                                                        TBusRollSiteForm(mSite).CurrentObject.save;

                                                             end else begin
                                                                   if mShowDebug then nxShowSimpleMessage(' je potřeba  ' +  NxFloatToIBStr(mQuantitySource) +  ' na dokladu  ' +  NxFloatToIBStr(mQuantityDoc)+ ' vráceno ' +  NxFloatToIBStr(mQuantityVratka) +' použito na temp  ' +  NxFloatToIBStr(mQuantityTemp)  +chr(13) +
                                                                                   ' nelze použít ' ,nil);
                                                                                   TBusRollSiteForm(mSite).CurrentObject.save;
                                                             end;
                                     end;


                                    end;



                                      if mQuantityPomoc>0 then begin
                                        if NxIsEmptyOID(TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsString('X_parent2_id')) then begin
                                                 if mShowDebug then NxShowSimpleMessage('nedohledáno',nil);
                                                 TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_PM_State','3020000101');
                                                 TBusRollSiteForm(mSite).CurrentObject.save;
                                                 TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
                                        end else begin
                                            mbonew:=msite.BaseObjectSpace.CreateObject('45D1XVW5EY24JBXTOE01EHYRSG');
                                            try
                                            mboNew.new;
                                                mboNew.Prefill;
                                                if mShowDebug then   NxShowSimpleMessage('Založen na zbytek',nil);
                                                mbonew.SetFieldValueAsString('Code',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('Code'));
                                                mbonew.SetFieldValueAsString('Name',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('name'));
                                                mbonew.SetFieldValueAsString('X_firm_ID',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID'));
                                                mbonew.SetFieldValueAsString('X_Storecard_ID',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID'));
                                                mbonew.SetFieldValueAsString('X_Batches',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Batches'));
                                                mbonew.SetFieldValueAsDateTime('X_ABRADate',TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsDateTime('X_ABRADate'));
                                                mbonew.SetFieldValueAsFloat('X_quantity',mQuantityPomoc);
                                                mbonew.SetFieldValueAsFloat('X_vychystano',mQuantityPomoc);
                                                mbonew.SetFieldValueAsString('X_PM_State','2020000101');
                                                if index=0 then mbonew.SetFieldValueAsString('X_CLSID','O3BDOKTWEFD13ACM03KIU0CLP4');
                                                if index=1 then mbonew.SetFieldValueAsString('X_CLSID','42HE04FZGJD13ACM03KIU0CLP4');
                                                if index=4 then mbonew.SetFieldValueAsString('X_CLSID','050I5SAOS3DL3ACU03KIU0CLP4');
                                                //NxShowSimpleMessage('Příprava uložení zbtku',nil);
                                                mbonew.save;
                                                mapocet:= TBusRollSiteForm(mSite).CurrentObject.getFieldValueAsFloat('X_quantity')-mQuantityPomoc;
                                                TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_quantity',mapocet);
                                                TBusRollSiteForm(mSite).CurrentObject.save;

                                                if mShowDebug then  NxShowSimpleMessage('Zbytek Uložen',nil);
                                                mQuantityPomoc:=mQuantityPomoc-mQuantityPomoc;
                                             finally
                                                mbonew.free;
                                             end;
                                        end;
                                    end;
                              finally

                                 mr.free;
                              end;
                            TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
                            msite.Refresh;

         end ;
              end;
       end;
ProgressDispose()   ;



end;






function ZpracujImport(OS: TNxCustomObjectSpace; AFileName: string;directory: string;filename: string;msite:TSiteForm;rucne:boolean;chyba:boolean;index:integer;ASaveFile:string;Savedirectory:string;savefilename:string) : Boolean;
var
    mImportFile:TStringList;
    mid :string;
    moddelovac:string;
    mOLE, mRoll, mOResult: Variant;
  mGrid: TdbGrid;
  mControl: TControl;
  mDataSource: TDataSource;
  mDataset: TNxRowsObjectDataSet;
  mStorecard_ID,mBatch_ID,mFirm_ID:string;
  mList:tstringlist;
  mQuantity:double;
  iRow,iBatch,i:Integer;
  mRSql:tstringlist;
  mWorkList:Tstringlist;
  mXMLHead : TNxScriptingXMLWrapper;
  mfieldValue:tstringlist;
  mBO_Temp:TNxCustomBusinessObject;
  mstringline:string;
  mCountField:integer;
  _ss:Variant;
begin
   //NxShowSimpleMessage('ddd',nil);
  mBO_Temp:= os.CreateObject('45D1XVW5EY24JBXTOE01EHYRSG');

  mOLE := GetAbraOLEApplication;
                            mroll := mOLE.GetAgenda('N1C2EX0BUJD13ACP03KIU0CLP4');
                            _ss := mOLE.CreateStrings;

                               mfirm_id := mroll.SingleSelectFromSelected2(_ss, 'Vyber odběratele', '');




//  :='8FCG300101';

    mWorkList:=TStringList.create;
    try
        //  NxShowSimpleMessage('eee',nil);
          if not FileExists(AFileName) then begin   // soubor nenalezen
            //NxShowSimpleMessage('Soubor nenalezen, přerušuji import',nil);
            Result := False;
            exit;
          end;
                  //NxShowSimpleMessage(inttostr(index),nil);
                 //NxShowSimpleMessage('ffff',nil);
                          if index=0 then begin   // ***** import z xml
                          //if true then begin
                               mXMLHead := TNxScriptingXMLWrapper.Create;
                               //NxShowSimpleMessage('OK',nil);
                               try
                                   mXMLHead.loadFromFile(AFileName);
                                       ProgressInit(msite, 'Načtení souboru ' + AFileName, 100);
                                       for iRow := 0 to mXMLHead.getElementsCountInArray('Doc.Row') - 1 do begin
                                              ProgressSetPos(1+NxFloor(iRow/mXMLHead.getElementsCountInArray('Doc.Row')*99), inttostr(iRow) +' z '+inttostr(mXMLHead.getElementsCountInArray('Doc.Row')));
                                            for iBatch := 0 to mXMLHead.getElementsCountInArray('Doc.Row['+inttostr(iRow)+'].batch') - 1 do begin
                                                  mBatch_ID:='';
                                                  mStorecard_ID:='';
                                                  if trim(mXMLHead.getElementAsString('Doc.Row['+inttostr(iRow)+'].batch['+inttostr(iBatch)+'].name'))<>'' then begin
                                                            mRSql:= tstringlist.Create;   // ***** dohledání šarže
                                                            try
                                                               os.SQLSelect('SELECT sb.id||SB.StoreCard_ID from StoreBatches SB WHERE sb.hidden= ' + quotedstr('N') + ' AND sb.name = ' + quotedstr(mXMLHead.getElementAsString('Doc.Row['+inttostr(iRow)+'].batch['+inttostr(iBatch)+'].name')),mRSql);
                                                               if mRSql.count>0 then begin
                                                                    mBatch_ID:=copy(mRSql.Strings[0],1,10);
                                                                    mStorecard_ID:=copy(mRSql.Strings[0],11,10);
                                                               end;
                                                            finally
                                                                mRSql.free;
                                                            end ;
                                                  end;

                                                  if mBatch_ID='' then begin
                                                          if trim(mXMLHead.getElementAsString('Doc.Row['+inttostr(iRow)+'].EAN'))<>'' then begin
                                                                    mRSql:= tstringlist.Create;   // ***** dohledání šarže
                                                                    try
                                                                       os.SQLSelect('SELECT id from Storecards SC WHERE sc.hidden= ' + quotedstr('N') + ' AND sC.EAN = ' + quotedstr(mXMLHead.getElementAsString('Doc.Row['+inttostr(iRow)+'].EAN')),mRSql);
                                                                       if mRSql.count>0 then mStorecard_ID:=mRSql.Strings[0];
                                                                    finally
                                                                        mRSql.free;
                                                                    end ;
                                                          end;
                                                   end;

                                                  mquantity:=NxIBStrToFloat(mXMLHead.getElementAsString('Doc.Row['+inttostr(iRow)+'].batch['+inttostr(iBatch)+'].quantity'));
                                                  if mQuantity>0 then begin
                                                     mBO_Temp.new;
                                                     mBO_Temp.Prefill;
                                                         mBO_Temp.SetFieldValueAsfloat('X_ABRADate', trunc(now()));
                                                         mBO_Temp.SetFieldValueAsString('Code', copy(mXMLHead.getElementAsString('Doc.Row['+inttostr(iRow)+'].batch['+inttostr(iBatch)+'].EAN'),1,15));
                                                         mBO_Temp.SetFieldValueAsString('Name',mXMLHead.getElementAsString('Doc.Row['+inttostr(iRow)+'].name'));
                                                         mBO_Temp.SetFieldValueAsString('X_firm_ID',mFirm_ID);
                                                         mBO_Temp.SetFieldValueAsString('X_storeCard_ID',mStorecard_ID);
                                                         mBO_Temp.SetFieldValueAsString('X_Batches',mBatch_ID);
                                                         mBO_Temp.SetFieldValueAsfloat('X_quantity',mquantity);
                                                         mBO_Temp.save;

                                                  end;
                                            end;
                                       end;
                                   finally
                                      ProgressDispose();
                                      mXMLHead.free;
                                      //mImportFile.free ;
                                   end;
                          end;   // konex xml





                          if (index=1) or (index=2) then begin
                          //NxShowSimpleMessage(inttostr(index),nil);
                               try
                                   // mBO_Temp:=msite.BaseObjectSpace.CreateObject('45D1XVW5EY24JBXTOE01EHYRSG');
                                      mImportFile:=TStringList.create;
                                      mImportFile.LoadFromFile(AFileName);
                                        // NxShowSimpleMessage(inttostr(index),nil);
                                         ProgressInit(msite, 'Načtení souboru ' + AFileName, 100);
                                             i := 0;
                                               for i:=1 to mImportFile.Count-1 do begin   // načtení souboru
                                                                 ProgressSetPos(1+NxFloor((i/mImportFile.Count)*99), inttostr(i) +' z '+inttostr(mImportFile.Count));

                                                                 mstringline:= mImportFile.strings[i];
                                                                 mCountField:=0;

                                                                 if index=1 then mCountField :=2;//NxCharCount(',',mstringline);
                                                                 if index=2 then mCountField :=2;//NxCharCount(';',mstringline);

                                                                 mfieldValue:= TStringList.Create;
                                                                 try

                                                                        if index=1 then Parsevalue(mstringline,',',mstringline,mfieldValue,2);
                                                                        if index=2 then Parsevalue(mstringline,';',mstringline,mfieldValue,2);



                                                                               //NxShowSimpleMessage(inttostr(mCountField),nil);
                                                                                        mbatch_ID:='';
                                                                                        mStoreCard_ID:='';

                                                                                   mRSql:= tstringlist.Create;   // ***** dohledání šarže
                                                                                          try
                                                                                             os.SQLSelect('SELECT sb.id from StoreBatches SB WHERE sb.hidden= ' + quotedstr('N') + ' AND sb.name = ' + quotedstr(mfieldValue.Strings[0]),mRSql);
                                                                                             if mRSql.count>0 then begin
                                                                                                  mBatch_ID:=mRSql.Strings[0];
                                                                                                  //NxShowSimpleMessage(mfieldValue.Strings[0] + '      ' + mfieldValue.Strings[1],nil);
                                                                                                  mquantity:=NxIBStrToFloat(mfieldValue.Strings[1])  ;
                                                                                             end;
                                                                                          finally
                                                                                              mRSql.free;
                                                                                          end ;


                                                                               mRSql:= tstringlist.Create;   // ***** dohledání již existujícího záznamu
                                                                                          try
                                                                                             os.SQLSelect('SELECT A.id FROM DefRollData A WHERE (A.Hidden = ''N'' ) AND (A.CLSID = ''45D1XVW5EY24JBXTOE01EHYRSG'' ) AND ((A.X_Firm_ID = '
                                                                                                           + quotedstr(mFirm_ID) + ' OR A.X_Firm_ID IN (SELECT ID FROM Firms WHERE Firm_ID = '
                                                                                                           + quotedstr(mFirm_ID) + '))) AND (A.X_Batches = ' + quotedstr(mBatch_ID) + ') AND a.X_ABRADate=' +inttostr(trunc(now())) ,mRSql);
                                                                                             if mRSql.count>0 then begin
                                                                                                  mBO_Temp.load(mRSql.strings[0],nil);
                                                                                                        mquantity:=NxIBStrToFloat(mfieldValue.Strings[1])  ;

                                                                                                         mBO_Temp.SetFieldValueAsfloat('X_quantity',mBO_Temp.getFieldValueAsfloat('X_quantity') + mquantity);
                                                                                                     mBO_Temp.save;
                                                                                             end else begin



                                                                                             mquantity:=NxIBStrToFloat(mfieldValue.Strings[1])  ;

                                                                                                           mBO_Temp.new;
                                                                                                           mBO_Temp.Prefill;
                                                                                                               mBO_Temp.SetFieldValueAsfloat('X_ABRADate', trunc(now()));
                                                                                                               mBO_Temp.SetFieldValueAsString('Code', copy(mfieldValue.Strings[1],1,10));
                                                                                                               mBO_Temp.SetFieldValueAsString('Name',mfieldValue.Strings[0]);
                                                                                                                mBO_Temp.SetFieldValueAsString('X_firm_ID',mFirm_ID);
                                                                                                               if  mBatch_ID<>'' then begin
                                                                                                                    mBO_Temp.SetFieldValueAsString('X_Batches',mBatch_ID);
                                                                                                                    mBO_Temp.SetFieldValueAsString('X_storeCard_ID',mBO_Temp.getFieldValueAsString('X_Batches.Storecard_ID'));
                                                                                                               end else begin
                                                                                                                   mBO_Temp.SetFieldValueAsString('X_storeCard_ID',mStorecard_ID);
                                                                                                               end;



                                                                                                            mBO_Temp.SetFieldValueAsfloat('X_quantity',mquantity);
                                                                                                            mBO_Temp.save;
                                                                                       //TBusRollSiteForm(msite).DataSet.RefreshCurrentItem;





                                                                                             end;
                                                                                          finally
                                                                                              mRSql.free;
                                                                                          end ;

                                                                             {   if mCountField>1 then begin
                                                                                        if mBatch_ID='' then begin
                                                                                                if trim(mfieldValue.Strings[0])<>'' then begin
                                                                                                          mRSql:= tstringlist.Create;   // ***** dohledání šarže
                                                                                                          try
                                                                                                             os.SQLSelect('SELECT id from Storecards SC WHERE sc.hidden= ' + quotedstr('N') + ' AND sC.EAN = ' + quotedstr(mfieldValue.Strings[0]),mRSql);
                                                                                                             if mRSql.count>0 then mStorecard_ID:=mRSql.Strings[0];
                                                                                                          finally
                                                                                                              mRSql.free;
                                                                                                          end ;
                                                                                                end;
                                                                                         end;
                                                                                end else begin

                                                                                end;        }
                                                                                 // NxShowSimpleMessage( mBatch_ID + ' - ' + mStorecard_ID,nil);

                                                                 finally
                                                                        mfieldValue.free;
                                                                 end;

                                               end;
                                               ProgressDispose();

                                     finally
                                       mImportFile.free ;
                                     end;
                               end;


     finally
         mWorkList.free;
     end;
     msite.Refresh;
     TBusRollSiteForm(msite).RefreshData;

end;



//procedure _CanSaveNow_Hook(Self: TDynSiteForm; var ACanSaveNow: Boolean);
//begin
//  if (Self.CompanyCache.GetUserID= '1600000101') or (Self.CompanyCache.GetUserID ='6K00000101') or (Self.CompanyCache.GetUserID ='2K00000101') or (Self.CompanyCache.GetUserID ='3K00000101') or (Self.CompanyCache.GetUserID='SUPER00000') then begin
//      ACanSaveNow:=false;
//  end;
//end;





procedure Import_souboru(Sender: TAction; Index: integer);
var

  zadej:string;
  mfilename,mSavefile:string;
  mdir,mfile,msavedir,msave:string;
  msaveFileName:string;
  msite:TSiteForm;
  mfilter:String;
  mDBGrid : TDBGrid;
 mTabList: TTabSheet;
begin
  mdir:='';
  mfile:='';
  msavedir:='';
  msavefile:='';
 // NxShowSimpleMessage('AAA',nil);
    mSite := NxFindSiteForm(Sender);
        mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');
    mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu
   //NxShowSimpleMessage('bbb',nil);
   if PromptForFileName(mFileName, mfilter, '', 'Soubory k importu', mdir, False) then begin
          mdir:=copy(mfilename,0,NxCharPosR('\',mfilename));
          mFile:=copy(mfilename,1+NxCharPosR('\',mfilename),Length(mfilename));
   end;
 // NxShowSimpleMessage('ccc',nil);
  //ImportFile(TDynSiteForm(mSite).CurrentObject.ObjectSpace, mfilename, mdir,mfile);
 ZpracujImport(msite.baseobjectspace, mfilename, mdir,mfile,msite,true,false,index,msavefile,msavedir,msavefile);


end;





procedure InitSite_Hook(Self: TSiteForm);

var
mAction: TAction;
  mMAction: TMultiAction;
begin
//if (NxGetActualUserID(self.BaseObjectSpace)='SUPER00000') or (NxGetActualUserID(self.BaseObjectSpace)='1Z10000101') then begin
  mmAction := Self.GetNewMultiAction;
  mmAction.ShowControl := True;
  mmAction.ShowMenuItem := True;
  mmAction.Caption := 'Import ze souboru';
  mmAction.Hint := 'Import ze souboru "Batch,Quantity"';
  mmAction.Category := 'tabList';
  mMAction.Items.Add('XML');
  mMAction.Items.Add('CSV - oddělovač ","');
  mMAction.Items.Add('CSV - oddělovač ";"');
  mmAction.OnExecuteItem:= @Import_souboru;



  {
  mmAction := Self.GetNewMultiAction;
  mmAction.ShowControl := True;
  mmAction.ShowMenuItem := True;
  mmAction.Caption := 'Dohledání dokladu šarže';
  mmAction.Hint := 'Dohledání dokladu šarže';
  mmAction.Category := 'tabList';
  mMAction.Items.Add('Pro vratku DL šarže');
  mMAction.Items.Add('');                       //Pro vratku příjemky šarže
  mMAction.Items.Add('');                 //Pro Objednávka přijatá šarže
  mMAction.Items.Add('');                          //Pro objednávku vydanou šarže
  mMAction.Items.Add('');                       //Dodací list šarže
  mMAction.Items.Add('Vymaž data šaržže');
  mmAction.OnExecuteItem:= @CheckDocumentBatch;
                                  }
 {
    mmAction := Self.GetNewMultiAction;
  mmAction.ShowControl := True;
  mmAction.ShowMenuItem := True;
  mmAction.Caption := 'Dohledání dokladu SC';
  mmAction.Hint := 'Dohledání dokladu SC';
  mmAction.Category := 'tabList';
  mMAction.Items.Add('Pro vratku DL SC');
  mMAction.Items.Add('Pro vratku příjemky SC');
  mMAction.Items.Add('Pro Objednávka přijatá SC');
  mMAction.Items.Add('Pro objednávku vydanou SC');
  mMAction.Items.Add('Dodací list SC');
  mMAction.Items.Add('Vymaž data SC');
  mmAction.OnExecuteItem:= @CheckDocumentSC;
                                             }
    mmAction := Self.GetNewMultiAction;
  mmAction.ShowControl := True;
  mmAction.ShowMenuItem := True;
  mmAction.Caption := 'Dohledání dokladu';
  mmAction.Hint := 'Dohledání dokladu ';
  mmAction.Category := 'tabList';
  mMAction.Items.Add('Dohledání dokladu pomocí šarže');
  mMAction.Items.Add('Dohledání dokladu pomocí SC');
  mMAction.Items.Add('Dohledání příjemky pomocí batch');
  mMAction.Items.Add('');
  mMAction.Items.Add('');
  mMAction.Items.Add('Vyčisti data');

//  mMAction.Items.Add('Vymaž data SC');
  mmAction.OnExecuteItem:= @testnew;









    mmAction := Self.GetNewMultiAction;
  mmAction.ShowControl := True;
  mmAction.ShowMenuItem := True;
  mmAction.Caption := 'Vytvoření vratek pomocí šarže';
  mmAction.Hint := 'Vytvoření vratek pomocí šarže';
  mmAction.Category := 'tabList';
  mMAction.Items.Add('Vratky DL');
  mMAction.Items.Add('');
   mMAction.Items.Add('Vratky PR');
  mMAction.Items.Add('');
  mMAction.Items.Add('');
  mMAction.Items.Add('Vymaž data');
  mmAction.OnExecuteItem:= @CreateDocumentImport;

  mmAction := Self.GetNewMultiAction;
  mmAction.ShowControl := True;
  mmAction.ShowMenuItem := True;
  mmAction.Caption := 'Vytvoření vratek a DFV pomocí SC ';
  mmAction.Hint := 'Vytvoření vratek a DFV pomocí skladové karty';
  mmAction.Category := 'tabList';
  mMAction.Items.Add('Vratka a opravný daňový doklad');
  mMAction.Items.Add('');
  mMAction.Items.Add('');
  mMAction.Items.Add('');
  mMAction.Items.Add('');
  mMAction.Items.Add('Vymaž data');
  mmAction.OnExecuteItem:= @CreateDocumentImportSC;





  mmAction := Self.GetNewMultiAction;
  mmAction.ShowControl := True;
  mmAction.ShowMenuItem := True;
  mmAction.Caption := 'Korekce použitého množství ';
  mmAction.Hint := 'Korekce množství při částečném čerpání dokladu ';
  mmAction.Category := 'tabList';
  mMAction.Items.Add('Korekce množství');
//  mMAction.Items.Add('Vymaž data SC');
  mmAction.OnExecuteItem:= @correct;


  mmAction := Self.GetNewMultiAction;
  mmAction.ShowControl := True;
  mmAction.ShowMenuItem := True;
  mmAction.Caption := 'Ruční dohledání dokladu';
  mmAction.Hint := 'Ruční dohledání dokladu';
  mmAction.Category := 'tabList';
  mMAction.Items.Add('Pohyb šarže');
  mMAction.Items.Add('Pohyb skladové karty');

  mmAction.OnExecuteItem:= @rucne;




//end ;


  mmAction := Self.GetNewMultiAction;
  mmAction.ShowControl := True;
  mmAction.ShowMenuItem := True;
  mmAction.Caption := 'Opravný daňový doklad';
  mmAction.Hint := 'Vytvoření podkladů pro dobropisy';
  mmAction.Category := 'tabList';
  mMAction.Items.Add('Příprava dobropisů');
  mmAction.OnExecuteItem:= @Dobropis;



   mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Caption := 'Existující pohyby';
  mMAction.Hint := 'Pohyby položky';
  mMAction.Category := 'tablist,tabdetail';
  mMAction.OnExecuteItem := @ShowDocExecuteItem;
  mMAction.Items.Add('Pohyb šarže');
  mMAction.Items.Add('Pohyb SC');




end;







begin
end.