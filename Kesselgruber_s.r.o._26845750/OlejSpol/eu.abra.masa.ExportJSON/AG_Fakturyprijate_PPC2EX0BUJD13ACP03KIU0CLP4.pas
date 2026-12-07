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
  mRowJSON, mJSON, mInvoiceRowJSON, mReceiptCardJSON: TJSONSuperObject;
  mJSONArray, mRowJSONArray: TJSONSuperObjectArray;
  mList, mRCList: TStringList;
  mBO, mRowBO, mRCBO: TNxCustomBusinessObject;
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
    mRCList:=TStringList.Create;
    try
      mOS.SQLSelect('SELECT a.ID FROM ReceivedInvoices A WHERE ' + #13#10 +
        ' (a.DocDate$DATE >= '+NxFloatToIBStr(mDateFrom)+' and A.DocDate$DATE < '+NxFloatToIBStr(mDateTo+1)+' ) order by A.DocDate$date', mList);

      if mList.Count > 0 then
      begin
        mSaveDlg := TFileSaveDialog.Create(mSite);
        try
          mSaveDlg.Filter := 'JSON soubory (*.json)|*.json|Všechny soubory (*.*)|*.*';
          mSaveDlg.DefaultExtension := 'json';
          mSaveDlg.FileName := cCompanyName+'_ReceivedInvoices_'+FormatDateTime('YYYY-MM-DD',mDateFrom)+'_'+FormatDateTime('YYYY-MM-DD',mDateTo)+'.json';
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
              mJSON.S['DocumentType']:='ReceivedInvoices';
              mJSON.O['ReceivedInvoice'] := mJSON.CreateJSONArray;
              WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
              mBO := mOS.CreateObject(Class_ReceivedInvoice);
              for i := 0 to mList.Count - 1 do  begin
                mRowJSON := TJSONSuperObject.Create;
                try
                  mBO.Load(mList.Strings[i], nil);
                  mRowJSON.S['ID'] := mBO.OID;
                  mRowJSON.S['DocNumber'] := mBO.DisplayName;
                  mRowJSON.S['VarSymbol'] := mBO.GetFieldValueAsString('VarSymbol');
                  mRowJSON.S['Description'] := mBO.GetFieldValueAsString('Description');
                  mRowJSON.S['ExternalNumber'] := mBO.GetFieldValueAsString('ExternalNumber');
                  mRowJSON.S['DocumentType']:=mOS.SQLSelectFirstAsString('Select name from documenttypes where code='+QuotedStr(mBO.GetFieldValueAsString('DocQueue_ID.DocumentType')),'');
                  mRowJSON.S['CurrencyCode']:=mBO.GetFieldValueAsString('Currency_ID.Code');
                  mRowJSON.S['DocDate']:=FormatDateTime('yyyy-mm-dd"T"hh:nn:ss.zzz', mbo.GetFieldValueAsDateTime('DocDate$Date'));
                  mRowJSON.S['VATAdmitDate']:=FormatDateTime('yyyy-mm-dd"T"hh:nn:ss.zzz', mbo.GetFieldValueAsDateTime('VATAdmitDate$Date'));
                  mRowJSON.S['VATDate']:=FormatDateTime('yyyy-mm-dd"T"hh:nn:ss.zzz', mbo.GetFieldValueAsDateTime('VATDate$Date'));
                  mRowJSON.S['LastPaymentDate']:=FormatDateTime('yyyy-mm-dd"T"hh:nn:ss.zzz', mOS.SQLSelectFirstAsExtended('Select docdate$date from LastPaymentForDocument('+quotedstr('04')+','+Quotedstr(mBO.OID)+')',0));
                  mRowJSON.S['DueDate']:=FormatDateTime('yyyy-mm-dd"T"hh:nn:ss.zzz', mbo.GetFieldValueAsDateTime('DueDate$Date'));
                  mRowJSON.S['FirmName']:=mBO.GetFieldValueAsString('Firm_ID.Name');
                  mRowJSON.S['FirmOrgIdentNumber']:=mBO.GetFieldValueAsString('Firm_ID.OrgIdentNumber');
                  mRowJSON.S['FirmVATIdentNumber']:=mBO.GetFieldValueAsString('Firm_ID.VATIdentNumber');
                  mRowJSON.D['Amount']:=mBO.GetFieldValueAsFloat('Amount');
                  mRowJSON.D['PaidAmount']:=mBO.GetFieldValueAsFloat('PaidAmount');
                  mRowJSON.D['LocalPaidAmount']:=mBO.GetFieldValueAsFloat('LocalPaidAmount');
                  mRowJSON.D['UnPaidAmount']:=mBO.GetFieldValueAsFloat('Amount')-mBO.GetFieldValueAsFloat('PaidAmount');
                  mRowJSON.D['LocalUnPaidAmount']:=mBO.GetFieldValueAsFloat('LocalAmount')-mBO.GetFieldValueAsFloat('LocalPaidAmount');
                  mRowJSON.D['AmountWithoutVAT']:=mBO.GetFieldValueAsFloat('AmountWithoutVAT');
                  mRowJSON.D['LocalAmount']:=mBO.GetFieldValueAsFloat('LocalAmount');
                  mRowJSON.D['LocalAmountWithoutVAT']:=mBO.GetFieldValueAsFloat('LocalAmountWithoutVAT');
                  mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
                  mRowJSON.O['ReceivedInvoiceRow'] := mRowJSON.CreateJSONArray;
                  for j:=0 to mrows.Count-1 do begin
                   mRowBO:=mrows.BusinessObject[j];
                   mInvoiceRowJSON:=TJSONSuperObject.Create;
                   mInvoiceRowJSON.S['Text']:=mRowBO.GetFieldValueAsString('Text');
                   mInvoiceRowJSON.D['TAmount']:=mRowBO.GetFieldValueAsFloat('TAmount');
                   mInvoiceRowJSON.D['TAmountWithoutVAT']:=mRowBO.GetFieldValueAsFloat('TAmountWithoutVAT');
                   mInvoiceRowJSON.D['LocalTAmount']:=mRowBO.GetFieldValueAsFloat('LocalTAmount');
                   mInvoiceRowJSON.D['LocalTAmountWithoutVAT']:=mRowBO.GetFieldValueAsFloat('LocalTAmountWithoutVAT');
                   mInvoiceRowJSON.D['VATRate']:=mRowBO.GetFieldValueAsFloat('VATRate');
                   mInvoiceRowJSON.S['DivisionCode']:=mRowBO.GetFieldValueAsString('Division_ID.Code');
                   mInvoiceRowJSON.S['DivisionName']:=mRowBO.GetFieldValueAsString('Division_ID.Name');
                   mRowJSON.A['ReceivedInvoiceRow'].Add(mInvoiceRowJSON);
                  end;
                  mRCList.Clear;
                  mOS.SQLSelect('Select RightSide_ID from relations where rel_def=1011 and leftside_id='+QuotedStr(mBO.OID),mRCList);
                  if mRCList.Count>0 then begin
                   mRowJSON.O['ReceiptCards']:=mRowJSON.CreateJSONArray;
                   for j:=0 to mRCList.Count-1 do begin
                     mReceiptCardJSON:=TJSONSuperObject.Create;
                     mRCBO:=mOS.CreateObject(Class_ReceiptCard);
                     mRCBO.Load(mRCList.Strings[j],nil);
                     mReceiptCardJSON.S['DocNumber']:=mRCBO.DisplayName;
                     mReceiptCardJSON.S['DocDate']:=FormatDateTime('yyyy-mm-dd"T"hh:nn:ss.zzz', mRCBO.GetFieldValueAsDateTime('DocDate$Date'));
                     mReceiptCardJSON.D['Amount']:=mRCBO.GetFieldValueAsFloat('Amount');
                     mReceiptCardJSON.D['LocalAmount']:=mRCBO.GetFieldValueAsFloat('LocalAmount');
                     mReceiptCardJSON.S['CurrencyCode']:=mRCBO.GetFieldValueAsString('Currency_ID.Code');
                     mRowJSON.A['ReceiptCards'].Add(mReceiptCardJSON);
                     mRCBO.free;
                   end;
                  end;
                  mJSON.A['ReceivedInvoice'].Add(mRowJSON);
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