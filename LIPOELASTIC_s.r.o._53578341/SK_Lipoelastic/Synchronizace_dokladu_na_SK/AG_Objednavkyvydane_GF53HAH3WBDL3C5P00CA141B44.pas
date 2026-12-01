uses  '_Knihovny_ALL.Progress',
      '_Knihovny_ALL.Parse',
      'Synchronizace_dokladu_na_SK.API';
       // ,'NxApiLib.lib' ;

      const
mTable='IssuedOrders';
mApiTable='IssuedOrders';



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
 mDocBatchRow:TNxCustomBusinessObject;
 mMonRows:TNxCustomBusinessMonikerCollection;
 mMonBatches:TNxCustomBusinessMonikerCollection;
 mDocqueue_ID,mFirm_ID,mStore_ID,mStorecard_ID,mDivision_ID:string   ;
 mBO:TNxCustomBusinessObject;
 mBatch_ID:string;
 mRow_ID:string;
 mDocRowOV_ID:string;
 mDoc_ID:string;
 mDocRowOP_ID:string;
 mxid:string;
 blat_from,blat_to, Blat_subject,Blat_body, Blat_File:string;
  aname:string;
  msestava:string;
  mPrintList:tstringlist;
  mdocnumber,mdocnumber_ID:string;
  mboolean:Boolean;
  mExtUser:string;
begin
 mdocnumber:='';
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
                          //TDynSiteForm(mSite).ActiveDataSet.RefreshCurrentItem;
                          self:=TDynSiteForm(msite).CurrentObject;    // načtení objektu
                          //self.Refresh;
                          //NxShowSimpleMessage(IntToStr(index),nil);
                          if true then begin
                          //if TDynSiteForm(msite).CurrentObject.GetFieldValueAsBoolean('DocQueue_ID.X_New_synchonizace') then begin
                          //       NxShowSimpleMessage('Doklad ' + TDynSiteForm(msite).CurrentObject.DisplayName + ' není určen pro tento typ synchronizace. Použijte jiný', nil);
                          //       exit;
                          //end else begin
                                     if self.GetFieldValueAsDateTime('X_SendDate$Date')<>0 then begin
                                           NxShowSimpleMessage('Doklad již byl odeslán dříve',nil);
                                     end else begin  //NxGetUserName='mskacel' then begin
                                          mDoc_ID:='';





                                                         if true then begin                     // načtení BO OV

                                                                            mTarget:='http://api.abra-cz.prod.ad.lipoelastic.com:82/Lipoelastic/';
                                                                            // vytvoření dokladu
                                                                            if index=0 then begin
                                                                                   // pomoc pro bilanci
                                                                              //     mQuery:=GetDocQuery(self,'9400000101','7F26300101','','51A1000101','1N00000101','RO')  ;
                                                                              //     mString:= APICallRest(self,'POST',mtarget,'ReceivedOrders','?select=id',mQuery,true);  // odeslání OV
                                                                               case self.GetFieldValueAsString('DocQueue_id.code') of
                                                                                    'SOVG':  mQuery:=GetDocQuery(self,'57C2000101','JJHF800101','','41Y0000101','6700000101','RO')  ;
                                                                                    'SOVMat': mQuery:=GetDocQuery(self,'47C2000101','JJHF800101','','3000000101','6700000101','RO')  ;
                                                                                    'SOVE':  mQuery:=GetDocQuery(self,'77R1000101','JJHF800101','','41Y0000101','6700000101','RO')  ;
                                                                                    'SOVB':  mQuery:=GetDocQuery(self,'77R1000101','JJHF800101','','41Y0000101','6700000101','RO')  ;
                                                                                    'SOVV':  mQuery:=GetDocQuery(self,'77R1000101','JJHF800101','','41Y0000101','6700000101','RO')  ;


                                                                               end;


                                                                               mString:= APICallRest(self,'POST',mtarget,'ReceivedOrders','?select=id,displayname',mQuery,true);  // odeslání OV

                                                                                         if (copy(mString,1,3)='201') then begin
                                                                                                    //NxShowSimpleMessage('doklad ' + copy(mString,14,10),nil);
                                                                                                    //if copy(mString,9,2)='ID' then begin      // záznam namezen
                                                                                                             mDoc_ID:= copy(mString,14,10);

                                                                                                              mDoc_ID:= copy(mString,14,10);

                                                                                                    // uživatel
                                                                                                    //(Self.CompanyCache.GetUserID,
                                                                                                    mExtUser:='';
                                                                                                    mExtUser:=msite.CompanyCache.GetFieldFromRoll('G1W2A2CBNNDL3DZ403KIU0CLP4',0,'X_Other_User_ID',msite.CompanyCache.GetUserID) ;
                                                                                                    //if msite.CompanyCache.GetUserID='SUPER00000' then NxShowSimpleMessage(' dokument: ' + mDoc_ID + ' Ext user : '+ mExtUser,nil);
                                                                                    //AXAX               if mExtUser<>'' then mString:=APINxSQL_String(msite.BaseObjectSpace,mtarget,'UPDATE','CreatedBy_ID=' + QuotedStr(mExtUser),'ReceivedOrders','ID=' + quotedstr(mDoc_ID));


                                                                                                             mdocnumber:=mdocnumber + ', ' + copy(mString,41,15);

                                                                                                             if mBsentemail then begin
                                                                                                                        mPrintList := TStringList.Create;
                                                                                                                        try
                                                                                                                           mPrintList.Add(self.OID);
                                                                                                                           AName := self.GetFieldValueAsString('Docqueue_ID.CODE') +'-' + inttostr(self.GetFieldValueAsInteger('Ordnumber'))  +'-' + self.GetFieldValueAsString('Period_id.CODE')+'.pdf' ;
                                                                                                                           try
                                                                                                                              CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mPrintList,'W0NZQGROZZDL342X01C0CX3FCC', '2NI0000101', rtofile, pekPDF,NxGetTempDir,aname);
                                                                                                                              Blat_File:=NxGetTempDir+'\'+aname;
                                                                                                                              try

                                                                                                                                      Blat_File:=NxGetTempDir+aname;
                                                                                                                                      mxid:='';
                                                                                                                              except
                                                                                                                              end;
                                                                                                                            except
                                                                                                                            end;
                                                                                                                        finally
                                                                                                                            mPrintList.free;
                                                                                                                        end;
                                                                                                                end;

                                                                                               //mQuery:=GetDocQuery(self,'57C2000101',mTArgetFirm_ID,'','51A1000101','5O10000101','RO')  ;
                                                                                               //mstring:='';
                                                                                               //mString:= APICallRest(self,'POST',mTargetDocumentAPI,'ReceivedOrders','?select=id,displayname',mQuery,true);  // odeslání OV
                                                                                              end else begin
                                                                                                        NxShowSimpleMessage('Chyba v přístupu k api' + mString,nil);
                                                                                              end;











                                                                               end;

                                                                                                if true then begin       // *******  dotaz na šarží
                                                                                                    mMonRows := Self.GetLoadedCollectionMonikerForFieldCode(Self.GetFieldCode('ROWS'));
                                                                                                        for i := 0 to mMonRows.Count-1 do begin
                                                                                                            //NxShowSimpleMessage(' Řádek ' + mMonRows.BusinessObject[i].GetFieldValueAsString('ID'),nil);
                                                                                                            mr:=TStringList.create;
                                                                                                            try
                                                                                                                mSite.BaseObjectSpace.SQLSelect('Select id FROM DefRollData A WHERE (A.Hidden = ' + quotedstr('N') + ' ) AND (A.CLSID = ' + quotedstr('EC2R2HSFK5UOZ5MYVJWJOHUC4S') +
                                                                                                                                                ' ) AND (A.X_Parent_ID ) = ' + quotedstr(mMonRows.BusinessObject[i].GetFieldValueAsString('ID')) ,mr);
                                                                                                                if mr.count>0 then
                                                                                                                      //if index=0 then
                                                                                                                      mDocBatchRow:=msite.BaseObjectSpace.CreateObject('EC2R2HSFK5UOZ5MYVJWJOHUC4S');
                                                                                                                         try
                                                                                                                            for ii:=0 to mr.count-1 do begin
                                                                                                                                  mDocBatchRow.load(mr.Strings[ii],nil);
                                                                                                                                      //NxShowSimpleMessage(' Pohyb šarže ' + mDocBatchRow.GetFieldValueAsString('ID'),nil);

                                                                                                                                      mBatch_ID:='';
                                                                                                                                      //mBatch_ID:=API_GetOrCreateBatch(mSite,mtarget,mDocBatchRow.GetFieldValueAsString('X_Batches'));
                                                                                                                                      mDocRowOP_ID:='';
                                                                                                                                      //mDocRowOP_ID:= API_GetOrCreateOPDocRowBatch(mSite,mtarget,mDoc_ID,mMonRows.BusinessObject[i],mBatch_ID,mDocBatchRow.GetFieldValueAsFloat('X_quantity'),index);

                                                                                                                            end;
                                                                                                                      finally
                                                                                                                         mDocBatchRow.free;
                                                                                                                      end;
                                                                                                            finally
                                                                                                                mr.free;

                                                                                                            end;
                                                                                                          // if i=mMonRows.Count-1 then NxShowSimpleMessage('Doklad s šaržemi je synchronizován',nil);
                                                                                                        end;
                                                                                                end;

                                                         end;




                                                         if index=2 then begin
                                                                // *******  dotaz na šarží
                                                                                                    mMonRows := Self.GetLoadedCollectionMonikerForFieldCode(Self.GetFieldCode('ROWS'));
                                                                                                        for i := 0 to mMonRows.Count-1 do begin
                                                                                                            //NxShowSimpleMessage(' Řádek ' + mMonRows.BusinessObject[i].GetFieldValueAsString('ID'),nil);
                                                                                                            mr:=TStringList.create;
                                                                                                            try
                                                                                                                mSite.BaseObjectSpace.SQLSelect('Select id FROM DefRollData A WHERE (A.Hidden = ' + quotedstr('N') + ' ) AND (A.CLSID = ' + quotedstr('EC2R2HSFK5UOZ5MYVJWJOHUC4S') +
                                                                                                                                                ' ) AND (A.X_Parent_ID ) = ' + quotedstr(mMonRows.BusinessObject[i].GetFieldValueAsString('ID')) ,mr);
                                                                                                                if mr.count>0 then
                                                                                                                      //if index=0 then
                                                                                                                      mDocBatchRow:=msite.BaseObjectSpace.CreateObject('EC2R2HSFK5UOZ5MYVJWJOHUC4S');
                                                                                                                         try
                                                                                                                            for ii:=0 to mr.count-1 do begin
                                                                                                                                  mDocBatchRow.load(mr.Strings[ii],nil);
                                                                                                                                      //NxShowSimpleMessage(' Pohyb šarže ' + mDocBatchRow.GetFieldValueAsString('ID'),nil);

                                                                                                                                      mBatch_ID:='';
                                                                                                                                      //mBatch_ID:=API_GetOrCreateBatch(mSite,mtarget,mDocBatchRow.GetFieldValueAsString('X_Batches'));
                                                                                                                                      mDocRowOV_ID:='';
                                                                                                                                      //mDocRowOV_ID:= API_GetOrCreateOVDocRowBatch(mSite,mtarget,mDoc_ID,mMonRows.BusinessObject[i],mBatch_ID,mDocBatchRow.GetFieldValueAsFloat('X_quantity'),index);

                                                                                                                            end;
                                                                                                                      finally
                                                                                                                        // mDocBatchRow.free;
                                                                                                                      end;
                                                                                                            finally
                                                                                                                mr.free;

                                                                                                            end;
                                                                                                          // if i=mMonRows.Count-1 then NxShowSimpleMessage('Doklad s šaržemi je synchronizován',nil);
                                                                                                        end;
                                                                                                end;


                                          // if Blat_to<>'' then begin
                                                    mPrintList := TStringList.Create;
                                                    try
                                                       //NxShowSimpleMessage('sestava vytvářena ',nil);
                                                       mPrintList.Add(self.OID);
                                                       AName := self.GetFieldValueAsString('Docqueue_ID.CODE') +'-' + inttostr(self.GetFieldValueAsInteger('Ordnumber'))  +'-' + self.GetFieldValueAsString('Period_id.CODE')+'.pdf' ;
                                                       //mSestava:='3W07000101';
                                                       //AName := self.DisplayName+'.pdf' ;
                                                       try
                                                          CFxReportManager.PrintByIDs(NxCreateContext(self.ObjectSpace),mPrintList,'W0NZQGROZZDL342X01C0CX3FCC', 'J700000101', rtofile, pekPDF,NxGetTempDir,aname);
                                                          Blat_File:=NxGetTempDir+'\'+aname;
                                                          //NxShowSimpleMessage('Report vytvořen ' + aname,nil);
                                                          try

                                                              //NxShowSimpleMessage('email vytvářen',nil);
                                                                  Blat_File:=NxGetTempDir+aname;
                                                                  mxid:='';
                                                                  mxid:=iSendMailx(self.ObjectSpace, 'Objednávka: ' + self.DisplayName , 'Právě Vám byla odeslána objednávka ze společnosti LIPOELASTIC s.r.o. s číslem: ' +  self.DisplayName, mSTargetemail, '','','#300000001', Blat_File,'5O10000101',self);
                                                                  //NxShowSimpleMessage('email odeslán ' + aname,nil);
                                                          except
                                                          end;
                                                        except
                                                        end;
                                                    finally
                                                        mPrintList.free;
                                                    end;
                                       //    end;
                                           //NxShowSimpleMessage(copy(mstring,15,10), nil);



                                      end;
                          end;
                      end;
                      if mBookmark.count>0 then  ProgressDispose()   ;
                end;
            end;
    end;

    if mdocnumber<>'' then  nxshowsimplemessage('Synchronizace dokončena, vytvořeny doklady ' + mdocnumber ,nil);

end;

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TAction;
  mMAction: TMultiAction;
begin
  mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Caption := 'Synchronizace Abra CZ ';
  mMAction.Hint := 'Synchronizace dokladu a šarží';
  mMAction.Category := 'tabList';
  mMAction.Items.Add('Synchronizace dokladu ');
  mMAction.Items.Add('Synchronizace jen šarží ');

  mMAction.OnExecuteItem := @Synchronizace;

end;




begin
end.


