  uses  '_Knihovny_ALL.Progress';




 procedure mDelete(Sender: TObject;index:integer);
var
  mSite: TSiteForm;
  mDBGrid : TDBGrid;
 mTabList: TTabSheet;
  mObj, mObj2: TNxCustomBusinessObject;
  i: integer;
  mOLE, mRoll, mOResult: Variant;
  mid_reportx:tstringlist;
  mr,mr0:tstringlist;
  mBO:TNxCustomBusinessObject;
  mi:integer;
  mBookmark : TBookmarkList;
  mIBookmark:integer;
  mICount:integer;
  mids:string;
  mString:string;
   mform:TForm;
 result:integer;
 mMat1,mMat2,mMat3,mMat4,mMat5,mMat6:TRollComboEdit;
 mPMat1,mPMat2,mPMat3,mPMat4,mPMat5,mPMat6:TEdit;
 mBtn:TButton;
 mSMat1,mSMat2,mSMat3,mSMat4,mSMat5,mSMat6:String;
 mSPMat1,mSPMat2,mSPMat3,mSPMat4,mSPMat5,mSPMat6:string;
 mBatch_ID:string;
 mx:tstringlist;
 a:integer;
 mBO_StoreSubBatch:TNxCustomBusinessObject;
 xdelete:boolean;
begin
  mids:='';
  if Sender is TComponent then mSite := TComponent(Sender).Site;

//  if Sender is TAction then mSite := NxFindSiteForm(Sender);

    if not Assigned(mSite) then begin
         NxMessageBox('Chyba', 'Agenda nebyla dohledána', mdConfirm, mdbOkCancel, 0, 0, true, nil) ;
         nxbeep(btfailure);
         exit;
    end else begin
        mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
            if mTabList = nil then begin
                  RaiseException('tabList nenalezen');
                  NxMessageBox('Chyba', 'abList nenalezen', mdConfirm, mdbOkCancel, 0, 0, true, nil) ;
                  nxbeep(btfailure);
                  exit;
            end else begin
            mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
                if mDBGrid = nil then begin
                      RaiseException('DBGrid nenalezen');
                      NxMessageBox('Chyba', 'DBGrid nenalezen', mdConfirm, mdbOkCancel, 0, 0, true, nil) ;
                      nxbeep(btfailure);
                      exit;
                end else begin
                      mBO_StoreSubBatch:=msite.BaseObjectSpace.CreateObject('42QPPHD3TZDL342W01C0CX3FCC');
                      try
                                  mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu
                                  mIBookmark:=0;

                                 if mBookmark.count>0 then begin
                                       mIBookmark:=mBookmark.count-1;
                                       ProgressInit(msite, 'Zpracování dat ' + '', 100);
                                  end;



                                  for mICount:=0 to mIBookmark do begin
                                      if mBookmark.count>0 then begin
                                           mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(mICount));
                                           ProgressSetPos(1+NxFloor(mICount/mBookmark.Count*99), inttostr(mICount) +' z '+inttostr(mBookmark.Count));
                                      end;
                                        mx:=tstringlist.create;
                                        try
                                           msite.BaseObjectSpace.SQLSelect('Select id from StoreSubBatches where StoreBatch_ID=' + QuotedStr(TBusRollSiteForm(msite).CurrentObject.OID),mx);
                                           xdelete:=true;
                                           if mx.count>0 then begin
                                               for a:=0 to mx.count-1 do begin
                                                    mBO_StoreSubBatch.load(mx.Strings[a],nil);
                                                    if mBO_StoreSubBatch.GetFieldValueAsFloat('Quantity')<>0 then xdelete:=False;
                                                    mBO_StoreSubBatch.Delete;

                                               end;
                                           end;



                                        finally
                                           mx.free;
                                        end;

                                       if xdelete then TBusRollSiteForm(msite).CurrentObject.MarkForDelete;

                                  end;

                                  if mBookmark.count>0 then  ProgressDispose()   ;
                      finally
                          mBO_StoreSubBatch.free;
                      end;
                end;
            end;
    end;

   msite.Refresh;

end;




procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TAction;
  mMAction: TMultiAction;
begin
  mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Caption := 'Mazání včetně dílčích';
  mMAction.Hint := 'Mazání včetně dílčích';
  mMAction.Category := 'tabList';
  mMAction.Items.Add('Mazání včetně dílčích');
  mMAction.OnExecuteItem := @mDelete;



end;








begin
end.












