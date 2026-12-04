
procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Neskladová karta';
  mAction.Items.Add('Neskladová karta');
  mAction.Items.Add('Skladová karta');

  mAction.Hint := 'Změní se typ na neskladovou položku';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @ImportOnExecute;
end;


procedure ImportOnExecute(Sender: TObject; Index: integer);
var
  mSite: TSiteForm;
  mBO : TNxCustomBusinessObject;
  mIDs: TStringList;
  mOS: TNxCustomObjectSpace;
  a: Integer;
begin
  if Sender is TComponent then begin
    try
      mSite := TComponent(Sender).Site;
      mOS := mSite.SiteContext.GetObjectSpace;
      mIDs:= TStringList.Create;
      //mBO := TBusRollSiteForm(mSite).CurrentObject;
      TBusRollSiteForm(mSite).List.GetSelectedId(mIDs);
      for a:= 0 to mIDS.Count - 1 do begin
        if Index = 0 then
          mOS.SQLExecute('UPDATE StoreCards SET NonStockType = ''A'' WHERE ID = '+QuotedStr(mIDS.Strings[a]))
        else
          mOS.SQLExecute('UPDATE StoreCards SET NonStockType = ''N'' WHERE ID = '+QuotedStr(mIDS.Strings[a]));
      end;
      TBusRollSiteForm(mSite).RefreshData;
    Except
      ShowMessage('Vyskytla se chyba: ' + ExceptionMessage);
      mIDs.Free;
    end;
  end;
  mIDs.Free;
end;


begin
end.