uses '.api', '.lib';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actOP2OVoverAPI';
  mAction.Caption := '##->OVsk->OPcz##';
  mAction.Hint := 'Odešle objednávku do ČR';
  mAction.Category := 'tabList';
  mAction.OnExecute := @SendOverAPI;
end;

Procedure SendOverAPI(Sender:TComponent);
var
 mSite:TSiteForm;
 mBO, mIORowBO, mIssuedOrderBO:TNxCustomBusinessObject;
 mInputParams:TNxParameters;
 mParam:TNxParameter;
 mImportMan: TNxDocumentImportManager;
 mIORows:TNxCustomBusinessMonikerCollection;
 i,j,k:integer;
 mOS:TNxCustomObjectSpace;
 mOrderList, mIOList:TStringList;
 mMessage, mReceivedOrderCZ_ID, mFirm_ID, mErrorMessage:string;
 mContinue:boolean;
 mLogJSON:TJSONSuperObject;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 mOrderList:=TStringList.Create;
 TDynSiteForm(mSite).List.GetSelectedId(mOrderList);
 mContinue:=True;
 mErrorMessage:='';
 mLogJSON:=TJSONSuperObject.Create;
 mFirm_ID:=mOS.SQLSelectFirstAsString('Select id from firms where firm_id is null and hidden='
              +QuotedStr('N')+' and orgidentnumber='+QuotedStr('26730804'),'');
 if mOrderList.Count>0 then begin
   if NxMessageBox('Dotaz','Přejete si vytvořit z '+IntToStr(mOrderList.count)+' objednávek objednávky vydané a poslat do ČR?' , mdConfirm, mdbYesNo, 0, 0, False, mSite)= mrYes then begin
      WaitWin.StartProgress('Kontroluji nastaveni ...', '', mOrderList.Count);
      for i:=0 to mOrderList.count-1 do begin
        mBO:=mOS.CreateObject(Class_ReceivedOrder);
        mBO.Load(mOrderList.Strings[i], nil);
        if NxIsEmptyOID(mBO.GetFieldValueAsString('DocQueue_ID.U_IssuedOrderDQID')) then begin
          mContinue:=False;
          mMessage:=mMessage+NxCrLf+'Dokladová řada '+mBO.GetFieldValueAsString('DocQueue_ID.Code')+' nemá nastavenou řadu objednávek na SK.';
        end;
        mbo.free;
        WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(mOrderList.Count));
        WaitWin.StepIt;
      end;
      WaitWin.Stop;
      if not(mContinue) then begin
        NxShowSimpleMessage(mMessage,mSite);
        exit;
      end else begin
        mIOList:=TStringList.Create;
        WaitWin.StartProgress('Vytvářím a odesílám ...', '', mOrderList.Count);
        for i:=0 to mOrderList.count-1 do begin
           mBO:=mOS.CreateObject(Class_ReceivedOrder);
           mBO.Load(mOrderList.Strings[i], nil);
           mInputParams := TNxParameters.Create;
           mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
           mParam.AsString:=mBO.GetFieldValueAsString('DocQueue_ID.U_IssuedOrderDQID');
           mImportMan := NxCreateDocumentImportManager(mOS, Class_ReceivedOrder, Class_IssuedOrder);
           Try
              mImportMan.AddInputDocument(mBO.OID);
              mImportMan.LoadParams(mInputParams);
              mImportMan.Execute;
              mImportMan.CheckOutputDocument;
              if Assigned(mImportMan.OutputDocument) then begin
                mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', mBO.GetFieldValueAsString('DocQueue_ID.U_IssuedOrderDQID'));
                mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID', mFirm_ID);
                mImportMan.OutputDocument.SetFieldValueAsString('Description',mBO.GetFieldValueAsString('Description'));
                mImportMan.OutputDocument.SetFieldValueAsBoolean('Confirmed',true);
                mImportMan.OutputDocument.SetFieldValueAsInteger('TradeType',2);
                mImportMan.OutputDocument.SetFieldValueAsString('IntrastatDeliveryTerm_ID','D000000000');
                mImportMan.OutputDocument.SetFieldValueAsString('IntrastatTransactionType_ID','1000000000');
                mImportMan.OutputDocument.SetFieldValueAsString('IntrastatTransportationType_ID','2000000000');
                mImportMan.OutputDocument.SetFieldValueAsString('Country_ID','00000CZ000');
                mImportMan.OutputDocument.SetFieldValueAsString('U_SK_ReceivedOrder_DisplayName', mBO.DisplayName);
                mIORows:=mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
                for j:=0 to mIORows.count-1 do begin
                  mIORowBO:=mIORows.BusinessObject[j];
                  if mIORowBO.GetFieldValueAsInteger('RowType')=3 then begin
                    if mIORowBO.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')='~000000002' then mIORowBO.MarkForDelete;
                  end;
                end;
                mImportMan.OutputDocument.Save;
                mIssuedOrderBO:=mImportMan.OutputDocument;
                //mImportMan.free;
              end;
              if Process_API_IssuedOrder(mIssuedOrderBO, mLogJSON, mReceivedOrderCZ_ID) then begin
                mErrorMessage:=mErrorMessage+mLogJSON.S['error'];
                mIOList.add(QuotedStr(mIssuedOrderBO.OID));
              end;

              //Result.S['IODisplayName']:=mImportMan.OutputDocument.DisplayName;
           except
              if NxGetActualUserID_1(mIssuedOrderBO)='~S00000102' then NxShowSimpleMessage(ExceptionMessage,msite);
           end;
           mBO.SetFieldValueAsString('X_logistik_ID',NxGetActualUserID_1(mBO));
           mbo.save;
           mbo.free;
        WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(mOrderList.Count));
        WaitWin.StepIt;
      end;
      WaitWin.Stop;
      end;
      if not(NxIsBlank(mErrorMessage)) then NxShowSimpleMessage(mErrorMessage,msite);
      if mIOList.count>0 then
       mSite.ShowSite(Site_IssuedOrders,true,'QueryByUserDynSQLCondition;A.ID in ('+mIOList.DelimitedText+')');
   end;
 end;

end;


begin
end.