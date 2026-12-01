uses 'abra.eu.mask_importOP_B2B.XML.Objednavka_prijata';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mMAction: TMultiAction;
  mAction: TBasicAction;
  mAList: TActionList;
  i: integer;
  mAct: TBasicAction;
begin
 { mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'ImportOP_B2B';
  mAction.Hint := '';
  mAction.Category := 'tabList';
  mAction.OnExecute := @OnExec;
//  mAction.OnUpdate := @SiteIsEdited;;
}
end;



procedure OnExec(Sender: TComponent);
var
  mSite : TSiteForm;
  zadej:string;
begin
  mSite := NxFindSiteForm(Sender);
  zadej:='';
  zadej:=InputBox('zadej','Zadej',zadej);
  ImportFile(TDynSiteForm(mSite).CurrentObject.ObjectSpace, 'D:\E_SHOP\Import\' + zadej, 'D:\E_SHOP\Import\',zadej);
end;





begin
end.