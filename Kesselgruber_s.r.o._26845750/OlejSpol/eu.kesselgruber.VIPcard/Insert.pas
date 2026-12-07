Procedure InsertCard(Sender:TComponent);
var
 mSite:TsiteForm;
 mBO:TNxCustomBusinessObject;
 mVIPCardBO,mVIPRelationBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mEan,mName:String;
begin
 mSite:=TComponent(Sender).BusRollSite;
   mBO:=TBusRollSiteForm(mSite).CurrentObject;
   mOS:=mBO.ObjectSpace;
   Try
    if mEANData(mSite,mEan,mName) and not(NxIsBlank(mEan)) then begin
      mVIPCardBO:=mOS.CreateObject('CKG3ZKEMMZLO35CSLIW1QHM2MK');
      mVIPCardBO.New;
      mVIPCardBO.Prefill;
      mVIPCardBO.SetFieldValueAsString('X_cardnumber',mEAn);
      mVIPCardBO.SetFieldValueAsString('U_clientname',mName);
      mVIPCardBO.SetFieldValueAsString('Name',mName);
      mVIPCardBO.save;
      mVIPRelationBO:=mos.CreateObject('FPXJLP5SC314DF45HVZNY0OBYO');
      mVIPRelationBO.new;
      mVIPRelationBO.Prefill;
      mVIPRelationBO.SetFieldValueAsString('X_Firm_ID',mBO.OID);
      mVIPRelationBO.SetFieldValueAsString('X_VIP_CARD_ID',mVIPCardBO.OID);
      mVIPRelationBO.Save;
      mVIPRelationBO.Free;
      mVIPCardBO.free;

    end;
   finally

    TBusRollSiteForm(mSite).RefreshData;
   end;
end;



function mEANData(var aSite:TSiteForm;var aEAN,aName:String):Boolean;
var
 mForm:TForm ;
 mEd, mEd1:TEdit;
 mLabel3:TLabel;
 mResult:Integer;
 mbutOK, mButCancel:TButton;
begin
 mForm := TForm.Create(asite);
  try
    mForm.Caption := 'VIP Karta';
    mForm.FormStyle := fsStayOnTop;
    mForm.BorderStyle := bsDialog;
    mForm.Width := 550;
    mForm.Height := 220;
    mForm.Scaled := False;
    mform.Position := poScreenCenter;

    mLabel3 := TLabel.Create(mForm);
    mLabel3.Parent := mForm;
    mLabel3.Caption := 'EAN';
    mLabel3.Top := 17;
    mLabel3.Left := 17;
    mLabel3.Height := 13;

    mEd := TEdit.Create(mForm);
    mEd.Left := 107;
    mEd.Top := 17;
    mEd.Width := 380;
    mEd.Text := '';
    mEd.Parent := mForm;

    mLabel3 := TLabel.Create(mForm);
    mLabel3.Parent := mForm;
    mLabel3.Caption := 'Jméno';
    mLabel3.Top := 42;
    mLabel3.Left := 17;
    mLabel3.Height := 13;

    mEd1:= TEdit.Create(mForm);
    mEd1.Left := 107;
    mEd1.Top := 42;
    mEd1.Width := 380;
    mEd1.Text := '';
    mEd1.Parent := mForm;


    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'Ok';
    mButOk.Top := 139;
    mButOk.Left := 152;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Cancel';
    mButCancel.Top := 139;
    mButCancel.Left := 220;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;

    mResult := mForm.Showmodal(asite);
    if mResult = 1 then  begin
      //ShowMessage('Řádně jste zadal:' + Chr(13) + Chr(10) + mEd1.Text + Chr(13) + Chr(10) + mEd2.Text);


      aEAN:=med.Text;
      aName:=med1.Text;
      Result:=True
    end else begin
    NxShowSimpleMessage('Ruším',asite);
    Result:=False;

    end;
  finally
    mForm.Free;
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
  mForm.Caption := 'Výběr firmy';

  mLbl := TLabel.Create(mForm);
  mLbl.Caption := 'VIP EAN:';
  mLbl.Left := 10;
  mLbl.Top := 10;
  mLbl.Name := 'lblSerialNumber';
  mForm.InsertControl(mLbl);

  mBarCodeEdt := TEdit.Create(mForm);
  mBarCodeEdt.Left := 90;
  mBarCodeEdt.Top := 8;
  mBarCodeEdt.Width := mForm.Width - mBarCodeEdt.Left - 22; //140;
  mBarCodeEdt.Name := 'edtSerialNumber';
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




procedure BarCodeOnExecute(Sender : TComponent);
const
  cSQL_PPL = 'select d.x_firm_id from defrolldata d left join defrolldata d2 on d2.id=d.x_vip_card_id where d2.x_cardnumber = ''%s'' ';

var
  mStrBatchCode, mOID : string;
  mSite: TSiteForm;
  mGrid : TDBGrid;
  mActiveDataSet : TNxDataDataSet;
  SL : TStringList;
  i : integer;
  mBO:TNxCustomBusinessObject;
begin
  mSite := tcomponent(Sender).BusRollSite;
  if not BarCodeDialog(mStrBatchCode, mSite) then
    exit;

  mGrid := TDBGrid(NxFindChildControl(mSite.MainPanel, 'grdList'));
  if not Assigned(mGrid) then begin
    NxShowMessage('info','Nenalezen dbgrid řádků.',mdInformation,false,mSite);
    exit;
  end;
  mActiveDataSet := TNxDataDataSet(mGrid.DataSource.DataSet);
  mActiveDataSet.DisableControls;
  try
    SL := TstringList.Create;
    try
      mSite.GetFakeBusinessObject.ObjectSpace.SQLSelect(Format(cSQL_PPL, [mStrBatchCode]),  SL);

      if SL.Count = 0 then begin
        NxShowMessage('info','nenalezeno',mdInformation,false,mSite);
        exit;
      end;
      for i := 0 to 0 do begin
        mbo:=msite.GetFakeBusinessObject.ObjectSpace.CreateObject(Class_Firm);
        mbo.load(sl.Strings[0],nil);
        NxShowSimpleMessage(mbo.GetFieldValueAsString('Name'),mSite);
        mbo.Free;
      end;
    finally
      SL.Free;
    end;
  finally
    mActiveDataSet.EnableControls;
  end;
end;


begin
end.