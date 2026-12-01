uses 'abra.eu.mask.2017.xxx.funkce';

procedure OnExec(Sender: TComponent;index:integer);       // přidělení objectspace a zadání zdrojového souboru
var
    mBO: TNxCustomBusinessObject;
    i : integer;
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
begin
      mSite := TDynSiteForm(NxFindSiteForm(Sender));
    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    mBO := TDynSiteForm(mSite).CurrentObject;
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');
                     try
                    mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu
                            if mBookmark.count=0 then begin
                                        mBO := TDynSiteForm(mSite).CurrentObject;
                                        mMon := mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('ROWS'));
                                        for i := 0 to mMon.Count - 1 do begin

                                               if mMon.BusinessObject[i].GetFieldValueAsInteger('Rowtype')=3 then begin
                                                  //mMon.BusinessObject[i].SetFieldValueAsString('BusOrder_id','');
                                                  //mMon.BusinessObject[i].SetFieldValueAsString('BusProject_id','');

                                                  if not NxIsEmptyOID((mMon.BusinessObject[i].GetFieldValueAsString('StoreCard_id.X_BusTransaction_ID'))) then begin
                                                               mBustransaction_ID:=(mMon.BusinessObject[i].GetFieldValueAsString('StoreCard_id.X_BusTransaction_ID'));
                                                               mMon.BusinessObject[i].SetFieldValueAsString('BusTransaction_id',mBustransaction_ID );


                                                  end;
                                                end;
                                               // if NxIsEmptyOID(mMon.BusinessObject[i].getFieldValueAsString('BusOrder_id')) then begin
                                                      mBusOrder_ID:=GetBusOrder_ID(mMon.BusinessObject[i]);
                                                      if not nxisblank(mBusProject_ID) then mMon.BusinessObject[i].SetFieldValueAsString('BusOrder_id',mBusOrder_ID);
                                               // end;
                                               // if NxIsEmptyOID(mMon.BusinessObject[i].getFieldValueAsString('BusProject_id')) then begin
                                                      mBusProject_ID:=GetProject_ID(mMon.BusinessObject[i]);
                                                      if not nxisblank(mBusProject_ID) then mMon.BusinessObject[i].SetFieldValueAsString('BusProject_id',mBusProject_ID);
                                               // end;
                                            NxShowSimpleMessage('OP: '+ mBustransaction_ID +', zak: ' +mBusOrder_ID + ', Proj: ' + mBusProject_ID,nil);
                                        end;
                                        //mbo.Save;
                                        //TBusRollSiteForm(mSite).CurrentObject.Refresh;
                            end else begin
                               for i := 0 to mBookmark.Count-1 do begin // projdu vsechny oznacene zaznamy
                                        mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(i));
                                              mBO := TDynSiteForm(mSite).CurrentObject;
                                              mMon := mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('ROWS'));
                                            try
                                            //NxShowSimpleMessage(mbo.oid,nil);

                                                if mMon.BusinessObject[i].GetFieldValueAsInteger('Rowtype')=3 then begin
                                                  //mMon.BusinessObject[i].SetFieldValueAsString('BusOrder_id','');
                                                  //mMon.BusinessObject[i].SetFieldValueAsString('BusProject_id','');

                                                  if not NxIsEmptyOID((mMon.BusinessObject[i].GetFieldValueAsString('StoreCard_id.X_BusTransaction_ID'))) then begin
                                                               mBustransaction_ID:=(mMon.BusinessObject[i].GetFieldValueAsString('StoreCard_id.X_BusTransaction_ID'));
                                                               mMon.BusinessObject[i].SetFieldValueAsString('BusTransaction_id',mBustransaction_ID );
                                                  end;
                                                end;
                                                //if NxIsEmptyOID(mMon.BusinessObject[i].getFieldValueAsString('BusOrder_id')) then begin
                                                      mBusOrder_ID:=GetBusOrder_ID(mMon.BusinessObject[i]);
                                                      mMon.BusinessObject[i].SetFieldValueAsString('BusOrder_id',mBusOrder_ID);
                                                //end;
                                                //if NxIsEmptyOID(mMon.BusinessObject[i].getFieldValueAsString('BusProject_id')) then begin
                                                      mBusProject_ID:=GetProject_ID(mMon.BusinessObject[i]);
                                                      mMon.BusinessObject[i].SetFieldValueAsString('BusProject_id',mBusProject_ID);
                                                //end;
                                           NxShowSimpleMessage('OP: '+ mBustransaction_ID +', zak: ' +mBusOrder_ID + ', Proj: ' + mBusProject_ID,nil);
                                           //mbo.Save;
                                            //TBusRollSiteForm(mSite).CurrentObject.Refresh;
                                       finally

                                       end;

                                end;
                            end;
                   finally
                   end;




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
        {
          mMAction := Self.GetNewMultiAction;
          mMAction.ShowControl := True;
          mMAction.ShowMenuItem := True;
          mMAction.Hint := 'xxx';
          mMAction.Caption := 'xxx';
          mMAction.Items.Add('xxx');
          mMAction.Category := 'tabList';
          mMAction.OnExecuteItem := @OnExec;
         }

end;





begin
end.