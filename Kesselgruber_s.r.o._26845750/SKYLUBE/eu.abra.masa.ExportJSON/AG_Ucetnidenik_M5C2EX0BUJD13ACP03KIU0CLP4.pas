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
  mRowJSON, mJSON: TJSONSuperObject;
  mJSONArray: TJSONSuperObjectArray;
  mList: TStringList;
  mBO: TNxCustomBusinessObject;
  i: Integer;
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
      mOS.SQLSelect('SELECT a.ID FROM generalledger A WHERE ' + #13#10 +
        ' (a.AccDate$DATE >= '+NxFloatToIBStr(mDateFrom)+' and A.AccDate$DATE < '+NxFloatToIBStr(mDateTo+1)+' ) order by A.AccDate$date', mList);

      if mList.Count > 0 then
      begin
        mSaveDlg := TFileSaveDialog.Create(mSite);
        try
          mSaveDlg.Filter := 'JSON soubory (*.json)|*.json|Všechny soubory (*.*)|*.*';
          mSaveDlg.DefaultExtension := 'json';
          mSaveDlg.FileName := cCompanyName+'_BookEntries_'+FormatDateTime('YYYY-MM-DD',mDateFrom)+'_'+FormatDateTime('YYYY-MM-DD',mDateTo)+'.json';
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
              mJSON.S['DocumentType']:='BookEntries';
              mJSON.O['BookEntry'] := mJSON.CreateJSONArray;
              WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
              mBO := mOS.CreateObject(Class_BookEntry);
              for i := 0 to mList.Count - 1 do  begin
                mRowJSON := TJSONSuperObject.Create;
                try
                  mBO.Load(mList.Strings[i], nil);
                  mRowJSON.S['ID'] := mBO.OID;
                  mRowJSON.S['DocNumber'] := mBO.DisplayName;
                  mRowJSON.S['DocumentType']:=mOS.SQLSelectFirstAsString('Select name from documenttypes where code='+QuotedStr(mBO.GetFieldValueAsString('AccDocQueue_ID.DocumentType')),'');
                  mRowJSON.S['CurrencyCode']:=mBO.GetFieldValueAsString('Currency_ID.Code');
                  mRowJSON.S['AccDate']:=FormatDateTime('yyyy-mm-dd"T"hh:nn:ss.zzz', mbo.GetFieldValueAsDateTime('AccDate$Date'));
                  mRowJSON.S['FirmName']:=mBO.GetFieldValueAsString('Firm_ID.Name');
                  mRowJSON.S['FirmOrgIdentNumber']:=mBO.GetFieldValueAsString('Firm_ID.OrgIdentNumber');
                  mRowJSON.S['FirmVATIdentNumber']:=mBO.GetFieldValueAsString('Firm_ID.VATIdentNumber');
                  {mRowJSON.S['StoreCode']:=mBO.GetFieldValueAsString('Store_ID.Code');
                  mRowJSON.S['StoreName']:=mBO.GetFieldValueAsString('Store_ID.Name');
                  mRowJSON.S['StoreCardCode']:=mBO.GetFieldValueAsString('StoreCard_ID.Code');
                  mRowJSON.S['StoreCardName']:=mBO.GetFieldValueAsString('StoreCard_ID.Name');}
                  mRowJSON.S['Text']:=mBO.GetFieldValueAsString('Text');
                  mRowJSON.S['DivisionCode']:=mBO.GetFieldValueAsString('CreditDivision_ID.Code');
                  mRowJSON.S['DivisionName']:=mBO.GetFieldValueAsString('CreditDivision_ID.Name');
                  mRowJSON.S['D_AccountCode']:=mBO.GetFieldValueAsString('CreditAccount_ID.Code');
                  mRowJSON.S['D_AccountName']:=mBO.GetFieldValueAsString('CreditAccount_ID.Name');
                  mRowJSON.S['MD_AccountCode']:=mBO.GetFieldValueAsString('DebitAccount_ID.Code');
                  mRowJSON.S['MD_AccountName']:=mBO.GetFieldValueAsString('DebitAccount_ID.Name');
                  mRowJSON.B['IsRequest']:=mBO.GetFieldValueAsBoolean('IsRequest');
                  mRowJSON.D['Amount']:=mbo.GetFieldValueAsFloat('Amount');
                  mRowJSON.D['AmountInCurrency']:=mbo.GetFieldValueAsFloat('AmountInCurrency');
                  mJSON.A['BookEntry'].Add(mRowJSON);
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