
var
     mBookmark : TBookmarkList;

procedure primy_zapis(Sender: TAction; Index: integer);
var
 mbo:TNxCustomBusinessObject;
 mSite: TSiteForm;
 mDBGrid : TDBGrid;
 mTabList: TTabSheet;
 i,j:integer;
   mForm: TDynSiteForm;
   mtext:string;
   mB_Result:boolean;
   mi:integer;
   mid:string;
   mr:tstringlist;
begin
  //mtext:='Description=' + quotedstr('');
  mSite := NxFindSiteForm(Sender);
    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');
    mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu
    mbo:= TDynSiteForm(mSite).CurrentObject;
    mB_Result:=InputQuery('Zadaj parametry', 'Změna ', mtext);
    if mBookmark.count=0 then begin
               //if index=0 then begin
               mr:=tstringlist.Create;
               try


               msite.BaseObjectSpace.SQLSelect('Select max(ii.id) from storedocuments2 SD2 join issuedinvoices2 ii2 on ii2.providerow_id=sd2.id join issuedinvoices ii on ii2.parent_id=ii.id where sd2.provide_id=' + QuotedStr(TDynSiteForm(mSite).CurrentObject.oid) + ' group by ii.id',mr);
               if mr.count>0 then begin


                      for j:=0 to mr.count-1 do begin
                         mid:='';
                         mid:=mr.strings[j];
                         if j=0 then  NxShowSimpleMessage('update issuedinvoices set Description=' + QuotedStr(TDynSiteForm(mSite).CurrentObject.GetFieldValueAsString('Description'))
                           + ' where id=' + QuotedStr(mid) ,nil);

                             if mid<>'' then begin
                                    mi:=msite.BaseObjectSpace.SQLExecute('update issuedinvoices set Description=' + QuotedStr(TDynSiteForm(mSite).CurrentObject.GetFieldValueAsString('Description'))
                                    + ' where id=' + QuotedStr(mr.strings[j]))  ;
                             end;

                               //               if mB_Result then mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders set ' + mtext + ' where id=' + QuotedStr(TDynSiteForm(mSite).CurrentObject.oid))  ;
                      end;
                                              TDynSiteForm(mSite).CurrentObject.Refresh;

                end;
                finally
                    mr.free;
                end;
    end else begin
         for i := 0 to mBookmark.Count- 1 do begin
                          mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(i));
                  mr:=tstringlist.Create;
                         try

                         msite.BaseObjectSpace.SQLSelect('Select max(ii.id) from storedocuments2 SD2 join issuedinvoices2 ii2 on ii2.providerow_id=sd2.id join issuedinvoices ii on ii2.parent_id=ii.id where sd2.provide_id=' + QuotedStr(TDynSiteForm(mSite).CurrentObject.oid) + ' group by ii.id',mr);
                         if mr.count>0 then begin

                                for j:=0 to mr.count-1 do begin
                                         mid:='';
                                         mid:=mr.strings[j];

                                        //if j=0 then  NxShowSimpleMessage('update issuedinvoices set Description=' + QuotedStr(TDynSiteForm(mSite).CurrentObject.GetFieldValueAsString('Description'))
                                        //  + ' where id=' + QuotedStr(mid) ,nil);

                                       if mid<>'' then begin
                                              mi:=msite.BaseObjectSpace.SQLExecute('update issuedinvoices set Description=' + QuotedStr(TDynSiteForm(mSite).CurrentObject.GetFieldValueAsString('Description'))
                                              + ' where id=' + QuotedStr(mr.strings[j]))  ;
                                       end;

                                         //               if mB_Result then mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders set ' + mtext + ' where id=' + QuotedStr(TDynSiteForm(mSite).CurrentObject.oid))  ;
                                end;

                                                        TDynSiteForm(mSite).CurrentObject.Refresh;

                          end;
                          finally
                              mr.free;
                          end;
                        //  TDynSiteForm(mSite).ActiveDataSet.RefreshAndRestoreLastSelectedItem;
         end;

    end;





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
  mmAction.Caption := 'Přímý zápis';
  mmAction.Hint := 'Přímý zápis';
  mmAction.Category := 'tabList';
  mMAction.Items.Add('Přímý zápis bez kontroly');
  mMAction.Items.Add('Přímý zápis s kontrolou');
  mmAction.OnExecute:= @primy_zapis;

end;

end;


begin
end.