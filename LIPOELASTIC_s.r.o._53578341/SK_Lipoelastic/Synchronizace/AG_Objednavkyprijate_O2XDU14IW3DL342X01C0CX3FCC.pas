  uses  '_Knihovny_ALL.Progress',
      'Synchronizace.API' ;


      const
mTable='ReceivedOrders';
mApiTable='ReceivedOrders';

 procedure Synchronizace(Sender: TObject;index:integer);
var
  mSite: TSiteForm;
  mDBGrid : TDBGrid;
 mTabList: TTabSheet;
  mObj, mObj2: TNxCustomBusinessObject;
  mOLE, mRoll, mOResult: Variant;
  mid_reportx:tstringlist;
  mr,mr0:tstringlist;
  self:TNxCustomBusinessObject;
  mi:integer;
  mBookmark : TBookmarkList;
  mIBookmark:integer;
  mICount:integer;
  mids:string;
 aString:string;
  mstring:string;
  ARequest:string;

  mQuery,mQueryID:string;
  mID:string;
  mNewQueryID:string;
  mSQL:string;
  i,ii,iii:integer;
  mTarget:string;
 mr1:tstringlist;
 mMonRows:TNxCustomBusinessMonikerCollection;
 mMonBatches:TNxCustomBusinessMonikerCollection;
 mDocqueue_ID,mFirm_ID,mStore_ID,mStorecard_ID,mDivision_ID:string   ;
 mBO:TNxCustomBusinessObject;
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
                          self:=TDynSiteForm(msite).CurrentObject;    // načtení objektu
                                     if true then begin
                                     //if TDynSiteForm(msite).CurrentObject.GetFieldValueAsBoolean('DocQueue_ID.X_New_synchonizace') then begin
                                     //                    NxShowSimpleMessage('Doklad ' + TDynSiteForm(msite).CurrentObject.DisplayName + ' není určen pro tento typ synchronizace. Použijte jiný', nil);
                                     //                    exit;
                                     //             end else begin

                                                            if index=0 then begin
                                                                   mid:='';
                                                                  if self.getfieldvalueasstring('Docqueue_ID.code')='SOPB' then
                                                                         mid:=mIportmanager(TDynSiteForm(msite),'01CPMINJW3DL342X01C0CX3FCC','CDMK5QAWZZDL342X01C0CX3FCC','S4RQ0AMDM3DL35J301C0CX3F40',self,'D7N1000101','3010000101',self.getfieldvalueasstring('DisplayName'),'','');        // sovb
                                                                  if self.getfieldvalueasstring('Docqueue_ID.code')='SOPM' then
                                                                         mid:=mIportmanager(TDynSiteForm(msite),'01CPMINJW3DL342X01C0CX3FCC','CDMK5QAWZZDL342X01C0CX3FCC','S4RQ0AMDM3DL35J301C0CX3F40',self,'E7N1000101','3010000101',self.getfieldvalueasstring('DisplayName'),'','');        // sovb
                                                                  if self.getfieldvalueasstring('Docqueue_ID.code')='SOPE' then
                                                                         mid:=mIportmanager(TDynSiteForm(msite),'01CPMINJW3DL342X01C0CX3FCC','CDMK5QAWZZDL342X01C0CX3FCC','S4RQ0AMDM3DL35J301C0CX3F40',self,'47R1000101','3010000101',self.getfieldvalueasstring('DisplayName'),'','');         // sove
                                                                  if self.getfieldvalueasstring('Docqueue_ID.code')='SOPO' then
                                                                         mid:=mIportmanager(TDynSiteForm(msite),'01CPMINJW3DL342X01C0CX3FCC','CDMK5QAWZZDL342X01C0CX3FCC','S4RQ0AMDM3DL35J301C0CX3F40',self,'47R1000101','3010000101',self.getfieldvalueasstring('DisplayName'),'','');
                                                                  if self.getfieldvalueasstring('Docqueue_ID.code')='SOPV' then
                                                                         mid:=mIportmanager(TDynSiteForm(msite),'01CPMINJW3DL342X01C0CX3FCC','CDMK5QAWZZDL342X01C0CX3FCC','S4RQ0AMDM3DL35J301C0CX3F40',self,'57R1000101','3010000101',self.getfieldvalueasstring('DisplayName'),'','');




                                                                   if mid<>'' then begin                     // načtení BO OV
                                                                                mbo:=TDynSiteForm(msite).baseobjectspace.createobject('CDMK5QAWZZDL342X01C0CX3FCC');
                                                                                try
                                                                                   mbo.load(mid,nil);


                                                                                      mTarget:='http://api.abra-cz.prod.ad.lipoelastic.com:82/Lipoelastic/';

                                                                                      mTarget:=mTargetAPI + '/';

                                                                                      if self.getfieldvalueasstring('Docqueue_ID.code')='SOPB' then
                                                                                            mQuery:=GetDocQuery_Path(mbo,'87R1000101','JJHF800101','','1120000101','~00000020F','RO',mTarget)  ;
                                                                                      if self.getfieldvalueasstring('Docqueue_ID.code')='SOPM' then
                                                                                            mQuery:=GetDocQuery_Path(mbo,'4702000101','JJHF800101','','1120000101','~00000020F','RO',mTarget)  ;
                                                                                      if self.getfieldvalueasstring('Docqueue_ID.code')='SOPE' then
                                                                                            mQuery:=GetDocQuery_Path(mbo,'77R1000101','JJHF800101','','1120000101','~00000020F','RO',mTarget)  ;
                                                                                      if self.getfieldvalueasstring('Docqueue_ID.code')='SOPO' then
                                                                                            mQuery:=GetDocQuery_Path(mbo,'1W20000101','JJHF800101','','1120000101','~00000020F','RO',mTarget)  ;
                                                                                      if self.getfieldvalueasstring('Docqueue_ID.code')='SOPV' then
                                                                                            mQuery:=GetDocQuery_Path(mbo,'97R1000101','JJHF800101','','1120000101','~00000020F','RO',mTarget)  ;

                                                                                    if msite.SiteContext.GetCompanyCache.GetUserID='SUPER00000' then  mstring:= inputbox('OV','POST',mtarget+mApiTable+'' + '       ' + mQuery)    ;


                                                                                        //mString:= APICallRest(self,'POST',mtarget,mApiTable,'',mQuery,true);  // odeslání OV
                                                                                        mString:= APICallRest(self,'POST',mtarget,'ReceivedOrders','?select=id,displayname',mQuery,true);  // odeslání OV

                                                                                          if (copy(mString,1,3)='201') or (copy(mString,1,3)='200') or (copy(mString,1,3)='204')then begin
                                                                                                   NxShowSimpleMessage('OP v CZ abře byla vytvořena',nil);
                                                                                          end else begin
                                                                                                    //NxShowSimpleMessage('Chyba v přístupu k api' + mString,nil);
                                                                                                //    iSendmsgx(msite.BaseObjectSpace,
                                                                                                //         ' API Error ' + mApiTable,     // popis
                                                                                                //          mString  + '      POST' +mtarget+mApiTable+mQuery,                          // tělo
                                                                                                //          mToMSG ,                      // komu
                                                                                                //          msite.SiteContext.GetCompanyCache.GetUserID); // kdo
                                                                                          //          mID:='';
                                                                                                    //exit;
                                                                                          end;






                                                                                      //nxshowsimplemessage(mstring,nil);
                                                                                finally
                                                                                   mbo.free;
                                                                                end;
                                                                   end;
                                                            end;
                                      end;

                      end;
                      //if mBookmark.count>0 then  ProgressDispose()   ;
                end;
            end;
    end;

     nxshowsimplemessage('Import dokončen' ,nil);

end;

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TAction;
  mMAction: TMultiAction;
begin
  mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Caption := 'Synchronizace';
  mMAction.Hint := 'Synchronizace ';
  mMAction.Category := 'tabList';
  mMAction.Items.Add('Lipoelastik CZ ');
  mMAction.OnExecuteItem := @Synchronizace;

end;

begin
end.





