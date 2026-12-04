uses 'eu.forbyt.importDobirka2.progress', 'eu.forbyt.importdobirka2.parsedata';



procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
  i : integer;
begin


  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Nahrej zásilkovnu';
  mAction.ShortCut := TextToShortCut('Ctrl+Q'); //16450;
  mAction.Hint := 'Nahraje zásilkovnu z CSV';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @ImportData;
end;

Procedure ImportData(Sender:TComponent);
var
 mSite:TsiteForm;
 mList:TStringList;
 mOpenDlg:TOpenDialog;
 mOS:TNxCustomObjectSpace;
 mParams, mParRow : TNxParameters;
 i, j, k:integer;
 mBankStatement:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mBSRow:TNxCustomBusinessObject;
 mGRows : TMultiGrid;
begin
 mSite:=TComponent(sender).DynSite;
 mOS:=msite.BaseObjectSpace;
 mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      try
        mBankStatement:=TDynSiteForm(mSite).CurrentObject;
        mRows:=mBankStatement.GetCollectionMonikerForFieldCode(mBankStatement.GetFieldCode('Rows'));
        mList := TStringList.Create;
        mList.LoadFromFile(mOpenDlg.FileName);
        mParams := ParseData(mlist);
        j:=TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count;
        ProgressInit(mSite, 'Import banky...', j);
         for i:=1 to j-1 do begin
           mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
           if NxIBStrToFloat(NxTrim(mParRow.ParamByName('dobirka').AsString,'"'))>0 then begin
           mBSRow:=mrows.AddNewObject;
           mBSRow.Prefill;
           mBSRow.SetFieldValueAsBoolean('Credit', true);
           mBSRow.SetFieldValueAsString('VarSymbol', NxTrim(mParRow.ParamByName('cis_obj').AsString,'"'));
           mBSRow.SetFieldValueAsFloat('Amount', NxIBStrToFloat(NxTrim(mParRow.ParamByName('dobirka').AsString,'"')));
           mBSRow.SetFieldValueAsDateTime('DocDate$DATE', iiCompileDate(mParRow.ParamByName('Vyzvednuti').AsString));
           end;
          ProgressSetPos(i+1);
          end;
          ProgressDispose();
         finally

         end;
      mGRows := TMultiGrid(NxFindChildControl(NxGetSiteAppForm(mSite), 'grdRows'));
        if Assigned(mGRows) then mGRows.DataSource.DataSet.Refresh;

      TDynSiteForm(mSite).ActiveDataSet.RefreshCurrentItem;
      NxShowSimpleMessage('Hotovo', msite);
    end;
  finally
  end;

end;

begin
end.