uses 'eu.schafferova.Signys.fce';



procedure SetZeroQuantity(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);

begin
  os.SQLExecute('Update storesubcards set quantity=0 where store_id='+Quotedstr('6520000101'));
  Success := True;
  LogInfoStr := '';
end;

procedure  DeleteFromDCL (OS: TNxCustomObjectSpace;
  var Success: Boolean; var LogInfoStr: String);
var
 mCount, mCount2, mCount3, mCount4:integer;
 mMessage:string;
begin
   mMessage:='';
   try
     mCount:=os.SQLSelectFirstAsInteger(format('Select count(id) from datachangeslogs where createdby_id=''SUPER00000'' and clsid=''GDYLVQXQ3FE13DQC01C0CX3F40'' and servercreatedat$date<%s ',[IntToStr(Trunc(Date-7))]),0);
     mCount2:=os.SQLSelectFirstAsInteger(format('Select count(id) from datachangeslogs where createdby_id=''SUPER00000'' and clsid=''4K3EXM5PQBCL35CH000ILPWJF4'' and servercreatedat$date<%s ',[IntToStr(Trunc(Date-7))]),0);
     mCount3:=os.SQLSelectFirstAsInteger(format('Select count(id) from datachangeslogs where createdby_id=''SUPER00000'' and clsid=''C3V5QDVZ5BDL342M01C0CX3FCC'' and servercreatedat$date<%s ',[IntToStr(Trunc(Date-7))]),0);
     mCount4:=os.SQLSelectFirstAsInteger(format('Select count(id) from datachangeslogs where createdby_id=''SUPER00000'' and clsid=''01CPMINJW3DL342X01C0CX3FCC'' and servercreatedat$date<%s ',[IntToStr(Trunc(Date-7))]),0);
     os.SQLExecute(format('delete from datachangeslogs where createdby_id=''SUPER00000'' and clsid=''GDYLVQXQ3FE13DQC01C0CX3F40'' and servercreatedat$date<%s ',[IntToStr(Trunc(Date-7))]));
     os.SQLExecute(format('delete from datachangeslogs where createdby_id=''SUPER00000'' and clsid=''4K3EXM5PQBCL35CH000ILPWJF4'' and servercreatedat$date<%s ',[IntToStr(Trunc(Date-7))]));
     os.SQLExecute(format('delete from datachangeslogs where createdby_id=''SUPER00000'' and clsid=''C3V5QDVZ5BDL342M01C0CX3FCC'' and servercreatedat$date<%s ',[IntToStr(Trunc(Date-7))]));
     os.SQLExecute(format('delete from datachangeslogs where createdby_id=''SUPER00000'' and clsid=''01CPMINJW3DL342X01C0CX3FCC'' and servercreatedat$date<%s ',[IntToStr(Trunc(Date-7))]));
   except
    mMessage:=ExceptionMessage;
   end;
  Success := True;
  LogInfoStr := 'Smazáno StorePrice '+IntToStr(mcount)+' záznamů. '+#13#10+
                'Smazáno Firms '+IntToStr(mcount2)+' záznamů. '+#13#10+
                'Smazáno StoreCards '+IntToStr(mcount3)+' záznamů. '+#13#10+
                'Smazáno ReceivedOrders '+IntToStr(mcount4)+' záznamů. ';
end;

procedure ExportInterdent (OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
var
 mIDsList:TStringList;
 mContext:TNxContext;
 mZIP:TZipFile;
 mFileName1, mFileName4, mInfo:string;
 mFTP:TFTP;
begin
   mInfo:='';
   mIDsList:=TStringList.Create;
   mContext:=NxCreateContext(OS);
   OS.SQLSelect('Select ssc.id from StoreSubCards ssc left join storecards sc on sc.id=ssc.storecard_id where sc.X_Sync=''A'' and ssc.store_ID=''6510000101'' ', mIDsList);
   mFileName4:='C:\abra_export\karty_mnozstvi.xml';
   CFxReportManager.ExportByIDs(NxCreateContext(OS),mIDsList,'G0XYJHQFQVDL342W01C0CX3FCC','6740000101',0,'',mFileName4);
   //NxCopyFile(NxGetTempDir+mFileName1,'c:\abra_export\karty_mnozstvi.xml');
   mIDsList.Clear;
   if FileExists('c:\abra_export\karty_mnozstvi.xml') then begin
      mInfo:='soubor se povedlo  vytvořit.';
      mFTP:= TFTP.Create;
      mFTP.Host:='mail.interdent.cz';
      mFTP.Port:=21;
      mftp.UserName:='abra';
      mFTP.Password:='Abra2022Data';
      mftp.Connect;
      mFTP.Passive:=true;
      //mftp.ChangeDir('sc_out');
      mftp.Put('c:\abra_export\karty_mnozstvi.xml', 'karty_mnozstvi.xml');
      mInfo:=mInfo+#13#10+'soubor se povedlo  odeslat na ftp.';
      //DeleteFile(mFileName4);
    end;
  Success := True;
  LogInfoStr := NxGetTempDir;
end;

procedure ExportInterdentSC (OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
var
 mIDsList:TStringList;
 mContext:TNxContext;
 mZIP:TZipFile;
 mFileName1, mFileName4, mInfo:string;
 mFTP:TFTP;
begin
   mInfo:='';
   mIDsList:=TStringList.Create;
   mContext:=NxCreateContext(OS);
   OS.SQLSelect(format('Select sc.id from storecards sc where X_Sync=''A'' and X_owner=1 and (createdat$date>%s or correctedat$date>%s)',[inttostr(trunc(date-3)),inttostr(trunc(date-3))] ), mIDsList);
   mFileName4:='C:\abra_export\cenik_sch.xml';
   CFxReportManager.ExportByIDs(NxCreateContext(OS),mIDsList,'OGQQA2C25JDL342N01C0CX3FCC','6730000101',0,'',mFileName4);
   //NxCopyFile(NxGetTempDir+mFileName1,'c:\abra_export\karty_mnozstvi.xml');
   mIDsList.Clear;
   if FileExists('c:\abra_export\cenik_sch.xml') then begin
      mInfo:='soubor se povedlo  vytvořit.';
      mFTP:= TFTP.Create;
      mFTP.Host:='mail.interdent.cz';
      mFTP.Port:=21;
      mftp.UserName:='abra';
      mFTP.Password:='Abra2022Data';
      mftp.Connect;
      mFTP.Passive:=true;
      //mftp.ChangeDir('sc_out');
      mftp.Put('c:\abra_export\cenik_sch.xml', 'cenik_sch.xml');
      mInfo:=mInfo+#13#10+'soubor se povedlo  odeslat na ftp.';
      //DeleteFile(mFileName4);
    end;
  Success := True;
  LogInfoStr := NxGetTempDir;
end;

procedure ImportInterdentSC (OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
Var
 mFTP:TFTP;
 mXMLHead:TNxScriptingXMLWrapper;
 i,j,k,l,m:integer;
 mStoreCard_ID, mCountry_ID, mPrice_ID:string;
 mBO, mSMBO, mStorePrice:TNxCustomBusinessObject;
 mCena:Extended;
 mUnits, mEANs, mStorePrices:TNxCustomBusinessMonikerCollection;
begin
      if FileExists('c:\abra_export\cenik_inter.xml') then DeleteFile('c:\abra_export\cenik_inter.xml');
      mFTP:= TFTP.Create;
      mFTP.Host:='mail.interdent.cz';
      mFTP.Port:=21;
      mftp.UserName:='abra';
      mFTP.Password:='Abra2022Data';
      mftp.Connect;
      mFTP.Passive:=true;
      //mftp.ChangeDir('sc_out');
      mftp.Get('cenik_inter.xml', 'c:\abra_export\cenik_inter.xml');
      mXMLHead:=TNxScriptingXMLWrapper.create;
      mXMLHead.loadFromFile('c:\abra_export\cenik_inter.xml');
      k:=0;
      l:=0;
      if mXMLHead.getElementsCountInArray('cenik_inter')>0 then begin
         j:=mXMLHead.getElementsCountInArray('cenik_inter');
          for i:=0 to mXMLHead.getElementsCountInArray('cenik_inter')-1 do begin
            mStoreCard_Id:='';
            if not(NxIsBlank(mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].OID_ABRA'))) then mStoreCard_ID:=GetStoreCardIDforID(OS,mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].OID_ABRA'));
            if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetStoreCardIDForIDS(OS,mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].OID_SIGNYS'));
            if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetStoreCard_ID(OS,mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].KTGREF'));
            if not(NxIsEmptyOID(mStoreCard_ID)) then begin
              mBO:=OS.CreateObject(Class_StoreCard);
              mBO.Load(mStoreCard_ID,nil);
              if NxIsBlank(mBO.GetFieldValueAsString('X_OID_SIGNYS')) then mBO.SetFieldValueAsString('X_OID_SIGNYS',mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].OID_SIGNYS'));
              if mBO.NeedSave then begin
               mBo.Save;
               k:=k+1;
              end;
              mbo.free;
            end;
            if NxIsEmptyOID(mStoreCard_ID) then begin
              mBO:=OS.CreateObject(Class_StoreCard);
              mBO.New;
              mBO.Prefill;
              mBO.SetFieldValueAsString('Code',mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].KTGREF'));
              mBO.SetFieldValueAsString('X_OID_SIGNYS',mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].OID_SIGNYS'));
              mBO.SetFieldValueAsString('Name',mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].NAZEV'));
              mBO.SetFieldValueAsString('Note',mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].POZNAMKA'));
              if NxIBStrToFloat(mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].VYRCISLA'))>0 then mbo.SetFieldValueAsInteger('Category',1);
              if NxIBStrToFloat(mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].SARZE'))>0 then mbo.SetFieldValueAsInteger('Category',2);
              mBO.SetFieldValueAsBoolean('X_Active',false);
              mBO.SetFieldValueAsBoolean('X_Sync',True);
              mBO.SetFieldValueAsString('StoreCardCategory_ID','1000000102');
              mBO.SetFieldValueAsString('VatRate_ID',GetVatRate_ID(OS,IntToStr(trunc(NxIBStrToFloat((mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].SAZBADPH')))))));
              if not(NxIsBlank(mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].CAROVYKOD'))) and (Length(mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].CAROVYKOD'))<15) then begin
                mUnits:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('StoreUnits'));
                mUnits.BusinessObject[0].SetFieldValueAsString('EAN',mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].CAROVYKOD'));
                mEans:=mUnits.BusinessObject[0].GetLoadedCollectionMonikerForFieldCode(mUnits.BusinessObject[0].GetFieldCode('StoreEans'));
                mEans.BusinessObject[0].SetFieldValueAsString('X_HIBC_FirmPrefix',mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].KODVYR'));
              end;
              if (NxIsBlank(mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].CAROVYKOD'))) and  not(NxIsBlank(mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].GTIN'))) and (Length(mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].GTIN'))<15) then begin
                mUnits:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('StoreUnits'));
                mUnits.BusinessObject[0].SetFieldValueAsString('EAN',mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].GTIN'));
              end;
              mBO.SetFieldValueAsString('X_SCState_ID','43C1000101');
              {mCountry_ID:=GetCountry_ID(OS,mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].KODZEMEPUVODU'));
              if not(NxIsEmptyOID(mCountry_ID)) then mBO.SetFieldValueAsString('Country_ID',mCountry_ID);}
              mBO.SetFieldValueAsInteger('X_Owner',2);
              mBO.Save;
              l:=l+1;
              mStoreCard_ID:=mBO.OID;
              mbo.free;
              mCena:=0;
              mCena:=NxIBStrToFloat(mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].PRODEJ'));
             if mcena>0 then begin
              mSMBO:=OS.CreateObject(Class_StorePrice);
              mSMBO.New;
              mSMBO.SetFieldValueAsString('StoreCard_id',mStoreCard_ID);
              msmbo.SetFieldValueAsString('PriceList_ID','2100000101');
              mStorePrices:=mSMBO.GetCollectionMonikerForFieldCode(mSMBO.GetFieldCode('PriceRows'));
               mStorePrice:=mStorePrices.AddNewObject;
               mStorePrice.SetFieldValueAsString('Price_ID','1000000102');
               mStorePrice.SetFieldValueAsString('Qunit', mSMBO.GetFieldValueAsString('StoreCard_id.MainUnitCode'));
               mStorePrice.SetFieldValueAsFloat('UnitRate',1);
               mStorePrice.SetFieldValueAsFloat('Amount',(mCena));
              mSMBO.Save;
              mSMBO.Free;
              end;
            end;

          end;
      end;
  Success := True;
  LogInfoStr := 'Aktualizováno '+IntToStr(k)+' karet, založeno '+IntToStr(l)+' karet';
end;

procedure ImportInterdentSCPrice (OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
Var
 mFTP:TFTP;
 mXMLHead:TNxScriptingXMLWrapper;
 i,j,k,l,m:integer;
 mStoreCard_ID, mCountry_ID, mPrice_ID, mMessage:string;
 mBO, mSMBO, mStorePrice:TNxCustomBusinessObject;
 mCena:Extended;
 mUnits, mEANs, mStorePrices:TNxCustomBusinessMonikerCollection;
begin
      if FileExists('c:\abra_export\cenik_inter.xml') then DeleteFile('c:\abra_export\cenik_inter.xml');
      mFTP:= TFTP.Create;
      mFTP.Host:='mail.interdent.cz';
      mFTP.Port:=21;
      mftp.UserName:='abra';
      mFTP.Password:='Abra2022Data';
      mftp.Connect;
      mFTP.Passive:=true;
      //mftp.ChangeDir('sc_out');
      mftp.Get('cenik_inter.xml', 'c:\abra_export\cenik_inter.xml');
      mXMLHead:=TNxScriptingXMLWrapper.create;
      mXMLHead.loadFromFile('c:\abra_export\cenik_inter.xml');
      k:=0;
      l:=0;
      if mXMLHead.getElementsCountInArray('cenik_inter')>0 then begin
         j:=mXMLHead.getElementsCountInArray('cenik_inter');
          for i:=0 to mXMLHead.getElementsCountInArray('cenik_inter')-1 do begin
            mStoreCard_Id:='';
            if not(NxIsBlank(mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].OID_ABRA'))) then mStoreCard_ID:=GetStoreCardIDforID(OS,mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].OID_ABRA'));
            if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetStoreCardIDForIDS(OS,mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].OID_SIGNYS'));
            if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetStoreCard_ID(OS,mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].KTGREF'));
            if not(NxIsEmptyOID(mStoreCard_ID)) then begin
              mBO:=OS.CreateObject(Class_StoreCard);
              mBO.Load(mStoreCard_ID,nil);
              if NxIsBlank(mBO.GetFieldValueAsString('X_OID_SIGNYS')) then mBO.SetFieldValueAsString('X_OID_SIGNYS',mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].OID_SIGNYS'));
              if mBO.NeedSave then begin
               mBo.Save;
               k:=k+1;
              end;
              if mbo.GetFieldValueAsBoolean('X_Sync') and (mbo.GetFieldValueAsInteger('X_Owner')=2) then begin
              mCena:=0;
               mCena:=NxIBStrToFloat(mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].PRODEJ'));
               if mcena>0 then begin
                mPrice_ID:=GetSP_ID(OS, mStoreCard_ID,'2100000101');
                  if not(NxIsEmptyOID(mPrice_ID)) then begin
                  mSMBO:=OS.CreateObject(Class_StorePrice);
                  msmbo.load(mPrice_ID,nil);
                  mStorePrices:=mSMBO.GetLoadedCollectionMonikerForFieldCode(mSMBO.GetFieldCode('PriceRows'));
                  for m:=0 to mStorePrices.count-1 do begin
                   mStorePrice:=mStorePrices.BusinessObject[m];
                   if (mStorePrice.GetFieldValueAsString('Price_ID')='1000000102') and (mStorePrice.GetFieldValueAsString('Qunit')=mSMBO.GetFieldValueAsString('StoreCard_id.MainUnitCode')) then begin
                     //mStorePrice.SetFieldValueAsString('Qunit', mSMBO.GetFieldValueAsString('StoreCard_id.MainUnitCode'));
                     //mStorePrice.SetFieldValueAsFloat('UnitRate',mSMBO.GetFieldValueAsFloat('StoreCard_ID.MainUnitRate'));
                     mStorePrice.SetFieldValueAsFloat('Amount',(mCena));
                   end;
                  end;
                  mSMBO.Save;
                  mSMBO.Free;
                  l:=l+1;
                  end;
                end;
              end;

              mbo.free;
            end;

          end;
      end;
  Success := True;
  LogInfoStr := mMessage+#13#10+'Aktualizováno cen na '+IntToStr(l)+' kartách';
end;

procedure ImportInterdentQuantity (OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
Var
 mFTP:TFTP;
 mXMLHead:TNxScriptingXMLWrapper;
 i,j,k,l:integer;
 mStoreCard_ID, mStoreSubCard_ID:string;
 mBO, mSMBO, mStorePrice:TNxCustomBusinessObject;
 mCena:Extended;
 mUnits, mEANs, mStorePrices:TNxCustomBusinessMonikerCollection;
begin
      if FileExists('c:\abra_export\sklad_inter.xml') then DeleteFile('c:\abra_export\sklad_inter.xml');
      mFTP:= TFTP.Create;
      mFTP.Host:='mail.interdent.cz';
      mFTP.Port:=21;
      mftp.UserName:='abra';
      mFTP.Password:='Abra2022Data';
      mftp.Connect;
      mFTP.Passive:=true;
      //mftp.ChangeDir('sc_out');
      mftp.Get('sklad_inter.xml', 'c:\abra_export\sklad_inter.xml');
      mXMLHead:=TNxScriptingXMLWrapper.create;
      mXMLHead.loadFromFile('c:\abra_export\sklad_inter.xml');
      k:=0;
      l:=0;
      if mXMLHead.getElementsCountInArray('sklad_inter')>0 then begin
       k:=mXMLHead.getElementsCountInArray('sklad_inter');
       for i:=0 to mXMLHead.getElementsCountInArray('sklad_inter')-1 do begin
         mStoreCard_Id:='';
         if not(NxIsBlank(mXMLHead.getElementAsString('sklad_inter['+IntToStr(i)+'].OID_ABRA'))) then mStoreCard_ID:=GetStoreCardIDforID(OS,mXMLHead.getElementAsString('sklad_inter['+IntToStr(i)+'].OID_ABRA'));
         if not(NxIsBlank(mXMLHead.getElementAsString('sklad_inter['+IntToStr(i)+'].OID_SIGNYS'))) and NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetStoreCardIDforIDS(OS,mXMLHead.getElementAsString('sklad_inter['+IntToStr(i)+'].OID_SIGNYS'));
         if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetStoreCard_ID(OS,mXMLHead.getElementAsString('sklad_inter['+IntToStr(i)+'].KTGREF'));
         if not(NxIsEmptyOID(mStoreCard_ID)) then begin
           l:=l+1;
           mStoreSubCard_ID:='';
           mStoreSubCard_ID:=GetSSC_ID(OS, mStoreCard_ID,'6520000101');
           if NxIsEmptyOID(mStoreSubCard_ID) then begin
             mSMBO:=OS.CreateObject(Class_StoreSubCard);
             msmbo.New;
             msmbo.prefill;
             msmbo.SetFieldValueAsString('Store_ID','6520000101');
             msmbo.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
             msmbo.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('sklad_inter['+IntToStr(i)+'].STAV')));
             mSMBO.save;
             msmbo.free;
           end;
           if not(NxIsEmptyOID(mStoreSubCard_ID)) then begin
             mSMBO:=OS.CreateObject(Class_StoreSubCard);
             msmbo.load(mStoreSubCard_ID,nil);
             msmbo.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('sklad_inter['+IntToStr(i)+'].STAV')));
             mSMBO.save;
             msmbo.free;
           end;
         end;
        end;
      end;
  Success := True;
  LogInfoStr := 'Aktualizováno '+IntToStr(l)+' karet, celkem '+IntToStr(k)+' karet';
end;


procedure ImportInterdentToPRLCT (OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
Var
 mFTP:TFTP;
 mXMLHead:TNxScriptingXMLWrapper;
 i,j,k,l:integer;
 mStoreCard_ID, mStoreSubCard_ID:string;
 mBO, mRowBO, mStorePrice,mIOBO:TNxCustomBusinessObject;
 mCena:Extended;
 mRows:TNxCustomBusinessMonikerCollection;
 mDQCode, mOrdNumber, mPeriodCode, mString:string;
 mListOV,mListRowOV, mNotFound,mIONotFound,mIOFound,mIORowsFound:TStringList;
 mReceiptCard_ID,mOrderRow_ID,mOrder_ID, mIO_ID,mIOProvideRow_ID:String;
 mImportManager: TNxDocumentImportManager;
 mInputParams: TNxParameters;
 mParam: TNxParameter;
 mDelete:boolean;
 mMessage,mPrice, mMessage2:string;
 mFS: TFileStream;
begin
      if FileExists('c:\abra_export\faktura_inter.xml') then DeleteFile('c:\abra_export\faktura_inter.xml');
      mFTP:= TFTP.Create;
      mFTP.Host:='mail.interdent.cz';
      mFTP.Port:=21;
      mftp.UserName:='abra';
      mFTP.Password:='Abra2022Data';
      mftp.Connect;
      mFTP.Passive:=true;
      //mftp.ChangeDir('sc_out');
      try
       mftp.Get('faktura_inter.xml', 'c:\abra_export\faktura_inter.xml');
       mftp.Delete('faktura_inter.xml');
      except
      mMessage2:='na ftp nebyl požadovaný soubor';
      end;
      if FileExists('c:\abra_export\faktura_inter.xml') then
        begin
       mFS := TFileStream.Create('c:\abra_export\faktura_inter.xml', fmOpenRead or fmShareDenyNone);
       if mFS.Size>0 then begin
       mXMLHead:=TNxScriptingXMLWrapper.create;
       mXMLHead.loadFromFile('c:\abra_export\faktura_inter.xml');
       mReceiptCard_ID:=GetPRLCT_ID(OS,mXMLHead.getElementAsString('faktura_inter['+IntToStr(0)+'].CISLO'));
          if not(NxIsEmptyOID(mReceiptCard_ID)) then begin
            SendInterlMail(OS, 'fakturaint@odonto.cz','',
                         'Pokus o opakované zpracování příjemky '+mXMLHead.getElementAsString('faktura_inter['+IntToStr(0)+'].CISLO'),'Nic se neimportovalo','','','1000000102','');
            exit;
          end;
       mIONotFound:=TStringList.Create;
       mIOFound:=TStringList.create;
       mIORowsFound:=TStringList.create;
       if mXMLHead.getElementsCountInArray('faktura_inter')>0 then begin
         for i:=0 to mXMLHead.getElementsCountInArray('faktura_inter')-1 do begin
          mOrderRow_ID:=GetOrderRow_ID(OS,mXMLHead.getElementAsString('faktura_inter['+IntToStr(i)+'].OID_OBJ'));
          if not(NxIsEmptyOID(mOrderRow_ID)) then mIORowsFound.Add(mOrderRow_ID);
          if NxIsEmptyOID(mOrderRow_ID) then begin
            mIONotFound.Add(mXMLHead.getElementAsString('faktura_inter['+IntToStr(i)+'].KTGREF')+'  Množství:'+
                            mXMLHead.getElementAsString('faktura_inter['+IntToStr(i)+'].POCET')+'  Cena:'+
                            mXMLHead.getElementAsString('faktura_inter['+IntToStr(i)+'].PRODEJ'));
          end;
          mOrder_ID:=GetOrder_ID(OS,mOrderRow_ID);
          if NxIsEmptyOID(mIO_ID) then mIO_ID:=GetOrder_ID(OS,mOrderRow_ID);
          if not(NxIsEmptyOID(mOrder_ID)) then begin
           if mIOFound.IndexOf(mOrder_ID)<0 then mIOFound.add(mOrder_ID);
          end;
          end;
         mIOBO:=os.CreateObject(Class_IssuedOrder);
         mIOBO.Load(mIO_ID,nil);
          mInputParams := TNxParameters.Create;
          mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
          mParam.AsString := 'BFE0000101';
          mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedRows'); // jen povolene radky
          mParam.AsString := mIORowsFound.Text;
          mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
          mParam.AsString := mIO_ID;
          mImportManager := NxCreateDocumentImportManager(OS, Class_IssuedOrder, Class_ReceiptCard);
            try
              mImportManager.AddInputDocuments(mIOFound);
              mImportManager.LoadParams(mInputParams);
              //mImportManager.ExecuteWizard(mSite);
              mImportManager.Execute;
              mImportManager.CheckOutputDocument;
              mImportManager.OutputDocument.SetFieldValueAsString('DocQueue_ID', 'BFE0000101');
              mImportManager.OutputDocument.SetFieldValueAsString('Firm_ID', mIOBO.GetFieldValueAsString('Firm_Id'));
              mImportManager.OutputDocument.SetFieldValueAsString('FirmOffice_ID', mIOBO.GetFieldValueAsString('FirmOffice_ID'));
              mImportManager.OutputDocument.SetFieldValueAsString('Description',mXMLHead.getElementAsString('faktura_inter['+IntToStr(0)+'].CISLO'));
              mImportManager.OutputDocument.Save;
              mRows:=mImportManager.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportManager.OutputDocument.GetFieldCode('Rows'));
              for i:=0 to mRows.count-1 do begin

                mDelete:=True;

                mRowBO := mrows.BusinessObject[i];
                for j:= 0 to mXMLHead.getElementsCountInArray('faktura_inter') -1 do begin
                mIOProvideRow_ID:=GetOrderRow_ID(OS,mXMLHead.getElementAsString('faktura_inter['+IntToStr(j)+'].OID_OBJ'));
                 //NxShowSimpleMessage(mRowBO.GetFieldValueAsString('ProvideRow_ID')+' ###'+mIOProvideRow_ID,mSite);
                  if mRowBO.GetFieldValueAsString('ProvideRow_ID')=mXMLHead.getElementAsString('faktura_inter['+IntToStr(j)+'].OID_OBJ') then begin
                   if mRowBO.GetFieldValueAsInteger('RowType')=3 then begin
                   mRowBO.SetFieldValueAsFloat('UnitPrice',0);
                   mRowBO.SetFieldValueAsFloat('TotalPrice',0);
                   mPrice:=NxSearchReplace(mXMLHead.getElementAsString('faktura_inter['+IntToStr(j)+'].PRODEJ'),Chr(192),'',[srall]);
                   mPrice:=NxSearchReplace(mprice,Chr(160),'',[srall]);
                   if not(NxIsEmptyOID(mRowBO.GetFieldValueAsString('ProvideRow_ID'))) then
                   mRowBO.SetFieldValueAsFloat('UnitPrice',NxIbStrToFloat(mprice));
                   mRowBO.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('faktura_inter['+IntToStr(j)+'].POCET')));

                   mDelete:=false;
                   end;
                  end;
              end;
              if mDelete then mRowBO.MarkForDelete;
            end;
            mImportManager.OutputDocument.save;
            if mIONotFound.count>0 then begin
              for i:=0 to mIONotFound.count-1 do begin
               mMessage:=mMessage+#13#10+mIONotFound.strings[i];
              end;
              SendInterlMail(OS, 'fakturaint@odonto.cz','',
                         'Nová příjemka z interdent '+mImportManager.OutputDocument.displayname,'Nenalezeno '+mMessage,'','','1000000102','');
            end else begin
              SendInterlMail(OS, 'fakturaint@odonto.cz','',
                         'Nová příjemka z interdent '+mImportManager.OutputDocument.displayname,'Všechno jsem našel','','','1000000102','');
            end;
            Except
              //NxShowSimpleMessage(ExceptionMessage,mSite);
            end;
       end;
      end;
     end;
  Success := True;
  LogInfoStr := mMessage2;
end;



procedure ImportInterdentToOPL (OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
Var
 mFTP:TFTP;
 mXMLHead:TNxScriptingXMLWrapper;
 i,j,k,l:integer;
 mStoreCard_ID, mStoreSubCard_ID:string;
 mBO, mRowBO, mStorePrice:TNxCustomBusinessObject;
 mCena:Extended;
 mRows:TNxCustomBusinessMonikerCollection;
 mNotFound:TStringList;
 mReceivedOrder_ID,mMessage2:String;
 mFS: TFileStream;
begin
      if FileExists('c:\abra_export\objednavka_inter.xml') then DeleteFile('c:\abra_export\objednavka_inter.xml');
      mFTP:= TFTP.Create;
      mFTP.Host:='mail.interdent.cz';
      mFTP.Port:=21;
      mftp.UserName:='abra';
      mFTP.Password:='Abra2022Data';
      mftp.Connect;
      mFTP.Passive:=true;
      //mftp.ChangeDir('sc_out');
      try
       mftp.Get('objednavka_inter.xml', 'c:\abra_export\objednavka_inter.xml');
       mftp.Delete('objednavka_inter.xml');
      except
       mMessage2:='na ftp nebyl požadovaný soubor';
      end;
      if FileExists('c:\abra_export\objednavka_inter.xml') then begin
       mFS := TFileStream.Create('c:\abra_export\objednavka_inter.xml', fmOpenRead or fmShareDenyNone);
       if mFS.Size>0 then begin
          mXMLHead:=TNxScriptingXMLWrapper.create;
          mXMLHead.loadFromFile('c:\abra_export\objednavka_inter.xml');
          mReceivedOrder_ID:=GetOPL_ID(OS,mXMLHead.getElementAsString('objednavka_inter['+IntToStr(0)+'].CISLO'));
          if not(NxIsEmptyOID(mReceivedOrder_ID)) then begin
            SendInterlMail(OS, 'objednavkaint@odonto.cz','',
                         'Pokus o opakované zpracování  '+mXMLHead.getElementAsString('objednavka_inter['+IntToStr(0)+'].CISLO'),'Nic se neimportovalo','','','1000000102','');
            exit;
          end;
          mNotFound:=TStringList.create;
           for i:=0 to mXMLHead.getElementsCountInArray('objednavka_inter')-1 do begin
            mStoreCard_Id:='';
            if not(NxIsBlank(mXMLHead.getElementAsString('objednavka_inter['+IntToStr(i)+'].OID_ABRA'))) then mStoreCard_ID:=GetStoreCardIDforID(OS,mXMLHead.getElementAsString('objednavka_inter['+IntToStr(i)+'].OID_ABRA'));
            if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetStoreCard_ID(OS,mXMLHead.getElementAsString('objednavka_inter['+IntToStr(i)+'].KTGREF'));
            if (NxIsEmptyOID(mStoreCard_ID)) then begin
             mNotFound.Add(mXMLHead.getElementAsString('objednavka_inter['+IntToStr(i)+'].KTGREF'));
            end;
          end;

          {if mNotFound.count>0 then begin

            //NxShowSimpleMessage('Nenalezeno '+IntToStr(mNotFound.Count)+' záznamů, tyto nebudou importovány.'+#13#10+mNotFound.DelimitedText,msite);

            //exit;
          end;}



          mBO:=OS.CreateObject(Class_ReceivedOrder);
          mBO.new;
          mbo.prefill;
          mbo.SetFieldValueAsString('DocQueue_ID','E600000102');
          mBO.SetFieldValueAsString('Firm_ID','OF10000101');
          mBO.SetFieldValueAsString('TransportationType_ID','3000000102');
          mBO.SetFieldValueAsString('PaymentType_ID','1000000102');
          mBO.SetFieldValueAsString('ConstSymbol_ID','0000008000');
          mRows:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
          k:=0;
          l:=0;
             for i:=0 to mXMLHead.getElementsCountInArray('objednavka_inter')-1 do begin
                if i=0 then mbo.SetFieldValueAsString('ExternalNumber',mXMLHead.getElementAsString('objednavka_inter['+IntToStr(i)+'].CISLO'));
                mStoreCard_Id:='';
                if not(NxIsBlank(mXMLHead.getElementAsString('objednavka_inter['+IntToStr(i)+'].OID_ABRA'))) then mStoreCard_ID:=GetStoreCardIDforID(OS,mXMLHead.getElementAsString('objednavka_inter['+IntToStr(i)+'].OID_ABRA'));
                if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetStoreCard_ID(OS,mXMLHead.getElementAsString('objednavka_inter['+IntToStr(i)+'].KTGREF'));
                if not(NxIsEmptyOID(mStoreCard_ID)) then begin
                  mRowBO:=mrows.AddNewObject;
                  mRowBo.Prefill;
                  mRowBo.SetFieldValueAsInteger('RowType',3);
                  mrowbo.SetFieldValueAsString('Store_ID','6510000101');
                  mRowBo.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
                  mRowBo.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('objednavka_inter['+IntToStr(i)+'].POCET')));
                  mRowBo.SetFieldValueAsString('Division_ID','1000000102');
                  mRowBO.SetFieldValueAsString('BusTransaction_ID','D000000102');
                end;
            end;
            mBO.save;
            if mNotFound.count=0 then
                SendInterlMail(OS, 'objednavkaint@odonto.cz','',
                         'Nová obj z interdent '+mbo.displayname,'Všechno jsem našel','','','1000000102','');
            if mNotFound.count>0 then
                 SendInterlMail(OS, 'objednavkaint@odonto.cz','',
                         'Nová obj z interdent '+mbo.displayname,'Nenalezeno '+IntToStr(mNotFound.Count)+' záznamů, tyto nebudou importovány.'+#13#10+mNotFound.DelimitedText,'','','1000000102','');
            mNotFound.free;
      end;
    end;
  Success := True;
  LogInfoStr := mMessage2;
end;


procedure ImportInterdentQuantityCSV (OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
Var
 mFTP:TFTP;
 mXMLHead:TNxScriptingXMLWrapper;
 i,j,k,l:integer;
 mStoreCard_ID, mStoreSubCard_ID:string;
 mBO, mSMBO, mStorePrice:TNxCustomBusinessObject;
 mCena:Extended;
 mUnits, mEANs, mStorePrices:TNxCustomBusinessMonikerCollection;
 mList:TStringList;
 mTempStr, mOID_SIGNYS, mOID_ABRA,mKTGREF,mSTAV, mSTAV_DOD:string;
begin
      //os.SQLExecute('Update storesubcards set quantity=0 where store_id=''6520000101'' ');
      if FileExists('c:\abra_export\sklad_inter.csv') then DeleteFile('c:\abra_export\sklad_inter.csv');
      mFTP:= TFTP.Create;
      mFTP.Host:='mail.interdent.cz';
      mFTP.Port:=21;
      mftp.UserName:='abra';
      mFTP.Password:='Abra2022Data';
      mftp.Connect;
      mFTP.Passive:=true;
      //mftp.ChangeDir('sc_out');
      mftp.Get('sklad_inter.csv', 'c:\abra_export\sklad_inter.csv');
      mList:=TStringList.create;
      mList.loadFromFile('c:\abra_export\sklad_inter.csv');
      k:=0;
      l:=0;
      if mlist.Count>1 then begin
       k:=mlist.count;
       for i:=0 to mlist.count-1 do begin
         mTempStr:=mlist.Strings[i];
         mOID_SIGNYS:=NxTrapStr(mTempStr,';');
         mOID_ABRA:=NxTrapStr(mTempStr,';');
         mKTGREF:=NxTrapStr(mTempStr,';');
         mSTAV:=NxTrapStr(mTempStr,';');
         mSTAV_DOD:=NxTrapStr(mTempStr,';');
         mStoreCard_Id:='';
         if true then begin
         //if not(NxIBStrToFloat(mSTAV)=0) then begin
         {if not(NxIsBlank(mOID_ABRA)) then
            mStoreCard_ID:=OS.SQLSelectFirstAsString('SELECT ID FROM storecards where ID='+QuotedStr(mOID_ABRA)+' and Hidden='+QuotedStr('N'),'');   //GetStoreCardIDforID(OS,mOID_ABRA);
         if not(NxIsBlank(mOID_SIGNYS)) and NxIsEmptyOID(mStoreCard_ID) then
            mStoreCard_ID:=OS.SQLSelectFirstAsString('SELECT ID FROM storecards where X_OID_SIGNYS='+QuotedStr(mOID_SIGNYS)+' and Hidden='+QuotedStr('N'),'');//   GetStoreCardIDforIDS(OS,mOID_SIGNYS);
         if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=OS.SQLSelectFirstAsString('SELECT ID FROM storecards where Code ='+QuotedStr(mKTGREF)+' and Hidden='+QuotedStr('N'),'');//GetStoreCard_ID(OS,mKTGREF);}
         mStoreCard_ID := OS.SQLSelectFirstAsString('SELECT FIRST 1 ID '+
                                                    'FROM storecards '+
                                                    'WHERE Hidden='+QuotedStr('N')+' AND ('+
                                                    ' ID='+QuotedStr(mOID_ABRA)+
                                                    ' OR X_OID_SIGNYS='+QuotedStr(mOID_SIGNYS)+
                                                    ' OR Code='+QuotedStr(mKTGREF)+
                                                    ') '+
                                                    'ORDER BY '+
                                                    'CASE '+
                                                    ' WHEN ID='+QuotedStr(mOID_ABRA)+' THEN 1 '+
                                                    ' WHEN X_OID_SIGNYS='+QuotedStr(mOID_SIGNYS)+' THEN 2 '+
                                                    ' WHEN Code='+QuotedStr(mKTGREF)+' THEN 3 '+
                                                    ' ELSE 4 END','');
         if not(NxIsEmptyOID(mStoreCard_ID)) then begin
           l:=l+1;
           mStoreSubCard_ID:=OS.SQLSelectFirstAsString('SELECT ID FROM StoreSubcards where StoreCard_ID='+QuotedStr(mStoreCard_ID)+' and Store_ID='+QuotedStr('6520000101'),'');
           //mStoreSubCard_ID:=GetSSC_ID(OS, ,'6520000101');
           if NxIsEmptyOID(mStoreSubCard_ID) then begin
             mSMBO:=OS.CreateObject(Class_StoreSubCard);
             msmbo.New;
             msmbo.prefill;
             msmbo.SetFieldValueAsString('Store_ID','6520000101');
             msmbo.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
             msmbo.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mSTAV));
             mSMBO.save;
             msmbo.free;
           end;
           if not(NxIsEmptyOID(mStoreSubCard_ID)) then begin
            try
             os.SQLExecute('update storesubcards set quantity='+NxFloatToIBStr(NxIBStrToFloat(mSTAV))+' where id='+QuotedStr(mStoreSubCard_ID));
            { mSMBO:=OS.CreateObject(Class_StoreSubCard);
             msmbo.load(mStoreSubCard_ID,nil);
             msmbo.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mSTAV));
             mSMBO.save;
             msmbo.free;  }
            except

            end;
           end;
         end;
         end;
        end;
      end;
  Success := True;
  LogInfoStr := 'Aktualizováno '+IntToStr(l)+' karet, celkem '+IntToStr(k)+' karet';
end;

procedure ImportInterdentFA (OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
Var
 mFTP:TFTP;
 mXMLHead:TNxScriptingXMLWrapper;
 i,j,k,l:integer;
 mStoreCard_ID, mCountry_ID:string;
 mBO, mSMBO, mStorePrice:TNxCustomBusinessObject;
 mCena:Extended;
 mUnits, mEANs, mStorePrices:TNxCustomBusinessMonikerCollection;
begin
      if FileExists('c:\abra_export\faktura_inter.xml') then DeleteFile('c:\abra_export\faktura_inter.xml');
      mFTP:= TFTP.Create;
      mFTP.Host:='mail.interdent.cz';
      mFTP.Port:=21;
      mftp.UserName:='abra';
      mFTP.Password:='Abra2022Data';
      mftp.Connect;
      mFTP.Passive:=true;
      //mftp.ChangeDir('sc_out');
      mftp.Get('faktura_inter.xml', 'c:\abra_export\faktura_inter.xml');
      mXMLHead:=TNxScriptingXMLWrapper.create;
      mXMLHead.loadFromFile('c:\abra_export\faktura_inter.xml');
      k:=0;
      l:=0;



end;


begin
end.