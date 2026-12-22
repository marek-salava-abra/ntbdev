uses '.lib';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actSendMenu';
  mAction.Caption := 'Odešle Menu API';
  mAction.Hint := 'Odešle menu do API';
  mAction.Category := 'tabList';
  mAction.OnExecute := @SendAPI;
end;

Procedure SendAPI(sender:TComponent);
var
 mSite:TSiteForm;
 mBO:TNxCustomBusinessObject;
 mJSON:TJSONSuperObject;
begin
 mSite:=TComponent(sender).BusRollSite;
 mBO:=TBusRollSiteForm(mSite).CurrentObject;
 if Assigned(mBO) then begin
      mJSON:=TJSONSuperObject.Create;
      mJSON:=api_get('https://www.zjp.cz/api/abra/update-storemenu/?id='+mbo.OID);
      NxShowSimpleMessage('Odeslán dotaz na https://www.zjp.cz/api/abra/update-storemenu/?id='+mbo.OID+#13#10+#13#10+
                          'Výsledek:'+#13#10+#13#10+'ID: '+mJSON.S['id']+#13#10+'queued:'+BoolToStr(mJSON.B['queued'],true),msite);

 end;
end;

begin
end.