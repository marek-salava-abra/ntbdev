uses '.fce';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAct: TBasicAction;
begin
  mAct := Self.GetNewAction;
  mAct.Caption := '##Kompletace##';
  mAct.Category := 'tabList';
  mAct.OnExecute := @Kompletovat;
end;

Procedure kompletovat(Sender:tcomponent);
var
 mSite:TSiteForm;
 mSCBO, mKLBO:TNxCustomBusinessObject;
 mQuantity:Extended;
 mResult:integer;
 mKL_ID:string;
begin
 mSite:=TComponent(Sender).BusRollSite;
 mSCBO:=TBusRollSiteForm(mSite).CurrentObject;
 if Assigned(mSCBO) then begin
  if mSCBO.GetFieldValueAsBoolean('IsProduct') then begin
    if GetDataForPLM(msite, mResult, mQuantity) then begin
     if NxMessageBox('Dotaz','Přejete si vygenerovat výrobu '+mSCBO.GetFieldValueAsString('Name')+'?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
        if mQuantity>0 then begin
           mKL_ID:=GeneratePLM(msite.BaseObjectSpace,mSCBO.OID,mQuantity,2,'');
           if not(NxIsEmptyOID(mKL_ID)) then NxShowSimpleMessage('Výroba byla založena.',mSite);
        end;
     end;
    end;
  end;
 end;
end;

Function GetDataForPLM(var ASite : TSiteform; var aResult:integer; var aQuantity:Extended):Boolean;
var
    mLabel: TLabel;
    mEd1:TNumEdit;
    mButOk, mButCancel : TButton;
    mResult, mCount : integer;
    mForm : TForm;
 begin
 if ASite <> nil then begin
    Result:=False;
    mCount:=0;
    mForm:= TForm.Create(ASite);
    mForm.Width:= 210;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Údaje pro výrobu:';
    mForm.OnCloseQuery:= @OnFormCloseAction;


    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Množství:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 80;
    mLabel.Font.Size := 10;

    mEd1 := TNumEdit.Create(mForm);
    mEd1.Left := 100;
    mEd1.Top := (mCount*25)+10;
    mEd1.Width := 80;
    mEd1.Value := aQuantity;
    mEd1.Parent := mForm;

    mCount:= mCount+1;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Default:= true;
    mButOk.Caption := 'OK';
    mButOk.Top := (mCount*25)+20;
    mButOk.Left := 52;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := (mCount*25)+20;
    mButCancel.Left := 120;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;
    mForm.Height:= (mCount*25)+95;

    mResult := mForm.ShowModal(ASite);
    if mResult = 1 then begin
         aResult:=1;
         aQuantity:=mEd1.Value;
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