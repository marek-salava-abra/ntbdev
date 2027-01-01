uses '.fce', '.const';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '## Výroba ##';
  mAction.ShortCut := TextToShortCut('Ctrl+B'); //16450;
  mAction.Hint := 'Vytvoří výrobu pro naskenovanou kartu';
  mAction.Category := 'tabList';
  mAction.OnExecute := @CreatePLM;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '## Tisk štítku ##';
  mAction.Hint := 'Vytiskne štítek 1x';
  mAction.Category := 'tabList';
  mAction.OnExecute := @PrintSC;
end;

Procedure PrintSC(Sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mStoreCard_ID, mPrinterName:string;
 mPrintList:TStringList;
 i:Integer;
begin
 mSite:=TComponent(Sender).BusRollSite;
 mOS:=TBusRollSiteForm(mSite).BaseObjectSpace;
 for i:=0 to Printer.Printers.Count-1 do begin
   if NxSearch(Printer.Printers.Strings[i],'Brother_QL',[srall],0)>0 then mPrinterName:= Printer.Printers.Strings[i];
   //NxShowSimpleMessage(Printer.Printers.Strings[i],mSite);
 end;
 if not BarCodeDialog(mStoreCard_ID,mSite) then exit;
 mStoreCard_ID:=mOS.SQLSelectFirstAsString('Select id from storecards where isProduct=''A'' and hidden=''N'' and id='+QuotedStr(mStoreCard_ID),'');
 if not(NxIsEmptyOID(mStoreCard_ID)) then begin
   mPrintList:=tstringlist.Create;
   mPrintList.Add(mStoreCard_ID);
   CFxReportManager.PrintByIDs(NxCreateContext(mOS), mPrintList, GetDynSource(mOS,'7ID0000101'), '7ID0000101', rtoPrint, pekPDF, mPrinterName, '');
   mPrintList.free;
 end;
end;

Procedure CreatePLM(Sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mPerformedBy_ID, mStoreCard_ID, mPOZ_ID, mPLMJobOrder_ID, mQunit:string;
 mQuantity:Extended;
 mSCBO, mPOZBO, mVYPBO:TNxCustomBusinessObject;
 aWar,aErr, mSQL, mUser_ID:string;
 mImportMan: TNxDocumentImportManager;
 mInputParams: TNxParameters;
 mParam: TNxParameter;
 mOPList, mFPList,mPrintList:TStringList;
 x,n:integer;
 mContext:TNxContext;
begin
 //pass 0491

 mSite:=TComponent(Sender).BusRollSite;
 mUser_ID:=NxGetActualUserID(TBusRollSiteForm(mSite).BaseObjectSpace);
 mContext:=NxCreateNotLoggedContext(msite.GetFakeBusinessObject.ObjectSpace);
 mContext.LogOn('Lukáš Stojar','0491');
 mOS:=mContext.GetObjectSpace;
 mPerformedBy_ID:=mOS.SQLSelectFirstAsString('Select id from plmworkers where SecurityUser_ID='+QuotedStr(mUser_ID),'');
 if NxIsEmptyOID(mPerformedBy_ID) then begin
   NxShowSimpleMessage('Přihlášený uživatel není registrovaný pracovník pro modul výroba. Ukončuji.',mSite);
   exit;
 end;
 if not BarCodeDialog(mStoreCard_ID,mSite) then exit;
 mStoreCard_ID:=mOS.SQLSelectFirstAsString('Select id from storecards where isProduct=''A'' and hidden=''N'' and id='+QuotedStr(mStoreCard_ID),'');
 if not(NxIsEmptyOID(mStoreCard_ID)) then begin
  if not(QuantityDialog(mQuantity,mSite, mStoreCard_ID, mQunit, mOS)) then exit;
  if mQuantity>0 then begin
   // NxShowSimpleMessage(mQunit,mSite);
    mSCBO:=mOS.CreateObject(Class_StoreCard);
    mSCBO.Load(mStoreCard_ID,nil);
    if NxMessageBox('Dotaz', 'Přejete si vyrobit '+FloatToStr(mQuantity)+' '+mQunit+' skladové karty '
      +mSCBO.GetFieldValueAsString('Code')+'?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
        try
          mPOZBO:=mOS.CreateObject(Class_PLMProduceRequest);
          mPOZBO.New;
          mPOZBO.Prefill;
          mPOZBO.SetFieldValueAsString('DocQueue_ID',cPOZDQ_ID);
          mPOZBO.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
          mPOZBO.SetFieldValueAsString('Store_ID',cStore_ID);
          mPOZBO.SetFieldValueAsString('Division_ID',cDivision_ID);
          mPOZBO.SetFieldValueAsString('Qunit',mQunit);
          mPOZBO.SetFieldValueAsFloat('UnitQuantity',mQuantity);
          mPOZBO.SetFieldValueAsFloat('CorrectedQuantity',mPOZBO.GetFieldValueAsFloat('Quantity'));
          NxShowSimpleMessage(NxGetActualUserID_1(mPOZBO),mSite);
          mpozbo.save;
          mPOZ_ID:=mPOZBO.OID;
          mPOZBO.free;
          mPOZBO:=mOS.CreateObject(Class_PLMProduceRequest);
          mPOZBO.Load(mPOZ_ID,nil);
          TNxPLMProduceRequest(mPOZBO).GenerateJobOrderByParams(aWar, aErr);
          mPOZBO.free;
          mPOZBO:=mOS.CreateObject(Class_PLMProduceRequest);
          mPOZBO.Load(mPOZ_ID,nil);
          mPLMJobOrder_ID:=mpozbo.GetFieldValueAsString('JobOrder_ID');
          mPOZBO.free;
          if not(NxIsEmptyOID(mPLMJobOrder_ID)) then begin
            mVYPBO:=mOS.CreateObject(Class_PLMJobOrder);
            mVYPBO.Load(mPLMJobOrder_ID,nil);
            TNxPLMJobOrder(mVYPBO).Start(aWar,aErr);
            mVYPBO.save;
             {try
                mInputParams := TNxParameters.Create;
                mParam :=  mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                mParam.AsString := cVMVDQ_ID;
                mParam :=  mInputParams.GetOrCreateParam(dtString, 'Firm_ID');
                mParam.AsString := mVYPBO.GetFieldValueAsString('Firm_ID');
                mParam := mInputParams.GetOrCreateParam(dtInteger, 'MethodOfMD');
                mParam.AsInteger := 0;
                mParam := mInputParams.GetOrCreateParam(dtList,'JOQuantities').AsList;
                mParam.AsList.GetOrCreateParam(dtfloat,mVYPBO.GetFieldValueAsString('ID')).AsFloat:= mQuantity;
                mImportMan := NxCreateDocumentImportManager(mVYPBO.ObjectSpace, Class_PLMJobOrder, Class_MaterialDistribution);
                mImportMan.AddInputDocument(mVYPBO.OID);
                mImportMan.LoadParams(mInputParams);
                mImportMan.Execute;
                mImportMan.OutputDocument.SetFieldValueAsString('Description','automat '+mVYPBO.DisplayName);
                mImportMan.OutputDocument.save;
                mImportMan.free;
             Except
               NxShowSimpleMessage(ExceptionMessage,nil);
             end;   }
            try
              mOPList:=TStringList.Create;
              mSQL:='select id from plmjobordersroutines where parent_id in (select id from plmjooutputitems where owner_id in (select id from plmjonodes where parent_id=''%s'' ))';    //and master_id is null
              mOS.SQLSelect(Format(mSQL,[mVYPBO.OID]),mOPList);
              for x:=0 to mOPList.count-1 do begin
                PerformPLMOperation(mOS, mOPList[x], mPerformedBy_ID, mVYPBO, mQuantity, Date);
              end;
            finally
             mOPList.free;
            end;
            // doplnit PHV, dodělat tvorbu DL, otevřít v samostatné agendě
            try
              mFPlist:=TStringList.Create;
              mOS.SQLSelect(format('Select a.id from plmfinishedproducts2 a left join plmfinishedproducts b on b.id=a.parent_id where b.joborder_id=''%s'' and a.storedoc2_id is null',[mVYPBO.OID]),mFPlist);
              for n:=0 to mFPList.count-1 do begin
                PerformPLMProductReception(mOS, mFPlist[n], mVYPBO, cPHVDQ_ID);
              end;
            finally
              mFPlist.free;
            end;
            mVYPBO.free;
            mVYPBO:=mOS.CreateObject(Class_PLMJobOrder);
            mVYPBO.Load(mPLMJobOrder_ID,nil);
            TNxPLMJobOrder(mVYPBO).Finish(date,aWar,aErr);
            mVYPBO.free;
            NxShowSimpleMessage('Vyrobeno a přijato.',mSite);
          end;
        Except
          NxShowSimpleMessage('Něco se nepovedlo:'+#13#10+ExceptionMessage,mSite);
        end;
    end;
  end;
   if NxMessageBox('Dotaz', 'Přejete si vytisknout '+FloatToStr(mQuantity)+' štítků?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
     mPrintList:=tstringlist.Create;
     mPrintList.Add(mStoreCard_ID);
     //for n:=1 to trunc(mQuantity) do begin
        CFxReportManager.PrintByIDs(NxCreateContext(mOS), mPrintList, GetDynSource(mOS,'7ID0000101'), '7ID0000101', rtoPrint, pekPDF, '\\vyroba2\Brother_QL-700_1', '',trunc(mQuantity));
     //end;
     mPrintList.Free;
   end;
 end;
end;

begin
end.