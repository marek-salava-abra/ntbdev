procedure InitSite_Hook(Self: TSiteForm);

var
  mAct: TBasicAction;
  mAlist:TActionList;
  i:Integer;
begin
  mAlist:=self.GetMainActionList;
  mAct := Self.GetNewAction;
  mAct.Caption := 'Zobraz info';
  mAct.Category := 'tabList';
  mAct.OnExecute := @ShowInfo;
end;

Function ShowData(var aSite:TSiteForm; var aMessage:string):boolean;
var
 mButOk, mButCancel : TButton;
 mResult:Integer;
 mCbCcBusOrder, mCbCcDivision, mCbCcWlWorker, mCbCcEntryType:TLabel;
 mLabel1:TLabel;
 mEd:TMemo;
 mNumEd:TNumEdit;
 mAllowed:TstringList;
 mParam:string;
 mForm: TForm;
begin
  Result:=False;
  if ASite <> nil then begin
    mForm:= TForm.Create(ASite);
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 400;
    mForm.Height:= 315;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Zkopírovat údaje';

    mEd := TMemo.Create(mForm);
    mEd.Left := 30;
    mEd.Top := 20;
    mEd.Width := 260;
    med.Height:= 160;
    mEd.Text := aMessage;
    mEd.Parent := mForm;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 200;
    mButOk.Left := 152;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 200;
    mButCancel.Left := 220;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
  end;
end;

Procedure ShowInfo(sender:TComponent);
var
  mName, mAddress, mICO, mDIC, mMessage: string;
  mSite: TSiteForm;
  mBO: TNxCustomBusinessObject;

begin
  mSite:= TComponent(sender).BusRollSite;     //BusRollSite - číselník; DynRollSite - doklady
  mBO:= TBusRollSiteForm(mSite).CurrentObject; //výběr objektu, CurrentObject je vybraná položka v číselníku
  if Assigned(mbo) then begin
  mMessage:=mBO.GetFieldValueAsString('Name')+
              #13+#10+mBO.GetFieldValueAsString('ResidenceAddress_id.Street')+
              #13+#10+mBO.GetFieldValueAsString('ResidenceAddress_id.City')+
              #13+#10+mBO.GetFieldValueAsString('ResidenceAddress_id.PostCode')+
              #13+#10+'IČO: '+mbo.GetFieldValueAsString('OrgIdentNumber') +
              #13+#10+'DIČ: '+mbo.GetFieldValueAsString('VATIdentNumber');
    ShowData(msite, mMessage);
  end;
end;


begin
end.