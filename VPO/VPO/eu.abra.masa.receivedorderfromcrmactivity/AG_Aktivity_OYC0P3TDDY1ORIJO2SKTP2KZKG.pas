const
  RO_packedGUID = '01CPMINJW3DL342X01C0CX3FCC'; //objednavky prijate BO
  RO_siteGUID = 'O2XDU14IW3DL342X01C0CX3FCC';  //objednavky prijate SITE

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

{
Vyvolává se po vytvooení instance formuláoe.
}
procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Category := 'tabList,tabDetail';
  mAction.Caption := '+ Nová Obj.';
  mAction.OnExecute := @NewReceivedOrderClick;
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Category := 'tabList';
  mAction.Caption := '+ Filtr prací';
  mAction.Hint := 'Filtr prací pro export montáží';
  mAction.OnExecute := @ExportMont;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Category := 'tabList, tabDetail';
  mAction.Caption := '+ Pohyby objednávek';
  mAction.OnExecute := @ShowROmovements;
end;

procedure ShowROmovements(Sender: TObject; AIndex: integer);
var
  mSiteForm: TSiteForm;
  mBO: TNxCustomBusinessObject;
begin
  mSiteForm := NxFindSiteForm(TComponent(Sender));
  mBO := TDynSiteForm(mSiteForm).CurrentObject;
  if Assigned(mBO) then begin
     mSiteForm.ShowSite('T2FWDKF0NSSOBC2KLELLUBPBXW', True, 'QueryByUserDynSQLCondition;A.BusOrder_ID='+QuotedStr(mBO.GetFieldValueAsString('BusOrder_ID'))+';Omezení za zakázku');
  end;
end;

function DelimitedIDs(AList: TStrings): string;
var i: Integer;
begin
  result := '';
  for i := 0 to AList.Count - 1 do begin
    result := result + QuotedStr(AList.Strings[i]) + ',';
  end;
  result := result + QuotedStr('');
end;

procedure ExportMont(Sender: TComponent);
var
  mSiteForm: TSiteForm;
  mBO: TNxCustomBusinessObject;
  mList:TStringList;
begin
  mList:=TStringList.create;
  mSiteForm := TComponent(Sender).DynSite;
  TDynSiteForm(mSiteForm).List.GetSelectedId(mList);

  if mlist.Count>0 then begin
     //NxShowSimpleMessage('jsem tu',mSiteForm);
     mSiteForm.ShowSite('ZNNFZLKHRJN4V0GVIUPPPIXZPG', True, 'FilterByUserDynSQLCondition;A.X_Activity_ID in ('+delimitedIDs(mList)+');Omezení za aktivitu');
  end;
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

            


begin
end.