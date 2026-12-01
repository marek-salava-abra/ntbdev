uses '.dlg';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAct: TMultiAction;
begin
  mAct := Self.GetNewMultiAction;
  mAct.Caption := '##Přidání materiálu##';
  mAct.Category := 'tabList';
  mAct.Items.add('##Přidání materiálu##');
  mAct.Items.add('## Změnit sklad ##');
  mAct.OnExecuteItem := @PieceListsActionSwitch;
end;


procedure PieceListsActionSwitch(Sender: TComponent; AIndex: Integer;);
begin
  case AIndex of
    0: AddMaterial(Sender);
    1: ChangeSupposedStore(Sender);
  end;
end;

Procedure AddMaterial(Sender:TComponent);
var
 mSite:TSiteForm;
 mSelectedList:TStringList;
 mOS:TNxCustomObjectSpace;
 mPLMPieceListBO, mPLMPieceListRowBO:TNxCustomBusinessObject;
 i,j,k, mUsePhases, mCheckReleased, mIssue, mResult:integer;
 mAllNotReleased:boolean;
 mStorecard_ID, mStore_ID, mPhase_ID, mQUnit:string;
 mQuantity:Extended;
 mRows:TNxCustomBusinessMonikerCollection;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=mSite.BaseObjectSpace;
 mSelectedList:=TStringList.Create;
 TDynSiteForm(mSite).List.GetSelectedId(mSelectedList);
 if mSelectedList.Count>0 then begin
   if NxMessageBox('Dotaz','Přejete doplnit materiál do  '+IntToStr(mSelectedList.count)+' kusovníků?' , mdConfirm, mdbYesNo, 0, 0, False, mSite)= mrYes then begin
      //kontrola hodnoty ve firemních parametrech pro schvalování kusovníku
      mCheckReleased:=FxCompanyParameters_Get(mOS,'GVNBPN5YBD3ORJWIHBGG5MT1FS');
      mUsePhases:=FxCompanyParameters_Get(mOS,'YLXIYJEVCJOOD1BKAFGWOMQ0YK');
      mAllNotReleased:=True;
      if mCheckReleased=0 then begin
          k:=mSelectedList.Count;
          WaitWin.StartProgress('Čekejte, kontroluji ...', '', k);
          for i:=0 to mSelectedList.Count-1 do begin
            mPLMPieceListBO:=mOS.CreateObject(Class_PLMPieceList);
            mPLMPieceListBO.Load(mSelectedList.Strings[i],nil);
            if mAllNotReleased then begin
              if not(NxIsEmptyOID(mPLMPieceListBO.GetFieldValueAsString('ReleasedBy_ID'))) then mAllNotReleased:=False
            end;
            mPLMPieceListBO.free;
            WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(k));
            WaitWin.StepIt;
          end;
          WaitWin.Stop;
          if not(mAllNotReleased) then begin
            NxShowSimpleMessage('Alespoň jeden z označených kusovníků je schválen, nelze hromadně vložit materiál.',mSite);
            exit;
          end;
      end;
      //konec kontroly kusovníku na schválení
      if mAllNotReleased then begin
        mStorecard_ID:='';
        mStore_ID:='';
        mPhase_ID:='';
        mQuantity:=0;
        mResult:=0;
        if GetDataForPLMPiecelist(mSite, mStorecard_ID, mStore_ID, mPhase_ID, mQuantity, mQUnit, mIssue, mResult, mUsePhases) then begin
           if mResult=1 then begin
              if NxIsEmptyOID(mStorecard_ID) then begin
                NxShowSimpleMessage('Skladová karta musí být vyplněná. Ukončuji.', mSite);
                Exit;
              end;
              if NxIsEmptyOID(mPhase_ID) and (mUsePhases=0) then begin
                NxShowSimpleMessage('Etapa musí být vyplněná. Ukončuji.', mSite);
                Exit;
              end;
              k:=mSelectedList.Count;
              WaitWin.StartProgress('Čekejte, kontroluji ...', '', k);
              for i:=0 to mSelectedList.Count-1 do begin
                mPLMPieceListBO:=mOS.CreateObject(Class_PLMPieceList);
                mPLMPieceListBO.Load(mSelectedList.Strings[i],nil);
                mRows:=mPLMPieceListBO.GetLoadedCollectionMonikerForFieldCode(mPLMPieceListBO.GetFieldCode('Rows'));
                mPLMPieceListRowBO:=mRows.AddNewObject;
                mPLMPieceListRowBO.SetFieldValueAsString('StoreCard_ID',mStorecard_ID);
                mPLMPieceListRowBO.SetFieldValueAsString('Qunit',mQUnit);
                mPLMPieceListRowBO.SetFieldValueAsFloat('UnitQuantity',mQuantity);
                if mIssue=0 then mPLMPieceListRowBO.SetFieldValueAsInteger('Issue',mIssue) else begin
                  if mPLMPieceListRowBO.GetFieldValueAsBoolean('StoreCard_ID.IsProduct') then
                     mPLMPieceListRowBO.SetFieldValueAsInteger('Issue',mIssue) else
                     mPLMPieceListRowBO.SetFieldValueAsInteger('Issue',mIssue+1);
                end;
                mPLMPieceListRowBO.SetFieldValueAsString('Phase_ID',mPhase_ID);
                mPLMPieceListRowBO.SetFieldValueAsString('SupposedStore_ID',mStore_ID);
                mPLMPieceListBO.save;
                mPLMPieceListBO.free;
                WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(k));
                WaitWin.StepIt;
              end;
              WaitWin.stop;
              TDynSiteForm(mSite).RefreshData;
              TDynSiteForm(mSite).ActiveDataSet.SeekID(mSelectedList.Strings[i]);
              NxShowSimpleMessage('Provedeno',mSite);
           end;
        end;
      end;
   end;
 end;
end;


Procedure ChangeSupposedStore(Sender:TComponent);
var
  mSite:TSiteForm;
  mSelectedList:TStringList;
  mOS:TNxCustomObjectSpace;
  mPLMPieceListBO:TNxCustomBusinessObject;
  mRows:TNxCustomBusinessMonikerCollection;
  i, j: integer;
  mStore_ID, mStoreCategory_ID: string;
  mParams: TNxParameters;
  mCheckReleased: Integer;
begin
  mSite:=TComponent(Sender).DynSite;
  mOS:= mSite.BaseObjectSpace;
  mSelectedList:=TStringList.Create;
  try
    TDynSiteForm(mSite).List.GetSelectedId(mSelectedList);
    if mSelectedList.Count>0 then begin
      if NxMessageBox('Dotaz','Přejete si změnit předpokládaný sklad u '+IntToStr(mSelectedList.count)+' kusovníků?' , mdConfirm, mdbYesNo, 0, 0, False, mSite)= mrYes then begin
        //kontrola hodnoty ve firemních parametrech pro schvalování kusovníku
        mCheckReleased:=FxCompanyParameters_Get(mOS,'GVNBPN5YBD3ORJWIHBGG5MT1FS');
        //mUsePhases:=FxCompanyParameters_Get(mOS,'YLXIYJEVCJOOD1BKAFGWOMQ0YK');
        //mAllNotReleased:= True;
        if mCheckReleased = 0 then begin
          try
            WaitWin.StartProgress('Čekejte, kontroluji ...', '', mSelectedList.Count);
            for i:=0 to mSelectedList.Count -1 do begin
              mPLMPieceListBO:= mOS.CreateObject(Class_PLMPieceList);
              try
                mPLMPieceListBO.Load(mSelectedList[i], nil);
                if not(NxIsEmptyOID(mPLMPieceListBO.GetFieldValueAsString('ReleasedBy_ID'))) then begin
                  NxShowSimpleMessage('Alespoň jeden z označených kusovníků je schválen, nelze hromadně vložit materiál.',mSite);
                  exit;
                end;
                WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(mSelectedList.Count));
                WaitWin.StepIt;
              finally
                mPLMPieceListBO.Free;
              end;
            end;
          finally
            WaitWin.Stop;
          end;
        end;

        mStore_ID:= '';
        mStoreCategory_ID:='';
        mParams := TNxParameters.Create;
        mParams.GetOrCreateParam(dtString, '_ID').AsString:= '';
        try
          WaitWin.StartProgress('Čekejte, upravuji záznamy ...', '', mSelectedList.Count);
          //mParams.GetOrCreateParam(dtString, '_ID').AsString := 'O100000101'; // Otevření na konkrétním záznamu. '' - bez určení
          if NxShowRoll(mSite.SiteContext, Roll_Stores, mParams, 0, '', mSite.GetParentForm) then begin
            mStore_ID := mParams.ParamByName('_ID').AsString;
          end;
          if NxShowRoll(mSite.SiteContext, Roll_StoreCardCategories, mParams, 0, '', mSite.GetParentForm) then begin
            mStoreCategory_ID := mParams.ParamByName('_ID').AsString;
          end;
          if not(NxIsEmptyOID(mStore_ID)) and not(NxIsEmptyOID(mStoreCategory_ID)) then begin
            for i:= 0 to mSelectedList.Count -1 do begin
              mPLMPieceListBO:= mOS.CreateObject(Class_PLMPieceList);
              try
                mPLMPieceListBO.Load(mSelectedList[i], nil);
                mRows:= mPLMPieceListBO.GetLoadedCollectionMonikerForFieldCode(mPLMPieceListBO.GetFieldCode('Rows'));
                for j:=0 to mRows.Count -1 do begin
                  if mrows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID')=mStoreCategory_ID then
                   mRows.BusinessObject[j].SetFieldValueAsString('SupposedStore_ID', mStore_ID);
                end;
                mPLMPieceListBO.Save;
              finally
                mPLMPieceListBO.Free;
              end;
              WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(mSelectedList.Count));
              WaitWin.StepIt;
            end;
          end;
        finally
          mParams.Free;
          WaitWin.Stop;
        end;
        NxShowSimpleMessage('Provedeno',mSite);
      end;
    end;
  finally
    TDynSiteForm(mSite).RefreshData;
    TDynSiteForm(mSite).ActiveDataSet.SeekID(mSelectedList.Strings[i]);
    mSelectedList.Free;
  end;
end;

begin
end.