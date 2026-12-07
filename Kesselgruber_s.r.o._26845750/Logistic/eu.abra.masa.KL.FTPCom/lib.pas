procedure CheckFTP(OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
var
 mList, mFileContent:TStringList;
 mFTP:TFTP;
 i:integer;
 mFileName,mTempString, mFileNamePrijemka, mFileNameVydejka:string;
 mDatum, mNazevFirmy, mKrestniJmeno, mPrijmeni, mObsahKontaktu, mOtherEmails, mICO, mDIC, mUlice, mMesto, mPSC, mSTAT, mKod_Zbozi, mNazev, mJEDNOTKA, mSazba_DPH, mDINFO_Vaha, mMnozstvi_Prijem, mCislo, mID:string;
 mReceiptCard_ID, mRCRow_ID, mFirm_ID, mFirmOffice_ID, mStoreCard_ID:string;
 mReceiptBO, mReceiptRowBO, mBODBO, mBODRowBO:TNxCustomBusinessObject;
 mRows, mBODRows:TNxCustomBusinessMonikerCollection;
 mMemory:TMemoryStream;
 mBytes:TBytes;
 mDLDatum, mDLAdresa_ODB_Nazev, mDLODB_Telefon, mDLODB_Email, mDLAdresa_ODB_ICO, mDLAdresa_ODB_DIC, mDLAdresa_ODB_Ulice, mDLAdresa_ODB_Mesto, mDLAdresa_ODB_PSC, mDLAdresa_ODB_Stat, mDLAdresa_PRJ_Nazev, mDLPRJ_TELEFON, mDLPRJ_Email, mDLAdresa_PRJ_ICO, mDLAdresa_PRJ_DIC, mDLAdresa_PRJ_Ulice:string;
 mDLAdresa_PRJ_Mesto, mDLAdresa_PRJ_PSC, mDLAdresa_PRJ_Stat, mDLKod_Zbozi, mDLNazev, mDLVAL_1, mDLSazba_DPH, mDLDINFO_Vaha, mDLMnozstvi_Vydej, mDLCislo, mDLID:string;
 mBODRow_ID, mBillOfDelivery_ID:string;
 mFileNamePrijemkaSO,mFileNameVydejkaSO, mString:string;
 mFileNameKarty:string;
 mMessage:string;
 mCollA, mCollB, mCollC, mCollD, mCollE, mCollF, mCollG, mCollH, mCollI, mCollJ:string;
 mSCBO, mUnitBO:TNxCustomBusinessObject;
 mUnits:TNxCustomBusinessMonikerCollection;
begin
 try
     mList:=TStringList.create;
     mFTP:= TFTP.Create;
     mFTP.Host:='ftpstorage.nextis.cz';
     mftp.UserName:='lubtrans_exportwms';
     mFTP.Password:='qD8l56Q6';
     mftp.Connect;
     mFTP.Passive:=true;
     mFTP.TransferType:=ftBinary;
     mftp.List(mList);
     mlist.SaveToFile('d:\AbraGen\ftp\ftplist.csv');
     mFileNamePrijemkaSO:='';
     for i:=0 to mlist.count-1 do begin
        mTempString:=mList.strings[i];
        mFileName:=Copy(mTempString,NxCharPosR(' ',mTempString)+1,100);
        if Length(mFileName)>5 then begin
          if FileExists('d:\AbraGen\ftp\'+mFileName) then DeleteFile('d:\AbraGen\ftp\'+mFileName);
          try
           mftp.Get(mFileName,'d:\AbraGen\ftp\'+mFileName);
          except

          end;
          if AnsiLeftStr(mFileName,7)='Aktivni' then mFileNameKarty:='d:\AbraGen\ftp\'+mFileName;
          if AnsiLeftStr(mFileName,7)='lub_pri' then mFileNamePrijemka:='d:\AbraGen\ftp\'+mFileName;
          if AnsiLeftStr(mFileName,7)='lub_vyd' then mFileNameVydejka:='d:\AbraGen\ftp\'+mFileName;
          //if AnsiLeftStr(mFileName,6)='so_pri' then mFileNamePrijemkaSO:='d:\AbraGen\ftp\'+mFileName;
          if AnsiLeftStr(mFileName,6)='so_vyd' then mFileNameVydejkaSO:='d:\AbraGen\ftp\'+mFileName;
        end;
     end;
     mMessage:='';
     if FileExists(mFileNameKarty) then begin
        mFileContent:=TStringList.Create;
        mMemory:= TMemoryStream.Create;
        mMemory.LoadFromFile(mFileNameKarty);
        mBytes:=mMemory.GetBytes;
        mFileContent.Text:=TEncoding.UTF8.GetString(mBytes);
        for i:=1 to mFileContent.count-1 do begin
          mTempString:=mFileContent.Strings[i];
          mCollA:=NxSearchReplace(NxTrapStrTrim(mTempString,'|'),'"','',[srall]);
          mCollB:=NxSearchReplace(NxTrapStrTrim(mTempString,'|'),'"','',[srall]);
          mCollC:=NxSearchReplace(NxTrapStrTrim(mTempString,'|'),'"','',[srall]);
          mCollD:=NxSearchReplace(NxTrapStrTrim(mTempString,'|'),'"','',[srall]);
          mCollE:=NxSearchReplace(NxTrapStrTrim(mTempString,'|'),'"','',[srall]);
          mCollF:=NxSearchReplace(NxTrapStrTrim(mTempString,'|'),'"','',[srall]);
          mCollG:=NxSearchReplace(NxTrapStrTrim(mTempString,'|'),'"','',[srall]);
          mCollH:=NxSearchReplace(NxTrapStrTrim(mTempString,'|'),'"','',[srall]);
          mCollI:=NxSearchReplace(NxTrapStrTrim(mTempString,'|'),'"','',[srall]);
          mCollJ:=NxSearchReplace(NxTrapStrTrim(mTempString,'|'),'"','',[srall]);
          mStoreCard_ID:=OS.SQLSelectFirstAsString('Select id from storecards where code='+QuotedStr(mCollA)+' and hidden=''N'' ','');
          if NxIsEmptyOID(mStoreCard_ID) then begin
               mSCBO:=OS.CreateObject(Class_StoreCard);
               mSCBO.new;
               mscbo.Prefill;
               mSCBO.SetFieldValueAsString('Code',mCollA);
               mscbo.SetFieldValueAsString('Name',mCollB);
               mscbo.SetFieldValueAsString('Specification', mCollG);
               mscbo.SetFieldValueAsString('VatRate_ID','02100X0000');
               mscbo.SetFieldValueAsString('StoreCardCategory_ID','1000000101');
               mUnits:=mSCBO.GetLoadedCollectionMonikerForFieldCode(mSCBO.GetFieldCode('StoreUnits'));
               mUnitBO:=mUnits.BusinessObject[0];
               mUnitBO.SetFieldValueAsString('EAN',mCollH);
               mUnitBO.SetFieldValueAsFloat('Weight',NxIBStrToFloat(mCollJ));
               mUnitBO.SetFieldValueAsFloat('Capacity',NxIBStrToFloat(mCollI));
               mscbo.save;
               mscbo.free;
          end;
        end;
     end;
     if FileExists(mFileNamePrijemka) then begin
        mFileContent:=TStringList.Create;
        mMemory:= TMemoryStream.Create;
        mMemory.LoadFromFile(mFileNamePrijemka);
        mBytes:=mMemory.GetBytes;
        mFileContent.Text:=TEncoding.UTF8.GetString(mBytes);
        mFileContent.SaveToFile('d:\AbraGen\ftp\archiv\'+FormatDateTime('YYYYMMDD_HHNN', Now)+'_lub_prij.csv');
        for i:=1 to mFileContent.count-1 do begin
          mTempString:=mFileContent.Strings[i];
          mString:=mTempString;
          mDatum:=NxTrapStrTrim(mTempString,'|');
          mNazevFirmy:=NxTrapStrTrim(mTempString,'|');
          mKrestniJmeno:=NxTrapStrTrim(mTempString,'|');
          mPrijmeni:=NxTrapStrTrim(mTempString,'|');
          mObsahKontaktu:=NxTrapStrTrim(mTempString,'|');
          mOtherEmails:=NxTrapStrTrim(mTempString,'|');
          mICO:=NxTrapStrTrim(mTempString,'|');
          mDIC:=NxTrapStrTrim(mTempString,'|');
          mUlice:=NxTrapStrTrim(mTempString,'|');
          mMesto:=NxTrapStrTrim(mTempString,'|');
          mPSC:=NxTrapStrTrim(mTempString,'|');
          mSTAT:=NxTrapStrTrim(mTempString,'|');
          mKod_Zbozi:=NxTrapStrTrim(mTempString,'|');
          mNazev:=NxTrapStrTrim(mTempString,'|');
          mJEDNOTKA:=NxTrapStrTrim(mTempString,'|');
          mSazba_DPH:=NxTrapStrTrim(mTempString,'|');
          mDINFO_Vaha:=NxTrapStrTrim(mTempString,'|');
          mMnozstvi_Prijem:=NxTrapStrTrim(mTempString,'|');
          mCislo:=NxTrapStrTrim(mTempString,'|');
          mID:=NxTrapStrTrim(mTempString,'|');
          mRCRow_ID:=os.SQLSelectFirstAsString('Select id from storedocuments2 where X_NextISID='+QuotedStr(mID)+' and flowtype=''20'' ','');
          if NxIsEmptyOID(mRCRow_ID) and (StrToDate((AnsiLeftStr(mDatum,10)))>45400)  then begin
             mReceiptCard_ID:=OS.SQLSelectFirstAsString('Select id from storedocuments where documenttype=''20'' and pmstate_id=''2000000001'' and X_Cislo_dokladu='+QuotedStr(mCislo),'');
             mReceiptBO:=OS.CreateObject(Class_ReceiptCard);
             if NxIsEmptyOID(mReceiptCard_ID) then begin
               mReceiptBO.new;
               mReceiptBO.prefill;
               mReceiptBO.SetFieldValueAsString('DocQueue_ID','2010000101');
               mFirm_ID:=GetOrCreateFirm(OS,mNazevFirmy,mICO,mDIC,mUlice,mMesto,mPSC);
               mReceiptBO.SetFieldValueAsString('Firm_ID',mFirm_ID);
               mReceiptBO.SetFieldValueAsDateTime('DocDate$Date',StrToDate((AnsiLeftStr(mDatum,10))));
               mReceiptBO.SetFieldValueAsString('Period_ID',GetPeriod_ID(OS,mReceiptBO.GetFieldValueAsDateTime('DocDate$Date')));
               mReceiptBO.SetFieldValueAsString('X_Cislo_dokladu',mCislo);
               mReceiptBO.SetFieldValueAsString('Description',mCislo);
             end else begin
               mReceiptBO.Load(mReceiptCard_ID,nil);
             end;
             mRows:=mReceiptBO.GetLoadedCollectionMonikerForFieldCode(mReceiptBO.GetFieldCode('Rows'));
             if NxIBStrToFloat(mMnozstvi_Prijem)>0 then begin
               mReceiptRowBO:=mRows.AddNewObject;
               mReceiptRowBO.prefill;
               mReceiptRowBO.SetFieldValueAsString('Store_ID','2010000101');
               mReceiptRowBO.SetFieldValueAsString('StoreCard_ID',os.SQLSelectFirstAsString('Select id from storecards where code='+QuotedStr(mKod_Zbozi)+' and hidden=''N'' ','10F0000101'));
               if mReceiptRowBO.GetFieldValueAsString('StoreCard_ID')='10F0000101' then mMessage:=mMessage+#13#10+'Nenalezeno dle kódu Lubtrans '+mKod_Zbozi+' id řádku:'+mID+#13#10+mString;
               mReceiptRowBO.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mMnozstvi_Prijem));
               mReceiptRowBO.SetFieldValueAsString('Division_ID','1000000101');
               mReceiptRowBO.SetFieldValueAsString('X_NextISID',mid);
             end;
             if mRows.CountOfNotDeleted>0 then mReceiptBO.save;
             mReceiptBO.free;
          end;
        end;
     end;
    if FileExists(mFileNamePrijemkaSO) then begin
        mFileContent:=TStringList.Create;
        mMemory:= TMemoryStream.Create;
        mMemory.LoadFromFile(mFileNamePrijemkaSO);
        mBytes:=mMemory.GetBytes;
        mFileContent.Text:=TEncoding.UTF8.GetString(mBytes);
        for i:=1 to mFileContent.count-1 do begin
          mTempString:=mFileContent.Strings[i];
          mDatum:=NxTrapStrTrim(mTempString,'|');
          mNazevFirmy:=NxTrapStrTrim(mTempString,'|');
          mKrestniJmeno:=NxTrapStrTrim(mTempString,'|');
          mPrijmeni:=NxTrapStrTrim(mTempString,'|');
          mObsahKontaktu:=NxTrapStrTrim(mTempString,'|');
          mOtherEmails:=NxTrapStrTrim(mTempString,'|');
          mICO:=NxTrapStrTrim(mTempString,'|');
          mDIC:=NxTrapStrTrim(mTempString,'|');
          mUlice:=NxTrapStrTrim(mTempString,'|');
          mMesto:=NxTrapStrTrim(mTempString,'|');
          mPSC:=NxTrapStrTrim(mTempString,'|');
          mSTAT:=NxTrapStrTrim(mTempString,'|');
          mKod_Zbozi:=NxTrapStrTrim(mTempString,'|');
          mNazev:=NxTrapStrTrim(mTempString,'|');
          mJEDNOTKA:=NxTrapStrTrim(mTempString,'|');
          mSazba_DPH:=NxTrapStrTrim(mTempString,'|');
          mDINFO_Vaha:=NxTrapStrTrim(mTempString,'|');
          mMnozstvi_Prijem:=NxTrapStrTrim(mTempString,'|');
          mCislo:=NxTrapStrTrim(mTempString,'|');
          mID:=NxTrapStrTrim(mTempString,'|');
          mRCRow_ID:=os.SQLSelectFirstAsString('Select id from storedocuments2 where X_NextISID='+QuotedStr(mID)+' and flowtype=''20'' ','');
          if NxIsEmptyOID(mRCRow_ID) and (StrToDate((AnsiLeftStr(mDatum,10)))>45400) then begin
             mReceiptCard_ID:=OS.SQLSelectFirstAsString('Select id from storedocuments where documenttype=''20'' and pmstate_id=''2000000001'' and X_Cislo_dokladu='+QuotedStr(mCislo),'');
             mReceiptBO:=OS.CreateObject(Class_ReceiptCard);
             if NxIsEmptyOID(mReceiptCard_ID) then begin
               mReceiptBO.new;
               mReceiptBO.prefill;
               mReceiptBO.SetFieldValueAsString('DocQueue_ID','2010000101');
               mFirm_ID:=GetOrCreateFirm(OS,mNazevFirmy,mICO,mDIC,mUlice,mMesto,mPSC);
               mReceiptBO.SetFieldValueAsString('Firm_ID',mFirm_ID);
               mReceiptBO.SetFieldValueAsDateTime('DocDate$Date',StrToDate((AnsiLeftStr(mDatum,10))));
               mReceiptBO.SetFieldValueAsString('Period_ID',GetPeriod_ID(OS,mReceiptBO.GetFieldValueAsDateTime('DocDate$Date')));
               mReceiptBO.SetFieldValueAsString('X_Cislo_dokladu',mCislo);
               mReceiptBO.SetFieldValueAsString('Description',mCislo);
             end else begin
               mReceiptBO.Load(mReceiptCard_ID,nil);
             end;
             mRows:=mReceiptBO.GetLoadedCollectionMonikerForFieldCode(mReceiptBO.GetFieldCode('Rows'));
             if NxIBStrToFloat(mMnozstvi_Prijem)>0 then begin
             mReceiptRowBO:=mRows.AddNewObject;
             mReceiptRowBO.prefill;
             mReceiptRowBO.SetFieldValueAsString('Store_ID','2010000101');
             mReceiptRowBO.SetFieldValueAsString('StoreCard_ID',os.SQLSelectFirstAsString('Select id from storecards where specification='+QuotedStr(mKod_Zbozi)+' and hidden=''N'' ','10F0000101'));
             if mReceiptRowBO.GetFieldValueAsString('StoreCard_ID')='10F0000101' then mMessage:=mMessage+#13#10+'Nenalezeno dle specifikace SO '+mKod_Zbozi+' id řádku:'+mID;
             mReceiptRowBO.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mMnozstvi_Prijem));
             mReceiptRowBO.SetFieldValueAsString('Division_ID','1000000101');
             mReceiptRowBO.SetFieldValueAsString('X_NextISID',mid);
             end;
             if mRows.CountOfNotDeleted>0 then mReceiptBO.save;
             mReceiptBO.free;
          end;
        end;
     end;
    if FileExists(mFileNameVydejka) then begin
        mFileContent:=TStringList.Create;
        mMemory:= TMemoryStream.Create;
        mMemory.LoadFromFile(mFileNameVydejka);
        mBytes:=mMemory.GetBytes;
        mFileContent.Text:=TEncoding.UTF8.GetString(mBytes);
        for i:=1 to mFileContent.count-1 do begin
          mTempString:=mFileContent.Strings[i];
          mDLDatum:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_ODB_Nazev:=NxTrapStrTrim(mTempString,'|');
          mDLODB_Telefon:=NxTrapStrTrim(mTempString,'|');
          mDLODB_Email:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_ODB_ICO:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_ODB_DIC:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_ODB_Ulice:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_ODB_Mesto:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_ODB_PSC:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_ODB_Stat:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_PRJ_Nazev:=NxTrapStrTrim(mTempString,'|');
          mDLPRJ_TELEFON:=NxTrapStrTrim(mTempString,'|');
          mDLPRJ_Email:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_PRJ_ICO:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_PRJ_DIC:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_PRJ_Ulice:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_PRJ_Mesto:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_PRJ_PSC:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_PRJ_Stat:=NxTrapStrTrim(mTempString,'|');
          mDLKod_Zbozi:=NxTrapStrTrim(mTempString,'|');
          mDLNazev:=NxTrapStrTrim(mTempString,'|');
          mDLVAL_1:=NxTrapStrTrim(mTempString,'|');
          mDLSazba_DPH:=NxTrapStrTrim(mTempString,'|');
          mDLDINFO_Vaha:=NxTrapStrTrim(mTempString,'|');
          mDLMnozstvi_Vydej:=NxTrapStrTrim(mTempString,'|');
          mDLCislo:=NxTrapStrTrim(mTempString,'|');
          mDLID:=NxTrapStrTrim(mTempString,'|');
          mBODRow_ID:=os.SQLSelectFirstAsString('Select id from storedocuments2 where X_NextISID='+QuotedStr(mDLID)+' and flowtype=''21'' ','');
          if NxIsEmptyOID(mBODRow_ID) and (StrToDate((AnsiLeftStr(mDLDatum,10)))>45400) then begin
             mBillOfDelivery_ID:=OS.SQLSelectFirstAsString('Select id from storedocuments where documenttype=''21'' and pmstate_id=''2000000001'' and X_Cislo_dokladu='+QuotedStr(mDLCislo),'');
             mBODBO:=OS.CreateObject(Class_BillOfDelivery);
             if NxIsEmptyOID(mBillOfDelivery_ID) then begin
               mBODBO.new;
               mBODBO.prefill;
               mBODBO.SetFieldValueAsString('DocQueue_ID','1010000101');
               mFirm_ID:=GetOrCreateFirm(OS,mDLAdresa_ODB_Nazev,mDLAdresa_ODB_ICO,mDLAdresa_ODB_DIC,mDLAdresa_ODB_Ulice,mDLAdresa_ODB_Mesto,mDLAdresa_ODB_PSC);
               mBODBO.SetFieldValueAsString('Firm_ID',mFirm_ID);
               if not(mDLAdresa_PRJ_Ulice=mDLAdresa_ODB_Ulice) then begin
                 mFirmOffice_ID:=GetOrCreateFirmOffice(OS,mFirm_ID,mDLAdresa_PRJ_Ulice, mDLAdresa_PRJ_Mesto, mDLAdresa_PRJ_PSC);
                 mBODBO.SetFieldValueAsString('FirmOffice_ID',mFirmOffice_ID);
               end;
               mBODBO.SetFieldValueAsDateTime('DocDate$Date',StrToDate((AnsiLeftStr(mDLDatum,10))));
               mBODBO.SetFieldValueAsString('Period_ID',GetPeriod_ID(OS,mBODBO.GetFieldValueAsDateTime('DocDate$Date')));
               mBODBO.SetFieldValueAsString('X_Cislo_dokladu',mDLCislo);
               mBODBO.SetFieldValueAsString('Description',mDLCislo);
             end else begin
               mBODBO.Load(mBillOfDelivery_ID,nil);
             end;
             mBODRows:=mBODBO.GetLoadedCollectionMonikerForFieldCode(mBODBO.GetFieldCode('Rows'));
             if NxIBStrToFloat(mDLMnozstvi_Vydej)>0 then begin
             mBODRowBO:=mBODRows.AddNewObject;
             mBODRowBO.prefill;
             mBODRowBO.SetFieldValueAsInteger('RowType',3);
             mBODRowBO.SetFieldValueAsString('Store_ID','2010000101');
             mBODRowBO.SetFieldValueAsString('StoreCard_ID',os.SQLSelectFirstAsString('Select id from storecards where code='+QuotedStr(mDLKod_Zbozi)+' and hidden=''N'' ','10F0000101'));
             if mBODRowBO.GetFieldValueAsString('StoreCard_ID')='10F0000101' then mMessage:=mMessage+#13#10+'Nenalezeno dle kódu Lubtrans '+mDLKod_Zbozi+' id řádku:'+mDLID;
             mBODRowBO.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mDLMnozstvi_Vydej));
             mBODRowBO.SetFieldValueAsString('Division_ID','1000000101');
             mBODRowBO.SetFieldValueAsString('X_NextISID',mdlid);
             end;
             if mBODRows.CountOfNotDeleted>0 then mBODBO.save;
             mBODBO.free;
          end;

        end;
    end;
    if FileExists(mFileNameVydejkaSO) then begin
        mFileContent:=TStringList.Create;
        mMemory:= TMemoryStream.Create;
        mMemory.LoadFromFile(mFileNameVydejkaSO);
        mBytes:=mMemory.GetBytes;
        mFileContent.Text:=TEncoding.UTF8.GetString(mBytes);
        for i:=1 to mFileContent.count-1 do begin
          mTempString:=mFileContent.Strings[i];
          mDLDatum:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_ODB_Nazev:=NxTrapStrTrim(mTempString,'|');
          mDLODB_Telefon:=NxTrapStrTrim(mTempString,'|');
          mDLODB_Email:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_ODB_ICO:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_ODB_DIC:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_ODB_Ulice:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_ODB_Mesto:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_ODB_PSC:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_ODB_Stat:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_PRJ_Nazev:=NxTrapStrTrim(mTempString,'|');
          mDLPRJ_TELEFON:=NxTrapStrTrim(mTempString,'|');
          mDLPRJ_Email:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_PRJ_ICO:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_PRJ_DIC:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_PRJ_Ulice:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_PRJ_Mesto:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_PRJ_PSC:=NxTrapStrTrim(mTempString,'|');
          mDLAdresa_PRJ_Stat:=NxTrapStrTrim(mTempString,'|');
          mDLKod_Zbozi:=NxTrapStrTrim(mTempString,'|');
          mDLNazev:=NxTrapStrTrim(mTempString,'|');
          mDLVAL_1:=NxTrapStrTrim(mTempString,'|');
          mDLSazba_DPH:=NxTrapStrTrim(mTempString,'|');
          mDLDINFO_Vaha:=NxTrapStrTrim(mTempString,'|');
          mDLMnozstvi_Vydej:=NxTrapStrTrim(mTempString,'|');
          mDLCislo:=NxTrapStrTrim(mTempString,'|');
          mDLID:=NxTrapStrTrim(mTempString,'|');
          mBODRow_ID:=os.SQLSelectFirstAsString('Select sd2.id from storedocuments2 sd2 join storedocuments sd on sd.id=sd2.parent_id where sd2.X_NextISID='+QuotedStr(mDLID)+' and sd2.flowtype=''21'' '
                                                +' and sd.docdate$date>'+NxFloatToIBStr(Date-50),'');
          if NxIsEmptyOID(mBODRow_ID) and (StrToDate((AnsiLeftStr(mDLDatum,10)))>45400) then begin
             mBillOfDelivery_ID:=OS.SQLSelectFirstAsString('Select id from storedocuments where documenttype=''21'' and pmstate_id=''2000000001'' and X_Cislo_dokladu='+QuotedStr(mDLCislo),'');
             mBODBO:=OS.CreateObject(Class_BillOfDelivery);
             if NxIsEmptyOID(mBillOfDelivery_ID) then begin
               mBODBO.new;
               mBODBO.prefill;
               mBODBO.SetFieldValueAsString('DocQueue_ID','1010000101');
               mFirm_ID:=GetOrCreateFirm(OS,mDLAdresa_ODB_Nazev,mDLAdresa_ODB_ICO,mDLAdresa_ODB_DIC,mDLAdresa_ODB_Ulice,mDLAdresa_ODB_Mesto,mDLAdresa_ODB_PSC);
               mBODBO.SetFieldValueAsString('Firm_ID',mFirm_ID);
               if not(mDLAdresa_PRJ_Ulice=mDLAdresa_ODB_Ulice) then begin
                 mFirmOffice_ID:=GetOrCreateFirmOffice(OS,mFirm_ID,mDLAdresa_PRJ_Ulice, mDLAdresa_PRJ_Mesto, mDLAdresa_PRJ_PSC);
                 mBODBO.SetFieldValueAsString('FirmOffice_ID',mFirmOffice_ID);
               end;
               mBODBO.SetFieldValueAsDateTime('DocDate$Date',StrToDate((AnsiLeftStr(mDLDatum,10))));
               mBODBO.SetFieldValueAsString('Period_ID',GetPeriod_ID(OS,mBODBO.GetFieldValueAsDateTime('DocDate$Date')));
               mBODBO.SetFieldValueAsString('X_Cislo_dokladu',mDLCislo);
               mBODBO.SetFieldValueAsString('Description',mDLCislo);
             end else begin
               mBODBO.Load(mBillOfDelivery_ID,nil);
             end;
             mBODRows:=mBODBO.GetLoadedCollectionMonikerForFieldCode(mBODBO.GetFieldCode('Rows'));
             if NxIBStrToFloat(mDLMnozstvi_Vydej)>0 then begin
             mBODRowBO:=mBODRows.AddNewObject;
             mBODRowBO.prefill;
             mBODRowBO.SetFieldValueAsInteger('RowType',3);
             mBODRowBO.SetFieldValueAsString('Store_ID','2010000101');
             mBODRowBO.SetFieldValueAsString('StoreCard_ID',os.SQLSelectFirstAsString('Select id from storecards where specification='+QuotedStr(mDLKod_Zbozi)+' and hidden=''N'' ','10F0000101'));
             if mBODRowBO.GetFieldValueAsString('StoreCard_ID')='10F0000101' then mMessage:=mMessage+#13#10+'Nenalezeno dle specifikace SO '+mDLKod_Zbozi+' id řádku:'+mDLID;
             mBODRowBO.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mDLMnozstvi_Vydej));
             mBODRowBO.SetFieldValueAsString('Division_ID','1000000101');
             mBODRowBO.SetFieldValueAsString('X_NextISID',mdlid);
             end;
             if mBODRows.CountOfNotDeleted>0 then mBODBO.save;
             mBODBO.free;
          end;

        end;
    end;
  finally

  end;
  Success := True;
  LogInfoStr := ''+mMessage;
end;

procedure DeletePR(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:tstringlist;
 i:Integer;
 mBO:TNxCustomBusinessObject;
begin
  mList:=TStringList.create;
  OS.SQLSelect('select id from storedocuments where pmstate_id=''2000000001'' and documenttype=''20'' and not(description=X_Cislo_dokladu) and not(Description='''') ',mList);
  if mlist.count>0 then begin
    for i:=0 to mList.count-1 do begin
      mBO:=os.CreateObject(Class_ReceiptCard);
      mBO.Load(mlist.strings[i],nil);
      mbo.delete;
    end;
  end;
  Success := True;
  LogInfoStr := '';
end;

Function GetOrCreateFirm(var AOS:TNxCustomObjectSpace; var aNazevFirmy, aICO, aDIC, aUlice, aMesto, aPSC:string):string;
var
 mFirm_ID:string;
 mFirmBO:TNxCustomBusinessObject;
begin
 mFirm_ID:='';
 if not(NxIsBlank(aICO)) then mFirm_ID:=AOS.SQLSelectFirstAsString('Select id from firms where firm_id is null and hidden=''N'' and orgidentnumber='+QuotedStr(aICO),'');
 if not(NxIsBlank(aDIC)) and NxIsEmptyOID(mFirm_ID) then mFirm_ID:=AOS.SQLSelectFirstAsString('Select id from firms where firm_id is null and hidden=''N'' and vatidentnumber='+QuotedStr(aDIC),'');
 if not(NxIsBlank(aNazevFirmy)) and NxIsEmptyOID(mFirm_ID) then mFirm_ID:=AOS.SQLSelectFirstAsString('Select id from firms where firm_id is null and hidden=''N'' and name='+QuotedStr(aNazevFirmy),'');
 if NxIsEmptyOID(mFirm_ID) then begin
   mFirmBO:=aos.CreateObject(Class_Firm);
   mFirmBO.new;
   mfirmbo.Prefill;
   mFirmBO.SetFieldValueAsString('Name',aNazevFirmy);
   mFirmBO.SetFieldValueAsString('OrgIdentNumber',aICO);
   mFirmBO.SetFieldValueAsString('VATIdentNumber',aDIC);
   mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.Street',aUlice);
   mFirmBO.SetFieldValueAsString('ResidenceAddress_id.city',aMesto);
   mfirmbo.SetFieldValueAsString('ResidenceAddress_id.PostCode',aPSC);
   mFirmBO.save;
   mFirm_ID:=mFirmBO.OID;
   mfirmbo.free;
 end;
 Result:=mFirm_ID;
end;

Function GetOrCreateFirmOffice(var AOS:TNxCustomObjectSpace; var aFirm_ID, aDLAdresa_PRJ_Ulice, aDLAdresa_PRJ_Mesto, aDLAdresa_PRJ_PSC:string):string;
var
 mFirmBO, mFirmOfficeBO:TNxCustomBusinessObject;
 i:integer;
 mFOCol:TNxCustomBusinessMonikerCollection;
 aFirmOffice_ID:string;
begin
  mFirmBO:=AOS.CreateObject(Class_Firm);
  mFirmBO.load(aFirm_ID,nil);
  mFOCol:=mFirmBO.GetLoadedCollectionMonikerForFieldCode(mFirmBO.GetFieldCode('FirmOffices'));
  for i:=0 to mFOCol.count-1 do begin
    mFirmOfficeBO:=mFOCol.BusinessObject[i];
    if mFirmOfficeBO.GetFieldValueAsString('Address_ID.Street')=aDLAdresa_PRJ_Ulice then aFirmOffice_ID:=mFirmOfficeBO.OID;
  end;
  if NxIsEmptyOID(aFirmOffice_ID) then begin
    mFirmOfficeBO:=mFOCol.AddNewObject;
    mFirmOfficeBO.SetFieldValueAsString('Name','Provoz '+aDLAdresa_PRJ_Ulice);
    mFirmOfficeBO.SetFieldValueAsBoolean('SynchronizeAddress',false);
    mFirmOfficeBO.SetFieldValueAsString('Address_ID.Street',aDLAdresa_PRJ_Ulice);
    mFirmOfficeBO.SetFieldValueAsString('Address_ID.City',aDLAdresa_PRJ_Mesto);
    mFirmOfficeBO.SetFieldValueAsString('Address_ID.PostCode',aDLAdresa_PRJ_PSC);
    aFirmOffice_ID:=mFirmOfficeBO.OID;
  end;
  if mFirmBO.NeedSave then mFirmBO.save;
  Result:=aFirmOffice_ID;
end;

function GetPeriod_ID(AOS: TNxCustomObjectSpace; ADate: TDate): string;
var
  mList: TStringList;
begin
  Result:='';
  mList:=TStringList.Create;
  AOS.SQLSelect('Select P.ID from Periods P '+
                        'where '+FloatToStr(DateOf(ADate))+' between P.DateFrom$DATE and P.DateTo$DATE', mList);
  if mList.Count>0 then begin
    Result:=mList.Strings(0);
  end;
end;

begin
end.