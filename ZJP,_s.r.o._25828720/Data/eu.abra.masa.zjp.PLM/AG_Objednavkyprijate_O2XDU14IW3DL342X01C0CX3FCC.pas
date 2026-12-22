
procedure InitSite_Hook(Self: TSiteForm);
var
  mMAction: TMultiAction;

  i: integer;
  mUser : TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;


  mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Hint := 'Pohyby objednávky';
  mMAction.Caption := 'Pohyby objednávky';
  mMAction.Items.Add('Pohyby OP');
  mMAction.Category := 'tabList, tabDetail';
  mMAction.OnExecuteItem := @ShowRO;

  {mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Hint := 'VYP Ohyb';
  mMAction.Caption := 'VYP Ohyb';
  mMAction.Items.Add('VYP Ohyb');
  mMAction.Category := 'tabList, tabDetail';
  mMAction.OnExecuteItem := @ShowVYP; }

end;

procedure ShowRO(Sender: TObject; AIndex: integer);
var
  mSiteForm: TSiteForm;
  mBO: TNxCustomBusinessObject;
begin
  mSiteForm := (TComponent(Sender).DynSite);
  mBO := TDynSiteForm(mSiteForm).CurrentObject;
  if Assigned(mBO) then begin
   If AIndex = 0 then
     mSiteForm.ShowSite('T2FWDKF0NSSOBC2KLELLUBPBXW', True, 'QueryByUserDynSQLCondition;A.Parent_ID='+QuotedStr(mBO.OID)+';Omezení za doklad');
  end;
end;

procedure ShowVYP(Sender: TObject; AIndex: integer);
var
  mSiteForm: TSiteForm;
  mBO: TNxCustomBusinessObject;
  mList:TStringList;
  i:integer;
  mString:string;
begin
  mSiteForm := (TComponent(Sender).DynSite);
  mBO := TDynSiteForm(mSiteForm).CurrentObject;
  mList:=tstringlist.Create;

  if Assigned(mBO) then begin
  mbo.ObjectSpace.SQLSelect(format('select pq.joborder_id from relations r left join plmproducerequests pq on r.rightside_id=pq.id left join storecards sc on sc.id=pq.storecard_id where r.rel_def=1620 and r.leftside_id=''%s'' and sc.X_pocetOhyb>0 ',[mbo.oid]),mlist);
   if mlist.count=0 then NxShowSimpleMessage('Objednávka '+mbo.DisplayName+' nemá ohyby.',mSiteForm);
   If (AIndex = 0) and (mlist.count>0) then
     for i:=0 to mlist.count-1 do begin
       if i=0 then mString:=Quotedstr(mlist.strings[0]) else mstring:=mstring+', '+Quotedstr(mlist.strings[i]);
     end;
     mSiteForm.ShowSite('Q4EISOIDDKMOLF12IC3WFS0GDS', True, 'QueryByUserDynSQLCondition;A.ID in ('+mString+');Omezení za doklad');
  end;
end;

begin
end.