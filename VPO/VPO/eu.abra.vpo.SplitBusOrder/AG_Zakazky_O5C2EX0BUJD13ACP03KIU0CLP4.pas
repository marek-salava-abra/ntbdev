uses 'eu.abra.vpo.SplitBusOrder.fce';

const
 cBusCLSID = 'K2WTYL304VD13ACL03KIU0CLP4';
 cBusCLSIDSite='O5C2EX0BUJD13ACP03KIU0CLP4';
procedure _AfterCloneRec_Hook(Self: TRollSiteForm);
begin

end;

procedure InitSite_Hook(Self: TSiteForm);
var
  mMAction, mMAction2, mMAction3: TMultiAction;
  mAction: TBasicAction;
  mAList: TActionList;
  i: integer;
  mAct: TBasicAction;
  mUser : TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;

  mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Hint := 'Rozvětvit';
  mMAction.Caption := '+ Rozvětvit';
  mMAction.Items.Add('Rozvětvit');
  mMAction.Category := 'tabList';
  mMAction.OnExecuteItem := @MultiPrintOnExecute;
  mUser := Self.BaseObjectSpace.CreateObject('22AHIVDVAVE13C5S00CA141B44');
  mUser.Load(Self.CompanyCache.GetUserID, nil);
  if (mUser.GetFieldCode('U_prevod154')>0) and mUser.GetFieldValueAsBoolean('U_prevod154') then begin
  mMAction2 := Self.GetNewMultiAction;
  mMAction2.ShowControl := True;
  mMAction2.ShowMenuItem := True;
  mMAction2.Hint := 'Generuj karty';
  mMAction2.Caption := '+ Generuj karty';
  mMAction2.Items.Add('Generuj PI');
  mMAction2.Items.Add('Generuj PE');
  mMAction2.Items.Add('Generuj síť okenní');
  mMAction2.Items.Add('Generuj síť dveřní');
  mMAction2.Items.Add('Generuj žaluzie');
  mMAction2.Items.Add('Generuj vrata');
  mMAction2.Items.Add('Generuj sklo');
  mMAction2.Items.Add('Generuj výplň');
  mMAction2.Items.Add('Generuj purenit');
  mMAction2.Category := 'tabList';
  mMAction2.OnExecuteItem := @MultiGenerateSToreCards;

  end;
  if (mUser.GetFieldCode('U_CheckOrder')>0) and mUser.GetFieldValueAsBoolean('U_CheckOrder') then begin
  mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Hint := 'Zakázka zkontrolována';
  mMAction.Caption := '+ Zakázka zkontrolována';
  mMAction.Items.Add('Zakázka zkontrolována');
  mMAction.Category := 'tabList';
  mMAction.OnExecuteItem := @CheckOrder;
  end;
end;

Procedure CheckOrder(Sender: TObject; Index: integer);
var
 mSite :TSiteForm;
 mBO:TNxCustomBusinessObject;

begin
 msite:=TComponent(Sender).BusRollSite;
 mbo:=TBusRollSiteForm(msite).CurrentObject;
 if Index=0 then begin
    if not(mbo.GetFieldValueAsString('X_stav')='21W3000101') then begin
      NxShowSimpleMessage('Toto tlačítko slouží ke změně stavu S140 na S150. Tato zakázka není ve stavu S140.',mSite);
    end;
    if mbo.GetFieldValueAsString('X_stav')='21W3000101' then begin
      mbo.SetFieldValueAsString('X_stav','2100000101');
      mbo.Save;
      TBusRollSiteForm(mSite).RefreshData
    end;
 end;

end;

Procedure MultiprintOnExecute(Sender: TObject; Index: integer);
var mSite : TSiteForm;
    mMessage, mText : string;
    i, j, k,l : integer;
    mBusBO : TNxCustomBusinessObject;
    mParams2: TNxParameters;
    mTemplates: TNxParameters;
begin
 mSite := TComponent(Sender).BusRollSite;
 if Assigned(mSite) then begin
  if mSite is TBusRollSiteForm then begin
     mBusBO:=TBusRollSiteForm(msite).DataSet.CurrentObject;
     mParams2 := TNxParameters.Create;
     mTemplates := mParams2.NewFromDataType(dtList, 'TemplateParams').AsList;
     mTemplates.NewFromDataType(dtString, 'code').AsString:=mBusBO.GetFieldValueAsString('Code');
     mTemplates.NewFromDataType(dtString, 'Name').AsString:=mBusBO.GetFieldValueAsString('Name');
     mTemplates.NewFromDataType(dtString, 'Division_id').AsString:=mBusBO.GetFieldValueAsString('Division_id');
     mTemplates.NewFromDataType(dtString, 'Firm_ID').AsString:=mBusBO.GetFieldValueAsString('Firm_ID');
     mTemplates.NewFromDataType(dtString, 'X_stav').AsString:='';
     mTemplates.NewFromDataType(dtString, 'U_temp_ID').AsString:=mBusBO.GetFieldValueAsString('ID');
     mTemplates.NewFromDataType(dtString, 'X_FirmOffice_ID').AsString:=mBusBO.GetFieldValueAsString('X_FirmOffice_ID');
     //NxShowSimpleMessage(mTemplates.ParamByName('Parent_ID').AsString+' id'+mBusBO.GetFieldValueAsString('ID'),mSite);
     //ShowDynForm(cBusCLSIDSite,NxCreateContext_1(mBusBO),mParams2,nil,false,'DoNewOnly',mSite);
     msite.ShowDynForm(cBusCLSIDsite, mParams2, Nil, False, 'DoNewOnly');
     mParams2.Free;

  end;
 end;
end;

Procedure MultiGenerateSToreCards(Sender: TObject; Index: integer);
var mSite : TSiteForm;
    mStoreCard_ID : string;
    mBusBO, mstorecard : TNxCustomBusinessObject;
    mParams2: TNxParameters;
    mTemplates: TNxParameters;
begin
   mSite := NxFindSiteForm(TComponent(Sender));
 if Assigned(mSite) then begin
  if mSite is TBusRollSiteForm then begin
     mBusBO:=TBusRollSiteForm(msite).DataSet.CurrentObject;
     if Index=0 then begin
              mStoreCard_ID:=scrGetStoreCard_ID(mBusBO.ObjectSpace,'Code',mBusBO.GetFieldValueAsString('Code')+'-PPE');
              if NxIsEmptyOID(mstorecard_id) then begin
              mStoreCard := mBusBO.ObjectSpace.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
              mStoreCard.New;
              mStoreCard.Prefill;
              mStoreCard.SetFieldValueAsString('Code',mBusBO.GetFieldValueAsString('Code')+'-PPI');
              mStoreCard.SetFieldValueAsString('name', 'Parapet interní '+mBusBO.GetFieldValueAsString('Code'));
              mStoreCard.SetFieldValueAsString('VatRate_ID', '02100X0000');
              mStorecard.SetFieldValueAsString('StoreCardCategory_id','X200000101');
              mStoreCard.Save;
              ShowMessage('Založil jsem kartu '+mstorecard.DisplayName);
              mstorecard.free;

              end;
     end;
     if Index=1 then begin
              mStoreCard_ID:=scrGetStoreCard_ID(mBusBO.ObjectSpace,'Code',mBusBO.GetFieldValueAsString('Code')+'-PPE');
              if NxIsEmptyOID(mstorecard_id) then begin
              mStoreCard := mBusBO.ObjectSpace.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
              mStoreCard.New;
              mStoreCard.Prefill;
              mStoreCard.SetFieldValueAsString('Code',mBusBO.GetFieldValueAsString('Code')+'-PPE');
              mStoreCard.SetFieldValueAsString('name', 'Parapet externí '+mBusBO.GetFieldValueAsString('Code'));
              mStoreCard.SetFieldValueAsString('VatRate_ID', '02100X0000');
              mStorecard.SetFieldValueAsString('StoreCardCategory_id','Y200000101');
              mStoreCard.Save;
              ShowMessage('Založil jsem kartu '+mstorecard.DisplayName);
              mstorecard.free;

              end;
     end;
     if Index=2 then begin
              mStoreCard_ID:=scrGetStoreCard_ID(mBusBO.ObjectSpace,'Code',mBusBO.GetFieldValueAsString('Code')+'-SIO');
              if NxIsEmptyOID(mstorecard_id) then begin
              mStoreCard := mBusBO.ObjectSpace.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
              mStoreCard.New;
              mStoreCard.Prefill;
              mStoreCard.SetFieldValueAsString('Code',mBusBO.GetFieldValueAsString('Code')+'-SIO');
              mStoreCard.SetFieldValueAsString('name', 'Sítě okenní '+mBusBO.GetFieldValueAsString('Code'));
              mStoreCard.SetFieldValueAsString('VatRate_ID', '02100X0000');
              mStorecard.SetFieldValueAsString('StoreCardCategory_id','4100000101');
              mStoreCard.Save;
              ShowMessage('Založil jsem kartu '+mstorecard.DisplayName);
              mstorecard.free;

              end;
     end;
     if Index=3 then begin
              mStoreCard_ID:=scrGetStoreCard_ID(mBusBO.ObjectSpace,'Code',mBusBO.GetFieldValueAsString('Code')+'-SID');
              if NxIsEmptyOID(mstorecard_id) then begin
              mStoreCard := mBusBO.ObjectSpace.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
              mStoreCard.New;
              mStoreCard.Prefill;
              mStoreCard.SetFieldValueAsString('Code',mBusBO.GetFieldValueAsString('Code')+'-SID');
              mStoreCard.SetFieldValueAsString('name', 'Sítě dveřní '+mBusBO.GetFieldValueAsString('Code'));
              mStoreCard.SetFieldValueAsString('VatRate_ID', '02100X0000');
              mStorecard.SetFieldValueAsString('StoreCardCategory_id','4100000101');
              mStoreCard.Save;
              ShowMessage('Založil jsem kartu '+mstorecard.DisplayName);
              mstorecard.free;

              end;
     end;
     if Index=4 then begin
              mStoreCard_ID:=scrGetStoreCard_ID(mBusBO.ObjectSpace,'Code',mBusBO.GetFieldValueAsString('Code')+'-ZLH');
              if NxIsEmptyOID(mstorecard_id) then begin
              mStoreCard := mBusBO.ObjectSpace.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
              mStoreCard.New;
              mStoreCard.Prefill;
              mStoreCard.SetFieldValueAsString('Code',mBusBO.GetFieldValueAsString('Code')+'-ZLH');
              mStoreCard.SetFieldValueAsString('name', 'Žaluzie '+mBusBO.GetFieldValueAsString('Code'));
              mStoreCard.SetFieldValueAsString('VatRate_ID', '02100X0000');
              mStorecard.SetFieldValueAsString('StoreCardCategory_id','3200000101');
              mStoreCard.Save;
              ShowMessage('Založil jsem kartu '+mstorecard.DisplayName);
              mstorecard.free;

              end;
     end;
          if Index=5 then begin
              mStoreCard_ID:=scrGetStoreCard_ID(mBusBO.ObjectSpace,'Code',mBusBO.GetFieldValueAsString('Code')+'-VTG');
              if NxIsEmptyOID(mstorecard_id) then begin
              mStoreCard := mBusBO.ObjectSpace.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
              mStoreCard.New;
              mStoreCard.Prefill;
              mStoreCard.SetFieldValueAsString('Code',mBusBO.GetFieldValueAsString('Code')+'-VTG');
              mStoreCard.SetFieldValueAsString('name', 'Garážová vrata '+mBusBO.GetFieldValueAsString('Code'));
              mStoreCard.SetFieldValueAsString('VatRate_ID', '02100X0000');
              mStorecard.SetFieldValueAsString('StoreCardCategory_id','8100000101');
              mStoreCard.Save;
              ShowMessage('Založil jsem kartu '+mstorecard.DisplayName);
              mstorecard.free;

              end;
     end;
     if Index=6 then begin
              mStoreCard_ID:=scrGetStoreCard_ID(mBusBO.ObjectSpace,'Code',mBusBO.GetFieldValueAsString('Code')+'-Sklo');
              if NxIsEmptyOID(mstorecard_id) then begin
              mStoreCard := mBusBO.ObjectSpace.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
              mStoreCard.New;
              mStoreCard.Prefill;
              mStoreCard.SetFieldValueAsString('Code',mBusBO.GetFieldValueAsString('Code')+'-Sklo');
              mStoreCard.SetFieldValueAsString('name', 'Sklo '+mBusBO.GetFieldValueAsString('Code'));
              mStoreCard.SetFieldValueAsString('VatRate_ID', '02100X0000');
              mStorecard.SetFieldValueAsString('StoreCardCategory_id','G000000101');
              mStoreCard.Save;
              ShowMessage('Založil jsem kartu '+mstorecard.DisplayName);
              mstorecard.free;

              end;
     end;
     if Index=7 then begin
              mStoreCard_ID:=scrGetStoreCard_ID(mBusBO.ObjectSpace,'Code',mBusBO.GetFieldValueAsString('Code')+'-Vypln');
              if NxIsEmptyOID(mstorecard_id) then begin
              mStoreCard := mBusBO.ObjectSpace.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
              mStoreCard.New;
              mStoreCard.Prefill;
              mStoreCard.SetFieldValueAsString('Code',mBusBO.GetFieldValueAsString('Code')+'-Vypln');
              mStoreCard.SetFieldValueAsString('name', 'Výplň '+mBusBO.GetFieldValueAsString('Code'));
              mStoreCard.SetFieldValueAsString('VatRate_ID', '02100X0000');
              mStorecard.SetFieldValueAsString('StoreCardCategory_id','2000000101');
              mStoreCard.Save;
              ShowMessage('Založil jsem kartu '+mstorecard.DisplayName);
              mstorecard.free;

              end;
     end;
     if Index=8 then begin
              mStoreCard_ID:=scrGetStoreCard_ID(mBusBO.ObjectSpace,'Code',mBusBO.GetFieldValueAsString('Code')+'-PUR');
              if NxIsEmptyOID(mstorecard_id) then begin
              mStoreCard := mBusBO.ObjectSpace.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
              mStoreCard.New;
              mStoreCard.Prefill;
              mStoreCard.SetFieldValueAsString('Code',mBusBO.GetFieldValueAsString('Code')+'-PUR');
              mStoreCard.SetFieldValueAsString('name', 'Purenitový profil '+mBusBO.GetFieldValueAsString('Code'));
              mStoreCard.SetFieldValueAsString('VatRate_ID', '02100X0000');
              mStorecard.SetFieldValueAsString('StoreCardCategory_id','B000000101');
              mStoreCard.Save;
              ShowMessage('Založil jsem kartu '+mstorecard.DisplayName);
              mstorecard.free;

              end;
     end;
     
  end;
 end;
end;





begin
end.