uses 'eu.schaffer.vp.progress';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Mail VP';
  mAction.Hint := 'Odešle výplatní pásky mailem';
  mAction.Category := 'tabList';
  mAction.OnExecute := @SendMailVP;

end;

procedure SendMailVP (Sender:TComponent);
var
 mSite:TSiteForm;
 mList, mPrintList:TstringList;
 i:integer;
 mWageListBO:TNxCustomBusinessObject;
 mTo:String;
 mFileName, mFileName2:String;
begin
 mSite:=TComponent(Sender).DynSite;
 mList:=TStringList.Create;
 mPrintList:=TStringList.Create;
 TDynSiteForm(mSite).FillListWithSelectedRows(mList);
   if NxMessageBox('Dotaz', 'Přejete si odeslat výplatní pásky emailem?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
     ProgressInit(mSite, 'Generuji a odesílám...', mList.count);
     for i:=0 to mList.count-1 do begin
       mto:='';
       mPrintList.Clear;
       mWageListBO:=msite.CompanyObjectSpace.CreateObject(Class_WageListPartial);
       mWageListBO.Load(mlist.Strings[i],nil);
       mPrintList.Add(mWageListBO.OID);
       mTo:=mWageListBO.GetFieldValueAsString('Employee_id.person_id.address_id.email');
       //mTo:='marek.salava@abra.eu';
       if NxIsValidEMail(mto,False) then begin
         mFileName:='VP_'+NxSearchReplace(mWageListBO.GetFieldValueAsString('WagePeriod_ID.code'),'/','_',[srAll])+'.pdf';
         CFxReportManager.PrintByIDs(NxCreateContext_1(mWageListBO),mPrintList,'S1S3INSZCZF13JXS00KEZYD5AW','4Y81000101',rtoFile,pekPDF,NxGetTempDir,mFileName);
         mFileName2:=NxGetTempDir+mFileName;
         CFxInternet.SMTPSendMailWithMoreFiles(csOpenSSL,'abra@odonto.cz','20f04aAh6','smtp.office365.com',587,'abra@odonto.cz',mTO,'','','Výplatní páska '+mWageListBO.GetFieldValueAsString('WagePeriod_ID.Name'),'',0,mFileName2);
         DeleteFile(mFileName2);
        end;
        mWageListBO.free;
       ProgressSetPos(i+1);
     end;
    ProgressDispose();
  end;
end;

begin
end.