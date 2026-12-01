uses  '_Knihovny_ALL.Progress',
      '_Knihovny_ALL.Parse';
var
     mBookmark : TBookmarkList;

procedure inovortho(Sender: TAction; Index: integer);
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
   mMon:TNxCustomBusinessMonikerCollection;
begin
 // mtext:='Description=' + quotedstr('');
  mSite := NxFindSiteForm(Sender);
    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');
    mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu
    mbo:= TDynSiteForm(mSite).CurrentObject;
   // mB_Result:=InputQuery('Zadaj parametry', 'Změna ', mtext);
    if mBookmark.count=0 then begin


                                   TDynSiteForm(mSite).CurrentObject.SetFieldValueAsString('IntrastatDeliveryTerm_ID','A000000000')  ;
                                   TDynSiteForm(mSite).CurrentObject.SetFieldValueAsString('IntrastatTransportationType_ID','2000000000')  ;
                                   TDynSiteForm(mSite).CurrentObject.SetFieldValueAsString('IntrastatTransactionType_ID','6000000000')  ;

                                  TDynSiteForm(mSite).CurrentObject.save;
                              TDynSiteForm(mSite).ActiveDataSet.RefreshCurrentItem ;




    end else begin
         for i := 0 to mBookmark.Count- 1 do begin
                          mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(i));
                                    TDynSiteForm(mSite).CurrentObject.SetFieldValueAsString('IntrastatDeliveryTerm_ID','A000000000')  ;
                                    TDynSiteForm(mSite).CurrentObject.SetFieldValueAsString('IntrastatTransportationType_ID','2000000000')  ;
                                    TDynSiteForm(mSite).CurrentObject.SetFieldValueAsString('IntrastatTransactionType_ID','6000000000')  ;
                                      // mMon := TDynSiteForm(mSite).CurrentObject.GetLoadedCollectionMonikerForFieldCode(TDynSiteForm(mSite).CurrentObject.GetFieldCode('ROWS'));

                                      //for j:= 0 to mMon.count -1 do begin
                                      //     ProgressSetPos(1+NxFloor(j/mMon.count), inttostr(j) +' z '+inttostr(mMon.count));
                                      //          mMon.BusinessObject[j].SetFieldValueAsinteger('ESLStatus',0);
                                      //          mMon.BusinessObject[j].SetFieldValueAsstring('VATIndex_ID','7000000000');
                                      //end;

                                      TDynSiteForm(mSite).CurrentObject.save;
                                      TDynSiteForm(mSite).ActiveDataSet.RefreshCurrentItem ;
                           //end;



                                  //mMon := TDynSiteForm(mSite).CurrentObject.GetLoadedCollectionMonikerForFieldCode(TDynSiteForm(mSite).CurrentObject.GetFieldCode('ROWS'));

                                      //for j:= 0 to mMon.count -1 do begin
                                                //mMon.BusinessObject[j].SetFieldValueAsBoolean('ToESL',False);
                                      //          mMon.BusinessObject[j].SetFieldValueAsinteger('ESLStatus',1);
                                      //          mMon.BusinessObject[j].SetFieldValueAsBoolean('ToIntrastat',True);
                                      //          mMon.BusinessObject[j].SetFieldValueAsstring('VATIndex_ID','7000000000');
                                      //          mMon.BusinessObject[j].SetFieldValueAsstring('X_Duvod_Vraceni','1T00000000');


                                      //end;






                                   TDynSiteForm(mSite).ActiveDataSet.RefreshCurrentItem ;
                //           end;







         end;
       //  TDynSiteForm(mSite).ActiveDataSet.RefreshCurrentItem ;
    end;





end;


procedure InitSite_Hook(Self: TDynSiteForm);
var
mAction: TAction;
  mMAction: TMultiAction;
begin

  mmAction := Self.GetNewMultiAction;
  mmAction.ShowControl := True;
  mmAction.ShowMenuItem := True;
  mmAction.Caption := 'Intrastat dodací podmínky';
  mmAction.Hint := 'Intrastat dodací podmínky';
  mmAction.Category := 'tabList';
  mMAction.Items.Add('Intrastat dodací podmínky');


  mmAction.OnExecute:= @inovortho;



end;


begin
end.