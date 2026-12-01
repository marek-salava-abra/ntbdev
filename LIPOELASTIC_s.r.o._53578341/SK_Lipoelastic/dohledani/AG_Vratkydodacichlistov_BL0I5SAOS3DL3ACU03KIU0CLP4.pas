uses  '_Knihovny_ALL.Progress',
      '_Knihovny_ALL.Parse';

{
Vyvoláva sa po vykonaní inicializácie agendy/formulára. V tomto okamihu je už na formulári dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mMAction: TMultiAction;
  mCAction: TBasicAction;
  mAList: TActionList;
  i : integer;
  mUser: TNxCustomBusinessObject;
  mC: TControl;
begin

                mMAction := Self.GetNewMultiAction;
                mMAction.ShowControl := True;
                mMAction.ShowMenuItem := True;
                mMAction.Hint := '';
                mMAction.Caption := 'Dohledání DL a zapis sc';
                mMAction.Items.Add('Dohledání DL a zapis sc ');
                mMAction.Category := 'tabList';
                mMAction.OnExecuteItem := @NewOVClick;

end;




procedure NewOVClick(sender: TBasicAction;index: Integer);
var
  mBO_row : TNxCustomBusinessObject;
  i,ii,iii,xa:integer;
  mSite: TDynSiteForm;
  mDBGrid : TDBGrid;
  mTabList: TTabSheet;
  mBookmark : TBookmarkList;
  Pot_zaznam : string;
  Xresult:Boolean;
  Pocet_zaznamu:integer;
  opakovani:integer;
  mStore_id:string;
  mDocQueue_ID:string;
  mHead1: TNxCustomBusinessObject;
  mHead : TNxHeaderBusinessObject;
  mMonRows,mMonBatches: TNxCustomBusinessMonikerCollection;
  mRow,mBO: TNxCustomBusinessObject;
  mr:tstringlist;
  mRowQuantity,mBatchQuantity: double;
  mPomRowQuantity,mPomBatchQuantity, mPouzito: double;
begin
   try
    msite:=TComponent(Sender).DynSite;
    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');
    mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu

      ProgressInit(msite, 'Načtení souboru ' , 100);
        if mBookmark.Count = 0 then begin
                 mHead := TNxHeaderBusinessObject(TDynSiteForm(mSite).CurrentObject);
            try
            mMonRows := mHead.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('ROWS'));
             for i := 0 to mMonRows.Count - 1 do begin
                  mRow:=mMonRows.BusinessObject[i];
                      // NxShowSimpleMessage('řádek',nil);

                       if mrow.GetFieldValueAsInteger('Storecard_id.Category')>0 then begin     // pokud není obyčejná
                              mMonBatches := mrow.GetLoadedCollectionMonikerForFieldCode(mrow.GetFieldCode('DocRowBatches'));
                                mPomRowQuantity:=0;
                                mRowQuantity:=mMonRows.BusinessObject[i].getFieldValueAsFloat('Quantity');


                                for ii := 0 to mMonBatches.Count - 1 do begin
                                  //    NxShowSimpleMessage('šarže',nil);
                                      mPomBatchQuantity:=0;
                                      mBatchQuantity:=mMonBatches.BusinessObject[ii].getFieldValueAsFloat('Quantity');

                                      mr:=tstringlist.create;
                                      try
                                          msite.BaseObjectSpace.SQLSelect('SELECT id FROM DefRollData A WHERE a.hidden=''N'' AND A.CLSID = ''4X1IYWOBKUEOVJ01Y43A5DNJ04'' and (x_quantity>X_dodano) and A.X_Storecard_ID = ' +quotedstr(mRow.GetFieldValueAsString('Storecard_ID')),mr);
                                          if mr.count>0 then begin
                                               //NxShowSimpleMessage('šarže nalezena',nil);
                                               mbo:=msite.BaseObjectSpace.CreateObject('4X1IYWOBKUEOVJ01Y43A5DNJ04');
                                               try
                                                  for iii:=0 to mr.count-1 do begin
                                                     mPouzito:=0;
                                                     mbo.load(mr.Strings[iii],nil);

                                                     //NxShowSimpleMessage(mbo.GetFieldValueAsString('X_Batches') + ' = ' + mMonBatches.BusinessObject[ii].getFieldValueAsString('StoreBatch_ID'),nil);

                                                     if  mMonBatches.BusinessObject[ii].getFieldValueAsFloat('Quantity') >= ((mbo.GetFieldValueAsFloat('X_quantity') -(mbo.GetFieldValueAsFloat('X_dodano')))) then begin
                                                           mpouzito:=(mbo.GetFieldValueAsFloat('X_quantity') -(mbo.GetFieldValueAsFloat('X_dodano'))) ;
                                                           //mbo.save;
                                                           mPomBatchQuantity:=mPomBatchQuantity+mPouzito;
                                                          mPomRowQuantity:=mPomRowQuantity+mPouzito;
                                                     end else begin

                                                          mpouzito:= mMonBatches.BusinessObject[ii].getFieldValueAsFloat('Quantity') ;
                                                          mPomBatchQuantity:=mPomBatchQuantity+mPouzito;
                                                          mPomRowQuantity:=mPomRowQuantity+mPouzito;
                                                     end;
                                                          mbo.setFieldValueAsFloat('X_dodano',mbo.getFieldValueAsFloat('X_dodano') + mPouzito);
                                                          mbo.save;
                                                  end;
                                               finally
                                                   mbo.free;
                                               end;
                                          end;
                                      if mPomBatchQuantity=0 then mMonBatches.BusinessObject[ii].MarkForDelete;
                                    //  if mMonBatches.BusinessObject[ii].getFieldValueAsFloat('Quantity')<> mPouzito then  begin
                                           mMonBatches.BusinessObject[ii].setFieldValueAsFloat('Quantity',mPomBatchQuantity);

                                           //   NxShowSimpleMessage( 'zmena na šarži z ' + NxFloatToIBStr(mMonBatches.BusinessObject[ii].getFieldValueAsFloat('Quantity')) +
                                           //   ' na ' + NxFloatToIBStr(mPomBatchQuantity) ,nil);
                                    //  end;
                                      finally

                                      end;

                                      //mMonRows.BusinessObject[i].SetFieldValueAsString('Storedoc_ID', );
                                      //mMonBatches.BusinessObject[ii].SetFieldValueAsString('StoreBatch', );
                                if mPomBatchQuantity=0 then mMonBatches.BusinessObject[ii].MarkForDelete;
                                end;;

                       end;  // skladová karta je šarže

                       if mPomRowQuantity=0 then mMonRows.BusinessObject[i].MarkForDelete;
                                      if mMonRows.BusinessObject[i].getFieldValueAsFloat('Quantity')<> mPomRowQuantity then  begin
                                           mMonRows.BusinessObject[i].setFieldValueAsFloat('Quantity',mPomRowQuantity);

                                         //     NxShowSimpleMessage( 'zmena na radku z ' + NxFloatToIBStr(mMonRows.BusinessObject[i].getFieldValueAsFloat('Quantity')) +
                                         //     ' na ' + NxFloatToIBStr(mPomRowQuantity) ,nil);
                                      end;



                 end;
                 mhead.SetFieldValueAsString('Description','zpracovane');

            mHead.save ;
             finally

             end;

        end else begin

             for xa := 0 to mBookmark.Count- 1 do begin
                          mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(xa));
                         ProgressSetPos(1+NxFloor((xa/mBookMark.Count)*99), inttostr(xa) +' z '+inttostr(mBookMark.Count));



                        mHead := TNxHeaderBusinessObject(TDynSiteForm(mSite).CurrentObject);
                            mMonRows := mHead.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('ROWS'));
                             for i := 0 to mMonRows.Count - 1 do begin
                                  mRow:=mMonRows.BusinessObject[i];
                                      // NxShowSimpleMessage('řádek',nil);

                                       if mrow.GetFieldValueAsInteger('Storecard_id.Category')>0 then begin     // pokud není obyčejná
                                              mMonBatches := mrow.GetLoadedCollectionMonikerForFieldCode(mrow.GetFieldCode('DocRowBatches'));
                                                mPomRowQuantity:=0;
                                                mRowQuantity:=mMonRows.BusinessObject[i].getFieldValueAsFloat('Quantity');
                                                for ii := 0 to mMonBatches.Count - 1 do begin
                                                  //    NxShowSimpleMessage('šarže',nil);
                                                      mPomBatchQuantity:=0;
                                                      mBatchQuantity:=mMonBatches.BusinessObject[ii].getFieldValueAsFloat('Quantity');

                                                      mr:=tstringlist.create;
                                                      try
                                                          msite.BaseObjectSpace.SQLSelect('SELECT id FROM DefRollData A WHERE a.hidden=''N'' AND A.CLSID = ''4X1IYWOBKUEOVJ01Y43A5DNJ04'' and (x_quantity>X_dodano) and A.X_Batches = ' +quotedstr(mMonBatches.BusinessObject[ii].getFieldValueAsString('StoreBatch_ID')),mr);
                                                          if mr.count>0 then begin
                                                               //NxShowSimpleMessage('šarže nalezena',nil);
                                                               mbo:=msite.BaseObjectSpace.CreateObject('4X1IYWOBKUEOVJ01Y43A5DNJ04');
                                                               try
                                                                  for iii:=0 to mr.count-1 do begin
                                                                     mPouzito:=0;
                                                                     mbo.load(mr.Strings[iii],nil);

                                                                     //NxShowSimpleMessage(mbo.GetFieldValueAsString('X_Batches') + ' = ' + mMonBatches.BusinessObject[ii].getFieldValueAsString('StoreBatch_ID'),nil);

                                                                     if  mMonBatches.BusinessObject[ii].getFieldValueAsFloat('Quantity') >= ((mbo.GetFieldValueAsFloat('X_quantity') -(mbo.GetFieldValueAsFloat('X_dodano')))) then begin
                                                                           mpouzito:=(mbo.GetFieldValueAsFloat('X_quantity') -(mbo.GetFieldValueAsFloat('X_dodano'))) ;
                                                                           //mbo.save;
                                                                           mPomBatchQuantity:=mPomBatchQuantity+mPouzito;
                                                                          mPomRowQuantity:=mPomRowQuantity+mPouzito;
                                                                     end else begin

                                                                          mpouzito:= mMonBatches.BusinessObject[ii].getFieldValueAsFloat('Quantity') ;
                                                                          mPomBatchQuantity:=mPomBatchQuantity+mPouzito;
                                                                          mPomRowQuantity:=mPomRowQuantity+mPouzito;
                                                                     end;
                                                                          mbo.setFieldValueAsFloat('X_dodano',mPouzito);
                                                                          mbo.save;
                                                                  end;
                                                               finally
                                                                   mbo.free;
                                                               end;
                                                          end;
                                                      if mPomBatchQuantity=0 then mMonBatches.BusinessObject[ii].MarkForDelete;
                                                      if mMonBatches.BusinessObject[ii].getFieldValueAsFloat('Quantity')<> mPouzito then  begin
                                                           mMonBatches.BusinessObject[ii].setFieldValueAsFloat('Quantity',mPomBatchQuantity);

                                                           //   NxShowSimpleMessage( 'zmena na šarži z ' + NxFloatToIBStr(mMonBatches.BusinessObject[ii].getFieldValueAsFloat('Quantity')) +
                                                           //   ' na ' + NxFloatToIBStr(mPomBatchQuantity) ,nil);
                                                      end;
                                                      finally

                                                      end;

                                                      //mMonRows.BusinessObject[i].SetFieldValueAsString('Storedoc_ID', );
                                                      //mMonBatches.BusinessObject[ii].SetFieldValueAsString('StoreBatch', );
                                                if mPomBatchQuantity=0 then mMonBatches.BusinessObject[ii].MarkForDelete;
                                                end;;

                                       end;  // skladová karta je šarže

                                       if mPomRowQuantity=0 then mMonRows.BusinessObject[i].MarkForDelete;
                                                      if mMonRows.BusinessObject[i].getFieldValueAsFloat('Quantity')<> mPomRowQuantity then  begin
                                                           mMonRows.BusinessObject[i].setFieldValueAsFloat('Quantity',mPomRowQuantity);

                                                         //     NxShowSimpleMessage( 'zmena na radku z ' + NxFloatToIBStr(mMonRows.BusinessObject[i].getFieldValueAsFloat('Quantity')) +
                                                         //     ' na ' + NxFloatToIBStr(mPomRowQuantity) ,nil);
                                                      end;



                             end;
                             mhead.SetFieldValueAsString('Description','zpracovane');

                                      mHead.save ;

                        end;

                  end;

     finally
          ProgressDispose() ;
     end;
end;


begin
end.

