procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actPLMFromOP';
  mAction.Caption := '## Generuje výrobu z OP ##';
  mAction.Hint := 'Vygeneruje výrobu z celé objednávky';
  mAction.Category := 'tabList';
  mAction.OnExecute := @CreateCompletePLM;

  mAction2 := Self.GetNewAction;
  mAction2.ShowControl := True;
  mAction2.ShowMenuItem := True;
  mAction2.Name := 'actPLMFromSelRows';
  mAction2.Caption := '## Generuje výrobu z OP ##';
  mAction2.Hint := 'Vygeneruje výrobu z celé objednávky';
  mAction2.Category := 'tabDetail';
  mAction2.OnExecute := @CreatePLMFromSelRows;
end;

procedure _CanDelete_Hook(Self: TDynSiteForm; var ACanDelete: Boolean);
var
 mCount:integer;
begin
  mCount:=Self.BaseObjectSpace.SQLSelectFirstAsInteger('Select count(id) from relations where rel_def=1620 and LeftSide_ID='+QuotedStr(TDynSiteForm(self).CurrentObject.OID),0);
  if mCount>0 then begin
    NxShowSimpleMessage('Doklad má již vygenerovanou výrobu, nelze smazat.',Self);
    ACanDelete:=False;
  end;
end;

Procedure CreateCompletePLM(Sender:TComponent);
var
 mSite:TSiteForm;
 mBO, mRowBO, mJobOrderBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mRows:TNxCustomBusinessMonikerCollection;
 mPieceList_ID, mRoutine_ID, mStoreCard_ID, mPOZ_ID, mPeriod_ID, mJobOrder_ID, mRoutineRow_ID:string;
 i,j,k, mPocet, mLabelType, mOperPosindex:integer;
 mPQList, mJOList, mJOQuotedList:TStringList;
 mDavka,mProdQuantity, mCurrProdQuantity:Extended;
 mProduceRequestBO, mRelationBO, mNode, mNodeRow, mOutput, mRoutine, mTempRoutineRow, mMaterial:TNxCustomBusinessObject;
 mNodeRows,mNodes, mRoutines, mMaterials:TNxCustomBusinessMonikerCollection;
 aWar,aErr:string;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 mBO:=TDynSiteForm(mSite).CurrentObject;
 mPQList:=TStringList.Create;
 mJOList:=TStringList.Create;
 if Assigned(mBO) then begin
   if mbo.GetFieldValueAsBoolean('U_DoNotCreatePLM') then begin
    NxShowSimpleMessage('Doklad nejde překlopit do výroby.',mSite);
   end else begin
    if NxMessageBox('Potvrzení', 'Vygenerovat výrobu z '+mbo.DisplayName+'?', mdConfirm, mdbYesNo, 1, nil, False, msite) = mrYes then begin
      mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
      for i:=0 to mRows.count-1 do begin
        mRowBO:=mRows.BusinessObject[i];
        if mRowBO.GetFieldValueAsInteger('RowType')=3 then begin
        mPOZ_ID:=mOS.SQLSelectFirstAsString('Select id from plmproducerequests where storecard_id='+QuotedStr(mRowBO.GetFieldValueAsString('StoreCard_ID'))+
                                            ' and X_OrderNumber='+QuotedStr(mbo.DisplayName),'');
        if mRowBO.GetFieldValueAsBoolean('StoreCard_ID.IsProduct') and NxIsEmptyOID(mPOZ_ID) then begin
            mStoreCard_ID:=mRowBO.GetFieldValueAsString('StoreCard_ID');
            mPieceList_ID:=mOS.SQLSelectFirstAsString('Select id from plmpiecelists where storecard_id='+QuotedStr(mStoreCard_ID),'');
            mRoutine_ID:=mOS.SQLSelectFirstAsString('Select id from plmroutines where storecard_id='+QuotedStr(mStoreCard_ID),'');
            if NxIsEmptyOID(mPieceList_ID) then begin
              NxShowSimpleMessage('Skladová karta '+mRowBO.GetFieldValueAsString('StoreCard_ID.Name')+' nemá kusovník, ukončuji.',mSite);
              exit;
            end;
            if NxIsEmptyOID(mRoutine_ID) then begin
              NxShowSimpleMessage('Skladová karta '+mRowBO.GetFieldValueAsString('StoreCard_ID.Name')+' nemá technologický postup, ukončuji.',mSite);
              exit;
            end;
          end;
        end;
      end;
     for i:=0 to mRows.Count-1 do begin
        mRowBO:=mRows.BusinessObject[i];
        if mRowBO.GetFieldValueAsInteger('RowType')=3 then begin
          if mRowBO.GetFieldValueAsBoolean('StoreCard_ID.IsProduct') then begin
            mOperPosindex:=0;
            mLabelType:=0;
            mStoreCard_ID:=mRowBO.GetFieldValueAsString('StoreCard_ID');
            mCurrProdQuantity:=mOS.SQLSelectFirstAsExtended('select sum(pq.quantity) from plmproducerequests pq '+
                                                            'left join relations r on r.rightside_id=pq.id '+
                                                            'left join receivedorders ro on ro.id=r.leftside_id '+
                                                            'where r.rel_def=1620 and pq.storecard_id='+QuotedStr(mStoreCard_ID)+' and ro.id='+QuotedStr(mBO.OID),0);
            mDavka:=mRowBO.GetFieldValueAsFloat('StoreCard_ID.X_davka_sici');
            if mRowBO.GetFieldValueAsFloat('Quantity')<mDavka then mDavka:=mRowBO.GetFieldValueAsFloat('Quantity');
            if mDavka=0 then mDavka:=mRowBO.GetFieldValueAsFloat('Quantity');
            //mProdQuantity:=mdavka*(Trunc((mRowBO.GetFieldValueAsFloat('Quantity'))/mDavka)+1);
            mProdQuantity:=mdavka*(Trunc((mRowBO.GetFieldValueAsFloat('Quantity'))/mDavka));
            mProdQuantity:=mProdQuantity-mCurrProdQuantity;
            mPocet:= trunc(mProdQuantity/mDavka);
            for j:=1 to mPocet do begin
               // vytvoření výroby na řádek a udělání vazby
               try
                mProduceRequestBO:=mOS.CreateObject(Class_PLMProduceRequest);
                mProduceRequestBO.New;
                mProduceRequestBO.Prefill;
                mProduceRequestBO.SetFieldValueAsString('DocQueue_ID','~S00000206');
                if mBO.GetFieldValueAsString('DocQueue_ID.Code')='SOPMPI' then mProduceRequestBO.SetFieldValueAsString('DocQueue_ID','~S00000801');
                mProduceRequestBO.SetFieldValueAsString('Firm_ID',mBO.GetFieldValueAsString('Firm_ID'));
                mProduceRequestBO.SetFieldValueAsString('Store_ID',mRowBO.GetFieldValueAsString('Store_ID'));
                mProduceRequestBO.SetFieldValueAsString('Division_ID',mRowBO.GetFieldValueAsString('Division_ID'));
                mProduceRequestBO.SetFieldValueAsDateTime('Schedule$DATE',mBO.GetFieldValueAsDateTime('X_termin_dodani'));
                mProduceRequestBO.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
                mProduceRequestBO.SetFieldValueAsFloat('Quantity',mDavka);
                mProduceRequestBO.SetFieldValueAsFloat('CorrectedQuantity',mDavka);
                mProduceRequestBO.SetFieldValueAsString('X_orderNumber', mbo.DisplayName);
                if (mBO.GetFieldValueAsString('DocQueue_ID.Code')='SOPMPI') and not(NxIsEmptyOID(mRowBO.GetFieldValueAsString('X_PL_StoreCard_ID'))) then begin
                    mNodes := mProduceRequestBO.GetLoadedCollectionMonikerForFieldCode(mProduceRequestBO.GetFieldCode('Rows'));
                    if mNodes.Count > 0 then begin
                      mNode := mNodes.BusinessObject[0];
                    end else begin
                      RaiseException('Požadavek nezaložil základní uzel stromu');
                    end;
                      mNodeRows := mNode.GetLoadedCollectionMonikerForFieldCode(mNode.GetFieldCode('Rows'));
                      mNodeRow := mNodeRows.AddNewObject;
                      mNodeRow.Prefill;
                      mNodeRow.SetFieldValueAsInteger('Issue', 0);
                      mNodeRow.SetFieldValueAsString('StoreCard_ID', mRowBO.GetFieldValueAsString('X_PL_StoreCard_ID'));
                      mNodeRow.SetFieldValueAsFloat('InputItem_ID.Quantity', 1);
                      mNodeRow.SetFieldValueAsBoolean('InputItem_ID.AllowMix', true);
                      mLabelType:=mRowBO.GetFieldValueAsInteger('X_PL_StoreCard_ID.X_Label_Type');
                      if mLabelType>0 then begin
                        mRoutineRow_ID:=mOS.SQLSelectFirstAsString('select r2.id from plmroutines r left join plmroutines2 r2 on r.id=r2.parent_id where r.storecard_id='
                                                                   +QuotedStr(mRowBO.GetFieldValueAsString('X_PL_StoreCard_ID'))+' and r.revided_id is null','');
                        mOperPosindex:=mOS.SQLSelectFirstAsInteger('Select r2.posindex from plmroutines r left join plmroutines2 r2 on r.id=r2.parent_id where r.storecard_id='
                                                                   +QuotedStr(mStoreCard_ID)+' and r.revided_id is null and r2.X_label_type='+IntToStr(mLabelType),0);
                        if not(NxIsEmptyOID(mRoutineRow_ID)) and (mOperPosindex>0) then begin
                           mOutput := mNode.GetMonikerForFieldCode(mNode.GetFieldCode('OutputItem_ID')).BusinessObject;
                           mRoutines := mOutput.GetLoadedCollectionMonikerForFieldCode(mOutput.GetFieldCode('PLMReqRoutines'));
                           for k:=0 to mRoutines.count-1 do begin
                             mRoutine:=mRoutines.BusinessObject[k];
                             if mRoutine.GetFieldValueAsFloat('Posindex')>mOperPosindex then mRoutine.SetFieldValueAsFloat('PosIndex',mRoutine.GetFieldValueAsFloat('Posindex')+2);
                           end;
                            mTempRoutineRow:=mOS.CreateObject(Class_PLMRoutinesRow);
                            mTempRoutineRow.load(mRoutineRow_ID,nil);
                            mRoutine := mRoutines.AddNewObject;
                            mRoutine.Prefill;
                            mRoutine.SetFieldValueAsString('Title', mTempRoutineRow.GetFieldValueAsString('Title'));
                            mRoutine.SetFieldValueAsString('Note', mTempRoutineRow.GetFieldValueAsString('Note'));
                            mRoutine.SetFieldValueAsBoolean('Ongoing', mTempRoutineRow.GetFieldValueAsBoolean('OnGoing'));
                            mRoutine.SetFieldValueAsBoolean('Batch', mTempRoutineRow.GetFieldValueAsBoolean('Batch'));
                            mRoutine.SetFieldValueAsString('SalaryClass_ID', mTempRoutineRow.GetFieldValueAsString('SalaryClass_ID'));
                            mRoutine.SetFieldValueAsString('WorkPlace_ID', mTempRoutineRow.GetFieldValueAsString('WorkPlace_ID'));
                            mRoutine.SetFieldValueAsFloat('TAC', mTempRoutineRow.GetFieldValueAsFloat('TAC'));
                            mRoutine.SetFieldValueAsInteger('TACUnit', mTempRoutineRow.GetFieldValueAsInteger('TACUnit'));
                            mRoutine.SetFieldValueAsFloat('TBC', mTempRoutineRow.GetFieldValueAsFloat('TBC'));
                            mRoutine.SetFieldValueAsInteger('TBCUnit', mTempRoutineRow.GetFieldValueAsInteger('TBCUnit'));
                            mRoutine.SetFieldValueAsFloat('PosIndex',mOperPosindex+1);
                            mRoutine.SetFieldValueAsBoolean('Finished', false);
                            mMaterials:=mRoutine.GetLoadedCollectionMonikerForFieldCode(mRoutine.GetFieldCode('Materials'));
                            mMaterial:=mMaterials.AddNewObject;
                            mMaterial.Prefill;
                            mMaterial.SetFieldValueAsString('StoreCard_ID',mRowBO.GetFieldValueAsString('X_PL_StoreCard_ID'));
                            mMaterial.SetFieldValueAsFloat('Quantity',1);
                        end;
                      end;
                end;
                mProduceRequestBO.Save;
                mPOZ_ID:=mProduceRequestBO.OID;
                mPeriod_ID:=mProduceRequestBO.GetFieldValueAsString('Period_ID');
                mProduceRequestBO.free;
               Except
                NxShowSimpleMessage('Něco se nepovedlo: '+#13#10+ExceptionMessage,mSite);
               end;
               if not(NxIsEmptyOID(mPOZ_ID)) then begin
                 mRelationBO:=mOS.CreateObject(Class_Relation);
                 mRelationBO.New;
                 mRelationBO.prefill;
                 mRelationBO.SetFieldValueAsString('LeftSide_ID',mBO.OID);
                 mRelationBO.SetFieldValueAsString('RightSide_ID',mPOZ_ID);
                 mRelationBO.SetFieldValueAsInteger('Rel_Def',1620);
                 mRelationBO.save;
                 mRelationBO.free;
                 mRelationBO:=mOS.CreateObject(Class_Relation);
                 mRelationBO.New;
                 mRelationBO.prefill;
                 mRelationBO.SetFieldValueAsString('RightSide_ID',mBO.OID);
                 mRelationBO.SetFieldValueAsString('LeftSide_ID',mPOZ_ID);
                 mRelationBO.SetFieldValueAsInteger('Rel_Def',1621);
                 mRelationBO.save;
                 mRelationBO.free;

                 mProduceRequestBO:=mOS.CreateObject(Class_PLMProduceRequest);
                 mProduceRequestBO.Load(mPOZ_ID,nil);
                 if mBO.GetFieldValueAsString('DocQueue_ID.Code')='SOPMP' then
                  TNxPLMProduceRequest(mProduceRequestBO).GenerateJobOrder('~S00000207' ,mPeriod_ID,'1000000101','~S00000208','9000000101',aWar,aErr);
                 if mBO.GetFieldValueAsString('DocQueue_ID.Code')='SOPMPI' then
                  TNxPLMProduceRequest(mProduceRequestBO).GenerateJobOrder('~S00000802' ,mPeriod_ID,'1000000101','~S00000208','9000000101',aWar,aErr);
                 mProduceRequestBO.free;
                 mProduceRequestBO:=mOS.CreateObject(Class_PLMProduceRequest);
                 mProduceRequestBO.Load(mPOZ_ID,nil);
                 mJobOrder_ID:=mProduceRequestBO.GetFieldValueAsString('JobOrder_ID');
                 mProduceRequestBO.free;
                 mJOList.Add(QuotedStr(mJobOrder_ID));
                 // zakomentováno 4.8.2025 požadavek pan Davídek
                 {mJobOrderBO:=mOS.CreateObject(Class_PLMJobOrder);
                 mJobOrderBO.Load(mJobOrder_ID,nil);
                 TNxPLMJobOrder(mJobOrderBO).Start(aWar,aErr);
                 mJobOrderBO.save;  }
               end;
               // konec výroby
            end;
          end;
        end;
     end;
   end;
   if mJOList.Count>0 then begin
    if NxMessageBox('Potvrzení', 'Zobrazit vygenerovanou výrobu?', mdConfirm, mdbYesNo, 1, nil, False, msite) = mrYes then begin
      mSite.ShowSite(Site_PLMJobOrders,true,'QueryByUserDynSQLCondition;A.ID in ('+mJOList.DelimitedText+')');
    end;
   end;
  end;
 end;
end;

Procedure CreatePLMFromSelRows(Sender:TComponent);
var
 mSite:TSiteForm;
 mBO, mRowBO:TNxCustomBusinessObject;
 mList:TStringList;
 mOS:TNxCustomObjectSpace;
 mGRows:TMultiGrid;
 i,j,k, mPocet, mLabelType, mOperPosindex:Integer;
 mStoreCard_ID, mPiecelist_ID, mRoutine_ID, mPOZ_ID, mPeriod_ID, mJobOrder_ID, mRoutineRow_ID:string;
 mPQList, mJOList, mJOQuotedList:TStringList;
 mDavka,mProdQuantity, mCurrProdQuantity:Extended;
 mProduceRequestBO, mRelationBO, mNode, mNodeRow, mOutput, mRoutine, mTempRoutineRow, mMaterial:TNxCustomBusinessObject;
 mNodeRows,mNodes, mRoutines, mMaterials:TNxCustomBusinessMonikerCollection;
 aWar,aErr:string;
begin
 mSite:=TComponent(Sender).DynSite;
 mJOList:=TStringList.Create;
 mBO:=TDynSiteForm(mSite).CurrentObject;
 if Assigned(mBO) then begin
  if mbo.GetFieldValueAsBoolean('U_DoNotCreatePLM') then begin
    NxShowSimpleMessage('Doklad nejde překlopit do výroby.',mSite);
   end else begin
    mOS:=mbo.ObjectSpace;
    mList:=TStringList.create;
    mGRows :=  TMultiGrid(mSite.FindChildControl('tabRows.grdRows'));
    if Assigned(mGRows) then mGRows.FillListFromSelectedRows_1(mList,false);
    if mList.count=0 then begin
      NxShowSimpleMessage('Není označen ani jeden řádek.',msite);
    end;
    if mlist.count>0 then begin
      for i:=0 to mList.count-1 do begin
        mRowBO:=mOS.CreateObject(Class_ReceivedOrderRow);
        mRowBO.load(mList.Strings[i],nil);
        if mRowBO.GetFieldValueAsInteger('RowType')=3 then begin
          if mRowBO.GetFieldValueAsBoolean('StoreCard_ID.IsProduct') then begin
            mStoreCard_ID:=mRowBO.GetFieldValueAsString('StoreCard_ID');
            mPieceList_ID:=mOS.SQLSelectFirstAsString('Select id from plmpiecelists where storecard_id='+QuotedStr(mStoreCard_ID),'');
            mRoutine_ID:=mOS.SQLSelectFirstAsString('Select id from plmroutines where storecard_id='+QuotedStr(mStoreCard_ID),'');
            if NxIsEmptyOID(mPieceList_ID) then begin
              NxShowSimpleMessage('Skladová karta '+mRowBO.GetFieldValueAsString('StoreCard_ID.Name')+' nemá kusovník, ukončuji.',mSite);
              exit;
            end;
            if NxIsEmptyOID(mRoutine_ID) then begin
              NxShowSimpleMessage('Skladová karta '+mRowBO.GetFieldValueAsString('StoreCard_ID.Name')+' nemá technologický postup, ukončuji.',mSite);
              exit;
            end;
          end;
        end;
      end;
      for i:=0 to mList.count-1 do begin
        mRowBO:=mOS.CreateObject(Class_ReceivedOrderRow);
        mRowBO.load(mList.Strings[i],nil);
        mPOZ_ID:=mOS.SQLSelectFirstAsString('Select id from plmproducerequests where storecard_id='+QuotedStr(mRowBO.GetFieldValueAsString('StoreCard_ID'))+
                                            ' and X_OrderNumber='+QuotedStr(mbo.DisplayName),'');
        if mRowBO.GetFieldValueAsBoolean('StoreCard_ID.IsProduct') and NxIsEmptyOID(mPOZ_ID) then begin
            mStoreCard_ID:=mRowBO.GetFieldValueAsString('StoreCard_ID');
            mCurrProdQuantity:=mOS.SQLSelectFirstAsExtended('select sum(pq.quantity) from plmproducerequests pq '+
                                                            'left join relations r on r.rightside_id=pq.id '+
                                                            'left join receivedorders ro on ro.id=r.leftside_id '+
                                                            'where r.rel_def=1620 and pq.storecard_id='+QuotedStr(mStoreCard_ID)+' and ro.id='+QuotedStr(mBO.OID),0);
            mDavka:=mRowBO.GetFieldValueAsFloat('StoreCard_ID.X_davka_sici');
            if mDavka=0 then mDavka:=1;
            mProdQuantity:=mdavka*(Trunc((mRowBO.GetFieldValueAsFloat('Quantity'))/mDavka));
            mProdQuantity:=mProdQuantity-mCurrProdQuantity;
            mPocet:= trunc(mProdQuantity/mDavka);
            //NxShowSimpleMessage('dav'+FloatToStr(mDavka)+'   prodq '+FloatToStr(mProdQuantity)+' vyrobeno '+FloatToStr(mCurrProdQuantity),mSite);
            for j:=1 to mPocet do begin
               // vytvoření výroby na řádek a udělání vazby
               try
                mProduceRequestBO:=mOS.CreateObject(Class_PLMProduceRequest);
                mProduceRequestBO.New;
                mProduceRequestBO.Prefill;
                mProduceRequestBO.SetFieldValueAsString('DocQueue_ID','~S00000206');
                if mBO.GetFieldValueAsString('DocQueue_ID.Code')='SOPMPI' then mProduceRequestBO.SetFieldValueAsString('DocQueue_ID','~S00000801');
                mProduceRequestBO.SetFieldValueAsString('Firm_ID',mBO.GetFieldValueAsString('Firm_ID'));
                mProduceRequestBO.SetFieldValueAsString('Store_ID',mRowBO.GetFieldValueAsString('Store_ID'));
                mProduceRequestBO.SetFieldValueAsString('Division_ID',mRowBO.GetFieldValueAsString('Division_ID'));
                mProduceRequestBO.SetFieldValueAsDateTime('Schedule$DATE',mBO.GetFieldValueAsDateTime('X_termin_dodani'));
                mProduceRequestBO.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
                mProduceRequestBO.SetFieldValueAsFloat('Quantity',mDavka);
                mProduceRequestBO.SetFieldValueAsFloat('CorrectedQuantity',mDavka);
                mProduceRequestBO.SetFieldValueAsString('X_OrderNumber',mbo.DisplayName);
                if (mBO.GetFieldValueAsString('DocQueue_ID.Code')='SOPMPI') and not(NxIsEmptyOID(mRowBO.GetFieldValueAsString('X_PL_StoreCard_ID'))) then begin
                    mNodes := mProduceRequestBO.GetLoadedCollectionMonikerForFieldCode(mProduceRequestBO.GetFieldCode('Rows'));
                    if mNodes.Count > 0 then begin
                      mNode := mNodes.BusinessObject[0];
                    end else begin
                      RaiseException('Požadavek nezaložil základní uzel stromu');
                    end;
                    mNodeRows := mNode.GetLoadedCollectionMonikerForFieldCode(mNode.GetFieldCode('Rows'));
                      mNodeRow := mNodeRows.AddNewObject;
                      mNodeRow.Prefill;
                      mNodeRow.SetFieldValueAsInteger('Issue', 0);
                      mNodeRow.SetFieldValueAsString('StoreCard_ID', mRowBO.GetFieldValueAsString('X_PL_StoreCard_ID'));
                      mNodeRow.SetFieldValueAsFloat('InputItem_ID.Quantity', 1);
                      mNodeRow.SetFieldValueAsBoolean('InputItem_ID.AllowMix', true);
                      mLabelType:=mRowBO.GetFieldValueAsInteger('X_PL_StoreCard_ID.X_Label_Type');
                      if mLabelType>0 then begin
                        mRoutineRow_ID:=mOS.SQLSelectFirstAsString('select r2.id from plmroutines r left join plmroutines2 r2 on r.id=r2.parent_id where r.storecard_id='
                                                                   +QuotedStr(mRowBO.GetFieldValueAsString('X_PL_StoreCard_ID'))+' and r.revided_id is null','');
                        mOperPosindex:=mOS.SQLSelectFirstAsInteger('Select r2.posindex from plmroutines r left join plmroutines2 r2 on r.id=r2.parent_id where r.storecard_id='
                                                                   +QuotedStr(mStoreCard_ID)+' and r.revided_id is null and r2.X_label_type='+IntToStr(mLabelType),0);
                        if not(NxIsEmptyOID(mRoutineRow_ID)) and (mOperPosindex>0) then begin
                           mOutput := mNode.GetMonikerForFieldCode(mNode.GetFieldCode('OutputItem_ID')).BusinessObject;
                           mRoutines := mOutput.GetLoadedCollectionMonikerForFieldCode(mOutput.GetFieldCode('PLMReqRoutines'));
                           for k:=0 to mRoutines.count-1 do begin
                             mRoutine:=mRoutines.BusinessObject[k];
                             if mRoutine.GetFieldValueAsFloat('Posindex')>mOperPosindex then mRoutine.SetFieldValueAsFloat('PosIndex',mRoutine.GetFieldValueAsFloat('Posindex')+2);
                           end;
                            mTempRoutineRow:=mOS.CreateObject(Class_PLMRoutinesRow);
                            mTempRoutineRow.load(mRoutineRow_ID,nil);
                            mRoutine := mRoutines.AddNewObject;
                            mRoutine.Prefill;
                            mRoutine.SetFieldValueAsString('Title', mTempRoutineRow.GetFieldValueAsString('Title'));
                            mRoutine.SetFieldValueAsString('Note', mTempRoutineRow.GetFieldValueAsString('Note'));
                            mRoutine.SetFieldValueAsBoolean('Ongoing', mTempRoutineRow.GetFieldValueAsBoolean('OnGoing'));
                            mRoutine.SetFieldValueAsBoolean('Batch', mTempRoutineRow.GetFieldValueAsBoolean('Batch'));
                            mRoutine.SetFieldValueAsString('SalaryClass_ID', mTempRoutineRow.GetFieldValueAsString('SalaryClass_ID'));
                            mRoutine.SetFieldValueAsString('WorkPlace_ID', mTempRoutineRow.GetFieldValueAsString('WorkPlace_ID'));
                            mRoutine.SetFieldValueAsFloat('TAC', mTempRoutineRow.GetFieldValueAsFloat('TAC'));
                            mRoutine.SetFieldValueAsInteger('TACUnit', mTempRoutineRow.GetFieldValueAsInteger('TACUnit'));
                            mRoutine.SetFieldValueAsFloat('TBC', mTempRoutineRow.GetFieldValueAsFloat('TBC'));
                            mRoutine.SetFieldValueAsInteger('TBCUnit', mTempRoutineRow.GetFieldValueAsInteger('TBCUnit'));
                            mRoutine.SetFieldValueAsFloat('PosIndex',mOperPosindex+1);
                            mRoutine.SetFieldValueAsBoolean('Finished', false);
                            mMaterials:=mRoutine.GetLoadedCollectionMonikerForFieldCode(mRoutine.GetFieldCode('Materials'));
                            mMaterial:=mMaterials.AddNewObject;
                            mMaterial.Prefill;
                            mMaterial.SetFieldValueAsString('StoreCard_ID',mRowBO.GetFieldValueAsString('X_PL_StoreCard_ID'));
                            mMaterial.SetFieldValueAsFloat('Quantity',1);
                        end;
                      end;
                end;
                mProduceRequestBO.Save;
                mPOZ_ID:=mProduceRequestBO.OID;
                mPeriod_ID:=mProduceRequestBO.GetFieldValueAsString('Period_ID');
                mProduceRequestBO.free;
               Except
                NxShowSimpleMessage('Něco se nepovedlo: '+#13#10+ExceptionMessage,mSite);
               end;
               if not(NxIsEmptyOID(mPOZ_ID)) then begin
                 mRelationBO:=mOS.CreateObject(Class_Relation);
                 mRelationBO.New;
                 mRelationBO.prefill;
                 mRelationBO.SetFieldValueAsString('LeftSide_ID',mBO.OID);
                 mRelationBO.SetFieldValueAsString('RightSide_ID',mPOZ_ID);
                 mRelationBO.SetFieldValueAsInteger('Rel_Def',1620);
                 mRelationBO.save;
                 mRelationBO.free;
                 mRelationBO:=mOS.CreateObject(Class_Relation);
                 mRelationBO.New;
                 mRelationBO.prefill;
                 mRelationBO.SetFieldValueAsString('RightSide_ID',mBO.OID);
                 mRelationBO.SetFieldValueAsString('LeftSide_ID',mPOZ_ID);
                 mRelationBO.SetFieldValueAsInteger('Rel_Def',1621);
                 mRelationBO.save;
                 mRelationBO.free;

                 mProduceRequestBO:=mOS.CreateObject(Class_PLMProduceRequest);
                 mProduceRequestBO.Load(mPOZ_ID,nil);
                 if mBO.GetFieldValueAsString('DocQueue_ID.Code')='SOPMP' then
                  TNxPLMProduceRequest(mProduceRequestBO).GenerateJobOrder('~S00000207' ,mPeriod_ID,'1000000101','~S00000208','9000000101',aWar,aErr);
                 if mBO.GetFieldValueAsString('DocQueue_ID.Code')='SOPMPI' then
                  TNxPLMProduceRequest(mProduceRequestBO).GenerateJobOrder('~S00000802' ,mPeriod_ID,'1000000101','~S00000208','9000000101',aWar,aErr);
                 mProduceRequestBO.free;
                 mProduceRequestBO:=mOS.CreateObject(Class_PLMProduceRequest);
                 mProduceRequestBO.Load(mPOZ_ID,nil);
                 mJobOrder_ID:=mProduceRequestBO.GetFieldValueAsString('JobOrder_ID');
                 mProduceRequestBO.free;
                 mJOList.Add(QuotedStr(mJobOrder_ID));
               end;
               // konec výroby
            end;
          end;
      end;
    end;
   if mJOList.Count>0 then begin
    if NxMessageBox('Potvrzení', 'Zobrazit vygenerovanou výrobu?', mdConfirm, mdbYesNo, 1, nil, False, msite) = mrYes then begin
      mSite.ShowSite(Site_PLMJobOrders,true,'QueryByUserDynSQLCondition;A.ID in ('+mJOList.DelimitedText+')');
    end;
   end;
  end;
 end;
 mJOList.free;
end;

begin
end.