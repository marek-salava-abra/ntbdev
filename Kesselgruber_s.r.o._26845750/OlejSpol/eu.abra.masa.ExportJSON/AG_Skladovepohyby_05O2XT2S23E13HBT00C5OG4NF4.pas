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
      mOS.SQLSelect('SELECT a.ID FROM StoreDocuments2 A JOIN StoreDocuments SD ON SD.ID=A.Parent_ID WHERE ' + #13#10 +
        ' A.RowType=3 AND (SD.DocDate$DATE >= '+NxFloatToIBStr(mDateFrom)+' and SD.DocDate$DATE < '+NxFloatToIBStr(mDateTo+1)+' ) order by sd.docdate$date', mList);

      if mList.Count > 0 then
      begin
        mSaveDlg := TFileSaveDialog.Create(mSite);
        try
          mSaveDlg.Filter := 'JSON soubory (*.json)|*.json|Všechny soubory (*.*)|*.*';
          mSaveDlg.DefaultExtension := 'json';
          mSaveDlg.FileName := cCompanyName+'_StoreMovements_'+FormatDateTime('YYYY-MM-DD',mDateFrom)+'_'+FormatDateTime('YYYY-MM-DD',mDateTo)+'.json';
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
              mJSON.S['DocumentType']:='StoreMovements';
              mJSON.O['StoreMovement'] := mJSON.CreateJSONArray;
              WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
              mBO := mOS.CreateObject(Class_CustomStoreDocumentRow);
              for i := 0 to mList.Count - 1 do  begin
                mRowJSON := TJSONSuperObject.Create;
                try
                  mBO.Load(mList.Strings[i], nil);
                  mRowJSON.S['ID'] := mBO.OID;
                  mRowJSON.S['DocNumber'] := mBO.GetMonikerForFieldCode(mBO.GetFieldCode('Parent_ID')).BusinessObject.DisplayName;
                  mRowJSON.S['DocumentType']:=mOS.SQLSelectFirstAsString('Select name from documenttypes where code='+QuotedStr(mBO.GetFieldValueAsString('FlowType')),'');
                  mRowJSON.S['CurrencyCode']:=mBO.GetFieldValueAsString('Parent_ID.Currency_ID.Code');
                  mRowJSON.S['DocDate']:=FormatDateTime('yyyy-mm-dd"T"hh:nn:ss.zzz', mbo.GetFieldValueAsDateTime('Parent_ID.DocDate$Date'));
                  mRowJSON.S['FirmName']:=mBO.GetFieldValueAsString('Parent_ID.Firm_ID.Name');
                  mRowJSON.S['FirmOrgIdentNumber']:=mBO.GetFieldValueAsString('Parent_ID.Firm_ID.OrgIdentNumber');
                  mRowJSON.S['FirmVATIdentNumber']:=mBO.GetFieldValueAsString('Parent_ID.Firm_ID.VATIdentNumber');
                  mRowJSON.S['StoreCode']:=mBO.GetFieldValueAsString('Store_ID.Code');
                  mRowJSON.S['StoreName']:=mBO.GetFieldValueAsString('Store_ID.Name');
                  mRowJSON.S['StoreCardCode']:=mBO.GetFieldValueAsString('StoreCard_ID.Code');
                  mRowJSON.S['StoreCardName']:=mBO.GetFieldValueAsString('StoreCard_ID.Name');
                  mRowJSON.S['DivisionCode']:=mBO.GetFieldValueAsString('Division_ID.Code');
                  mRowJSON.S['DivisionName']:=mBO.GetFieldValueAsString('Division_ID.Name');
                  mRowJSON.S['FlowType']:=mBO.GetFieldValueAsString('FlowType');
                  mRowJSON.I['FlowSign']:=mbo.GetFieldValueAsInteger('FlowSign');
                  if mbo.GetFieldValueAsInteger('ClosingOrder')>0 then mRowJSON.B['Closed']:=true else mRowJSON.B['Closed']:=False;
                  mRowJSON.S['QUnit']:=mBO.GetFieldValueAsString('QUnit');
                  mRowJSON.D['Quantity']:=mbo.GetFieldValueAsFloat('Quantity');
                  mRowJSON.D['TAmount']:=mbo.GetFieldValueAsFloat('TAmount');
                  mRowJSON.D['LocalTAmount']:=mbo.GetFieldValueAsFloat('LocalTAmount');
                  mJSON.A['StoreMovement'].Add(mRowJSON);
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