uses '.dlg';

procedure InitSite_Hook(Self: TSiteForm);

var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  //mAction.Name := 'Import dokladu';
  mAction.Caption := '+ Import ISDOC faktury';
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Category := 'tabDetail';
  mAction.Hint := 'Naimportuje Isdoc faktury dle parametrů';
  mAction.OnExecute := @ImportInvoice;
end;

procedure ImportInvoice(sender:TComponent);
var
 mSite:TSiteForm;
 mOpenDlg:TOpenDialog;
 mXMLHead:TNxScriptingXMLWrapper;
 mOS:TNxCustomObjectSpace;
 mControl: TControl;
 mDataset: TNxRowsObjectDataSet;
 mRow, mCurrBO: TNxCustomBusinessObject;
 i,j, mResult, mInputType:integer;
 mFirm_ID, mDocQueue_ID, mDivision_ID, mAccount_ID, mExpenseType_ID, mDescription, mVATRate_ID:String;
 mCompanyCache: TNxCompanyCache;
begin
 mSite:=TComponent(sender).DynSite;
 mCurrBO:=TDynSiteForm(mSite).CurrentObject;
 if not(TDynSiteForm(mSite).Edit) then begin
        NxShowSimpleMessage('Nejste ve stavu editace, řádky nepůjde vložit.',mSite);
        exit;
 end;
 mOS:=mSite.BaseObjectSpace;
 mOpenDlg := TOpenDialog.Create(Sender);
 mOpenDlg.Filter:='ISDOC faktury|*.isdoc';
 mOpenDlg.InitialDir:='\\sql02\AbraGen\DataExchange\FP-ISDOC\';
 mOpenDlg.Options :=[fdoFileMustExist];
 if mOpenDlg.Execute then begin
    try
     mXMLHead := TNxScriptingXMLWrapper.Create;
     mXMLHead.loadFromFile(mOpenDlg.FileName);
     mCompanyCache:=mSite.CompanyCache;
     if not(mXMLHead.getElementAsString('AccountingCustomerParty.Party.PartyIdentification.ID')=mCompanyCache.OrgIdentNumber) then begin
       NxShowSimpleMessage('Dokument není určen pro firmu '+mCompanyCache.CompanyName+'. Ukončuji.',mSite);
       exit;
     end;
     mDocQueue_ID:='';
     mAccount_ID:='';
     mDivision_ID:='';
     mExpenseType_ID:='';
     mDescription:='';
     mResult:=0;
     if GetDataForInvoice(mSite, mDocQueue_ID, mAccount_ID, mDivision_ID, mExpenseType_ID, mDescription, mResult, mInputType) then begin
       mControl:= mSite.FindChildControl('tabRows.grdRows');
       mDataset := TNxRowsObjectDataSet(TMultiGrid(mControl).DataSource.DataSet);
       mFirm_ID:=mOS.SQLSelectFirstAsString('Select id from firms where hidden=''N'' and firm_ID is null and '+
                                            'OrgIdentNumber='+QuotedStr(mXMLHead.getElementAsString('AccountingSupplierParty.Party.PartyIdentification.ID')),'');

       mCurrBO.SetFieldValueAsString('Firm_ID',mFirm_ID);
       mCurrBO.SetFieldValueAsString('DocQueue_ID',mDocQueue_ID);
       mCurrBO.SetFieldValueAsString('VarSymbol',mXMLHead.getElementAsString('PaymentMeans.Payment.Details.VariableSymbol'));
       mCurrBO.SetFieldValueAsString('ExternalNumber',mXMLHead.getElementAsString('ID'));
       mCurrBO.SetFieldValueAsDateTime('VATAdmitDate$Date',MyCompileDate(mXMLHead.getElementAsString('TaxPointDate')));
       mCurrBO.SetFieldValueAsDateTime('AccDate$Date',MyCompileDate(mXMLHead.getElementAsString('TaxPointDate')));
       mCurrBO.SetFieldValueAsDateTime('VATDate$Date',MyCompileDate(mXMLHead.getElementAsString('IssueDate')));
       mCurrBO.SetFieldValueAsDateTime('DueDate$Date',MyCompileDate(mXMLHead.getElementAsString('PaymentMeans.Payment.Details.PaymentDueDate')));
       mCurrBO.SetFieldValueAsFloat('RoundingAmount',NxIBStrToFloat(mXMLHead.getElementAsString('LegalMonetaryTotal.PayableRoundingAmount')));
       if mInputType=0 then begin
        for i:=0 to mXMLHead.getElementsCountInArray('InvoiceLines.InvoiceLine')-1 do begin
          mRow := mDataSet.CreateBusinessObject;
          mRow.Prefill;
          mVATRate_ID:=mOS.SQLSelectFirstAsString('Select id from vatrates where country_id=''00000CZ000'' and tariff='+
                       NxFloatToIBStr(mXMLHead.getElementAsFloat('InvoiceLines.InvoiceLine['+inttostr(i)+'].ClassifiedTaxCategory.Percent')),'');
          mRow.SetFieldValueAsString('VATRate_ID',mVatRate_ID);
          mRow.SetFieldValueAsFloat('TAmountWithoutVAT',NxIBStrToFloat(mXMLHead.getElementAsString('InvoiceLines.InvoiceLine['+inttostr(i)+'].LineExtensionAmount')));
          mRow.SetFieldValueAsString('Text',mXMLHead.getElementAsString('InvoiceLines.InvoiceLine['+inttostr(i)+'].Item.Description'));
          mrow.SetFieldValueAsString('Account_ID', mAccount_ID);
          mrow.SetFieldValueAsString('ExpenseType_ID', mExpenseType_ID);
          mrow.SetFieldValueAsString('Division_ID', mDivision_ID);
        end;
       end;

       if mInputType=1 then begin
        for i:=0 to mXMLHead.getElementsCountInArray('TaxTotal.TaxSubTotal')-1 do begin
          mRow := mDataSet.CreateBusinessObject;
          mRow.Prefill;
          mVATRate_ID:=mOS.SQLSelectFirstAsString('Select id from vatrates where country_id=''00000CZ000'' and tariff='+
                       NxFloatToIBStr(mXMLHead.getElementAsFloat('TaxTotal.TaxSubTotal['+inttostr(i)+'].TaxCategory.Percent')),'');
          mRow.SetFieldValueAsString('VATRate_ID',mVatRate_ID);
          mRow.SetFieldValueAsFloat('TAmountWithoutVAT',mXMLHead.getElementAsFloat('TaxTotal.TaxSubTotal['+inttostr(i)+'].TaxableAmount'));
          mRow.SetFieldValueAsString('Text',mDescription);
          mrow.SetFieldValueAsString('Account_ID', mAccount_ID);
          mrow.SetFieldValueAsString('ExpenseType_ID', mExpenseType_ID);
          mrow.SetFieldValueAsString('Division_ID', mDivision_ID);
        end;
       end;
       NxCopyFile(mOpenDlg.FileName,NxSearchReplace(mOpenDlg.FileName,'\\sql02\AbraGen\DataExchange\FP-ISDOC\','\\sql02\AbraGen\DataExchange\FP-ISDOC\Processed\',[srall]));
       DeleteFile(mOpenDlg.FileName);
       TDynSiteForm(mSite).ActiveDataSet.UpdateFields; //Aby se o změně dozvěděl hlavičkový dataset
       mDataset.RefreshAndRestoreLastSelectedItem;
       mDataSet.EnableControls;
     end;
    finally

    end;
 end;
end;

function MyCompileDate(const AText : string) : TDate;
var
  mYear, mMonth, mDay, a : string;
begin
   if not(NxIsBlank(AText)) then begin
  a := AText;
  mYear := NxToken(a, '-');
  mMonth  := NxToken(a, '-');
  mDay  := a;
  a := Format('%s.%s.%s', [mDay, mMonth, mYear]);
  Result := StrToDate(a);
  end;
end;


begin
end.