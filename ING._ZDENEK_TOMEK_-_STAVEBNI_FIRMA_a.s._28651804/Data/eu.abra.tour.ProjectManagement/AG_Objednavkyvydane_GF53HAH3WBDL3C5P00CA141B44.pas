 uses 'eu.abra.tour.ProjectManagement.Lib',
  'eu.abra.tour.ProjectManagement.FolderManagement',
 'eu.abra.tour.ProjectManagement.SelectForm';


 {  TOUR - 20191107 DEL
procedure _AfterCloneRec_Hook(Self: TDynSiteForm);
var i : integer;
begin

  for i := 0 to TNxHeaderBusinessObject(Self.CurrentObject).Rows.Count -1 do
     TNxHeaderBusinessObject(Self.CurrentObject).Rows.BusinessObject[i].SetFieldValueAsString('BusOrder_ID','0000000000');

end;
}

procedure _FormActivate_PostHook(Self: TSiteForm);
var
  mControl: TComponent;
  mObject: TObject;
begin
  mControl := NxFindChildControl(TDynSiteForm(Self).MainPanel, 'navRows');
  if (mControl <> Nil) then
  begin
   mObject := GetObjectProp(mControl, 'Datasource');
   GlobParams.GetOrCreateParam(dtInteger, 'IODatasetPointer').AsInteger := ObjToInt(TNxCustomObjectDataSet(GetObjectProp(mObject, 'Dataset')));
  end;
end;



procedure FormHide_Hook(Self: TSiteForm);
begin
  if GlobParams.ParamExist('IODatasetPointer') then
    GlobParams.ParamByName('IODatasetPointer').AsInteger := 0;
end;


procedure FormCreate_Hook(Self: TSiteForm);
//třída TSiteForm - pro všechny agendy

var
  mAction1, mAction2: TBasicAction;
  mSepAction:TSeparatorAction;
  //třída TBasicAction vygeneruje tlačítko a položku menu
begin
  fSite := TDynSiteForm(Self);
  // Vytvořime novou akci v agendě
  mSepAction := Self.GetNewSeparatorAction()  ;
  mSepAction.Category :='tabList,tabDetail';

  mAction1 := Self.GetNewAction;
  mAction1.ShowControl := True;
  mAction1.ShowMenuItem := True;
  mAction1.Caption := 'Připojit DL';
  mAction1.Hint := 'Připojení externího souboru k objednávce';
  mAction1.Category := 'tabList,tabDetail';
  mAction1.OnExecute := @AddDocumentREDL;
  mSepAction := Self.GetNewSeparatorAction()  ;
  mSepAction.Category :='tabList,tabDetail';


  mAction1 := Self.GetNewAction;
  mAction1.ShowControl := True;
  mAction1.ShowMenuItem := True;
  mAction1.Caption := 'Připojit SML';
  mAction1.Hint := 'Připojení externího souboru smlouvy k objednávce';
  mAction1.Category := 'tabList,tabDetail';
  mAction1.OnExecute := @AddDocumentRESOD;
  mSepAction := Self.GetNewSeparatorAction()  ;
  mSepAction.Category :='tabList,tabDetail';

  // Vytorime novou jednoduchou akci
  mAction1 := Self.GetNewAction;
  mAction1.ShowControl := True;
  mAction1.ShowMenuItem := True;
  mAction1.Caption := 'Import z rozpočtu';
  mAction1.Hint := 'Import vybraných řádků z rozpočtu nad rozeditovanou objednávkou vydanou';
  mAction1.Category := 'tabList';
  mAction1.OnExecute := @ImportFromOffer;

  mSepAction := Self.GetNewSeparatorAction()  ;
  mSepAction.Category :='tabList,tabDetail';

  mAction1:=self.GetNewAction;
  mAction1.Caption := 'Napojené FP';
  mAction1.Category := 'tabList, tabDetail';
  mAction1.OnExecute := @ShowFP;
end;


procedure AddDocumentRESOD(Sender :TComponent);
begin
   AddDocument(Sender.site, Sender.DynSite.CurrentObject,'2230000101',4,632);
end;


procedure ShowFP(Sender: TComponent);
var
  mBO: TNxCustomBusinessObject;
begin
  mBO := Sender.DynSite.CurrentObject;


  if Assigned(mBO) then begin
      Sender.DynSite.ShowSite(site_ReceivedInvoices, True,
        'QueryByUserDynSQLCondition;A.ID in (select distinct x.parent_id from receivedinvoices2 x where x.busorder_id =  '+QuotedStr(mBO.GetFieldValueAsString('X_OrderBusOrder_ID'))+');Omezení za objednávku '+mBO.DisplayName );
  end;
end;

procedure ImportFromOffer(Sender : TButton);
var
  mControl: TControl;
  mIsEdit: Boolean;
  mForm : TForm;

begin
  try
    mForm := CreateFormFind (Sender.DynSite);
    mControl := mForm.FindChildControl('selgrid');
    if assigned (mControl) then
    begin
      if mForm.ShowModal(Sender.DynSite) = mrOK then
      begin
      end;
    end;

  finally
    if assigned(mform) then
      mForm.Free;
  end;

end;

procedure AddDocumentREDL(Sender :TComponent);
begin
  AddDocument(Sender.site, Sender.DynSite.CurrentObject,'2220000101',1,632);
end;






begin
end.