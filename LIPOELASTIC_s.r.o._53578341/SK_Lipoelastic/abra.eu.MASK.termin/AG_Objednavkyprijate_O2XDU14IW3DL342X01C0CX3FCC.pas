procedure OnExec(Sender: TAction; Index: integer);
var
  mSite: TSiteForm;
 mDBGrid : TDBGrid;
 mTabList: TTabSheet;
 i:integer;
   mForm: TDynSiteForm;
   mi:integer;
   mBookmark : TBookmarkList;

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




                   if (tdynsiteform(msite).CurrentObject.GetFieldValueAsString('PaymentType_ID')='3A50000101')  then begin
                                          if (tdynsiteform(msite).CurrentObject.GetFieldValueAsBoolean('Confirmed')) then begin
                                              // NxShowSimpleMessage('validace osoby', nil);


                                                  if index=0 then begin

                                                        mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders set confirmed=''A'', X_Termin_dodani=' + NxFloatToIBStr(now()) + ' where id=' + QuotedStr(tdynsiteform(msite).CurrentObject.oid));
                                                        mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders2 set DeliveryDate$Date=' + NxFloatToIBStr(now()) + ' where parent_id=' + QuotedStr(tdynsiteform(msite).CurrentObject.oid));
                                                  end;
                                                  if index=1 then begin

                                                      try
                                                        mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders set confirmed=''A'', X_Termin_dodani=' + NxFloatToIBStr(int(now())+1) + ' where id=' + QuotedStr(tdynsiteform(msite).CurrentObject.oid));
                                                        mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders2 set DeliveryDate$Date=' + NxFloatToIBStr(int(now()+1)) + ' where parent_id=' + QuotedStr(tdynsiteform(msite).CurrentObject.oid));
                                                      finally
                                                      end;

                                                  end;
                                            TDynSiteForm(mSite).ActiveDataSet.RefreshCurrentItem;



                                          end;
                   end else begin
                                                  if index=0 then begin

                                                        mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders set confirmed=''A'', X_Termin_dodani=' + NxFloatToIBStr(now()) + ' where id=' + QuotedStr(tdynsiteform(msite).CurrentObject.oid));
                                                        mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders2 set DeliveryDate$Date=' + NxFloatToIBStr(now()) + ' where parent_id=' + QuotedStr(tdynsiteform(msite).CurrentObject.oid));
                                                  end;
                                                  if index=1 then begin

                                                      try
                                                        mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders set confirmed=''A'', X_Termin_dodani=' + NxFloatToIBStr(int(now())+1) + ' where id=' + QuotedStr(tdynsiteform(msite).CurrentObject.oid));
                                                        mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders2 set DeliveryDate$Date=' + NxFloatToIBStr(int(now()+1)) + ' where parent_id=' + QuotedStr(tdynsiteform(msite).CurrentObject.oid));
                                                      finally
                                                      end;

                                                  end;
                                            TDynSiteForm(mSite).ActiveDataSet.RefreshCurrentItem;


                   end;





    end else begin

         for i := 0 to mBookmark.Count- 1 do begin
                          mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(i));
               if (tdynsiteform(msite).CurrentObject.GetFieldValueAsString('PaymentType_ID')='3A50000101')  then begin
                     if (tdynsiteform(msite).CurrentObject.GetFieldValueAsBoolean('Confirmed')) then begin
                                              // NxShowSimpleMessage('validace osoby', nil);





                                  if index=0 then begin

                                        mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders set confirmed=''A'', X_Termin_dodani=' + NxFloatToIBStr(now()) + ' where id=' + QuotedStr(tdynsiteform(msite).CurrentObject.oid));
                                        mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders2 set DeliveryDate$Date=' + NxFloatToIBStr(now()) + ' where parent_id=' + QuotedStr(tdynsiteform(msite).CurrentObject.oid));
                                  end;
                                  if index=1 then begin

                                        mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders set confirmed=''A'', X_Termin_dodani=' + NxFloatToIBStr(now()+1) + ' where id=' + QuotedStr(tdynsiteform(msite).CurrentObject.oid));
                                        mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders2 set DeliveryDate$Date=' + NxFloatToIBStr(now()+1) + ' where parent_id=' + QuotedStr(tdynsiteform(msite).CurrentObject.oid));
                                  end;
                                  TDynSiteForm(mSite).ActiveDataSet.RefreshCurrentItem;
                    end;
               end else begin
                   if index=0 then begin

                                        mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders set confirmed=''A'', X_Termin_dodani=' + NxFloatToIBStr(now()) + ' where id=' + QuotedStr(tdynsiteform(msite).CurrentObject.oid));
                                        mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders2 set DeliveryDate$Date=' + NxFloatToIBStr(now()) + ' where parent_id=' + QuotedStr(tdynsiteform(msite).CurrentObject.oid));
                                  end;
                                  if index=1 then begin

                                        mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders set confirmed=''A'', X_Termin_dodani=' + NxFloatToIBStr(now()+1) + ' where id=' + QuotedStr(tdynsiteform(msite).CurrentObject.oid));
                                        mi:=msite.BaseObjectSpace.SQLExecute('update receivedorders2 set DeliveryDate$Date=' + NxFloatToIBStr(now()+1) + ' where parent_id=' + QuotedStr(tdynsiteform(msite).CurrentObject.oid));
                                  end;
                                  TDynSiteForm(mSite).ActiveDataSet.RefreshCurrentItem;
               end;
         end;

    end;





end;


{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
  mMAction: TMultiAction;
  mAction: TBasicAction;
  mAList: TActionList;
  i: integer;
  mAct: TBasicAction;
begin
           mMAction := Self.GetNewMultiAction;
          mMAction.ShowControl := True;
          mMAction.ShowMenuItem := True;
          mMAction.Hint := 'Potvrzeno';
          mMAction.Caption := 'Potvrzeno termin ';
          mMAction.Items.Add('Dnes');
          mMAction.Items.Add('Zítra');




          mMAction.Category := 'tabList';
          mMAction.OnExecuteItem := @OnExec;


end;


begin
end.