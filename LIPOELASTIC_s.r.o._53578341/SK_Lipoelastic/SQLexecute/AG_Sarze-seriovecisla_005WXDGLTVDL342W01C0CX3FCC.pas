{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
 mAction: TAction;
  mMAction: TMultiAction;
begin
  mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Caption := 'Zápis SQL execute';
  mMAction.Items.Add('Ručně');
  mMAction.Items.Add('SC');
 // mMAction.Items.Add('Šarže');
  mMAction.Hint := 'SQL EXECUTE pro vybrané doklady';
  mMAction.Category := 'tabList';
  mMAction.OnExecute := @NewSQLExecute;
 // mMAction.OnUpdate := @NewDLUpdate;
end;



procedure NewSQLExecute(Sender: TComponent;index:integer);
var
  mSite: TBusRollSiteForm;
  mObj: TNxCustomBusinessObject;
  mID: string;
  mMon,mDocBatchRows: TNxCustomBusinessMonikerCollection;
  mi,i,ii:integer;
  mstring:string;
   mDBGrid : TDBGrid;
  mBookmark : TBookmarkList;
  mTabList: TTabSheet;
  mr:tstringlist;
begin
//  NxShowSimpleMessage('001',nil);
  if Sender is TComponent then begin
    //OutputDebugString('Sender je TComponent.');
  //  NxShowSimpleMessage('002',nil);
    mSite := TComponent(Sender).BusRollSite;
    //OutputDebugString('Nalezen nadřízený SiteForm.');
  //  NxShowSimpleMessage('003',nil);
    // Ziskame aktualni objekt (TNxCustomBusinessObject)



  //  mstring:='(select max(SD2.STORECARD_id)
//from StoreBatches SB
//   joIn docrowbatches DRB on drb.Storebatch_id=sb.ID
//   JOIN STOREDOCUMENTS2 SD2 ON SD2.ID=DRB.pARENT_id
//   WHERE SD2.STORECARD_id<>SB.STORECARD_id and a.id=sb.id
//    )


  //  if index=0 then mstring:=InputBox('Zadej klauzuli pro SQL Execute', 'SET ' , mstring);

    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
   // NxShowSimpleMessage('004',nil);
    if mTabList = nil then
        RaiseException('tabList nenalezen');
  //  NxShowSimpleMessage('005',nil);
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
   // NxShowSimpleMessage('006',nil);
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');
        // NxShowSimpleMessage('007',nil);
                    mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu
                            NxShowSimpleMessage('008',nil);
                            if mBookmark.count=0 then begin
                           // NxShowSimpleMessage('009',nil);
                                      mObj := mSite.CurrentObject;
                                     // NxShowSimpleMessage('010',nil);
                                      try
                                        if Assigned(mObj) then begin
                                         //  NxShowSimpleMessage('011',nil);
                                           ///if mstring<>'' then begin
                                                      //    if index=0 then     mi:=TBusRollSiteForm(msite).BaseObjectSpace.SQLExecute('Update StoreBatches set ' + mstring + ' where id=' + QuotedStr(mobj.oid))              ;
                                          // end;
                                           //if index=1 then begin
                                              // NxShowSimpleMessage('012',nil);
                                               mr:=TStringList.create;
                                               try
                                                  TBusRollSiteForm(msite).BaseObjectSpace.SQLSelect('Select max(sd2.storecard_ID) from docrowbatches DRB join Storedocuments2 SD2 on sd2.id=drb.parent_ID where drb.storebatch_ID=' + QuotedStr(mObj.oid),mr) ;
                                                  if mr.count>0 then begin
                                                  NxShowSimpleMessage('013',nil);
                                                       NxShowSimpleMessage(' SC Z ' + mobj.GetFieldValueAsString('Storecard_ID') + ' na ' + mr.Strings[0] ,nil);
                                                       mi:=TBusRollSiteForm(msite).BaseObjectSpace.SQLExecute('Update StoreBatches set storecard_ID=' + QuotedStr(mr.Strings[0]) + ' where id=' + QuotedStr(mobj.oid)) ;
                                                  end;
                                               finally
                                                   mr.free;
                                               end;
                                          // end;
                                        end;
                                      finally
                                        mObj.Free;
                                      end;
                             end else begin
                               for i := 0 to mBookmark.Count-1 do begin // projdu vsechny oznacene zaznamy
                                        mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(i));
                                              mObj := TBusRollSiteForm(mSite).CurrentObject;
                                              try
                                        if Assigned(mObj) then begin
                                                //if mstring<>'' then begin
                                                //     if index=0 then     mi:=TBusRollSiteForm(msite).BaseObjectSpace.SQLExecute('Update StoreBatches set ' + mstring + ' where id=' + QuotedStr(mobj.oid)) ;
                                                //end;
                                                //if index=1 then begin
                                                       mr:=tstringlist.create;
                                                       try
                                                          TBusRollSiteForm(msite).BaseObjectSpace.SQLSelect('Select sd2.storecard_ID from docrowbatches DRB join Storedocuments2 SD2 on sd2.id=drb.parent_ID where drb.storebatch_ID=' + QuotedStr(mObj.oid),mr) ;
                                                          if mr.count>0 then begin
                                                               NxShowSimpleMessage(' SC Z ' + mobj.GetFieldValueAsString('Storecard_ID') + ' na ' + mr.Strings[0] ,nil);
                                                               mi:=TBusRollSiteForm(msite).BaseObjectSpace.SQLExecute('Update StoreBatches set storecard_ID=' + QuotedStr(mr.Strings[0]) + ' where id=' + QuotedStr(mobj.oid)) ;
                                                          end;
                                                       finally
                                                           mr.free;
                                                       end;
                                                //   end;

                                        end;
                                      finally
                                        mObj.Free;
                                      end;
                               end;
                            end;
  end;
end;






begin
end.