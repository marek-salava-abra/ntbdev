uses '.API', '.const';
{POST_TarifTrida}

function POST_PLMSalaryClasses(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
 mBO:TNxCustomBusinessObject;
 mBO_ID:string;
begin
  Result := TJSONSuperObject.Create;
  mBO_ID:=AContext.SQLSelectFirstAsString('Select id from PLMSalaryClasses where code='+Quotedstr(AInput.S['Code']),'');
  if NxIsEmptyOID(mBO_ID) then begin
    mBO:=AContext.GetObjectSpace.CreateObject(Class_PLMSalaryClass);
    mBO.New;
    mBO.Prefill;
    mBO.SetFieldValueAsString('Code',AInput.S['Code']);
    mBO.SetFieldValueAsFloat('HourlyRate',aInput.D['HourlyRate']);
    mBO.SetFieldValueAsBoolean('X_SynchronizedCZ', True);
    mbo.save;
    Result.S['ID']:=mBO.OID;
    Result.S['Code']:=mBO.GetFieldValueAsString('Code');
    Result.D['HourlyRate']:=mBO.GetFieldValueAsFloat('HourlyRate');
    mbo.free;
  end else begin
    mBO:=AContext.GetObjectSpace.CreateObject(Class_PLMSalaryClass);
    mBO.Load(mBO_ID,nil);
    mBO.SetFieldValueAsFloat('HourlyRate',aInput.D['HourlyRate']);
    mBO.SetFieldValueAsBoolean('X_SynchronizedCZ', True);
    mBO.save;
    Result.S['ID']:=mBO.OID;
    Result.S['Code']:=mBO.GetFieldValueAsString('Code');
    Result.D['HourlyRate']:=mBO.GetFieldValueAsFloat('HourlyRate');
    mbo.free;
  end;
end;

function POST_BillsOfDelivery(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
  mHeaderBO, mRowBO, mDRBBO, mBODRow, mLog, mBatchBO:TNxCustomBusinessObject;
  i,j,k:integer;
  mRows, mDRBRows:TNxCustomBusinessMonikerCollection;
  mOS:TNxCustomObjectSpace;
  mIORowList, mIOList, mROList, mLogList:tstringlist;
  mOrder_ID, mStoreBatch_ID, mDocQueue_ID, mStore_ID, mStoreCard_ID, mLogStr, mBOD_SALES_ID, mReceipt_SALES_ID, mOutgoingTransfer_ID, mIncomingTransfer_ID:string;
  mImportManager: TNxDocumentImportManager;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  mReceiptCard_ID:string;
begin
  Result:=TJSONSuperObject.Create;
  mOS:=AContext.GetObjectSpace;
  mLogStr:= '';
  if not(NxIsEmptyOID(AInput.S['BillOfDelivery_ID'])) then
   mReceiptCard_ID:=mOS.SQLSelectFirstAsString('SELECT a.id FROM StoreDocuments A WHERE A.DocumentType='+Quotedstr('20')+
                                               ' AND ((exists (SELECT 1 FROM USERDATA WHERE FIELDCODE=2000031 AND CLSID='+
                                               QuotedStr('E03ZNUMDTCC4PDAUIEY1MBTJC0')+' AND ID = A.ID AND (STRINGFIELDVALUE LIKE '+Quotedstr(AInput.S['BillOfDelivery_ID'])+')))) ','');
  if NxIsEmptyOID(mReceiptCard_ID) then begin
  try
    if AInput.A['Rows'].Length>0 then begin
      mDocQueue_ID:=mOS.SQLSelectFirstAsString('Select id from docqueues where documenttype=''20'' and hidden=''N'' and code='+QuotedStr(AInput.S['ReceiptCardCode']),'');
      if NxIsEmptyOID(mDocQueue_ID) then mDocQueue_ID:='H7N1000101';
      mHeaderBO:=mOS.CreateObject(Class_ReceiptCard);
      mHeaderBO.New;
      mheaderbo.Prefill;
      mHeaderBO.SetFieldValueAsString('DocQueue_ID',mDocQueue_ID);
      mHeaderBO.SetFieldValueAsString('U_CZBillOfDelivery_ID',AInput.S['BillOfDelivery_ID']);
      mHeaderBO.SetFieldValueAsString('U_DL',AInput.S['ExternalNumber']);
      mHeaderBO.SetFieldValueAsString('U_EXT_cislo',AInput.S['ExternalNumber']);
      mHeaderBO.SetFieldValueAsBoolean('X_ZAPI',true);

      mHeaderBO.SetFieldValueAsString('Firm_ID',mOS.SQLSelectFirstAsString('Select id from firms where firm_id is null and hidden='
        +QuotedStr('N')+' and orgidentnumber='+QuotedStr('26730804'),''));
      mHeaderBO.SetFieldValueAsInteger('TradeType',2);

      //mHeaderBO.SetFieldValueAsString('IntrastatDeliveryTerm_ID','G000000000');   //podmínka DAP pro SPPT a SPVM
      mHeaderBO.SetFieldValueAsString('IntrastatDeliveryTerm_ID','D000000000');
      mHeaderBO.SetFieldValueAsString('IntrastatTransactionType_ID','1000000000');
      mHeaderBO.SetFieldValueAsString('IntrastatTransportationType_ID','2000000000');
      mHeaderBO.SetFieldValueAsString('Country_ID','00000CZ000');
      mHeaderBO.SetFieldValueAsString('Description',AnsiLeftStr(AInput.S['ExternalNumber']+' - '+AInput.S['Description'],50));
      mHeaderBO.SetFieldValueAsString('X_ExternalDocument',AInput.S['ExternalNumber']);

      for i:=0 to AInput.A['Rows'].Length-1 do begin
      {
        if (NxIsEmptyOID(AInput.A['Rows'].O[i].S['XProvideRowID'])) and (AInput.A['Rows'].O[i].I['RowType']=3) then begin
          mRows:= mHeaderBO.GetLoadedCollectionMonikerForFieldCode(mHeaderBO.GetFieldCode('Rows'));
          mRowBO:= mRows.AddNewObject;
          mBODRow:= mOS.CreateObject(Class_BillOfDeliveryRow);
          try
            mBODRow.Load(AInput.A['Rows'].O[i].S['BODRowID'], nil);

            mRowBO.SetFieldValueAsInteger('RowType', 3);
            mRowBO.SetFieldValueAsString('Store_ID' , mBODRow.GetFieldValueAsString('Store_ID'));
            mRowBO.SetFieldValueAsString('StoreCard_ID' , mBODRow.GetFieldValueAsString('StoreCard_ID'));
            mRowBO.SetFieldValueAsFloat('Quantity',AInput.A['Rows'].O[i].D['Quantity']);
            mRowBO.SetFieldValueAsFloat('UnitPrice',0);
            mRowBO.SetFieldValueAsFloat('TotalPrice',0);
            mRowBO.SetFieldValueAsString('X_StoreDocuments2_ID',AInput.A['Rows'].O[i].S['BODRowID']);

            if AInput.A['Rows'].O[i].A['DocRowBatches'].Length>0 then begin
              mDRBRows:=mRowBO.GetLoadedCollectionMonikerForFieldCode(mRowBO.GetFieldCode('DocRowBatches'));
              for k:=0 to AInput.A['Rows'].O[i].A['DocRowBatches'].Length-1 do begin
                mStoreBatch_ID:=mOS.SQLSelectFirstAsString(
                  ' SELECT ID FROM StoreBatches '+
                  ' WHERE StoreCard_ID='+QuotedStr(mRowBO.GetFieldValueAsString('StoreCard_ID'))+
                  ' AND Name='+QuotedStr(AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].S['StoreBatchName']),'');
                if NxIsEmptyOID(mStoreBatch_ID) then begin
                  mDRBBO:=mDRBRows.AddNewObject;
                  mDRBBO.SetFieldValueAsBoolean('NewBatch',True);
                  mDRBBO.SetFieldValueAsString('NewBatchName',AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].S['StoreBatchName']);
                  mDRBBO.SetFieldValueAsDateTime('NewBatchExpirationDate$Date',AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].DT8601['Expiry']);
                  mDRBBO.SetFieldValueAsString('NewBatchSpecification',AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].S['StoreBatchSpecification']);
                  mDRBBO.SetFieldValueAsFloat('Quantity',AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].D['Quantity']);
                end else begin
                  mDRBBO:=mDRBRows.AddNewObject;
                  mDRBBO.SetFieldValueAsBoolean('NewBatch',False);
                  mDRBBO.SetFieldValueAsString('StoreBatch_ID',mStoreBatch_ID);
                  mDRBBO.SetFieldValueAsFloat('Quantity',AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].D['Quantity']);
                end;
              end;
            end;
          finally
            mBODRow.Free;
          end;
        end;
        }
        if not(NxIsEmptyOID(AInput.A['Rows'].O[i].S['XProvideRowID'])) and (AInput.A['Rows'].O[i].I['RowType']=3) then begin
          mIORowList:=TStringList.create;
          mIOList:=TStringList.create;
          mIORowList.Add(AInput.A['Rows'].O[i].S['XProvideRowID']);
          //mOrder_ID:=mOS.SQLSelectFirstAsString('Select parent_id from issuedorders2 where id='+QuotedStr(AInput.A['Rows'].O[i].S['XProvideRowID']),'');
          mOrder_ID:= mOS.SQLSelectFirstAsString(
            ' Select parent_id from issuedorders2 '+
            ' where ((quantity-deliveredquantity)>0) '+
            ' and id='+QuotedStr(AInput.A['Rows'].O[i].S['XProvideRowID']),'');

          if NxIsEmptyOID(mOrder_ID) then begin
            mRows:= mHeaderBO.GetLoadedCollectionMonikerForFieldCode(mHeaderBO.GetFieldCode('Rows'));
            mStore_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM Stores WHERE Hidden = ''N'' AND Code = '+QuotedStr(AInput.S['StoreCode']));
            mStoreCard_ID:= mOS.SQLSelectFirstAsString(
              ' SELECT ID FROM StoreCards '+
              ' WHERE Hidden = ''N'' '+
                cSQL_X_AKTIVNI +
              ' AND Code = '+QuotedStr(AInput.A['Rows'].O[i].S['StoreCardCode']));

            mRowBO:= mRows.AddNewObject;
            mRowBO.SetFieldValueAsInteger('RowType', 3);
            mRowBO.SetFieldValueAsString('Store_ID' , mStore_ID);
            mRowBO.SetFieldValueAsString('StoreCard_ID' , mStoreCard_ID);
            mRowBO.SetFieldValueAsFloat('Quantity',AInput.A['Rows'].O[i].D['Quantity']);
            mRowBO.SetFieldValueAsFloat('UnitPrice',0);
            mRowBO.SetFieldValueAsFloat('TotalPrice',0);
            mRowBO.SetFieldValueAsString('X_StoreDocuments2_ID',AInput.A['Rows'].O[i].S['BODRowID']);
            mRowBO.SetFieldValueAsString('Division_ID', '5O10000101');  //SK

            mLogStr:= mLogStr + nxCrLf + AInput.S['ExternalNumber']+'|'+AInput.A['Rows'].O[i].S['StoreCardCode'];

            if AInput.A['Rows'].O[i].A['DocRowBatches'].Length>0 then begin
              mLogStr:= mLogStr + nxCrLf + 'Šarže: ';
              mDRBRows:=mRowBO.GetLoadedCollectionMonikerForFieldCode(mRowBO.GetFieldCode('DocRowBatches'));
              for k:=0 to AInput.A['Rows'].O[i].A['DocRowBatches'].Length-1 do begin
                mStoreBatch_ID:=mOS.SQLSelectFirstAsString(
                  ' SELECT ID FROM StoreBatches '+
                  ' WHERE StoreCard_ID='+QuotedStr(mRowBO.GetFieldValueAsString('StoreCard_ID'))+
                  ' AND Name='+QuotedStr(AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].S['StoreBatchName']),'');

                mLogStr:= mLogStr + nxCrLf + AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].S['StoreBatchName'];

                if NxIsEmptyOID(mStoreBatch_ID) then begin
                  {mDRBBO:=mDRBRows.AddNewObject;
                  mDRBBO.SetFieldValueAsBoolean('NewBatch',True);
                  mDRBBO.SetFieldValueAsString('NewBatchName',AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].S['StoreBatchName']);
                  mDRBBO.SetFieldValueAsDateTime('NewBatchExpirationDate$Date',AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].DT8601['Expiry']);
                  mDRBBO.SetFieldValueAsString('NewBatchSpecification',AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].S['StoreBatchSpecification']);
                  mDRBBO.SetFieldValueAsFloat('Quantity',AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].D['Quantity']);}
                  mBatchBO:=mOS.CreateObject(Class_StoreBatch);
                  mBatchBO.New;
                  mBatchBO.Prefill;
                  mBatchBO.SetFieldValueAsString('StoreCard_ID', mRowBO.GetFieldValueAsString('StoreCard_ID'));
                  mBatchBO.SetFieldValueAsString('Name',AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].S['StoreBatchName']);
                  mBatchBO.SetFieldValueAsString('Specification', AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].S['StoreBatchSpecification']);
                  mBatchBO.SetFieldValueAsDateTime('ExpirationDate$DATE', AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].DT8601['Expiry']);
                  mBatchBO.save;
                  mStoreBatch_ID:=mBatchBO.OID;
                  mBatchBO.free;
                  mDRBBO:=mDRBRows.AddNewObject;
                  mDRBBO.SetFieldValueAsBoolean('NewBatch',False);
                  mDRBBO.SetFieldValueAsString('StoreBatch_ID',mStoreBatch_ID);
                  mDRBBO.SetFieldValueAsFloat('Quantity',AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].D['Quantity']);
                end else begin
                  mDRBBO:=mDRBRows.AddNewObject;
                  mDRBBO.SetFieldValueAsBoolean('NewBatch',False);
                  mDRBBO.SetFieldValueAsString('StoreBatch_ID',mStoreBatch_ID);
                  mDRBBO.SetFieldValueAsFloat('Quantity',AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].D['Quantity']);
                end;
              end;
            end;
            mLogStr:= mLogStr + nxCrLf + '--------------------';


          end else begin
            mIOList.Add(mOrder_ID);
            mInputParams := TNxParameters.Create;
            mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedRows'); // jen povolene radky
            mParam.AsString := mIORowList.Text;
            mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
            mParam.AsString := mOrder_ID;
            mImportManager := NxCreateDocumentImportManager(mOS, Class_IssuedOrder, Class_ReceiptCard);
            try
              mImportManager.OutputDocument := mHeaderBO;
              mImportManager.AddInputDocuments(mIOList);
              mImportManager.LoadParams(mInputParams);
              //mImportManager.ExecuteWizard(mSite);
              mImportManager.Execute;
              //mImportManager.CheckOutputDocument;
              //mImportManager.OutputDocument.Save;
            except
             //NxShowSimpleMessage(ExceptionMessage,mSite);
            end;
              mHeaderBO.SetFieldValueAsString('Firm_ID',mOS.SQLSelectFirstAsString('Select id from firms where firm_id is null and hidden='
                +QuotedStr('N')+' and orgidentnumber='+QuotedStr('26730804'),''));
              mHeaderBO.SetFieldValueAsInteger('TradeType',2);
              mHeaderBO.SetFieldValueAsString('Description',AnsiLeftStr(AInput.S['ExternalNumber']+' - '+AInput.S['Description'],50));
              mHeaderBO.SetFieldValueAsString('X_ExternalDocument',AInput.S['ExternalNumber']);
            mRows:=mHeaderBO.GetLoadedCollectionMonikerForFieldCode(mHeaderBO.GetFieldCode('Rows'));
            for j:=0 to mRows.Count-1 do begin
              mRowBO:=mRows.BusinessObject[j];
              if mRowBO.GetFieldValueAsString('ProvideRow_ID')=AInput.A['Rows'].O[i].S['XProvideRowID'] then begin
                mRowBO.SetFieldValueAsString('X_StoreDocuments2_ID',AInput.A['Rows'].O[i].S['BODRowID']);
                mRowBO.SetFieldValueAsFloat('Quantity',AInput.A['Rows'].O[i].D['Quantity']);
                mRowBO.SetFieldValueAsFloat('UnitPrice',0);
                mRowBO.SetFieldValueAsFloat('TotalPrice',0);
                mRowBO.SetFieldValueAsBoolean('ToIntrastat',true);
                mRowBO.SetFieldValueAsBoolean('IntrastatTransport',true);
                if AInput.A['Rows'].O[i].A['DocRowBatches'].Length>0 then begin
                  mDRBRows:=mRowBO.GetLoadedCollectionMonikerForFieldCode(mRowBO.GetFieldCode('DocRowBatches'));
                  for k:=0 to AInput.A['Rows'].O[i].A['DocRowBatches'].Length-1 do begin
                    mStoreBatch_ID:=mOS.SQLSelectFirstAsString('Select id from StoreBatches where storecard_id='+
                                                              QuotedStr(mRowBO.GetFieldValueAsString('StoreCard_ID'))+
                                                              ' and name='+QuotedStr(AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].S['StoreBatchName']),'');
                    if NxIsEmptyOID(mStoreBatch_ID) then begin
                      {mDRBBO:=mDRBRows.AddNewObject;
                      mDRBBO.SetFieldValueAsBoolean('NewBatch',True);
                      mDRBBO.SetFieldValueAsString('NewBatchName',AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].S['StoreBatchName']);
                      mDRBBO.SetFieldValueAsDateTime('NewBatchExpirationDate$Date',AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].DT8601['Expiry']);
                      mDRBBO.SetFieldValueAsString('NewBatchSpecification',AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].S['StoreBatchSpecification']);
                      mDRBBO.SetFieldValueAsFloat('Quantity',AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].D['Quantity']); }
                      mBatchBO:=mOS.CreateObject(Class_StoreBatch);
                      mBatchBO.New;
                      mBatchBO.Prefill;
                      mBatchBO.SetFieldValueAsString('StoreCard_ID', mRowBO.GetFieldValueAsString('StoreCard_ID'));
                      mBatchBO.SetFieldValueAsString('Name',AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].S['StoreBatchName']);
                      mBatchBO.SetFieldValueAsString('Specification', AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].S['StoreBatchSpecification']);
                      mBatchBO.SetFieldValueAsDateTime('ExpirationDate$DATE', AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].DT8601['Expiry']);
                      mBatchBO.save;
                      mStoreBatch_ID:=mBatchBO.OID;
                      mBatchBO.free;
                      mDRBBO:=mDRBRows.AddNewObject;
                      mDRBBO.SetFieldValueAsBoolean('NewBatch',False);
                      mDRBBO.SetFieldValueAsString('StoreBatch_ID',mStoreBatch_ID);
                      mDRBBO.SetFieldValueAsFloat('Quantity',AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].D['Quantity']);
                    end else begin
                      mDRBBO:=mDRBRows.AddNewObject;
                      mDRBBO.SetFieldValueAsBoolean('NewBatch',False);
                      mDRBBO.SetFieldValueAsString('StoreBatch_ID',mStoreBatch_ID);
                      mDRBBO.SetFieldValueAsFloat('Quantity',AInput.A['Rows'].O[i].A['DocRowBatches'].O[k].D['Quantity']);
                    end;
                  end;
                end;
              end;
            end;
          end;
        end;
      end;

      mHeaderBO.save;
      mReceipt_SALES_ID:= mHeaderBO.OID;

      Result.S['status']:='ok';
      Result.S['statusMessage']:='';
      Result.S['DisplayName']:=mHeaderBO.DisplayName;
      mHeaderBO.free;

      if not(NxIsBlank(mLogStr)) then begin
        mLog:=mOS.CreateObject(Class_PRFLog);
        try
          mLog.new;
          mlog.prefill;
          mLog.SetFieldValueAsString('DocQueue_ID','~S00000503');
          mLog.SetFieldValueAsString('Code', 'BezOV');
          mLog.SetFieldValueAsString('Note', 'K těmto kartám nebyly dohledány objednávky vydané' + nxCrLf + mLogStr);
          mlog.save;
        finally
          mLog.Free;
        end;
      end;
    end;

    if AInput.S['BODType'] <> 'VYROBA' then
    begin
      mROList:= TStringList.Create;
      mLogList:= TStringList.Create;
      try
        try
          mOS.SQLSelect(Format(
            ' SELECT DISTINCT ROIO.SourceHeader_ID FROM ReceivedOrdersToIssuedOrders ROIO '+
            ' WHERE ROIO.TargetHeader_ID = ''%s'' ',
            [mOrder_ID]), mROList);

          if mROList.Count = 0 then
          begin
            mLogList.Add('Nepodařilo se dohledat žádnou OP k OV s ID: '+mOrder_ID);
            RaiseException(mLogList.Text);
          end;

          //CASE abychom rozlišili o jakou variantu DL se jedná a rozhodneme se jakou akci dál použít
          case AInput.S['BODType'] of
            'OBCHOD':
              begin
                mBOD_SALES_ID:= CreateBillOfDelivery(mOS, mReceipt_SALES_ID, mROList, mLogList);
                if NxIsEmptyOID(mBOD_SALES_ID) then
                  RaiseException(mLogList.Text);
              end;
            'PREVOD':
              begin
                mOutgoingTransfer_ID:= CreateOutgoingTransfer(mOS, mReceipt_SALES_ID, mROList, mLogList);
                if NxIsEmptyOID(mOutgoingTransfer_ID) then
                  RaiseException(mLogList.Text);

                mIncomingTransfer_ID:= CreateIncomingTransfer(mos, mOutgoingTransfer_ID, mROList, mLogList);
                if NxIsEmptyOID(mIncomingTransfer_ID) then
                  RaiseException(mLogList.Text);
              end;
          end;

        except
          Result.S['status']:='error';
          Result.S['statusMessage']:= ExceptionMessage;
          Result.S['DisplayName']:='';
        end;
      finally
        mROList.Free;
        mLogList.Free;
      end;
    end;

 except
    Result.S['status']:='error';
    Result.S['statusMessage']:= Result.S['statusMessage'] + ExceptionMessage;
    Result.S['DisplayName']:='';
  end;
 end else begin
   mHeaderBO:=mOS.CreateObject(Class_ReceiptCard);
   mHeaderbo.Load(mReceiptCard_ID,nil);
   Result.S['status']:='ok';
   Result.S['statusMessage']:='Již synchronizováno';
   Result.S['DisplayName']:=mHeaderBO.DisplayName;
   mHeaderBO.free;
 end;
end;



{POST_SkladoveMenu}

function POST_StoreMenu(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
   mBO, mBOSM:TNxCustomBusinessObject;
   mBO_ID, mParent_ID:string;
   i: integer;
begin
  Result := TJSONSuperObject.Create;
  //AInput.SaveToFile('c:\AbraGenSK\test.json');
  //mBO_ID:=AContext.SQLSelectFirstAsString('SELECT ID FROM StoreMenu WHERE Text='+Quotedstr(AInput.S['OrigText'])+' AND PosIndex='+IntToStr(AInput.I['OrigPos']),'');
  mBO_ID:= GetStoreMenuID(AContext.GetObjectSpace, AInput.S['OrigText'], AInput.S['FullPath']);

  mBO:=AContext.GetObjectSpace.CreateObject(Class_StoreMenuItem);
  try
    if NxIsEmptyOID(mBO_ID) then begin
      mBO.New;
      mBO.Prefill;
    end else begin
      mBO.Load(mBO_ID,nil);
    end;
    mParent_ID:= GetStoreMenuID(AContext.GetObjectSpace, AInput.S['ParentText'], AInput.S['ParentFullPath']);

    mBO.SetFieldValueAsString('Text', AInput.S['Text']);
    mBO.SetFieldValueAsInteger('PosIndex', AInput.I['PosIndex']);
    mBO.SetFieldValueAsString('Parent_ID', mParent_ID);
    mBO.SetFieldValueAsBoolean('Hidden', AInput.B['Hidden']);
    mBO.SetFieldValueAsString('X_EN', AInput.S['X_EN']);
    mBO.SetFieldValueAsString('X_DE', AInput.S['X_DE']);
    mBO.SetFieldValueAsString('X_SK', AInput.S['X_SK']);
    mBO.SetFieldValueAsString('X_PL', AInput.S['X_PL']);
    mBO.SetFieldValueAsString('X_RU', AInput.S['X_RU']);
    mBO.SetFieldValueAsString('X_HU', AInput.S['X_HU']);
    mBO.SetFieldValueAsString('X_AT', AInput.S['X_AT']);
    mBO.SetFieldValueAsString('X_FR', AInput.S['X_FR']);
    mBO.SetFieldValueAsString('X_DK', AInput.S['X_DK']);
    //mBO.SetFieldValueAsString('X_CZ', AInput.S['X_CZ']);
    mBO.SetFieldValueAsString('X_TypMenu', AInput.S['X_TypMenu']);
    mBO.SetFieldValueAsString('X_Cesta_piktogram_CZ', AInput.S['X_Cesta_piktogram_CZ']);
    mBO.SetFieldValueAsString('X_Cesta_piktogram_EN', AInput.S['X_Cesta_piktogram_EN']);
    //mBO.SetFieldValueAsString('X_Pristup', AInput.S['X_Pristup']);
    mBO.SetFieldValueAsFloat('X_Koeficient_oddeleni_CZ_B2C', AInput.D['X_Koeficient_oddeleni_CZ_B2C']);
    mBO.SetFieldValueAsFloat('X_Koeficient_oddeleni_CZ_B2B', AInput.D['X_Koeficient_oddeleni_CZ_B2B']);
    mBO.SetFieldValueAsFloat('X_Koeficient_oddeleni_EN_B2C', AInput.D['X_Koeficient_oddeleni_EN_B2C']);
    mBO.SetFieldValueAsFloat('X_Koeficient_oddeleni_EN_B2B', AInput.D['X_Koeficient_oddeleni_EN_B2B']);
    mBO.SetFieldValueAsFloat('X_DPH', AInput.D['X_DPH']);
    mBO.SetFieldValueAsFloat('X_VAT', AInput.D['X_VAT']);
    mBO.SetFieldValueAsBoolean('X_Eshop', AInput.B['X_Eshop']);
    mBO.SetFieldValueAsBoolean('X_SynchronizedCZ', True);
    mBO.SetFieldValueAsString('Country_ID',AContext.GetObjectSpace.SQLSelectFirstAsString('Select id from countries where code='
        +QuotedStr(AInput.S['CountryCode']),'00000SK000'));
    mBO.save;

    Result.S['ID']:=mBO.OID;
    Result.S['Text']:=mBO.GetFieldValueAsString('Text');
    Result.I['PosIndex']:=mBO.GetFieldValueAsInteger('PosIndex');
  finally
    mBO.free;
  end;
end;

function POST_StoreCards(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
   mBO, mUnit, mEAN, mSCParamBO, mStoreContainerBO:TNxCustomBusinessObject;
   mUnits, mEANs, mStoreContainers: TNxCustomBusinessMonikerCollection;
   mBO_ID, mMessage, mMaterial_ID, mParam_ID, mRoll_ID, mStoreMenu_ID, mMainSupplier_ID, mQuantityDiscount_ID, mStoreAssortment_ID, mIntrastat_ID, mExistingEAN_ID: string;
   mTypProduktu_ID, mDruh_ID, mVelikost_ID, mBarva_ID: string;
   mExistingContainer_ID, mContainerCard_ID, mLog: string;
   i, j, k, l: integer;
   mUnitExists: boolean;
   mParamList, mMaterList:TStringList;
   mOS:TNxCustomObjectSpace;
begin
  Result := TJSONSuperObject.Create;
  mMessage:='';
  mLog:= '';

  mOS:=AContext.GetObjectSpace;
  mBO_ID:=AContext.SQLSelectFirstAsString('SELECT ID FROM StoreCards WHERE hidden='+QuotedStr('N')+ cSQL_X_AKTIVNI +' and Code='+Quotedstr(AInput.A['data'].O[0].S['Code']),'');
  try
    mBO:=AContext.GetObjectSpace.CreateObject(Class_StoreCard);
    if NxIsEmptyOID(mBO_ID) then begin
      mBO.New;
      mBO.Prefill;
      mBO.SetFieldValueAsInteger('Category', AInput.A['data'].O[0].I['Category']);    //1 ??
      mBO.SetFieldValueAsString('Code', AInput.A['data'].O[0].S['Code']);
      mBO.SetFieldValueAsString('StoreCardCategory_ID', '~S00000101'); //Nová karta          8000000101  MAT
      mBO.SetFieldValueAsString('VATRate_ID', '02300X0000');           //20%
      //Skladové menu nastavujeme pouze u nové synchronizace
      mStoreMenu_ID:= GetStoreMenuID(AContext.GetObjectSpace, AInput.S['Text'], AInput.A['data'].O[0].S['StoreMenuItemFullPath']);
      mBO.SetFieldValueAsString('StoreMenuItem_ID', mStoreMenu_ID);
      //Sortimentní skupinu nastavujeme pouze u nové synchronizace
      mStoreAssortment_ID:= AContext.SQLSelectFirstAsString('SELECT ID FROM StoreAssortmentGroups WHERE Code = '+QuotedStr(AInput.A['data'].O[0].S['StoreAssortmentGroupCode']));
      mBO.SetFieldValueAsString('StoreAssortmentGroup_ID', mStoreAssortment_ID);
    end else begin
      mBO.Load(mBO_ID,nil);
    end;

    //mBO.SetFieldValueAsString('Name',           AInput.A['data'].O[0].S['Name']);
    mBO.SetFieldValueAsString('ForeignName',    AInput.A['data'].O[0].S['ForeignName']);
    mBO.SetFieldValueAsString('Specification',  AInput.A['data'].O[0].S['Specification']);
    mBO.SetFieldValueAsString('Specification2', AInput.A['data'].O[0].S['Specification2']);
    mBO.SetFieldValueAsBoolean('X_Aktivni',     AInput.A['data'].O[0].B['X_Aktivni']);
    mBO.SetFieldValueAsBoolean('IsProduct',     AInput.A['data'].O[0].B['IsProduct']);
    mBO.SetFieldValueAsBoolean('IsScalable',    AInput.A['data'].O[0].B['IsScalable']);
    mBO.SetFieldValueAsBoolean('NonStockType',  AInput.A['data'].O[0].B['NonStockType']);
    mBO.SetFieldValueAsString('Note',           AInput.A['data'].O[0].S['Note']);
    mBO.SetFieldValueAsInteger('X_label_type',  AInput.A['data'].O[0].I['LabelType']);

    //mMainSupplier_ID:= AContext.SQLSelectFirstAsString('SELECT ID FROM Firms WHERE Hidden =''N'' AND Firm_ID is NULL AND Code ='+QuotedStr(AInput.A['data'].O[0].S['MainSupplierCode']));
    //mBO.SetFieldValueAsString('MainSupplier_ID', mMainSupplier_ID);
    mBO.SetFieldValueAsString('MainUnitCode',   AInput.A['data'].O[0].S['MainUnitCode']);
    mBO.SetFieldValueAsBoolean('UseOutOfStockBatchDelivery',  AInput.A['data'].O[0].B['UseOutOfStockBatchDelivery']);
    mBO.SetFieldValueAsBoolean('UseOutOfStockDelivery',       AInput.A['data'].O[0].B['UseOutOfStockDelivery']);
    mBO.SetFieldValueAsInteger('OutOfStockBatchDelivery',     AInput.A['data'].O[0].I['OutOfStockBatchDelivery']);
    mBO.SetFieldValueAsInteger('OutOfStockDelivery',          AInput.A['data'].O[0].I['OutOfStockDelivery']);

    mQuantityDiscount_ID:= AContext.SQLSelectFirstAsString('SELECT ID FROM QuantityDiscounts WHERE Code = '+QuotedStr(AInput.A['data'].O[0].S['QuantityDiscountCode']));
    mBO.SetFieldValueAsString('QuantityDiscount_ID', mQuantityDiscount_ID);


    mIntrastat_ID:= GetOrCreateIntrastatCode(mBO.ObjectSpace,
                    AInput.A['data'].O[0].S['IntrastatCommodityCode'],
                    AInput.A['data'].O[0].S['IntrastatDescription'],
                    AInput.A['data'].O[0].S['IntrastatUnitCode'],
                    AInput.A['data'].O[0].D['IntrastatConstantWeight'],
                    AInput.A['data'].O[0].B['IntrastatOptionalWeight']);
    if (not(NxIsEmptyOID(mIntrastat_ID))) and (AInput.A['data'].O[0].D['IntrastatWeight'] > 0) then begin
      mBO.SetFieldValueAsString('IntrastatCommodity_ID', mIntrastat_ID);
      mBO.SetFieldValueAsFloat('IntrastatUnitRate',     AInput.A['data'].O[0].D['IntrastatUnitRate']);
      mBO.SetFieldValueAsFloat('IntrastatWeight',       AInput.A['data'].O[0].D['IntrastatWeight']);
      mBO.SetFieldValueAsFloat('IntrastatUnitRateRef',  AInput.A['data'].O[0].D['IntrastatUnitRateRef']);
      mBO.SetFieldValueAsInteger('IntrastatWeightUnit', AInput.A['data'].O[0].I['IntrastatUnitRate']);
      mBO.SetFieldValueAsString('CustomsTariffNumber', mBO.GetFieldValueAsString('IntrastatCommodity_ID.Code'));
    end;

    mUnits:= mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('StoreUnits'));
    for i:= 0 to AInput.A['data'].O[0].A['StoreUnits'].Length -1 do begin
      mUnitExists := false;
      for j:= 0 to mUnits.Count -1 do begin
        //pokud existuje shoda mezi kódy
        if (AInput.A['data'].O[0].A['StoreUnits'].O[i].S['Code'] = mUnits.BusinessObject[j].GetFieldValueAsString('Code')) and (mUnitExists = false) then begin
          mUnitExists:= true;
          mUnit:= mUnits.BusinessObject[j];
          mUnit.SetFieldValueAsString('Description',   AInput.A['data'].O[0].A['StoreUnits'].O[i].S['Description']);
          mUnit.SetFieldValueAsFloat('Weight',         AInput.A['data'].O[0].A['StoreUnits'].O[i].D['Weight']);
          mUnit.SetFieldValueAsInteger('WeightUnit',   AInput.A['data'].O[0].A['StoreUnits'].O[i].I['WeightUnit']);
          mUnit.SetFieldValueAsFloat('Capacity',       AInput.A['data'].O[0].A['StoreUnits'].O[i].D['Capacity']);
          mUnit.SetFieldValueAsInteger('CapacityUnit', AInput.A['data'].O[0].A['StoreUnits'].O[i].I['CapacityUnit']);
          //existuje kolekce EANu v JSON
          if AInput.A['data'].O[0].A['StoreUnits'].O[i].N['StoreEANs'].DataType <> jtNull then begin
            mEANs:= mUnit.GetLoadedCollectionMonikerForFieldCode(mUnit.GetFieldCode('StoreEans'));
            for k:= 0 to AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreEANs'].Length -1 do begin
              mExistingEAN_ID:= '';
              mExistingEAN_ID:= AContext.SQLSelectFirstAsString('SELECT ID FROM StoreEANs WHERE EAN = '+QuotedStr(AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreEANs'].O[k].S['EAN']));
              //if mUnit.OID = AContext.SQLSelectFirstAsString('SELECT Parent_ID FROM StoreEANs WHERE ID = '+QuotedStr(mExistingEAN_ID));
              if (NxIsEmptyOID(mExistingEAN_ID)) then begin
                for l:= 0 to mUnits.Count -1 do begin
                  if mUnits.BusinessObject[l].GetFieldValueAsString('Code') = AInput.A['data'].O[0].A['StoreUnits'].O[i].S['Code'] then begin
                  //try
                    mEANs:= mUnits.BusinessObject[l].GetLoadedCollectionMonikerForFieldCode(mUnits.BusinessObject[l].GetFieldCode('StoreEANs'));
                    mEAN:= mEANs.AddNewObject;
                    mEAN.SetFieldValueAsString('EAN', AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreEANs'].O[k].S['EAN']);
                  //except

                  //end;
                  end;
                end;
              end;
            end;
          end;

          if AInput.A['data'].O[0].A['StoreUnits'].O[i].N['StoreContainers'].DataType <> jtNull then begin
            mStoreContainers:= mUnit.GetLoadedCollectionMonikerForFieldCode(mUnit.GetFieldCode('StoreContainers'));
            for k:= 0 to AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreContainers'].Length -1 do begin
              mLog:= '';

              mContainerCard_ID:= GetOrCreateStoreContainerCard(mOS,
                AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreContainers'].O[k].S['StoreCardCode'],
                AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreContainers'].O[k].S['StoreCardName'],
                AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreContainers'].O[k].S['StoreAssortmentGroupCode'],
                AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreContainers'].O[k].S['StoreCardEAN'],
                AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreContainers'].O[k].S['StoreCardMainUnitCode'],
                AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreContainers'].O[k].D['StoreCardMainUnitRate'],
                mLog);
                if not NxIsBlank(mLog) then
                  RaiseException(mLog);

              mExistingContainer_ID:= AContext.SQLSelectFirstAsString(Format(
                ' SELECT ID FROM StoreContainers '+
                ' WHERE Parent_ID = ''%s'' '+
                ' AND StoreCard_ID = ''%s'' ',
                [mUnit.OID, mContainerCard_ID]));
              if NxIsEmptyOID(mExistingContainer_ID) then
              begin
                for l:= 0 to mUnits.Count -1 do begin
                  if mUnits.BusinessObject[l].GetFieldValueAsString('Code') = AInput.A['data'].O[0].A['StoreUnits'].O[i].S['Code'] then begin
                    mStoreContainers:= mUnits.BusinessObject[l].GetLoadedCollectionMonikerForFieldCode(mUnits.BusinessObject[l].GetFieldCode('StoreContainers'));
                    mStoreContainerBO:= mStoreContainers.AddNewObject;
                    mStoreContainerBO.SetFieldValueAsString('StoreCard_ID', mContainerCard_ID);
                    mStoreContainerBO.SetFieldValueAsString('QUnit', AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreContainers'].O[k].S['QUnit']);
                    mStoreContainerBO.SetFieldValueAsFloat('UnitQuantity', AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreContainers'].O[k].D['UnitQuantity']);
                    mStoreContainerBO.SetFieldValueAsFloat('UnitRate', AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreContainers'].O[k].D['UnitRate']);
                  end;
                end;
              end;
            end;
          end;
        end;
      end;
      //zakladame novou jednotku
      if mUnitExists = false then begin
        mUnit:= mUnits.AddNewObject;
        mUnit.Prefill;
        mUnit.SetFieldValueAsString('Code',          AInput.A['data'].O[0].A['StoreUnits'].O[i].S['Code']);
        mUnit.SetFieldValueAsFloat('UnitRate',       AInput.A['data'].O[0].A['StoreUnits'].O[i].D['UnitRate']);
        mUnit.SetFieldValueAsString('Description',   AInput.A['data'].O[0].A['StoreUnits'].O[i].S['Description']);
        mUnit.SetFieldValueAsFloat('Weight',         AInput.A['data'].O[0].A['StoreUnits'].O[i].D['Weight']);
        mUnit.SetFieldValueAsInteger('WeightUnit',   AInput.A['data'].O[0].A['StoreUnits'].O[i].I['WeightUnit']);
        mUnit.SetFieldValueAsFloat('Capacity',       AInput.A['data'].O[0].A['StoreUnits'].O[i].D['Capacity']);
        mUnit.SetFieldValueAsInteger('CapacityUnit', AInput.A['data'].O[0].A['StoreUnits'].O[i].I['CapacityUnit']);
        if AInput.A['data'].O[0].A['StoreUnits'].O[i].N['StoreEANs'].DataType <> jtNull then begin
          mEANs:= mUnit.GetLoadedCollectionMonikerForFieldCode(mUnit.GetFieldCode('StoreEans'));
          for j:= 0 to AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreEANs'].Length -1 do begin
            mEAN:= mEANs.AddNewObject;
            mEAN.SetFieldValueAsString('EAN', AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreEANs'].O[j].S['EAN']);
          end;
        end;

        if AInput.A['data'].O[0].A['StoreUnits'].O[i].N['StoreContainers'].DataType <> jtNull then begin
          mStoreContainers:= mUnit.GetLoadedCollectionMonikerForFieldCode(mUnit.GetFieldCode('StoreContainers'));
          for j:= 0 to AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreContainers'].Length -1 do begin
            mContainerCard_ID:= GetOrCreateStoreContainerCard(mOS,
              AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreContainers'].O[j].S['StoreCardCode'],
              AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreContainers'].O[j].S['StoreCardName'],
              AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreContainers'].O[j].S['StoreAssortmentGroupCode'],
              AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreContainers'].O[j].S['StoreCardEAN'],
              AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreContainers'].O[j].S['StoreCardMainUnitCode'],
              AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreContainers'].O[j].D['StoreCardMainUnitRate'],
              mLog);
            if not NxIsBlank(mLog) then
              RaiseException(mLog);
            if not NxIsEmptyOID(mContainerCard_ID) then
            begin
              mStoreContainerBO:= mStoreContainers.AddNewObject;
              mStoreContainerBO.SetFieldValueAsString('StoreCard_ID', mContainerCard_ID);
              mStoreContainerBO.SetFieldValueAsString('QUnit', AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreContainers'].O[j].S['QUnit']);
              mStoreContainerBO.SetFieldValueAsFloat('UnitQuantity', AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreContainers'].O[j].D['UnitQuantity']);
              mStoreContainerBO.SetFieldValueAsFloat('UnitRate', AInput.A['data'].O[0].A['StoreUnits'].O[i].A['StoreContainers'].O[j].D['UnitRate']);
            end;
          end;
        end;
      end;
    end;

    mBO.SetFieldValueAsString('Name', AInput.A['data'].O[0].S['NameSK']);
    mBO.SetFieldValueAsString('Country_ID', AContext.SQLSelectFirstAsString('Select ID from Countries where Code='+QuotedStr(AInput.A['data'].O[0].S['CountryCode']),'00000SK000'));
    mBO.SetFieldValueAsBoolean('X_SynchronizedCZ', True);

    //ZAČÁTEK STARÝCH DAT
    mTypProduktu_ID:= GetOrCreateRollValue(mOS, Class_Typy_produktu,  AInput.A['data'].O[0].S['TypProduktuCode'], AInput.A['data'].O[0].S['TypProduktuName']);
    mDruh_ID:=        GetOrCreateRollValue(mOS, Class_Druh,           AInput.A['data'].O[0].S['DruhCode'],        AInput.A['data'].O[0].S['DruhName']);
    mVelikost_ID:=    GetOrCreateRollValue(mOS, Class_Velikost,       AInput.A['data'].O[0].S['VelikostCode'],    AInput.A['data'].O[0].S['VelikostName']);
    mBarva_ID:=       GetOrCreateRollValue(mOS, Class_Barva,          AInput.A['data'].O[0].S['BarvaCode'],       AInput.A['data'].O[0].S['BarvaName']);

    if not NxIsEmptyOID(mTypProduktu_ID) then
      mBO.SetFieldValueAsString('X_Typ_produktu', mTypProduktu_ID);
    if not NxIsEmptyOID(mDruh_ID) then
      mBO.SetFieldValueAsString('U_druh_ID', mDruh_ID);
    if not NxIsEmptyOID(mVelikost_ID) then
      mBO.SetFieldValueAsString('U_Velikost_ID', mVelikost_ID);
    if not NxIsEmptyOID(mBarva_ID) then
      mBO.SetFieldValueAsString('U_Barva_ID', mBarva_ID);
    //KONEC STARÝCH DAT
    //Doplněno jen pro SK, jinde nepoužívat, sekce doplněna dne 19.5.2026


    mBO.save;

     //Materiály
    mMaterList:=TStringList.Create;
    mOS.SQLSelect('Select id from defrolldata where clsid='+Quotedstr(Class_BO_Relations)+' and X_Rel_Def=''06'' and X_Value_ID='+QuotedStr(mBO.OID),mMaterList);
    if mMaterList.count>0 then begin
      for i:=0 to mMaterList.count-1 do begin
        mSCParamBO:=mOS.CreateObject(Class_BO_Relations);
        mSCParamBO.Load(mMaterList.Strings[i],nil);
        mSCParamBO.Delete;
      end;
    end;
    for i:= 0 to AInput.A['data'].O[0].A['Materials'].Length -1 do begin
      mMaterial_ID:=GetOrCreateRollValue(mOS,Class_BO_ND_Materials,AInput.A['data'].O[0].A['Materials'].O[i].S['MaterialCode'],AInput.A['data'].O[0].A['Materials'].O[i].S['MaterialName']);
      mSCParamBO:=mOS.CreateObject(Class_BO_Relations);
      mSCParamBO.New;
      mSCParamBO.SetFieldValueAsString('X_Rel_Def','06');
      mSCParamBO.SetFieldValueAsDateTime('X_DateTimeOfLastChange',Now);
      mSCParamBO.SetFieldValueAsString('X_Posindex',GetPosindex(mOS,mBO.OID,'06'));
      mSCParamBO.SetFieldValueAsString('X_Value_ID', mBO.OID);
      mSCParamBO.SetFieldValueAsString('X_Material_ID',mMaterial_ID);
      mSCParamBO.SetFieldValueAsFloat('X_NumericValue',AInput.A['data'].O[0].A['Materials'].O[i].D['X_NumericValue']);
      mSCParamBO.save;
      mSCParamBO.free;
    end;
    //Parametry
    mParamList:=TStringList.Create;
    mOS.SQLSelect('Select id from defrolldata where clsid='+Quotedstr(Class_BO_Relations)+' and X_Rel_Def=''10'' and X_Value_ID='+QuotedStr(mBO.OID),mParamList);
    if mParamList.count>0 then begin
      for i:=0 to mParamList.count-1 do begin
        mSCParamBO:=mOS.CreateObject(Class_BO_Relations);
        mSCParamBO.Load(mParamList.Strings[i],nil);
        mSCParamBO.Delete;
      end;
    end;
    for i:= 0 to AInput.A['data'].O[0].A['Parameters'].Length -1 do begin
      mParam_ID:=GetOrCreateParam(mOS,AInput.A['data'].O[0].A['Parameters'].O[i].S['ParameterCode'],
                                     AInput.A['data'].O[0].A['Parameters'].O[i].S['ParameterName'],
                                     AInput.A['data'].O[0].A['Parameters'].O[i].I['X_TypeOfValue'],
                                     AInput.A['data'].O[0].A['Parameters'].O[i].S['X_RollCLSID'],
                                     AInput.A['data'].O[0].A['Parameters'].O[i].S['X_BOCLSID']);
      if AInput.A['data'].O[0].A['Parameters'].O[i].I['X_TypeOfValue']=1 then begin
        mRoll_ID:=GetOrCreateRollValue(mOS,AInput.A['data'].O[0].A['Parameters'].O[i].S['X_BOCLSID'],
                                          AInput.A['data'].O[0].A['Parameters'].O[i].S['RollValueCode'],
                                          AInput.A['data'].O[0].A['Parameters'].O[i].S['X_RollValueName']);
      end;
      mSCParamBO:=mOS.CreateObject(Class_BO_Relations);
      mSCParamBO.New;
      mSCParamBO.SetFieldValueAsString('X_Rel_Def','10');
      mSCParamBO.SetFieldValueAsDateTime('X_DateTimeOfLastChange',Now);
      mSCParamBO.SetFieldValueAsString('X_Posindex',GetPosindex(mOS,mBO.OID,'10'));
      mSCParamBO.SetFieldValueAsString('X_Value_ID', mBO.OID);
      mSCParamBO.SetFieldValueAsString('X_Parameter_ID',mParam_ID);
      if AInput.A['data'].O[0].A['Parameters'].O[i].I['X_TypeOfValue']=0 then begin
         mSCParamBO.SetFieldValueAsString('X_ParamValue',AInput.A['data'].O[0].A['Parameters'].O[i].S['X_ParamValue']);
         mSCParamBO.SetFieldValueAsString('X_RollValueID','');
         mSCParamBO.SetFieldValueAsString('X_RollValueName','');
         mSCParamBO.SetFieldValueAsString('X_BOCLSID','');
         mSCParamBO.SetFieldValueAsFloat('X_NumericValue',0);
         mSCParamBO.SetFieldValueAsBoolean('X_BooleanValue',false);
         mSCParamBO.SetFieldValueAsBoolean('X_Variantni_polozka',false);
      end;
      if AInput.A['data'].O[0].A['Parameters'].O[i].I['X_TypeOfValue']=1 then begin
         mSCParamBO.SetFieldValueAsString('X_ParamValue','');
         mSCParamBO.SetFieldValueAsString('X_RollValueID',mRoll_ID);
         mSCParamBO.SetFieldValueAsString('X_RollValueName',AInput.A['data'].O[0].A['Parameters'].O[i].S['X_RollValueName']);
         mSCParamBO.SetFieldValueAsString('X_BOCLSID',AInput.A['data'].O[0].A['Parameters'].O[i].S['X_BOCLSID']);
         mSCParamBO.SetFieldValueAsFloat('X_NumericValue',0);
         mSCParamBO.SetFieldValueAsBoolean('X_BooleanValue',false);
         mSCParamBO.SetFieldValueAsBoolean('X_Variantni_polozka', AInput.A['data'].O[0].A['Parameters'].O[i].B['X_Variantni_polozka']);
      end;
      if AInput.A['data'].O[0].A['Parameters'].O[i].I['X_TypeOfValue']=2 then begin
         mSCParamBO.SetFieldValueAsString('X_ParamValue','');
         mSCParamBO.SetFieldValueAsString('X_RollValueID','');
         mSCParamBO.SetFieldValueAsString('X_RollValueName','');
         mSCParamBO.SetFieldValueAsString('X_BOCLSID','');
         mSCParamBO.SetFieldValueAsFloat('X_NumericValue',AInput.A['data'].O[0].A['Parameters'].O[i].D['X_NumericValue']);
         mSCParamBO.SetFieldValueAsBoolean('X_BooleanValue',false);
         mSCParamBO.SetFieldValueAsBoolean('X_Variantni_polozka',false);
      end;
      if AInput.A['data'].O[0].A['Parameters'].O[i].I['X_TypeOfValue']=3 then begin
         mSCParamBO.SetFieldValueAsString('X_ParamValue','');
         mSCParamBO.SetFieldValueAsString('X_RollValueID','');
         mSCParamBO.SetFieldValueAsString('X_RollValueName','');
         mSCParamBO.SetFieldValueAsString('X_BOCLSID','');
         mSCParamBO.SetFieldValueAsFloat('X_NumericValue',0);
         mSCParamBO.SetFieldValueAsBoolean('X_BooleanValue',AInput.A['data'].O[0].A['Parameters'].O[i].B['X_BooleanValue']);
         mSCParamBO.SetFieldValueAsBoolean('X_Variantni_polozka',false);
      end;
      mSCParamBO.save;
      mSCParamBO.Free;
      //mOS.SQLSelectFirstAsString('Select id from defrolldata where code='+QuotedStr(
      mMessage:=mMessage+' '+AInput.A['data'].O[0].A['Parameters'].O[i].S['ParameterName'];
    end;

    Result.S['ID']:=mBO.OID;
    Result.S['Code']:=mBO.GetFieldValueAsString('Code');
    Result.S['Status']:='Ok'+mMessage;
  except
    Result.S['ID']:='';
    Result.S['Code']:=ExceptionMessage;
    Result.S['Status']:='Error';
  end;
end;

function GetPosindex(var AOS:TNxCustomObjectSpace;var aStoreCard_ID, aRelDef:string):string;
var
 mPosIndex:string;
begin
 mPosIndex:=AOS.SQLSelectFirstAsString('select max(X_posindex) from defrolldata where clsid='+QuotedStr(Class_BO_Relations)+
                                       'and hidden=''N'' and X_Value_ID='+QuotedStr(aStoreCard_ID)+' and X_Rel_Def='+QuotedStr(aRelDef),'');
 if NxIsBlank(mPosIndex) then mPosIndex:='01'
 else
  mPosIndex:= AnsiRightStr('0'+IntToStr(StrToInt(mPosIndex)+1),2);
 Result:=mPosindex;
end;


function GetOrCreateRollValue(var AOS:TNxCustomObjectSpace; var aBOCLSID, aCode, aName:string):string;
var
 mRollBO:TNxCustomBusinessObject;
 mRollID:string;
begin
  mRollID:=AOS.SQLSelectFirstAsString(
     ' Select id from defrolldata '+
     ' WHERE Hidden=''N'' AND CLSID='+QuotedStr(aBOCLSID)+
     ' AND Name='+QuotedStr(aName)+
     ' AND Code='+QuotedStr(aCode));
  if NxIsEmptyOID(mRollID) then begin
    mRollBO:=AOS.CreateObject(aBOCLSID);
    mRollBO.new;
    mRollBO.SetFieldValueAsString('Code',aCode);
    mRollBO.SetFieldValueAsString('Name',aName);
    mRollBO.save;
    mRollID:=mRollBO.OID;
    mRollBO.free;
  end;
  Result:=mRollID;
end;

function GetOrCreateParam(var AOS:TNxCustomObjectSpace;var AParamCode, AParamName:string;var ATypeInt:Integer;var aRollCLSID, ACLSID:string):String;
var
  mParSourceBO: TNxCustomBusinessObject;
  mParameterID: string;
begin
  mParameterID:= AOS.SQLSelectFirstAsString(
    ' SELECT ID FROM DefRollData '+
    ' WHERE Hidden=''N'' AND CLSID='+QuotedStr(Class_BOSCParameters)+
    ' AND Name='+QuotedStr(AParamName)+
    ' AND Code='+QuotedStr(AParamCode));
  if NxIsEmptyOID(mParameterID) then begin
    mParSourceBO:= AOS.CreateObject(Class_BOSCParameters);
    try
      mParSourceBO.New;
      mParSourceBO.Prefill;
      mParSourceBO.SetFieldValueAsString('Code', AParamCode);
      mParSourceBO.SetFieldValueAsString('Name', AParamName);
      mParSourceBO.SetFieldValueAsInteger('X_TypeOfValue', ATypeInt);
      mParSourceBO.SetFieldValueAsString('X_RollCLSID', ARollCLSID);
      mParSourceBO.SetFieldValueAsString('X_BOCLSID', ACLSID);
      mParSourceBO.Save;
      mParameterID:= mParSourceBO.OID;
    finally
      mParSourceBO.Free;
    end;
  end;
  Result:= mParameterID;
end;

function POST_PLMWorkerLogin(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
 mWorkerBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
begin
 Result:=TJSONSuperObject.Create;
 mOS:=AContext.GetObjectSpace;
 if not(NxIsEmptyOID(AInput.S['id'])) then begin
   try
     mWorkerBO:=mOS.CreateObject(Class_PLMWorker);
     mWorkerBO.Load(AInput.S['id'],nil);
     Result.S['status']:='ok';
     Result.S['id']:=mWorkerBO.OID;
     Result.S['firstName']:=mWorkerBO.GetFieldValueAsString('Person_ID.FirstName');
     Result.S['lastName']:=mWorkerBO.GetFieldValueAsString('Person_ID.LastName');
     Result.I['workPosition']:=mWorkerBO.GetFieldValueAsInteger('X_WorkingPositionForPLM');
     mWorkerBO.free;
   Except
     Result.S['status']:='error';
     Result.S['statusMessage']:=ExceptionMessage;
     Result.S['displayName']:='';
   end;
 end else begin
  Result.S['status']:='error';
  Result.S['statusMessage']:='Vstupní ID je neplatné';
  Result.S['displayName']:='';
 end;
end;

{funkce pro návrat materiálů a operací pro jeden VYP na vstupu JSON s ID VYP, v resultu kolekce materiálů a operací plus co uznám za vhodné z hlavičky}
function POST_PLMMaterialsAndOperations(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
 mJobOrderBO, mInputBO, mOutputBO, mOperationBO, mPictureBO, mMaterialBO:TNxCustomBusinessObject;
 mOperationJSON, mMaterialJSON, mPictureJSON, mMaterialForOperationJSON:TJSONSuperObject;
 mOS:TNxCustomObjectSpace;
 i, j, k, l, m, n, p:integer;
 mRows, mInputs, mOutputs, mOperations,mPLMJobOrdersRoutinesPictures, mMaterials:TNxCustomBusinessMonikerCollection;
 mRealizedQuantity,mCorrectlyRealizedQuantity, mUnCorrectlyRealizedQuantity, mRealizedTime: Extended;
begin
 Result:=TJSONSuperObject.Create;
 mOS:=AContext.GetObjectSpace;
 if not(NxIsEmptyOID(AInput.S['id'])) then begin
  try
   try
    mJobOrderBO:=mOS.CreateObject(Class_PLMJobOrder);
    mJobOrderBO.Load(AInput.S['id'],nil);
    Result.S['id']:=mJobOrderBO.OID;
    Result.S['status']:='ok';
    Result.S['displayName']:=mJobOrderBO.DisplayName;
    Result.S['storeCardId']:=mJobOrderBO.GetFieldValueAsString('StoreCard_ID');
    Result.S['storeCardName']:=mJobOrderBO.GetFieldValueAsString('StoreCard_ID.Name');
    Result.S['storeCardCode']:=mJobOrderBO.GetFieldValueAsString('StoreCard_ID.Code');
    Result.S['storeCardEan']:=mJobOrderBO.GetFieldValueAsString('StoreCard_ID.EAN');
    Result.D['quantity']:=mJobOrderBO.GetFieldValueAsFloat('Quantity');
    Result.I['maxPosindex']:=mJobOrderBO.GetFieldValueAsInteger('X_MaxPosIndex');
    Result.S['maxPosindexName']:=mJobOrderBO.GetFieldValueAsString('X_MaxPosIndexName');
    Result.DT8601['produceDate']:=mJobOrderBO.GetFieldValueAsDateTime('ScheduledAt$DATE');
    Result.O['materials'] := Result.CreateJSONArray;
    Result.O['operations'] := Result.CreateJSONArray;
    mInputs:=mJobOrderBO.GetLoadedCollectionMonikerForFieldCode(mJobOrderBO.GetFieldCode('Inputs'));
    mOutputs:=mJobOrderBO.GetLoadedCollectionMonikerForFieldCode(mJobOrderBO.GetFieldCode('Outputs'));
    for i:=0 to mInputs.Count-1 do begin
      mInputBO:=mInputs.BusinessObject[i];
      if not(NxIsEmptyOID(mInputBO.GetFieldValueAsString('Owner_ID.Master_ID'))) then begin
        mMaterialJSON:=TJSONSuperObject.Create;
        mMaterialJSON.S['materialStorecardId']:=mInputBO.GetFieldValueAsString('Owner_ID.StoreCard_ID');
        mMaterialJSON.S['materialStorecardName']:=mInputBO.GetFieldValueAsString('Owner_ID.StoreCard_ID.Name');
        mMaterialJSON.S['materialStorecardCode']:=mInputBO.GetFieldValueAsString('Owner_ID.StoreCard_ID.Code');
        mMaterialJSON.D['quantity']:=mInputBO.GetFieldValueAsFloat('Owner_ID.Quantity');
        mMaterialJSON.B['tariffMaterial']:=mInputBO.GetFieldValueAsBoolean('Owner_ID.X_TariffMaterial');
        mRealizedQuantity:=mOS.SQLSelectFirstAsExtended('Select sum(quantity) from storedocuments2 where flowtype='+QuotedStr('27')+
                                                        ' and storecard_id='+QuotedStr(mInputBO.GetFieldValueAsString('Owner_ID.StoreCard_ID'))+
                                                        ' and productiontask_id='+QuotedStr(mJobOrderBO.GetFieldValueAsString('ProductionTask_ID')),0);
        mMaterialJSON.D['realizedQuantity']:=mRealizedQuantity;
        mMaterialJSON.S['qunit']:=mInputBO.GetFieldValueAsString('Owner_ID.Qunit');
        Result.A['materials'].Add(mMaterialJSON);
      end;
    end;
    for i:=0 to mOutputs.Count-1 do begin
      mOutputBO:=mOutputs.BusinessObject[i];
      mOperations:=mOutputBO.GetLoadedCollectionMonikerForFieldCode(mOutputBO.GetFieldCode('PLMJobOrdersRoutines'));
        for j:=0 to mOperations.count-1 do begin
          mOperationBO:=mOperations.BusinessObject[j];
          mOperationJSON:=TJSONSuperObject.Create;
          mOperationJSON.S['operationId']:=mOperationBO.OID;
          mOperationJSON.S['title']:=mOperationBO.GetFieldValueAsString('Title');
          mOperationJSON.S['note']:=mOperationBO.GetFieldValueAsString('Note');
          mOperationJSON.I['posIndex']:=mOperationBO.GetFieldValueAsInteger('PosIndex');  //OperationResult
          mRealizedQuantity:=mOS.SQLSelectFirstAsExtended('Select sum(quantity) from plmoperations where JobOrdersRoutines_ID='+QuotedStr(mOperationBO.OID),0);
          mCorrectlyRealizedQuantity:=mOS.SQLSelectFirstAsExtended('Select sum(quantity) from plmoperations where OperationResult=''A'' and JobOrdersRoutines_ID='+QuotedStr(mOperationBO.OID),0);
          mUnCorrectlyRealizedQuantity:=mOS.SQLSelectFirstAsExtended('Select sum(quantity) from plmoperations where OperationResult=''N'' and JobOrdersRoutines_ID='+QuotedStr(mOperationBO.OID),0);
          mRealizedTime:=mOS.SQLSelectFirstAsExtended('Select sum(TotalTime) from plmoperations where JobOrdersRoutines_ID='+QuotedStr(mOperationBO.OID),0);
          mOperationJSON.D['realizedQuantity']:=mRealizedQuantity;
          mOperationJSON.D['correctlyRealizedQuantity']:=mCorrectlyRealizedQuantity;
          mOperationJSON.D['unCorrectlyRealizedQuantity']:=mUnCorrectlyRealizedQuantity;
          mOperationJSON.D['realizedTime']:=mRealizedTime;
          mOperationJSON.D['operationTime']:=mOperationBO.GetFieldValueAsFloat('TAC');
          mOperationJSON.S['workPlaceName']:=mOperationBO.GetFieldValueAsString('WorkPlace_ID.Name');
          mOperationJSON.S['workPlaceId']:=mOperationBO.GetFieldValueAsString('WorkPlace_ID');
          //mOperationJSON.B['
          mMaterials:=mOperationBO.GetLoadedCollectionMonikerForFieldCode(mOperationBO.GetFieldCode('Materials'));
          mOperationJSON.O['materialsForOperation']:=mOperationJSON.CreateJSONArray;
          if mMaterials.count>0 then begin
            for l:=0 to mMaterials.count-1 do begin
              mMaterialBO:=mMaterials.BusinessObject[l];
              for p:=0 to mInputs.Count-1 do begin
                mInputBO:=mInputs.BusinessObject[p];
                if not(NxIsEmptyOID(mInputBO.GetFieldValueAsString('Owner_ID.Master_ID'))) then begin
                  if mInputBO.GetFieldValueAsString('Owner_ID.StoreCard_ID')=mMaterialBO.GetFieldValueAsString('StoreCard_ID') then begin
                    mMaterialForOperationJSON:=TJSONSuperObject.create;
                    mMaterialForOperationJSON.S['materialStorecardId']:=mMaterialBO.GetFieldValueAsString('StoreCard_ID');
                    mMaterialForOperationJSON.S['materialStorecardName']:=mMaterialBO.GetFieldValueAsString('StoreCard_ID.Name');
                    mMaterialForOperationJSON.S['materialStorecardCode']:=mMaterialBO.GetFieldValueAsString('StoreCard_ID.Code');
                    mMaterialForOperationJSON.S['qunit']:=mMaterialBO.GetFieldValueAsString('qunit');
                    mMaterialForOperationJSON.D['quantity']:=mMaterialBO.GetFieldValueAsFloat('Quantity');
                    mMaterialForOperationJSON.I['posIndex']:=mMaterialBO.GetFieldValueAsInteger('Posindex');
                    mMaterialForOperationJSON.B['generated']:=mMaterialBO.GetFieldValueAsBoolean('Generated');
                    mMaterialForOperationJSON.B['tariffMaterial']:=false;
                    for n:=0 to mInputs.Count-1 do begin
                      mInputBO:=mInputs.BusinessObject[n];
                      if mMaterialBO.GetFieldValueAsString('StoreCard_ID')=mInputBO.GetFieldValueAsString('Owner_ID.StoreCard_ID') then
                       mMaterialForOperationJSON.B['tariffMaterial']:=mInputBO.GetFieldValueAsBoolean('Owner_ID.X_TariffMaterial');
                    end;
                    mOperationJSON.A['materialsForOperation'].Add(mMaterialForOperationJSON);
                  end;
                end;
              end;
            end;
          end;
          mPLMJobOrdersRoutinesPictures:=mOperationBO.GetLoadedCollectionMonikerForFieldCode(mOperationBO.GetFieldCode('PLMJobOrdersRoutinesPictures'));
          mOperationJSON.O['pictures']:=mOperationJSON.CreateJSONArray;
          if mPLMJobOrdersRoutinesPictures.Count>0 then begin
            for l:=0 to mPLMJobOrdersRoutinesPictures.count-1 do begin
              mPictureBO:=mPLMJobOrdersRoutinesPictures.BusinessObject[l];
              mPictureJSON:=TJSONSuperObject.create;
              mPictureJSON.S['pictureId']:=mPictureBO.GetFieldValueAsString('PLMPicture_ID.Picture_ID');
              mPictureJSON.S['pictureTitle']:=mPictureBO.GetFieldValueAsString('PLMPicture_ID.Picture_ID.PictureTitle');
              //mPictureJSON.S['BlobData']:=mPictureBO.GetFieldValueAsString('PLMPicture_ID.Picture_ID.BlobData');
              mPictureJSON.S['pictureType']:=mPictureBO.GetFieldValueAsString('PLMPicture_ID.Picture_ID.PictureType');
              //mPictureJSON.S['PictureData']:=mPictureBO.GetFieldValueAsString('PLMPicture_ID.Picture_ID.PictureData');
              mOperationJSON.A['pictures'].Add(mPictureJSON);
            end;
          end;
          Result.A['operations'].Add(mOperationJSON);
        end;
     end;
    finally
     mJobOrderBO.free;
    end;
   Except
     Result.S['status']:='error';
     Result.S['statusMessage']:=ExceptionMessage;
   end;
 end;
end;

function POST_PLMCreateMaterialDistibution(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
 mVYPBO, mRowBO, mDRBBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mImportMan: TNxDocumentImportManager;
 mInputParams: TNxParameters;
 mParam: TNxParameter;
 x,y,z:integer;
 mRows, mDocRowBatches:TNxCustomBusinessMonikerCollection;
 mMarkForDelete:Boolean;
 mVMVDQ_ID:string;
begin
 Result:=TJSONSuperObject.Create;
 mOS:=AContext.GetObjectSpace;
 if not(NxIsEmptyOID(AInput.S['id'])) then begin
  try
          mVMVDQ_ID:='B772000101';
          if not(NxIsEmptyOID(AInput.S['storeId'])) then
           mVMVDQ_ID:=mOS.SQLSelectFirstAsString('Select dq.id from docqueues dq left join storesdocqueues sdq on sdq.docqueue_id=dq.id where dq.documenttype=''27'' and sdq.store_id='+QuotedStr(AInput.S['storeId']),'');
          mVYPBO:=mOS.CreateObject(Class_PLMJobOrder);
          mVYPBO.Load(AInput.S['id'],nil);
          mInputParams := TNxParameters.Create;
          mParam :=  mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
          mParam.AsString := mVMVDQ_ID;
          mParam :=  mInputParams.GetOrCreateParam(dtString, 'Firm_ID');
          mParam.AsString := mVYPBO.GetFieldValueAsString('Firm_ID');
          mParam :=  mInputParams.GetOrCreateParam(dtInteger, 'MethodOfMD');
          mParam.AsInteger := 0;
          //mParam.AsInteger := 1;
          //mParam := mInputParams.GetOrCreateParam(dtList,'JOQuantities').AsList;
          //mParam.AsList.GetOrCreateParam(dtfloat,mVYPBO.OID).AsFloat:= 1;   ConsiderationDateExpiration
          {mParam :=  mInputParams.GetOrCreateParam(dtInteger, 'BatchAutoFill');
          mParam.AsInteger := 2;
          mParam :=  mInputParams.GetOrCreateParam(dtInteger, 'ConsiderationDateExpiration');
          mParam.AsInteger := 1; }
          mImportMan := NxCreateDocumentImportManager(mVYPBO.ObjectSpace, Class_PLMJobOrder, Class_MaterialDistribution);
          mImportMan.AddInputDocument(mVYPBO.OID);
          mImportMan.LoadParams(mInputParams);
          mImportMan.Execute;
          mRows:=mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
            for z:=0 to mRows.count-1 do begin
              mRowBO:=mrows.BusinessObject[z];
              mMarkForDelete:=True;
              for x:= 0 to AInput.A['materials'].Length -1 do begin
                if mMarkForDelete then begin
                  if AInput.A['materials'].O[x].S['materialStorecardId']=mRowBO.GetFieldValueAsString('StoreCard_ID') then begin
                    mMarkForDelete:=false;
                    mRowBO.SetFieldValueAsFloat('Quantity',AInput.A['materials'].O[x].D['quantity']);
                    if AInput.A['materials'].O[x].A['batches'].Length>0 then begin
                      mDocRowBatches:=mRowBO.GetLoadedCollectionMonikerForFieldCode(mRowBO.GetFieldCode('DocRowBatches'));
                      for y:= 0 to AInput.A['materials'].O[x].A['batches'].Length -1 do begin
                        mDRBBO:=mDocRowBatches.AddNewObject;
                        mDRBBO.Prefill;
                        mDRBBO.SetFieldValueAsString('StoreBatch_ID',AInput.A['materials'].O[x].A['batches'].O[y].S['batchId']);
                        mDRBBO.SetFieldValueAsFloat('Quantity',AInput.A['materials'].O[x].A['batches'].O[y].D['batchQuantity']);
                      end;
                    end;
                  end;
                end;
              end;
              if mMarkForDelete then mRowBO.MarkForDelete;
            end;
          mImportMan.OutputDocument.SetFieldValueAsString('X_Worker_ID',AInput.S['workerId']);
          if mRows.CountOfNotDeleted>0 then begin
            mImportMan.OutputDocument.save;
            Result.S['status']:='ok';
            Result.S['displayName']:=mImportMan.OutputDocument.DisplayName;
          end else begin
            Result.S['status']:='error';
            Result.S['statusMessage']:='Doklad by neobsahoval žádné řádky';
          end;
          mImportMan.free;
     mVYPBO.free;
   Except
     Result.S['status']:='error';
     Result.S['statusMessage']:=ExceptionMessage;
   end;
 end else begin
   Result.S['status']:='error';
   Result.S['statusMessage']:='Chybný vstup';
 end;
end;

function POST_PLMStartoperation(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
 mVYPBO, mOperation, aBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mOperation_ID, mJobOrderSN_ID:string;
 mOutputs,mSerialNumbers:TNxCustomBusinessMonikerCollection;
 mOutputBO:TNxCustomBusinessObject;
begin
 Result:=TJSONSuperObject.Create;
 mOS:=AContext.GetObjectSpace;
 if not(NxIsEmptyOID(AInput.S['operationId'])) and not(NxIsEmptyOID(AInput.S['workerId'])) and not(NxIsEmptyOID(AInput.S['workplaceId'])) then begin
   mOperation_ID:=mOS.SQLSelectFirstAsString('Select id from plmoperations where PerformedBy_ID='+QuotedStr(AInput.S['workerId'])+' and finishedat$date=0','');
   mOperation:=AContext.GetObjectSpace.CreateObject(Class_PLMOperation);
   if NxIsEmptyOID(mOperation_ID) then begin
      try
       mJobOrderSN_ID:='';
       aBO:=AContext.GetObjectSpace.CreateObject(Class_PLMJobOrdersRoutine);
       mVYPBO:=AContext.GetObjectSpace.CreateObject(Class_PLMJobOrder);
       try
         aBO.Load(AInput.S['operationId'],nil);
         mVYPBO.Load(aBO.GetFieldValueAsString('Parent_ID.Owner_ID.Parent_ID'),nil);
         mOutputs:=mVYPBO.GetLoadedCollectionMonikerForFieldCode(mVYPBO.GetFieldCode('Outputs'));
         if mOutputs.count>0 then begin
           mOutputBO:=mOutputs.BusinessObject[0];
           mSerialNumbers:=mOutputBO.GetLoadedCollectionMonikerForFieldCode(mOutputBO.GetFieldCode('PLMJobOrdersSN'));
           if mSerialNumbers.count>0 then mJobOrderSN_ID:=mSerialNumbers.BusinessObject[0].OID;
         end;
         mOperation.New;
         mOperation.Prefill;
         mOperation.SetFieldValueAsString('BusOrder_ID', mVYPBO.GetFieldValueAsString('BusOrder_ID'));
         mOperation.SetFieldValueAsString('BusTransaction_ID', mVYPBO.GetFieldValueAsString('BusTransaction_ID'));
         mOperation.SetFieldValueAsString('Division_ID', mVYPBO.GetFieldValueAsString('Division_ID'));
         mOperation.SetFieldValueAsString('JobOrdersRoutines_ID',aBO.OID);
         if not(NxIsEmptyOID(mJobOrderSN_ID)) then mOperation.SetFieldValueAsString('JobOrdersSN_ID',mJobOrderSN_ID);
         mOperation.SetFieldValueAsString('SalaryClass_ID',mOperation.GetFieldValueAsString('JobOrdersRoutines_ID.SalaryClass_ID'));
         mOperation.SetFieldValueAsString('WorkPlace_ID',AInput.S['workplaceId']);
         mOperation.SetFieldValueAsDateTime('StartedAt$DATE',Now);
         moperation.SetFieldValueAsString('PerformedBy_ID',AInput.S['workerId']);
         moperation.SetFieldValueAsBoolean('OperationResult',True);
         mOperation.Save;
         Result.S['status']:='ok';
         Result.S['displayName']:=mOperation.DisplayName;
       finally
        mOperation.free;
        mVYPBO.free;
        aBO.free;
       end;

      except
       Result.S['status']:='error';
       Result.S['statusMessage']:= ExceptionMessage;
       Result.S['displayName']:='';
      end;
   end else begin
     mOperation.Load(mOperation_ID,nil);
     Result.S['status']:='error';
     Result.S['statusMessage']:= 'Pracovník '+moperation.GetFieldValueAsString('PerformedBy_ID.Person_ID.FullName')+' má již nastartovanou tuto operaci: '+mOperation.DisplayName;
     Result.S['displayName']:=mOperation.DisplayName;
     mOperation.free;
   end;
 end else begin
  Result.S['status']:='error';
  Result.S['statusMessage']:='Některé ze vstupních ID je neplatné';
  Result.S['displayName']:='';
 end;
end;

function POST_PLMCreateTransfer(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
//stejný json jako MaterialDistrib
var
 mOS:TNxCustomObjectSpace;
 mOTBO, mOTRowBO, mVypBO, mDRBBO, mUserXlink:TNxCustomBusinessObject;
 mOTRows, mDocRowBatches:TNxCustomBusinessMonikerCollection;
 i,x,y:integer;
 mOTBO_ID, mITBO_ID, mWorker_ID:string;
 mImportMan: TNxDocumentImportManager;
 mInputParams: TNxParameters;
 mParam: TNxParameter;
begin
 Result:=TJSONSuperObject.Create;
 mOS:=AContext.GetObjectSpace;
 if not(NxIsEmptyOID(AInput.S['id'])) then begin
  mOS.StartTransaction(taReadCommited);
  try
    mVypBO:=mOS.CreateObject(Class_PLMJobOrder);
    mVypBO.Load(AInput.S['id'],nil);
    mWorker_ID:=AInput.S['workerId'];
    mOTBO:=mOS.CreateObject(Class_OutgoingTransfer);
    mOTBO.New;
    mOTBO.prefill;
    mOTBO.SetFieldValueAsString('DocQueue_ID',AInput.S['transDisDocId']);
    mOTBO.SetFieldValueAsString('Firm_ID',mVypBO.GetFieldValueAsString('Firm_ID'));
    mOTBO.SetFieldValueAsString('Description', mVypBO.DisplayName);
    mOTRows:=mOTBO.GetLoadedCollectionMonikerForFieldCode(mOTBO.GetFieldCode('Rows'));
    for x:=0 to AInput.A['materials'].Length -1 do begin
      mOTRowBO:=mOTRows.AddNewObject;
      mOTRowBO.prefill;
      mOTRowBO.SetFieldValueAsString('Store_ID',AInput.S['fromStoreId']);
      mOTRowBO.SetFieldValueAsString('StoreCard_ID',AInput.A['materials'].O[x].S['materialStorecardId']);
      mOTRowBo.SetFieldValueAsFloat('Quantity',AInput.A['materials'].O[x].D['quantity']);
      mOTRowBO.SetFieldValueAsString('Division_ID',mVypBO.GetFieldValueAsString('Division_ID'));
      mOTRowBO.SetFieldValueAsString('BusOrder_ID',mVypBO.GetFieldValueAsString('BusOrder_ID'));
      mOTRowBO.SetFieldValueAsString('BusTransaction_ID',mVypBO.GetFieldValueAsString('BusTransaction_ID'));
      mOTRowBO.SetFieldValueAsString('BusProject_ID',mVypBO.GetFieldValueAsString('BusProject_ID'));
      if AInput.A['materials'].O[x].A['batches'].Length>0 then begin
        mDocRowBatches:=mOTRowBO.GetLoadedCollectionMonikerForFieldCode(mOTRowBO.GetFieldCode('DocRowBatches'));
        for y:=0 to AInput.A['materials'].O[x].A['batches'].Length -1 do begin
          mDRBBO:=mDocRowBatches.AddNewObject;
          mDRBBO.Prefill;
          mDRBBO.SetFieldValueAsString('StoreBatch_ID',AInput.A['materials'].O[x].A['batches'].O[y].S['batchId']);
          mDRBBO.SetFieldValueAsFloat('Quantity',AInput.A['materials'].O[x].A['batches'].O[y].D['batchQuantity']);
          mDRBBO.SetFieldValueAsString('X_FaultType_ID',AInput.A['materials'].O[x].A['batches'].O[y].S['falseMaterialType']);
        end;
      end;
    end;
    mOTBO.save;
    mOTBO_ID:=mOTBO.OID;
          mInputParams := TNxParameters.Create;
          mParam :=  mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
          mParam.AsString := AInput.S['transRecDocId'];
          mParam :=  mInputParams.GetOrCreateParam(dtString, 'Store_ID');
          mParam.AsString := AInput.S['toStoreId'];
          mImportMan := NxCreateDocumentImportManager(mOS, Class_OutgoingTransfer, Class_IncomingTransfer);
          mImportMan.AddInputDocument(mOTBO_ID);
          mImportMan.LoadParams(mInputParams);
          mImportMan.Execute;
          mImportMan.OutputDocument.save;
          mITBO_ID:=mImportMan.OutputDocument.OID;

    mUserXlink:=mOS.CreateObject(Class_UserXLink);
    mUserXlink.new;
    mUserXlink.SetFieldValueAsString('Source_ID',mOTBO_ID);
    mUserXlink.SetFieldValueAsString('SourceCLSID',Class_OutgoingTransfer);
    mUserXLink.SetFieldValueAsString('Destination_ID',mVypBO.OID);
    mUserXlink.SetFieldValueAsString('DestinationCLSID',Class_PLMJobOrder);
    mUserXlink.SetFieldValueAsBoolean('DisplayAsSystem',true);
    mUserXlink.Save;
    mUserXLink.free;

    mUserXlink:=mOS.CreateObject(Class_UserXLink);
    mUserXlink.new;
    mUserXlink.SetFieldValueAsString('Source_ID',mITBO_ID);
    mUserXlink.SetFieldValueAsString('SourceCLSID',Class_IncomingTransfer);
    mUserXLink.SetFieldValueAsString('Destination_ID',mVypBO.OID);
    mUserXlink.SetFieldValueAsString('DestinationCLSID',Class_PLMJobOrder);
    mUserXlink.SetFieldValueAsBoolean('DisplayAsSystem',true);
    mUserXlink.Save;
    mUserXLink.free;

    mOS.Commit;
    Result.S['status']:='ok';
    Result.S['displayName']:=mOTBO.DisplayName+'  '+mImportMan.OutputDocument.DisplayName;
  Except
     mOS.RollBack;
     Result.S['status']:='error';
     Result.S['statusMessage']:=ExceptionMessage;
  end;
 end else begin
   Result.S['status']:='error';
   Result.S['statusMessage']:='Chybný vstup';
 end;
end;

function POST_PLMEndOperation(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
 mOperation, mFalseOperation, mVYPBO, mRowBO, mDRBBO, mUserXLink, mPLMServiceBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mOperation_ID, mVYP_ID, mStore_ID, mStoreCode, mString, mVMVDQ_ID, mVMVDocNumber, mStr:string;
 mImportMan: TNxDocumentImportManager;
 mInputParams: TNxParameters;
 mParam: TNxParameter;
 k, x,y,z:integer;
 mRows, mDocRowBatches:TNxCustomBusinessMonikerCollection;
 mMarkForDelete:Boolean;
 mDataHRList, mDataList, mStoreSubBatchList:TStringList;
 mRestQuantity, mAvailableQuantity, mSBQuantity:Extended;
 mJSON, mMaterialJSON:TJSONSuperObject;
begin
 Result:=TJSONSuperObject.Create;
 mOS:=AContext.GetObjectSpace;
 if not(NxIsEmptyOID(AInput.S['workerId'])) then begin
   mOperation_ID:=mOS.SQLSelectFirstAsString('Select id from plmoperations where PerformedBy_ID='+QuotedStr(AInput.S['workerId'])+' and finishedat$date=0','');
   mOperation:=AContext.GetObjectSpace.CreateObject(Class_PLMOperation);
   if not(NxIsEmptyOID(mOperation_ID)) then begin
     try
      try
       mOperation.Load(mOperation_ID,nil);
       mVYP_ID:=mOperation.GetFieldValueAsString('JobOrdersRoutines_ID.Parent_ID.Owner_ID.Parent_ID');
       mStore_ID:=AInput.S['storeId'];
       if NxIsEmptyOID(mStore_ID) then begin
        mStr:= AInput.S['storeId'];
        mStore_ID:=mOperation.GetFieldValueAsString('WorkPlace_ID.X_Store_ID');
       end;
       //mVMVDQ_ID:=mOS.SQLSelectFirstAsString('Select dq.id from docqueues dq left join storesdocqueues sdq on sdq.docqueue_id=dq.id where dq.documenttype=''27'' and sdq.store_id='+QuotedStr(mStore_ID),'');
       //zakomentováno dne 19.11. proti krevnímu obrazu o davidek
       mVMVDQ_ID:='~S00000301';
       mStoreCode:=mOS.SQLSelectFirstAsString('Select code from stores where id='+QuotedStr(mStore_ID)+' and hidden=''N'' ','');
       mOperation.SetFieldValueAsDateTime('FinishedAt$DATE',Now);
       if mOperation.GetFieldValueAsBoolean('WorkPlace_ID.X_NoTime') then
        mOperation.SetFieldValueAsDateTime('FinishedAt$DATE',mOperation.GetFieldValueAsDateTime('StartedAt$DATE'));   // vzít plánovaný čas z plmjobordersroutine_id
       moperation.SetFieldValueAsFloat('Quantity',AInput.D['quantity']);
       mOperation.SetFieldValueAsFloat('Duration',24*(mOperation.GetFieldValueAsDateTime('FinishedAt$DATE')- mOperation.GetFieldValueAsDateTime('StartedAt$DATE')));
       if mOperation.GetFieldValueAsBoolean('WorkPlace_ID.X_NoTime') then
        // mOperation.SetFieldValueAsFloat('Duration',AInput.D['quantity']);
        mOperation.SetFieldValueAsFloat('Duration',AInput.D['quantity']*mOperation.GetFieldValueAsFloat('JobOrdersRoutines_ID.TAC')/3600);
       mOperation.Save;
       if AInput.D['falseQuantity']>0 then begin
         mFalseOperation:=mOperation.Clone;
         mFalseOperation.SetFieldValueAsDateTime('DocDate$Date',date);
         mFalseOperation.SetFieldValueAsDateTime('StartedAt$Date',Now);
         mFalseOperation.SetFieldValueAsDateTime('FinishedAt$Date',Now);
         mFalseOperation.SetFieldValueAsFloat('Quantity',AInput.D['falseQuantity']);
         mFalseOperation.SetFieldValueAsFloat('Duration',0);
         mFalseOperation.SetFieldValueAsBoolean('OperationResult',false);
         mFalseOperation.save;
         if not(NxIsEmptyOID(AInput.S['falseReason'])) then begin
          try
           mPLMServiceBO:=mOS.CreateObject(Class_PLMProduceService);
           mPLMServiceBO.New;
           mPLMServiceBO.Prefill;
           mPLMServiceBO.SetFieldValueAsString('FaultType_ID',AInput.S['falseReason']);
           mPLMServiceBO.SetFieldValueAsString('Operation_ID',mFalseOperation.OID);
           mPLMServiceBO.SetFieldValueAsString('SourceRoutine_ID',mOperation.GetFieldValueAsString('JobOrdersRoutines_ID'));
           mPLMServiceBO.SetFieldValueAsString('Routine_ID',mOperation.GetFieldValueAsString('JobOrdersRoutines_ID'));
           mPLMServiceBO.SetFieldValueAsFloat('FailedQuantity',AInput.D['falseQuantity']);
           mPLMServiceBO.SetFieldValueAsString('ServicedBy_ID',AInput.S['workerId']);
           mPLMServiceBO.SetFieldValueAsDateTime('ServicedAt$DATE',Now);
           mPLMServiceBO.save;
          finally
           mplmservicebo.Free;
          end;
         end;
       end;
       Result.S['status']:='ok';
       Result.S['displayName']:=mOperation.DisplayName;
       Result.S['operationId']:=mOperation.OID;
       //výdej režijního materiálu u tariffMaterial true
         if AInput.A['materials'].Length>0 then begin
          mOperation.SetFieldValueAsBoolean('X_CreateTariffMD',True);
          mDataHRList:=TStringList.Create;
          mDataList:=TStringList.Create;
          mJSON:=TJSONSuperObject.Create;
          mJSON.O['materials']:=mJSON.CreateJSONArray;
          try
          mVYPBO:=mOS.CreateObject(Class_PLMJobOrder);
          mVYPBO.Load(mVYP_ID,nil);
          mInputParams := TNxParameters.Create;
          mParam :=  mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
          mParam.AsString := mVMVDQ_ID;
          mParam :=  mInputParams.GetOrCreateParam(dtString, 'Firm_ID');
          mParam.AsString := mVYPBO.GetFieldValueAsString('Firm_ID');
          mParam :=  mInputParams.GetOrCreateParam(dtInteger, 'MethodOfMD');
          mParam.AsInteger := 0;
          mImportMan := NxCreateDocumentImportManager(mVYPBO.ObjectSpace, Class_PLMJobOrder, Class_MaterialDistribution);
          mImportMan.AddInputDocument(mVYPBO.OID);
          mImportMan.LoadParams(mInputParams);
          mImportMan.Execute;
          mRows:=mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
            for z:=0 to mRows.count-1 do begin
              mRowBO:=mrows.BusinessObject[z];
              mMarkForDelete:=True;
              for x:= 0 to AInput.A['materials'].Length -1 do begin
                if mMarkForDelete then begin
                 mDataHRList.Add('Z:'+inttostr(z)+'   X:'+inttostr(x)+'  Y:'+mStr+' Sklad '+mStoreCode+'   jsonSCID '+AInput.A['materials'].O[x].S['storecardId']+'   rowSCID '+mRowBO.GetFieldValueAsString('StoreCard_ID'));
                  if AInput.A['materials'].O[x].S['storecardId']=mRowBO.GetFieldValueAsString('StoreCard_ID') then begin
                   if AInput.A['materials'].O[x].D['quantity']>0 then begin
                    mMarkForDelete:=false;
                    mAvailableQuantity:=mOS.SQLSelectFirstAsExtended('Select quantity from storesubcards where store_id='+QuotedStr(mStore_ID)+' and storecard_id='+
                                                                     QuotedStr(mRowBO.GetFieldValueAsString('StoreCard_ID')),0);
                    mRowBO.SetFieldValueAsString('Store_ID',mStore_ID);
                    mAvailableQuantity:=mOS.SQLSelectFirstAsExtended('Select quantity from storesubcards where store_id='+QuotedStr(mStore_ID)+' and storecard_id='+
                                                                     QuotedStr(mRowBO.GetFieldValueAsString('StoreCard_ID')),0);
                    if (mAvailableQuantity<AInput.A['materials'].O[x].D['quantity']) then  mRowBO.SetFieldValueAsFloat('Quantity', mAvailableQuantity) else
                     mRowBO.SetFieldValueAsFloat('Quantity',AInput.A['materials'].O[x].D['quantity']);
                    mDataHRList.Add('Sklad '+mStoreCode+'   karta '+mRowBO.GetFieldValueAsString('StoreCard_ID.Code')+'   požadované množství '+FloatToStr(AInput.A['materials'].O[x].D['quantity'])+
                                    '    dostupné množství  '+ FloatToStr(mAvailableQuantity)+' na řádku zapsané '+FloatToStr(mRowBO.GetFieldValueAsFloat('Quantity'))+'   sklad'+
                                    mRowBO.GetFieldValueAsString('Store_ID.Code'));
                    mMaterialJSON:=TJSONSuperObject.Create;
                    mMaterialJSON.S['Store_ID']:=mStore_ID;
                    mMaterialJSON.S['StoreCard_ID']:=mRowBO.GetFieldValueAsString('StoreCard_ID');
                    mMaterialJSON.D['Quantity']:=AInput.A['materials'].O[x].D['quantity'];
                    mJSON.A['materials'].Add(mMaterialJSON);
                    if mRowBO.GetFieldValueAsInteger('StoreCard_ID.Category')=2 then begin
                          mDocRowBatches:=mRowBO.GetLoadedCollectionMonikerForFieldCode(mRowBO.GetFieldCode('DocRowBatches'));
                          mRestQuantity:=AInput.A['materials'].O[x].D['quantity'];
                          mStoreSubBatchList:=TStringList.Create;
                          mOS.SQLSelect('select sb.id from storebatches sb '+
                                        'left join storesubbatches ssb on sb.id=ssb.storebatch_id '+
                                        'where sb.storecard_id='+QuotedStr(AInput.A['materials'].O[x].S['storecardId'])+
                                        ' and ssb.quantity>0 and ssb.store_id='+QuotedStr(mStore_ID)+
                                        ' order by sb.ExpirationDate$Date, sb.name ',mStoreSubBatchList);
                          if mStoreSubBatchList.count>0 then begin
                            for k:=0 to mStoreSubBatchList.count-1 do begin
                              if mRestQuantity>0 then begin
                                mSBQuantity:=mOS.SQLSelectFirstAsExtended('Select quantity from storesubbatches where storebatch_id='+
                                                              QuotedStr(mStoreSubBatchList.Strings[k])+' and store_id='+
                                                              QuotedStr(mStore_ID),0);
                                mDRBBO:=mDocRowBatches.AddNewObject;
                                mDRBBO.Prefill;
                                mdrbbo.SetFieldValueAsBoolean('NewBatch',False);
                                mDRBBO.SetFieldValueAsString('StoreBatch_ID',mStoreSubBatchList.Strings[k]);
                                if mSBQuantity<mRestQuantity then
                                  mDRBBO.SetFieldValueAsFloat('Quantity',mSBQuantity) else
                                  mDRBBO.SetFieldValueAsFloat('Quantity',mRestQuantity);
                                mRestQuantity:=mRestQuantity-mSBQuantity;
                              end;
                            end;
                          end;
                        end;
                   end;
                  end;
                end;
              end;
              if mMarkForDelete then mRowBO.MarkForDelete;
         end;
          if mRows.CountOfNotDeleted>0 then begin
            mImportMan.OutputDocument.save;
            mVMVDocNumber:=mImportMan.OutputDocument.DisplayName;
             try
                mUserXLink:=mOS.CreateObject(Class_UserXLink);
                mUserXLink.New;
                mUserXLink.Prefill;
                mUserXLink.SetFieldValueAsString('SourceCLSID', Class_MaterialDistribution);
                mUserXLink.SetFieldValueAsString('Source_ID', mImportMan.OutputDocument.OID);
                mUserXLink.SetFieldValueAsString('DestinationCLSID', Class_PLMOperation);
                mUserXLink.SetFieldValueAsString('Destination_ID', mOperation.OID);
                mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
                mUserXLink.Save;
              finally
                mUserXLink.Free;
              end;
            mOperation.SetFieldValueAsBoolean('X_TariffMDCreated',True);
            Result.S['statusVMV']:='ok';
            Result.S['displayNameVMV']:=mImportMan.OutputDocument.DisplayName;
            mImportMan.free;
          end else begin
            mOperation.SetFieldValueAsBoolean('X_TariffMDCreated',False);
            Result.S['statusVMV']:='error';
            Result.S['displayNameVMV']:='';
            Result.S['statusMessageVMV']:='Doklad by neměl řádky.';
          end;
          except
            mOperation.SetFieldValueAsBoolean('X_TariffMDCreated',False);
            mString:='';
            for x:=0 to mDataHRList.count-1 do begin
              if x=0 then
              mString:=mDataHRList.Strings[x] else mString:=mString+#13#10+mDataHRList.Strings[x];
            end;
            mOperation.SetFieldValueAsString('X_TariffMDDataForHuman',mString+#13#10+AInput.AsString);
            mOperation.SetFieldValueAsString('X_TariffMDList',mJSON.AsString);
            Result.S['statusVMV']:='error';
            Result.S['displayNameVMV']:='';
            Result.S['statusMessageVMV']:=ExceptionMessage;
          end;
          //mOperation.SetFieldValueAsBoolean('X_TariffMDCreated',False);    //zakomentováno dne 12.11.2025
          mString:='';
            for x:=0 to mDataHRList.count-1 do begin
              if x=0 then
              mString:=mDataHRList.Strings[x] else mString:=mString+#13#10+mDataHRList.Strings[x];
            end;
          mOperation.SetFieldValueAsString('X_TariffMDDataForHuman',mVMVDocNumber+#13#10+mString+#13#10+AInput.AsString);
          mOperation.SetFieldValueAsString('X_TariffMDList',mJSON.AsString);
          mOperation.Save;
        end;

      finally
        mOperation.free;
      end;
       //konec výdeje
      except
       Result.S['status']:='error';
       Result.S['statusMessage']:= ExceptionMessage;
       Result.S['displayName']:='';
       Result.S['operationId']:='';
      end;

   end else begin
     Result.S['status']:='error';
     Result.S['statusMessage']:= 'Neexistuje spuštěná neukončená operace pro pracovníka';
     Result.S['displayName']:='';
     Result.S['operationId']:='';
   end;
 end else begin
  Result.S['status']:='error';
  Result.S['statusMessage']:='Některé ze vstupních ID je neplatné';
  Result.S['displayName']:='';
  Result.S['operationId']:='';
 end;
end;


function POST_PLMGetTariffJobOrder(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
 mVYPBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mVYP_ID:string;
 mMonth, mYear:Integer;
begin
 Result:=TJSONSuperObject.Create;
 mOS:=AContext.GetObjectSpace;
 if not(NxIsEmptyOID(AInput.S['workerId'])) then begin
   mMonth:=NxExtractMonth(date);
   mYear:=NxExtractYear(date);
   mVYP_ID:=mOS.SQLSelectFirstAsString('select id from plmjoborders where docqueue_id=''~S0000020A'' and x_worker_ID='+QuotedStr(AInput.S['workerId'])+' and month(docdate$date)='+IntToStr(mMonth)+' and year(docdate$date)='+IntToStr(mYear),'');
   if not(NxIsEmptyOID(mVYP_ID)) then begin
     mVYPBO:=mOS.CreateObject(Class_PLMJobOrder);
     mVYPBO.Load(mVYP_ID,nil);
     Result.S['status']:='ok';
     Result.S['displayName']:=mVYPBO.DisplayName;
     Result.S['id']:=mVYPBO.OID;
     mVYPBO.free;
   end else begin
     Result.S['status']:='error';
     Result.S['statusMessage']:= 'Neexistuje spuštěný režijní výrobní příkaz pro měsíc '+inttostr(mMonth)+' a rok '+IntToStr(mYear);
     Result.S['displayName']:='';
   end;
 end else begin
  Result.S['status']:='error';
  Result.S['statusMessage']:='ID pracovníka je prázdné';
  Result.S['displayName']:='';
 end;
end;


function POST_IssuedOrders(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
 mHeaderBO, mRowBO:TNxCustomBusinessObject;
 i:integer;
 mRows:TNxCustomBusinessMonikerCollection;
 mOS:TNxCustomObjectSpace;
 mDocQueue_ID, mStore_ID, mDivision_ID, mIODocQueue_ID:string;
 mInputParams:TNxParameters;
 mParam:TNxParameter;
 mImportMan: TNxDocumentImportManager;
 mRoundedQty, mRemainder: Extended;
begin
  Result := TJSONSuperObject.Create;
  mOS:=AContext.GetObjectSpace;
  try
    mHeaderBO:=mOS.CreateObject(Class_ReceivedOrder);
    mHeaderBO.New;
    mHeaderBO.prefill;
    mDocQueue_ID:=mOS.SQLSelectFirstAsString('Select id from docqueues where code='+QuotedStr(AInput.S['DocQueueCode'])+' and DocumentType='+QuotedStr('RO'),'');
    mIODocQueue_ID:=mOS.SQLSelectFirstAsString('Select id from docqueues where code='+QuotedStr(AInput.S['IODocQueueCode'])+' and DocumentType='+QuotedStr('IO'),'');
    mHeaderBO.SetFieldValueAsString('DocQueue_ID',mDocQueue_ID);
    mHeaderBO.SetFieldValueAsString('Firm_ID',mOS.SQLSelectFirstAsString('Select id from firms where firm_id is null and hidden='
        +QuotedStr('N')+' and orgidentnumber='+QuotedStr('26730804'),''));
    mHeaderBO.SetFieldValueAsString('ExternalNumber', AInput.S['ExternalNumber']);
    mHeaderBO.SetFieldValueAsString('X_ExternalDocument', AInput.S['X_ExternalDocument']);
    mHeaderBO.SetFieldValueAsString('Description',AInput.S['Description']);
    mHeaderBO.SetFieldValueAsInteger('TradeType',2);
    mHeaderBO.SetFieldValueAsString('IntrastatDeliveryTerm_ID','1000000000');
    mHeaderBO.SetFieldValueAsString('IntrastatTransactionType_ID','1000000000');
    mHeaderBO.SetFieldValueAsString('IntrastatTransportationType_ID','2000000000');
    mHeaderBO.SetFieldValueAsString('Country_ID','00000CZ000');
    mHeaderBO.SetFieldValueAsString('U_CZIssuedOrder_ID',AInput.S['IssuedOrder_ID']);
    mHeaderBO.SetFieldValueAsDateTime('X_Termin_dodani',AInput.DT8601['DeliveryDate']);
    mHeaderBO.SetFieldValueAsBoolean('Confirmed',True);
    mRows:=mHeaderBO.GetLoadedCollectionMonikerForFieldCode(mHeaderBO.GetFieldCode('Rows'));
    for i:= 0 to AInput.A['Rows'].Length -1 do begin
      mRowBO:=mRows.AddNewObject;
      mrowBO.Prefill;
      mStore_ID:=mOS.SQLSelectFirstAsString('Select id from stores where code='+QuotedStr(AInput.A['Rows'].O[i].S['StoreCode']),'');
      mDivision_ID:=mOS.SQLSelectFirstAsString('Select id from divisions where code='+QuotedStr(AInput.A['Rows'].O[i].S['DivisionCode']),'');
      mRowBO.SetFieldValueAsInteger('RowType', AInput.A['Rows'].O[i].I['RowType']);
      mRowBO.SetFieldValueAsString('Division_ID',mDivision_ID);
      mRowBO.SetFieldValueAsString('X_ProvideRow_ID',AInput.A['Rows'].O[i].S['Row_ID']);
      if AInput.A['Rows'].O[i].I['RowType']=3 then begin
        mRowBO.SetFieldValueAsString('Store_ID',mStore_ID);
        mRowBO.SetFieldValueAsString('StoreCard_ID',
            mOS.SQLSelectFirstAsString('select id from storecards where hidden='+QuotedStr('N')+ cSQL_X_AKTIVNI +' and code='+QuotedStr(AInput.A['Rows'].O[i].S['StoreCardCode']),''));
        if not(NxIsBlank(AInput.A['Rows'].O[i].S['PLStoreCardCode'])) then
        mRowBO.SetFieldValueAsString('X_PL_StoreCard_ID',
            mOS.SQLSelectFirstAsString('select id from storecards where hidden='+QuotedStr('N')+ cSQL_X_AKTIVNI +' and code='+QuotedStr(AInput.A['Rows'].O[i].S['PLStoreCardCode']),''));
        //KONTROLA ŠICÍ DÁVKY
        //mRoundedQty:= RoundUpToBatchQuantity(AInput.A['Rows'].O[i].D['Quantity'], mRowBO.GetFieldValueAsFloat('StoreCard_ID.X_Davka_Sici'));
        mRowBO.SetFieldValueAsFloat('Quantity', AInput.A['Rows'].O[i].D['Quantity']);     //mRoundedQty
      end else begin
        if AInput.A['Rows'].O[i].I['RowType']=2 then begin
          mRowBO.SetFieldValueAsFloat('Quantity',AInput.A['Rows'].O[i].D['Quantity']);
          mrowBO.SetFieldValueAsString('QUnit',AInput.A['Rows'].O[i].S['QUnit']);
        end;
        mRowBO.SetFieldValueAsString('Text',AInput.A['Rows'].O[i].S['Text']);
      end;
    end;
    mHeaderBO.save;
    if not(NxIsEmptyOID(mIODocQueue_ID)) then begin
      mInputParams := TNxParameters.Create;
      mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
      mParam.AsString:=mIODocQueue_ID;
      mImportMan := NxCreateDocumentImportManager(mOS, Class_ReceivedOrder, Class_IssuedOrder);
      try
        mImportMan.AddInputDocument(mHeaderBO.OID);
        mImportMan.LoadParams(mInputParams);
        mImportMan.Execute;
        mImportMan.CheckOutputDocument;
        if Assigned(mImportMan.OutputDocument) then begin
          mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', mIODocQueue_ID);
          mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID', mHeaderBO.GetFieldValueAsString('Firm_ID'));
          mImportMan.OutputDocument.SetFieldValueAsBoolean('Confirmed',true);
          mImportMan.OutputDocument.SetFieldValueAsString('Description',mHeaderBO.GetFieldValueAsString('Description'));
          mImportMan.OutputDocument.SetFieldValueAsDateTime('X_Datum_dodani',mHeaderBO.GetFieldValueAsDateTime('X_Termin_dodani'));
          mImportMan.OutputDocument.Save;
        end;
        Result.S['IODisplayName']:=mImportMan.OutputDocument.DisplayName;
        mImportMan.free;
      except
        Result.S['IODisplayName']:='';
      end;
    end;
    //POST_ImportManager(AContext, Class_ReceivedOrder, Class_IssuedOrder, mHeaderBO.OID, mHeaderBO.GetFieldValueAsString('DocQueue_ID.U_);

    Result.S['ID']:=mHeaderBO.OID;
    Result.S['Code']:=mHeaderBO.DisplayName;
    Result.S['Status']:='Ok';
    mHeaderBO.Free;
  except
    Result.S['ID']:='';
    Result.S['Code']:=ExceptionMessage;
    Result.S['Status']:='Error';
    Result.S['IODisplayName']:='';
    mHeaderBO.Free;
  end;
end;


function POST_InvoiceQueue(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
  mBO: TNxCustomBusinessObject;
  mDoc_ID: string;
begin
  mDoc_ID:= AContext.SQLSelectFirstAsString(
    ' SELECT ID FROM DefRollData '+
    ' WHERE CLSID = '+QuotedStr(Class_BO_Temp_Invoice_SK)+
    ' AND X_Synchronizace_ID = '+QuotedStr(AInput.S['DocumentID']));

  Result:= TJSONSuperObject.Create;
  if NxIsEmptyOID(mDoc_ID) then begin
    mBO:= AContext.GetObjectSpace.CreateObject(Class_BO_Temp_Invoice_SK);
    try
      try
        mBO.New;
        mBO.SetFieldValueAsString('X_Poznamka', AInput.AsString);
        mBO.SetFieldValueAsString('Name', AInput.S['DocumentName']);
        mBO.SetFieldValueAsString('X_Synchronizace_ID', AInput.S['DocumentID']);
        mBO.Save;
        Result.S['id']:= mBO.OID;
        Result.S['error']:= '';
      finally
        mBO.Free;
      end;
    except
      Result.S['id']:= '';
      Result.S['error']:= ExceptionMessage;
    end;
  end else begin
    Result.S['id']:= '';
    Result.S['error']:= 'Tato faktura již byla v ABRA CZ zaevidována';
  end;
end;


function POST_PLMWorkPlaces(AContext: TNXContext; AInput: TJSONSuperObject; APath: String):TJSONSuperObject;
var
  mOS: TNxCustomObjectSpace;
  mBO: TNxCustomBusinessObject;
  mWorkPlace_ID, mDivision_ID, mParent_ID, mSupplier_ID : string;
  i: integer;
begin
  mOS:= AContext.GetObjectSpace;
  Result:= TJSONSuperObject.Create;
  for i:= 0 to AInput.A['items'].Length -1 do begin
    mBO:= AContext.GetObjectSpace.CreateObject(Class_PLMWorkPlace);
    Result.O['result']:= Result.CreateJSONArray;
    Result.A['result'].O[i]:= Result.CreateJSON;
    try
      try
        mWorkPlace_ID:= mOS.SQLSelectFirstAsString(' SELECT ID FROM PLMWorkPlaces WHERE Hidden = ''A'' AND Code = '+QuotedStr(AInput.A['items'].O[i].S['Code']));
        if not NxIsEmptyOID(mWorkPlace_ID) then
        begin
          Result.A['result'].O[i].S['ID']:= '';
          Result.A['result'].O[i].S['Name']:= '';
          Result.A['result'].O[i].S['error']:= 'U položky '+AInput.A['items'].O[i].S['Name']+' nastala chyba: Položka je skrytá';
          Exit;
        end;

        mWorkPlace_ID:= mOS.SQLSelectFirstAsString(' SELECT ID FROM PLMWorkPlaces WHERE Hidden = ''N'' AND Code = '+QuotedStr(AInput.A['items'].O[i].S['Code']));
        mDivision_ID:= mOS.SQLSelectFirstAsString(' SELECT ID FROM Divisions WHERE Hidden=''N'' AND Code='+QuotedStr(AInput.A['items'].O[i].S['DivisionCode']));
        mParent_ID:= mOS.SQLSelectFirstAsString(' SELECT ID FROM PLMWorkPlaces WHERE Hidden = ''N'' AND Code = '+QuotedStr(AInput.A['items'].O[i].S['X_ParentCode']));
        mSupplier_ID:= mOS.SQLSelectFirstAsString(' SELECT ID FROM Firms WHERE Hidden = ''N'' AND Code = '+QuotedStr(AInput.A['items'].O[i].S['X_SupplierCode']));

        if NxIsEmptyOID(mDivision_ID) then begin
          Result.A['result'].O[i].S['ID']:= '';
          Result.A['result'].O[i].S['Name']:= '';
          Result.A['result'].O[i].S['error']:= AInput.A['items'].O[i].S['Name']+' nenalezeno středisko';
          exit;
        end;

        if NxIsEmptyOID(mWorkPlace_ID) then begin
          mBO.New;
          mBO.Prefill;
        end else begin
          mBO.Load(mWorkPlace_ID, nil);
        end;
        mBO.SetFieldValueAsString('Code', AInput.A['items'].O[i].S['Code']);
        mBO.SetFieldValueAsString('Name', AInput.A['items'].O[i].S['Name']);
        mBO.SetFieldValueAsString('X_SN', AInput.A['items'].O[i].S['X_SN']);
        mBO.SetFieldValueAsFloat('HourlyRate', AInput.A['items'].O[i].D['HourlyRate']);
        mBO.SetFieldValueAsString('Division_ID', mDivision_ID);
        mBO.SetFieldValueAsString('X_Parent_ID', mParent_ID);
        mBO.SetFieldValueAsString('X_Supplier_ID_ID', mSupplier_ID);         //eh??
        mBO.SetFieldValueAsDateTime('X_AquisitionDate', AInput.A['items'].O[i].D['X_AquisitionDate']);
        mBO.SetFieldValueAsDateTime('X_CommisionDate', AInput.A['items'].O[i].D['X_CommisionDate']);

        mBO.Save;
        Result.A['result'].O[i].S['ID']:= mBO.OID;
        Result.A['result'].O[i].S['Name']:= AInput.A['items'].O[i].S['Name'];
        Result.A['result'].O[i].S['error']:= '';
      except
        Result.A['result'].O[i].S['ID']:= '';
        Result.A['result'].O[i].S['Name']:= '';
        Result.A['result'].O[i].S['error']:= 'U položky '+AInput.A['items'].O[i].S['Name']+' nastala chyba: '+ExceptionMessage;
      end;
    finally
      mBO.Free;
    end;
  end;
end;


function POST_PLMPieceLists(AContext: TNXContext; AInput: TJSONSuperObject; APath: String):TJSONSuperObject;
var
  mOS: TNxCustomObjectSpace;
  mBO, mRow: TNxCustomBusinessObject;
  mRows: TNxCustomBusinessMonikerCollection;
  mPieceList_ID, mProduct_ID, mBusOrder_ID, mBusProject_ID, mBusTransaction_ID, mStoreCard_ID, mSupposedStore_ID, mPhase_ID : string;
  i, j: integer;
begin
  mOS:= AContext.GetObjectSpace;
  Result:= TJSONSuperObject.Create;
  for i:= 0 to AInput.A['items'].Length -1 do begin
    Result.O['result']:= Result.CreateJSONArray;
    Result.A['result'].O[i]:= Result.CreateJSON;
    mBO:= AContext.GetObjectSpace.CreateObject(Class_PLMPieceList);
    try
      try
        mProduct_ID:= mOS.SQLSelectFirstAsString(
          ' SELECT ID FROM StoreCards '+
          ' WHERE Hidden= ''N'' '+
          ' AND X_Aktivni = ''A'' '+
            cSQL_X_AKTIVNI+
          ' AND Code='+QuotedStr(AInput.A['items'].O[i].S['StoreCardCode']));

        if NxIsEmptyOID(mProduct_ID) then begin
          Result.A['result'].O[i].S['ID']:= '';
          Result.A['result'].O[i].S['Name']:= '';
          Result.A['result'].O[i].S['error']:= AInput.A['items'].O[i].S['Name']+ 'Nenalezena skladová karta výrobku';
          exit;
        end;

        mPieceList_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM PLMPieceLists WHERE StoreCard_ID = '+QuotedStr(mProduct_ID));
        if NxIsEmptyOID(mPieceList_ID) then begin
          mBO.New;
          mBO.Prefill;
        end else begin
          mBO.Load(mPieceList_ID, nil);
        end;
        mBO.SetFieldValueAsString('Name', AInput.A['items'].O[i].S['Name']);

        mBO.SetFieldValueAsString('StoreCard_ID', mProduct_ID);

        mBO.SetFieldValueAsInteger('PieceListType', AInput.A['items'].O[i].I['PieceListType']);
        mBO.SetFieldValueAsFloat('Quantity', AInput.A['items'].O[i].D['Quantity']);
        mBO.SetFieldValueAsString('Qunit', AInput.A['items'].O[i].S['Qunit']);
        mBusOrder_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM BusOrders WHERE Hidden=''N'' AND Code='+QuotedStr(AInput.A['items'].O[i].S['BusOrderCode']));
        mBusProject_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM BusProjects WHERE Hidden=''N'' AND Code='+QuotedStr(AInput.A['items'].O[i].S['BusProjectCode']));
        mBusTransaction_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM BusTransactions WHERE Hidden=''N'' AND Code='+QuotedStr(AInput.A['items'].O[i].S['BusTransactionCode']));

        mBO.SetFieldValueAsString('BusOrder_ID', mBusOrder_ID);
        mBO.SetFieldValueAsString('BusProject_ID', mBusProject_ID);
        mBO.SetFieldValueAsString('BusTransaction_ID', mBusTransaction_ID);
        mBO.SetFieldValueAsString('Note', AInput.A['items'].O[i].S['Note']);
        mRows:= mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
        for j:= 0 to mRows.Count -1 do begin
          mRows.BusinessObject[j].MarkForDelete;
        end;
        for j:=0 to AInput.A['items'].O[i].A['rows'].Length -1 do begin
          mRow:= mRows.AddNewObject;
          mStoreCard_ID:= mOS.SQLSelectFirstAsString(
            ' SELECT ID FROM StoreCards '+
            ' WHERE Hidden=''N'' '+
              cSQL_X_AKTIVNI+
            ' AND Code='+QuotedStr(AInput.A['items'].O[i].A['rows'].O[j].S['StoreCardCode']));

          mSupposedStore_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM Stores WHERE Hidden=''N'' AND Code='+QuotedStr(AInput.A['items'].O[i].A['rows'].O[j].S['SupposedStoreCode']));
          mPhase_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM PLMPhases WHERE Code ='+QuotedStr(AInput.A['items'].O[i].A['rows'].O[j].S['PhaseCode']));
          if NxIsEmptyOID(mStoreCard_ID) then begin
            Result.A['result'].O[i].S['ID']:= '';
            Result.A['result'].O[i].S['Name']:= '';
            Result.A['result'].O[i].S['error']:= AInput.A['items'].O[i].S['Name']+' nenalezena skladová karta materiálu '+AInput.A['items'].O[i].A['rows'].O[j].S['StoreCardCode'];
            exit;
          end;
          mRow.SetFieldValueAsInteger('PosIndex',       AInput.A['items'].O[i].A['rows'].O[j].I['PosIndex']);
          mRow.SetFieldValueAsString('StoreCard_ID',    mStoreCard_ID);
          mRow.SetFieldValueAsFloat('Quantity',         AInput.A['items'].O[i].A['rows'].O[j].D['Quantity']);
          //mRow.SetFieldValueAsString('Qunit',           AInput.A['items'].O[i].A['rows'].O[j].S['QUnit']);
          mRow.SetFieldValueAsInteger('Issue',          AInput.A['items'].O[i].A['rows'].O[j].I['Issue']);
          mRow.SetFieldValueAsBoolean('AllowMix',       AInput.A['items'].O[i].A['rows'].O[j].B['AllowMix']);
          mRow.SetFieldValueAsBoolean('Replaceable',    AInput.A['items'].O[i].A['rows'].O[j].B['Replaceable']);
          mRow.SetFieldValueAsBoolean('RecordsSN',      AInput.A['items'].O[i].A['rows'].O[j].B['RecordsSN']);
          mRow.SetFieldValueAsBoolean('DoNotMultiply',  AInput.A['items'].O[i].A['rows'].O[j].B['DoNotMultiply']);
          mRow.SetFieldValueAsString('Phase_ID',        mPhase_ID);
          mRow.SetFieldValueAsString('Description',     AInput.A['items'].O[i].A['rows'].O[j].S['Description']);
          mRow.SetFieldValueAsString('Note',            AInput.A['items'].O[i].A['rows'].O[j].S['Note']);
          //mRow.SetFieldValueAsString('SupposedStore_ID', mSupposedStore_ID);
          mRow.SetFieldValueAsInteger('CostingMethod',  AInput.A['items'].O[i].A['rows'].O[j].I['CostingMethod']);
          mRow.SetFieldValueAsFloat('WastePercentage',  AInput.A['items'].O[i].A['rows'].O[j].D['WastePercentage']);
        end;
        mBO.Save;
        Result.A['result'].O[i].S['ID']:= mBO.OID;
        Result.A['result'].O[i].S['Name']:= AInput.A['items'].O[i].S['Name'];
        Result.A['result'].O[i].S['error']:= '';
      except
        Result.A['result'].O[i].S['ID']:= '';
        Result.A['result'].O[i].S['Name']:= '';
        Result.A['result'].O[i].S['error']:= 'U položky '+AInput.A['items'].O[i].S['Name']+' nastala chyba: '+ExceptionMessage;
      end;
    finally
      mBO.Free;
    end;
  end;
end;


function POST_PLMRoutines(AContext: TNXContext; AInput: TJSONSuperObject; APath: String):TJSONSuperObject;
var
  mOS: TNxCustomObjectSpace;
  mBO, mRow, mMat, mPicBO: TNxCustomBusinessObject;
  mRows, mMaterials, mPlmPictures: TNxCustomBusinessMonikerCollection;
  mRoutine_ID, mProduct_ID, mBusOrder_ID, mBusProject_ID, mBusTransaction_ID, mStoreCard_ID, mSupposedStore_ID, mRoutineType_ID, mPhase_ID : string;
  mSalaryClass_ID, mWorkPlace_ID, mMatSC_ID, mPLMPicture_ID: string;
  i, j, k, p: integer;
begin
  mOS:= AContext.GetObjectSpace;
  Result:= TJSONSuperObject.Create;
  for i:= 0 to AInput.A['items'].Length -1 do begin
    Result.O['result']:= Result.CreateJSONArray;
    Result.A['result'].O[i]:= Result.CreateJSON;
    mBO:= AContext.GetObjectSpace.CreateObject(Class_PLMRoutine);
    try
      try
        mProduct_ID:= mOS.SQLSelectFirstAsString(
          ' SELECT ID FROM StoreCards '+
          ' WHERE Hidden= ''N'' '+
            cSQL_X_AKTIVNI+
          ' AND IsProduct=''A'' '+
          ' AND Code='+QuotedStr(AInput.A['items'].O[i].S['StoreCardCode']));

        if NxIsEmptyOID(mProduct_ID) then begin
          Result.A['result'].O[i].S['ID']:= '';
          Result.A['result'].O[i].S['DisplayName']:= '';
          Result.A['result'].O[i].S['error']:= AInput.A['items'].O[i].S['Name'] +' nenalezena skladová karta výrobku';
          exit;;
        end;

        mRoutine_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM PLMRoutines WHERE StoreCard_ID = '+QuotedStr(mProduct_ID));
        if NxIsEmptyOID(mRoutine_ID) then begin
          mBO.New;
          mBO.Prefill;
        end else begin
          mBO.Load(mRoutine_ID, nil);
        end;
        mBusOrder_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM BusOrders WHERE Hidden=''N'' AND Code='+QuotedStr(AInput.A['items'].O[i].S['BusOrderCode']));
        mBusProject_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM BusProjects WHERE Hidden=''N'' AND Code='+QuotedStr(AInput.A['items'].O[i].S['BusProjectCode']));
        mBusTransaction_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM BusTransactions WHERE Hidden=''N'' AND Code='+QuotedStr(AInput.A['items'].O[i].S['BusTransactionCode']));
        mRoutineType_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM PLMRoutineTypes WHERE Code='+QuotedStr(AInput.A['items'].O[i].S['RoutineTypeCode']));
        if NxIsEmptyOID(mRoutineType_ID) then begin
          Result.A['result'].O[i].S['ID']:= '';
          Result.A['result'].O[i].S['DisplayName']:= '';
          Result.A['result'].O[i].S['error']:= AInput.A['items'].O[i].S['Name']+ ' nenalezen typ postupu';
          exit;;
        end;

        mBO.SetFieldValueAsString('Name', AInput.A['items'].O[i].S['Name']);
        mBO.SetFieldValueAsString('StoreCard_ID', mProduct_ID);
        mBO.SetFieldValueAsString('RoutineType_ID', mRoutineType_ID);
        //mBO.SetFieldValueAsFloat('Quantity', AInput.A['items'].O[i].D['Quantity']);
        mBO.SetFieldValueAsString('Qunit', AInput.A['items'].O[i].S['Qunit']);
        mBO.SetFieldValueAsString('BusOrder_ID', mBusOrder_ID);
        mBO.SetFieldValueAsString('BusProject_ID', mBusProject_ID);
        mBO.SetFieldValueAsString('BusTransaction_ID', mBusTransaction_ID);
        mBO.SetFieldValueAsString('Note', AInput.A['items'].O[i].S['Note']);
        mRows:= mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));

        for j:= 0 to mRows.Count -1 do begin
          mRows.BusinessObject[j].MarkForDelete;
        end;

        for j:=0 to AInput.A['items'].O[i].A['rows'].Length -1 do begin
          mPhase_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM PLMPhases WHERE Code ='+QuotedStr(AInput.A['items'].O[i].A['rows'].O[j].S['PhaseCode']));
          mSalaryClass_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM PLMSalaryClasses WHERE Code ='+QuotedStr(AInput.A['items'].O[i].A['rows'].O[j].S['SalaryClassCode']));
          mWorkPlace_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM PLMWorkPlaces WHERE Code ='+QuotedStr(AInput.A['items'].O[i].A['rows'].O[j].S['WorkPlaceCode']));
          if (NxIsEmptyOID(mSalaryClass_ID)) or (NxIsEmptyOID(mWorkPlace_ID)) then begin
            Result.A['result'].O[i].S['ID']:= '';
            Result.A['result'].O[i].S['DisplayName']:= '';
            Result.A['result'].O[i].S['error']:= AInput.A['items'].O[i].S['Name']+ ' nenalezena etapa, tarifní třída nebo pracoviště';
            exit;
          end;

          mRow:= mRows.AddNewObject;
          mRow.Prefill;
          mRow.SetFieldValueAsInteger('PosIndex',       AInput.A['items'].O[i].A['rows'].O[j].I['PosIndex']);
          mRow.SetFieldValueAsString('Phase_ID',       mPhase_ID);
          mRow.SetFieldValueAsString('Title',           AInput.A['items'].O[i].A['rows'].O[j].S['Title']);
          mRow.SetFieldValueAsFloat('TAC',              AInput.A['items'].O[i].A['rows'].O[j].D['TAC']);
          mRow.SetFieldValueAsFloat('TBC',              AInput.A['items'].O[i].A['rows'].O[j].D['TBC']);
          mRow.SetFieldValueAsBoolean('Cooperation',    AInput.A['items'].O[i].A['rows'].O[j].B['Cooperation']);
          mRow.SetFieldValueAsBoolean('Finished',       AInput.A['items'].O[i].A['rows'].O[j].B['Finished']);
          mRow.SetFieldValueAsBoolean('Batch',          AInput.A['items'].O[i].A['rows'].O[j].B['Batch']);
          mRow.SetFieldValueAsBoolean('Ongoing',        AInput.A['items'].O[i].A['rows'].O[j].B['Ongoing']);
          mRow.SetFieldValueAsBoolean('Planned',        AInput.A['items'].O[i].A['rows'].O[j].B['Planned']);
          mRow.SetFieldValueAsFloat('AdvanceQuantity',  AInput.A['items'].O[i].A['rows'].O[j].D['AdvanceQuantity']);
          mRow.SetFieldValueAsInteger('CompulsoryOperation', AInput.A['items'].O[i].A['rows'].O[j].I['CompulsoryOperation']);
          mRow.SetFieldValueAsString('SalaryClass_ID',  mSalaryClass_ID);
          mRow.SetFieldValueAsString('WorkPlace_ID',    mWorkPlace_ID);
          mRow.SetFieldValueAsInteger('CRPGrain',       AInput.A['items'].O[i].A['rows'].O[j].I['CRPGrain']);

          mRow.SetFieldValueAsBoolean('Suspend',        AInput.A['items'].O[i].A['rows'].O[j].B['Suspend']);
          mRow.SetFieldValueAsString('Note',           AInput.A['items'].O[i].A['rows'].O[j].S['Note']);

          mMaterials:= mRow.GetLoadedCollectionMonikerForFieldCode(mRow.GetFieldCode('Materials'));
          for k:= 0 to mMaterials.Count -1 do begin
            mMaterials.BusinessObject[k].MarkForDelete;
          end;

          for k:=0 to AInput.A['items'].O[i].A['rows'].O[j].A['materials'].Length -1 do begin
            mMatSC_ID:= mOS.SQLSelectFirstAsString(
              ' SELECT ID FROM StoreCards '+
              ' WHERE Hidden=''N'' '+
                cSQL_X_AKTIVNI +
              ' AND Code='+QuotedStr(AInput.A['items'].O[i].A['rows'].O[j].A['materials'].O[k].S['StoreCardCode']));

            if NxIsEmptyOID(mMatSC_ID) then begin
              Result.A['result'].O[i].S['ID']:= '';
              Result.A['result'].O[i].S['DisplayName']:= '';
              Result.A['result'].O[i].S['error']:= AInput.A['items'].O[i].S['Name']+ ' nenalezena karta použitého materiálu';
              exit;
            end;
            mMat:= mMaterials.AddNewObject;
            mMat.SetFieldValueAsInteger('PosIndex', AInput.A['items'].O[i].A['rows'].O[j].A['materials'].O[k].I['PosIndex']);
            mMat.SetFieldValueAsString('StoreCard_ID', mMatSC_ID);
            mMat.SetFieldValueAsBoolean('AllQuantity', AInput.A['items'].O[i].A['rows'].O[j].A['materials'].O[k].B['AllQuantity']);
            mMat.SetFieldValueAsBoolean('DoNotMultiply', AInput.A['items'].O[i].A['rows'].O[j].A['materials'].O[k].B['DoNotMultiply']);
            mMat.SetFieldValueAsFloat('UnitQuantity', AInput.A['items'].O[i].A['rows'].O[j].A['materials'].O[k].D['UnitQuantity']);
            mMat.SetFieldValueAsString('QUnit', AInput.A['items'].O[i].A['rows'].O[j].A['materials'].O[k].S['QUnit']);
          end;

          mPlmPictures:= mRow.GetLoadedCollectionMonikerForFieldCode(mRow.GetFieldCode('Rows'));
          for p:= 0 to mPlmPictures.Count -1 do begin
            mPlmPictures.BusinessObject[p].MarkForDelete;
          end;
          for p:= 0 to AInput.A['items'].O[i].A['rows'].O[j].A['plmPictures'].Length -1 do begin
            mPLMPicture_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM PLMPictures WHERE Name = '+QuotedStr(AInput.A['items'].O[i].A['rows'].O[j].A['plmPictures'].O[p].S['Name']));
            if NxIsEmptyOID(mPLMPicture_ID) then
              mPLMPicture_ID:= ImportImage(mOS, AInput.A['items'].O[i].A['rows'].O[j].A['plmPictures'].O[p].S['Picture_ID']);
            if not(NxIsEmptyOID(mPLMPicture_ID)) then begin
              mPicBO:= mPlmPictures.AddNewObject;
              mPicBO.SetFieldValueAsString('PLMPicture_ID', mPLMPicture_ID);
            end else begin
              Result.A['result'].O[i].S['ID']:= '';
              Result.A['result'].O[i].S['DisplayName']:= '';
              Result.A['result'].O[i].S['error']:= AInput.A['items'].O[i].S['Name']+ ' nepodařilo se synchronizovat obrázek technologického postupu.';
              exit;
            end;
          end;
        end;
        mBO.Save;
        Result.A['result'].O[i].S['ID']:= mBO.OID;
        Result.A['result'].O[i].S['DisplayName']:= mBO.DisplayName;
        Result.A['result'].O[i].S['error']:= '';
      except
        Result.A['result'].O[i].S['ID']:= '';
        Result.A['result'].O[i].S['DisplayName']:= '';
        Result.A['result'].O[i].S['error']:= 'U položky '+AInput.A['items'].O[i].S['Name']+' nastala chyba: '+ExceptionMessage;
      end;
    finally
      mBO.Free;
    end;
  end;
end;



function GetStoreMenuID(AOS: TNxCustomObjectSpace; AText, APath: string): string;
var
  mBO: TNxCustomBusinessObject;
  mList: TStringList;
  i: integer;
begin
  Result:= '';
  mList:= TStringList.Create;
  try
    AOS.SQLSelect('SELECT ID FROM StoreMenu WHERE Hidden=''N'' AND Text='+QuotedStr(AText), mList);
    for i:=0 to mList.Count -1 do begin
      mBO:= AOS.CreateObject(Class_StoreMenuItem);
      try
        mBO.Load(mList[i], nil);
        if mBO.GetFieldValueAsString('FullPath') = APath then Result := mBO.OID;
      finally
        mBO.Free;
      end;
    end;
  finally
    mList.Free;
  end;
end;

function GetOrCreateIntrastatCode(AOS: TNxCustomObjectSpace; ACode, ADescription, AUnitCode: string; AConstantWeight: Extended; AOptionalWeight: Boolean): string;
var
  mIntrastat_ID: string;
  mBO: TNxCustomBusinessObject;
begin
  Result:='';
  if not(ACode='') then begin
    mIntrastat_ID:= AOS.SQLSelectFirstAsString('SELECT ID FROM IntrastatCommodities WHERE Code = '+QuotedStr(ACode));
    if NxIsEmptyOID(mIntrastat_ID) then begin
      mBO:= AOS.CreateObject(Class_IntrastatCommodity);
      try
        mBO.New;
        mBO.Prefill;
        mBO.SetFieldValueAsString('Code', ACode);
        mBO.SetFieldValueAsString('Description', ADescription);
        mBO.SetFieldValueAsString('UnitCode', AUnitCode);
        mBO.SetFieldValueAsFloat('ConstantWeight', AConstantWeight);
        mBO.SetFieldValueAsBoolean('WeightIsOptional', AOptionalWeight);
        mBO.Save
      finally
        mIntrastat_ID:= mBO.OID;
        mBO.Free;
      end;
    end;
    Result:= mIntrastat_ID;
  end;
end;

function POST_DeleteRow(AContext: TNXContext; AInput: TJSONSuperObject; APath: String):TJSONSuperObject;
var
  mOS: TNxCustomObjectSpace;
  mBO:TNxCustomBusinessObject;
  mRows:TNxCustomBusinessMonikerCollection;
  i:integer;
begin
  Result:= TJSONSuperObject.Create;
  try
    mOS:= AContext.GetObjectSpace;
    if not(NxIsEmptyOID(AInput.S['deliveryId'])) then begin
     try
      mBO:=mOS.CreateObject(Class_BillOfDelivery);
      mBO.load(AInput.S['deliveryId'],nil);
      mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
      for i:=0 to mRows.Count-1 do begin
        if mRows.BusinessObject[i].oid = AInput.S['rowId'] then mRows.BusinessObject[i].MarkForDelete;
      end;
      Result.S['status']:='OK';
      Result.I['count']:=mRows.CountOfNotDeleted;
      Result.S['statusMessage']:= '';
      Result.S['billOfDeliveryDoc']:=mBO.DisplayName;
      {if mRows.CountOfNotDeleted=0 then begin
       Result.S['statusMessage']:= mbo.DisplayName+' - smazán';
       Result.S['billOfDeliveryDoc']:='';
       Result.I['count']:=0;
       mbo.Delete;
      end else} mbo.save;
     except
      Result.S['status']:='error';
      Result.S['statusMessage']:= ExceptionMessage;
      Result.S['billOfDeliveryDoc']:='a';
     end;
    end;
  except
    Result.S['status']:='error';
    Result.S['statusMessage']:= ExceptionMessage;
    Result.S['billOfDeliveryDoc']:='b';
  end;
end;


function POST_ExpeditionCoverage(AContext: TNXContext; AInput: TJSONSuperObject; APath: String):TJSONSuperObject;
var
  mOS: TNxCustomObjectSpace;
  mStoreCard_ID, mReceivedOrderRow_ID, mReceivedOrder_ID, mStore_ID, mBOD_ID, mSubBatch_ID, mBatch_ID, mEAN: string;
  mSSBatchQuantity, mQuantity, mOriginalQuantity: Extended;
  mROBO, mSubBatchBO, mBODRow, mBatchBO, mBODBO: TNxCustomBusinessObject;
  mRORows, mRows, mBODRows, mBatches: TNxCustomBusinessMonikerCollection;
  i,j,k,l,m: integer;
  mBODDocQueue_ID, mRODocQueue_ID, mJODocQueue_ID, mJOR_ID, mPOZ_ID:string;
  mInputParams:TNxParameters;
  mParam:TNxParameter;
  mImportMan:TNxDocumentImportManager;
  mRowList:TStringList;
  mRowJSON, mBatchJSON:TJSONSuperObject;
begin
  try
    mOS:= AContext.GetObjectSpace;
    Result:= TJSONSuperObject.Create;
    mEAN:=AInput.S['ean'];
    if NxIsBlank(mEAN) then begin
     mStoreCard_ID:= mOS.SQLSelectFirstAsString('SELECT StoreCard_ID FROM StoreBatches WHERE Name = '+QuotedStr(AInput.S['batch']));
    end else begin
     mStoreCard_ID:=mOS.SQLSelectFirstAsString('SELECT A.id FROM StoreCards A WHERE (A.EAN LIKE N'+QuotedStr(mEAN)+' ESCAPE '+QuotedStr('~')+') OR '+
                                              '(A.ID IN (SELECT SU.Parent_ID FROM StoreEANs SE JOIN StoreUnits SU ON SE.Parent_Id = SU.Id '+
                                              'WHERE SU.Parent_ID = A.ID AND SE.Ean LIKE N'+QuotedStr(mEAN)+' ESCAPE '+QuotedStr('~')+')) AND (A.Hidden = ''N'' )','');
    end;
    if not(NxIsEmptyOID(mStoreCard_ID)) then begin
      mSubBatch_ID:= mOS.SQLSelectFirstAsString(
        ' SELECT SSB.ID FROM StoreSubBatches SSB '+
        ' JOIN StoreBatches SB ON SB.ID = SSB.StoreBatch_ID '+
        ' WHERE SB.Name = '+QuotedStr(AInput.S['batch'])+
        ' AND SSB.Store_ID = '+QuotedStr(AInput.S['storeId'])+
        ' AND SB.StoreCard_ID = '+QuotedStr(mStoreCard_ID),'');
      mSubBatchBO:= mOS.CreateObject(Class_StoreSubBatch);
      try
        if not(NxIsEmptyOID(mSubBatch_ID)) then begin
          mSubBatchBO.Load(mSubBatch_ID, nil);
          mBatch_ID:= mSubBatchBO.GetFieldValueAsString('StoreBatch_ID');
          mSSBatchQuantity:= mSubBatchBO.GetFieldValueAsFloat('Quantity');
        end else begin
          Result.S['status']:='error';
          Result.S['statusMessage']:= 'Nepodařilo se nalézt dílčí šarži "'+AInput.S['batch']+'" na skladě s ID "'+AInput.S['storeId']+'".';
          Result.S['billOfDeliveryDoc']:='';
        end;
      finally
        mSubBatchBO.Free;
      end;

      if AInput.D['quantity'] = 0 then
        mQuantity:= mSSBatchQuantity
      else
        mQuantity:= AInput.D['quantity'];
      mJODocQueue_ID:=mOS.SQLSelectFirstAsString('SELECT a.docqueue_id FROM PLMJobOrders A '+
                                                 'JOIN StoreCards SC ON SC.ID=A.StoreCard_ID '+
                                                 'WHERE (A.ID IN   (SELECT N.Parent_ID FROM PLMJobOrdersSN JOSN '+
                                                 'JOIN StoreBatches SB ON SB.ID = JOSN.StoreBatch_ID '+
                                                 'JOIN PLMJOOutputItems MI ON JOSN.Parent_ID = MI.ID '+
                                                 'JOIN PLMJONodes N ON N.ID = MI.Owner_ID '+
                                                 'WHERE SB.Name='+QuotedStr(AInput.S['batch'])+')) and a.storecard_id='+QuotedStr(mStoreCard_ID),'');
      if mJODocQueue_ID='~S00000207' then mRODocQueue_ID:='~S00000402';     //  SVYP/SOPMP
      if mJODocQueue_ID='~S00000802' then mRODocQueue_ID:='~S00000901';     //  SVYPI/SOPMPI
      {zaměnit row za row navázaný na JO, když nenajde tak except}
      mJOR_ID:=mOS.SQLSelectFirstAsString('SELECT A.ID FROM PLMJobOrders A '+
                                                 'JOIN StoreCards SC ON SC.ID=A.StoreCard_ID '+
                                                 'WHERE (A.ID IN   (SELECT N.Parent_ID FROM PLMJobOrdersSN JOSN '+
                                                 'JOIN StoreBatches SB ON SB.ID = JOSN.StoreBatch_ID '+
                                                 'JOIN PLMJOOutputItems MI ON JOSN.Parent_ID = MI.ID '+
                                                 'JOIN PLMJONodes N ON N.ID = MI.Owner_ID '+
                                                 'WHERE SB.Name='+QuotedStr(AInput.S['batch'])+')) and a.storecard_id='+QuotedStr(mStoreCard_ID),'');
      mPOZ_ID:=mOS.SQLSelectFirstAsString('Select id from plmproducerequests where JobOrder_ID='+QuotedStr(mJOR_ID),'');
      mReceivedOrderRow_ID:=mOS.SQLSelectFirstAsString('select ro2.id from receivedorders2 ro2 '+
                                                       'left join relations r on r.leftside_id=ro2.parent_id where '+
                                                       '(ro2.deliveredquantity<ro2.quantity) and '+
                                                       'r.rightside_id='+QuotedStr(mPOZ_ID)+' and r.rel_def=1620 and ro2.storecard_id='+QuotedStr(mStoreCard_ID),'');
      //změna 16.9.2025 na konkrétní řádek OP z VYP
      //23.9.2026 doplněna podmínka na čerpatelný řádek OP z VYP
      {mReceivedOrderRow_ID:= mOS.SQLSelectFirstAsString(
        ' SELECT RO2.ID FROM ReceivedOrders RO '+
        ' JOIN ReceivedOrders2 RO2 ON RO2.Parent_ID = RO.ID '+
        ' JOIN StoreCards SC ON SC.ID = RO2.StoreCard_ID '+
        ' JOIN DocQueues DQ ON DQ.ID = RO.DocQueue_ID '+
        ' WHERE RO2.StoreCard_ID = '+QuotedStr(mStoreCard_ID)+
        ' AND RO.Closed = ''N'' '+
        ' AND RO.docqueue_id='+QuotedStr(mRODocQueue_ID)+       // doplněno dne 26.8.2025 pro dohledávání správné SOPMP SOPMPI
        ' AND ((RO2.Quantity - RO2.DeliveredQuantity) > 0) '+
       // ' AND ((RO2.Quantity - RO2.DeliveredQuantity) >= SC.X_Davka_sici) '+   zakomentováno z důvodů změn šicích dávek v průběhu času. 19.11.2024
        ' AND ((RO2.Quantity - RO2.DeliveredQuantity) >= '+NxFloatToIBStr(mQuantity)+') '+
        ' ORDER BY RO.DocDate$DATE ASC ');  }
      //Result.S['receivedOrderRowId']:= mReceivedOrderRow_ID;
      if not(NxIsEmptyOID(mReceivedOrderRow_ID)) and (mQuantity>0) then begin
        mReceivedOrder_ID:= mOS.SQLSelectFirstAsString('SELECT Parent_ID FROM ReceivedOrders2 WHERE ID='+QuotedStr(mReceivedOrderRow_ID));
        //Display name, quantity, delivered quantity, množství na dílčí šarži,
        mROBO:= mOS.CreateObject(Class_ReceivedOrder);
        mBODBO:= mOS.CreateObject(Class_BillOfDelivery);
        try
          //Result.S['receivedOrderId']:= mReceivedOrder_ID;
          mROBO.Load(mReceivedOrder_ID, nil);
          mRORows:= mROBO.GetLoadedCollectionMonikerForFieldCode(mROBO.GetFieldCode('Rows'));
          for i:=0 to mRORows.Count -1 do begin
            if mRORows.BusinessObject[i].OID = mReceivedOrderRow_ID then begin
              mRowList:=TStringList.create;
              mRowList.add(mReceivedOrderRow_ID);

              mBODDocQueue_ID:= AInput.S['deliveryQueueId'];

              if not(NxIsEmptyOID(mBODDocQueue_ID)) then begin
                mInputParams := TNxParameters.Create;
                mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                mParam.AsString:=mBODDocQueue_ID;
                mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader'); // jen povolene radky
                mParam.AsString := mROBO.OID;
                mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedRows'); // jen povolene radky
                mParam.AsString := mRowList.Text;
                mImportMan := NxCreateDocumentImportManager(AContext.GetObjectSpace, Class_ReceivedOrder, Class_BillOfDelivery);
                try
                  if not(NxIsEmptyOID(AInput.S['deliveryId'])) then begin
                    mBODBO.Load(AInput.S['deliveryId'], nil);

                    //ALEC - 30.09.2026 - ošetření proti zavolání synchronizace a dalšímu importování řádků
                    if mBODBO.GetFieldValueAsString('PMState_ID') <> cStateFinished then
                      RaiseException('Doklad nelze dále upravovat. Procesní stav je '+mBODBO.GetFieldValueAsString('PMState_ID.Code'));

                    mImportMan.OutputDocument:= mBODBO;
                  end;
                  mImportMan.AddInputDocument(mROBO.OID);
                  mImportMan.LoadParams(mInputParams);
                  mImportMan.Execute;
                  //mImportMan.CheckOutputDocument;
                  if Assigned(mImportMan.OutputDocument) then begin
                    mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', mBODDocQueue_ID);
                    //mImportMan.OutputDocument.SetFieldValueAsString('X_ExternalDocument', '');    //promažeme ať se nám neplete s číslama příjemek
                    mBODRows:= mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
                    for j:= 0 to mBODRows.Count -1 do begin
                      mBODRow:= mBODRows.BusinessObject[j];
                      mOriginalQuantity:= mOS.SQLSelectFirstAsExtended('SELECT Quantity FROM StoreDocuments2 WHERE ID='+QuotedStr(mBODRow.OID),0);
                      if (mBODRow.GetFieldValueAsString('ProvideRow_ID') = mReceivedOrderRow_ID) {and (osNew in mBODRow.State)} then begin
                        mBODRow.SetFieldValueAsFloat('Quantity', mOriginalQuantity + mSSBatchQuantity);
                        mBatches:= mBODRow.GetLoadedCollectionMonikerForFieldCode(mBODRow.GetFieldCode('DocRowBatches'));
                        {for k:= 0 to mBatches.Count -1 do begin
                          mBatches.BusinessObject[k].MarkForDelete;
                        end; }
                        mBatchBO:= mBatches.AddNewObject;
                        mBatchBO.SetFieldValueAsBoolean('NewBatch', False);
                        mBatchBO.SetFieldValueAsString('StoreBatch_ID', mBatch_ID);
                        mBatchBO.SetFieldValueAsFloat('Quantity', mSSBatchQuantity);
                      end;
                    end;
                    //doplnit do result kolekci rows včetně kolekce storebatch
                    mImportMan.OutputDocument.Save;
                    mBODRows:= mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
                    //pokud po save nebude obsahovat šarži except
                    Result.O['rows']:=Result.CreateJSONArray;
                    for m:=0 to mBODRows.count-1 do begin
                      mRowJSON:=TJSONSuperObject.create;
                      mBODRow:= mBODRows.BusinessObject[m];
                      mRowJSON.S['rowId']:=mBODRow.OID;
                      mRowJSON.I['objVersion']:=mBODRow.GetFieldValueAsInteger('ObjVersion');
                      mRowJSON.S['storeCardId']:=mBODRow.GetFieldValueAsString('StoreCard_ID');
                      mBatches:= mBODRow.GetLoadedCollectionMonikerForFieldCode(mBODRow.GetFieldCode('DocRowBatches'));
                      mRowJSON.O['batches']:=mRowJSON.CreateJSONArray;
                      if mBatches.CountOfNotDeleted>0 then begin
                        mBatchJSON:=TJSONSuperObject.Create;
                        for l:=0 to mBatches.count-1 do begin
                          mBatchJSON:=TJSONSuperObject.Create;
                          mBatchBO:=mBatches.BusinessObject[l];
                          mBatchJSON.S['batchRowId']:=mBatchBO.OID;
                          mBatchJSON.S['batchName']:=mBatchBO.GetFieldValueAsString('StoreBatch_ID.Name');
                          mBatchJSON.D['batchQuantity']:=mBatchBO.GetFieldValueAsFloat('Quantity');
                          mRowJSON.A['batches'].add(mBatchJSON);
                        end;
                      end;
                      Result.A['rows'].Add(mRowJSON);
                    end;
                    Result.S['receivedOrderDoc']:= mROBO.DisplayName;
                    Result.S['billOfDeliveryDoc']:= mImportMan.OutputDocument.DisplayName;
                    Result.S['receivedOrderRow_id']:= mRORows.BusinessObject[i].OID;
                    Result.S['storeCardName']:= mRORows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID.Name');
                    Result.D['quantity']:= mRORows.BusinessObject[i].GetFieldValueAsFloat('quantity');
                    Result.D['deliveredQuantity']:= mRORows.BusinessObject[i].GetFieldValueAsFloat('deliveredQuantity')+mOriginalQuantity;
                    Result.D['subBatchQuantity']:= mSSBatchQuantity;
                    Result.S['deliveryId']:= mImportMan.OutputDocument.OID;
                  end;
                  //Result.S['IODisplayName']:=mImportMan.OutputDocument.DisplayName;
                  mImportMan.Free;
                except
                  Result.S['status']:='error';
                  Result.S['statusMessage']:= ExceptionMessage;
                  Result.S['billOfDeliveryDoc']:='';
                end;
              end;
            end;
          end;
        finally
          mROBO.Free;
          mBODBO.Free;
        end;

      end else begin
        Result.S['status']:='error';
        Result.S['statusMessage']:= 'Nepodařilo se dohledat objednávku přijatou nebo není množství na skladě';
        Result.S['billOfDeliveryDoc']:='';
      end;
    end;
  except
    Result.S['status']:='error';
    Result.S['statusMessage']:= ExceptionMessage;
    Result.S['billOfDeliveryDoc']:='';
  end;
end;


function GetIDFromDB(AOS: TNxCustomObjectSpace; ATable, ACLSID, ACode: string;):string;
begin
  Result:= AOS.SQLSelectFirstAsString(
    ' SELECT ID FROM '+ATable+' AS A '+
    ' WHERE A.CLSID='+QuotedStr(ACLSID)+
    ' AND A.Code='+QuotedStr(ACode));
end;

function GetIDFromTable(AOS: TNxCustomObjectSpace; ATable, ACode: string;): String;
begin
    Result:= AOS.SQLSelectFirstAsString(
      ' SELECT ID FROM '+ATable+' AS A'+
      ' WHERE A.Hidden=''N'' AND Code='+QuotedStr(ACode));
end;

function ValueDialog(aSite:TSiteForm;var aList:TStringList;var aValue, aName:string;) : boolean;
var
  mForm : TForm;
  mBtn : TButton;
  mLbl : TLabel;
  mValueCB:TComboBox;
begin
  Result := False;
  mForm := TForm.Create(Application.MainForm);
  mForm.BorderIcons := [biSystemMenu];
  mForm.Left := 30;
  mForm.Top := 50;
  mForm.Width := 330;  // sirka
  mForm.Height := 100; // vyska
  mForm.Caption := 'Vyberte '+aName;
  mForm.OnCloseQuery:= @OnFormCloseAction;

  mLbl := TLabel.Create(mForm);
  mLbl.Caption := 'Hodnota';
  mLbl.Left := 10;
  mLbl.Top := 10;
  mLbl.Name := 'lblQuantity';
  mForm.InsertControl(mLbl);

  mValueCB:= TComboBox.Create(mForm);
  mValueCB.Parent:=mForm;
  mValueCB.Left := 60;
  mValueCB.Top := 8;
  mValueCB.Width := 240;
  mValueCB.Items:=aList;
  mValueCB.ItemIndex:=0;

  mBtn := TButton.Create(mForm);
  mBtn.Width := 75;
  mBtn.Height := 25;
  mBtn.Caption := 'OK';
  mBtn.ModalResult := mrOk;
  mBtn.Cancel := False;
  mBtn.Default := True;
  mBtn.Left :=  mForm.Width - 2*(mBtn.Width+2) - 20;
  mBtn.Top := mForm.Height - mBtn.Height - 40;
  mBtn.Name := 'btnOK';
  mForm.InsertControl(mBtn);

  mBtn := TButton.Create(mForm);
  mBtn.Width := 75;
  mBtn.Height := 25;
  mBtn.Caption := 'Storno';
  mBtn.ModalResult := mrCancel;
  mBtn.Cancel := True;
  mBtn.Left := mForm.Width - (mBtn.Width+2) - 20;;
  mBtn.Top := mForm.Height - mBtn.Height - 40;
  mBtn.Name := 'btnCancel';
  mForm.InsertControl(mBtn);

  Result := mForm.ShowModal(Asite)= mrOK;
  if Result then begin
    aValue:=mValueCB.Text;
  end;
end;

procedure OnFormCloseAction(Sender: TObject; var Action: TCloseAction);
begin
  if Action = caHide then TForm(Sender).ModalResult := mrCancel;
end;

procedure SendInternalMail(var AOS:TNxCustomObjectSpace;var ATo, ASubject,ABody,aAccount_ID, aObjectID, aObjectCLSID:string);
Var
  mMailBO,mUserXLink:TNxCustomBusinessObject;
  mMRecipients:TNxCustomBusinessMonikerCollection;
  mMailRecipient:TNxCustomBusinessObject;
begin
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('EmailAccount_ID',aAccount_ID);
     mMailBO.SetFieldValueAsString('Subject',ASubject);
     mMailBO.SetFieldValueAsString('BodySavedAs','1');
     mMailbo.SetFieldValueAsInteger('SentState',1);
     mMailBO.SetFieldValueAsString('Body',ABody);
     mMRecipients:=mMailBO.GetCollectionMonikerForFieldCode(mMailBO.GetFieldCode('Recipients'));

     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ATo);
     mMailRecipient.SetFieldValueAsInteger('EmailType',0);
     mMailBO.Save;
     if not(NxIsEmptyOID(aObjectID)) then begin
     mUserXLink := aOS.CreateObject(Class_UserXLink);
      try
        mUserXLink.New;
        mUserXLink.Prefill;
        mUserXLink.SetFieldValueAsString('SourceCLSID', aObjectCLSID);
        mUserXLink.SetFieldValueAsString('Source_ID', aObjectID);
        mUserXLink.SetFieldValueAsString('DestinationCLSID', Class_EmailSent);
        mUserXLink.SetFieldValueAsString('Destination_ID', mMailBO.OID);
        mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
        mUserXLink.SetFieldValueAsString('Description',ASubject);
        mUserXLink.Save;
      finally
        mUserXLink.Free;
      end;
     end;
     mMailBO.free;

  end;
end;


Function ImportImage(var AOS:TNxCustomObjectSpace; var aID:String):string;
var
 mBO:TNxCustomBusinessObject;
 mJSON:TJSONSuperObject;
 mURL:string;
 mPictureBytes: TBytes;
begin
  mJSON:=TJSONSuperObject.Create;
  mJSON:=API_GET_Picture(cURL+'script/webapi/lib/picture/'+aID);
  //NxShowSimpleMessage(mJSON.AsString,nil);
  try
    Result:= '';
    mPictureBytes:= nil;
    mBO:=aos.CreateObject(Class_PLMPicture);
    mBO.New;
    mbo.Prefill;
    mbo.SetFieldValueAsString('Name',mJSON.S['name']);
    mPictureBytes:= savePictureData(encodePictureToFile(mJSON.S['base64Data'], mJSON.S['type']));
    if mPictureBytes <> nil then begin
      mbo.SetFieldValueAsBytes('Picture_ID.BlobData', mPictureBytes);
      mbo.save;
      Result:=mbo.OID;
    end;
    mbo.free;
  except
    NxShowSimpleMessage(ExceptionMessage,nil);
  end;
end;



function encodePictureToFile(aData: String; aType: String): String;
var
  mStream: TMemoryStream;
begin
  mStream := TMemoryStream.Create;
  try
    mStream.SetBytes(DecodeBase64(aData));
    NxCreateTempFile(Result);
    DeleteFile(Result);
    Result := Result + '.' + aType;
    OutputDebugString(Result);
    mStream.SaveToFile(Result);
  finally
    mStream.Free;
  end;
end;

function savePictureData(aFileName: String): TBytes;
var
  mPicture: TPicture;
  mStream: TMemoryStream;
begin
  mStream := TMemoryStream.Create;
  mPicture := TPicture.Create;
  try
    mPicture.LoadFromFile(aFileName);
    mPicture.SaveMultiFormatToStream(mStream);
    Result := mStream.GetBytes;
    DeleteFile(aFileName);
  finally
    mPicture.Free;
    mStream.Free;
  end;
end;

function POST_ChangePMState(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
  mOS: TNxCustomObjectSpace;
  mBO: TNxCustomBusinessObject;
  mDocumentId, mPMStateId, mClassID, mDocumentDisplayName, mPMStateCode: string;
begin
  Result:= TJSONSuperObject.Create;
  Result.S['status']:= 'error';
  try
    mDocumentId:= Trim(AInput.S['documentId']);
    mPMStateId:= Trim(AInput.S['pmStateId']);
    if NxIsEmptyOID(mDocumentId) or NxIsEmptyOID(mPMStateId) then
      RaiseException('Zadejte ID dokladu (documentId) a ID procesního stavu (pmStateId).');

    mOS:= AContext.GetObjectSpace;
    mClassID:= mOS.SQLSelectFirstAsString('SELECT CLSID FROM PMStates WHERE ID = '+QuotedStr(mPMStateId), '');
    if NxIsBlank(mClassID) then
      RaiseException('Procesní stav s uvedeným ID neexistuje.');

    mBO:= mOS.CreateObject(mClassID);
    try
      mBO.Load(mDocumentId, nil);
      if mBO.GetFieldValueAsString('PMState_ID') <> mPMStateId then
        mBO.PMChangeState(mPMStateId);
        mDocumentDisplayName:= mBO.DisplayName;
        mPMStateCode:= mBO.GetFieldValueAsString('PMState_ID.Code');
    finally
      mBO.Free;
    end;

    Result.S['documentId']:= mDocumentId;
    Result.S['pmStateId']:= mPMStateId;
    Result.S['documentDisplayName']:= mDocumentDisplayName;
    Result.S['pmStateCode']:= mPMStateCode;
    Result.S['statusMessage']:= '';
    Result.S['status']:= 'ok';
  except
    Result.S['statusMessage']:= ExceptionMessage;
  end;
end;

function POST_PrintDocument(AContext: TNXContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
  mPrintList:TStringList;
  mDynSource: string;
begin
  Result:= TJSONSuperObject.create;
  mPrintList:=TStringList.Create;
  try
    try
      mPrintList.Add(AInput.S['documentId']);
      if Printer.Printers.IndexOf(AInput.S['printerName']) = -1 then begin
        Result.S['status']:='error';
        Result.S['errorMessage']:= 'Nenalezela tiskárna s názvem '+AInput.S['printerName'];
        exit;
      end;
      mDynSource:= GetDynSource(AContext.GetObjectSpace,AInput.S['reportId']);
      if NxIsBlank(mDynSource) then begin
        Result.S['status']:='error';
        Result.S['errorMessage']:= 'Nenalezela tisková sestava s ID '+AInput.S['reportId'];
        exit;
      end;
      CFxReportManager.PrintByIDs(NxCreateContext(AContext.GetObjectSpace),mPrintList, mDynSource,AInput.S['reportId'],rtoPrint,pekPDF,AInput.S['printerName'], '');
      Result.S['status']:='ok';
      Result.S['errorMessage']:= '';
    except
      Result.S['status']:='error';
      Result.S['errorMessage']:= ExceptionMessage;
    end;
  finally
    mPrintList.Free;
  end;
end;

function GetDynSource (AOS : TNxCustomObjectSpace; AValue : string) : String;
const
  cSQL = 'SELECT DataSource FROM Reports WHERE ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;


function RoundUpToBatchQuantity(AInput, ABatchSize: Extended): Extended;
begin
  if (AInput mod ABatchSize = 0) or (ABatchSize = 0) then
    Result := AInput
  else
    Result := ((AInput div ABatchSize) + 1) * ABatchSize;
end;


function GetOrCreateStoreContainerCard(AOS: TNxCustomObjectSpace; ACode, AName, AAssotmentGroupCode, AEAN, AMainUnitCode: string;
                                        AMainUnitRate: Extended; var ALog: string): String;
const
  cVATRATE_ID = '02000X0000';
  cSTORECARDCATEGORY_ID = '~S00000101';
var
  mBO, mUnitBO, mEANBO: TNxCustomBusinessObject;
  mUnits, mEANs: TNxCustomBusinessMonikerCollection;
  mAssortmentGroup_ID, mStoreCardCategory_ID: string;
  i: Integer;
begin
  Result:= AOS.SQLSelectFirstAsString(Format('SELECT ID FROM StoreCards WHERE Hidden = ''N'' AND X_Aktivni = ''A'' AND Category = 4 AND Code = ''%s''', [ACode]));
  if NxIsEmptyOID(Result) then
  begin

    mBO:= AOS.CreateObject(Class_StoreCard);
    try
      try
        mBO.New;
        mBO.Prefill;
        mBO.SetFieldValueAsInteger('Category', 4);
        mBO.SetFieldValueAsString('Code', ACode);
        mBO.SetFieldValueAsString('Name', AName);

        mAssortmentGroup_ID:= AOS.SQLSelectFirstAsString(Format('SELECT ID FROM StoreAssortmentGroups WHERE Hidden = ''N'' AND Code = ''%s''', [AAssotmentGroupCode]));
        //mStoreCardCategory_ID:= AOS.SQLSelectFirstAsString(Format('SELECT ID FROM StoreCardCategories WHERE Hidden = ''N'' AND Code = ''%s''', [AStoreCardCategoryCode]));

        mBO.SetFieldValueAsString('StoreCardCategory_ID', cSTORECARDCATEGORY_ID);
        mBO.SetFieldValueAsString('StoreAssortmentGroup_ID', mAssortmentGroup_ID);
        mBO.SetFieldValueAsString('VATRate_ID', cVATRATE_ID);

        mUnits:= mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('StoreUnits'));
        //for i:= 0 to mUnits.Count -1 do
        //  mUnits.BusinessObject[i].Delete;
        if AMainUnitCode <> 'ks' then
          mUnitBO:= mUnits.AddNewObject
        else begin
          for i:= 0 to mUnits.Count -1 do
          begin
            mUnitBO:= mUnits.BusinessObject[i];
            if mUnitBO.GetFieldValueAsString('Code') = AMainUnitCode then
            begin
              mUnitBO.SetFieldValueAsString('Code', AMainUnitCode);
              mUnitBO.SetFieldValueAsFloat('UnitRate', AMainUnitRate);
            end;
          end;
        end;

        mEANs:= mUnitBO.GetLoadedCollectionMonikerForFieldCode(mUnitBO.GetFieldCode('StoreEANs'));
        mEANBO:= mEANs.AddNewObject;
        mEANBO.SetFieldValueAsString('EAN', AEAN);

        mBO.Save;
        Result:= mBO.OID;
      except
        ALog:= ALog + Format('GetOrCreateStoreContainerCard - Error: %s' + nxCrLf, [ExceptionMessage]);
      end;
    finally
      mBO.Free;
    end;
  end;
end;


function CreateBillOfDelivery(AOS: TNxCustomObjectSpace; AReceiptCard_ID: string; AOrderIDs, ALog: TStringList): string;
const
  cDOCQUEUE_ID_SDPI = '4752000101';
  cSTORECARD_CATEGORY_WITH_LOT = 2;
var
  mRowBO, mDRBBO, mReceiptBO, mReceiptRow: TNxCustomBusinessObject;
  mRows, mDRBRows, mReceiptCardRows, mReceiptDRBRows: TNxCustomBusinessMonikerCollection;
  mImportManager: TNxDocumentImportManager;
  mParams: TNxParameters;
  mStoreBatch_ID, mOutDocQueue_ID, mInDocQueue_ID: string;
  i, j, k: integer;
begin
  Result:= '';

  mParams:= TNxParameters.Create;
  mReceiptBO:= AOS.CreateObject(Class_ReceiptCard);
  mImportManager:= NxCreateDocumentImportManager(AOS, Class_ReceivedOrder, Class_BillOfDelivery);
  try
    try
      mInDocQueue_ID:= AOS.SQLSelectFirstAsString(Format('SELECT DocQueue_ID FROM ReceivedOrders WHERE ID = ''%s''', [AOrderIDs[0]]));
      mOutDocQueue_ID:= GetDocQueueSettings(AOS, mInDocQueue_ID, 'X_Delivery_ID', cDOCQUEUE_ID_SDPI);

     // if AOrderIDs.Count>1 then
       mParams.GetOrCreateParam(dtString, 'SelectedHeader').AsString:= AOrderIDs[0];
      mParams.GetOrCreateParam(dtString, 'DocQueue_ID').AsString:= mOutDocQueue_ID;
      //if AOrderIDs.Count>1 then
       mImportManager.AddInputDocuments(AOrderIDs);
      //else
      //mImportManager.AddInputDocument(AOrderIDs[0]);
      mImportManager.LoadParams(mParams);
      mImportManager.Execute;

      mReceiptBO.Load(AReceiptCard_ID, nil);
      mReceiptCardRows:= mReceiptBO.GetLoadedCollectionMonikerForFieldCode(mReceiptBO.GetFieldCode('Rows'));

      mRows:= mImportManager.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportManager.OutputDocument.GetFieldCode('Rows'));
      for i:= 0 to mRows.Count - 1 do
      begin
        mRowBO:= mRows.BusinessObject[i];
        if mRowBO.GetFieldValueAsInteger('RowType') <> 3 then
          continue;

        for j:= 0 to mReceiptCardRows.Count -1 do
        begin
          mReceiptRow:= mReceiptCardRows.BusinessObject[j];
          if not (mRowBO.GetFieldValueAsString('StoreCard_ID') = mReceiptRow.GetFieldValueAsString('StoreCard_ID')) then
            continue;

          if mReceiptRow.GetFieldValueAsInteger('StoreCard_ID.Category') <> cSTORECARD_CATEGORY_WITH_LOT then
            continue;

          mDRBRows:= mRowBO.GetLoadedCollectionMonikerForFieldCode(mRowBO.GetFieldCode('DocRowBatches'));
          mReceiptDRBRows:= mReceiptRow.GetLoadedCollectionMonikerForFieldCode(mReceiptRow.GetFieldCode('DocRowBatches'));

          for k:= 0 to mReceiptDRBRows.Count -1 do
          begin
            if NxIsEmptyOID(mReceiptDRBRows.BusinessObject[k].GetFieldValueAsString('StoreBatch_ID')) then
            begin
              ALog.Add('[CreateBillOfDelivery] - '+mReceiptRow.GetFieldValueAsString('StoreCard_ID.Code') + ' - Karta je šaržová, ale nemá přiřazenou šarži');
              continue;
            end;

            mDRBBO:= mDRBRows.AddNewObject;
            mDRBBO.SetFieldValueAsBoolean('NewBatch', False);
            mDRBBO.SetFieldValueAsString('StoreBatch_ID', mReceiptDRBRows.BusinessObject[k].GetFieldValueAsString('StoreBatch_ID'));
            mDRBBO.SetFieldValueAsFloat('Quantity', mReceiptDRBRows.BusinessObject[k].GetFieldValueAsFloat('Quantity'));

          end;
        end;
      end;
      mImportManager.OutputDocument.Save;
      Result:= mImportManager.OutputDocument.OID;
    except
      Result:= '';
      ALog.Add('[CreateBillOfDelivery] - '+ExceptionMessage);
    end;
  finally
    mImportManager.Free;
    mParams.Free;
    mReceiptBO.Free;
  end;
end;


function CreateOutgoingTransfer(AOS: TNxCustomObjectSpace; AReceiptCard_ID: string; AOrderIDs, ALog: TStringList): string;
const
  cDOCQUEUE_ID_SXPT = '1010000101';
  cINCOMING_TRANSFER_STORE_ID = '';
  cSTORECARD_CATEGORY_WITH_LOT = 2;
var
  mRowBO, mDRBBO, mReceiptBO, mReceiptRow: TNxCustomBusinessObject;
  mRows, mDRBRows, mReceiptCardRows, mReceiptDRBRows: TNxCustomBusinessMonikerCollection;
  mImportManager, mIM_Transfers: TNxDocumentImportManager;
  mParams: TNxParameters;
  mStoreBatch_ID, mInDocQueue_ID, mOutDocQueue_ID, mStore_ID: string;
  i, j, k: integer;
begin
  Result:= '';

  mParams:= TNxParameters.Create;
  mReceiptBO:= AOS.CreateObject(Class_ReceiptCard);
  mImportManager:= NxCreateDocumentImportManager(AOS, Class_ReceivedOrder, Class_OutgoingTransfer);
  try
    try
      mStore_ID:= AOS.SQLSelectFirstAsString(Format('SELECT X_Cilovy_Sklad FROM ReceivedOrders WHERE ID = ''%s''', [AOrderIDs[0]]));

      mInDocQueue_ID:= AOS.SQLSelectFirstAsString(Format('SELECT DocQueue_ID FROM ReceivedOrders WHERE ID = ''%s''', [AOrderIDs[0]]));
      mOutDocQueue_ID:= GetDocQueueSettings(AOS, mInDocQueue_ID, 'X_Prevodka_ID', cDOCQUEUE_ID_SXPT);

      mParams.GetOrCreateParam(dtString, 'SelectedHeader').AsString:= AOrderIDs[0];
      mParams.GetOrCreateParam(dtString, 'DocQueue_ID').AsString:= mOutDocQueue_ID;
      mParams.GetOrCreateParam(dtString, 'Store_ID').AsString:= mStore_ID;
      mParams.GetOrCreateParam(dtInteger, 'StoreQuantityKind').AsInteger:= 1;

      mImportManager.AddInputDocuments(AOrderIDs);
      mImportManager.LoadParams(mParams);
      mImportManager.Execute;

      mReceiptBO.Load(AReceiptCard_ID, nil);
      mReceiptCardRows:= mReceiptBO.GetLoadedCollectionMonikerForFieldCode(mReceiptBO.GetFieldCode('Rows'));

      mRows:= mImportManager.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportManager.OutputDocument.GetFieldCode('Rows'));
      for i:= 0 to mRows.Count - 1 do
      begin
        mRowBO:= mRows.BusinessObject[i];
        if mRowBO.GetFieldValueAsInteger('RowType') <> 3 then
          continue;

        for j:= 0 to mReceiptCardRows.Count -1 do
        begin
          mReceiptRow:= mReceiptCardRows.BusinessObject[j];
          if not (mRowBO.GetFieldValueAsString('StoreCard_ID') = mReceiptRow.GetFieldValueAsString('StoreCard_ID')) then
            continue;

          if mReceiptRow.GetFieldValueAsInteger('StoreCard_ID.Category') <> cSTORECARD_CATEGORY_WITH_LOT then
            continue;

          mDRBRows:= mRowBO.GetLoadedCollectionMonikerForFieldCode(mRowBO.GetFieldCode('DocRowBatches'));
          mReceiptDRBRows:= mReceiptRow.GetLoadedCollectionMonikerForFieldCode(mReceiptRow.GetFieldCode('DocRowBatches'));

          for k:= 0 to mReceiptDRBRows.Count -1 do
          begin
            if NxIsEmptyOID(mReceiptDRBRows.BusinessObject[k].GetFieldValueAsString('StoreBatch_ID')) then
            begin
              ALog.Add('[CreateOutgoingTransfer] - '+mReceiptRow.GetFieldValueAsString('StoreCard_ID.Code') + ' - Karta je šaržová, ale nemá přiřazenou šarži');
              continue;
            end;

            mDRBBO:= mDRBRows.AddNewObject;
            mDRBBO.SetFieldValueAsBoolean('NewBatch', False);
            mDRBBO.SetFieldValueAsString('StoreBatch_ID', mReceiptDRBRows.BusinessObject[k].GetFieldValueAsString('StoreBatch_ID'));
            mDRBBO.SetFieldValueAsFloat('Quantity', mReceiptDRBRows.BusinessObject[k].GetFieldValueAsFloat('Quantity'));

          end;
        end;
      end;
      mImportManager.OutputDocument.Save;
      Result:= mImportManager.OutputDocument.OID;

    except
      ALog.Add('[CreateOutgoingTransfer] - '+ExceptionMessage);
    end;
  finally
    mImportManager.Free;
    mParams.Free;
    mReceiptBO.Free;
  end;
end;

function CreateIncomingTransfer(AOS: TNxCustomObjectSpace; AOutgoingTransfer_ID: string; AOrderIDs, ALog: TStringList): string;
const
  cDOCQUEUE_ID_INCOMING_TRANSFER = '2010000101';
  cINCOMING_TRANSFER_STORE_ID = '';
var
  mImportManager: TNxDocumentImportManager;
  mParams: TNxParameters;
  mStore_ID: string;
begin
  Result:= '';

  mParams:= TNxParameters.Create;
  mImportManager:= NxCreateDocumentImportManager(AOS, Class_OutgoingTransfer, Class_IncomingTransfer);
  try
    try
      mStore_ID:= AOS.SQLSelectFirstAsString(Format('SELECT X_Cilovy_Sklad FROM ReceivedOrders WHERE ID = ''%s''', [AOrderIDs[0]]));

      mParams.GetOrCreateParam(dtString, 'SelectedHeader').AsString:= AOutgoingTransfer_ID;
      mParams.GetOrCreateParam(dtString, 'DocQueue_ID').AsString:= cDOCQUEUE_ID_INCOMING_TRANSFER;
      mParams.GetOrCreateParam(dtString, 'Store_ID').AsString:= mStore_ID;

      mImportManager.AddInputDocument(AOutgoingTransfer_ID);
      mImportManager.LoadParams(mParams);
      mImportManager.Execute;

      mImportManager.OutputDocument.Save;
      Result:= mImportManager.OutputDocument.OID;

    except
      ALog.Add('[CreateIncomingTransfer] - '+ExceptionMessage);
    end;
  finally
    mImportManager.Free;
    mParams.Free;
  end;
end;

function GetDocQueueSettings(AOS: TNxCustomObjectSpace; ADocQueue_ID, AFieldName: string; ADefaultValue: string = ''): string;
var
  mDQBO: TNxCustomBusinessObject;
begin
  Result:= ADefaultValue;

  mDQBO:= AOS.CreateObject(Class_DocQueue);
  try
    mDQBO.Load(ADocQueue_ID, nil);
    if mDQBO.HasField(AFieldName) then
      Result:= mDQBO.GetFieldValueAsString(AFieldName);

  finally
    mDQBO.Free;
  end;
end;

function Process_API_IssuedOrder(var ABO: TNxCustomBusinessObject; ALogJSON: TJSONSuperObject; var AReceivedOrder_ID: string;): Boolean;
var
  mJSON, mResultJSON: TJSONSuperObject;
  mLog: TStringList;
  mMessage: string;
begin
  Result:= False;
  //kontrola nastavení a parametrů
  if  NxIsBlank(ABO.GetFieldValueAsString('DocQueue_ID.U_CZ_StoreCode')) or
      NxIsBlank(ABO.GetFieldValueAsString('DocQueue_ID.U_CZ_DivisionCode')) or
      NxIsBlank(ABO.GetFieldValueAsString('DocQueue_ID.U_CZ_ReceivedOrderCode')) then
  begin
    ALogJSON.S['error']:= 'Process_API_IssuedOrder - Řada dokladů '+#13#10+ ABO.GetFieldValueAsString('DocQueue_ID.Code')+' - '+
              ABO.GetFieldValueAsString('DocQueue_ID.Name')+#13#10+
              'nemá nastaveny parametry pro odeslání do ČR. Ukončuji.';
    Result:= False;
    exit;
  end;

  //kontrola jestli X_ExternalDocument obsahuje řetězec, který je dokladovým číslem
  if not (NxIsBlank(ABO.GetFieldValueAsString('X_ExternalDocument'))) then
  begin
    if  (NxSearch(ABO.GetFieldValueAsString('X_ExternalDocument'),'-',[srall],0)>0) and
        (NxSearch(ABO.GetFieldValueAsString('X_ExternalDocument'),'/',[srall],0)>0) then
    begin
      ALogJSON.S['error']:= 'Process_API_IssuedOrder - Odeslání '+ABO.DisplayName+' již bylo provedeno. Nelze odeslat znovu.';
      Result:= False;
      exit;
    end;
  end;

  //Vytvoříme JSON z objednávky
  mLog:= TStringList.Create;
  mJSON:= nil;
  try
    mJSON:= CreateJSON_IssuedOrder(ABO, mLog);
    if not Assigned(mJSON) then
    begin
      ALogJSON.S['error']:= mLog.Text;
      Result:= False;
      exit;
    end;

    //Odešleme JSON a zpracujeme odpověď
    mResultJSON:= nil;
    mResultJSON:= API_POST(mJSON, 'IssuedOrders');
    //if NxGetActualUserID_1(ABO)='~S00000102' then NxShowSimpleMessage('Result:'+nxcrlf+mResultJSON.AsString,nil);
    if not(NxIsEmptyOID(mResultJSON.S['ID'])) then begin
      AReceivedOrder_ID:= mResultJSON.S['ID'];
      ABO.SetFieldValueAsString('X_ExternalDocument', mResultJSON.S['Code']);
      ABO.SetFieldValueAsBoolean('Issued', true);
      ABO.SetFieldValueAsDateTime('X_SendDate$Date', Now);
    end else
    begin
      ALogJSON.S['error']:= mResultJSON.S['Code'] + ' - doklad se nepodařilo synchronizovat.';
      Result:= False;
      exit;
    end;

    if ABO.NeedSave then
    begin
      ABO.Save;

      mMessage:= Format('V ABRA CZ vznikla nová objednávka číslo %s ze slovenské objednávky %s. Dále vznikla objednávka vydaná pro výrobu s číslem %s',
                        [ABO.GetFieldValueAsString('X_ExternalDocument'), ABO.DisplayName, mResultJSON.S['IODisplayName']]);

      if NxIsValidEMail(ABO.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Email'), False) then
        SendInternalMail(ABO.ObjectSpace, ABO.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Email'),
                        'Nová objednávka '+ABO.GetFieldValueAsString('X_ExternalDocument'), mMessage, '~S00000001', ABO.OID, ABO.CLSID);
    end;

    if not(NxIsBlank(mResultJSON.S['IODisplayName'])) then
      ALogJSON.S['info']:= 'Vznikla objednávka vydaná pro výrobu s číslem ' + mResultJSON.S['IODisplayName'];

    Result:= True;

  finally
    mResultJSON.Free;
    mJSON.Free;
    mLog.Free;
  end;
end;

function CreateJSON_IssuedOrder(ABO: TNxCustomBusinessObject; ALog: TStringList;): TJSONSuperObject;
const
  cCOUNTRY_CODE = 'SK';
var
  mJSON, mRowJSON: TJSONSuperObject;
  mRows: TNxCustomBusinessMonikerCollection;
  mRowBO: TNxCustomBusinessObject;
  i: integer;
begin
  Result:= nil;
  mJSON:= nil;

  mJSON:= TJSONSuperObject.Create;
  try
    try
      mRows := ABO.GetLoadedCollectionMonikerForFieldCode(ABO.GetFieldCode('Rows'));

      mJSON.S['DocQueueCode'] := ABO.GetFieldValueAsString('DocQueue_ID.U_CZ_ReceivedOrderCode');
      mJSON.S['IODocQueueCode'] := ABO.GetFieldValueAsString('DocQueue_ID.U_CZ_IssuedOrderCode');
      mJSON.S['CountryCode'] := cCOUNTRY_CODE;
      mJSON.S['ExternalNumber'] := ABO.DisplayName;
      mJSON.S['Description'] := ABO.GetFieldValueAsString('Description');
      mJSON.S['Note']:=ABO.GetFieldValueAsString('X_Poznamka');
      mJSON.S['ExpeditionNote']:=ABO.GetFieldValueAsString('X_Poznam_exp');
      mJSON.S['SK_ReceivedOrder_DisplayName']:=ABO.GetFieldValueAsString('U_SK_ReceivedOrder_DisplayName');
      mJSON.S['IssuedOrder_ID'] := ABO.OID;
      mJSON.DT8601['DeliveryDate'] := ABO.GetFieldValueAsDateTime('X_Datum_Dodani');
      mJSON.O['Rows'] := mJSON.CreateJSONArray;

      for i:=0 to mRows.count-1 do begin
        mRowBO := mRows.BusinessObject[i];

        mRowJSON := TJSONSuperObject.Create;
        try
          mRowJSON.I['RowType'] := mRowBO.GetFieldValueAsInteger('RowType');
          mRowJSON.S['StoreCode'] := ABO.GetFieldValueAsString('DocQueue_ID.U_CZ_StoreCode');
          mRowJSON.S['StoreCardCode'] := '';
          if not(NxIsEmptyOID(mRowBO.GetFieldValueAsString('StoreCard_ID'))) then
            mRowJSON.S['StoreCardCode'] := mRowBO.GetFieldValueAsString('StoreCard_ID.Code');
          mRowJSON.D['Quantity'] := mRowBO.GetFieldValueAsFloat('Quantity');
          mRowJSON.S['DivisionCode'] := ABO.GetFieldValueAsString('DocQueue_ID.U_CZ_DivisionCode');
          mRowJSON.S['Text'] := mRowBO.GetFieldValueAsString('Text');
          mRowJSON.S['QUnit'] := mRowBO.GetFieldValueAsString('Qunit');
          mRowJSON.S['Row_ID'] := mRowBO.OID;

          mJSON.A['Rows'].Add(mRowJSON);
          mRowJSON:= nil;
        finally
          mRowJSON.Free;
        end;
      end;
      Result:= mJSON;
      mJSON:= nil;
    except
      ALog.Add('CreateJSON_IssuedOrder - '+ExceptionMessage);
    end;
  finally
    mJSON.Free;
  end;
end;


begin
end.