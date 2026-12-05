uses 'funkce';

procedure FormCreate_Hook(mSiteForm: TSiteForm);
  var
    mAction: TAction;
  begin
    mAction:= mSiteForm.GetNewAction;
    mAction.Name:= 'OV_Open_StoreCard_Filtered_Button';
    mAction.Caption:= 'Otevřít skladové karty';
    mAction.ShowControl:= True;
    mAction.ShowMenuItem:= True;
    mAction.Category:= 'tabList';
    mAction.onExecute:= @OV_Open_StoreCard_Filtered_Click;
  end;

procedure OV_Open_StoreCard_Filtered_Click(mAction: TAction);
  var
    mSiteForm: TSiteForm;
    mSelectedDocumentBO: TNxCustomBusinessObject;
  begin
    mSiteForm:= TComponent(mAction).Site;
    mSelectedDocumentBO:= TDynSiteForm(mSiteForm).CurrentObject;
    Open_StoreCard_Filtered(mSiteForm, mSelectedDocumentBO);
  end;

begin
end.