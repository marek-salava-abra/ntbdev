  uses  '_Knihovny_ALL.Progress',
      '_Knihovny_ALL.Parse',
      '_Knihovny_ALL.head',
      'NxApiLib.lib','_GlobalSettings.Konstanty' ;


      const
mTable='StoreBatches';
mApiTable='StoreBatches';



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
  i,ii,iii,x:integer;
  mTarget:string;
 mr1:tstringlist;
 mMonRows:TNxCustomBusinessMonikerCollection;
 mMonBatches:TNxCustomBusinessMonikerCollection;
 mjson,mTargetJson,mQueryJson:TJSONSuperObject;
 mboolean:boolean;
 mNewQueryrow:string;
 mParseListValue:tstringlist;
 mpocet:integer;

begin
  mids:='';
  mpocet:=0;
  if Sender is TComponent then mSite := TComponent(Sender).Site;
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
                      mTarget:=mTargetAPI+ '/';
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
                          self:=TBusRollSiteForm(msite).CurrentObject;    // načtení objektu
                          mString:='';
                          mString:=APINxSQL_String(msite.BaseObjectSpace,mtarget,'SELECT','ExpirationDate$Date,X_mat1,X_mat2,X_mat3,X_mat4,X_mat5,X_mat6,X_MAT1_PROC,X_MAT2_PROC,X_MAT3_PROC,X_MAT4_PROC,X_MAT5_PROC,X_MAT6_PROC,X_Parent_ID','StoreBatches','Name=' + quotedstr(self.GetFieldValueAsString('Name')) + ' and Storecard_ID=' + quotedstr(self.GetFieldValueAsString('Storecard_ID')) );

                           if AnsiPos(';',mstring)>0 then begin
                                              // parse
                                              mParseListValue:=TStringList.create;
                                              try
                                                  mParseListValue:=ParsevalueLight(mString,';');
                                                  //for x:=0 to mParseListValue.count-1 do begin
                                                     //NxShowSimpleMessage(mParseListValue.Strings[1],nil);

                                                     // if (NxIBStrToFloat(mParseListValue.Strings[0])<> self.GetFieldValueAsDateTime('ExpirationDate$Date')) and (NxIBStrToFloat(mParseListValue.Strings[0])>100) then
                                                     //                                 self.setFieldValueAsDateTime('ExpirationDate$Date',NxIBStrToFloat(mParseListValue.Strings[0]));

                                                      //if self.getFieldValueAsString('X_mat1')<> mParseListValue.Strings[1] then
                                                                                   self.setFieldValueAsString('X_mat1',mParseListValue.Strings[1]);
                                                      //if self.getFieldValueAsString('X_mat2')<> mParseListValue.Strings[2] then
                                                                                   self.setFieldValueAsString('X_mat2',mParseListValue.Strings[2]);
                                                      //if self.getFieldValueAsString('X_mat3')<> mParseListValue.Strings[3] then
                                                                                   self.setFieldValueAsString('X_mat3',mParseListValue.Strings[3]);
                                                      //if self.getFieldValueAsString('X_mat4')<> mParseListValue.Strings[4] then
                                                                                   self.setFieldValueAsString('X_mat4',mParseListValue.Strings[4]);
                                                      //if self.getFieldValueAsString('X_mat5')<> mParseListValue.Strings[5] then
                                                                                   self.setFieldValueAsString('X_mat5',mParseListValue.Strings[5]);
                                                    //  if self.getFieldValueAsString('X_mat6')<> mParseListValue.Strings[6] then
                                                    //                               self.setFieldValueAsString('X_mat6',mParseListValue.Strings[6]);


                                                      //if self.GetFieldValueAsInteger('X_MAT1_PROC')<> StrToInt(mParseListValue.Strings[7]) then
                                                                                   self.SetFieldValueAsInteger('X_MAT1_PROC',StrToInt(mParseListValue.Strings[7]));

                                                      //if self.GetFieldValueAsInteger('X_MAT2_PROC')<> StrToInt(mParseListValue.Strings[8]) then
                                                                                   self.SetFieldValueAsInteger('X_MAT2_PROC',StrToInt(mParseListValue.Strings[8]));
                                                      //if self.GetFieldValueAsInteger('X_MAT3_PROC')<> StrToInt(mParseListValue.Strings[9]) then
                                                                                   self.SetFieldValueAsInteger('X_MAT3_PROC',StrToInt(mParseListValue.Strings[9]));
                                                      //if self.GetFieldValueAsInteger('X_MAT4_PROC')<> StrToInt(mParseListValue.Strings[10]) then
                                                                                   self.SetFieldValueAsInteger('X_MAT4_PROC',StrToInt(mParseListValue.Strings[10]));
                                                      //if self.GetFieldValueAsInteger('X_MAT5_PROC')<> StrToInt(mParseListValue.Strings[11]) then
                                                                                   self.SetFieldValueAsInteger('X_MAT5_PROC',StrToInt(mParseListValue.Strings[11]));
                                                     // if self.GetFieldValueAsInteger('X_MAT6_PROC')<> StrToInt(mParseListValue.Strings[12]) then
                                                     //                              self.SetFieldValueAsInteger('X_MAT6_PROC',StrToInt(mParseListValue.Strings[12]));


                                                     // if self.getFieldValueAsString('X_Parent_ID')<> mParseListValue.Strings[13] then
                                                     //                              self.setFieldValueAsString('X_Parent_ID',mParseListValue.Strings[13]);
                                                  //end;
                                                        self.save;
                                                                  mpocet:=mpocet+1;
                                              finally
                                                  mParseListValue.free;
                                              end;













                          end;


                          //mString:=APINxSQL_String(msite.BaseObjectSpace,mtarget,'UPDATE','CreatedBy_ID=' + QuotedStr('SUPER00000'),'StoreDocuments','ID=' + quotedstr(self.OID));



{                           //if index=1 then begin
                              mMonRows := self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('ROWS'));
                                   for I:=0 to mMonRows.count-1 do begin
                                         mtarget:=mTargetAPI+ '/';
                                         mString:=APINxSQL_String(msite.BaseObjectSpace,mtarget,'SELECT','UnitPrice,id,Storecard_ID','StoreDocuments2','ID=' + quotedstr(mMonRows.BusinessObject[I].OID));

                                         if AnsiPos(';',mstring)>0 then begin
                                              // parse
                                              mParseListValue:=TStringList.create;
                                              try
                                                  mParseListValue:=ParsevalueLight(mString,';');
                                                  for x:=0 to mParseListValue.count-1 do begin
                                                      NxShowSimpleMessage(mParseListValue.Strings[x],nil);
                                                  end;

                                              finally
                                                  mParseListValue.free;
                                              end;
                                         end else begin
                                             NxShowSimpleMessage(mstring ,nil)  ;
                                         end;



                                   end;
                                }
                          //if Assigned(mDBGrid) then mDBGrid.DataSource.DataSet.Refresh;

                      end;
                      if mBookmark.count>0 then ProgressDispose ();

                end;
            end;
    end;
    NxShowSimpleMessage('Počet oprav : ' + inttostr(mpocet) ,nil);
end;



procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TAction;
  mMAction: TMultiAction;
begin
  mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Caption := 'Test api';
  mMAction.Hint := 'Test api ';
  mMAction.Category := 'tabList';
  mMAction.Items.Add('Načtení z externího zdroje');
  mMAction.Items.Add('Odeslání do jiné databáze');
  mMAction.OnExecuteItem := @Synchronizace;

end;

begin
end.





