function NewDL(ABO: TNxCustomBusinessObject;mSite: TDynSiteForm;index:integer): string;
var
  mHead: TNxHeaderBusinessObject;
  mdocrowbatches:TNxCustomBusinessObject;
  i,ii,iii, mPosIndex: integer;
  mMonInput,mMonOutput,mBO_MonikerInput,mBO_MonikerOutput,mMon,mMonBatches: TNxCustomBusinessMonikerCollection;
  mRow, mNewRow: TNxCustomBusinessObject;
  mList: TStringList;
  mText: string;
  mImportMan: TNxDocumentImportManager;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  mCollRows,mMonInputBatches: TNxCustomBusinessMonikerCollection;
  mr,mDocLists,mSelectedRows:tstringlist;
  x,mIDoc:integer;
  mID_provozovna,mID_odberatel, mID_Docqueue_ID:string;
  mFind:boolean;
begin
  result := '';

  mDocLists:=tstringlist.create;
  mSelectedRows:= tstringlist.create;
  mID_odberatel:='';
  mID_provozovna:='';
  mMon := ABO.GetLoadedCollectionMonikerForFieldCode(ABO.GetFieldCode('ROWS'));

  for i := 0 to mMon.Count-1 do begin
        mRow := mMon.BusinessObject[i];
        if not nxisemptyoid(mRow.GetFieldValueAsString('X_ProvideRow_ID')) then begin
           mr:=tstringlist.create;
                  try
                  //   mi:=os.SQLExecute('update issuedorders2 set store_id=' + quotedstr('2Z00000101') + ' where id=' + quotedstr(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].X_ProvideRow_ID'))) ;
                     abo.ObjectSpace.SQLSelect('select ro2.Parent_ID,ro2.ID,ro.Firm_ID,Ro.FirmOffice_ID from receivedorders2 ro2 join receivedorders ro on ro.id=ro2.Parent_id where ro2.ID='
                           + quotedstr(mRow.GetFieldValueAsString('X_ProvideRow_ID')),mr) ;
                     if mr.count>0 then begin

                          mFind:=false;
                          for x:=0 to mDocLists.Count-1 do begin
                              if mDocLists.Strings[x]=copy(mr.Strings[0],1,10) then mFind:=true;
                          end;
                          if not mFind then begin
                                 mDocLists.add(copy(mr.Strings[0],1,10));
                                 mID_odberatel:=(copy(mr.Strings[0],24,10));
                                 mID_provozovna:=(copy(mr.Strings[0],36,10));
                          end;
                          mSelectedRows.add(copy(mr.Strings[0],12,10));

                     end;
                  finally
                      mr.free;
                  end;
        end;
   end;


          mID_Docqueue_ID:= 'J7N1000101';
 //         mstore_id:='3000000101';


       if mSelectedRows.count=0 then begin
            nxshowsimplemessage('není záznam',nil);
       end else begin
                    mInputParams := TNxParameters.Create;

                      if mID_Docqueue_ID<>'' then begin
                          mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                          mParam.AsString := mID_Docqueue_ID;
                      end;
                      if mID_odberatel<>'' then begin
                          mParam := mInputParams.GetOrCreateParam(dtString, 'Firm_ID');
                          mParam.AsString := mID_odberatel;
                      end;
                      if mID_provozovna<>'' then begin
                          mParam := mInputParams.GetOrCreateParam(dtString, 'FirmOffice_ID');
                          mParam.AsString := mID_provozovna;
                      end;
                      if index=0 then begin
                              if mSelectedRows.count>0 then begin
                                   mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedRows'); // jen povolene radky
                                   mParam.AsString := mSelectedRows.Text;
                              end;
                      end;

                      mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader'); // musi se z nejake hlavicky prebirat hlavickova data
                      mParam.AsString := mDocLists.Strings[0];

//                           nxshowsimplemessage('bb',nil);
                      mImportMan := NxCreateDocumentImportManager(abo.ObjectSpace, '01CPMINJW3DL342X01C0CX3FCC', '050I5SAOS3DL3ACU03KIU0CLP4');
                      try

                        for mIDoc:=0 to mDocLists.count-1 do begin
                             mImportMan.AddInputDocument(mDocLists.Strings[mIDoc]);
                        end;

                        mImportMan.LoadParams(mInputParams);
                        mImportMan.Execute;
                       // mImportMan.CheckOutputDocument;

  //                           nxshowsimplemessage('cc',nil);
                        mHead:=TnxHeaderBusinessObject(mImportMan.OutputDocument);


                        mMonOutput := mHead.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('Rows'));
                        mMon := ABO.GetLoadedCollectionMonikerForFieldCode(ABO.GetFieldCode('ROWS'));

                        for ii := 0 to mMonOutput.Count - 1 do begin
                              mBO_MonikerOutput:=mMonOutput.BusinessObject[ii].GetLoadedCollectionMonikerForFieldCode(mMonOutput.BusinessObject[ii].GetFieldCode('DocRowBatches'));
                                     for iii:=0 to mBO_MonikerOutput.Count-1 do begin
                                           mBO_MonikerOutput.BusinessObject[iii].MarkForDelete;
                                     end;
                        end;





                        for ii := 0 to mMonOutput.Count - 1 do begin
                              for i := 0 to mMon.Count-1 do begin
                                  if mMonOutput.BusinessObject[ii].GetFieldValueAsString('ProvideRow_ID')=mMon.BusinessObject[i].GetFieldValueAsString('X_ProvideRow_ID') then begin
                                       mMonOutput.BusinessObject[ii].setFieldValueAsFloat('Quantity',mMon.BusinessObject[i].getFieldValueAsFloat('Quantity')); //text bude  ...
                                       if mMonOutput.BusinessObject[ii].getFieldValueAsInteger('Storecard_ID.category')=2 then begin

                                                  mBO_MonikerInput:=mMon.BusinessObject[i].GetLoadedCollectionMonikerForFieldCode(mMon.BusinessObject[i].GetFieldCode('DocRowBatches'));
                                                  mBO_MonikerOutput:=mMonOutput.BusinessObject[ii].GetLoadedCollectionMonikerForFieldCode(mMonOutput.BusinessObject[ii].GetFieldCode('DocRowBatches'));
                                                                 for iii:=0 to mBO_MonikerInput.Count-1 do begin
                                                                                   mdocrowbatches:=mBO_MonikerOutput.AddNewObject;
                                                                                    mdocrowbatches.Prefill;
                                                                                    mdocrowbatches.setFieldValueAsstring('StoreBatch_ID',mBO_MonikerInput.BusinessObject[iii].GetFieldValueAsstring('StoreBatch_ID'));
                                                                                    mdocrowbatches.SetFieldValueAsFloat('Quantity',mBO_MonikerInput.BusinessObject[iii].GetFieldValueAsFloat('Quantity'));
                                                                                    mdocrowbatches.setFieldValueAsstring('QUnit',mBO_MonikerInput.BusinessObject[iii].getFieldValueAsString('QUnit'));
                                                                                    mdocrowbatches.SetFieldValueAsFloat('Unitrate',mBO_MonikerInput.BusinessObject[iii].GetFieldValueAsFloat('unitrate'));
                                                                 end;
                                       end;
                                  end;
                              end;

                        end;
                      finally   ;
                          mImportMan.free;
                      end;

       end;
                        mhead.ClearValidateErrors;      // ukládání DL
                                                   // if true then begin
                                                  if Not mhead.Validate() then begin
                                                        mList := TStringList.Create;
                                                        try
                                                           mhead.GetValidateErrors(mList);
                                                           mText := mList.Text;
                                                           NxToken(mText, '=');
                                                           MessageDlg('Automaticky vytvořeny DL nelze uložit z těchto důvodů:' + #13#10 + mText,

                                                           mtWarning, [mbOK], 0);
                                                         finally
                                                           mList.Free;
                                                         end;
                                                         mSite.ShowDynFormWithNewDocument('B50I5SAOS3DL3ACU03KIU0CLP4', mSite.SiteContext, mhead);
                                                         //mhead.refresh;
                                                        //msite.ActiveDataSet.RefreshCurrentItemMode;
                                                  end else begin
                                                        mhead.Save;
                                                        result:=mhead.oid;
                                                        mhead.refresh;
                                                        msite.ActiveDataSet.RefreshCurrentItemMode;
                                                        if index=0 then begin                         // vytvoření FV z DL
                                                              mInputParams := TNxParameters.Create;
                                                                  if mID_Docqueue_ID<>'' then begin
                                                                      mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                                                                      mParam.AsString := mID_Docqueue_ID;
                                                                  end;
                                                                  mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader'); // musi se z nejake hlavicky prebirat hlavickova data
                                                                  mParam.AsString := mhead.oid;
                                                                  mImportMan := NxCreateDocumentImportManager(abo.ObjectSpace, '050I5SAOS3DL3ACU03KIU0CLP4', 'O3BDOKTWEFD13ACM03KIU0CLP4');
                                                                  try
                                                                    mImportMan.AddInputDocument(mhead.OID);
                                                                    mImportMan.LoadParams(mInputParams);
                                                                    mImportMan.Execute;
                                                                    if Not mImportMan.OutputDocument.Validate() then begin        // ukládání FV
                                                                            mList := TStringList.Create;
                                                                            try
                                                                               mImportMan.OutputDocument.GetValidateErrors(mList);
                                                                               mText := mList.Text;
                                                                               NxToken(mText, '=');
                                                                               MessageDlg('Automaticky vytvořenou FV nelze uložit z těchto důvodů:' + #13#10 + mText,

                                                                               mtWarning, [mbOK], 0);
                                                                             finally
                                                                               mList.Free;
                                                                             end;
                                                                             mSite.ShowDynFormWithNewDocument('PLC2EX0BUJD13ACP03KIU0CLP4', mSite.SiteContext, mImportMan.OutputDocument);
                                                                             //mhead.refresh;
                                                                            //msite.ActiveDataSet.RefreshCurrentItemMode;
                                                                      end else begin
                                                                            mImportMan.OutputDocument.Save;
                                                                            result:=mImportMan.OutputDocument.oid;
                                                                            msite.ActiveDataSet.RefreshCurrentItemMode;
                                                                      end;
                                                                  finally
                                                                      mImportMan.free;
                                                                  end;
                                                        end;
                                                               NxShowSimpleMessage('Operace dokončena  ' + mhead.GetFieldValueAsstring('displayname') + ' byla vytvořena',nil);
                                                       // end;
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

procedure NewDLExecute(Sender: TObject;index:integer;);
var
  mSite: TDynSiteForm;
  mObj: TNxCustomBusinessObject;
  mID: string;
begin
  if Sender is TComponent then begin
    mSite := TComponent(Sender).DynSite;
    mObj := mSite.CurrentObject;
    try
      if Assigned(mObj) then
      begin
        mID := NewDL(mObj,msite,index);
      end;
    finally
    end;
  end;
end;





























function NewPRV(ABO: TNxCustomBusinessObject;mSite: TDynSiteForm): string;
var
  mDL: TNxCustomBusinessObject;
  i,ii, mPosIndex: integer;
  mMonInput,mMonOutput,mBO_MonikerInput,mBO_MonikerOutput: TNxCustomBusinessMonikerCollection;
  mRow, mNewRow,mdocrowbatches: TNxCustomBusinessObject;
  mList: TStringList;
  mText: string;
begin
  result := '';
  mDL := ABO.ObjectSpace.CreateObject('0P0I5SAOS3DL3ACU03KIU0CLP4');
  try
    mDL.New;
    mDL.Prefill;
    mDL.SetFieldValueAsString('Firm_ID', ABO.GetFieldValueAsString('Firm_ID'));
    mDL.SetFieldValueAsString('Description', ABO.GetFieldValueAsString('Description'));
    // DocQueue_ID se prebirat neda a v demodatech se ani se automaticky neprednastavi
    // (protoze obsahuji vice rad pro dodaci listy)
    // => pouzijeme OID rady DL z demodat - pro pouziti v jinych datech je treba
    // toto OID v kodu skriptu nahradit existujicim
    mDL.SetFieldValueAsString('DocQueue_ID', 'R7N1000101');
    // ted projdeme radky - nejlepe v poradi radek prijemky
    mMonInput := ABO.GetLoadedCollectionMonikerForFieldCode(ABO.GetFieldCode('ROWS'));
    mMonOutput := mDL.GetLoadedCollectionMonikerForFieldCode(mDL.GetFieldCode('ROWS'));

      for i := 0 to mMoninput.Count-1 do begin
        mRow := mMonInput.BusinessObject[i];
        mNewRow := mMonOutput.AddNewObject;
        mNewRow.SetFieldValueAsInteger('RowType', mRow.GetFieldValueAsInteger('RowType'));
        mNewRow.SetFieldValueAsString('Store_ID', mRow.GetFieldValueAsString('Store_ID'));
        mNewRow.SetFieldValueAsString('StoreCard_ID', mRow.GetFieldValueAsString('StoreCard_ID'));
        mNewRow.SetFieldValueAsString('QUnit', mRow.GetFieldValueAsString('QUnit'));
        mNewRow.SetFieldValueAsFLoat('UnitRate', mRow.GetFieldValueAsFloat('UnitRate'));
        mNewRow.SetFieldValueAsFLoat('Quantity', mRow.GetFieldValueAsFloat('Quantity'));
        mNewRow.SetFieldValueAsString('Text', mRow.GetFieldValueAsString('Text'));
        mNewRow.SetFieldValueAsString('Division_ID', mRow.GetFieldValueAsString('Division_ID'));
        mNewRow.SetFieldValueAsString('BusOrder_ID', mRow.GetFieldValueAsString('BusOrder_ID'));
        mNewRow.SetFieldValueAsString('BusTransaction_ID', mRow.GetFieldValueAsString('BusTransaction_ID'));
        if mNewRow.getFieldValueAsInteger('StoreCard_ID.Category')=2 then begin
            mBO_MonikerInput:=mRow.GetLoadedCollectionMonikerForFieldCode(mRow.GetFieldCode('DocRowBatches'));
            mBO_MonikerOutput:=mNewRow.GetLoadedCollectionMonikerForFieldCode(mNewRow.GetFieldCode('DocRowBatches'));
                           for ii:=0 to mBO_MonikerInput.Count-1 do begin
                                             mdocrowbatches:=mBO_MonikerOutput.AddNewObject;

                                                                          mdocrowbatches.Prefill;
                                                                          mdocrowbatches.setFieldValueAsstring('QUnit',mBO_MonikerInput.BusinessObject[ii].getFieldValueAsString('QUnit'));
                                                                          mdocrowbatches.SetFieldValueAsFloat('Unitrate',mBO_MonikerInput.BusinessObject[ii].GetFieldValueAsFloat('unitrate'));
                                                                          mdocrowbatches.SetFieldValueAsFloat('Quantity',mBO_MonikerInput.BusinessObject[ii].GetFieldValueAsFloat('Quantity'));
                                                                          mdocrowbatches.setFieldValueAsstring('StoreBatch_ID',mBO_MonikerInput.BusinessObject[ii].GetFieldValueAsstring('StoreBatch_ID'));
                           end;
        end;
      end;


    mDL.ClearValidateErrors;
    if Not mDL.Validate() then begin
      mList := TStringList.Create;
      try
        mDL.GetValidateErrors(mList);
        mText := mList.Text;
        NxToken(mText, '=');
        MessageDlg('Automaticky vytvořenou PRV nelze uložit z těchto důvodů:' + #13#10 + mText,
          mtWarning, [mbOK], 0);
      finally
        mList.Free;
      end;
       mSite.ShowDynFormWithNewDocument('BD0I5SAOS3DL3ACU03KIU0CLP4', mSite.SiteContext, mDL);
    end else begin
      mSite.ShowDynFormWithNewDocument('BD0I5SAOS3DL3ACU03KIU0CLP4', mSite.SiteContext, mDL);
//      mDL.Save;
      result := mDL.OID;
    end;
  finally
    mDL.Free;
  end;
end;

procedure NewPRVExecute(Sender: TObject);
var
  mSite: TDynSiteForm;
  mObj: TNxCustomBusinessObject;
  mID: string;
begin
  if Sender is TComponent then begin
    mSite := TComponent(Sender).DynSite;
    mObj := mSite.CurrentObject;
    try
      if Assigned(mObj) then
      begin
        mID := NewPRV(mObj,msite);
      end;
    finally
    end;
  end;
end;



procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TAction;
  mMAction: TMultiAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Nová PRV z PR s šarží';
  mAction.Hint := 'Vytvoří novou Převodku výdek podle aktuální příjemky.';
  mAction.Category := 'tabDetail, tabList';
  mAction.OnExecute := @NewPRVExecute;

  mmAction := Self.GetNewMultiAction;
  mmAction.ShowControl := True;
  mmAction.ShowMenuItem := True;
  mmAction.Caption := 'Nová DL z PR s čerpáním OP';
  mmAction.Hint := 'Nová DL z PR s čerpáním OP';
  mmAction.Category := 'tabList';
  mMAction.Items.Add('Vytvoří nový DL podle aktuální příjemky na celou OP a vyfakturuje.');
  mMAction.Items.Add('Vytvoří nový DL podle aktuální příjemky a vyčerpá OP.');
  mmAction.OnExecute:= @NewDLExecute;
end;

begin
end.