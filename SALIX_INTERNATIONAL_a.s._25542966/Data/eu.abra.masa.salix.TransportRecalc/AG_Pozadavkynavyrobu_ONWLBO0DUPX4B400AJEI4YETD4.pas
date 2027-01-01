procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Napočítat dopravu';
  mAction.ShortCut := TextToShortCut('Ctrl+Q'); //16450;
  mAction.Hint := 'Vypočítá dopravu podle plochy dílce';
  mAction.Category := 'tabList';
  mAction.OnExecute := @TransportRecalc;
end;

Procedure TransportRecalc(Sender:tobject);
Var
 mSite:TSiteForm;
 mList:TStringList;
 i:integer;
 mBO:TNxCustomBusinessObject;
 mTransportValue:Extended;
 mOS:TNxCustomObjectSpace;
 mNotKalk:Boolean;
 mTotalSurface:extended;
 mReqBO:TNxPLMProduceRequest;
 aWar, aErr:string;
begin
  mNotKalk:=False;
  mTotalSurface:=0;
  mSite:=TComponent(Sender).DynSite;
  mList:=TStringList.create;
  TDynSiteForm(mSite).List.GetSelectedId(mList);
  mOS:=TDynSiteForm(mSite).BaseObjectSpace;
  if mList.Count>0 then begin
    for i:=0 to mList.count-1 do begin
      mBO:=mOS.CreateObject(Class_PLMProduceRequest);
      mBO.Load(mList.Strings[i],nil);
      mTotalSurface:=mTotalSurface+(mbo.GetFieldValueAsFloat('Quantity')*mbo.GetFieldValueAsFloat('StoreCard_ID.X_Plocha_v_m2'));
      if not(mBO.GetFieldValueAsString('DocQueue_ID.Code')='KALK') then mNotKalk:=True;
      mbo.free;
    end;
    if mNotKalk then begin
      NxShowSimpleMessage('Aspoň jeden z označených záznamů není do řady kalkulací (KALK), ukončuji.',mSite);
      exit;
    end;
    if NxMessageBox('Dotaz', 'Přejete si rozpočítat dopravu do '+IntToStr(mList.count)+' kalkulací?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
       mTransportValue:=NxIBStrToFloat(InputBox('Dotaz','Hodnota dopravy?','0',mSite));
       if mTransportValue=0 then begin
         NxShowSimpleMessage('Není co rozpočítávat, ukončuji.', mSite);
         exit;
       end;
       if mTransportValue>0 then begin
         WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
         for i:=0 to mList.Count-1 do begin
           mBO:=mOS.CreateObject(Class_PLMProduceRequest);
           mBO.Load(mList.Strings[i],nil);
           if (mTotalSurface>0) and (mbo.GetFieldValueAsFloat('StoreCard_ID.X_Plocha_v_m2')>0) then
           mBO.SetFieldValueAsFloat('PlanedCooperation',mTransportValue*((mbo.GetFieldValueAsFloat('Quantity')*mbo.GetFieldValueAsFloat('StoreCard_ID.X_Plocha_v_m2'))/mTotalSurface));
           mReqBO:=TNxPLMProduceRequest(mBO);
           mReqBO.Calculate(aWar,aErr);
           mbo.save;
           mbo.free;
          WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(mList.Count));
          WaitWin.StepIt;
        end;
       WaitWin.Stop;
       NxShowSimpleMessage('Rozpočítáno '+IntToStr(mlist.count)+' kalkulací.',mSite);
       TDynSiteForm(mSite).RefreshData;
       end;
    end;
  end;
end;

begin
end.