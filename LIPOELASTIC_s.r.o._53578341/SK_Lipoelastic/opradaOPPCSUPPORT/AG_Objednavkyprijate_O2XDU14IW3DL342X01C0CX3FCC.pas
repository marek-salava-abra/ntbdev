uses  '_Knihovny_ALL.Progress',
      '_Knihovny_ALL.Parse';

var
    result:boolean;
    mresult:boolean;
    mBookmark : TBookmarkList;
    mBustrasaction_ID:string;



procedure mOPPCSUPPORT(Sender: TAction; Index: integer);
var
 mresult:Boolean;
 mbo:TNxCustomBusinessObject;
 mSite: TSiteForm;
 mDBGrid : TDBGrid;
 mTabList: TTabSheet;
  mr:TStringList;
  i:integer;
  mi:integer;
begin
  mSite := NxFindSiteForm(Sender);
    mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
    if mTabList = nil then
        RaiseException('tabList nenalezen');
    mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
    if mDBGrid = nil then
        RaiseException('DBGrid nenalezen');
    mBookmark := mDBGrid.SelectedRows; // *** v mBookmark jsou id označených záznamu


              if mBookmark.count=0 then begin
                              // ***** lokálně bez daně
                                                                    mr:=TStringList.create;
                                                                    try
                                                                             msite.BaseObjectSpace.SQLSelect('select sum(b.localTAmountWithoutVAT) from receivedorders2 B where b.parent_id=' + QuotedStr(TDynSiteForm(msite).CurrentObject.oid),mr);
                                                                             if NxIBStrToFloat(mr.Strings[0])> TDynSiteForm(msite).CurrentObject.GetFieldValueAsFloat('localAmountWithoutVAT') then begin
                                                                             NxShowSimpleMessage('Dojde ke změně z částky ' + NxFloatToIBStr(TDynSiteForm(msite).CurrentObject.GetFieldValueAsFloat('localAmountWithoutVAT')) + ' na částku ' +  (mr.Strings[0]),nil);
                                                                                   mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders A set A.localAmountWithoutVAT=(select sum(b.localTAmountWithoutVAT) from receivedorders2 B where b.parent_id=a.id) WHERE A.id=' + QuotedStr(TDynSiteForm(msite).CurrentObject.oid));
                                                                             end;
                                                                    finally
                                                                       mr.free;
                                                                    end;


                                                      // ****** lokálně s daní
                                                                       mr:=TStringList.create;
                                                                    try
                                                                             msite.BaseObjectSpace.SQLSelect('select sum(b.localTAmount) from receivedorders2 B where b.parent_id=' + QuotedStr(TDynSiteForm(msite).CurrentObject.oid),mr);
                                                                             if NxIBStrToFloat(mr.Strings[0])> TDynSiteForm(msite).CurrentObject.GetFieldValueAsFloat('localAmount') then begin
                                                                             NxShowSimpleMessage('Dojde ke změně z částky ' + NxFloatToIBStr(TDynSiteForm(msite).CurrentObject.GetFieldValueAsFloat('localAmount')) + ' na částku ' +  (mr.Strings[0]),nil);
                                                                                   mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders A set A.localAmount=(select sum(b.localTAmount) from receivedorders2 B where b.parent_id=a.id) WHERE A.id=' + QuotedStr(TDynSiteForm(msite).CurrentObject.oid));
                                                                             end;
                                                                    finally
                                                                       mr.free;
                                                                    end;


                                                      // *****  bez daně
                                                                    mr:=TStringList.create;
                                                                    try
                                                                             msite.BaseObjectSpace.SQLSelect('select sum(b.TAmountWithoutVAT) from receivedorders2 B where b.parent_id=' + QuotedStr(TDynSiteForm(msite).CurrentObject.oid),mr);
                                                                             if NxIBStrToFloat(mr.Strings[0])> TDynSiteForm(msite).CurrentObject.GetFieldValueAsFloat('AmountWithoutVAT') then begin
                                                                             NxShowSimpleMessage('Dojde ke změně z částky ' + NxFloatToIBStr(TDynSiteForm(msite).CurrentObject.GetFieldValueAsFloat('AmountWithoutVAT')) + ' na částku ' +  (mr.Strings[0]),nil);
                                                                                   mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders A set A.AmountWithoutVAT=(select sum(b.TAmountWithoutVAT) from receivedorders2 B where b.parent_id=a.id) WHERE A.id=' + QuotedStr(TDynSiteForm(msite).CurrentObject.oid));
                                                                             end;
                                                                    finally
                                                                       mr.free;
                                                                    end;


                                                      // ****** s daní
                                                                       mr:=TStringList.create;
                                                                    try
                                                                             msite.BaseObjectSpace.SQLSelect('select sum(b.TAmount) from receivedorders2 B where b.parent_id=' + QuotedStr(TDynSiteForm(msite).CurrentObject.oid),mr);
                                                                             if NxIBStrToFloat(mr.Strings[0])> TDynSiteForm(msite).CurrentObject.GetFieldValueAsFloat('Amount') then begin
                                                                                  NxShowSimpleMessage('Dojde ke změně z částky ' + NxFloatToIBStr(TDynSiteForm(msite).CurrentObject.GetFieldValueAsFloat('Amount')) + ' na částku ' +  (mr.Strings[0]),nil);
                                                                                   mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders A set A.Amount=(select sum(b.TAmount) from receivedorders2 B where b.parent_id=a.id) WHERE A.id=' + QuotedStr(TDynSiteForm(msite).CurrentObject.oid));
                                                                             end;
                                                                    finally
                                                                       mr.free;
                                                                    end;


              end else begin
                   ProgressInit(msite, 'Zpracování souboru ' + '', 100);
                   for i := 0 to mBookmark.Count- 1 do begin
                                    ProgressSetPos(1+NxFloor(i/mBookmark.Count*99), inttostr(i) +' z '+inttostr(mBookmark.Count));
                                    mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(i));



                                                      // ***** lokálně bez daně
                                                                    mr:=TStringList.create;
                                                                    try
                                                                             msite.BaseObjectSpace.SQLSelect('select sum(b.localTAmountWithoutVAT) from receivedorders2 B where b.parent_id=' + QuotedStr(TDynSiteForm(msite).CurrentObject.oid),mr);
                                                                             if NxIBStrToFloat(mr.Strings[0])> TDynSiteForm(msite).CurrentObject.GetFieldValueAsFloat('localAmountWithoutVAT') then begin
                                                                             NxShowSimpleMessage('Dojde ke změně z částky ' + NxFloatToIBStr(TDynSiteForm(msite).CurrentObject.GetFieldValueAsFloat('localAmountWithoutVAT')) + ' na částku ' +  (mr.Strings[0]),nil);
                                                                                   mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders A set A.localAmountWithoutVAT=(select sum(b.localTAmountWithoutVAT) from receivedorders2 B where b.parent_id=a.id) WHERE A.id=' + QuotedStr(TDynSiteForm(msite).CurrentObject.oid));
                                                                             end;
                                                                    finally
                                                                       mr.free;
                                                                    end;


                                                      // ****** lokálně s daní
                                                                       mr:=TStringList.create;
                                                                    try
                                                                             msite.BaseObjectSpace.SQLSelect('select sum(b.localTAmount) from receivedorders2 B where b.parent_id=' + QuotedStr(TDynSiteForm(msite).CurrentObject.oid),mr);
                                                                             if NxIBStrToFloat(mr.Strings[0])> TDynSiteForm(msite).CurrentObject.GetFieldValueAsFloat('localAmount') then begin
                                                                             NxShowSimpleMessage('Dojde ke změně z částky ' + NxFloatToIBStr(TDynSiteForm(msite).CurrentObject.GetFieldValueAsFloat('localAmount')) + ' na částku ' +  (mr.Strings[0]),nil);
                                                                                   mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders A set A.localAmount=(select sum(b.localTAmount) from receivedorders2 B where b.parent_id=a.id) WHERE A.id=' + QuotedStr(TDynSiteForm(msite).CurrentObject.oid));
                                                                             end;
                                                                    finally
                                                                       mr.free;
                                                                    end;


                                                      // *****  bez daně
                                                                    mr:=TStringList.create;
                                                                    try
                                                                             msite.BaseObjectSpace.SQLSelect('select sum(b.TAmountWithoutVAT) from receivedorders2 B where b.parent_id=' + QuotedStr(TDynSiteForm(msite).CurrentObject.oid),mr);
                                                                             if NxIBStrToFloat(mr.Strings[0])> TDynSiteForm(msite).CurrentObject.GetFieldValueAsFloat('AmountWithoutVAT') then begin
                                                                             NxShowSimpleMessage('Dojde ke změně z částky ' + NxFloatToIBStr(TDynSiteForm(msite).CurrentObject.GetFieldValueAsFloat('AmountWithoutVAT')) + ' na částku ' +  (mr.Strings[0]),nil);
                                                                                   mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders A set A.AmountWithoutVAT=(select sum(b.TAmountWithoutVAT) from receivedorders2 B where b.parent_id=a.id) WHERE A.id=' + QuotedStr(TDynSiteForm(msite).CurrentObject.oid));
                                                                             end;
                                                                    finally
                                                                       mr.free;
                                                                    end;


                                                      // ****** s daní
                                                                       mr:=TStringList.create;
                                                                    try
                                                                             msite.BaseObjectSpace.SQLSelect('select sum(b.TAmount) from receivedorders2 B where b.parent_id=' + QuotedStr(TDynSiteForm(msite).CurrentObject.oid),mr);
                                                                             if NxIBStrToFloat(mr.Strings[0])> TDynSiteForm(msite).CurrentObject.GetFieldValueAsFloat('Amount') then begin
                                                                                  NxShowSimpleMessage('Dojde ke změně z částky ' + NxFloatToIBStr(TDynSiteForm(msite).CurrentObject.GetFieldValueAsFloat('Amount')) + ' na částku ' +  (mr.Strings[0]),nil);
                                                                                   mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders A set A.Amount=(select sum(b.TAmount) from receivedorders2 B where b.parent_id=a.id) WHERE A.id=' + QuotedStr(TDynSiteForm(msite).CurrentObject.oid));
                                                                             end;
                                                                    finally
                                                                       mr.free;
                                                                    end;


                   end;
                   ProgressDispose()   ;
              end;

end;




procedure InitSite_Hook(Self: TSiteForm);
var
mAction: TAction;
  mMAction: TMultiAction;
  mUserFilter: Boolean;
  mUser: TNxCustomBusinessObject;
begin
  mUserFilter:=false;
  mUser := Self.BaseObjectSpace.CreateObject('22AHIVDVAVE13C5S00CA141B44');            // přihlášený uživatel
  try
      mUser.Load(Self.CompanyCache.GetUserID, nil);
            if mUser.GetFieldValueAsString('Name')='Supervisor' then begin
                mmAction := Self.GetNewMultiAction;
                mmAction.ShowControl := True;
                mmAction.ShowMenuItem := True;
                mmAction.Caption := 'Oprava PC SUPPORT';
                mmAction.Hint := 'Oprava PC SUPPORT';
                mmAction.Category := 'tabList';
                mMAction.Items.Add('Oprava PC SUPPORT');
                mmAction.OnExecuteItem:= @mOPPCSUPPORT;

            end;
            mUserFilter:= true;
  finally
    mUser.Free;
  end;




end;

begin
end.