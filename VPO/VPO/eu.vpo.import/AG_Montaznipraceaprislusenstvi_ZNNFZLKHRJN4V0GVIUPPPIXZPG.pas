uses 'eu.vpo.import.ParseData', 'eu.vpo.import.Progress';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import dat';
  mAction.Items.Add('Nový import');
  //mAction.Items.Add('Revize');
  mAction.Hint := 'Provede import z csv';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @ImportData;

end;

procedure ImportData(sender:Tcomponent; index:integer);
var
 mSite:TsiteForm;
 mOS:TNxCustomObjectSpace;
 mSMBO, mSMMasterBO, mbankBO, mUnitBO:TNxCustomBusinessObject;
 mPLRows:TNxCustomBusinessMonikerCollection;
 mPLRow:TNxCustomBusinessObject;
 mList:TStringList;
 mopenDLG:TOpenDialog;
 mParams, mParRow : TNxParameters;
 i, j, k:integer;
 mMaster_ID:String;
 mNew:Boolean;
 mGRows : TMultiGrid;
 mID:String;
 {'puv_cislo','nove_produktu','vyrobce','sortimen','nazev','popis','mj','dph','obj_cis'}
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:=msite.BaseObjectSpace;
  if index=0 then begin
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      try
        mList := TStringList.Create;
        mList.LoadFromFile(mOpenDlg.FileName);
        mParams := ParseData(mlist);
        j:=TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count;
        try
           ProgressInit(mSite, 'Import dat...', j);
           {['mID','Code', 'Name','X_activity_ID','X_MOPR_ID','X_Category','U_Quantity','U_Qunit',
                      'U_Position','U_Price','U_solvername','U_date','U_Status','X_BusOrder_ID','U_Popis']}
           for i := 0 to j - 1 do begin
           mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
           MID:=GetID(mOS,mParRow.ParamByName('mID').AsString);
           if (NxIsEmptyOID(mid)) then begin
           mSMBO:=mos.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
           mSMBO.new;
           mSMBO.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mParRow.ParamByName('U_Quantity').AsString));
           mSMBO.SetFieldValueAsString('X_Activity_ID', mParRow.ParamByName('X_activity_ID').AsString);
           mSMBO.SetFieldValueAsString('X_MOPR_ID', mParRow.ParamByName('X_MOPR_ID').AsString);
           mSMBO.SetFieldValueAsString('U_Qunit',mParRow.ParamByName('U_Qunit').AsString);
           mSMBO.SetFieldValueAsString('U_Popis',mParRow.ParamByName('U_Popis').AsString);
           mSMBO.SetFieldValueAsString('U_position',mParRow.ParamByName('U_Position').AsString);
           mSMBO.SetFieldValueAsString('Code',mParRow.ParamByName('Code').AsString);
           mSMBO.SetFieldValueAsString('Name',mParRow.ParamByName('Name').AsString);
           mSMBO.SetFieldValueAsString('U_SolverName',mParRow.ParamByName('U_SolverName').AsString);
           mSMBO.SetFieldValueAsDateTime('U_date',mParRow.ParamByName('U_Date').AsDateTime);
           mSMBO.SetFieldValueAsString('X_BusOrder_ID',mParRow.ParamByName('X_BusOrder_ID').AsString);
           mSMBO.SetFieldValueAsInteger('U_status',mParRow.ParamByName('U_status').AsInteger);
           mSMBO.save;
           mSMBO.free;
           end;
           ProgressSetPos(i+1);
           end;



        finally
          ProgressDispose();

        end;
      finally
      end;
    end;
  finally
  end;
  end;

end;
begin
end.