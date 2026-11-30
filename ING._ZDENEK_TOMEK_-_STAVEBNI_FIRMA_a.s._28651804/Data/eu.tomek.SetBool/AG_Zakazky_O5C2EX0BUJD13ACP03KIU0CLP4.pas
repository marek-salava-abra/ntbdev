procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Nastaví checkbox';
  mAction.Items.Add('Studie');
  mAction.Items.Add('Demolice');
  mAction.Items.Add('DUR');
  mAction.Items.Add('DSP');
  mAction.Items.Add('DVZ');
  mAction.Items.Add('DPS');
  mAction.Items.Add('AD');
  mAction.Items.Add('Ostatní');
  mAction.Items.Add('Bez CHECK');
  //mAction.Items.Add('Revize');
  mAction.Hint := 'Provede nastavení';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @SetBoolean;

end;

procedure SetBoolean(sender:TComponent;Index:integer);
var
 mBO:TNxCustomBusinessObject;
 mSite:TSiteForm;
begin
 mSite:=TComponent(sender).BusRollSite;
 mbo:=TBusRollSiteForm(mSite).CurrentObject;
 if Assigned(mBO) then begin
   if Index=0 then begin
      mbo.SetFieldValueAsBoolean('X_sm_PS',true);
      mbo.SetFieldValueAsBoolean('X_demolice',false);
      mbo.SetFieldValueAsBoolean('X_sm_DUR',false);
      mbo.SetFieldValueAsBoolean('X_sm_DZS_DSP',false);
      mbo.SetFieldValueAsBoolean('X_sm_VDS',false);
      mbo.SetFieldValueAsBoolean('X_sm_rds',false);
      mbo.SetFieldValueAsBoolean('X_sm_AD',false);
      mbo.SetFieldValueAsBoolean('X_OstatniO',false);
      mbo.save;
   end;
   if Index=1 then begin
      mbo.SetFieldValueAsBoolean('X_sm_PS',false);
      mbo.SetFieldValueAsBoolean('X_demolice',true);
      mbo.SetFieldValueAsBoolean('X_sm_DUR',false);
      mbo.SetFieldValueAsBoolean('X_sm_DZS_DSP',false);
      mbo.SetFieldValueAsBoolean('X_sm_VDS',false);
      mbo.SetFieldValueAsBoolean('X_sm_rds',false);
      mbo.SetFieldValueAsBoolean('X_sm_AD',false);
      mbo.SetFieldValueAsBoolean('X_OstatniO',false);
      mbo.save;
   end;
   if Index=2 then begin
      mbo.SetFieldValueAsBoolean('X_sm_PS',false);
      mbo.SetFieldValueAsBoolean('X_demolice',false);
      mbo.SetFieldValueAsBoolean('X_sm_DUR',true);
      mbo.SetFieldValueAsBoolean('X_sm_DZS_DSP',false);
      mbo.SetFieldValueAsBoolean('X_sm_VDS',false);
      mbo.SetFieldValueAsBoolean('X_sm_rds',false);
      mbo.SetFieldValueAsBoolean('X_sm_AD',false);
      mbo.SetFieldValueAsBoolean('X_OstatniO',false);
      mbo.save;
   end;
   if Index=3 then begin
      mbo.SetFieldValueAsBoolean('X_sm_PS',false);
      mbo.SetFieldValueAsBoolean('X_demolice',false);
      mbo.SetFieldValueAsBoolean('X_sm_DUR',false);
      mbo.SetFieldValueAsBoolean('X_sm_DZS_DSP',true);
      mbo.SetFieldValueAsBoolean('X_sm_VDS',false);
      mbo.SetFieldValueAsBoolean('X_sm_rds',false);
      mbo.SetFieldValueAsBoolean('X_sm_AD',false);
      mbo.SetFieldValueAsBoolean('X_OstatniO',false);
      mbo.save;
   end;
   if Index=4 then begin
      mbo.SetFieldValueAsBoolean('X_sm_PS',false);
      mbo.SetFieldValueAsBoolean('X_demolice',false);
      mbo.SetFieldValueAsBoolean('X_sm_DUR',false);
      mbo.SetFieldValueAsBoolean('X_sm_DZS_DSP',false);
      mbo.SetFieldValueAsBoolean('X_sm_VDS',True);
      mbo.SetFieldValueAsBoolean('X_sm_rds',false);
      mbo.SetFieldValueAsBoolean('X_sm_AD',false);
      mbo.SetFieldValueAsBoolean('X_OstatniO',false);
      mbo.save;
   end;
   if Index=5 then begin
      mbo.SetFieldValueAsBoolean('X_sm_PS',false);
      mbo.SetFieldValueAsBoolean('X_demolice',false);
      mbo.SetFieldValueAsBoolean('X_sm_DUR',false);
      mbo.SetFieldValueAsBoolean('X_sm_DZS_DSP',false);
      mbo.SetFieldValueAsBoolean('X_sm_VDS',false);
      mbo.SetFieldValueAsBoolean('X_sm_rds',true);
      mbo.SetFieldValueAsBoolean('X_sm_AD',false);
      mbo.SetFieldValueAsBoolean('X_OstatniO',false);
      mbo.save;
   end;
   if Index=6 then begin
      mbo.SetFieldValueAsBoolean('X_sm_PS',false);
      mbo.SetFieldValueAsBoolean('X_demolice',false);
      mbo.SetFieldValueAsBoolean('X_sm_DUR',false);
      mbo.SetFieldValueAsBoolean('X_sm_DZS_DSP',false);
      mbo.SetFieldValueAsBoolean('X_sm_VDS',false);
      mbo.SetFieldValueAsBoolean('X_sm_rds',false);
      mbo.SetFieldValueAsBoolean('X_sm_AD',true);
      mbo.SetFieldValueAsBoolean('X_OstatniO',false);
      mbo.save;
   end;
   if Index=7 then begin
      mbo.SetFieldValueAsBoolean('X_sm_PS',false);
      mbo.SetFieldValueAsBoolean('X_demolice',false);
      mbo.SetFieldValueAsBoolean('X_sm_DUR',false);
      mbo.SetFieldValueAsBoolean('X_sm_DZS_DSP',false);
      mbo.SetFieldValueAsBoolean('X_sm_VDS',false);
      mbo.SetFieldValueAsBoolean('X_sm_rds',false);
      mbo.SetFieldValueAsBoolean('X_sm_AD',false);
      mbo.SetFieldValueAsBoolean('X_OstatniO',True);
      mbo.save;
   end;
   if Index=8 then begin
      mbo.SetFieldValueAsBoolean('X_sm_PS',false);
      mbo.SetFieldValueAsBoolean('X_demolice',false);
      mbo.SetFieldValueAsBoolean('X_sm_DUR',false);
      mbo.SetFieldValueAsBoolean('X_sm_DZS_DSP',false);
      mbo.SetFieldValueAsBoolean('X_sm_VDS',false);
      mbo.SetFieldValueAsBoolean('X_sm_rds',false);
      mbo.SetFieldValueAsBoolean('X_sm_AD',false);
      mbo.SetFieldValueAsBoolean('X_OstatniO',false);
      mbo.save;
   end;
 end;
end;

begin
end.