uses'eu.abra.vpo.reklamace2.lib';

procedure MultiAkceExecuteItem(Sender: TObject; Index: integer);
var
mA, mAParent:TNxCustomBusinessObject;
mNote,mName, mFirmOffice_id, mFirmOfficeCity:string;
mSite: TSiteForm;
mParams, mTemplates, P: TNxParameters;
mRoot,mParam, mPar: TNxParameter;
muser,mBO: TNxCustomBusinessObject;

begin

if Sender is TComponent then begin
    //OutputDebugString('Sender je TComponent.');
    mSite := NxFindSiteForm(TComponent(Sender));
    if Assigned(mSite) then begin
      //OutputDebugString('Nalezen nadřízený SiteForm.');
      if mSite is TBusRollSiteForm then begin
        // Ziskame aktualni objekt (TNxCustomBusinessObject)
        mA := TBusRollSiteForm(mSite).DataSet.CurrentObject;
      end;
    end;
 end;
 if index=0 then begin
        mParams := TNxParameters.Create;
      try
        if (NxIsEmptyOID(ma.GetFieldValueAsString('Parent_id'))) then begin
       ShowMessage('Nemám podzakázku');
       exit;
   end;
   if not(NxIsEmptyOID(ma.GetFieldValueAsString('Parent_id'))) then
        begin
     mAParent:=ma.ObjectSpace.CreateObject(Class_BusOrder);
    mAParent.Load(ma.GetFieldValueAsString('Parent_id'),nil);
    mTemplates := mParams.NewFromDataType(dtList, 'TemplateParams').AsList;
      if Assigned(mAParent) then
      mFirmOffice_id:=mAParent.GetFieldValueAsString('X_FirmOffice_ID');
      mFirmOfficeCity:=NxSearchReplace(scrGetFirmOfficeCity(ma.ObjectSpace,mFirmOffice_id),'"','',[srAll]);
    end;

    mTemplates.NewFromDataType(dtString, 'SolverRole_ID').AsString :='1800000101';
    mTemplates.NewFromDataType(dtString, 'ActivityType_ID').AsString :='1100000101';
    mTemplates.NewFromDataType(dtString, 'BusOrder_id').AsString :=ma.oid;
    mTemplates.NewFromDataType(dtString, 'Firm_id').AsString :=ma.Getfieldvalueasstring('Firm_ID');
    mTemplates.NewFromDataType(dtString, 'Subject').AsString := ma.GetFieldValueAsString('Code')+' '+mFirmOfficeCity;
    if not(NxIsEmptyOID(mFirmOffice_id)) then mTemplates.NewFromDataType(dtString, 'FirmOffice_id').AsString :=mFirmOffice_id;
    //mTemplates.NewFromDataType(dtString, 'Subject').AsString := 'Pokus';
    mSite.ShowDynForm('OYC0P3TDDY1ORIJO2SKTP2KZKG', mParams, Nil, False, 'DoNewOnly');
  finally
    mParams.Free;
  end;
  end;
   if index=1 then begin
        mParams := TNxParameters.Create;
  try

    mTemplates := mParams.NewFromDataType(dtList, 'TemplateParams').AsList;
      if Assigned(mA) then
      mAParent:=ma.ObjectSpace.CreateObject(Class_BusOrder);
      mAParent.Load(ma.GetFieldValueAsString('id'),nil);
      mFirmOffice_id:=mAParent.GetFieldValueAsString('X_FirmOffice_ID');
      mFirmOfficeCity:=NxSearchReplace(scrGetFirmOfficeCity(ma.ObjectSpace,mFirmOffice_id),'"','',[srAll]);

    mTemplates.NewFromDataType(dtString, 'SolverRole_ID').AsString :='1P00000101';
    mTemplates.NewFromDataType(dtString, 'ActivityArea_ID').AsString :='1400000101';
    mTemplates.NewFromDataType(dtString, 'BusOrder_id').AsString :=ma.oid;
    mTemplates.NewFromDataType(dtString, 'Division_ID').AsString :=ma.GetFieldValueAsString('Division_ID');
    mTemplates.NewFromDataType(dtString, 'Firm_id').AsString :=ma.Getfieldvalueasstring('Firm_ID');
    mTemplates.NewFromDataType(dtString, 'Subject').AsString := ma.GetFieldValueAsString('Code')+' '+mFirmOfficeCity;
    if not(NxIsEmptyOID(mFirmOffice_id)) then mTemplates.NewFromDataType(dtString, 'FirmOffice_id').AsString :=mFirmOffice_id;
    //mTemplates.NewFromDataType(dtString, 'Subject').AsString := 'Pokus';
    mSite.ShowDynForm('OYC0P3TDDY1ORIJO2SKTP2KZKG', mParams, Nil, False, 'DoNewOnly');
  finally
    mParams.Free;
  end;

  end;
  if index=2 then begin
        mParams := TNxParameters.Create;
  try

    mTemplates := mParams.NewFromDataType(dtList, 'TemplateParams').AsList;
      if Assigned(mA) then
      mAParent:=ma.ObjectSpace.CreateObject(Class_BusOrder);
      mAParent.Load(ma.GetFieldValueAsString('id'),nil);
      mFirmOffice_id:=mAParent.GetFieldValueAsString('X_FirmOffice_ID');
      mFirmOfficeCity:=NxSearchReplace(scrGetFirmOfficeCity(ma.ObjectSpace,mFirmOffice_id),'"','',[srAll]);


    mTemplates.NewFromDataType(dtString, 'SolverRole_ID').AsString :='1P00000101';
    mTemplates.NewFromDataType(dtString, 'ActivityArea_ID').AsString :='1000000101';
    mTemplates.NewFromDataType(dtString, 'ActivityType_ID').AsString :='1100000101';
    mTemplates.NewFromDataType(dtString, 'ActQueue_ID').AsString :='1400000101';
    mTemplates.NewFromDataType(dtString, 'BusOrder_id').AsString :=ma.oid;
    mTemplates.NewFromDataType(dtString, 'Division_ID').AsString :=ma.GetFieldValueAsString('Division_ID');
    mTemplates.NewFromDataType(dtString, 'Firm_id').AsString :=ma.Getfieldvalueasstring('Firm_ID');
    mTemplates.NewFromDataType(dtString, 'Subject').AsString := ma.GetFieldValueAsString('Code')+' '+mFirmOfficeCity;
    if not(NxIsEmptyOID(mFirmOffice_id)) then mTemplates.NewFromDataType(dtString, 'FirmOffice_id').AsString :=mFirmOffice_id;
    //mTemplates.NewFromDataType(dtString, 'Subject').AsString := 'Pokus';
    mSite.ShowDynForm('OYC0P3TDDY1ORIJO2SKTP2KZKG', mParams, Nil, False, 'DoNewOnly');
  finally
    mParams.Free;
  end;

  end;

end;

procedure MultiAkceSevcik(Sender: TObject; Index: integer);
var
mA,mfirm, maddress:TNxCustomBusinessObject;
mNote,mName, mFirmOffice_id,mFOCity:string;
mSite: TSiteForm;
mParams, mTemplates, P: TNxParameters;
mRoot,mParam, mPar: TNxParameter;
muser,mBO: TNxCustomBusinessObject;

begin

if Sender is TComponent then begin
    //OutputDebugString('Sender je TComponent.');
    mSite := NxFindSiteForm(TComponent(Sender));
    if Assigned(mSite) then begin
      //OutputDebugString('Nalezen nadřízený SiteForm.');
      if mSite is TBusRollSiteForm then begin
        // Ziskame aktualni objekt (TNxCustomBusinessObject)
        mA := TBusRollSiteForm(mSite).DataSet.CurrentObject;

 if index=0 then begin
        mParams := TNxParameters.Create;
  try



    mTemplates := mParams.NewFromDataType(dtList, 'TemplateParams').AsList;
      if Assigned(mA) then
      mFirmOffice_id:=MA.GetFieldValueAsString('X_FirmOffice_ID');
    mfirm:=ma.GetMonikerForFieldCode(ma.getfieldcode('Firm_ID')).BusinessObject;
      maddress:=mfirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_id')).BusinessObject;
    mFOCity:=NxSearchReplace(scrGetFirmOfficeCity(ma.ObjectSpace,mFirmOffice_id),'"','',[srAll]);
    mTemplates.NewFromDataType(dtString, 'SolverRole_ID').AsString :='1N00000101';
    mTemplates.NewFromDataType(dtString, 'ActivityType_ID').AsString :='1000000101';
    mTemplates.NewFromDataType(dtString, 'BusOrder_id').AsString :=ma.oid;
    mTemplates.NewFromDataType(dtString, 'Subject').AsString :=ma.GetFieldValueAsString('code')+', '+mFOCity;
    mTemplates.NewFromDataType(dtString, 'Firm_id').AsString :=ma.Getfieldvalueasstring('Firm_ID');
    mTemplates.NewFromDataType(dtString, 'Division_ID').AsString :=ma.GetFieldValueAsString('Division_ID');
    if not(NxIsEmptyOID(mFirmOffice_id)) then mTemplates.NewFromDataType(dtString, 'FirmOffice_id').AsString :=mFirmOffice_id;
    //mTemplates.NewFromDataType(dtString, 'Subject').AsString := 'Pokus';
    mSite.ShowDynForm('OYC0P3TDDY1ORIJO2SKTP2KZKG', mParams, Nil, False, 'DoNewOnly');
  finally
    mParams.Free;
  end;
  end;
       end;
    end;
 end;
end;


function scrGetFirmOffice_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;

var
  mList : TStringList;
  cSQL: String;
begin
  mList := TStringList.create;
  try
    Result:='';
    cSQL := 'SELECT ID FROM firmoffices WHERE Name like '''+'%' + Avalue + '''' ;
    AOS.SQLSelect(cSQL, mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function scrGetFirmOfficeCity(AOS : TNxCustomObjectSpace; AValue : string) : string;

var
  mList : TStringList;
  cSQL: String;
begin
  mList := TStringList.create;
  try
    Result:='';
    cSQL := 'SELECT a.city FROM firmoffices f left join addresses a on a.id=f.address_ID WHERE f.ID = ''%s'' ' ;
    AOS.SQLSelect(format(cSQL,[AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

procedure InitSite_Hook(Self: TSiteForm);
var
  mUser:TNxCustomBusinessObject;
  mAction: TBasicAction;
  mMAction, mMAction2: TMultiAction;
begin
   mUser := Self.BaseObjectSpace.CreateObject(Class_SecurityUser);
   mUser.Load(Self.CompanyCache.GetUserID, nil);
  // Vytorime novou multiakci
  mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Caption := '+ Reklamace/Neshoda';
  mMAction.Hint := 'Práce s aktivitama';
  mMAction.Category := 'tabDetail, tabList';
  mMAction.OnExecuteItem := @MultiAkceExecuteItem;
  mMAction.Items.Add('Založí reklamaci');
  mMAction.Items.Add('Založí neshodu');
  mMAction.Items.Add('Založí plac.servis');
  mMAction2 := Self.GetNewMultiAction;
  mMAction2.ShowControl := True;
  mMAction2.ShowMenuItem := True;
  mMAction2.Caption := '+ Plán montáže';
  mMAction2.Hint := 'Práce s aktivitama';
  mMAction2.Category := 'tabDetail, tabList';
  mMAction2.OnExecuteItem := @MultiAkceSevcik;
  mMAction2.Items.Add('Založí montáž');
  mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Caption := '+ Pohyby OP';
  mMAction.Hint := 'Pohyby objednávek';
  mMAction.Category := 'tabDetail';
  mMAction.OnExecuteItem := @ShowRomovements;
  mMAction.Items.Add('Pohyby objednávek - otevřít samostatně');
  mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Caption := '+ Pohyby OV';
  mMAction.Hint := 'Pohyby objednávek';
  mMAction.Category := 'tabDetail';
  mMAction.OnExecuteItem := @ShowRomovements2;
  mMAction.Items.Add('Pohyby objednávek - otevřít samostatně');
  mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Caption := '+ Změny stavů';
  mMAction.Hint := 'Změny stavů ZAK';
  mMAction.Category := 'tabDetail, tabList';
  mMAction.OnExecuteItem := @ShowChanges;
  mAction := self.GetNewAction;
  mAction.Name := 'btnInsRec';
  mAction.Caption := '+ Záznam reklamace';
  mAction.Hint := 'založí záznam o reklamaci';
  mAction.Category := 'tabList';
  mAction.OnExecute := @InsertReclamation;
  mMAction.Items.Add('Změna stavů zakázky');
  if (mUser.GetFieldCode('U_ChangeFO')>0) and mUser.GetFieldValueAsBoolean('U_ChangeFO') then begin
   mMAction := Self.GetNewMultiAction;
   mMAction.ShowControl := True;
   mMAction.ShowMenuItem := True;
   mMAction.Caption := '+ Změna provozovny';
   mMAction.Hint := 'Změna provozovny';
   mMAction.Category := 'tabDetail, tabList';
   mMAction.OnExecuteItem := @ChangeFirmOffice;
   mMAction.Items.Add('Změna provozovny');
  end;
end;

procedure ShowChanges(Sender: TObject; AIndex: integer);
var
  mSiteForm: TSiteForm;
  mBO: TNxCustomBusinessObject;
  mParams:TNxParameters;
  mList:TStringList;
  mSql:String;
  i:integer;
begin
  mSiteForm := NxFindSiteForm(TComponent(Sender));
  mBO := TBusRollSiteForm(mSiteForm).DataSet.CurrentObject;
  if Assigned(mBO) then begin
   mParams:=TNxParameters.Create;
   mList:=TStringList.Create;
   msql:='Select id from defrolldata where clsid=''B2RSLK5ZTMVO5GMYNB3V1NURHC'' and X_busorder_id=''%s'' ';
   mbo.ObjectSpace.SQLSelect(Format(mSql,[mbo.OID]),mList);
   //for i:=0 to mlist.Count-1 do begin
   //   NxShowSimpleMessage(mlist.Strings[i],mSiteForm);
   //end;
   mParams.GetOrCreateParam(dtString, '_Allowed', pkInput).AsString := mlist.DelimitedText;
   //mParams.NewFromDataType(dtString, 'X_BusOrder_ID').AsString := mbo.OID;
   If AIndex = 0 then
     NxShowRoll(NxCreateContext_1(mBO),'Q0O4A4JX3WN4DIA2ZUZ2JSYOBG',mParams,1,'',mSiteForm);
    // mSiteForm.ShowSite('OV4OAV5JPUNOJCJ3V5GQHB4EL0', True, 'QueryByUserDynSQLCondition;A.X_BusOrder_ID='+QuotedStr(mBO.OID)+';Omezení za zakázku');
  end
end;

procedure ChangeFirmOffice(Sender: TObject; AIndex: integer);
var
  mSiteForm: TSiteForm;
  mBO: TNxCustomBusinessObject;
  mParams:TNxParameters;
  mList:TStringList;
  mSql:String;
  i:integer;
  mFirm_ID, mFirmOffice_ID, mFirmOffice_Name: string;
  mOleApp, mAgenda: variant;
  mDataset: TDataset;
begin
  mSiteForm := NxFindSiteForm(TComponent(Sender));
  mBO := TBusRollSiteForm(mSiteForm).DataSet.CurrentObject;
  if Assigned(mBO) then begin

   If AIndex = 0 then  begin
      mOleApp := GetAbraOLEApplication;
      mAgenda := mOLEApp.GetAgenda('YM2EMGXR1N3OTAOQQKO3PARQXO');
      mFirmOffice_ID := mAgenda.SingleSelect2('QueryByUserDynSQLCondition;A.Parent_ID=' + QuotedSTr(mbo.getfieldvalueasstring('Firm_ID')) + ';xxx', mFirmOffice_ID)  ;
      if not(NxIsEmptyOID(mFirmOffice_ID)) then begin
      mbo.SetFieldValueAsString('X_FirmOffice_ID',mFirmOffice_ID);
      mbo.save;
      end;
   end;

  end
end;


procedure ShowROmovements2(Sender: TObject; AIndex: integer);
var
  mSiteForm: TSiteForm;
  mBO: TNxCustomBusinessObject;
begin
  mSiteForm := NxFindSiteForm(TComponent(Sender));
  mBO := TBusRollSiteForm(mSiteForm).DataSet.CurrentObject;
  if Assigned(mBO) then begin
   If AIndex = 0 then
     mSiteForm.ShowSite('D42ABO5BCI3O1CC4PH21RIL2OW', True, 'QueryByUserDynSQLCondition;A.BusOrder_ID='+QuotedStr(mBO.OID)+';Omezení za zakázku');
  end
end;

procedure ShowROmovements(Sender: TObject; AIndex: integer);
var
  mSiteForm: TSiteForm;
  mBO: TNxCustomBusinessObject;
begin
  mSiteForm := NxFindSiteForm(TComponent(Sender));
  mBO := TBusRollSiteForm(mSiteForm).DataSet.CurrentObject;
  if Assigned(mBO) then begin
   If AIndex = 0 then
     mSiteForm.ShowSite('T2FWDKF0NSSOBC2KLELLUBPBXW', True, 'QueryByUserDynSQLCondition;A.BusOrder_ID='+QuotedStr(mBO.OID)+';Omezení za zakázku');
  end
end;




begin
end.