uses 'ambg.mch.hromadne_zmeny.Process';

procedure FormCreate_Hook(Self: TSiteForm);
  var
    mAction: TAction;
  begin
    mAction:= Self.GetNewAction;
    mAction.Caption:= 'Hromadný edit !!! Nemačkat !!!';
    mAction.Name:= 'AMBG_MCH_HromadneZmeny_Run_Button';
    mAction.ShowControl:= True;
    mAction.ShowMenuItem:= True;
    mAction.Category:= 'tabList';
    mAction.OnExecute:= @AMBG_MCH_HromadneZmeny_Run_Button_Click;
  end;

procedure AMBG_MCH_HromadneZmeny_Run_Button_Click(Sender: TAction);
  var
    mSiteForm: TSiteForm;
  begin
    mSiteForm:= TComponent(Sender).Site;
    AMBG_MCH_HromadneZmeny_Process_Run(mSiteForm);
  end;

begin
end.
