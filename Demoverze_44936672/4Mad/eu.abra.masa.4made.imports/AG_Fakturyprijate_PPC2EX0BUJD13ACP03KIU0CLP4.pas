uses '.fce';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import z XML';
  mAction.Hint := 'XML';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportXMLInvoices;
end;

procedure ImportXMLInvoices(Sender: TComponent);
var
  mSite: TSiteForm;
  mOS:TNxCustomObjectSpace;
  mXML, currNode, EntryNode, tmpNode: Variant;
  AttachNodes, AttachNode: Variant;
  mAttachName, mBase64, mAttachID: string;
  mOpenDlg: TOpenDialog;
  mCount, i, j: integer;
  mBO, mRowBO, mDocBO, mRelBO, mDocContent, mRIEIDBO, mDocEIDBO :TNxCustomBusinessObject;
  mFlexiID, mTypDokladu, mFirmaCode, mFirmaName, mFirmaICO, mFirmaDIC, mFirmaStreet, mFirmaCity, mFirmaPostcode:string;
  mDivisionCode, mDivision_ID, mFirmCountry, mFirmCountryNyme, mDokladKod, mCisloDosle, mVarSymbol:string;
  mDatVystaveni, mDatSplatnosti, mDatPlneni, mDatUhrady, mCurrencyCode, mPopis:string;
  mKurz, mKurzVztah, msumZklSnizMen, msumZklSniz2Men, msumZklZaklMen, msumOsvMen:Extended;
  msumZklSniz, msumZklSniz2, msumZklZakl, msumOsv, mjuhSumMen, mjuhSum:Extended;
  mFirm_ID, mCurrency_ID, mBusOrder_ID, mPeriod_ID, mBusOrderCode, mStorno, mInvoice_ID, mDocument_ID, mRelation_ID, mFlexiVarSymbol, mFlags:string;
  mDocContents, mInvoiceEIDS, mDocEIDS, mRows:TNxCustomBusinessMonikerCollection;
  msumDphZaklMen, msumDphSnizMen, msumDphSniz2Men, msumDphZakl, msumDphSniz, msumDphSniz2, msumCelkZaklMen, msumCelkemMen:Extended;
  msumCelkSnizMen, msumCelkSniz2Men:Extended;
begin
  mSite := TComponent(Sender).Site;
  mOS:=msite.BaseObjectSpace;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    mOpenDlg.Title := 'Import z XML';
    mOpenDlg.Filter := 'Soubory s daty (*.xml)|*.xml';
    if mOpenDlg.Execute then begin
      mXML := CreateOleObject('Msxml2.DOMDocument.6.0');
      mXML.async := false;
      mXML.resolveExternals := false;
      mXML.validateOnParse := false;

      if mXML.load(mOpenDlg.FileName) then begin
        EntryNode := mXML.documentElement.selectNodes('faktura-prijata');

        if not VarIsNull(EntryNode) then
          mCount := min(100000000, EntryNode.Length)
        else
          mCount := 0;
        try
        WaitWin.StartProgress('Čekejte, prosím ...', '', mCount);
        for i := 0 to mCount - 1 do begin
          currNode := EntryNode.Item(i);
          mFlexiID:='';
          mTypDokladu:='';
          mFirmaCode:='';
          mFirmaName:='';
          mFirmaICO:='';
          mFirmaDIC:='';
          mFirmaStreet:='';
          mFirmaCity:='';
          mFirmaPostcode:='';
          mDivisionCode:='';
          mFirmCountry:='';
          mDokladKod:='';
          mCisloDosle:='';
          mVarSymbol:='';
          mDatVystaveni:='';
          mDatSplatnosti:='';
          mDatPlneni:='';
          mDatUhrady:='';
          mCurrencyCode:='';
          mPopis:='';
          mFirm_ID:='';
          mStorno:='';
          mBusOrderCode:='';
          mBusOrder_ID:='';
          mFlexiVarSymbol:='';
          mFlags:='';
          try mStorno:=currNode.selectSingleNode('storno').text; except end;
           if mStorno='false' then begin
              try mKurz:=NxIBStrToFloat(currNode.selectSingleNode('kurz').text); except end;
              try mKurzVztah:=NxIBStrToFloat(currNode.selectSingleNode('kurzMnozstvi').text); except end;
              try msumZklSnizMen:=NxIBStrToFloat(currNode.selectSingleNode('sumZklSnizMen').text); except end;
              try msumZklSniz2Men:=NxIBStrToFloat(currNode.selectSingleNode('sumZklSniz2Men').text); except end;
              try msumZklZaklMen:=NxIBStrToFloat(currNode.selectSingleNode('sumZklZaklMen').text); except end;
              try msumCelkSnizMen:=NxIBStrToFloat(currNode.selectSingleNode('sumCelkSnizMen').text); except end;
              try msumCelkSniz2Men:=NxIBStrToFloat(currNode.selectSingleNode('sumCelkSniz2Men').Text); except end;
              try msumCelkZaklMen:=NxIBStrToFloat(currNode.selectSingleNode('sumCelkZaklMen').text); except end;
              try msumCelkemMen:=NxIBStrToFloat(currNode.selectSingleNode('sumCelkemMen').Text); except end;
              try msumOsvMen:=NxIBStrToFloat(currNode.selectSingleNode('sumOsvMen').text); except end;
              try msumZklSniz:=NxIBStrToFloat(currNode.selectSingleNode('sumZklSniz').text); except end;
              try msumZklSniz2:=NxIBStrToFloat(currNode.selectSingleNode('sumZklSniz2').text); except end;
              try msumZklZakl:=NxIBStrToFloat(currNode.selectSingleNode('sumZklZakl').text); except end;
              try msumOsv:=NxIBStrToFloat(currNode.selectSingleNode('sumOsv').text); except end;
              try mjuhSum:=NxIBStrToFloat(currNode.selectSingleNode('juhSum').text); except end;
              try mjuhSumMen:=NxIBStrToFloat(currNode.selectSingleNode('juhSumMen').text); except end;
              try msumDphZaklMen:=NxIBStrToFloat(currNode.selectSingleNode('sumDphZaklMen').text); except end;
              try msumDphSnizMen:=NxIBStrToFloat(currNode.selectSingleNode('sumDphSnizMen').text); except end;
              try msumDphSniz2Men:=NxIBStrToFloat(currNode.selectSingleNode('sumDphSniz2Men').text); except end;
              try msumDphZakl:=NxIBStrToFloat(currNode.selectSingleNode('sumDphZakl').text); except end;
              try msumDphSniz:=NxIBStrToFloat(currNode.selectSingleNode('sumDphSniz').text); except end;
              try msumDphSniz2:=NxIBStrToFloat(currNode.selectSingleNode('sumDphSniz2').text); except end;
              try mFlexiID := currNode.selectSingleNode('id').text; except end;
              try mPopis := currNode.selectSingleNode('popis').text; except end;
              try mDokladKod := currNode.selectSingleNode('kod').text; except end;
              try mCisloDosle := currNode.selectSingleNode('cisDosle').text; except end;
              try mVarSymbol := currNode.selectSingleNode('varSym').text; except end;
              try mFlexiVarSymbol := currNode.selectSingleNode('varSym').text; except end;
              try mTypDokladu := currNode.selectSingleNode('typDokl').text; except end;
              try mFirmaName := currNode.selectSingleNode('nazFirmy').text; except end;
              try mFirmaICO := currNode.selectSingleNode('ic').text; except end;
              try mFirmaDIC := currNode.selectSingleNode('dic').text; except end;
              try mFirmaStreet := currNode.selectSingleNode('ulice').text; except end;
              try mFirmaCity := currNode.selectSingleNode('mesto').text; except end;
              try mDatVystaveni := currNode.selectSingleNode('datVyst').text; except end;
              try mDatSplatnosti := currNode.selectSingleNode('datSplat').text; except end;
              try mDatPlneni := currNode.selectSingleNode('duzpUcto').text; except end;
              try mDatUhrady := currNode.selectSingleNode('datUhr').text; except end;
              try mFlags := currNode.selectSingleNode('stitky').text; except end;
              try
                mCurrencyCode := currNode.selectSingleNode('mena').text;
                if Pos(':', mCurrencyCode) > 0 then
                  mCurrencyCode := Copy(mCurrencyCode, Pos(':', mCurrencyCode) + 1, Length(mCurrencyCode));
              except
                mCurrencyCode := '';
              end;
              try
                mDivisionCode := currNode.selectSingleNode('stredisko').text;
                if Pos(':', mDivisionCode) > 0 then
                  mDivisionCode := Copy(mDivisionCode, Pos(':', mDivisionCode) + 1, Length(mDivisionCode));
              except
                mDivisionCode := '';
              end;
              try
                mBusOrderCode := currNode.selectSingleNode('stredisko').text;
                if Pos(':', mBusOrderCode) > 0 then
                  mBusOrderCode := Copy(mBusOrderCode, Pos(':', mBusOrderCode) + 1, Length(mBusOrderCode));
              except
                mBusOrderCode := '';
              end;
              try
                mFirmaCode := currNode.selectSingleNode('firma').text;
                if Pos(':', mFirmaCode) > 0 then
                  mFirmaCode := Copy(mFirmaCode, Pos(':', mFirmaCode) + 1, Length(mFirmaCode));
              except
                mFirmaCode := '';
              end;
              try
                mFirmCountry := currNode.selectSingleNode('stat').text;
                if Pos(':', mFirmCountry) > 0 then
                  mFirmCountry := Copy(mFirmCountry, Pos(':', mFirmCountry) + 1, Length(mFirmCountry));
              except
                mFirmCountry := '';
              end;
              try mFirmCountryNyme:=currNode.selectSingleNode('stat').getAttribute('showAs'); except end;
              case mDivisionCode of
               'C': mDivision_ID:='1000000101';
               'E': mDivision_ID:='2000000101';
               'PŘEPRODEJ': mDivision_ID:='3000000101';
               'VÝROBA OVA': mDivision_ID:='4000000101';
               'VÝROBA SVIT': mDivision_ID:='5000000101';
              end;
              mFirm_ID:='';
              if not(NxIsBlank(mFirmaCode)) then
               mFirm_ID:=mOS.SQLSelectFirstAsString('Select id from firms where hidden=''N'' and code='+QuotedStr(mFirmaCode),'');
              if NxIsEmptyOID(mFirm_ID) then begin
                mFirm_ID:=GetOrCreateFirm(mOS, mFirmaName, mFirmaICO, mFirmaDIC, mFirmaStreet, mFirmaCity,mFirmaPostcode, mFirmCountry, mFirmCountryNyme);
              end;
              //NxShowSimpleMessage(IntToStr(i)+NxCrlF+'Firm_ID: '+mFirm_ID+NxCrlf+'Select '+'Select id from firms where hidden=''N'' and code='+QuotedStr(mFirmaCode)+NxCrLf+
              // mFirmaName+NxCrLf+ mFirmaICO+NxCrLf+ mFirmaDIC+NxCrLf+ mFirmaStreet+NxCrLf+ mFirmaCity+NxCrLf+mFirmaPostcode+NxCrLf+ mFirmCountry+NxCrLf+ mFirmCountryNyme,mSite);
              mCurrency_ID:=mOS.SQLSelectFirstAsString('Select id from currencies where code='+QuotedStr(mCurrencyCode),'');
              mBusOrder_ID:=mOS.SQLSelectFirstAsString('Select id from busorders where hidden=''N'' and code='+QuotedStr(mBusOrderCode),'');
              mInvoice_ID:=mOS.SQLSelectFirstAsString('Select RI.id from ReceivedInvoices RI join ReceivedInvoiceeids RIids on RI.id=RIids.parent_id where RIids.ExternalID='+QuotedStr(mFlexiID),'');
              mBO:=mOS.CreateObject(Class_ReceivedInvoice);
              if NxIsEmptyOID(mInvoice_ID) then begin
               try
                mBO.New;
                mBO.Prefill;
                mBO.SetFieldValueAsString('DocQueue_ID','A300000101');
                mBO.SetFieldValueAsString('Firm_ID', mFirm_ID);
                mBO.SetFieldValueAsBoolean('VATDocument',true);
                mBO.SetFieldValueAsString('Period_ID', GetPeriod(mOS,AnsiLeftStr(mDatVystaveni,4)));
                mBO.SetFieldValueAsDateTime('DocDate$Date',ParseISODate(mDatVystaveni));
                mBO.SetFieldValueAsDateTime('DueDate$Date',ParseISODate(mDatSplatnosti));
                if not(NxIsBlank(mDatPlneni)) then begin
                 mBO.SetFieldValueAsDateTime('VATDate$Date',ParseISODate(mDatPlneni));
                 mBO.SetFieldValueAsString('Period_ID', GetPeriod(mOS,AnsiLeftStr(mDatPlneni,4)));
                end;
                mBO.SetFieldValueAsString('VarSymbol', AnsiLeftStr(StripOnlyNumbers(mVarSymbol),10));
                mBO.SetFieldValueAsString('X_FlexiVarSymbol', mFlexiVarSymbol);
                mBO.SetFieldValueAsString('Description', mDokladKod);
                mBO.SetFieldValueAsString('X_Flags', mFlags);
                mBO.SetFieldValueAsString('ExternalNumber', mCisloDosle);
                if mKurz>0 then begin
                  mBO.SetFieldValueAsString('Currency_ID', mCurrency_ID);
                  mBO.SetFieldValueAsFloat('CurrRate', mKurz);
                  mBO.SetFieldValueAsFloat('RefCurrRate', mKurzVztah);
                end;
                mInvoiceEIDS:=mBO.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('ExternalIDs'));
                mRIEIDBO:=mInvoiceEIDS.AddNewObject;
                mRIEIDBO.Prefill;
                mRIEIDBO.SetFieldValueAsString('ExternalID', mFlexiID);
                mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
                if mKurz=0 then begin
                    if not(msumOsv=0) then begin
                     mRowBO:=mRows.AddNewObject;
                     mRowBO.prefill;
                     mRowBo.SetFieldValueAsString('VatRate_ID','00000X0000');
                     mRowBo.SetFieldValueAsFloat('TAmountWithoutVAT', msumOsv);
                     mRowBO.SetFieldValueAsString('Text', AnsiLeftStr(mPopis,160));
                     mRowBO.SetFieldValueAsString('Division_ID', mDivision_ID);
                     mRowBO.SetFieldValueAsString('BusOrder_ID', mBusOrder_ID);
                    end;
                    if not(msumZklSniz=0) then begin
                     mRowBO:=mRows.AddNewObject;
                     mRowBO.prefill;
                     mRowBo.SetFieldValueAsString('VatRate_ID','01500X0000');
                     mRowBo.SetFieldValueAsFloat('TAmountWithoutVAT', msumZklSniz);
                     mRowBO.SetFieldValueAsFloat('VATTAmount',msumDphSniz);
                     mRowBO.SetFieldValueAsString('Text', AnsiLeftStr(mPopis,160));
                     mRowBO.SetFieldValueAsString('Division_ID', mDivision_ID);
                     mRowBO.SetFieldValueAsString('BusOrder_ID', mBusOrder_ID);
                    end;
                    if not(msumZklSniz2=0) then begin
                     mRowBO:=mRows.AddNewObject;
                     mRowBO.prefill;
                     mRowBo.SetFieldValueAsString('VatRate_ID','01000X0000');
                     mRowBo.SetFieldValueAsFloat('TAmountWithoutVAT', msumZklSniz2);
                     mRowBO.SetFieldValueAsFloat('VATTAmount',msumDphSniz2);
                     mRowBO.SetFieldValueAsString('Text', AnsiLeftStr(mPopis,160));
                     mRowBO.SetFieldValueAsString('Division_ID', mDivision_ID);
                     mRowBO.SetFieldValueAsString('BusOrder_ID', mBusOrder_ID);
                    end;
                    if not(msumZklZakl=0) then begin
                     mRowBO:=mRows.AddNewObject;
                     mRowBO.prefill;
                     mRowBo.SetFieldValueAsString('VatRate_ID','02100X0000');
                     mRowBo.SetFieldValueAsFloat('TAmountWithoutVAT', msumZklZakl);
                     mRowBO.SetFieldValueAsFloat('VATTAmount',msumDphZakl);
                     mRowBO.SetFieldValueAsString('Text', AnsiLeftStr(mPopis,160));
                     mRowBO.SetFieldValueAsString('Division_ID', mDivision_ID);
                     mRowBO.SetFieldValueAsString('BusOrder_ID', mBusOrder_ID);
                    end;
                end;
                  if mKurz>0 then begin
                   if (msumCelkSnizMen+msumCelkSniz2Men+msumCelkZaklMen)=msumCelkemMen then begin
                    if not(msumOsvMen=0) then begin
                     mRowBO:=mRows.AddNewObject;
                     mRowBO.prefill;
                     mRowBo.SetFieldValueAsString('VatRate_ID','00000X0000');
                     mRowBo.SetFieldValueAsFloat('TAmountWithoutVAT', msumOsvMen);
                     mRowBO.SetFieldValueAsString('Text', AnsiLeftStr(mPopis,160));
                     mRowBO.SetFieldValueAsString('Division_ID', mDivision_ID);
                     mRowBO.SetFieldValueAsString('BusOrder_ID', mBusOrder_ID);
                    end;
                    if not(msumZklSnizMen=0) then begin
                     mRowBO:=mRows.AddNewObject;
                     mRowBO.prefill;
                     mRowBo.SetFieldValueAsString('VatRate_ID','01500X0000');
                     mRowBo.SetFieldValueAsFloat('TAmountWithoutVAT', msumZklSnizMen);
                     mRowBO.SetFieldValueAsFloat('VATTAmount',msumDphSnizMen);
                     mRowBO.SetFieldValueAsString('Text', AnsiLeftStr(mPopis,160));
                     mRowBO.SetFieldValueAsString('Division_ID', mDivision_ID);
                     mRowBO.SetFieldValueAsString('BusOrder_ID', mBusOrder_ID);
                    end;
                    if not(msumZklSniz2Men=0) then begin
                     mRowBO:=mRows.AddNewObject;
                     mRowBO.prefill;
                     mRowBo.SetFieldValueAsString('VatRate_ID','01000X0000');
                     mRowBo.SetFieldValueAsFloat('TAmountWithoutVAT', msumZklSniz2Men);
                     mRowBO.SetFieldValueAsFloat('VATTAmount',msumDphSniz2Men);
                     mRowBO.SetFieldValueAsString('Text', AnsiLeftStr(mPopis,160));
                     mRowBO.SetFieldValueAsString('Division_ID', mDivision_ID);
                     mRowBO.SetFieldValueAsString('BusOrder_ID', mBusOrder_ID);
                    end;
                    if not(msumZklZaklMen=0) then begin
                     mRowBO:=mRows.AddNewObject;
                     mRowBO.prefill;
                     mRowBo.SetFieldValueAsString('VatRate_ID','02100X0000');
                     mRowBo.SetFieldValueAsFloat('TAmountWithoutVAT', msumZklZaklMen);
                     mRowBO.SetFieldValueAsFloat('VATTAmount',msumDphZaklMen);
                     mRowBO.SetFieldValueAsString('Text', AnsiLeftStr(mPopis,160));
                     mRowBO.SetFieldValueAsString('Division_ID', mDivision_ID);
                     mRowBO.SetFieldValueAsString('BusOrder_ID', mBusOrder_ID);
                    end;
                   end else begin
                     mRowBO:=mRows.AddNewObject;
                     mRowBO.prefill;
                     mRowBo.SetFieldValueAsString('VatRate_ID','00000X0000');
                     mRowBo.SetFieldValueAsFloat('TAmountWithoutVAT', msumCelkemMen);
                     mRowBO.SetFieldValueAsString('Text', AnsiLeftStr(mPopis,160));
                     mRowBO.SetFieldValueAsString('Division_ID', mDivision_ID);
                     mRowBO.SetFieldValueAsString('BusOrder_ID', mBusOrder_ID);
                   end;
                end;
                mBO.SetFieldValueAsString('InternalText', mPopis);
                mBO.Save;
                if not(NxIsBlank(mDatUhrady)) then begin
                  CheckOrCreatePayment(mOS, mBO, mDatUhrady, mjuhSum, mjuhSumMen, mDivision_ID);
                end;
               except
                NxShowSimpleMessage(mDokladKod+NxCrLf+nxCrLf+ExceptionMessage,msite);
                WaitWin.Stop;
                exit;
               end;
              end else begin
                mBO.load(mInvoice_ID,nil);
                if not(NxIsBlank(mDatUhrady)) then begin
                  CheckOrCreatePayment(mOS, mBO, mDatUhrady, mjuhSum, mjuhSumMen, mDivision_ID);
                end;
              end;
              AttachNodes := currNode.selectNodes('prilohy/priloha');
              for j := 0 to AttachNodes.Length - 1 do begin
                AttachNode := AttachNodes.Item(j);
                mAttachName := '';
                mAttachID := '';
                mBase64 := '';
                try mAttachID := AttachNode.selectSingleNode('id').text; except end;
                try mAttachName := AttachNode.selectSingleNode('nazSoub').text; except end;
                try mBase64 := AttachNode.selectSingleNode('content').text; except end;
                mDocBO:=mOS.CreateObject(Class_Document);
                mDocument_ID:=mOS.SQLSelectFirstAsString('Select d.id from documents d join DOCUMENTEIDS dids on d.id=dids.parent_id where dids.ExternalID='+QuotedStr(mAttachID),'');
                try
                 if NxIsEmptyOID(mDocument_ID) then begin
                  mDocBO.new;
                  mDocBO.Prefill;
                  mDocBO.SetFieldValueAsString('DocQueue_ID','E200000101');
                  mDocBo.SetFieldValueAsString('Category_ID','5000000000');
                  mDocBo.SetFieldValueAsString('Period_ID', GetPeriod(mOS,AnsiLeftStr(mDatVystaveni,4)));
                  mDocBo.SetFieldValueAsDateTime('DocDate$Date',ParseISODate(mDatVystaveni));
                  if NxIsEmptyOID(mBO.GetFieldValueAsString('Firm_ID')) then mDocBO.SetFieldValueAsString('Firm_ID','AAA1000000') else
                    mdocBo.SetFieldValueAsString('Firm_ID',mBO.GetFieldValueAsString('Firm_ID'));
                  mdocBo.SetFieldValueAsString('Division_ID',mDivision_ID);
                  mdocBo.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
                  mDocEIDS:=mDocBO.GetLoadedCollectionMonikerForFieldCode(mDocBO.GetFieldCode('ExternalIDs'));
                  mDocEIDBO:=mDocEIDS.AddNewObject;
                  mDocEIDBO.Prefill;
                  mDocEIDBO.SetFieldValueAsString('ExternalID', mAttachID);
                  mDocContents:= mDocBO.GetLoadedCollectionMonikerForFieldCode(mDocBO.GetFieldCode('Contents'));
                  mDocContent:= mDocContents.AddNewObject;
                  mDocContent.SetFieldValueAsString('FileName',mAttachName);
                  mDocContent.SetFieldValueAsBytes('DataAsBytes', DecodeBase64(mBase64));
                  mDocContent.SetFieldValueAsBoolean('ExternalFile',False);
                  mDocBO.SetFieldValueAsString('Description',AnsiLeftStr(mDocContent.GetFieldValueAsString('FileName'),40));
                  mDocBO.save;
                  mRelBO:=mOS.CreateObject(Class_Relation);
                  mRelBO.New;
                  mrelbo.Prefill;
                  mRelBO.SetFieldValueAsString('LeftSide_ID',mBO.OID);
                  mrelbo.SetFieldValueAsString('RightSide_ID',mDocBO.OID);
                  mrelbo.SetFieldValueAsInteger('Rel_Def', 601);
                  mrelbo.save;
                  mrelbo.free;
                 end else begin
                   mRelation_ID:=mOS.SQLSelectFirstAsString('Select id from relations where rel_def=601 and leftside_id='+
                                                             QuotedStr(mBO.OID)+' and rightside_id='+QuotedStr(mDocument_ID),'');
                   if NxIsEmptyOID(mRelation_ID) then begin
                      mRelBO:=mOS.CreateObject(Class_Relation);
                      mRelBO.New;
                      mrelbo.Prefill;
                      mRelBO.SetFieldValueAsString('LeftSide_ID',mBO.OID);
                      mrelbo.SetFieldValueAsString('RightSide_ID',mDocument_ID);
                      mrelbo.SetFieldValueAsInteger('Rel_Def', 601);
                      mrelbo.save;
                      mrelbo.free;
                   end;
                 end;
                finally
                  mDocBO.Free;
                end;
              end;




              mBO.free;
           end;
          WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(mCount));
          WaitWin.StepIt;
        end;
        WaitWin.Stop;
       finally

       end;
      end;
    end;
  finally

  end;
end;

begin
end.