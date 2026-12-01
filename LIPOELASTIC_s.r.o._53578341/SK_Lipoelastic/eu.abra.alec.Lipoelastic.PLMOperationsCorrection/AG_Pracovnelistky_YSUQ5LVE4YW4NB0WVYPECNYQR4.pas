{
Vyvoláva sa po vykonaní inicializácie agendy/formulára. V tomto okamihu je už na formulári dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction:= Self.GetNewAction;
  mAction.Caption:= '## Opravit vybrané dle normy ##';
  mAction.Name:= 'actCorrectToNorm';
  mAction.Enabled:= True;
  mAction.Category:= 'tabList';
  mAction.OnExecute:= @CorrectToNorm;
end;

procedure CorrectToNorm(Sender: TComponent);
var
  mSite: TSiteForm;
  mOS: TNxCustomObjectSpace;
  mOperationBO, mJobOrderBO: TNxCustomBusinessObject;
  mList: TStringList;
  i, mProdTasks2Count: integer;
  mFinishedDate: TDateTime;
  mJobOrder_ID, mWar, mErr, mWarLog, mLogStr: string;
  mTotalTime: Extended;
  mFinished: Boolean;
begin
  mSite:= Sender.Site;
  mOS:= mSite.BaseObjectSpace;
  mList:= TStringList.Create;
  try
    mWarLog:= '';
    mLogStr:= '';
    TDynSiteForm(mSite).FillListWithSelectedRows(mList);
    for i:= 0 to mList.Count -1 do begin
      mWar:= '';
      mErr:= '';
      mFinishedDate:= 0;
      mOperationBO:= mOS.CreateObject(Class_PLMOperation);
      try
        mOperationBO.Load(mList[i], nil);


        mJobOrder_ID:= mOperationBO.GetFieldValueAsString('JobOrdersRoutines_ID.Parent_ID.Owner_ID.Parent_ID');

        //ZJISTÍM JESTLI JE UŽ NĚCO OCENĚNO, POKUD ANO UKONČUJI
        mProdTasks2Count:= mOS.SQLSelectFirstAsInteger(
          ' SELECT COUNT(PT2.ID) FROM PLMJobOrders JO '+
          ' JOIN ProductionTasks2 PT2 ON PT2.Parent_ID = JO.ProductionTask_ID '+
          ' WHERE JO.ID = '+QuotedStr(mJobOrder_ID));
        if mProdTasks2Count > 0 then begin
          mLogStr:= mLogStr + nxCrLf + mOperationBO.GetFieldValueAsString('JobOrdersRoutines_ID.Parent_ID.Owner_ID.Parent_ID.DisplayName')+
            ' - Nelze opravit. Je potřeba nejdříve zrušit ocenění příjmu hotových výrobků / výrobního příkazu.';
          continue;
        end;

        //ZJISTIM JESTLI JE VYROBNI PRIKAZ UKONCEN A ZRUSIM UKONCENI
        mFinishedDate:= mOperationBO.GetFieldValueAsDateTime('JobOrdersRoutines_ID.Parent_ID.Owner_ID.Parent_ID.FinishedAt$DATE');
        if mFinishedDate > 0 then begin
          mJobOrderBO:= mOS.CreateObject(Class_PLMJobOrder);
          try
            mJobOrderBO.Load(mJobOrder_ID, nil);
            TNxPLMJobOrder(mJobOrderBO).FinishCancel(mWar, mErr);
          finally
            mJobOrderBO.Free;
          end;

          if not(NxIsBlank(mWar)) then
            mWarLog:= mWarLog + nxCrLf + mWar;
          if not(NxIsBlank(mErr)) then begin
            NxShowSimpleMessage('Pokus o zrušení ukončení VYP skončil chybou: '+mErr, mSite);
            exit;
          end;
        end;



        //Někdy to ten objekt nepobral, že už je zrušené ukončení, takže načítám znovu.
        mOperationBO.Free;
        mOperationBO:= mOS.CreateObject(Class_PLMOperation);
        mOperationBO.Load(mList[i], nil);

        //POKUD NENI ODVEDEN ZADNY KUS NULUJEME CAS JINAK POCITAME NORMU
        if mOperationBO.GetFieldValueAsFloat('Quantity') = 0 then begin
          mOperationBO.SetFieldValueAsFloat('TotalTime', 0);
        end else begin
          mTotalTime:= mOperationBO.GetFieldValueAsFloat('Quantity') * mOperationBO.GetFieldValueAsFloat('JobOrdersRoutines_ID.TAC');
          mOperationBO.SetFieldValueAsFloat('TotalTime', mTotalTime);
        end;

        mOperationBO.Save;

      finally
        //ZNOVU UKONCIM PRIKAZ JESTLI BYL UKONCEN
        //Dal jsem do finally, protože i když narazím na exception, chtěl bych VYP vrátit do původního stavu.
        if mFinishedDate > 0 then begin
          mWar:= '';
          mErr:= '';
          mJobOrderBO:= mOS.CreateObject(Class_PLMJobOrder);
          try
            mJobOrderBO.Load(mJobOrder_ID, nil);
            TNxPLMJobOrder(mJobOrderBO).Finish(mFinishedDate, mWar, mErr);
          finally
            mJobOrderBO.Free;
          end;

          if not(NxIsBlank(mWar)) then
            mWarLog:= mWarLog + nxCrLf + mWar;
          if not(NxIsBlank(mErr)) then begin
            NxShowSimpleMessage('Pokus o ukončení VYP skončil chybou: '+mErr, mSite);
            exit;
          end;
        end;

        mOperationBO.Free;
      end;
    end;
    if (not(NxIsBlank(mWarLog))) or (not(NxIsBlank(mLogStr))) then
      NxShowSimpleMessage('Během zpracování se vyskytla tato upozornění: ' + mWarLog +nxCrLf+ mLogStr, mSite)
    else
      NxShowSimpleMessage('Hotovo', mSite);
  finally
    mList.Free;
  end;
  TDynSiteForm(mSite).ActiveDataSet.RefreshCurrentItem;
end;

begin
end.