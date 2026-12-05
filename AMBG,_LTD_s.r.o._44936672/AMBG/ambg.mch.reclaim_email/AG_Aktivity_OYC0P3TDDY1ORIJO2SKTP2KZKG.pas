uses 'procesy';

procedure FormCreate_Hook(mSiteForm: TSiteForm);
  var
    mAction_01: TAction;
    mAction_02: TAction;
  begin
    mAction_01:= mSiteForm.GetNewAction;
    mAction_01.Name:= 'Ambg_Mch_Activity_Email_ReclaimReceived';
    mAction_01.Caption:= 'Odeslat email - reklamace přijata';
    mAction_01.ShowControl:= True;
    mAction_01.ShowMenuItem:= True;
    mAction_01.Category:= 'tabList';
    mAction_01.onExecute:= @Ambg_Mch_Email_Activity_ReclaimReceived_Button_Click;

    mAction_02:= mSiteForm.GetNewAction;
    mAction_02.Name:= 'Ambg_Mch_Activity_Email_ReclaimFinished';
    mAction_02.Caption:= 'Odeslat email - reklamace vyřízená';
    mAction_02.ShowControl:= True;
    mAction_02.ShowMenuItem:= True;
    mAction_02.Category:= 'tabList';
    mAction_02.onExecute:= @Ambg_Mch_Email_Activity_ReclaimFinished_Button_Click;
  end;

procedure Ambg_Mch_Email_Activity_ReclaimReceived_Button_Click(mAction: TAction);
  var
    mSiteForm: TSiteForm;
    mObjectSpace: TNxCustomObjectSpace;
  begin
    try
      mSiteForm:= TComponent(mAction).Site;
      mObjectSpace:= mSiteForm.BaseObjectSpace;
      if(Ambg_Mch_Email_Activity_ReclaimReceived_Run(mObjectSpace, TDynSiteForm(mSiteForm).CurrentObject) = True) then
        begin
          TDynSiteForm(mSiteForm).RefreshData();
          ShowMessage('Email byl úspěšně odeslán');
        end;
    except
      ShowMessage(ExceptionMessage);
    end;
  end;

procedure Ambg_Mch_Email_Activity_ReclaimFinished_Button_Click(mAction: TAction);
  var
    mSiteForm: TSiteForm;
    mObjectSpace: TNxCustomObjectSpace;
  begin
    try
      mSiteForm:= TComponent(mAction).Site;
      mObjectSpace:= mSiteForm.BaseObjectSpace;
      if(Ambg_Mch_Email_Activity_ReclaimFinished_Run(mObjectSpace, TDynSiteForm(mSiteForm).CurrentObject) = True) then
        begin
          TDynSiteForm(mSiteForm).RefreshData();
          ShowMessage('Email byl úspěšně odeslán');
        end;
    except
      ShowMessage(ExceptionMessage);
    end;
  end;

begin
end.