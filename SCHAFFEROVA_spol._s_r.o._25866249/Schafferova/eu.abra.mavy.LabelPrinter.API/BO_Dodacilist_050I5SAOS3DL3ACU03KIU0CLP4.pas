uses 'eu.abra.mavy.LabelPrinter.API.consts.consts', 'eu.abra.mavy.LabelPrinter.API.CreatePDM';
{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
  mInvoice_ID,mSQLResult,mOriginalValue, mReport_ID: string;
  mInvoiceBO: TNxCustomBusinessObject ;
  mContext: TNxContext;
  mIDs,mQueryList, mSelectedDL: TStringList;
  mImportMan:TNxDocumentImportManager;
  mInputParams:TNxParameters;
  mParam:TNxParameter;
  mOrder_ID:string;
  mrows:TNxCustomBusinessMonikerCollection;
begin
  mInvoice_ID:= '';
  mSQLResult:= '';
  mIDS:= TStringList.Create;
  Self.GetOriginalValue('PMState_ID',mOriginalValue);
  mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
  try
    if (mrows.count>0) and not (mOriginalValue = Self.GetFieldValueAsString('PMState_ID')) and (Self.GetFieldValueAsString('DocQueue_ID') = 'GFI0000101') and (Self.GetFieldValueAsString('PMState_ID') = 'SDDEF00000') then begin
        mInvoice_ID:= SQLSingleSelect(Self.ObjectSpace, 'SELECT Distinct(Parent_ID) FROM IssuedInvoices2 WHERE Provide_ID = '+QuotedStr(Self.OID));
         if NxIsEmptyOID(mInvoice_ID) then begin
          mContext:= NxCreateContext(Self.ObjectSpace);
          mIDs.Add(Self.OID);
          mReport_ID:= Self.GetFieldValueAsString('Firm_ID.U_BoDForm_ID');
          if NxIsEmptyOID(mReport_ID) then mReport_ID:= '3YF0000101';
          cFxReportManager.PrintByIDs(mContext, mIDs, 'AXKLCWDG3SM4B1EKN33QK3JL3W', mReport_ID, rtoPrint,pekPDF, 'SKLADOSTRAVA', '', 2);
          mIDS.Clear;
         end else begin
          mInvoiceBO:= Self.ObjectSpace.CreateObject(Class_IssuedInvoice);
          mInvoiceBO.Load(mInvoice_ID,nil);
          //tisk
          mContext:= NxCreateContext(Self.ObjectSpace);
          mIDs.Add(mInvoiceBO.OID);
          mReport_ID:= mInvoiceBO.GetFieldValueAsString('Firm_ID.U_InvoiceForm_ID');
          if NxIsEmptyOID(mReport_ID) then mReport_ID:= '7YH0000101';
          cFxReportManager.PrintByIDs(mContext, mIDs, 'CJHCZ2MFQQUO54TGT0O25ALZ5K', mReport_ID, rtoPrint,pekPDF, 'SKLADOSTRAVA', '', 2);
          mIDs.Clear;
          mInvoiceBO.Free;
         end;
    end;
    if (mrows.count>0) and  not (mOriginalValue = Self.GetFieldValueAsString('PMState_ID')) and ((Self.GetFieldValueAsString('DocQueue_ID') = 'CFE0000101')) and
     (Self.GetFieldValueAsString('PMState_ID') = 'SDDEF00000') then begin
     //tvorba faktury do řady FVL pokud je možno
     //
       if self.GetFieldValueAsBoolean('X_AutoInvoice') then begin
                      //automaticky přitáhnout dodací listy které nemají zatrženo X_ignore

                      mOrder_ID:='';
                      mQueryList:=TStringList.Create;
                      Self.ObjectSpace.SQLSelect('SELECT Provide_ID FROM StoreDocuments2 WHERE Parent_ID = '+QuotedStr(self.OID)+' AND Provide_ID IS NOT NULL',mQueryList);
                      if mQueryList.count>0 then mOrder_ID:=mQueryList.strings[0];
                      mInputParams := TNxParameters.Create;
                      mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                      mParam.AsString := 'G400000102';
                      if not(NxIsEmptyOID(mOrder_ID)) then begin
                       mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
                       mParam.AsString := mOrder_ID;
                      end else begin
                       mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
                       mParam.AsString := self.OID;
                      end;
                      mSelectedDL:=TStringList.Create;
                      self.ObjectSpace.SQLSelect(format('SELECT A.ID FROM StoreDocuments A '+
                                                        'JOIN Firms F ON F.ID=A.Firm_ID '+
                                                        'LEFT JOIN SYS$StoreDocuments3 SD3 ON SD3.StoreDocument_ID=A.ID '+
                                                        'WHERE a.pmstate_id='+Quotedstr('SDDEF00000')+' and (A.DocQueue_ID IN ('+QuotedStr('L500000102')+','+QuotedStr('CFE0000101')+') ) and A.X_IGNORE='+QuotedStr('N')+' and A.DocumentType='+Quotedstr('21')+' AND ((F.ID=''%s'' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID=''%s'')) ) '+
                                                        ' AND ((('+Quotedstr('A')+' = '+Quotedstr('A')+') AND ((A.Finished = '+Quotedstr('N')+
                                                        ') AND (A.IsAvailableForDelivery = '+Quotedstr('A')+'))) OR '+
                                                        '(('+Quotedstr('A')+' = '+Quotedstr('N')+') AND ((A.Finished = '+Quotedstr('A')+') OR (A.IsAvailAbleForDelivery = '+Quotedstr('N')+'))) ) ) and not a.id=''%s'' and a.firmOffice_id=''%s'' ',
                                                        [self.GetFieldValueAsString('Firm_ID'),self.GetFieldValueAsString('Firm_ID'),self.OID,self.GetFieldValueAsString('FirmOffice_ID')]),mSelectedDL);

                        mImportMan:=NxCreateDocumentImportManager(self.ObjectSpace,Class_BillOfDelivery,Class_IssuedInvoice);
                        mSelectedDL.Add(self.OID);
                        if mSelectedDL.Count>0 then mImportMan.AddInputDocuments(mSelectedDL);
                        mImportMan.SelectedHeader:=mImportMan.InputHeaders(0);
                        //mImportMan.SelectedHeader:=Self;
                        mImportMan.LoadParams(mInputParams);
                        mImportMan.Execute;
                        mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', 'G400000102');
                        mImportMan.OutputDocument.SetFieldValueAsDateTime('VatDate$Date',date); //doplněno dne 28.2.2024
                        mImportMan.OutputDocument.SetFieldValueAsString('CreatedBy_ID',self.GetFieldValueAsString('Createdby_ID'));
                        mImportMan.OutputDocument.save;
                        UsageAllDeposit(mImportMan.OutputDocument);
                        mImportMan.free;
                      //end;

       end;

     //konec tvorby faktury
      mInvoice_ID:= SQLSingleSelect(Self.ObjectSpace, 'SELECT Distinct(Parent_ID) FROM IssuedInvoices2 WHERE Provide_ID = '+QuotedStr(Self.OID));
      if NxIsEmptyOID(mInvoice_ID) then begin
        mSQLResult := SQLSingleSelect(Self.ObjectSpace, 'select LeftSide_ID from Relations where Rel_Def = '+IntToStr(1438)+' and RightSide_ID = '+QuotedStr(Self.OID));
        if NxIsEmptyOID(mSQLResult) and Self.GetFieldValueAsBoolean('TransportationType_ID.X_LP_SendToLabelPrinter') then begin
          CreatePDMDoc(Self.ObjectSpace,Self,Self.CLSID, False,False);

            //tisk
          mContext:= NxCreateContext(Self.ObjectSpace);
          mIDs.Add(Self.OID);
          mReport_ID:= Self.GetFieldValueAsString('Firm_ID.U_BoDForm_ID');
          if NxIsEmptyOID(mReport_ID) then mReport_ID:= '3YF0000101';
          cFxReportManager.PrintByIDs(mContext, mIDs, 'AXKLCWDG3SM4B1EKN33QK3JL3W', mReport_ID, rtoPrint,pekPDF, 'SKLAD VÝDEJ', '', 2);
          mIDs.Clear;
          end;
      end
      else begin
        mSQLResult := SQLSingleSelect(Self.ObjectSpace, 'select LeftSide_ID from Relations where Rel_Def = '+IntToStr(1400)+' and RightSide_ID = '+QuotedStr(mInvoice_ID));
        if NxIsEmptyOID(mSQLResult) and Self.GetFieldValueAsBoolean('TransportationType_ID.X_LP_SendToLabelPrinter') then begin
          mInvoiceBO:= Self.ObjectSpace.CreateObject(Class_IssuedInvoice);
          mInvoiceBO.Load(mInvoice_ID,nil);
          CreatePDMDoc(Self.ObjectSpace,mInvoiceBO,'O3BDOKTWEFD13ACM03KIU0CLP4', False,False);

          //tisk
          mContext:= NxCreateContext(Self.ObjectSpace);
          mIDs.Add(mInvoiceBO.OID);
          mReport_ID:= mInvoiceBO.GetFieldValueAsString('Firm_ID.U_InvoiceForm_ID');
          if NxIsEmptyOID(mReport_ID) then mReport_ID:= '7YH0000101';
          cFxReportManager.PrintByIDs(mContext, mIDs, 'CJHCZ2MFQQUO54TGT0O25ALZ5K', mReport_ID, rtoPrint,pekPDF, 'SKLAD VÝDEJ', '', 2);
          mIDs.Clear;

          mInvoiceBO.Free;
        end;
      end;
    end;
  finally
    mIDs.Free;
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
                  mIssuedDepositUsage.SetFieldValueAsFloat('LocalAmount', mIssuedDepositInvoice.GetFieldValueAsFloat('LocalAmount') - mIssuedDepositInvoice.GetFieldValueAsFloat('LocalUsedAmount'));
                  mIssuedDepositUsage.SetFieldValueAsFloat('Amount', mIssuedDepositInvoice.GetFieldValueAsFloat('Amount') - mIssuedDepositInvoice.GetFieldValueAsFloat('UsedAmount'));
                  mIssuedDepositUsage.Save;
                  OutputDebugString('UsageAllDeposit - zuctovani ZLV ulozeno');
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

begin
end.