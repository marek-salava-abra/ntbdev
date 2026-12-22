uses 'eu.abra.masa.zjp.PLM.lib', 'eu.abra.masa.zjp.PLM.Split';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mmAction: TMultiAction;
  mAction: TAction;
begin

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Přidat do nové dávky';
  mAction.ShortCut := TextToShortCut('Ctrl+D'); //16450;
  mAction.Hint := 'Přidá do nové výrobní dávky';
  mAction.Category := 'tabList';
  mAction.OnExecute := @CreateDavka;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Přidat do existující dávky';
  mAction.Hint := 'Přidá do existující dávky';
  mAction.Category := 'tabList';
  mAction.OnExecute := @AddDavka;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Vyjmout položku z dávky';
  mAction.Hint := 'Vyjmout položku z dávky';
  mAction.Category := 'tabList';
  mAction.OnExecute := @RemoveDavka;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Rozdělit řádek';
  mAction.Hint := 'Rozdělí řádek na 2';
  mAction.Category := 'tabList';
  mAction.OnExecute := @SplitRow;
  {
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'OHÝBAT';
  mAction.Hint := 'zadá práci pro ohýbání a vznikne dokončený výrobek';
  mAction.Category := 'tabList';
  mAction.OnExecute := @CreateWTO;
  }

end;


procedure CreateDavka(Sender:TObject);
var
 mSite:TSiteForm;
 mList:TStringList;
 i:integer;
 mDavkaBO, mRowBO, mBusOrder:TNxCustomBusinessObject;
 aOS:TNxCustomObjectSpace;
 mTloustka, mHmotnost, mCas:extended;
 mDavka_ID:string;
begin
 mSite:=TComponent(sender).DynSite;
 aOS:=msite.BaseObjectSpace;
 if NxMessageBox('Dotaz', 'Přejete si přidat řádky do nové dávky?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
    mList:=TStringList.Create;
    TDynSiteForm(mSite).List.GetSelectedId(mlist);
    mTloustka:=0;
    for i:=0 to mList.count-1 do begin
      mRowBO:=aos.CreateObject(Class_ReceivedOrderRow);
      mRowBO.Load(mlist.strings[i],nil);
      if not(NxIsEmptyOID(mRowBO.GetFieldValueAsString('X_davka_ID'))) then begin
          NxShowSimpleMessage('Řádek se skladovou kartou '+mRowBO.GetFieldValueAsString('StoreCard_ID.Name')+' má již dávku, ukončuji.',mSite);
          exit;

      end;
    end;
    for i:=0 to mList.count-1 do begin
      mRowBO:=aos.CreateObject(Class_ReceivedOrderRow);
      mRowBO.Load(mlist.strings[i],nil);
      if i=0 then mTloustka:=mRowBO.GetFieldValueAsFloat('U_tloustka');
      if i>0 then begin
        if not(mTloustka=mRowBO.GetFieldValueAsFloat('U_tloustka')) then begin
          NxShowSimpleMessage('Řádky nemají stejnou tloušťku, ukončuji.',mSite);
          exit;
        end;
      end;
    end;
    if mTloustka>0 then begin
      mDavkabo:=aOS.CreateObject('2OW0D2JQZH441AE0FA0A0GKZ4K');
      mDavkaBO.new;
      mDavkabo.prefill;
      mDavkabo.SetFieldValueAsFloat('X_tloustka',mTloustka);
       mBusOrder:=aos.CreateObject(Class_BusOrder);
       mBusOrder.New;
       mbusOrder.SetFieldValueAsString('Code',mDavkabo.GetFieldValueAsString('Code'));
       mBusOrder.Save;
      mDavkaBO.SetFieldValueAsString('X_BusOrder_ID',mBusOrder.OID);
      mBusOrder.free;
      mdavkabo.save;
      mDavka_ID:=mdavkabo.oid;
      mdavkabo.free;
    end;
    mHmotnost:=0;
    mCas:=0;
    for i:=0 to mList.count-1 do begin
      mRowBO:=aos.CreateObject(Class_ReceivedOrderRow);
      mRowBO.Load(mlist.strings[i],nil);
      mRowBO.SetFieldValueAsString('X_davka_ID', mDavka_ID);
      mRowBO.SetFieldValueAsString('BusOrder_ID',mRowBO.GetFieldValueAsString('X_davka_ID.X_BusOrder_ID'));
      mHmotnost:=mHmotnost+(mRowBO.GetFieldValueAsFloat('Quantity')*mRowBO.GetFieldValueAsFloat('U_hmotnost_vyrobek'));
      mCas:=mCas+(mRowBO.GetFieldValueAsFloat('Quantity')*mRowBO.GetFieldValueAsFloat('U_delka_rezu'));
      mrowbo.save;
      mrowbo.free;
    end;
    if (mHmotnost>0) or (mCas>0) then begin
      mDavkabo:=aOS.CreateObject('2OW0D2JQZH441AE0FA0A0GKZ4K');
      mdavkabo.load(mDavka_ID,nil);
      mDavkaBO.SetFieldValueAsFloat('X_hmotnost',mHmotnost);
      mDavkaBO.SetFieldValueAsFloat('X_doba_paleni',mCas/3600);
      mdavkabo.save;
      mdavkabo.free;
    end;
    NxShowSimpleMessage('Provedeno.',mSite);
    TDynSiteForm(mSite).RefreshData;
 end;
end;

procedure RemoveDavka(Sender:TObject);
var
 mSite:TSiteForm;
 i, k:integer;
 mDavkaBO, mRowBO:TNxCustomBusinessObject;
 aOS:TNxCustomObjectSpace;
 mList, mRelationList:TStringList;
 mDavka_ID:String;
 mHmotnost, mCas:extended;
begin
 mSite:=TComponent(sender).DynSite;
 aOS:=msite.BaseObjectSpace;
 if NxMessageBox('Dotaz', 'Přejete si odebrat řádky z dávky?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
    mList:=TStringList.Create;
    TDynSiteForm(mSite).List.GetSelectedId(mlist);
    for k:=0 to mList.count-1 do begin
    mRowBO:=aos.CreateObject(Class_ReceivedOrderRow);
    mRowBO.Load(mlist.Strings[k],nil);
    mRelationList:=TStringList.Create;
    aos.SQLSelect(format('Select id from relations where leftside_id=''%s'' and rel_def=1620 ',[mrowbo.GetFieldValueAsString('Parent_ID')]),mRelationList);
     if mRelationList.count>0 then begin
      NxShowSimpleMessage('Řádek objednávky se skladovou kartou '+mrowbo.GetFieldValueAsString('StoreCard_ID.Name')+' má již vytvořen výrobní příkaz. Nemohu automaticky vyjmout.',mSite);
      exit;
     end;
    mRowBO.Free;
    end;
    mDavka_ID:='';
    mHmotnost:=0;
    mCas:=0;
    for i:=0 to mList.count-1 do begin
      mRowBO:=aos.CreateObject(Class_ReceivedOrderRow);
      mRowBO.Load(mlist.strings[i],nil);
      mDavkabo:=aOS.CreateObject('2OW0D2JQZH441AE0FA0A0GKZ4K');
      mdavkabo.load(mRowBO.GetFieldValueAsString('X_davka_ID'),nil);
      mDavkaBO.SetFieldValueAsFloat('X_hmotnost',mDavkaBO.GetFieldValueAsFloat('X_hmotnost')-(mRowBO.GetFieldValueAsFloat('Quantity')*mRowBO.GetFieldValueAsFloat('U_hmotnost_vyrobek')));
      if (mDavkaBO.GetFieldValueAsFloat('X_hmotnost')<0) then mDavkaBO.SetFieldValueAsFloat('X_hmotnost',0);
      mDavkaBO.SetFieldValueAsFloat('X_doba_paleni',mDavkaBO.GetFieldValueAsFloat('X_doba_paleni')-(mRowBO.GetFieldValueAsFloat('Quantity')*mRowBO.GetFieldValueAsFloat('U_delka_rezu'))/3600);
      mdavkabo.save;
      mdavkabo.free;
      mRowBO.SetFieldValueAsString('X_davka_ID','');
      mRowBO.SetFieldValueAsString('BusOrder_ID','');
      mrowbo.save;
      mrowbo.free;
    end;

    NxShowSimpleMessage('Provedeno.',mSite);
    TDynSiteForm(mSite).RefreshData;
 end;
end;

procedure AddDavka(Sender:TObject);
var
 mSite:TSiteForm;
 mList:TStringList;
 i:integer;
 mDavkaBO, mRowBO:TNxCustomBusinessObject;
 aOS:TNxCustomObjectSpace;
 mTloustka:extended;
 mDavka_ID:string;
begin
 mSite:=TComponent(sender).DynSite;
 aOS:=msite.BaseObjectSpace;
 if NxMessageBox('Dotaz', 'Přejete si přidat řádky do stávající dávky?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
    mDavka_ID:='';
    mList:=TStringList.Create;
    TDynSiteForm(mSite).List.GetSelectedId(mlist);
    mTloustka:=0;
    for i:=0 to mList.count-1 do begin
      mRowBO:=aos.CreateObject(Class_ReceivedOrderRow);
      mRowBO.Load(mlist.strings[i],nil);
      if not(NxIsEmptyOID(mRowBO.GetFieldValueAsString('X_davka_ID'))) then begin
          NxShowSimpleMessage('Řádek se skladovou kartou '+mRowBO.GetFieldValueAsString('StoreCard_ID.Name')+' má již dávku, ukončuji.',mSite);
          exit;

      end;
    end;
    GetAddDavka_ID(mSite, mDavka_ID);
    if NxIsEmptyOID(mDavka_ID) then begin
       NxShowSimpleMessage('Není zadána platná dávka, ukončuji.',mSite);
       exit;
    end;
    mDavkabo:=aOS.CreateObject('2OW0D2JQZH441AE0FA0A0GKZ4K');
    mdavkabo.load(mdavka_id,nil);
    mTloustka:=mdavkabo.GetFieldValueAsFloat('X_tloustka');
    for i:=0 to mList.count-1 do begin
      mRowBO:=aos.CreateObject(Class_ReceivedOrderRow);
      mRowBO.Load(mlist.strings[i],nil);
      if not(mTloustka=mRowBO.GetFieldValueAsFloat('U_tloustka')) then begin
          NxShowSimpleMessage('Řádky nemají stejnou tloušťku s vybranou dávkou, ukončuji.',mSite);
          exit;
      end;
    end;
    for i:=0 to mList.count-1 do begin
      mRowBO:=aos.CreateObject(Class_ReceivedOrderRow);
      mRowBO.Load(mlist.strings[i],nil);
      mDavkabo:=aOS.CreateObject('2OW0D2JQZH441AE0FA0A0GKZ4K');
      mdavkabo.load(mdavka_id,nil);
      mDavkaBO.SetFieldValueAsFloat('X_hmotnost',mDavkaBO.GetFieldValueAsFloat('X_hmotnost')+(mRowBO.GetFieldValueAsFloat('Quantity')*mRowBO.GetFieldValueAsFloat('U_hmotnost_vyrobek')));
      mDavkaBO.SetFieldValueAsFloat('X_doba_paleni',mDavkaBO.GetFieldValueAsFloat('X_doba_paleni')+(mRowBO.GetFieldValueAsFloat('Quantity')*mRowBO.GetFieldValueAsFloat('U_delka_rezu'))/3600);
      mdavkabo.save;
      mdavkabo.free;
      mRowBO.SetFieldValueAsString('X_davka_ID',mDavka_ID);
      mRowBO.SetFieldValueAsString('BusOrder_ID',mRowBO.GetFieldValueAsString('X_davka_ID.X_BusOrder_ID'));
      mrowbo.save;
      mrowbo.free;
    end;
    NxShowSimpleMessage('Provedeno.',mSite);
    TDynSiteForm(mSite).RefreshData;
 end;
end;

Procedure CreateWTO(sender:tcomponent);
var
 mSite:tsiteform;
 aOS:TNxCustomObjectSpace;
 mBO:TNxCustomBusinessObject;
 mVyplist, mselectedList:tstringlist;
 mTime, mKoef, mPlannedTime:Extended;
 mOutputItems, mOperations:TNxCustomBusinessMonikerCollection;
 mOutPutItem, mOperation, mVYPBO, mTicket: TNxCustomBusinessObject;
 i,j,k,l:integer;
 mString:string;
begin
 mSite:=TComponent(sender).DynSite;
 aOS:=msite.BaseObjectSpace;
 mbo:=TDynSiteForm(msite).CurrentObject;
 mVypList:=TStringList.Create;
 mSelectedList:=tstringlist.create;
 TDynSiteForm(mSite).List.GetSelectedId(mselectedList);

 if mSelectedlist.count>0 then begin
  for i:=0 to mSelectedlist.count-1 do begin
       if i=0 then mString:=Quotedstr(mSelectedlist.strings[0]) else mstring:=mstring+', '+Quotedstr(mSelectedlist.strings[i]);
  end;
  if NxMessageBox('Dotaz', 'Přejete si zadat ohýbání?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
   aOS.SqlSelect('select jo.ID from plmJoborders jo where jo.X_RORow_ID in ('+mstring+') ',mVypList);
   if (mVYPList.count>0)  then begin
     if GetTime(msite,mTime) then begin
       if mTime=0 then begin
         NxShowSimpleMessage('Není zadáno množství, ukončuji.',msite);
         exit;
       end;
       for i:=0 to mVyplist.count-1 do begin
          mVYPBO:=aos.CreateObject(Class_PLMJobOrder);
          mVYPBO.load(mVyplist.strings[i],nil);
          mOutputItems:=mVYPBO.GetLoadedCollectionMonikerForFieldCode(mVYPBO.GetFieldCode('OutPuts'));
          for j:=0 to mOutputItems.count-1 do begin
           mOutPutItem:=mOutputItems.BusinessObject[j];
            mOperations:=mOutPutItem.GetLoadedCollectionMonikerForFieldCode(mOutPutItem.GetFieldCode('PLMJobOrdersRoutines'));
             for k:=0 to mOperations.count-1 do begin
               mOperation:=mOperations.BusinessObject[k];
               mPlannedTime:=mPlannedTime+(mVYPBO.GetFieldvalueasfloat('quantity')*mOperation.GetFieldValueAsFloat('TAC'));
             end;
          end;
          mVYPBO.free;
       end;
       mKoef:=(mTime*3600)/mPlannedTime;
       //NxShowSimpleMessage(FloatToStr(mPlannedTime),msite);
       for i:=0 to mVyplist.count-1 do begin
          mVYPBO:=aos.CreateObject(Class_PLMJobOrder);
          mVYPBO.load(mVyplist.strings[i],nil);
          mOutputItems:=mVYPBO.GetLoadedCollectionMonikerForFieldCode(mVYPBO.GetFieldCode('OutPuts'));
          for j:=0 to mOutputItems.count-1 do begin
           mOutPutItem:=mOutputItems.BusinessObject[j];
            mOperations:=mOutPutItem.GetLoadedCollectionMonikerForFieldCode(mOutPutItem.GetFieldCode('PLMJobOrdersRoutines'));
             for k:=0 to mOperations.count-1 do begin
               mOperation:=mOperations.BusinessObject[k];
               if mOperation.GetFieldValueAsInteger('PosIndex')=2 then begin
                mTicket:=aOS.CreateObject(Class_PLMOperation);
                mTicket.new;
                mTicket.prefill;
                mTicket.SetFieldValueAsDateTime('StartedAt$DATE',Now);
                mTicket.SetFieldValueAsDateTime('FinishedAt$DATE',now);
                mticket.SetFieldValueAsString('JobOrdersRoutines_ID',mOperation.OID);
                mTicket.SetFieldValueAsString('PerformedBy_ID','1000000101');
                mTicket.SetFieldValueAsFloat('Quantity', mVYPBo.GetFieldValueAsFloat('Quantity'));
                mTicket.SetFieldValueAsFloat('TotalTAC',mKoef*(mVYPBO.GetFieldvalueasfloat('quantity')*mOperation.GetFieldValueAsFloat('TAC')));
                mTicket.SetFieldValueAsBoolean('OperationResult',True);
                mticket.save;
                mticket.free;
               end;
             end;
          end;
          mVYPBO.free;

       end;
     TBusRollSiteForm(mSite).RefreshData;
     NxShowSimpleMessage('Provedeno',msite);
     end;
   end;
  end;
 end;
end;

begin
end.