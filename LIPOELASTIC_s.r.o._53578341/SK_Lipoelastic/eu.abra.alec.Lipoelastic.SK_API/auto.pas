uses '.const', '.API';
{
  cStateToBeSynced = '~S00000101';
  cStateSyncOK = '~S00000102';
  cStateSyncError = '~S00000103';
}

procedure AutoSync_BillsOfDelivery (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mBO, mRowBO, mDocRowBatchBO: TNxCustomBusinessObject;
  mRows, mDRBRows: TNxCustomBusinessMonikerCollection;
  mHeaderJSON, mRowJSON, mStoreBatchJSON, mResultJSON: TJSONSuperObject;
  mBODList: TStringList;
  mProvideRow_ID: string;
  i, j, k: integer;
begin
  Success := True;
  LogInfoStr := '';

  mBODList:= TStringList.Create;
  try
    OS.SQLSelect('SELECT ID FROM StoreDocuments WHERE DocumentType = ''21'' AND PMState_ID = '+QuotedStr(cStateToBeSynced), mBODList);
    LogInfoStr:= LogInfoStr + 'Počet dodacích listů ke zpracování '+IntToStr(mBODList.Count)+nxCrLf;

    for k:= 0 to mBODList.Count -1 do begin
      mBO:= OS.CreateObject(Class_BillOfDelivery);
      try
        mBO.load(mBODList.strings[k],nil);
        //if Assigned(mBO) then begin

        //Kontrola jestli je provedeno nastavení k synchronizaci
        if NxIsBlank(mbo.GetFieldValueAsString('DocQueue_ID.'+cReceiptCardCodeFieldName)) then begin
          LogInfoStr:= LogInfoStr + nxCrLf+ 'Řada dokladů '+#13#10+ mBO.GetFieldValueAsString('DocQueue_ID.Code')+' - '+mBO.GetFieldValueAsString('DocQueue_ID.Name')+#13#10+
            'nemá nastaveny parametry pro odeslání do ČR. Doklad přeskočen.';
            Success:= false;
          continue;
        end;
        //if NxIsBlank(mBO.GetFieldValueAsString('X_ExternalDocument')) then begin
          mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
          mHeaderJSON:=TJSONSuperObject.Create;
          mHeaderJSON.S['ExternalNumber']:=mBO.DisplayName;
          mHeaderJSON.S['Description']:=mBO.GetFieldValueAsString('Description');
          mHeaderJSON.S['BillOfDelivery_ID']:=mBO.OID;
          mHeaderJSON.S['ReceiptCardCode']:=mbo.GetFieldValueAsString('DocQueue_ID.'+cReceiptCardCodeFieldName);
          mHeaderJSON.S['StoreCode']:= mBO.GetFieldValueAsString('DocQueue_ID.'+cStoreCodeFieldName);
          mHeaderJSON.O['Rows'] := mHeaderJSON.CreateJSONArray;
          for i:=0 to mRows.count-1 do begin
            mRowBO:=mRows.BusinessObject[i];
            mRowJSON:=TJSONSuperObject.Create;
            mrowJSON.I['RowType']:=mRowBO.GetFieldValueAsInteger('RowType');
            if not(NxIsEmptyOID(mRowBO.GetFieldValueAsString('StoreCard_ID'))) then
              mRowJSON.S['StoreCardCode']:=mRowBO.GetFieldValueAsString('StoreCard_ID.Code')
            else
              mRowJSON.S['StoreCardCode']:='';
            mRowJSON.D['Quantity']:=mRowBO.GetFieldValueAsFloat('Quantity');
            mRowJSON.S['Text']:=mRowBO.GetFieldValueAsString('Text');
            mRowJSON.S['QUnit']:=mRowBO.GetFieldValueAsString('Qunit');
            mProvideRow_ID:= OS.SQLSelectFirstAsString('Select X_ProvideRow_ID from receivedorders2 where id='+QuotedStr(mRowBO.GetFieldValueAsString('ProvideRow_ID')),'');
            mRowJSON.S['XProvideRowID']:=mProvideRow_ID;
            mRowJSON.S['BODRowID']:=mRowBO.OID;
            mRowJSON.O['DocRowBatches']:=mRowJSON.CreateJSONArray;
            mDRBRows:=mRowBO.GetLoadedCollectionMonikerForFieldCode(mRowBO.GetFieldCode('DocRowBatches'));
            if mDRBRows.count>0 then begin
              for j:=0 to mDRBRows.count-1 do begin
                mStoreBatchJSON:=TJSONSuperObject.Create;
                mDocRowBatchBO:=mDRBRows.BusinessObject[j];
                mStoreBatchJSON.S['StoreBatchName']:=mDocRowBatchBO.GetFieldValueAsString('StoreBatch_ID.Name');
                mStoreBatchJSON.D['Quantity']:=mDocRowBatchBO.GetFieldValueAsFloat('Quantity');
                mStoreBatchJSON.DT8601['Expiry']:=mDocRowBatchBO.GetFieldValueAsDateTime('StoreBatch_ID.ExpirationDate$DATE');
                mStoreBatchJSON.DT8601['Produce']:=mDocRowBatchBO.GetFieldValueAsDateTime('StoreBatch_ID.ProductionDate$DATE');
                mStoreBatchJSON.S['StoreBatchSpecification']:=mDocRowBatchBO.GetFieldValueAsString('StoreBatch_ID.Specification');
                mRowJSON.A['DocRowBatches'].Add(mStoreBatchJSON);
              end;
            end;
            mHeaderJSON.A['Rows'].Add(mRowJSON);
          end;
          mResultJSON:= TJSONSuperObject.Create;
          //CFxLog.SaveLog(NxCreateContext(OS),'LA','ObsahDL',mHeaderJSON.AsString,2,Now);
          mResultJSON:= API_POST(mHeaderJSON, 'BillsOfDelivery');
          NxSleep(30000);

          //Když zůstane ResultJSON prázdný
          if not(Length(mResultJSON.AsString) > 2) then begin
            LogInfoStr:= LogInfoStr + nxCrLf + mBO.DisplayName + ' ' + 'Timeout';
            Success:= false;
            continue;
          end;

          if not(NxIsBlank(mResultJSON.S['DisplayName'])) then begin
            if (NxIsBlank(mBO.GetFieldValueAsString('X_ExternalDocument'))) or (mBO.GetFieldValueAsString('X_ExternalDocument') = mResultJSON.S['DisplayName']) then begin
              mBO.SetFieldValueAsString('X_ExternalDocument',mResultJSON.S['DisplayName']);
              mBO.SetFieldValueAsString('PMState_ID', cStateSyncOK);
              mBO.Save;

              //mBO.PMChangeState(cStateSyncOK);
              LogInfoStr:= LogInfoStr + nxCrLf + mBO.DisplayName + ' ' + 'OK'+' CZ doklad: '+mResultJSON.S['DisplayName'];

            end else begin
              mBO.PMChangeState(cStateSyncError);
              LogInfoStr:= LogInfoStr + nxCrLf + mBO.DisplayName + ' ' + 'Již má vyplněno pole s externím dokumentem: '+mBO.GetFieldValueAsString('X_ExternalDocument')+' API vrátilo: '+mResultJSON.S['DisplayName'];
              Success:= false;
              continue;
            end;
          end;

          {
          if not(NxIsBlank(mBO.GetFieldValueAsString('X_ExternalDocument'))) then begin
            mBO.PMChangeState(cStateSyncOK);
            LogInfoStr:= LogInfoStr + nxCrLf + mBO.DisplayName + ' ' + 'OK';
          end;
          }

          if mResultJSON.S['status']='error' then begin
            LogInfoStr:= LogInfoStr + nxCrLf + mBO.DisplayName + ' ' + mResultJSON.S['statusMessage'];
            mBO.PMChangeState(cStateSyncError);
            Success:= false;
            continue;
          end;
        //end else begin
          //LogInfoStr:= LogInfoStr + nxCrLf + mBO.DisplayName + ' ' + 'Již má vyplněno pole s externím dokumentem: '+mBO.GetFieldValueAsString('X_ExternalDocument')+'. Doklad přeskočen.';
          //Success:= false;
          //continue;
        //end;
      except
        LogInfoStr:= LogInfoStr + nxCrLf + mBO.DisplayName + ' ' + 'Vyskytla se chyba: '+ExceptionMessage;
        if Assigned(mBO) then begin
          if NxIsBlank(mBO.GetFieldValueAsString('X_ExternalDocument')) and (not(NxIsBlank(mResultJSON.S['DisplayName']))) then begin
            OS.SQLExecute('UPDATE StoreDocuments SET X_ExternalDocument = '+mResultJSON.S['DisplayName']+' WHERE ID ='+QuotedStr(mBO.OID));
          end;
        end;
        Success:= false;
      end;
    end;
  finally
    mBODList.Free;
  end;
end;

procedure GetQ(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mFirmList, mStoreCardList, mLogs:TStringList;
 i,j,k:integer;
 mStoreCardCode, mStoreSubCard_ID:String;
 mJSON, mResultJSON:TJSONSuperObject;
 mSSCBO:TNxCustomBusinessObject;
begin
  mLogs:=TStringList.Create;
  mFirmList:=TStringList.Create;
  mLogs.Add(FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz',Now)+' - Začátek úlohy.');
  mLogs.Add(FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz',Now)+' - Vynulování X_ hodnot.');
  OS.SQLExecute('Update StoreSubCards set LowLimitQuantity=0, HighLimitQuantity=0, X_Quantity=0, X_StoreQty_A=0, X_StoreQty_B=0, X_StoreQty_C=0, X_StoreQty_D=0 where Store_ID=''~S00000102'' ');
  mLogs.Add(FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz',Now)+' - Konec nulováno X_ hodnot.');
  OS.SQLSelect('Select id from firms where firm_id is null and hidden=''N'' and X_MainSupplier=''A'' ', mFirmList);
  if mFirmList.count>0 then begin
   mLogs.Add(FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz',Now)+' - Počet firem: '+IntToStr(mFirmList.count));
   for i:=0 to mFirmList.count-1 do begin
    mLogs.Add(FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz',Now)+' - Zpracovávám firmu: '+mFirmList.strings[i]);
    mStoreCardList:=TStringList.Create;
    OS.SQLSelect('Select sc.id from storecards sc left join suppliers sp on sp.storecard_id=sc.id where sc.hidden=''N'' ' + cSQL_X_AKTIVNI + ' and sp.firm_id='+QuotedStr(mFirmList.strings[i]),mStoreCardList);
    if mStoreCardList.count>0 then begin
      mLogs.Add(FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz',Now)+' - Počet karet: '+IntToStr(mStoreCardList.count));
      //for j:=0 to 10 do begin
      for j:=0 to mStoreCardList.count-1 do begin
        mStoreCardCode:=OS.SQLSelectFirstAsString('Select code from storecards where id='+QuotedStr(mStoreCardList.Strings[j]),'');
        mLogs.Add(FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz',Now)+' - Zpracovávám kartu: '+mStoreCardList.strings[j]+' s kódem '+mStoreCardCode);
        mJSON:=TJSONSuperObject.Create;
        mJSON.S['storeCardCode']:=mStoreCardCode;
        mResultJSON:= TJSONSuperObject.Create;
        mResultJSON:= API_POST(mJSON, 'GetQuantity');
        //if j=1 then NxSleep(2000) else nxsleep(150);
        mLogs.Add(FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz',Now)+' karta: '+mResultJSON.S['storeCardCode']);
        mLogs.Add(FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz',Now)+' Množství: '+FloatToStr(mResultJSON.D['quantity'])+' spodní limit '+FloatToStr(mResultJSON.D['lowLimit'])+' horní limit '+FloatToStr(mResultJSON.D['highLimit']));
        mLogs.Add(FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz',Now)+' Množství A: '+FloatToStr(mResultJSON.D['quantityA'])+' Množství B: '+FloatToStr(mResultJSON.D['quantityB'])+' Množství C: '+FloatToStr(mResultJSON.D['quantityC'])+' Množství D: '+FloatToStr(mResultJSON.D['quantityD']));
        mStoreSubCard_ID:=OS.SQLSelectFirstAsString('Select id from storesubcards where storecard_id='+QuotedStr(mStoreCardList.Strings[j])+' and store_id=''~S00000102'' ','');
        mSSCBO:=OS.CreateObject(Class_StoreSubCard);
        if NxIsEmptyOID(mStoreSubCard_ID) then begin
         mSSCBO.new;
         msscbo.prefill;
         msscbo.SetFieldValueAsString('StoreCard_ID', mStoreCardList.Strings[j]);
         msscbo.SetFieldValueAsString('Store_ID','~S00000102');
        end else begin
         mSSCBO.load(mStoreSubCard_ID,nil);
        end;
        mSSCBO.SetFieldValueAsFloat('X_Quantity',mResultJSON.D['quantity']);
        mSSCBO.SetFieldValueAsFloat('X_StoreQty_A',mResultJSON.D['quantityA']);
        mSSCBO.SetFieldValueAsFloat('X_StoreQty_B',mResultJSON.D['quantityB']);
        mSSCBO.SetFieldValueAsFloat('X_StoreQty_C',mResultJSON.D['quantityC']);
        mSSCBO.SetFieldValueAsFloat('X_StoreQty_D',mResultJSON.D['quantityD']);
        msscbo.SetFieldValueAsFloat('LowLimitQuantity',mResultJSON.D['lowLimit']);
        msscbo.SetFieldValueAsFloat('HighLimitQuantity',mResultJSON.D['highLimit']);
        mSSCBO.save;
        mLogs.Add(FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz',Now)+' Dílčí karta uložena '+mSSCBO.GetFieldValueAsString('StoreCard_ID.Code')+' '+mSSCBO.GetFieldValueAsString('StoreCard_ID.Name'));
        mJSON.free;
      end;
    end;
   end;
  end;
  Success := True;
  LogInfoStr := ''+mLogs.Text;
end;


begin
end.