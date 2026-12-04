{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
 if not(NxGetActualUserID(self.BaseObjectSpace)='8000000101') then begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '## Vygenerovat faktury ##';
  mAction.Hint := 'Vygeneruje z označených objednávek faktury vydané';
  mAction.Category := 'tabList';
  mAction.OnExecute := @GenerateInvoices;
 end;
end;

Procedure GenerateInvoices(Sender:TComponent);
var
 mSite:TSiteForm;
 mOPList, mDLList:TStringList;
 i:Integer;
 mOrderBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mDocqueue_ID, mBillOfDelivery_ID:string;
 mImportMan:TNxDocumentImportManager;
 mInputParams:TNxParameters;
 mParam:TNxParameter;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 mOPList:=TStringList.create;
 mDLList:=tstringlist.Create;
 TDynSiteForm(mSite).List.GetSelectedId(mOPList);
 if mOPList.count>0 then begin
  if NxMessageBox('Dotaz', 'Přejete si vytvořit faktury z označených objednávek?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
    WaitWin.StartProgress('Čekejte, prosím ...', '', mOPList.Count);
      for i:=0 to mOPList.count-1 do begin
         mOrderBO:=mOS.CreateObject(Class_ReceivedOrder);
         mOrderBO.Load(mOPList.Strings[i],nil);
         if mOrderBO.GetFieldValueAsBoolean('IsAvailableForDelivery') then begin
            if mOrderBO.GetFieldValueAsString('DocQueue_ID.Code')='OPE' then mDocqueue_ID:='E210000101' else mDocqueue_ID:='4000000101';
            try
                        mInputParams := TNxParameters.Create;
                        mParam :=  mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                        mParam.AsString := mDocQueue_ID;
                        mImportMan := NxCreateDocumentImportManager(mOS, Class_ReceivedOrder, Class_IssuedInvoice);
                        mImportMan.LoadParams(mInputParams);
                        mImportMan.AddInputDocument(mOrderBO.OID);
                        mImportMan.SelectedHeader:=mOrderBO;
                        mImportMan.Execute;
                        mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID',mDocqueue_ID);
                        mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID',mOrderBO.GetFieldValueAsString('Firm_ID'));
                        mImportMan.OutputDocument.SetFieldValueAsString('StoreDocQueue_ID', 'K000000101');
                        mImportMan.OutputDocument.save;
                        mBillOfDelivery_ID:=mOS.SQLSelectFirstAsString('Select distinct provide_id from issuedinvoices2 where parent_id='+QuotedStr(mImportMan.OutputDocument.OID),'');
                        mDLList.Add(QuotedStr(mBillOfDelivery_ID));
                        mImportMan.free;


             except
              NxShowSimpleMessage(ExceptionMessage,mSite);

             end;
         end;
         mOrderBO.free;
         WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(mOPList.Count));
         WaitWin.StepIt;
      end;
     WaitWin.Stop;
     if NxMessageBox('Dotaz', 'Zpracováno '+IntToStr(mOPlist.count)+' objednávek.'+#13#10+'Přejete si zobrazit dodací listy?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
       mSite.ShowSite(Site_BillOfDeliveries,true,'QueryByUserDynSQLCondition;A.ID in ('+mDLList.DelimitedText+');Nové DL');
     end;
     TDynSiteForm(mSite).RefreshData;
  end;
 end;
end;


begin
end.