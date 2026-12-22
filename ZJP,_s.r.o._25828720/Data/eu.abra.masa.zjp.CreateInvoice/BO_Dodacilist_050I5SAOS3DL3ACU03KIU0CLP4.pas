uses 'eu.abra.mavy.libs.common';
{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mImportMan:TNxDocumentImportManager;
 mInputParams:TNxParameters;
 mParam:TNxParameter;
 mOrder_ID, mInvoice_ID:string;
 mOrderBO, mTextBO:TNxCustomBusinessObject;
 mIIList, mPrintList:TStringList;
 mQueryList, mBODList:tstringlist;
 mFName, mTo, mExternalNumber, mDivision_ID, mBusOrder_ID, mMailText, mSubject, mFirmMail:string;
 mOS:TNxCustomObjectSpace;
 mRows:TNxCustomBusinessMonikerCollection;
begin
  if (self.GetFieldValueAsString('DocQueue_ID') in ['4EE0000101']) and (self.GetFieldValueAsString('PMState_ID')='SDDEF00000') and not(self.GetFieldValueAsBoolean('X_PDFSigned')) then begin
        mInvoice_ID:=self.ObjectSpace.SQLSelectFirstAsString('Select distinct(parent_id) from issuedinvoices2 where provide_id='+QuotedStr(self.OID),'');
        if NxIsEmptyOID(mInvoice_ID) then begin

                   try
                      mIIList:=TStringList.create;
                      mOrder_ID:=Self.ObjectSpace.SQLSelectFirstAsString('SELECT distinct(Provide_ID) FROM StoreDocuments2 WHERE Parent_ID = '+QuotedStr(self.OID)+' AND Provide_ID IS NOT NULL','');
                      //NxShowSimpleMessage(mOrder_ID,nil);
                      mInputParams := TNxParameters.Create;
                      mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                      mParam.AsString := '5EE0000101';
                      if not(NxIsEmptyOID(mOrder_ID)) then begin
                       mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
                       mParam.AsString := mOrder_ID;
                      end else begin
                       mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
                       mParam.AsString := self.OID;
                      end;
                      mImportMan:=NxCreateDocumentImportManager(self.ObjectSpace,Class_BillOfDelivery,Class_IssuedInvoice);
                      mImportMan.AddInputDocument(self.OID);
                      mImportMan.LoadParams(mInputParams);
                      mImportMan.Execute;
                      mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', '5EE0000101');
                      mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID',self.GetFieldValueAsString('Firm_ID'));
                      mImportMan.OutputDocument.SetFieldValueAsString('FirmOffice_ID',self.GetFieldValueAsString('FirmOffice_ID'));
                      mImportMan.OutputDocument.SetFieldValueAsString('CreatedBy_ID',self.GetFieldValueAsString('CorrectedBy_ID'));
                      // pokud fv přeplacena, odeslat email tvůrci objednávky s číslem faktury a nutností opravit Fakturu
                      if not(NxIsEmptyOID(mOrder_ID)) then begin
                         mOrderBO:=self.ObjectSpace.CreateObject(Class_ReceivedOrder);
                         mOrderBO.Load(mOrder_ID);
                         mBODList:=TStringList.create;
                         mBODList.add(self.OID);
                         if (mOrderBO.GetFieldValueAsString('PaymentType_ID.Code')='U1')
                          and (mOrderBO.GetFieldValueAsString('TransportationType_ID.Code')='O1') then begin
                          if self.GetFieldValueAsBoolean('FirmOffice_ID.X_SendToEndCustomer') then
                           CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mBODList,GetDynSource(self.ObjectSpace,'G4P3000101'),'G4P3000101',rtoPrint,pekPDF,'pr109.zjp.cz', '')
                          else CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mBODList,GetDynSource(self.ObjectSpace,'64F1000101'),'64F1000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                          //CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mBODList,GetDynSource(self.ObjectSpace,'64F1000101'),'64F1000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                         end;
                         if ((mOrderBO.GetFieldValueAsString('PaymentType_ID.Code')='U1') or (mOrderBO.GetFieldValueAsString('PaymentType_ID.Code')='FZ'))
                          and (mOrderBO.GetFieldValueAsString('TransportationType_ID.Code')='V1') then begin
                          if self.GetFieldValueAsBoolean('FirmOffice_ID.X_SendToEndCustomer') then begin
                            CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mBODList,GetDynSource(self.ObjectSpace,'G4P3000101'),'G4P3000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                            CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mBODList,GetDynSource(self.ObjectSpace,'G4P3000101'),'G4P3000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                          end else begin
                            CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mBODList,GetDynSource(self.ObjectSpace,'64F1000101'),'64F1000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                            CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mBODList,GetDynSource(self.ObjectSpace,'64F1000101'),'64F1000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                          end;
                         end;
                      end;
                      if (mImportMan.OutputDocument.GetFieldValueAsString('TransportationType_ID') in ['00000O1000','2010000101','2020000101','00000V1000','2030000101','3030000101']) then  begin
                       if not((mImportMan.OutputDocument.GetFieldValueAsString('PaymentType_ID.Code')='U1')
                          and (mImportMan.OutputDocument.GetFieldValueAsString('TransportationType_ID.Code') in ['O1','V1'])) then begin
                        mImportMan.outputdocument.SetFieldValueAsString('CreatedBy_ID','AUTO000000');
                        mRows:=mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
                        if mRows.CountOfNotDeleted>0 then
                         mImportMan.OutputDocument.save;
                        UsageAllDeposit(mImportMan.OutputDocument);
                        if mImportMan.OutputDocument.GetFieldValueAsFloat('PaidAmount')>mImportMan.OutputDocument.GetFieldValueAsFloat('Amount') then begin
                           if Assigned(mOrderBO) then begin
                             mDivision_ID:=mOS.SQLSelectFirstAsString('Select max(division_id) from storedocuments2 where parent_id='+QuotedStr(self.oid),'');
                             mBusOrder_ID:=mOS.SQLSelectFirstAsString('Select max(BusOrder_ID) from storedocuments2 where parent_id='+QuotedStr(self.oid),'');
                             SendInternalMail(mOS, mOrderBO.GetFieldValueAsString('CreatedBy_ID.Address_ID.Email'),'','stanislav.studeny@zjp.cz',
                                               'Faktura je přeplacena '+mImportMan.OutputDocument.DisplayName,'Opravte doklad, je přeplacený',
                                               '',mImportMan.OutputDocument.GetFieldValueAsString('Firm_ID'),mDivision_ID ,mBusOrder_ID, 'stanislav.studeny@zjp.cz',mImportMan.OutputDocument.OID);
                           end;
                        end;
                        mIIList.Add(mImportMan.OutputDocument.OID);
                        if not(mImportMan.OutputDocument.GetFieldValueAsBoolean('TransportationType_ID.X_LP_SendToLabelPrinter')) then begin
                          mOS:=self.ObjectSpace;
                          mExternalNumber:=mOS.SQLSelectFirstAsString('Select distinct(ro.externalNumber) from storedocuments2 sd2 '+
                                                       'left join receivedorders2 ro2 on sd2.providerow_id=ro2.id '+
                                                       'left join receivedorders ro on ro.id=ro2.parent_id '+
                                                       'where sd2.parent_id='+QuotedStr(Self.OID),'');
                          mDivision_ID:=mOS.SQLSelectFirstAsString('Select max(division_id) from storedocuments2 where parent_id='+QuotedStr(self.oid),'');
                          mBusOrder_ID:=mOS.SQLSelectFirstAsString('Select max(BusOrder_ID) from storedocuments2 where parent_id='+QuotedStr(self.oid),'');
                           mTextBO:=mOS.CreateObject(Class_URBOTexts);
                           mTextBO.Load('CD56000101',nil);
                           mMailText:=mTextBO.GetFieldValueAsString('X_note');
                           mFirmMail:=self.GetFieldValueAsString('Firm_ID.electronicAddress_ID.Email');
                           if not(NxIsValidEMail(mFirmMail,false)) then mFirmMail:=Self.GetFieldValueAsString('Firmoffice_ID.Address_ID.Email');
                           if not(NxIsBlank(mExternalNumber)) then begin
                            mSubject:=NxSearchReplace(mTextBO.GetFieldValueAsString('X_Subject'),'#CISLO#',mExternalNumber,[srAll]);
                            mMailText:=NxSearchReplace(mMailText,'#externalnumber#',mExternalNumber,[srAll]);
                           end else begin
                            mSubject:=NxSearchReplace(mTextBO.GetFieldValueAsString('X_Subject'),'#CISLO#',mImportMan.OutputDocument.DisplayName,[srAll]);
                            mMailText:=NxSearchReplace(mMailText,'#externalnumber#',mImportMan.OutputDocument.DisplayName,[srAll]);
                           end;
                           mPrintList:=TStringList.create;
                           mPrintList.Add(mImportMan.OutputDocument.OID);
                           mFName:=NxSearchReplace(mImportMan.OutputDocument.DisplayName,'/','-',[srall])+'.pdf';
                           try
                             CFxReportManager.PrintByIDs(NxCreateContext_1(mImportMan.OutputDocument),mPrintList,GetDynSource(mos,mTextBO.GetFieldValueAsString('X_Form_ID')),
                               mTextBO.GetFieldValueAsString('X_Form_ID'),rtoFile,pekPDF,NxGetTempdir,mfName);
                           except

                           end;
                           if FileExists(NxGetTempdir+'\'+mfName) then begin
                            SendInternalMail(mOS, mFirmMail,'','stanislav.studeny@zjp.cz',
                                               mSubject,mMailText,
                                               NxGetTempdir+'\'+mfName,mImportMan.OutputDocument.GetFieldValueAsString('Firm_ID'),mDivision_ID ,mBusOrder_ID, 'stanislav.studeny@zjp.cz',mImportMan.OutputDocument.oid);
                            DeleteFile(NxGetTempdir+'\'+mfName);
                           end else begin
                             SendInternalMail(mOS, mFirmMail,'','stanislav.studeny@zjp.cz',
                                               mSubject,mMailText,
                                               '',mImportMan.OutputDocument.GetFieldValueAsString('Firm_ID'),mDivision_ID ,mBusOrder_ID, 'stanislav.studeny@zjp.cz',mImportMan.OutputDocument.oid);
                           end;
                           mPrintList.free;
                        end;
                       end;
                       mBODList:=TStringList.create;
                       mBODList.add(self.OID);
                       try
                         if (mImportMan.OutputDocument.GetFieldValueAsString('PaymentType_ID.Code')='P1')
                          and (mImportMan.OutputDocument.GetFieldValueAsString('TransportationType_ID.Code') in ['PPL','PPLEU','PPLPR','PPLSMART']) then begin
                          //CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mIIList,GetDynSource(self.ObjectSpace,'54Q1000101'),'54Q1000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                          CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mBODList,GetDynSource(self.ObjectSpace,'64F1000101'),'64F1000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                         end;
                         if (mImportMan.OutputDocument.GetFieldValueAsString('PaymentType_ID.Code')='FZ')
                          and (mImportMan.OutputDocument.GetFieldValueAsString('TransportationType_ID.Code') in ['PPL','PPLEU','PPLPR','PPLSMART']) then begin
                          //CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mIIList,GetDynSource(self.ObjectSpace,'54Q1000101'),'54Q1000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                          if self.GetFieldValueAsBoolean('FirmOffice_ID.X_SendToEndCustomer') then
                           CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mBODList,GetDynSource(self.ObjectSpace,'G4P3000101'),'G4P3000101',rtoPrint,pekPDF,'pr109.zjp.cz', '')
                          else
                          CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mBODList,GetDynSource(self.ObjectSpace,'64F1000101'),'64F1000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                         end;
                         if (mImportMan.OutputDocument.GetFieldValueAsString('PaymentType_ID.Code')='D1')
                          and (mImportMan.OutputDocument.GetFieldValueAsString('TransportationType_ID.Code') in ['PPL','PPLEU','PPLPR','PPLSMART']) then begin
                          //CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mIIList,GetDynSource(self.ObjectSpace,'54Q1000101'),'54Q1000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                          CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mBODList,GetDynSource(self.ObjectSpace,'64F1000101'),'64F1000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                         end;
                         if (mImportMan.OutputDocument.GetFieldValueAsString('PaymentType_ID.Code')='U1')
                          and (mImportMan.OutputDocument.GetFieldValueAsString('TransportationType_ID.Code') in ['PPL','PPLEU','PPLPR','PPLSMART']) then begin
                          //CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mIIList,GetDynSource(self.ObjectSpace,'54Q1000101'),'54Q1000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                          if self.GetFieldValueAsBoolean('FirmOffice_ID.X_SendToEndCustomer') then
                           CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mBODList,GetDynSource(self.ObjectSpace,'G4P3000101'),'G4P3000101',rtoPrint,pekPDF,'pr109.zjp.cz', '')
                          else
                          CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mBODList,GetDynSource(self.ObjectSpace,'64F1000101'),'64F1000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                         end;


                         if (mImportMan.OutputDocument.GetFieldValueAsString('PaymentType_ID.Code') in ['P1','FZ'])
                          and (mImportMan.OutputDocument.GetFieldValueAsString('TransportationType_ID.Code')='O1') then begin
                          //CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mIIList,GetDynSource(self.ObjectSpace,'54Q1000101'),'54Q1000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                          CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mBODList,GetDynSource(self.ObjectSpace,'5411000101'),'5411000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                         end;
                         if (mImportMan.OutputDocument.GetFieldValueAsString('PaymentType_ID.Code')='FZ')
                          and (mImportMan.OutputDocument.GetFieldValueAsString('TransportationType_ID.Code')='V1') then begin
                          CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mIIList,GetDynSource(self.ObjectSpace,'54Q1000101'),'54Q1000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                          CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mBODList,GetDynSource(self.ObjectSpace,'64F1000101'),'64F1000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                          CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mBODList,GetDynSource(self.ObjectSpace,'64F1000101'),'64F1000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                         end;
                         if (mImportMan.OutputDocument.GetFieldValueAsString('PaymentType_ID.Code')='H1')
                          and (mImportMan.OutputDocument.GetFieldValueAsString('TransportationType_ID.Code')='O1') then begin
                          CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mIIList,GetDynSource(self.ObjectSpace,'54Q1000101'),'54Q1000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                          //CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mBODList,GetDynSource(self.ObjectSpace,'64F1000101'),'64F1000101',rtoPrint,pekPDF,'pr109.zjp.cz', '');
                         end;

                       except
                       end;
                      end;
                      mIIList.free;
                      mBODList.free;
                     Except

                     end;
     end;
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
    AOS.SQLSelect(Format(cSQL, [ AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;


procedure UsageAllDeposit(AFV_HeaderBO: TNxCustomBusinessObject);
var
  mImportMan: TNxDocumentImportManager;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  mZLV_List, mDZLV_List: TStringList;
  mOS: TNxCustomObjectSpace;
  i, x: integer;
  mOPRS_OID, mDZLV_OID, mSQL, mRowOID: string;
  mSumDZLVAmount, mMaxAmount, mDZLVAmount: Extended;

  mIssuedDepositInvoice, mIssuedInvoice, mIssuedDepositUsage, mHeaderBO: TNxCustomBusinessObject;
  mDataset: TMemoryDataset;
  mRecOrder_OID, mZLV_OID: string;
begin
  OutputDebugString('UsageAllDeposit - start');
  // nejdrive dohledam zdrohjovou OP - jen jedna pro jednu FV - musi zde platit
  mOS := AFV_HeaderBO.ObjectSpace;
  mSQL:= 'SELECT DISTINCT B.Provide_ID FROM IssuedInvoices2 A'+
       ' JOIN StoreDocuments2 B on B.ID = A.ProvideRow_ID'+
       ' WHERE A.Parent_ID = ''%s'' AND B.Provide_ID IS NOT NULL';
  mSQL := Format(mSQL, [AFV_HeaderBO.OID]);
  mRecOrder_OID := SQLSingleSelect(mOS, mSQL);
  OutputDebugString('UsageAllDeposit - mRecOrder_OID: ' + mRecOrder_OID);
  if not NxIsEmptyOID(mRecOrder_OID) then begin
    mZLV_List := TStringList.Create;
    mDZLV_List := TStringList.Create;
    try
      //mExist_DZLV := False;
      //mSQL := 'select distinct ID from IssuedDInvoices where ReceivedOrder_ID = ''%s'' and Amount - UsedAmount > 0';
      mSQL := 'select distinct ID from IssuedDInvoices where ReceivedOrder_ID = ''%s'''; // jinak by to nefungovalo pro DZLV - je tim uz ZLV vycerpany
      mSQL := Format(mSQL, [mRecOrder_OID]);
      OutputDebugString('UsageAllDeposit - dohledani ZLV mSQL: ' + mSQL);
      mOS.SQLSelect(mSQL, mZLV_List);
      OutputDebugString('UsageAllDeposit - mZLV_List.Text: ' + mZLV_List.Text);
      for i := 0 to mZLV_List.Count - 1 do begin
        mZLV_OID := mZLV_List.Strings[i];
        // pokusim se dohledat pripadne DZLV pripojene k ZLV - pokud DZLV k ZLV najdu, neresim dlae castku daneho ZLV ale jen castku DZLV
        // ZLV se na FV zucotovava (nema vliv na castku FV), pokud je DZLV, tak se castka DZLV od castky FV odecita (DZLV ma vliv na castku FV)
        mSQL := 'select distinct DZLV.ID as DZLV_ID from IssuedDInvoices ZLV ' +
                'join IssuedDepositUsages IDU on IDU.DepositDocument_ID = ZLV.ID ' +
                'join VATIssuedDInvoices DZLV on IDU.PDocument_ID = DZLV.ID ' +
                'where ZLV.ID = ''%s''';
        mSQL := Format(mSQL, [mZLV_OID]);
        mDZLV_List.Clear;
        OutputDebugString('UsageAllDeposit - dohledani DZLV mSQL: ' + mSQL);
        mOS.SQLSelect(mSQL, mDZLV_List);
        OutputDebugString('UsageAllDeposit - mDZLV_List.Text: ' + mDZLV_List.Text);
        if mDZLV_List.Count > 0 then begin
          OutputDebugString('UsageAllDeposit - resim zuctovani ZLV');
          for x := 0 to mDZLV_List.Count - 1 do begin
            mDZLV_OID := mDZLV_List.Strings[x];
            // az zde otestuji, jestli je DZLV cerpatelny, pokud neni, nic nedelam
            mSQL := 'select AmountWithoutVAT - UsedAmountWithoutVAT from VATIssuedDInvoices where ID = ''%s''';
            mSQL := Format(mSQL, [mDZLV_OID]);
            OutputDebugString('UsageAllDeposit - castka DZLV mSQL: ' + mSQL);
            mDZLVAmount := GetFirstFloatRecordFromSQL(mOS, mSQL);
            if mDZLVAmount > 0 then begin
              mMaxAmount := AFV_HeaderBO.GetFieldValueAsFloat('Amount') - AFV_HeaderBO.GetFieldValueAsFloat('RoundingAmount'); // lubi ?? je ok ?
              mSumDZLVAmount := 0;
              mDataset := TMemoryDataset.Create(nil);
              try
                // pro jeden DZLV muzeme zuctovavat vice radek DZLV, po jednom, jinak to nefunguje
                mSQL := 'select (TAmountWithoutVAT - UsedAmountWithoutVAT - CreditAmountWithoutVAT) as SumAmount, ID as RowOID from VATIssuedDInvoices2 where RowType = 4 and Parent_ID = ''%s'' order by PosIndex';
                mSQL := Format(mSQL, [mDZLV_OID]);
                mOS.SQLSelect2(mSQL, mDataset);
                if mDataset.Active then begin
                  mDataset.First;
                  while not mDataset.Eof do begin
                    mDZLVAmount := mDataset.FieldByName('SumAmount').AsFloat;
                    mRowOID := mDataset.FieldByName('RowOID').AsString;
                    if mSumDZLVAmount >= mMaxAmount then begin
                      OutputDebugString('zuctovani DZLV castka je komplet zuctovana dle predpisu FV - vyskakuji');
                      Exit;
                    end;
                    mSumDZLVAmount := mSumDZLVAmount + mDZLVAmount;
                    if mSumDZLVAmount > mMaxAmount then begin
                      mDZLVAmount := mMaxAmount - (mSumDZLVAmount - mDZLVAmount);
                      OutputDebugString('zuctovani DZLV mohu zuctovat jen castecnou castku DZLV, prekrocila by predpis FV: ' + FloatToStr(mDZLVAmount));
                    end
                    else begin
                      OutputDebugString('zuctovani DZLV mohu zuctovat komplet castku radku DZLV: ' + FloatToStr(mDZLVAmount));
                    end;
                    mHeaderBO := mOS.CreateObject(Class_IssuedInvoice);
                    try
                      mHeaderBO.Load(AFV_HeaderBO.OID, nil); // znovunecteni FV kvuli osSaving
                      // pripravim si vstupni parametry pro ImportMana
                      mInputParams := TNxParameters.Create;
                      try
                        OutputDebugString('zuctovani DZLV do nove FV Nastavuji input params importmanageru');
                        mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                        mParam.AsString := AFV_HeaderBO.GetFieldValueAsString('DocQueue_ID');
                        OutputDebugString('mDZLVImportList.Text neni list: ' + mDZLV_OID);
                        OutputDebugString('DepositAmounts mDZLVAmount: ' + FloatToStr(mDZLVAmount));
                        mParam := mInputParams.GetOrCreateParam(dtString, 'DepositAmounts');
                        mParam.AsString := FloatToStr(mDZLVAmount);
                        mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedRows');
                        mParam.AsString := mRowOID;
                        mImportMan := NxCreateDocumentImportManager(mOS, Class_VATIssuedDepositInvoice, Class_IssuedInvoice);
                        try
                          //mImportMan.AddInputDocuments(mDZLVImportList); nefunguje... takze po jednom..
                          mImportMan.AddInputDocument(mDZLV_OID);
                          mImportMan.OutputDocument := mHeaderBO; // opravuji existujici FV
                          mImportMan.LoadParams(mInputParams);
                          mImportMan.Execute;
                          mImportMan.CheckOutputDocument;
                          OutputDebugString('Zuctovani DZLV do FV Ukladani FV pomoci ImportMana - start');
                          mImportMan.OutputDocument.Save;
                          OutputDebugString('Zuctovani DZLV do FV Ukladani FV pomoci ImportMana - ulozeno ok');
                        finally
                          mImportMan.Free;
                        end;
                      finally
                        mInputParams.Free;
                      end;
                    finally
                      mHeaderBO.Free;
                    end;
                    mDataset.Next;
                  end;
                end;
              finally
                mDataset.Free;
              end;
            end;
          end;
        end
        else begin
          OutputDebugString('UsageAllDeposit - resim zuctovani ZLV');
          mIssuedDepositInvoice := mOS.CreateObject(Class_IssuedDepositInvoice);
          try
            mIssuedDepositInvoice.Load(mZLV_OID, nil);
            mIssuedInvoice := mOS.CreateObject(Class_IssuedInvoice);
            try
              mIssuedInvoice.Load(AFV_HeaderBO.OID, nil);
              if mIssuedDepositInvoice.GetFieldValueAsFloat('Amount') - mIssuedDepositInvoice.GetFieldValueAsFloat('UsedAmount') > 0 then begin
                mIssuedDepositUsage := NxCreateDepositUsage(mIssuedDepositInvoice, mIssuedInvoice);
                try
                 if mIssuedInvoice.GetFieldValueAsFloat('Amount')<(mIssuedDepositInvoice.GetFieldValueAsFloat('Amount') - mIssuedDepositInvoice.GetFieldValueAsFloat('UsedAmount')) then begin
                  mIssuedDepositUsage.SetFieldValueAsFloat('LocalAmount', mIssuedInvoice.GetFieldValueAsFloat('LocalAmount'));
                  mIssuedDepositUsage.SetFieldValueAsFloat('Amount', mIssuedInvoice.GetFieldValueAsFloat('Amount'));
                  mIssuedDepositUsage.Save;
                  OutputDebugString('UsageAllDeposit - zuctovani ZLV ulozeno');
                 end else begin
                  mIssuedDepositUsage.SetFieldValueAsFloat('LocalAmount', mIssuedDepositInvoice.GetFieldValueAsFloat('LocalAmount') - mIssuedDepositInvoice.GetFieldValueAsFloat('LocalUsedAmount'));
                  mIssuedDepositUsage.SetFieldValueAsFloat('Amount', mIssuedDepositInvoice.GetFieldValueAsFloat('Amount') - mIssuedDepositInvoice.GetFieldValueAsFloat('UsedAmount'));
                  mIssuedDepositUsage.Save;
                 end;
                finally
                  mIssuedDepositUsage.Free;
                end;
              end
              else
                OutputDebugString('UsageAllDeposit - ZLV nelze zucotvat, je uz plne cerpany');
            finally
              mIssuedInvoice.Free;
            end;
          finally
            mIssuedDepositInvoice.Free;
          end;
        end;
      end;
    finally
      mZLV_List.Free;
      mDZLV_List.Free;
    end;
  end;
end;

function GetFirstFloatRecordFromSQL(AOS: TNxCustomObjectSpace; ASQL: String): Extended;
var
  mDataset: TMemoryDataset;
begin
  Result := 0;
  mDataset := TMemoryDataset.Create(nil);
  try
    AOS.SQLSelect2(ASQL, mDataset);
    if mDataset.Active then begin
      mDataset.First;
      Result := mDataset.FieldList.Fields[0].AsFloat;
    end;
  finally
    mDataset.Free;
  end;
end;

procedure SendInternalMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ABCC:String; ASubject:String;
        ABody:String; AAtachement:String; AFirm_ID:String; ADivision_ID:String; ABusOrder_ID:String; AReplyTo:string; aII_ID:string;);
Var
  mMailBO:TNxCustomBusinessObject;
  mMRecipients:TNxCustomBusinessMonikerCollection;
  mMailRecipient,mUserXLink:TNxCustomBusinessObject;
begin
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('EmailAccount_ID','2020000101');
     mMailBO.SetFieldValueAsString('Subject',ASubject);
     mMailbo.SetFieldValueAsInteger('SentState',1);
     mMailBO.SetFieldValueAsInteger('BodySavedAs',1);
     mMailBO.SetFieldValueAsString('Body',ABody);
     mMailBO.SetFieldValueAsString('Firm_ID',AFirm_ID);
     mMailBO.SetFieldValueAsString('Division_ID',ADivision_ID);
     mMailBO.SetFieldValueAsString('BusOrder_ID',ABusOrder_ID);
     mMailBO.SetFieldValueAsString('ReplyTo',AReplyTo);
     mMRecipients:=mMailBO.GetCollectionMonikerForFieldCode(mMailBO.GetFieldCode('Recipients'));

     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ATo);
     mMailRecipient.SetFieldValueAsInteger('EmailType',0);
     if not(acc='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ACC);
     mMailRecipient.SetFieldValueAsInteger('EmailType',1);
     end;
     if not(ABCC='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ABCC);
     mMailRecipient.SetFieldValueAsInteger('EmailType',2);
     end;
     if not(AAtachement='') then begin
      if FileExists(AAtachement) then TNxEmailSent(mMailBO).AttachFile(AAtachement);

     end;




     mMailBO.Save;
     try
                              mUserXLink := aOS.CreateObject(Class_UserXLink);
                              mUserXLink.New;
                              mUserXLink.Prefill;
                              mUserXLink.SetFieldValueAsString('SourceCLSID', Class_EmailSent);
                              mUserXLink.SetFieldValueAsString('Source_ID', mMailBO.OID);
                              mUserXLink.SetFieldValueAsString('DestinationCLSID', Class_IssuedInvoice);
                              mUserXLink.SetFieldValueAsString('Destination_ID', aII_ID);
                              mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
                              mUserXLink.SetFieldValueAsString('Description', ASubject);
                              mUserXLink.Save;
                              mUserXLink.free;
     except

     end;
     mMailBO.free;

  end;
end;

begin
end.