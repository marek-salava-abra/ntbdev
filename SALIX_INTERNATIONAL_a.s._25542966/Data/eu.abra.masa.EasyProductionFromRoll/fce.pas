var
 aStoreCard_ID:string;
 mStoreCardBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mUnits:TStringList;
 mMainUnit:integer;
 mUnitsCB:TComboBox;
 mMainUnitCode:string;

function GetDynSource (AOS : TNxCustomObjectSpace; AValue : string) : String;

const
  cSQL = 'SELECT DataSource FROM Reports WHERE ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [ AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

Procedure SetComboBoxes(Sender:TRollComboEdit);
begin
   if not(NxIsEmptyOID(aStoreCard_ID)) then begin
     mOS.SQLSelect('Select code from storeunits where parent_id='+QuotedStr(aStoreCard_ID),mUnits);
     mStoreCardBO:=mOS.CreateObject(Class_StoreCard);
     mStoreCardBO.Load(aStoreCard_ID, nil);
     mMainUnitCode:=mStoreCardBO.GetFieldValueAsString('MainUnitCode');
     mMainUnit:=mUnits.IndexOf(mMainUnitCode);
     mUnitsCB.Items:=mUnits;
     mUnitsCB.ItemIndex:=mMainUnit;
     mStoreCardBO.free;
   end;
end;


function BarCodeDialog(var ABarCode : string; aSite:TSiteForm) : boolean;
var
  mForm : TForm;
  mBtn : TButton;
  mLbl : TLabel;
  mBarCodeEdt : TEdit;
begin
  Result := False;
  ABarCode := '';
  mForm := TForm.Create(Application.MainForm);
  mForm.BorderIcons := [biSystemMenu];
  mForm.Left := 30;
  mForm.Top := 50;
  mForm.Width := 290;  // sirka
  mForm.Height := 100; // vyska
  mForm.Caption := 'Výběr karty';

  mLbl := TLabel.Create(mForm);
  mLbl.Caption := 'ID karty:';
  mLbl.Left := 10;
  mLbl.Top := 10;
  mLbl.Name := 'lblStoreCard';
  mForm.InsertControl(mLbl);

  mBarCodeEdt := TEdit.Create(mForm);
  mBarCodeEdt.Left := 90;
  mBarCodeEdt.Top := 8;
  mBarCodeEdt.Width := mForm.Width - mBarCodeEdt.Left - 22; //140;
  mBarCodeEdt.Name := 'edtStoreCard';
  mBarCodeEdt.Text := '';
  mForm.InsertControl(mBarCodeEdt);

  mBtn := TButton.Create(mForm);
  mBtn.Width := 75;
  mBtn.Height := 25;
  mBtn.Caption := 'OK';
  mBtn.ModalResult := mrOk;
  mBtn.Cancel := False;
  mBtn.Default := True;
  mBtn.Left :=  mForm.Width - 2*(mBtn.Width+2) - 20;
  mBtn.Top := mForm.Height - mBtn.Height - 40;
  mBtn.Name := 'btnOK';
  mForm.InsertControl(mBtn);

  mBtn := TButton.Create(mForm);
  mBtn.Width := 75;
  mBtn.Height := 25;
  mBtn.Caption := 'Storno';
  mBtn.ModalResult := mrCancel;
  mBtn.Cancel := True;
  mBtn.Left := mForm.Width - (mBtn.Width+2) - 20;;
  mBtn.Top := mForm.Height - mBtn.Height - 40;
  mBtn.Name := 'btnCancel';
  mForm.InsertControl(mBtn);

  Result := mForm.ShowModal(Asite)= mrOK;
  if Result then
    ABarCode := mBarCodeEdt.Text;
end;

function QuantityDialog(var aQuantity : Extended; aSite:TSiteForm;var aaStoreCard_ID:string;var aQunit:string; aOS:TNxCustomObjectSpace) : boolean;
var
  mForm : TForm;
  mBtn : TButton;
  mLbl : TLabel;
  mBarCodeEdt : TNumEdit;
begin
  aStoreCard_ID:=aaStoreCard_ID;
  mOS:=aOS;
  Result := False;
  mForm := TForm.Create(Application.MainForm);
  mForm.BorderIcons := [biSystemMenu];
  mForm.Left := 30;
  mForm.Top := 50;
  mForm.Width := 290;  // sirka
  mForm.Height := 100; // vyska
  mForm.Caption := 'Zadejte data';
  mUnits:=TStringList.create;

  mLbl := TLabel.Create(mForm);
  mLbl.Caption := 'Počet:';
  mLbl.Left := 10;
  mLbl.Top := 10;
  mLbl.Name := 'lblQuantity';
  mForm.InsertControl(mLbl);

  mBarCodeEdt := TNumEdit.Create(mForm);
  mBarCodeEdt.Left := 60;
  mBarCodeEdt.Top := 8;
  mBarCodeEdt.Width := 80; //140;
  mBarCodeEdt.Name := 'edtQuantity';
  mBarCodeEdt.Value := 0;
  mBarCodeEdt.OnExit := @SetComboBoxes;
  mForm.InsertControl(mBarCodeEdt);

  mUnitsCB:= TComboBox.Create(mForm);
  mUnitsCB.Parent:=mForm;
  mUnitsCB.Left := 150;
  mUnitsCB.Top := 8;
  mUnitsCB.Width := 80;
  mUnitsCB.Text := '';

  mBtn := TButton.Create(mForm);
  mBtn.Width := 75;
  mBtn.Height := 25;
  mBtn.Caption := 'OK';
  mBtn.ModalResult := mrOk;
  mBtn.Cancel := False;
  mBtn.Default := True;
  mBtn.Left :=  mForm.Width - 2*(mBtn.Width+2) - 20;
  mBtn.Top := mForm.Height - mBtn.Height - 40;
  mBtn.Name := 'btnOK';
  mForm.InsertControl(mBtn);

  mBtn := TButton.Create(mForm);
  mBtn.Width := 75;
  mBtn.Height := 25;
  mBtn.Caption := 'Storno';
  mBtn.ModalResult := mrCancel;
  mBtn.Cancel := True;
  mBtn.Left := mForm.Width - (mBtn.Width+2) - 20;;
  mBtn.Top := mForm.Height - mBtn.Height - 40;
  mBtn.Name := 'btnCancel';
  mForm.InsertControl(mBtn);

  Result := mForm.ShowModal(Asite)= mrOK;
  if Result then begin
    aQuantity := mBarCodeEdt.value;
    aQUnit:=mUnitsCB.Text;
  end;
end;

function PerformPLMOperation(AOS: TNxCustomObjectSpace; AJORoutine_ID, aPerformedBy_ID: string; AJobOrderBO: TNxCustomBusinessObject; AQuantity: Extended; ADate: TDateTime): string;
var
  mOperation: TNxCustomBusinessObject;
  mOperationDate: TDateTime;
begin
  if AJobOrderBO.GetFieldValueAsDateTime('PlanedStartAt$DATE') = 0 then mOperationDate:= ADate else mOperationDate:= AJobOrderBO.GetFieldValueAsDateTime('PlanedStartAt$DATE');
  mOperation:= AOS.CreateObject(Class_PLMOperation);
  try
    mOperation.New;
    mOperation.Prefill;
    mOperation.SetFieldValueAsString('BusOrder_ID', AJobOrderBO.GetFieldValueAsString('BusOrder_ID'));
    mOperation.SetFieldValueAsString('BusTransaction_ID', AJobOrderBO.GetFieldValueAsString('BusTransaction_ID'));
    mOperation.SetFieldValueAsString('Division_ID', AJobOrderBO.GetFieldValueAsString('Division_ID'));         //AQuantity*    * mOperation.GetFieldValueAsFloat('JobOrdersRoutines_ID.parent_id.Quantity')
    mOperation.SetFieldValueAsString('JobOrdersRoutines_ID',AJORoutine_ID);
    mOperation.SetFieldValueAsFloat('Quantity', mOperation.GetFieldValueAsFloat('JobOrdersRoutines_ID.parent_id.Quantity'));
    mOperation.SetFieldValueAsString('SalaryClass_ID',mOperation.GetFieldValueAsString('JobOrdersRoutines_ID.SalaryClass_ID'));
    mOperation.SetFieldValueAsString('WorkPlace_ID',mOperation.GetFieldValueAsString('JobOrdersRoutines_ID.WorkPlace_ID'));
    mOperation.SetFieldValueAsDateTime('StartedAt$DATE', mOperationDate);
    mOperation.SetFieldValueAsDateTime('FinishedAt$DATE', mOperationDate);
    mOperation.SetFieldValueAsFloat('Duration',mOperation.GetFieldValueAsFloat('JobOrdersRoutines_ID.parent_id.Quantity') * mOperation.GetFieldValueAsFloat('JobOrdersRoutines_ID.TAC')/3600);
    moperation.SetFieldValueAsBoolean('OperationResult',True);
    moperation.SetFieldValueAsString('PerformedBy_ID',aPerformedBy_ID);
    mOperation.Save;
  finally
    moperation.Free;
  end;
end;


function PerformPLMProductReception(AOS: TNxCustomObjectSpace; AFinProd_ID: string; AJobOrderBO: TNxCustomBusinessObject; ADocQueue_ID:string;):string;
var
  mHead, mFPRow, mRow: TNxCustomBusinessObject;
  mPHVRows: TNxCustomBusinessMonikerCollection;
  mDate: TDateTime;
begin
  if AJobOrderBO.GetFieldValueAsDateTime('PlanedStartAt$DATE') = 0 then mDate := Date else mDate:= AJobOrderBO.GetFieldValueAsDateTime('PlanedStartAt$DATE');
  mHead:=TNxHeaderBusinessObject(AOS.CreateObject(Class_ProductReception));
  try
    mHead.new;
    mHead.prefill;
    mHead.SetFieldValueAsString('DocQueue_ID', ADocQueue_ID);
    mHead.SetFieldValueAsDateTime('DocDate$Date', mDate);
    mhead.SetFieldValueAsString('Period_ID', GetPeriodID(AOS, mDate));
    mPHVRows := mHead.GetCollectionMonikerForFieldCode(mHead.GetFieldCode('Rows'));
    mFPRow := AOS.CreateObject(Class_PLMFinishedProductRow);
    mFPRow.Load(AFinProd_ID, nil);
    mHead.SetFieldValueAsString('Firm_ID', mFPRow.GetFieldValueAsString('JOOutputItem_ID.Owner_ID.Parent_ID.Firm_ID'));
    mRow := mPHVRows.AddNewObject;
    mRow.SetFieldValueAsInteger('RowType', 3);
    mRow.SetFieldValueAsString('Store_ID', mFPRow.GetFieldValueAsString('JOOutputItem_ID.Owner_ID.Parent_ID.Store_ID'));
    mRow.SetFieldValueAsString('Division_ID', mFPRow.GetFieldValueAsString('JOOutputItem_ID.Owner_ID.Parent_ID.Division_ID'));
    mRow.SetFieldValueAsString('BusOrder_ID', mFPRow.GetFieldValueAsString('JOOutputItem_ID.Owner_ID.Parent_ID.BusOrder_ID'));
    mRow.SetFieldValueAsString('BusTransaction_ID', mFPRow.GetFieldValueAsString('JOOutputItem_ID.Owner_ID.Parent_ID.BusTransaction_ID'));
    mRow.SetFieldValueAsString('StoreCard_ID', mFPRow.GetFieldValueAsString('JOOutputItem_ID.Owner_ID.StoreCard_ID'));
    mRow.SetFieldValueAsString('ProductionTask_ID', mFPRow.GetFieldValueAsString('JOOutputItem_ID.Owner_ID.Parent_ID.ProductionTask_ID'));
    mRow.SetFieldValueAsString('QUnit', mFPRow.GetFieldValueAsString('QUnit'));
    mRow.SetFieldValueAsFloat('UnitQuantity', mFPRow.GetFieldValueAsFloat('UnitQuantity'));

    mFPRow.SetFieldValueAsString('ReceivedBy_ID', mHead.GetFieldValueAsString('CreatedBy_ID'));
    mFPRow.SetFieldValueAsString('StoreDoc2_ID', mRow.OID);
    mFPRow.SetFieldValueAsDateTime('ReceivedAt$DATE', mHead.GetFieldValueAsDateTime('DocDate$DATE'));
    Result:= mHead.OID;
    mhead.Save;
    mFPRow.save;
  finally
    mhead.free;
    mfprow.free;
  end;
end;

function GetPeriodID(AOS: TNxCustomObjectSpace; ADate: TDate): string;
var
  laPeriods: TStrings;
begin
  Result:='';
  laPeriods:=TStringList.Create;
  AOS.SQLSelect('Select P.ID from Periods P '+
                        'where P.code='+QuotedStr(IntToStr(NxExtractYear(aDate))), laPeriods);
  if laPeriods.Count>0 then begin
    Result:=laPeriods.Strings(0);
  end;;
end;



begin
end.