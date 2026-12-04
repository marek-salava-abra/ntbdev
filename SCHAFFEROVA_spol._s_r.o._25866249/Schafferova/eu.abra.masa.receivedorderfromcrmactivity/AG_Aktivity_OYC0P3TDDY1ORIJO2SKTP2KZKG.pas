const
  RO_packedGUID = '01CPMINJW3DL342X01C0CX3FCC'; //objednavky prijate BO
  RO_siteGUID = 'O2XDU14IW3DL342X01C0CX3FCC';  //objednavky prijate SITE
  IO_packedGUID = 'CDMK5QAWZZDL342X01C0CX3FCC'; //objednavky vydane BO
  IO_siteGUID = 'GF53HAH3WBDL3C5P00CA141B44';  //objednavky vydane SITE
  II_packedGUID = 'O3BDOKTWEFD13ACM03KIU0CLP4'; //faktury vydane BO
  II_siteGUID = 'PLC2EX0BUJD13ACP03KIU0CLP4';  //faktury vydane SITE

procedure NewReceivedOrderClick(Sender: TObject);
var
  mForm: TForm;
  mCompon: TComponent;
begin
  mForm := nil;

  if Sender is TComponent then
    mCompon := TComponent(Sender);
  repeat
    if mCompon.Owner is TForm then
      mForm := TForm(mCompon.Owner)
    else if mCompon.Owner is TComponent then
      mCompon := mCompon.Owner
    else
      mCompon := nil;
  until (mForm <> nil) or (mCompon = nil);


  if Assigned(mForm) and (mForm is TdynSiteForm) and (Assigned(TdynSiteForm(mForm).CurrentObject))then begin
    if TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('Firm_id')<> '' then
      NewReceivedOrder(TDynSiteForm(mForm).BaseObjectSpace, TDynSiteForm(mForm).SiteContext,
        TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('Firm_id'),TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('Firmoffice_id'),
        TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('BusOrder_id'),TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('Person_id'),
        TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('Division_id'),TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('BusTransaction_id'),
        TDynSiteForm(mForm).Currentobject);
  end;
end;
procedure NewIssuedOrderClick(Sender: TObject);
var
  mForm: TForm;
  mCompon: TComponent;
begin
  mForm := nil;

  if Sender is TComponent then
    mCompon := TComponent(Sender);
  repeat
    if mCompon.Owner is TForm then
      mForm := TForm(mCompon.Owner)
    else if mCompon.Owner is TComponent then
      mCompon := mCompon.Owner
    else
      mCompon := nil;
  until (mForm <> nil) or (mCompon = nil);


  if Assigned(mForm) and (mForm is TdynSiteForm) and (Assigned(TdynSiteForm(mForm).CurrentObject))then begin
    if TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('Firm_id')<> '' then
      NewIssuedOrder(TDynSiteForm(mForm).BaseObjectSpace, TDynSiteForm(mForm).SiteContext,
        TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('Firm_id'),TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('Firmoffice_id'),
        TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('BusOrder_id'),TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('Person_id'),
        TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('Division_id'),TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('BusTransaction_id'),
        TDynSiteForm(mForm).Currentobject);
  end;
end;
procedure NewIssuedInvoiceClick(Sender: TObject);
var
  mForm: TForm;
  mCompon: TComponent;
begin
  mForm := nil;

  if Sender is TComponent then
    mCompon := TComponent(Sender);
  repeat
    if mCompon.Owner is TForm then
      mForm := TForm(mCompon.Owner)
    else if mCompon.Owner is TComponent then
      mCompon := mCompon.Owner
    else
      mCompon := nil;
  until (mForm <> nil) or (mCompon = nil);


  if Assigned(mForm) and (mForm is TdynSiteForm) and (Assigned(TdynSiteForm(mForm).CurrentObject))then begin
    if TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('Firm_id')<> '' then
      NewIssuedInvoice(TDynSiteForm(mForm).BaseObjectSpace, TDynSiteForm(mForm).SiteContext,
        TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('Firm_id'),TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('Firmoffice_id'),
        TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('BusOrder_id'),TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('Person_id'),
        TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('Division_id'),TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('BusTransaction_id'),
        TDynSiteForm(mForm).Currentobject);
  end;
end;
{
Vyvolává se po vytvooení instance formuláoe.
}
procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction, mAction2, mAction3: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Category := 'tabList,tabDetail';
  mAction.Caption := 'Nová OP';
  mAction.OnExecute := @NewReceivedOrderClick;
  mAction2 := Self.GetNewAction;
  mAction2.ShowControl := True;
  mAction2.ShowMenuItem := True;
  mAction2.Category := 'tabList,tabDetail';
  mAction2.Caption := 'Nová OV';
  mAction2.OnExecute := @NewIssuedOrderClick;
  mAction3 := Self.GetNewAction;
  mAction3.ShowControl := True;
  mAction3.ShowMenuItem := True;
  mAction3.Category := 'tabList,tabDetail';
  mAction3.Caption := 'Nová FV';
  mAction3.OnExecute := @NewIssuedInvoiceClick;
end;


procedure NewReceivedOrder(AObjectSpace: TNxCustomObjectSpace; AContext: TNxContext; AFirmID: TNxOID;
AfirmofficeID:TnxOID; ABusOrderid:TNxOID; APersonID:TNxOID; ADivisionID:TNxOID; ABusTransactionID:TNxOID; AActivity : TNxCustomBusinessObject);
var
  mHeaderBO: TNxHeaderBusinessObject;
  mRowBO: TNxCustomBusinessObject;
begin
  mHeaderBO := TNxHeaderBusinessObject(AObjectSpace.CreateObject(RO_packedGUID));
  mHeaderBO.New;
  mHeaderBO.Prefill;
  mHeaderBO.SetFieldValueAsString('Description', '');
  mHeaderBo.Setfieldvalueasstring('Docqueue_id','BW00000101');
  mHeaderBO.SetFieldValueAsString('Firm_ID', AFirmID);
  mHeaderBO.SetFieldValueAsString('FirmOffice_ID', AFirmOfficeID);
  mHeaderBO.SetFieldValueAsString('Person_ID', APersonID);
  mRowBO := mHeaderBO.Rows.AddNewObject;
  mRowBO.SetFieldValueAsInteger('RowType',3); //Typ radku je 3
  mrowbo.setfieldvalueasstring('Busorder_id',Abusorderid);
  mRowBO.SetFieldValueAsString('Division_id',ADivisionID);
  mRowBO.SetFieldValueAsString('BusTransaction_ID',ABusTransactionID);
  mRowBO.SetFieldValueAsString('IncomeType_id','2000000000');
  TDynSiteForm.ShowDynFormWithNewDocument(RO_siteGUID, AContext, mHeaderBO);
  GlobParams.GetOrCreateParam(dtString, 'Activity_Order_ID', pkInputOutput).AsString := mHeaderBO.GetFieldValueAsString('ID');
  GlobParams.GetOrCreateParam(dtString, 'Activity_Activity_ID', pkInputOutput).AsString := AActivity.OID;
  //ShowMessage(mHeaderBO.GetFieldValueAsString('ID')); // ukáže id dokladu už před jeho uložením
end;
procedure NewIssuedOrder(AObjectSpace: TNxCustomObjectSpace; AContext: TNxContext; AFirmID: TNxOID;
AfirmofficeID:TnxOID; ABusOrderid:TNxOID; APersonID:TNxOID; ADivisionID:TNxOID; ABusTransactionID:TNxOID; AActivity : TNxCustomBusinessObject);
var
  mHeaderBO: TNxHeaderBusinessObject;
  mRowBO: TNxCustomBusinessObject;
begin
  mHeaderBO := TNxHeaderBusinessObject(AObjectSpace.CreateObject(IO_packedGUID));
  mHeaderBO.New;
  mHeaderBO.Prefill;
  mHeaderBO.SetFieldValueAsString('Description', '');
  //mHeaderBo.Setfieldvalueasstring('Docqueue_id','BW00000101');
  mHeaderBO.SetFieldValueAsString('Firm_ID', AFirmID);
  mHeaderBO.SetFieldValueAsString('FirmOffice_ID', AFirmOfficeID);
  mHeaderBO.SetFieldValueAsString('Person_ID', APersonID);
  mRowBO := mHeaderBO.Rows.AddNewObject;
  mRowBO.SetFieldValueAsInteger('RowType',3); //Typ radku je 3
  mrowbo.setfieldvalueasstring('Busorder_id',Abusorderid);
  mRowBO.SetFieldValueAsString('Division_id',ADivisionID);
  mRowBO.SetFieldValueAsString('BusTransaction_ID',ABusTransactionID);
  TDynSiteForm.ShowDynFormWithNewDocument(IO_siteGUID, AContext, mHeaderBO);
  GlobParams.GetOrCreateParam(dtString, 'Activity_Order_ID', pkInputOutput).AsString := mHeaderBO.GetFieldValueAsString('ID');
  GlobParams.GetOrCreateParam(dtString, 'Activity_Activity_ID', pkInputOutput).AsString := AActivity.OID;
  //ShowMessage(mHeaderBO.GetFieldValueAsString('ID')); // ukáže id dokladu už před jeho uložením
end;

procedure NewIssuedInvoice(AObjectSpace: TNxCustomObjectSpace; AContext: TNxContext; AFirmID: TNxOID;
AfirmofficeID:TnxOID; ABusOrderid:TNxOID; APersonID:TNxOID; ADivisionID:TNxOID; ABusTransactionID:TNxOID; AActivity : TNxCustomBusinessObject);
var
  mHeaderBO: TNxHeaderBusinessObject;
  mRowBO: TNxCustomBusinessObject;
begin
  mHeaderBO := TNxHeaderBusinessObject(AObjectSpace.CreateObject(II_packedGUID));
  mHeaderBO.New;
  mHeaderBO.Prefill;
  mHeaderBO.SetFieldValueAsString('Description', '');
  //mHeaderBo.Setfieldvalueasstring('Docqueue_id','BW00000101');
  mHeaderBO.SetFieldValueAsString('Firm_ID', AFirmID);
  mHeaderBO.SetFieldValueAsString('FirmOffice_ID', AFirmOfficeID);
  mHeaderBO.SetFieldValueAsString('Person_ID', APersonID);
  mRowBO := mHeaderBO.Rows.AddNewObject;
  mRowBO.SetFieldValueAsInteger('RowType',2); //Typ radku je 3
  mrowbo.setfieldvalueasstring('Busorder_id',Abusorderid);
  mRowBO.SetFieldValueAsString('Division_id',ADivisionID);
  mRowBO.SetFieldValueAsString('BusTransaction_ID',ABusTransactionID);
  TDynSiteForm.ShowDynFormWithNewDocument(II_siteGUID, AContext, mHeaderBO);
  GlobParams.GetOrCreateParam(dtString, 'Activity_Order_ID', pkInputOutput).AsString := mHeaderBO.GetFieldValueAsString('ID');
  GlobParams.GetOrCreateParam(dtString, 'Activity_Activity_ID', pkInputOutput).AsString := AActivity.OID;
  //ShowMessage(mHeaderBO.GetFieldValueAsString('ID')); // ukáže id dokladu už před jeho uložením
end;
            


begin
end.