uses '.lib';

procedure MQPrep_ExecuteItem(Sender: TComponent; Index: Integer);
var
  mSite: TSiteForm;
  mConstants: String;
begin
  mSite := Sender.Site;
  case Index of
    0: mConstants := MQPrep_PrepareReceivedOrderStates(mSite.BaseObjectSpace);
    1: mConstants := MQPrep_PrepareTransportStoreCardCategory(mSite.BaseObjectSpace);
    2: mConstants := MQPrep_PrepareDocQueues(mSite.BaseObjectSpace);
    else Exit;
  end;
  NxShowEditorSite(mSite.SiteContext, mConstants, True);
end;

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.Name := 'MQPrepSetup';
  mAction.Caption := 'Příprava synchronizace';
  mAction.Hint := 'Doplní chybějící záznamy pro vybraný číselník a otevře editor s konstantami.';
  mAction.Category := 'tabList';
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Items.Add('Procesní stavy přijatých objednávek');
  mAction.Items.Add('Skladový typ dopravy #DS');
  mAction.Items.Add('Řady dokladů');
  mAction.OnExecuteItem := @MQPrep_ExecuteItem;
end;

begin
end.
