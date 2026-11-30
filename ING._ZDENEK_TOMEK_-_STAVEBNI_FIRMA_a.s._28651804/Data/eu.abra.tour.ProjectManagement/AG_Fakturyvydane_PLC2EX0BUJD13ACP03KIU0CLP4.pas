uses   'eu.abra.tour.ProjectManagement.FolderManagement';

procedure FormCreate_Hook(Self: TSiteForm);
//třída TSiteForm - pro všechny agendy

var
  mAction1, mAction2: TBasicAction;
  mSepAction:TSeparatorAction;
begin
  mSepAction := Self.GetNewSeparatorAction()  ;
  mSepAction.Category :='tabList,tabDetail';

  mAction1 := Self.GetNewAction;
  mAction1.ShowControl := True;
  mAction1.ShowMenuItem := True;
  mAction1.Caption := 'Připojit FV';
  mAction1.Hint := 'Připojení externího souboru k faktuře';
  mAction1.Category := 'tabList,tabDetail';
  mAction1.OnExecute := @AddDocumentREFP;
  mSepAction := Self.GetNewSeparatorAction()  ;
  mSepAction.Category :='tabList,tabDetail';
end;


procedure AddDocumentREFP(Sender :TComponent);
begin
  AddDocument(Sender.site, Sender.DynSite.CurrentObject,'3220000101',5,600);
end;




begin
end.