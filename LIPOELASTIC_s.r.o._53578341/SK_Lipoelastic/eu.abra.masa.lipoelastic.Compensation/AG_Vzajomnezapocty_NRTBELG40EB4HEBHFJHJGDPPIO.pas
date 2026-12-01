procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mMAction: TMultiAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImportCompensation';
  mAction.Caption := '##Import VZ##';
  mAction.Hint := 'naimportuje vzájemný zápočet z CZ Abra';
  mAction.Category := 'tabDetail';
  mAction.OnUpdate := @OnUpdate;
  mAction.OnExecute := @ImportCM;
end;

procedure OnUpdate(Sender: TObject);
var
  mSite: TDynSiteForm;
begin
  mSite := TDynSiteForm(TComponent(Sender).Site);
  TBasicAction(Sender).Enabled := mSite.Edit;
end;

procedure ImportCM(Sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mOpenDlg:TOpenDialog;
 mControl: TControl;
 mDataset: TNxRowsObjectDataSet;
 mRow:TNxCustomBusinessObject;
 mXMLHead:TNxScriptingXMLWrapper;
 i,j:integer;
 mBO, mRowBO:TNxCustomBusinessObject;
begin
  mSite:=TComponent(sender).DynSite;
  mOS:=mSite.BaseObjectSpace;
  mOpenDlg := TOpenDialog.Create(Sender);
  mOpenDlg.Title := 'Import xml';
  mOpenDlg.Filter := 'XML soubory (*.xml)| *.xml';
  if mOpenDlg.Execute then begin
      try
        mControl:= mSite.FindChildControl('tabRows.grdRows');
        mDataset := TNxRowsObjectDataSet(TMultiGrid(mControl).DataSource.DataSet);
        if Assigned(mDataset) then begin
          mDataSet.DisableControls;
          mXMLHead:=TNxScriptingXMLWrapper.Create;
          mXMLHead.loadFromFile(mOpenDlg.FileName);
          for i:=0 to mXMLHead.getElementsCountInArray('Compensation')-1 do begin
             for j:=0 to mXMLHead.getElementsCountInArray('Compensation['+IntToStr(i)+'].Rows.Row')-1 do begin
               mRowBO := mDataSet.CreateBusinessObject;
               mRowBO.Prefill;
               if mXMLHead.getElementAsString('Compensation['+IntToStr(i)+'].Rows.Row['+IntToStr(j)+'].Credit')='0' then
               mRowBO.SetFieldValueAsBoolean('Credit',false) else mRowBO.SetFieldValueAsBoolean('Credit',True);
               mRowBO.SetFieldValueAsString('VarSymbol',mXMLHead.getElementAsString('Compensation['+IntToStr(i)+'].Rows.Row['+IntToStr(j)+'].VarSymbol'));
               mRowBO.SetFieldValueAsFloat('Amount', mXMLHead.getElementAsFloat('Compensation['+IntToStr(i)+'].Rows.Row['+IntToStr(j)+'].Amount'));
             end;
          end;
        end;
        TDynSiteForm(mSite).ActiveDataSet.UpdateFields; //Aby se o změně dozvěděl hlavičkový dataset
        mDataset.RefreshAndRestoreLastSelectedItem;
        mDataSet.EnableControls;
      except
        NxShowSimpleMessage(ExceptionMessage,mSite);
      end;
  end;
end;

begin
end.