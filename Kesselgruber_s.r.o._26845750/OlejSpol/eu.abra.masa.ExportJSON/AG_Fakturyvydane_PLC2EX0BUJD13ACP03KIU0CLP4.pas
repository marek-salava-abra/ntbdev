uses '.dlg', '.const';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAct, mAct2: TBasicAction;
  mAlist:TActionList;
  i:Integer;
begin
  mAlist:=self.GetMainActionList;
  mAct := Self.GetNewAction;
  mAct.Caption := 'Vytvoř JSON';
  mAct.Category := 'tabList';
  mAct.OnExecute := @CreateJSON;
end;

procedure CreateJSON(sender: TComponent);
var
  mSite: TSiteForm;
  mOS: TNxCustomObjectSpace;
  mRowJSON, mJSON, mInvoiceRowJSON: TJSONSuperObject;
  mJSONArray, mRowJSONArray: TJSONSuperObjectArray;
  mList: TStringList;
  mBO, mRowBO: TNxCustomBusinessObject;
  mRows:TNxCustomBusinessMonikerCollection;
  i,j: Integer;
  mSaveDlg: TFileSaveDialog;
  mDateFrom, mDateTo:Extended;
begin
  mSite := TComponent(sender).DynSite;
  mOS := TDynSiteForm(mSite).BaseObjectSpace;
  mDateFrom:=NxIncMonth(StartOfTheMonth(Date),-1);
  mDateTo:=StartOfTheMonth(Date)-1;
  if GetDates(mSite,mDateFrom,mDateTo) then begin
    mList := TStringList.Create;
    try
      mOS.SQLSelect('SELECT a.ID FROM IssuedInvoices A WHERE ' + #13#10 +
        ' (a.DocDate$DATE >= '+NxFloatToIBStr(mDateFrom)+' and A.DocDate$DATE < '+NxFloatToIBStr(mDateTo+1)+' ) order by A.DocDate$date', mList);

      if mList.Count > 0 then
      begin
        mSaveDlg := TFileSaveDialog.Create(mSite);
        try
          mSaveDlg.Filter := 'JSON soubory (*.json)|*.json|Všechny soubory (*.*)|*.*';
          mSaveDlg.DefaultExtension := 'json';
          mSaveDlg.FileName := cCompanyName+'_IssuedInvoices_'+FormatDateTime('YYYY-MM-DD',mDateFrom)+'_'+FormatDateTime('YYYY-MM-DD',mDateTo)+'.json';
          mSaveDlg.DefaultFolder:=GetEnvironmentVariable('USERPROFILE') + '\Documents';

          if mSaveDlg.Execute then
          begin
            mJSON := TJSONSuperObject.Create;
            try
              mJSON.DT8601['Generated'] := Now;
              mJSon.S['DateFrom']:=FormatDateTime('yyyy-mm-dd"T"hh:nn:ss.zzz', mDateFrom);
              mJSON.S['DateTo']:=FormatDateTime('yyyy-mm-dd"T"hh:nn:ss.zzz', mDateTo);
              mJSON.I['CountOfRecords']:=mList.count;
              mJSON.S['CompanyName']:=NxCreateContext(mOS).GetCompanyCache.CompanyName;
              mJSON.S['DocumentType']:='IssuedInvoices';
              mJSON.O['IssuedInvoice'] := mJSON.CreateJSONArray;
              WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
              mBO := mOS.CreateObject(Class_IssuedInvoice);
              for i := 0 to mList.Count - 1 do  begin
                mRowJSON := TJSONSuperObject.Create;
                try
                  mBO.Load(mList.Strings[i], nil);
                  mRowJSON.S['ID'] := mBO.OID;
                  mRowJSON.S['DocNumber'] := mBO.DisplayName;
                  mRowJSON.S['VarSymbol'] := mBO.GetFieldValueAsString('VarSymbol');
                  mRowJSON.S['Description'] := mBO.GetFieldValueAsString('Description');
                  mRowJSON.S['DocumentType']:=mOS.SQLSelectFirstAsString('Select name from documenttypes where code='+QuotedStr(mBO.GetFieldValueAsString('DocQueue_ID.DocumentType')),'');
                  mRowJSON.S['CurrencyCode']:=mBO.GetFieldValueAsString('Currency_ID.Code');
                  mRowJSON.S['DocDate']:=FormatDateTime('yyyy-mm-dd"T"hh:nn:ss.zzz', mbo.GetFieldValueAsDateTime('DocDate$Date'));
                  mRowJSON.S['VATDate']:=FormatDateTime('yyyy-mm-dd"T"hh:nn:ss.zzz', mbo.GetFieldValueAsDateTime('VATDate$Date'));
                  mRowJSON.S['VATAdmitDate']:=FormatDateTime('yyyy-mm-dd"T"hh:nn:ss.zzz', mbo.GetFieldValueAsDateTime('VATAdmitDate$Date'));
                  mRowJSON.S['LastPaymentDate']:=FormatDateTime('yyyy-mm-dd"T"hh:nn:ss.zzz', mOS.SQLSelectFirstAsExtended('Select docdate$date from LastPaymentForDocument('+quotedstr('03')+','+Quotedstr(mBO.OID)+')',0));
                  mRowJSON.S['DueDate']:=FormatDateTime('yyyy-mm-dd"T"hh:nn:ss.zzz', mbo.GetFieldValueAsDateTime('DueDate$Date'));
                  mRowJSON.S['FirmName']:=mBO.GetFieldValueAsString('Firm_ID.Name');
                  mRowJSON.S['FirmOrgIdentNumber']:=mBO.GetFieldValueAsString('Firm_ID.OrgIdentNumber');
                  mRowJSON.S['FirmVATIdentNumber']:=mBO.GetFieldValueAsString('Firm_ID.VATIdentNumber');
                  mRowJSON.D['PaidAmount']:=mBO.GetFieldValueAsFloat('PaidAmount');
                  mRowJSON.D['LocalPaidAmount']:=mBO.GetFieldValueAsFloat('LocalPaidAmount');
                  mRowJSON.D['UnPaidAmount']:=mBO.GetFieldValueAsFloat('Amount')-mBO.GetFieldValueAsFloat('PaidAmount');
                  mRowJSON.D['LocalUnPaidAmount']:=mBO.GetFieldValueAsFloat('LocalAmount')-mBO.GetFieldValueAsFloat('LocalPaidAmount');
                  mRowJSON.D['Amount']:=mBO.GetFieldValueAsFloat('Amount');
                  mRowJSON.D['AmountWithoutVAT']:=mBO.GetFieldValueAsFloat('AmountWithoutVAT');
                  mRowJSON.D['LocalAmount']:=mBO.GetFieldValueAsFloat('LocalAmount');
                  mRowJSON.D['LocalAmountWithoutVAT']:=mBO.GetFieldValueAsFloat('LocalAmountWithoutVAT');
                  mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
                  mRowJSON.O['IssuedInvoiceRow'] := mRowJSON.CreateJSONArray;
                  for j:=0 to mrows.Count-1 do begin
                   mRowBO:=mrows.BusinessObject[j];
                   mInvoiceRowJSON:=TJSONSuperObject.Create;
                   mInvoiceRowJSON.I['RowType']:=mRowBO.GetFieldValueAsInteger('RowType');
                   mInvoiceRowJSON.S['Text']:=mRowBO.GetFieldValueAsString('Text');
                   mInvoiceRowJSON.S['StoreCode']:=mrowBO.GetFieldValueAsString('Store_ID.Code');
                   mInvoiceRowJSON.S['StoreName']:=mrowBO.GetFieldValueAsString('Store_ID.Name');
                   mInvoiceRowJSON.S['StoreCardCode']:=mrowBO.GetFieldValueAsString('StoreCard_ID.Code');
                   mInvoiceRowJSON.S['StoreCardName']:=mrowBO.GetFieldValueAsString('StoreCard_ID.Name');
                   mInvoiceRowJSON.D['Quantity']:=mRowBO.GetFieldValueAsFloat('Quantity');
                   mInvoiceRowJSON.D['TAmount']:=mRowBO.GetFieldValueAsFloat('TAmount');
                   mInvoiceRowJSON.D['TAmountWithoutVAT']:=mRowBO.GetFieldValueAsFloat('TAmountWithoutVAT');
                   mInvoiceRowJSON.D['LocalTAmount']:=mRowBO.GetFieldValueAsFloat('LocalTAmount');
                   mInvoiceRowJSON.D['LocalTAmountWithoutVAT']:=mRowBO.GetFieldValueAsFloat('LocalTAmountWithoutVAT');
                   mInvoiceRowJSON.D['VATRate']:=mRowBO.GetFieldValueAsFloat('VATRate');
                   mInvoiceRowJSON.S['QUnit']:=mRowBO.GetFieldValueAsString('QUnit');
                   mInvoiceRowJSON.S['DivisionCode']:=mRowBO.GetFieldValueAsString('Division_ID.Code');
                   mInvoiceRowJSON.S['DivisionName']:=mRowBO.GetFieldValueAsString('Division_ID.Name');
                   mInvoiceRowJSON.S['BillOfDelivery']:=GetBODName(mOS,mRowBO.GetFieldValueAsString('Provide_ID'));
                   mRowJSON.A['IssuedInvoiceRow'].Add(mInvoiceRowJSON);
                  end;
                  mJSON.A['IssuedInvoice'].Add(mRowJSON);
                finally
                  mRowJSON.Free;
                end;
               WaitWin.ChangeText(IntToStr(i) + ' / ' + IntToStr(mList.Count));
               WaitWin.StepIt;
              end;
              mBO.Free;
              WaitWin.Stop;
              mJSON.SaveToFile(mSaveDlg.FileName);
              ShellAPI.Execute('open','explorer.exe','/select,"' + mSaveDlg.FileName + '"',ExtractFileDir(mSaveDlg.FileName));
            finally
              mJSON.Free;
            end;
          end;
        finally
          mSaveDlg.Free;
        end;
      end;
    finally
      mList.Free;
    end;
  end;
end;


begin
end.