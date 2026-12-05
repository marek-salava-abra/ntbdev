uses 'procesy';

procedure FormCreate_Hook(mSiteForm: TSiteForm);
  var
    mAction: TAction;
  begin
    mAction:= mSiteForm.GetNewAction;
    mAction.Name:= 'Mch_Export_Button';
    mAction.Caption:= 'Vygenerovat export do Power BI';
    mAction.ShowControl:= True;
    mAction.ShowMenuItem:= True;
    mAction.Category:= 'tabList';
    mAction.onExecute:= @Mch_Export_Button_Click;
  end;

procedure Mch_Export_Button_Click(mAction: TAction);
  var
    mSiteForm: TSiteForm;
    mObjectSpace: TNxCustomObjectSpace;
    mResult: TStringList;
  begin
    mSiteForm:= TComponent(mAction).Site;
    mObjectSpace:= mSiteForm.BaseObjectSpace;
    mResult:= Mch_Export_Proces_Run(mObjectSpace);
    ShowMessage(mResult.Text);
    mResult.Free();
  end;

begin
end.