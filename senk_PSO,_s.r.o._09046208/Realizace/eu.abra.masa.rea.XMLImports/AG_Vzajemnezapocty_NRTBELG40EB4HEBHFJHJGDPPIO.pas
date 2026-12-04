procedure InitSite_Hook(Self: TSiteForm);

var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  //mAction.Name := 'Import dokladu';
  mAction.Caption := '+ Import vzájemného zápočtu';
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Category := 'tabDetail';
  mAction.Hint := 'Naimportuje XML vzájemného zápočtu';
  mAction.OnExecute := @ImportCompensation;
end;

procedure ImportCompensation(sender:TComponent);
var
 mSite:TSiteForm;
 mOpenDlg:TOpenDialog;
 mXMLHead:TNxScriptingXMLWrapper;
 mOS:TNxCustomObjectSpace;
 mControl: TControl;
 mDataset: TNxRowsObjectDataSet;
 mRow, mCurrBO: TNxCustomBusinessObject;
 i,j:integer;
begin
 mSite:=TComponent(sender).DynSite;
 if not(TDynSiteForm(mSite).Edit) then begin
        NxShowSimpleMessage('Nejste ve stavu editace, řádky nepůjde vložit.',mSite);
        exit;
 end;
 mOS:=mSite.BaseObjectSpace;
 mOpenDlg := TOpenDialog.Create(Sender);
 mOpenDlg.Filter:='XML zápočtu|*.xml';
 mOpenDlg.InitialDir:='\\sql02\AbraGen\DataExchange\VZ\';
 //mOpenDlg.Options :=[fdoFileMustExist];
 if mOpenDlg.Execute then begin
    mXMLHead := TNxScriptingXMLWrapper.Create;
    mXMLHead.loadFromFile(mOpenDlg.FileName);
     for i:=0 to mXMLHead.getElementsCountInArray('Compensation')-1 do begin
       mCurrBO:=TDynSiteForm(msite).CurrentObject;
       mCurrBO.SetFieldValueAsString('ExternalNumber',mXMLHead.getElementAsString('Compensation['+inttostr(i)+'].DisplayName'));
       mControl:= mSite.FindChildControl('tabRows.grdRows');
       mDataset := TNxRowsObjectDataSet(TMultiGrid(mControl).DataSource.DataSet);
       if Assigned(mDataset) then begin
         mDataSet.DisableControls;
         for j:=0 to  mXMLHead.getElementsCountInArray('Compensation['+inttostr(i)+'].rows.row')-1 do begin
           mRow := mDataSet.CreateBusinessObject;
           mRow.Prefill;
           if mXMLHead.getElementAsString('Compensation['+inttostr(i)+'].rows.row['+inttostr(j)+'].Credit')='Ano' then
            mRow.SetFieldValueAsBoolean('Credit',false) else mRow.SetFieldValueAsBoolean('Credit',true);
           mRow.SetFieldValueAsDateTime('DocDate$Date',mXMLHead.getElementAsDateTime('Compensation['+inttostr(i)+'].rows.row['+inttostr(j)+'].DocDate'));
           mRow.SetFieldValueAsString('VarSymbol',mXMLHead.getElementAsString('Compensation['+inttostr(i)+'].rows.row['+inttostr(j)+'].VarSymbol'));
           mRow.SetFieldValueAsFloat('Amount',mXMLHead.getElementAsFloat('Compensation['+inttostr(i)+'].rows.row['+inttostr(j)+'].Tamount'));
         end;
       end;
       NxCopyFile(mOpenDlg.FileName,NxSearchReplace(mOpenDlg.FileName,'\\sql02\AbraGen\DataExchange\VZ\','\\sql02\AbraGen\DataExchange\VZ\Processed\',[srall]));
       DeleteFile(mOpenDlg.FileName);
       TDynSiteForm(mSite).ActiveDataSet.UpdateFields; //Aby se o změně dozvěděl hlavičkový dataset
       mDataset.RefreshAndRestoreLastSelectedItem;
       mDataSet.EnableControls;
     end;
 end;
end;


begin
end.