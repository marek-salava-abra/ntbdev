uses  '_Knihovny_ALL.Progress',
      '_Knihovny_ALL.Parse',
      'Synchronizace_bilance.Libs' ;

function NewDL(ABO: TNxCustomBusinessObject): string;
var
  mpoz: TNxCustomBusinessObject;
  i,ii, mPosIndex: integer;
  mMon: TNxCustomBusinessMonikerCollection;
  mRow, mNewRow,mDocBatchRowSource,mDocBatchRow: TNxCustomBusinessObject;
  mList,mr: TStringList;
  mText: string;
  mPocetDokladu,mPocetVyrobku:double;
begin
  result := '';
  mPocetDokladu:=0;
  mPocetVyrobku:=0;




















end;

procedure NewPOZExecute(Sender: TObject);
var
  mSite: TSiteForm;
  mDBGrid : TDBGrid;
  mTabList: TTabSheet;
  mi:integer;
  mBookmark : TBookmarkList;
  mIBookmark:integer;
  mICount,i:integer;
  mRow,mPOZ, mBO_source: TNxCustomBusinessObject;
  mID: string;
  mPocetDokladu,mPocetVyrobku:double;
  mMon:TNxCustomBusinessMonikerCollection;
  mList,mr: TStringList;
  mText: string;
  mQuery:string;
  mstring,mdocnumber:string;
  mb:boolean;
  aname,Blat_File:string;
  mxid:string;
    xi:integer;
begin
  mPocetDokladu:=0;
  mPocetVyrobku:=0;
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

                      end;
                      for mICount:=0 to mIBookmark do begin

                          if mBookmark.count>0 then begin
                               mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(mICount));


                          end;


                          mbo_source:=TDynSiteForm(msite).CurrentObject;
                          mMon := mbo_source.GetLoadedCollectionMonikerForFieldCode(mbo_source.GetFieldCode('ROWS'));
                                       ProgressInit(msite, 'Zpracování dat ' + '', 100);
                                        for i := 0 to mMon.Count-1 do begin
                                          mRow := mMon.BusinessObject[i];
                                             ProgressSetPos(1+NxFloor(i/mMon.Count*99), inttostr(i) +' z '+inttostr(mMon.Count));
                                             if mrow.GetFieldValueAsBoolean('Storecard_ID.ISproduct') then begin

                                                     mpoz := TDynSiteForm(msite).BaseObjectSpace.CreateObject('IVJSI1K34CJORFG1QBJOMTSVAG');
                                                            try
                                                              mPOZ.New;
                                                              mPOZ.Prefill;
                                                              mPOZ.SetFieldValueAsString('DocQueue_ID','A772000101');
                                                              mPOZ.SetFieldValueAsString('Firm_ID', mbo_source.GetFieldValueAsString('Firm_ID'));
                                                              mPOZ.SetFieldValueAsString('Division_ID', mRow.GetFieldValueAsString('Division_ID'));
                                                              mPOZ.SetFieldValueAsString('Store_ID', mStoreCalc_ID);
                                                              mPOZ.SetFieldValueAsString('StoreCard_ID', mRow.GetFieldValueAsString('StoreCard_ID'));
                                                              mPOZ.SetFieldValueAsFloat('Quantity', mRow.GetFieldValueAsfloat('Quantity'));
                                                              mPOZ.SetFieldValueAsFloat('CorrectedQuantity', mRow.GetFieldValueAsfloat('Quantity'));
                                                            // mPOZ.SetFieldValueAsString('CorrectedUnitQuantity', mRow.GetFieldValueAsString('QUnit'));



                                                              mPOZ.SetFieldValueAsString('BusOrder_ID', mRow.GetFieldValueAsString('BusOrder_ID'));
                                                              mPOZ.SetFieldValueAsString('BusProject_ID', mRow.GetFieldValueAsString('BusProject_ID'));
                                                              mPOZ.SetFieldValueAsString('BusTransaction_ID', mRow.GetFieldValueAsString('BusTransaction_ID'));

                                                              mPOZ.ClearValidateErrors;

                                                                              if Not mPOZ.Validate() then begin
                                                                                mList := TStringList.Create;
                                                                                try
                                                                                  mPOZ.GetValidateErrors(mList);
                                                                                  mText := mList.Text;
                                                                                  NxToken(mText, '=');
                                                                                  MessageDlg('Automaticky vytvořeny POZ nelze uložit z těchto důvodů:' + #13#10 + mText,
                                                                                    mtWarning, [mbOK], 0);
                                                                                finally
                                                                                  mList.Free;
                                                                                end;
                                                                              end else begin
                                                                                mPOZ.Save;


                                                                                mPocetDokladu:=mPocetDokladu+1;
                                                                                mPocetVyrobku:=mPocetVyrobku+mPOZ.getFieldValueAsFloat('Quantity');
                                                                              end;
                                                            finally
                                                                  mPOZ.Free;
                                                            end;
                                                         end else begin
                                                           //NxShowSimpleMessage('Položka ' + mrow.GetFieldValueAsString('Storecard_ID.displayname') + ' není označena jako výrobek a nebude s ní pracováno ',nil);
                                                         end;




                                        end;

                                       ProgressDispose() ;

                      // ***  odeslání api
                      if mbo_source.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.CountryCode')=mTargetCountry then begin

                              // vytvoření dokladu

                                           mQuery:=GetDocQuery(mbo_source,'2S00000101','JJHF800101','','1830000101','1N00000101','RO')  ;
                                     mstring:='';
                                    //mb:=InputQuery('Kontrola API','POST',mTargetDocumentAPI+'ReceivedOrders?select=displayname'+mQuery) ;
                                     mString:= APICallRest(mbo_source,'POST',mTargetDocumentAPI,'ReceivedOrders','?select=id,displayname',mQuery,true);  // odeslání OV
                              mdocnumber:=mdocnumber + ', ' + copy(mString,41,15);


                                    if (copy(mString,1,3)='201') then begin
                                          //NxShowSimpleMessage('doklad ' + copy(mString,14,10),nil);
                                          //if copy(mString,9,2)='ID' then begin      // záznam namezen
                                                   mdocnumber:= copy(mString,14,10);
                                                            if mBsentemail then begin
                                                                    mPrintList := TStringList.Create;
                                                                    try
                                                                       mPrintList.Add(mbo_source.OID);
                                                                       AName := mbo_source.GetFieldValueAsString('Docqueue_ID.CODE') +'-' + inttostr(mbo_source.GetFieldValueAsInteger('Ordnumber'))  +'-' + mbo_source.GetFieldValueAsString('Period_id.CODE')+'.pdf' ;
                                                                       try
                                                                          CFxReportManager.PrintByIDs(NxCreateContext(mbo_source.ObjectSpace),mPrintList,'W0NZQGROZZDL342X01C0CX3FCC', '2NI0000101', rtofile, pekPDF,NxGetTempDir,aname);
                                                                          Blat_File:=NxGetTempDir+'\'+aname;
                                                                          try

                                                                                  Blat_File:=NxGetTempDir+aname;
                                                                                  mxid:='';
                // test                                                                   mxid:=iSendMailx(self.ObjectSpace, 'Objednávka: ' + self.DisplayName , 'Právě Vám byla odeslána objednávka ze společnosti LIPOELASTIC a.s. s číslem: ' +  self.DisplayName, 'kondrickova@lipoelastic.sk;zorlikova@lipoelastic.sk', '','','3130000101', Blat_File,'1N00000101',self);
                                                                               //   mxid:=iSendMailx(mbo_source.ObjectSpace, 'Objednávka: ' + mbo_source.DisplayName , 'Právě Vám byla odeslána objednávka ze společnosti LIPOELASTIC s.r.o. s číslem: ' +  mbo_source.DisplayName, mSTargetemail, '','','3130000101', Blat_File,'1N00000101',mbo_source);

                                                                          except
                                                                          end;
                                                                        except
                                                                        end;
                                                                    finally
                                                                        mPrintList.free;
                                                                    end;
                                                            end;





                                         //   mID:=iSendMail(TDynSiteForm(msite).BaseObjectSpace, 'Byla synchronizována nová objenávka', 'Objednávka: ' + self.DisplayName , 'mromankova@lipoelastic.com;mbumbalova@lipoelastic.com;mskacel@lipoelastic.com', '','','2140000101', '' ,'1000000101','');

                                                   //NxShowSimpleMessage('doklad ' + mDoc_ID,nil);
                                          //end;
                                    end else begin
                                              NxShowSimpleMessage('Chyba v přístupu k api' + mString,nil);
                                              //exit;
                                    end;
                        end;

                      end;
                     // if mBookmark.count>0 then     ;
                end;
            end;
    end;

     NxShowSimpleMessage('Bylo vytvořeno ' + NxFloatToIBStr(mPocetDokladu) + ' dokladů , a zajištěno :' +  NxFloatToIBStr(mPocetVyrobku) + ' jednotek' , msite);




end;



procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Požadavek na výrobu';
  mAction.Hint := 'Požadavek na výrobu';
  mAction.Category := 'tabDetail, tabList';
  mAction.OnExecute := @NewPOZExecute;

end;

begin
end.