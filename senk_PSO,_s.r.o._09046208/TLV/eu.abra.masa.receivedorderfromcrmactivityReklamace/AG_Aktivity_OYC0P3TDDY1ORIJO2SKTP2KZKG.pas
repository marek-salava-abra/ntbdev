uses 'eu.abra.masa.receivedorderfromcrmactivityreklamace.fce';

const
  RO_packedGUID = '01CPMINJW3DL342X01C0CX3FCC'; //objednavky prijate BO
  RO_siteGUID = 'O2XDU14IW3DL342X01C0CX3FCC';  //objednavky prijate SITE
  II_packedGUID = 'O3BDOKTWEFD13ACM03KIU0CLP4'; //faktury vydane BO
  II_siteGUID = 'PLC2EX0BUJD13ACP03KIU0CLP4';  //Faktury vydane SITE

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

procedure NewIssuedInvoiceClick(Sender: TObject);
var
  mForm: TForm;
  mCompon: TComponent;
  mIssuedInvoice_ID, mRelation_ID:string;
  mRelation, mIssuedInvoice: TNxCustomBusinessObject;
  mOS: TNxCustomObjectSpace;
  mStringList: TStringList;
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
    mOS:=TdynSiteForm(mForm).CurrentObject.ObjectSpace;
    mRelation_ID:=scrgetRelation_id(mos,'LEFTSIDE_ID', TdynSiteForm(mForm).CurrentObject.OID);
    if not(NxIsEmptyOID(mRelation_ID)) then begin
        ShowMessage('Aktivita garančního servisu již má připojenou fakturu!');
        exit;
    end;
   if NxMessageBox('Dotaz', 'Chcete vystavit fakturu na garanční servis?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrNo then exit;
    if TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('Firm_id')<> '' then
      mIssuedInvoice_ID:=NewIssuedInvoice(TDynSiteForm(mForm).BaseObjectSpace, TDynSiteForm(mForm).SiteContext,
        TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('Firm_id'),TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('Firmoffice_id'),
        TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('BusOrder_id'),TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('Person_id'),
        TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('Division_id'),TDynSiteForm(mForm).Currentobject.GetFieldValueAsString('BusTransaction_id'),
        TDynSiteForm(mForm).Currentobject,TDynSiteForm(mForm).Currentobject.GetMonikerForFieldCode(TDynSiteForm(mForm).Currentobject.GetFieldCode('BusOrder_id')).BusinessObject.GetFieldValueAsString('Code'));

            mRelation := mOS.CreateObject('01ZXNDSYDVD135SA02K2CQM5AW');
            mRelation.New;
            mRelation.SetFieldValueAsString('LEFTSIDE_ID', TdynSiteForm(mForm).CurrentObject.OID);
            mRelation.SetFieldValueAsString('RIGHTSIDE_ID', mIssuedInvoice_ID);
            mRelation.SetFieldValueAsInteger('REL_DEF', 1200);
            mRelation.Save;
            mRelation.free;
            mIssuedInvoice:=mOS.CreateObject('O3BDOKTWEFD13ACM03KIU0CLP4');
            mIssuedInvoice.Load(mIssuedInvoice_ID,nil);
            if NxMessageBox('Dotaz', 'Založil jsem '+mIssuedInvoice.DisplayName+'. Chcete ji vytisknout?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
                mStringList:=TStringList.Create;
                mStringList.Add(mIssuedInvoice.oid);

                NxPrintByIDs(TDynSiteForm(mForm).SiteContext,mStringList,'40SBPEINEFD13ACM03KIU0CLP4','1T30000101',rtoPreview,pekARP,'','');
            end;
        
        
  end;
end;

{
Vyvolává se po vytvooení instance formuláoe.
}
procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Category := 'tabList,tabDetail';
  mAction.Caption := '+ OP z reklamace';
  mAction.OnExecute := @NewReceivedOrderClick;
  mAction2 := Self.GetNewAction;
  mAction2.ShowControl := True;
  mAction2.ShowMenuItem := True;
  mAction2.Category := 'tabList,tabDetail';
  mAction2.Caption := '+ Fakturace GS';
  mAction2.OnExecute := @NewIssuedInvoiceClick;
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
  mHeaderBo.Setfieldvalueasstring('Docqueue_id','1130000101');
  mHeaderBO.SetFieldValueAsString('Firm_ID', AFirmID);
  mHeaderBO.SetFieldValueAsString('FirmOffice_ID', AFirmOfficeID);
  mHeaderBO.SetFieldValueAsString('Person_ID', APersonID);
  mRowBO := mHeaderBO.Rows.AddNewObject;
  mRowBO.SetFieldValueAsInteger('RowType',2); //Typ radku je 3
  mRowBO.SetFieldValueAsString('Text', 'Cestovné');
  mRowBO.SetFieldValueAsFloat('Quantity',1);
  mRowBO.SetFieldValueAsString('Qunit','km');
  mRowBO.SetFieldValueAsFloat('UnitPrice',5);
  mRowBO.SetFieldValueAsFloat('Vatrate',0);
  mRowBO.SetFieldvalueasstring('VATRate_ID','00000X0000');
  mrowbo.setfieldvalueasstring('Busorder_id',Abusorderid);
  mRowBO.SetFieldValueAsString('Division_id',ADivisionID);
  mRowBO.SetFieldValueAsString('BusTransaction_ID',ABusTransactionID);
  mRowBO.SetFieldValueAsString('IncomeType_id','2000000000');
  mRowBO := mHeaderBO.Rows.AddNewObject;
  mRowBO.SetFieldValueAsInteger('RowType',2); //Typ radku je 3
  mRowBO.SetFieldValueAsString('Text', 'Servisní práce');
  mRowBO.SetFieldValueAsFloat('Quantity',1);
  mRowBO.SetFieldValueAsString('Qunit','hod');
  mRowBO.SetFieldValueAsFloat('UnitPrice',110);
  mRowBO.SetFieldValueAsFloat('Vatrate',0);
  mRowBO.SetFieldvalueasstring('VATRate_ID','00000X0000');
  mrowbo.setfieldvalueasstring('Busorder_id',Abusorderid);
  mRowBO.SetFieldValueAsString('Division_id',ADivisionID);
  mRowBO.SetFieldValueAsString('BusTransaction_ID',ABusTransactionID);
  mRowBO.SetFieldValueAsString('IncomeType_id','2000000000');
  TDynSiteForm.ShowDynFormWithNewDocument(RO_siteGUID, AContext, mHeaderBO);
  GlobParams.GetOrCreateParam(dtString, 'Activity_Order_ID', pkInputOutput).AsString := mHeaderBO.GetFieldValueAsString('ID');
  GlobParams.GetOrCreateParam(dtString, 'Activity_Activity_ID', pkInputOutput).AsString := AActivity.OID;
  //ShowMessage(mHeaderBO.GetFieldValueAsString('ID')); // ukáže id dokladu už před jeho uložením
end;

Function NewIssuedInvoice(AObjectSpace: TNxCustomObjectSpace; AContext: TNxContext; AFirmID: TNxOID;
AfirmofficeID:TnxOID; ABusOrderid:TNxOID; APersonID:TNxOID; ADivisionID:TNxOID; ABusTransactionID:TNxOID; AActivity : TNxCustomBusinessObject; ABusOrderCode:string) : string;
var
  mHeaderBO: TNxHeaderBusinessObject;
  mRowBO: TNxCustomBusinessObject;
begin
  mHeaderBO := TNxHeaderBusinessObject(AObjectSpace.CreateObject(II_packedGUID));
  mHeaderBO.New;
  mHeaderBO.Prefill;
  mHeaderBO.SetFieldValueAsString('Description', '');
  mHeaderBo.Setfieldvalueasstring('Docqueue_id','V300000101');
  mHeaderBO.SetFieldValueAsString('Firm_ID', AFirmID);
  mHeaderBO.SetFieldValueAsString('FirmOffice_ID', AFirmOfficeID);
  mHeaderBO.SetFieldValueAsString('Person_ID', APersonID);
  mHeaderBO.SetFieldValueAsString('BankAccount_ID','5400000101');
  mRowBO := mHeaderBO.Rows.AddNewObject;
  mRowBO.SetFieldValueAsInteger('RowType',2); //Typ radku je 3
  mRowBO.SetFieldValueAsString('Text', 'Garanční servis pro zakázku: '+NxLeft(ABusOrderCode,7));
  mRowBO.SetFieldValueAsFloat('Quantity',1);
  mRowBO.SetFieldValueAsString('Qunit','ks');
  mRowBO.SetFieldValueAsFloat('UnitPrice',500);
  mRowBO.SetFieldValueAsFloat('Vatrate',21);
  mRowBO.SetFieldvalueasstring('VATRate_ID','02100X0000');
  mrowbo.setfieldvalueasstring('Busorder_id',Abusorderid);
  mRowBO.SetFieldValueAsString('Division_id',ADivisionID);
  mRowBO.SetFieldValueAsString('BusTransaction_ID',ABusTransactionID);
  mRowBO.SetFieldValueAsString('IncomeType_id','2R20000101');
  mHeaderBO.save;
  Result:=mHeaderBO.OID;
  mHeaderBO.free;
  

end;


begin
end.