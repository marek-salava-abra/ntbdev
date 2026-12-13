uses 'eu.cyprian.import_pr_pomeru.ParseData', 'eu.cyprian.import_pr_pomeru.Progress';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import zaměstnanců';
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
 mRows,mRows2:TNxCustomBusinessMonikerCollection;
 mRow, mRow2:TNxCustomBusinessObject;
 mList:TStringList;
 mopenDLG:TOpenDialog;
 mParams, mParRow : TNxParameters;
 i, j, k:integer;
 mMaster_ID:String;
 mNew:Boolean;
 mGRows : TMultiGrid;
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
           ProgressInit(mSite, 'Import zaměstnanců...', j);
           for i := 1 to j - 1 do begin
           mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));

           mSMBO:=mos.CreateObject(Class_WorkingRelation);
           mSMBO.New;
           mSMBO.Prefill;
           msmbo.SetFieldValueAsString('Employee_id',EMP_ID(mos,mParRow.ParamByName('id').AsString));
           msmbo.SetFieldValueAsString('EmployPattern_ID','1000000000');
           msmbo.SetFieldValueAsString('TypeOfBegin_ID','1000000000');
           msmbo.SetFieldValueAsString('Division_ID','2100000101');
           msmbo.SetFieldValueAsString('DateOfBegin$DATE',mParRow.ParamByName('nastup').AsString);
           msmbo.SetFieldValueAsString('RealDateOfBegin$DATE',mParRow.ParamByName('nastup').AsString);
           if mParRow.ParamByName('zvazek_tyd').AsFloat = 40 then
            msmbo.SetFieldValueAsString('ShiftCalendar_ID','1000000000');
           if mParRow.ParamByName('zvazek_tyd').AsFloat = 37.5 then
            msmbo.SetFieldValueAsString('ShiftCalendar_ID','1000000101');
           if mParRow.ParamByName('zvazek_tyd').AsFloat = 38.75 then
            msmbo.SetFieldValueAsString('ShiftCalendar_ID','2000000101');

           if mParRow.ParamByName('vedouci').AsString='PRAVDA' then
            msmbo.SetFieldValueAsboolean('manager',true);
           msmbo.SetFieldValueAsString('WorkPosition_ID','1000000000');
           msmbo.SetFieldValueAsString('WorkingDestination',mParRow.ParamByName('misto_vykonu').AsString);
           msmbo.SetFieldValueAsString('JobGroup_ID',JobGroup_ID(mos,mParRow.ParamByName('sk_praci').AsString));
           msmbo.SetFieldValueAsinteger('TypeOfWage',1);
           msmbo.SetFieldValueAsinteger('Category',0);
           msmbo.SetFieldValueAsFloat('WageAmount',mParRow.ParamByName('mzda').AsFloat);
           msmbo.SetFieldValueAsFloat('IndividualWeekDuty',mParRow.ParamByName('zvazek_tyd').AsFloat);
           msmbo.SetFieldValueAsFloat('TypeOfPeriod',1);
           mSMBO.save;
           mSMBO.free;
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