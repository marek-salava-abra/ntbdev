uses 'abra.eu.mask.2017.predvyplneni.funkce', 'EU.Aabra.Mask.Validace.lib','_Knihovny_ALL.Progress';

procedure OnExec(Sender: TComponent;index:integer);       // přidělení objectspace a zadání zdrojového souboru
var
    mBO: TNxCustomBusinessObject;
    i ,ii: integer;
    mSite: TDynSiteForm;
  mControl : TControl;
  mDBGrid : TDBGrid;
  mBookmark : TBookmarkList;
  CZ_pomoc_name,EN_pomoc_name:string ;
  mTabList: TTabSheet;
  mOLE, mRoll, mOResult: Variant;
  mid:string;
  mids1:TStringList;
  mMon:TNxCustomBusinessMonikerCollection;
  mBustransaction_ID,mBusProject_ID,mBusOrder_ID:string;
  mLocalTAmount,mLocalTAmountWithoutVAT,mTAmount,mTAmountWithoutVAT :double;
begin
      mSite := TDynSiteForm(NxFindSiteForm(Sender));
    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    mBO := TDynSiteForm(mSite).CurrentObject;
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');
         ProgressInit(msite, 'Průběh ' + '', 100);
                     try
                    mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu
                            if mBookmark.count=0 then begin
                                        mBO := TDynSiteForm(mSite).CurrentObject;
                                        mMon := mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('ROWS'));
                                        for i := 0 to mMon.Count - 1 do begin

                                               if mMon.BusinessObject[i].GetFieldValueAsInteger('Rowtype')=3 then begin
                                                  //if mMon.BusinessObject[i].GetFieldValueAsString('StoreCard_id.VATRate_ID')<> (mMon.BusinessObject[i].GetFieldValueAsString('VATRate_ID')) then begin
                                                   if true then begin

                                                            mLocalTAmount:=0;
                                                            mLocalTAmountWithoutVAT:=0;
                                                            mTAmount:=0;
                                                            mTAmountWithoutVAT:=0;

                                                            mLocalTAmount:= mMon.BusinessObject[i].GetFieldValueAsFloat('LocalTAmount');
                                                            mTAmount:=mMon.BusinessObject[i].GetFieldValueAsFloat('TAmount');
                                                            mMon.BusinessObject[i].SetFieldValueAsString('VATRate_ID',mMon.BusinessObject[i].GetFieldValueAsString('StoreCard_id.VATRate_ID'));

                                                            mTAmountWithoutVAT:= mTAmount/ (1+(mMon.BusinessObject[i].getFieldValueAsfloat('VATRate_ID.Tariff')/100))  ;
                                                            mLocalTAmountWithoutVAT:= mLocalTAmount /(1+(mMon.BusinessObject[i].getFieldValueAsfloat('VATRate_ID.Tariff')/100))  ;

                                                            //mLocalTAmountWithoutVAT:=mMon.BusinessObject[i].GetFieldValueAsFloat('TAmountWithoutVAT');




                                                            mMon.BusinessObject[i].SetFieldValueAsFloat('LocalTAmount',mLocalTAmount);
                                                            mMon.BusinessObject[i].SetFieldValueAsFloat('TAmountWithoutVAT',mLocalTAmountWithoutVAT);
                                                            mMon.BusinessObject[i].SetFieldValueAsFloat('TAmount',mTAmount);
                                                            mMon.BusinessObject[i].SetFieldValueAsFloat('TAmountWithoutVAT',mTAmountWithoutVAT);

                                                             mLocalTAmount:=0;
                                                            mLocalTAmountWithoutVAT:=0;
                                                            mTAmount:=0;
                                                            mTAmountWithoutVAT:=0;


                                                  end;
                                                end;
                                        end;
                                        mbo.Save;
                                        //TBusRollSiteForm(mSite).CurrentObject.Refresh;
                            end else begin
                               for ii := 0 to mBookmark.Count-1 do begin // projdu vsechny oznacene zaznamy
                                        mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(ii));
                                        ProgressSetPos(1+NxFloor(ii/mBookmark.Count*99), inttostr(ii) +' z '+inttostr(mBookmark.Count));
                                              mBO := TDynSiteForm(mSite).CurrentObject;
                                              mMon := mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('ROWS'));
                                        for i := 0 to mMon.Count - 1 do begin

                                                if mMon.BusinessObject[i].GetFieldValueAsInteger('Rowtype')=3 then begin
                                                  //if mMon.BusinessObject[i].GetFieldValueAsString('StoreCard_id.VATRate_ID')<> (mMon.BusinessObject[i].GetFieldValueAsString('VATRate_ID')) then begin
                                                   if true then begin

                                                            mLocalTAmount:=0;
                                                            mLocalTAmountWithoutVAT:=0;
                                                            mTAmount:=0;
                                                            mTAmountWithoutVAT:=0;

                                                            mLocalTAmount:= mMon.BusinessObject[i].GetFieldValueAsFloat('LocalTAmount');
                                                            mTAmount:=mMon.BusinessObject[i].GetFieldValueAsFloat('TAmount');
                                                            mMon.BusinessObject[i].SetFieldValueAsString('VATRate_ID',mMon.BusinessObject[i].GetFieldValueAsString('StoreCard_id.VATRate_ID'));

                                                            mTAmountWithoutVAT:= mTAmount/ (1+(mMon.BusinessObject[i].getFieldValueAsfloat('VATRate_ID.Tariff')/100))  ;
                                                            mLocalTAmountWithoutVAT:= mLocalTAmount /(1+(mMon.BusinessObject[i].getFieldValueAsfloat('VATRate_ID.Tariff')/100))  ;

                                                            //mLocalTAmountWithoutVAT:=mMon.BusinessObject[i].GetFieldValueAsFloat('TAmountWithoutVAT');




                                                            mMon.BusinessObject[i].SetFieldValueAsFloat('LocalTAmount',mLocalTAmount);
                                                            mMon.BusinessObject[i].SetFieldValueAsFloat('TAmountWithoutVAT',mLocalTAmountWithoutVAT);
                                                            mMon.BusinessObject[i].SetFieldValueAsFloat('TAmount',mTAmount);
                                                            mMon.BusinessObject[i].SetFieldValueAsFloat('TAmountWithoutVAT',mTAmountWithoutVAT);

                                                             mLocalTAmount:=0;
                                                            mLocalTAmountWithoutVAT:=0;
                                                            mTAmount:=0;
                                                            mTAmountWithoutVAT:=0;


                                                  end;
                                                end;

                                        end;
                                        mbo.Save;
                                        //TBusRollSiteForm(mSite).CurrentObject.Refresh;
                                end;
                            end;
                   finally
                   end;
    ProgressDispose()   ;

    msite.RefreshData;

end;



{
Vyvoláva sa po vykonaní inicializácie agendy/formulára. V tomto okamihu je už na formulári dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
 muser:TNxCustomBusinessObject;
  mMAction: TMultiAction;
  mCAction: TBasicAction;
  mAList: TActionList;
  i : integer;
  mUserFilter:Boolean;
  mUserFilterTL:string;
begin

          mMAction := Self.GetNewMultiAction;
          mMAction.ShowControl := True;
          mMAction.ShowMenuItem := True;
          mMAction.Hint := 'Oprava DPH';
          mMAction.Caption := 'Oprava DPH';
          mMAction.Items.Add('Oprava DPH');
          mMAction.Category := 'tabList';
          mMAction.OnExecuteItem := @OnExec;


end;





begin
end.