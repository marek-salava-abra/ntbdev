uses 'eu.abra.masa.zjp.PLM.lib', 'eu.abra.masa.zjp.PLM.VMV', 'eu.abra.masa.zjp.PLM.PL', 'eu.abra.masa.zjp.PLM.ZobrazData';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mmAction: TMultiAction;
  mAction: TAction;
begin
  mmAction := Self.GetNewMultiAction;
  mmAction.ShowControl := True;
  mmAction.ShowMenuItem := True;
  mmAction.Caption := 'Generuj Výrobu';
  mmAction.Items.Add('Generuj Výrobu');
  //mAction.Items.Add('Revize');
  mmAction.Hint := 'Vygeneruje POZ a VYP';
  mmAction.Category := 'tabList';
  mmAction.OnExecuteItem := @ImportData;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Vydat materiál ZJP';
  mAction.ShortCut := TextToShortCut('Ctrl+D'); //16450;
  mAction.Hint := 'Vydej materiál na výrobní dávku';
  mAction.Category := 'tabList';
  mAction.OnExecute := @CreateVMV;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Zadat pálení ZJP';
  mAction.Hint := 'Zadej práci';
  mAction.Category := 'tabList';
  mAction.OnExecute := @CreateWT;

  {mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Zadat ohyb FERBO';
  mAction.Hint := 'Zadej práci';
  mAction.Category := 'tabList';
  mAction.OnExecute := @CreateWTO;  }

  mmAction := Self.GetNewMultiAction;
  mmAction.ShowControl := True;
  mmAction.ShowMenuItem := True;
  mmAction.Caption := 'Zobraz detail';
  mmAction.Items.Add('Zobraz detail');
  mmAction.Items.Add('Zobraz detail OP');
  //mAction.Items.Add('Revize');
  mmAction.Hint := 'Zobrazí vazební doklady typu objednávka přijatá a výrobní příkaz';
  mmAction.Category := 'tabList';
  mmAction.OnExecuteItem := @ShowDetail;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Smaž výrobu';
  mAction.Hint := 'Smaže vygenerované VYP a POZ, ';
  mAction.Category := 'tabList';
  mAction.OnExecute := @DeletePLM;

end;

Procedure DeletePLM(Sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mBO, mJobOrder,mPOZBO,mFPBO, mVMVBO, mPHVBO, mOperation:TNxCustomBusinessObject;
 mVYPList, mPOZList, mSDList,mOPList,mVMVList, mDLList:TStringList;
 i,j,k,l:integer;
 mPOZ_ID, mVMV_ID, mFP_ID:string;
 mFPRows:TNxCustomBusinessMonikerCollection;
 aWar,aErr:String;
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:=msite.BaseObjectSpace;
 mbo:=TBusRollSiteForm(msite).CurrentObject;
 if Assigned(mBO) then begin
   mVypList:=TStringList.create;
   mPOZList:=TStringList.create;
   mSDList:=TStringList.create;
   mDLList:=TStringList.create;
   mOS.SQLSelect(format('Select sd2.id from storedocuments2 sd2 where sd2.FlowType=''21'' and busorder_id=''%s'' ', [mbo.GetFieldValueAsString('X_BusOrder_ID')]),mDLList);
   if mDLList.count>0 then begin
    NxShowSimpleMessage('Již existují dodací listy se zakázkou '+mbo.GetFieldValueAsString('Code')+'. Ukončuji.',mSite);
    exit;
   end;
   mOS.SqlSelect(format('Select id from plmjoborders where X_davka_id=''%s'' ',[mBO.OID]),mVypList);
    if NxMessageBox('Dotaz', 'Přejete si smazat k zakázce '+mbo.GetFieldValueAsString('CODE')+' '+inttostr(mvyplist.count)+' příkazů?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
        for i:=0 to mVYPList.count-1 do begin
           mJobOrder:=mOS.CreateObject(Class_PLMJobOrder);
           mJobOrder.load(mVYPList.strings[i],nil);
           TNxPLMJobOrder(mJobOrder).FinishCancel(aWar,aErr);
           mOS.SQLExecute(format('Delete from productiontasks2 where parent_id=''%s'' ',[mJobOrder.GetFieldValueAsString('ProductionTask_ID')]));
           mOS.SQLExecute(format('Update storedocuments2 set completeprices=''N'' where productiontask_id=''%s'' and FlowType=''28'' ', [mJobOrder.GetFieldValueAsString('ProductionTask_ID')]));
            mFP_ID:=mOS.SQLSelectFirstAsString(format('Select id from plmfinisheDPRODUCTS where joborder_id=''%s'' ',[mJobOrder.OID]));
            if not(NxIsEmptyOID(mFP_ID)) then begin
              mFPBO:=mOS.CreateObject(Class_PLMFinishedProduct);
              mFPBO.load(mFP_ID,nil);
              mFPRows:=mFPBO.GetLoadedCollectionMonikerForFieldCode(mFPBO.GetFieldCode('Rows'));
              for l:=0 to mFPRows.count-1 do begin
                TNxPLMFinishedProductRow(mFPRows.BusinessObject[l]).CancelReceipt(awar,aErr);
                //NxShowSimpleMessage(awar+'#'+aErr,mSite);
              end;
            end;
       mOPList:=tstringlist.create;
       mOPList.clear;
       mOS.SQLSelect(format('SELECT a.id FROM PLMOperations A JOIN PLMJobOrdersRoutines JOR ON JOR.ID = A.JobOrdersRoutines_ID JOIN PLMJOOutputItems MI ON MI.ID = JOR.Parent_ID '+
                            'JOIN PLMJONodes N ON N.ID = MI.Owner_ID WHERE N.Parent_ID =  ''%s'' ',[mJobOrder.OID]),mOPList);
       if mOPList.count>0 then begin
         for l:=0 to mOPList.count-1 do begin
           mOperation:=mos.CreateObject(Class_PLMOperation);
           mOperation.load(mOPList.strings[l],nil);
           mOperation.Delete;
         end;
       end;
      mVMVList:=TStringList.Create;
      mOS.SQLSelect(format('Select distinct parent_id from storedocuments2 where productiontask_id=''%s'' and flowtype=''27'' ',[mJobOrder.GetFieldValueAsString('ProductionTask_ID')]),mVMVList);
      //NxShowSimpleMessage(IntToStr(mVMVList.Count)+#13#10+format('Select distinct parent_id from storedocuments2 where productiontask_id=''%s'' and flowtype=''27'' ',[mJobOrder.OID]),msite);
      if mVMVList.count>0 then begin
        for l:=0  to mVMVList.count-1 do begin
          try
            mVMVBO:=mOS.CreateObject(Class_MaterialDistribution);
            mVMVBO.Load(mVMVList.Strings[l],nil);
            mVMVBO.Delete;
          except
           NxShowSimpleMessage(ExceptionMessage,msite);
          end;
        end;
      end;
      mPOZ_ID:=mOS.SQLSelectFirstAsString(format('Select id from plmproducerequests where joborder_id=''%s'' ',[mJobOrder.OID]));
      mJobOrder.Delete;
      mPozBO:=mOS.CreateObject(Class_PLMProduceRequest);
      mPozBO.Load(mPOZ_ID,nil);
      mPozbo.Delete;
        end;

        //NxShowSimpleMessage('Smazáno',mSite);
     end;
   mbo.SetFieldValueAsBoolean('X_PLExists',false);
   mbo.SetFieldValueAsBoolean('X_VMVExists',false);
   mbo.save;
   TBusRollSiteForm(mSite).RefreshData;
   TBusRollSiteForm(mSite).DataSet.SeekID(mBO.OID);
   NxShowSimpleMessage('Provedeno',mSite);
 end;
end;



Procedure ImportData(sender:tcomponent);
var
 mSite:TSiteForm;
 mBO, mRowBO, mInputBO, mOperationBO,mOutputBO, mDavkaBO, mStoreCardBO:TNxCustomBusinessObject;
 mRows, mPLRows, mInputs, mOperations, mOutputs:TNxCustomBusinessMonikerCollection;
 i, j, k:integer;
 mRelationOP, mPiecelist, mPiecelistRow, mJobOrder:TNxCustomBusinessObject;
 mJobRequest_ID, mPiecelist_ID, mPLMJobOrder_ID, mMaterial_ID, mString, mJakost:string;
 mNode, mNodeRow, mOutput, mRoutine:TNxCustomBusinessObject;
 mNodes, mNodeRows, mRoutines:TNxCustomBusinessMonikerCollection;
 mJobRequest, mReceivedOrder:TNxCustomBusinessObject;
 aOS:TNxCustomObjectSpace;
 mVYPList, mRelationList, mList, mOrderList:TStringList;
 AWar, AErr:string;
begin
 mSite:=TComponent(sender).BusRollSite;
 aOS:=msite.BaseObjectSpace;
 mbo:=TBusRollSiteForm(msite).CurrentObject;
 mMaterial_ID:='';
 if NxMessageBox('Dotaz', 'Přejete si vygenerovat výrobu?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
    mList:=TStringList.Create;
    for k:=0 to mList.count-1 do begin
    mRowBO:=aos.CreateObject(Class_ReceivedOrderRow);
    mRowBO.Load(mlist.Strings[k],nil);
    mRelationList:=TStringList.Create;
    aos.SQLSelect(format('Select id from relations where leftside_id=''%s'' and rel_def=1620 ',[mrowbo.GetFieldValueAsString('Parent_ID')]),mRelationList);
     if mRelationList.count>0 then begin
      NxShowSimpleMessage('Řádek objednávky má již vytvořen výrobní příkaz. Nemohu automaticky pokračovat.',mSite);
      exit;
     end;
    mRowBO.Free;
    end;
    aos.SQLSelect(format('select id from receivedorders2 where X_davka_id=''%s'' ',[mbo.oid]),mlist);
    if mlist.count=0 then begin
      NxShowSimpleMessage('Dávka neobsahuje žádné řádky. Nemohu automaticky pokračovat.',mSite);
      exit;
    end;
    GetMaterial_ID(mSite,mMaterial_ID);
    if NxIsEmptyOID(mMaterial_ID) then begin
      NxShowSimpleMessage('Není vybrán materiál. Nemohu automaticky pokračovat.',mSite);
      exit;

    end;
    // zapsat do názvu dávky specifikaci ze skladové karty materiálu
    mStoreCardBO:=aos.CreateObject(Class_StoreCard);
    mstorecardbo.Load(mMaterial_ID,nil);
    mJakost:=mStoreCardBO.GetFieldValueAsString('Specification');
    if not(mStoreCardBO.GetFieldValueAsFloat('X_tloustka')=mBO.GetFieldValueAsFloat('X_tloustka')) then begin
       NxShowSimpleMessage('Materiál má jinou tloušťku, než výrobní dávka. Ukončuji.',mSite);
       exit;
    end;
    mStoreCardBO.Free;
    mVYPList:=TStringList.Create;
    for i:=0 to mList.count-1 do begin
      mRowBO:=aos.CreateObject(Class_ReceivedOrderRow);
      mRowBO.Load(mlist.Strings[i],nil);

      if mrowbo.GetFieldValueAsInteger('RowType')=3 then begin
       if mrowbo.GetFieldValueAsBoolean('StoreCard_ID.IsProduct') then begin
         mJobRequest := aOS.CreateObject(Class_PLMProduceRequest);
          mJobRequest.New;
          mJobRequest.Prefill;
          mJobRequest.SetFieldValueAsString('DocQueue_ID', '4EI0000101');
          mJobRequest.SetFieldValueAsString('StoreCard_ID', mrowbo.GetFieldValueAsString('StoreCard_ID'));
          mJobRequest.SetFieldValueAsString('Store_ID',mrowbo.GetFieldValueAsString('Store_ID'));
          mJobRequest.SetFieldValueAsString('Division_ID', mrowbo.GetFieldValueAsString('Division_ID'));
          mJobRequest.SetFieldValueAsString('Firm_ID', mrowbo.GetFieldValueAsString('Parent_ID.Firm_ID'));
          mJobRequest.SetFieldValueAsString('BusOrder_ID', mrowbo.GetFieldValueAsString('BusOrder_ID'));
          mJobRequest.SetFieldValueAsFloat('Quantity',mrowbo.GetFieldValueAsFloat('Quantity'));
          mJobRequest.SetFieldValueAsFloat('CostingQuantity',mrowbo.GetFieldValueAsFloat('Quantity'));
          mJobRequest.SetFieldValueAsString('CostingQUnit',mrowbo.GetFieldValueAsString('StoreCard_ID.MainUnitCode'));
          mJobRequest.SetFieldValueAsFloat('CorrectedQuantity',mrowbo.GetFieldValueAsFloat('Quantity'));
          mJobRequest.SetFieldValueAsString('X_Davka_ID',mrowbo.GetFieldValueAsString('X_davka_ID'));
          mJobRequest.setfieldvalueAsString('X_RORow_ID',mRowBO.OID);
          mJobRequest.SetFieldValueAsBoolean('UpdatePLAndRoutDuringEdit',True);
          mJobRequest.SetFieldValueAsDateTime('Schedule$DATE',mrowbo.GetFieldValueAsDateTime('DeliveryDate$Date'));
          mNodes := mJobRequest.GetLoadedCollectionMonikerForFieldCode(mJobRequest.GetFieldCode('Rows'));
          if mNodes.Count > 0 then begin
            mNode := mNodes.BusinessObject[0];
          end else begin
            RaiseException('Požadavek nezaložil základní uzel stromu');
          end;

          // Hlavní uzel (output, vyráběná položka)
          mNode.SetFieldValueAsString('StoreCard_ID', mrowbo.GetFieldValueAsString('StoreCard_ID'));
          mNode.SetFieldValueAsInteger('Issue', 1);
          mNode.SetFieldValueAsString('OutputItem_ID.RoutineType_ID', '1000000101'); // ruční

          // Inputs
           mNodeRows := mNode.GetLoadedCollectionMonikerForFieldCode(mNode.GetFieldCode('Rows'));


            mNodeRow := mNodeRows.AddNewObject;
            mNodeRow.Prefill;
            mNodeRow.SetFieldValueAsInteger('Issue', 0);
            mNodeRow.SetFieldValueAsString('StoreCard_ID', mMaterial_ID);
            mNodeRow.SetFieldValueAsFloat('InputItem_ID.Quantity', 1);
            mNodeRow.SetFieldValueAsString('InputItem_ID.QUnit', 'kg');
            mNodeRow.SetFieldValueAsFloat('InputItem_ID.UnitQuantity', mrowbo.GetFieldValueAsFloat('U_hmotnost_vyrobek'));
            mNodeRow.SetFieldValueAsBoolean('InputItem_ID.AllowMix', true);


          // Postup
          mOutput := mNode.GetMonikerForFieldCode(mNode.GetFieldCode('OutputItem_ID')).BusinessObject;
          mRoutines := mOutput.GetLoadedCollectionMonikerForFieldCode(mOutput.GetFieldCode('PLMReqRoutines'));


            // Texty
            mRoutine := mRoutines.AddNewObject;
            mRoutine.Prefill;
            mRoutine.SetFieldValueAsString('Title', 'pálení');

            mRoutine.SetFieldValueAsBoolean('Ongoing', true);
            mRoutine.SetFieldValueAsBoolean('Batch', true);
            mRoutine.SetFieldValueAsString('SalaryClass_ID', '1000000101');
            mRoutine.SetFieldValueAsString('WorkPlace_ID', '1000000101');
            mRoutine.SetFieldValueAsFloat('TAC', mRowBO.GetFieldValueAsFloat('U_delka_rezu'));
            mRoutine.SetFieldValueAsInteger('TACUnit', 1);
            mRoutine.SetFieldValueAsBoolean('Finished', true);
            if mJobRequest.GetFieldValueAsFloat('StoreCard_ID.X_PocetOhyb')>0 then mRoutine.SetFieldValueAsBoolean('Finished', false);
            // ohybani)
           if mJobRequest.GetFieldValueAsFloat('StoreCard_ID.X_PocetOhyb')>0 then begin
            mRoutine := mRoutines.AddNewObject;
            mRoutine.Prefill;
            mRoutine.SetFieldValueAsString('Title', 'Ohyb');
            //mRoutine.SetFieldValueAsString('X_BOCode',mrowbo.GetFieldValueAsString('X_davka_ID.Code'));
            mRoutine.SetFieldValueAsBoolean('Ongoing', true);
            mRoutine.SetFieldValueAsBoolean('Batch', true);
            mRoutine.SetFieldValueAsString('SalaryClass_ID', '1000000101');
            mRoutine.SetFieldValueAsString('WorkPlace_ID', '2000000101');
            mRoutine.SetFieldValueAsFloat('TAC', 3600*(mRowBO.GetFieldValueAsFloat('U_pocet_ohybu')*mRowBO.GetFieldValueAsFloat('U_sazba_ohyb')/mRoutine.GetFieldValueAsFloat('WorkPlace_ID.HourlyRate')));
            mRoutine.SetFieldValueAsInteger('TACUnit', 1);
            mRoutine.SetFieldValueAsBoolean('Finished', True);
           end;

          mJobRequest.Save;
          mJobRequest_ID:=mJobRequest.OID;
          mjobrequest.free;
          mRelationOP := aOS.CreateObject('01ZXNDSYDVD135SA02K2CQM5AW');
          try
              MakeRelation(mRelationOP, 1620, mrowbo.GetFieldValueAsString('Parent_ID'), mJobRequest_ID);
              MakeRelation(mRelationOP, 1621,  mJobRequest_ID, mrowbo.GetFieldValueAsString('Parent_ID'));
          finally
              mRelationOP.Free;
          end;
          mPLMJobOrder_ID:=Createjoborder(aOS,mJobRequest_ID);
          if not(NxIsEmptyOID(mPLMJobOrder_ID)) then begin
            mJobOrder:=aos.CreateObject(Class_PLMJobOrder);
            mjoborder.Load(mPLMJobOrder_ID,nil);
            TNxPLMJobOrder(mjoborder).Start(AWar, AErr);
           // mJobOrder.save;
            mjoborder.free;
          end;
          mVYPList.Add(mPLMJobOrder_ID);
       end;
      end;
    end;
    mDavkabo:=aOS.CreateObject('2OW0D2JQZH441AE0FA0A0GKZ4K');
    mdavkabo.load(mbo.oid,nil);
    mdavkabo.SetFieldValueAsString('Name',mJakost);
    mDavkaBO.SetFieldValueAsString('X_StoreCard_ID',mMaterial_ID);
    mDavkaBO.SetFieldValueASBoolean('X_VYPExists',True);
    mdavkabo.save;
    mdavkabo.free;
    {mOrderList:=TStringList.Create;
    aOS.SqlSelect(Format('Select parent_id from receivedorders2 where x_davka_id=''%s'' group by parent_id',[mbo.OID]),mOrderList);
    for j:=0 to mOrderList.Count-1 do begin
      mReceivedOrder:=aOS.CreateObject(Class_ReceivedOrder);
      mReceivedorder.Load(mOrderList.Strings[j],nil);
      if (mReceivedOrder.GetFieldValueAsString('U_State_ID')='1200000101') then begin
        mReceivedOrder.SetFieldValueAsString('U_state_ID','2200000101');
        mReceivedOrder.Save;
      end;
      mReceivedOrder.free;
    end; }
    TBusRollSiteForm(mSite).RefreshData;
    if mVYPList.count>0 then begin
      for j:=0 to mVYPList.count-1 do begin
        if j=0 then mString:=QuotedStr(mVYPList.strings[j]) else mString:=mstring+','+QuotedStr(mVYPList.strings[j]);

      end;
      if NxMessageBox('Dotaz', 'Založil jsem '+IntToStr(mVYPList.count)+' výrobních příkazů. Přejete si je vytisknout?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
       //mSite.ShowSite('Q4EISOIDDKMOLF12IC3WFS0GDS', True, 'QueryByUserDynSQLCondition;A.ID in ('+mString+');Omezení generovaný doklad')
       CFxReportManager.PrintByIDs(msite.SiteContext,mVYPList,'JPGQAKK24CK4F4U5IKVZDJEQL4','94A3000101',rtoPreview,pekPDF,'','');
      end;
    end;
  end;

end;
//
function MakeRelation(ARelation :TNxCustomBusinessObject; ARelDef : integer; ALeftSide_ID : string; ARightSide_ID : string) : string;
begin
  ARelation.New;
  ARelation.SetFieldValueAsString('LEFTSIDE_ID', ALeftSide_ID);
  ARelation.SetFieldValueAsString('RIGHTSIDE_ID', ARightSide_ID);
  ARelation.SetFieldValueAsInteger('REL_DEF', ARelDef);
  ARelation.Save;
  Result := ARelation.OID;
end;

begin
end.