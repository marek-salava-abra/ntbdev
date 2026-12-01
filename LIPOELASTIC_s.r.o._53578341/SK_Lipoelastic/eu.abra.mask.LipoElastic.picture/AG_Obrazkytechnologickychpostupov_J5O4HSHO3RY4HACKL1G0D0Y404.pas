uses '.fce',
     '_Knihovny_ALL.Progress',
     '_Knihovny_ALL.Parse';





procedure OnExec(Sender: TComponent;index:integer);       // přidělení objectspace a zadání zdrojového souboru
var
    mBO: TNxCustomBusinessObject;
    i : integer;
  mSite: TSiteForm;
  mbookmark:TBookmarkList;
  mdbgrid:TDBGrid;
  mTabList: TTabSheet;
  mstring:string;
  mControl : TControl;
begin
      mSite := NxFindSiteForm(Sender);
    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');
                    try
                    mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu
                            if mBookmark.count=0 then begin

                                                   mstring:=ImportImage(mSite.BaseObjectSpace,'~000000F58');
                                                  //mstring:=ImportImage(mSite.BaseObjectSpace,TBusRollSiteForm(mSite).CurrentObject.oid);
                                                  NxShowSimpleMessage(mstring,nil);
                                        TBusRollSiteForm(mSite).CurrentObject.Refresh;
                                       // mbo.Save;
                            end else begin
                               ProgressInit(msite, 'Zpracování souboru ' + '', 100);
                               for i := 0 to mBookmark.Count-1 do begin // projdu vsechny oznacene zaznamy
                                        ProgressSetPos(1+NxFloor(i/mBookmark.Count*99), inttostr(i) +' z '+inttostr(mBookmark.Count));
                                        mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(i));
                                             // mBO := TBusRollSiteForm(mSite).CurrentObject;
                                               // mstring:=ImportImage(mSite.BaseObjectSpace,TBusRollSiteForm(mSite).CurrentObject.oid);
                                               mstring:=ImportImage(mSite.BaseObjectSpace,'~000000F58');
                                        NxShowSimpleMessage(mstring,nil);
                                        TBusRollSiteForm(mSite).CurrentObject.Refresh;

                                end;
                                ProgressDispose()   ;
                            end;
                   finally
                   end;
                 TBusRollSiteForm(mSite).RefreshData;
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
    mUserFilter:=true;
    mUser := Self.BaseObjectSpace.CreateObject('22AHIVDVAVE13C5S00CA141B44');
    try
      mUser.Load(Self.CompanyCache.GetUserID, nil);
            mUserFilter:= mUser.GetFieldValueAsBoolean('X_ChangeStoreCtaegory');

    finally
      mUser.Free;
    end;
        if mUserFilter then begin
          mMAction := Self.GetNewMultiAction;
          mMAction.ShowControl := True;
          mMAction.ShowMenuItem := True;
          mMAction.Hint := 'Aktualizace obrázku';
          mMAction.Caption := 'Aktualizace obrázku';
          mMAction.Items.Add('Aktualizace obrázku');
          mMAction.Category := 'tabList';
          mMAction.OnExecuteItem := @OnExec;






      end;
end;


begin
end.