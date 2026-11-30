uses 'eu.tomek.datefromreceivedorder.lib';

procedure FormCreate_Hook(Self: TSiteForm);

var
  mAction: TAction;
begin

    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Generovat aktivitu';
    mAction.Hint := 'Vygeneruje aktivitu';
    mAction.Category := 'tabList';
    mAction.OnExecute := @GenerateActivity;
end;

procedure GenerateActivity(Sender:TComponent);
Var
 mSite:TSiteForm;
 mBusOrder:TNxCustomBusinessObject;
 mList:TStringList;
 i:Integer;
 mOS:TNxCustomObjectSpace;
begin
 mSite:=TComponent(Sender).BusRollSite;
 mOS:=mSite.BaseObjectSpace;
 mList:=TStringList.Create;
 TBusRollSiteForm(mSite).List.GetSelectedId(mList);
 try


 except
  NxShowSimpleMessage(ExceptionMessage,msite);
 end;
 mList.free;
end;

begin
end.