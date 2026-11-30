procedure FormCreate_Hook(Self: TSiteForm);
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

Procedure ShowInfo(sender:tcomponent);
var
 mBO, mFirmBO:TNxCustomBusinessObject;
 mSite:TSiteForm;
 mFirmName,mMessage, mFirm_ID:string;
begin
 mSite:=TComponent(sender).BusRollSite;
 mBO:=TBusRollSiteForm(msite).currentObject;
 if Assigned(mbo) then begin
    mFirm_ID:=GetFirm_ID(mbo.ObjectSpace,mbo.OID);
    if not(NxIsEmptyOID(mFirm_ID)) then begin
    mFirmBO:=mbo.objectspace.CreateObject(Class_Firm);
    mFirmBO.Load(mFirm_ID,nil);
    mMessage:=mFirmBO.GetFieldValueAsString('Name')+#13+#10+NxTrimL(mbo.GetFieldValueAsString('title')+' ',' ')+mbo.GetFieldValueAsString('FirstName')+' '+mbo.GetFieldValueAsString('LastName')+
              #13+#10+mfirmbo.GetFieldValueAsString('ResidenceAddress_id.Street')+#13+#10+mfirmbo.GetFieldValueAsString('ResidenceAddress_id.City')+
              #13+#10+mfirmbo.GetFieldValueAsString('ResidenceAddress_id.PostCode')+
              #13+#10+mbo.GetFieldValueAsString('Address_id.PhoneNumber1')+
              #13+#10+mbo.GetFieldValueAsString('Address_id.Email');
    ShowData(msite, mMessage);
    end;
 end;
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

function GetFirm_ID(AOS : TNxCustomObjectSpace; AValue:String) : string;
const
  cSQL = 'Select f.ID from firmpersons fp left join firms f on f.id=fp.parent_id where person_id=''%s'' and F.hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    AOS.SQLSelect(format(cSQL,[AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;


begin
end.