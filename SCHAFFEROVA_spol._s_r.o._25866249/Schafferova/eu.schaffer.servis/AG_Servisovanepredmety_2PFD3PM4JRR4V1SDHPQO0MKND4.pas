uses '.fce';

{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction:= Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '## Založit nové BTK ##';
  //mAction.Hint := 'Zkopíruej SL včetně ML do zvoleného data';
  mAction.Category := 'tabList,tabDetail';
  mAction.OnExecute := @createBTK;

  mAction:= Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '## Nový servisní list ##';
  mAction.Category := 'tabList,tabDetail';
  mAction.OnExecute := @CreateNewServiceDocument;
end;

procedure CreateBTK(Sender: TComponent);
var
  mSite: TSiteForm;
  mOS: TNxCustomObjectSpace;
  mBO: TNxCustomBusinessObject;
begin
  mSite:= Sender.Site;
  mOS:= mSite.BaseObjectSpace;
  mBO:= TBusRollSiteForm(mSite).CurrentObject;
  try
    BTKFormDialog(Sender, mBO);
  finally
    mBO.Free;
  end;
end;

procedure CreateNewServiceDocument(Sender: TComponent);
var
  mServiceObject, mBO: TNxCustomBusinessObject;
  mSite: TSiteForm;
  mOS: TNxCustomObjectSpace;
begin
  mSite:= Sender.Site;
  mOS:= mSite.BaseObjectSpace;
  mServiceObject:= TBusRollSiteForm(mSite).CurrentObject;
  mBO:= mOS.CreateObject(Class_ServiceDocument);
  try
    mBO.New;
    mBO.Prefill;
    //mBO.SetFieldValueAsString('ServiceType_ID', '1400000101'); //01
    mBO.SetFieldValueAsString('ServicedObject_ID', mServiceObject.OID);
    mBO.SetFieldValueAsString('Division_ID', '3300000101');
    mBO.SetFieldValueAsFloat('EstimatedPrice', 5000);
    TDynSiteForm.ShowDynFormWithNewDocument(Site_ServiceDocuments, msite.SiteContext, mBO, mSite);
  finally
    mServiceObject.Free;
    mBO.Free;
  end;
end;




begin
end.