procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mMAction: TMultiAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '+ Export pro fakturaci Šenk';
  mAction.Hint := 'XML výstup pro OP Realizace k fakturaci montáží a reklamací';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @ExportSenk;

end;

Procedure ExportSenk(sender:TComponent);
var
 mSite:TSiteForm;
 mExportList:tstringlist;
 mBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 fName:string;
begin
  mSite:=TComponent(sender).DynSite;
 mBO:=TDynSiteForm(mSite).CurrentObject;
 if Assigned(mBO) then begin
   mOS:=mBO.ObjectSpace;
   mExportList:=TStringList.Create;
   mExportList.Add(mBO.OID);
   fName:='\\sql02\AbraGen\DataExchange\REA\'+NxSearchReplace(mbo.DisplayName,'/','-',[srAll])+'.xml';
   CFxReportManager.ExportByIDs(NxCreateContext_1(mBO),mExportList,'WCKXLZXUHOAOVBKR1HRRLIQMH0','2R30000101',0,'',fname);
   //ShellAPI.Execute('\\sql02\AbraGen\DataExchange\','','','');
     mBO.SetFieldValueAsDateTime('X_DateExported',Now);
     mbo.save;
     NxShowSimpleMessage('Exportováno',msite);
     TDynSiteForm(mSite).RefreshData;
     TDynSiteForm(msite).ActiveDataSet.SeekID(mBO.OID);
 end;
end;

begin
end.