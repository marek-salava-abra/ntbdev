
procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TBasicAction;
  mUser:TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;
mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := '#Hromadná úhrada faktur#';
mBut.Hint := 'Uhradit označené faktury ostatním výdajem';
mBut.Category := 'tabList';
mBut.OnExecute := @PayInvoices;

end;

Procedure PayInvoices(Sender:TComponent);
var
 mSite:TSiteForm;
 mIIList, mCRList:TStringList;
 i, j, mResult, mTempResult:Integer;
 mII, mCR, mCRForPrefill, mCRRow:TNxCustomBusinessObject;
 mDialog, mKarta, mUdaje, mStejnaFirma:Boolean;
 mCashDesk_ID, mDocQueue_ID, mFirm_ID:String;
 mOS:TNxCustomObjectSpace;
 mAmount, mRoundedAmount:Extended;
 mRows:TNxCustomBusinessMonikerCollection;
 P: TNxParameters;
 mPar: TNxParameter;
 mDate:Extended;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 mIIList:=TStringList.create;
 mResult:=0;
 mTempResult:=0;
 mAmount:=0;
 mRoundedAmount:=0;
 mDate:=Date;
 TDynSiteForm(mSite).List.GetSelectedId(mIIList);

 if mIIList.count>0 then begin
         GetDate(mSite, mDate, mResult);
         if mResult=1 then begin
         mCRList:=TStringList.Create;
         for i:=0 to mIIList.count-1 do begin
            mII:=mOS.CreateObject(Class_ReceivedInvoice);
            mII.Load(mIIList.strings[i],nil);
            mAmount:=mii.GetFieldValueAsFloat('NotPaidAmount');
            if not(mAmount=0) then begin
            mCR:=mOS.CreateObject(Class_OtherExpense);
            mCr.New;
            mCr.Prefill;
            mCR.SetFieldValueAsString('DocQueue_ID','25A0000101');
            mCr.SetFieldValueAsDateTime('DocDate$Date',mDate);
            mCR.SetFieldValueAsString('Period_ID',GetPeriod_ID(mOS,FormatDateTime('YYYY',mCR.GetFieldValueAsDateTime('DocDate$Date'))));
            mCr.SetFieldValueAsBoolean('VATDocument',false);
            mCR.SetFieldValueAsString('Firm_ID',mII.GetFieldValueAsString('Firm_ID'));
            mCR.SetFieldValueAsString('Description', 'Zaplacení '+mII.DisplayName);
            mCR.SetFieldValueAsString('PDocumentType','04');
            mCR.SetFieldValueAsString('PDocument_ID',mII.OID);
            mRows:=mCR.GetCollectionMonikerForFieldCode(mCR.GetFieldCode('Rows'));
             mCRRow:=mRows.AddNewObject;
             //mCRRow.SetFieldValueAsInteger('RowType',1);
             mCRRow.SetFieldValueAsString('Text','Zaplacení '+mII.DisplayName);
             mCRRow.SetFieldValueAsFloat('TAmount',mii.GetFieldValueAsFloat('NotPaidAmount'));
             mCRRow.SetFieldValueAsString('Division_ID',mII.GetLoadedCollectionMonikerForFieldCode(mII.GetFieldCode('Rows')).BusinessObject[0].GetFieldValueAsString('Division_ID'));
             mCRRow.SetFieldValueAsString('BusOrder_ID',mII.GetLoadedCollectionMonikerForFieldCode(mII.GetFieldCode('Rows')).BusinessObject[0].GetFieldValueAsString('BusOrder_ID'));
            mCR.Save;

            mCR.Free;
            end;
            mII.Free;

         end;
        end;

      end;

 TDynSiteForm(mSite).RefreshData;
end;

function GetPeriod_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM Periods WHERE code=%s  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:='';
  finally
    mList.Free;
  end;
end;



Function GetDate(var aSite:TSiteForm; var mDate:extended; var aResult:Integer):boolean;
var
 mCbBusOrder, mCbDivision, mCbEntryType:TRollComboEdit;
 mForm: TForm;
 mButOk, mButCancel : TButton;
 mResult:Integer;
 mLabel1:TLabel;
 mDateEdit, mDateEdit2:TDateEdit;
 mList:TStringList;
 mParam:string;
 cbPLMType:TComboBox;
begin
  Result:=False;
  if ASite <> nil then begin
    mForm:= TForm.Create(ASite);
    mForm.Left:= 300;
    mForm.Top:= 150;
    mForm.Width:= 350;
    mForm.Height:= 120;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Zadejte údaje pro změnu';

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Datum:';
    mLabel1.Top := 10;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mDateEdit := TDateEdit.Create(mForm);
    mDateEdit.Left := 125;
    mDateEdit.Top := 11;
    mDateEdit.Width := 80;
    mDateEdit.Date := mDate;
    mDateEdit.Parent := mForm;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 50;
    mButOk.Left := 102;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 50;
    mButCancel.Left := 170;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    aResult:=mResult;
    if mResult = 1 then begin

        mDate:=mDateEdit.Date;
        Result:=true;
    end;

  end;
end;

begin
end.