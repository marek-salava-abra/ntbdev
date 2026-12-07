uses '.fce';


procedure InitSite_Hook(Self: TSiteForm);
var
  mAct, mAct2: TBasicAction;
  mAlist:TActionList;
  i:Integer;
begin
  mAlist:=self.GetMainActionList;
  mAct := Self.GetNewAction;
  mAct.Caption := 'Export SKYLUBE';
  mAct.Category := 'tabList';
  mAct.OnExecute := @ExportND;
end;



Procedure ExportND(Sender:TComponent);
var
 mSite:TSiteForm;
 mBO, mRowBO:TNxCustomBusinessObject;
 mExportList:tstringlist;
 mFileName, mTo,mDir, mfileName2,mDivision_ID,mBusOrder_id:string;
 mRows:TNxCustomBusinessMonikerCollection;
 i:integer;
begin
 msite:=TComponent(Sender).dynsite;
 mBO:=TDynSiteForm(mSite).CurrentObject;
 if Assigned(mBO) then begin
    if not(mbo.GetFieldValueAsString('Firm_ID.OrgIdentNumber') in ['05118689']) then begin
      NxShowSimpleMessage('Objednávka '+mbo.DisplayName+' není objednávka Skylube. Ukončuji.',mSite);
      exit;
    end;
    mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
    for i:=0 to mRows.count-1 do begin
      if i=0 then begin
        mDivision_ID:=mRows.BusinessObject[i].GetFieldValueAsString('Division_ID');
        mBusOrder_id:=mRows.BusinessObject[i].GetFieldValueAsString('BusOrder_ID');
      end;
    end;
    if NxMessageBox('Dotaz','Přejete si vyexportovat objednávku '+mbo.DisplayName+'?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
      mExportList:=TStringList.create;
      mExportList.add(mbo.OID);
      if mbo.GetFieldValueAsString('Firm_ID.OrgIdentNumber')='05118689' then begin
        mTo:='obchod@olejspol.cz';
        mDir:='\\ADDC1\AbraGen\_dataexchange\OV_Skylube\';
      end;
      mFileName:=NxSearchReplace(mbo.DisplayName,'/','-',[srall])+'.xml';
      mFileName2:=NxSearchReplace(mbo.DisplayName,'/','-',[srall])+'.pdf';
      CFxReportManager.ExportByIDs(NxCreateContext_1(mBO),mExportList,GetDynSourceE(mbo.ObjectSpace,'3420000101'),'3420000101',0,'',mDir+mFileName);
      CFxReportManager.PrintByIDs(NxCreateContext_1(mBO), mExportList, GetDynSource(mbo.ObjectSpace,'A700000001'), 'A700000001', rtoFile, pekPDF, NxGetTempDir, mFileName2);
      try
      SendInternalMail(mBO.ObjectSpace, mTO,'',
                               'vyexportována objednávka '+mbo.DisplayName,'Byla vytvořena nová objednávka na SKYLUBE.',
                               mDir+mFileName,NxGetTempDir+'\'+ mFileName2,mBO.GetFieldValueAsString('Firm_ID'),mDivision_ID,mBusOrder_id, '');
      except
        NxShowSimpleMessage('Něco se nepovedlo:'+#13#10+ExceptionMessage,mSite);
      end;
      //CFxInternet.SMTPSendMailWithMoreFiles(csOpenSSL,cMailLogin,cMailPassword,cMailSMTP,465,cMailFrom,mto,'','',
      // 'vyexportována objednávka '+mbo.DisplayName,'tady bude text',commAsText,NxGetTempDir+'\'+mFileName2);
      mbo.SetFieldValueAsBoolean('Issued',True);
      mbo.save;
      TDynSiteForm(mSite).ActiveDataSet.RefreshCurrentItem;
    end;
 end;
end;


begin
end.