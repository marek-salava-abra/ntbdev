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
                                     if TDynSiteForm(msite).CurrentObject.GetFieldValueAsBoolean('DocQueue_ID.X_New_synchonizace') then begin
                                                         NxShowSimpleMessage('Doklad ' + TDynSiteForm(msite).CurrentObject.DisplayName + ' není určen pro tento typ synchronizace. Použijte jiný', nil);
                                                         exit;
                                                  end else begin

                                                          if index=0 then begin
                                                                 mbo:=TDynSiteForm(msite).CurrentObject;
                                                                              try

                                                                                    mTarget:=mTargetAPI + '/';
                                                                                   {
                                                                                    //if self.getfieldvalueasstring('Docqueue_ID.code')='SOPB' then
                                                                                          mQuery:=GetDocQueryBatch(mbo,'20',mtarget,'4910000101','JJHF800101','','2J10000101','1N00000101')  ;

                                                                                        //  mstring:=                      inputbox('DL','POST',mtarget+'ReceiptCards'+'?select=id,displayname' + ' ' + mQuery)    ;



                                                                                  //  mString:= CallRestApi(self,'POST',mtarget,'ReceiptCards','?select=id,displayname',mQuery);  // odeslání OV

                                                                                    nxshowsimplemessage(mstring,nil);
                                                                                   }
                                                                                 //   mQuery:='{"params":{"docqueue_id": "8A10000101" } }';


                                                                                 //         mstring:=                      inputbox('DL import','POST',mtarget+'billsofdelivery'+'/import/ReceiptCards/'+copy(mstring,8,10) + '?select=id' + ' ' + mQuery)    ;

                                                                                  //  mString:= CallRestApi(self,'POST',mtarget,'billsofdelivery','/import/ReceiptCards/'+copy(mstring,8,10) + '?select=id',mQuery);  // odeslání OV




                                                                          mr:=tstringlist.Create;
                                                                          try
                                                                                 msite.BaseObjectSpace.sqlselect('select max(X_ProvideRow_ID) from IssuedOrders2 where parent_ID=' + QuotedStr(mbo.oid) + ' and X_ProvideRow_ID is not null' ,mr);
                                                                                 if mr.count>0 then begin

                                                                                 mQueryID:='{'
                                                                                              + ' "class": "CHMK5QAWZZDL342X01C0CX3FCC",'
                                                                                              +' "select": ["parent_ID"],'
                                                                                              + ' "where": " X_provideRow_ID = ' + QuotedStr(mr.Strings[0])
                                                                                              +' " '
                                                                                              +'}';
                                                                                              mString:= APICallRest(mBO,'Post',mtarget,'query','',mQueryID,true);

                                                                                             //   mstring:=                      inputbox('OV','POST',mtarget+'query' + ' ' + mQueryID)    ;

                                                                                             if (copy(mString,1,3)='200') or (copy(mString,1,3)='201') then begin
                                                                                                    NxShowSimpleMessage('Dohledán ' +mString,nil);
                                                                                                  //  if copy(mString,9,2)='ID' then begin      // záznam namezen
                                                                                                             mID:= copy(mString,22,10);
                                                                                                             //NxShowSimpleMessage('doklad ' + mDoc_ID,nil);
                                                                //                                    end;
                                                                                              end else begin
                                                                                                        NxShowSimpleMessage('Chyba v přístupu k api' + mString,nil);
                                                                                                        //iSendmsgx(msite.BaseObjectSpace,
                                                                                                        //         ' API Error ' + mtable ,     // popis
                                                                                                        //          mString  + '      Post'+mtarget+'query'+''+mQueryID,                          // tělo
                                                                                                        //          mToMSG ,                      // komu
                                                                                                        //          msite.SiteContext.GetCompanyCache.GetUserID); // kdo
                                                                                                        mID:='';
                                                                                                        //exit;
                                                                                              end;



                                                                                 // import ov do OP
                                                                                  mQuery:='{"params":{"docqueue_id": "8A10000101" } }';

                                                                                          mstring:=                      inputbox('OV','POST',mtarget+'ReceiptCards'+'/import/IssuedOrders/'+mID + '?select=id' + ' ' + mQuery)    ;


                                                                                    //             mstring:=  inputbox('PR import','POST',mtarget+'ReceiptCards'+'/import/IssuedOrders/'+mID + '?select=id' + ' ' + mQuery)    ;

                                                                                                                      //  mString:= CallRestApi(self,'POST',mtarget,'billsofdelivery','/import/ReceiptCards/'+copy(mstring,8,10) + '?select=id',mQuery);  // odeslání OV







                                                                                 end;

                                                                          finally
                                                                              mr.free;
                                                                          end;







                                                                              finally

                                                                              end;
                                                          end;
                                      end;

                      end;
                      if mBookmark.count>0 then  ProgressDispose()   ;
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
  mMAction.Hint := 'Synchronizace test';
  mMAction.Category := 'tabList';
  mMAction.Items.Add('Lipoelastik CZ bez OV');
  mMAction.Items.Add('Lipoelastik CZ s OV');
  mMAction.OnExecuteItem := @Synchronizace;

end;

begin
end.





















