uses 'ambg.mch.firm_import.process';

procedure FormCreate_Hook(mSiteForm: TSiteForm);
  var
    mAction: TBasicAction;
  begin
    mAction:= mSiteForm.GetNewAction();
    mAction.ShowControl:= True;
    mAction.ShowMenuItem:= True;
    mAction.Caption:= 'Import z XML';
    mAction.Hint:= 'Importuje seznam firem ze zvoleného XML souboru';
    mAction.Category:= 'tabList';
    mAction.OnExecute:= @AMBG_MCH_Firm_ImportXML_Click;

end;

procedure AMBG_MCH_Firm_ImportXML_Click(mButton: TComponent);
  var
    mOpenDialog: TOpenDialog;
    mSiteForm: TSiteForm;
    mObjectSpace:TNxCustomObjectSpace;
  begin
    try
      mOpenDialog:= TOpenDialog.Create(mButton);
      if(mOpenDialog.Execute) then
        begin
          mSiteForm:= TComponent(mButton).BusRollSite;
          mObjectSpace:= mSiteForm.BaseObjectSpace;
          AMBG_MCH_Firm_Import_Proces(mOpenDialog.FileName, mObjectSpace, mSiteForm);
          TBusRollSiteForm(mSiteForm).RefreshData;
          ShowMessage('Importování firem bylo dokončeno.');
        end
      else
        begin
          ShowMessage('Nebyl vybrán žádný soubor.');
        end;
    except
      ShowMessage('Nastala závažná chyba.' + ExceptionMessage);
    end;
    mOpenDialog.Free();
  end;

begin
end.