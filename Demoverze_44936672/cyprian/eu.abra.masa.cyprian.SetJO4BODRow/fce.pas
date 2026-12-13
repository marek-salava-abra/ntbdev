
{GetJOQuantity}

function GetJOQuantity(AReportHelper:TNxQRScriptHelper;mJobOrder_ID:String):Extended;
var
 mJobOrderBO:TNxCustomBusinessObject;
begin
 Result:=0;
 if not(NxIsEmptyOID(mJobOrder_ID)) then begin
   mJobOrderBO:=AReportHelper.ObjectSpace.CreateObject(Class_PLMJobOrder);
   mJobOrderBO.Load(mJobOrder_ID,nil);
   Result:=mJobOrderBO.GetFieldValueAsFloat('Quantity');
   mJobOrderBO.free;
 end;
end;

Function GetVYPString(var ASite : TSiteform; var mVYPString:String):Boolean;
var
    mLabel, mCbCCBusOrder: TLabel;
    mAllowed:TStringList;
    mButOk, mButCancel : TButton;
    mResult, mCount : integer;
    mForm : TForm;
    mCBBusOrder:TRollComboEdit;
    mED:TEdit;
 begin
 if ASite <> nil then begin
    Result:=False;
    mCount:=0;
    mForm:= TForm.Create(ASite);
    mForm.Width:= 350;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Dohledávání výrobního příkazu';
    mForm.OnCloseQuery:= @OnFormCloseAction;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Číslo/ID:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mEd := TEdit.Create(mForm);
    mEd.Left := 140;
    mEd.Top := (mCount*25)+10;
    mEd.Width := 100;
    mEd.Parent := mForm;


    mCount:= mCount+1;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Default:= true;
    mButOk.Caption := 'OK';
    mButOk.Top := (mCount*25)+20;
    mButOk.Left := 152;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Cancel';
    mButCancel.Top := (mCount*25)+20;
    mButCancel.Left := 220;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;
    mForm.Height:= (mCount*25)+95;

    mResult := mForm.ShowModal(ASite);
    if mResult = 1 then begin
         mVYPString:=mED.Text;
         Result:=True;
     end;
    mForm.free;
  end;
end;

procedure OnFormCloseAction(Sender: TObject; var Action: TCloseAction);
begin
  if Action = caHide then TForm(Sender).ModalResult := mrCancel;
end;




begin
end.