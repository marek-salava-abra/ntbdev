
var
     mBookmark : TBookmarkList;

procedure cena_dopravy(Sender: TAction; Index: integer);
var
 mbo:TNxCustomBusinessObject;
 mSite: TSiteForm;
 mDBGrid : TDBGrid;
 mTabList: TTabSheet;
 i:integer;
   mForm: TDynSiteForm;
   mtext:string;
   mB_Result:boolean;
   mi:integer;
begin
  mtext:='0';
  mSite := NxFindSiteForm(Sender);
    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');
    mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu
    mbo:= TDynSiteForm(mSite).CurrentObject;
    mB_Result:=InputQuery('Zadaj cenu', 'Doprava ', mtext);
    mtext:= NxFloatToIBStr(NxIBStrToFloat(mtext)) ;
    if mB_Result then begin
                if mBookmark.count=0 then begin
                           //if index=0 then begin

                                          if mB_Result then mi:=msite.BaseObjectSpace.SQLExecute('update issuedinvoices set X_Delivery_price=' + mtext + ' where id=' + QuotedStr(TDynSiteForm(mSite).CurrentObject.oid))  ;
                                          TDynSiteForm(mSite).ActiveDataSet.RefreshCurrentItem ;
                end else begin
                     for i := 0 to mBookmark.Count- 1 do begin
                                      mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(i));
                                     //if index=0 then begin
                                          if mB_Result then mi:=msite.BaseObjectSpace.SQLExecute('update issuedinvoices set X_Delivery_price=' + mtext + ' where id=' + QuotedStr(TDynSiteForm(mSite).CurrentObject.oid)) ;
                                      // end; //DolneniObalu(msite,TDynSiteForm(mSite).CurrentObject,index);
                                      TDynSiteForm(mSite).ActiveDataSet.RefreshCurrentItem ;

                     end;

                end;
        end else begin
            NxShowSimpleMessage('Akce byla stornována uživatelem',nil);
        end;;




end;


procedure InitSite_Hook(Self: TDynSiteForm);
var
mAction: TAction;
  mMAction: TMultiAction;
begin
if (NxGetActualUserID(self.BaseObjectSpace)='SUPER00000') or (NxGetActualUserID(self.BaseObjectSpace)='1Z10000101') then begin
  mmAction := Self.GetNewMultiAction;
  mmAction.ShowControl := True;
  mmAction.ShowMenuItem := True;
  mmAction.Caption := 'Cena Dopravy';
  mmAction.Hint := 'Cena Dopravy';
  mmAction.Category := 'tabList';
  mMAction.Items.Add('Cena dopravy');
  mmAction.OnExecute:= @cena_dopravy;

end;

end;


begin
end.