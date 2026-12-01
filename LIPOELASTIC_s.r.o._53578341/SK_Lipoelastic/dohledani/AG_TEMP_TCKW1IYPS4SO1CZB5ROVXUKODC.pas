 uses  '_Knihovny_ALL.Progress',
      '_Knihovny_ALL.Parse';
var
     mBookmark : TBookmarkList;






procedure plneni(Sender: TAction; Index: integer);
var
 mbo:TNxCustomBusinessObject;
 mSite: TSiteForm;
 mDBGrid : TDBGrid;
 mTabList: TTabSheet;
 x,i:integer;
   mForm: TBusRollSiteForm;
   mtext:string;
   mB_Result:boolean;
   mi:integer;
   mr,mx,mrx:tstringlist;
   mVolne,mNaDokladu,mNaVratce,mquantity:double;
   mbonew:TNxCustomBusinessObject;
   msave:Boolean;
   mIDHead,MidRow:string;
   mboolean:Boolean;
   mpocet,mvraceno,mporovnani:double;
begin

  mSite := NxFindSiteForm(Sender);
    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');
    mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu
   // mbo:= TBusRollSiteForm(mSite).CurrentObject;
    //mB_Result:=InputQuery('Zadaj parametry', 'Změna ', mtext);
  try
    ProgressInit(msite, 'Načtení souboru ' + '', 100);
    if mBookmark.count=0 then begin
                              mpocet:=0;
                              mvraceno:=0;



                              mr:=tstringlist.create;
                              try
                               mSite.BaseObjectSpace.SQLSelect('select ii2.id||ii.id||ii2.quantity from issuedinvoices2 ii2 left join issuedinvoices ii on ii.id=ii2.parent_id ' +

                                                                ' where (ii.Firm_id='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID')) +') and '+
                                                                ' (ii2.Storecard_id='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID')) +')' ,mr);

                                       if mr.count>0 then begin

                                               for i:=0 to mr.count-1 do begin
                                                           mpocet:=NxIBStrToFloat(copy(mr.Strings[i],21,10));

                                                           mrx:=TStringList.create;
                                                           try
                                                                mSite.BaseObjectSpace.SQLSelect('select sum(iix2.quantity) from IssuedCreditNotes2 iix2 where iix2.RSource_ID=' +quotedstr(copy(mr.Strings[i],1,10)),mrx);
                                                               if mrx.count>0 then mvraceno:=NxIBStrToFloat(mrx.Strings[0]) else mvraceno:=0 ;

                                                                  if mpocet>mvraceno then begin
                                                                     if mporovnani<(mpocet-mvraceno) then begin;
                                                                        MidRow:= copy(mr.Strings[i],1,10);
                                                                              TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_parent2_id',copy(mr.Strings[i],1,10));
                                                                              TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_parent_id',copy(mr.Strings[i],11,10));
                                                                              //TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_quantity',(mpocet-mvraceno));
                                                                              tBusRollSiteForm(mSite).CurrentObject.save;
                                                                             // mporovnani:= mpocet-mvraceno;
                                                                      end;
                                                                  end;


                                                           finally
                                                               mrx.free;
                                                           end;


                                               end;
                                       end;
                               finally
                                   mr.free;

                               end;




    end else begin
         for x := 0 to mBookmark.Count- 1 do begin
                          mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(x));
                         // ProgressSetPos(1+NxFloor(x/mBookmark.Count*99), inttostr(x) +' z '+inttostr(mBookmark.Count));
                          mpocet:=0;
                              mvraceno:=0;



                              mr:=tstringlist.create;
                              try
                               mSite.BaseObjectSpace.SQLSelect('select ii2.id||ii.id||ii2.quantity from issuedinvoices2 ii2 left join issuedinvoices ii on ii.id=ii2.parent_id ' +

                                                                ' where (ii.Firm_id='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Firm_ID')) +') and '+
                                                                ' (ii2.Storecard_id='+quotedstr(TBusRollSiteForm(mSite).CurrentObject.GetFieldValueAsString('X_Storecard_ID')) +')' ,mr);

                                       if mr.count>0 then begin

                                               for i:=0 to mr.count-1 do begin
                                                           mpocet:=NxIBStrToFloat(copy(mr.Strings[i],21,10));
                                                           mrx:=TStringList.create;
                                                           try
                                                                mSite.BaseObjectSpace.SQLSelect('select sum(iix2.quantity) from IssuedCreditNotes2 iix2 where iix2.RSource_ID=' +quotedstr(copy(mr.Strings[i],1,10)),mrx);
                                                               if mrx.count>0 then  mvraceno:=NxIBStrToFloat(mrx.Strings[0]) else mvraceno:=0;
                                                                  if mpocet>mvraceno then begin
                                                                     if mporovnani<(mpocet-mvraceno) then begin;
                                                                        MidRow:= copy(mr.Strings[i],1,10);
                                                                              TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_parent2_id',copy(mr.Strings[i],1,10));
                                                                              TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsString('X_parent_id',copy(mr.Strings[i],11,10));
                                                                              TBusRollSiteForm(mSite).CurrentObject.SetFieldValueAsFloat('X_quantity',(mpocet-mvraceno));
                                                                              tBusRollSiteForm(mSite).CurrentObject.save;
                                                                              //mporovnani:= mpocet-mvraceno;
                                                                      end;
                                                                  end;


                                                           finally
                                                               mrx.free;
                                                           end;


                                               end;
                                       end;
                               finally
                                   mr.free;

                               end;




         end;

    end;

 finally
ProgressDispose()   ;
         end;


end;


procedure InitSite_Hook(Self: TBusRollSiteForm);
var
mAction: TAction;
  mMAction: TMultiAction;
begin
//if (NxGetActualUserID(self.BaseObjectSpace)='SUPER00000') or (NxGetActualUserID(self.BaseObjectSpace)='1Z10000101') then begin
  mmAction := Self.GetNewMultiAction;
  mmAction.ShowControl := True;
  mmAction.ShowMenuItem := True;
  mmAction.Caption := 'Plnění hodnot z sc';
  mmAction.Hint := 'Přímý zápis';
  mmAction.Category := 'tabList';
  mMAction.Items.Add('Dohledávání dobropisu');
  mmAction.OnExecute:= @plneni;



//end ;


end;




begin
end.