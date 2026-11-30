procedure FormCreate_Hook(Self: TSiteForm);
var
  mAct: TBasicAction;
  mAlist:TActionList;
  i:Integer;
begin
  mAlist:=self.GetMainActionList;
  mAct := Self.GetNewAction;
  mAct.Caption := 'Zobraz firmu';
  mAct.Category := 'tabFirms';
  mAct.OnExecute := @ShowInfo;
end;

Procedure ShowInfo(sender:tcomponent);
var
 mBO, mFirmBO:TNxCustomBusinessObject;
 mSite:TSiteForm;
 mFirmName,mMessage, mFirm_ID:string;
 mGrid: TDBGrid;
 mControl: TControl;
 mDataSource: TDataSource;
 mDataset: TNxCompactDataSet;
 mForm: TForm;
begin
 mSite:=TComponent(sender).BusRollSite;
 mBO:=TBusRollSiteForm(msite).currentObject;
 if Assigned(mbo) then begin
    mForm:= NxGetSiteAppForm(mSite);
    mControl:= NxFindChildControl(mForm, 'tabFirms');
    mControl:= NxFindChildControl(TWinControl(mControl), 'grdFirms');
    mGrid := TDBGrid(mControl);
    mDataSource := mGrid.DataSource;
    mDataset:=TNxCompactDataSet(mDataSource.DataSet);
    msite.ShowSite('N1C2EX0BUJD13ACP03KIU0CLP4',True,'FilterByUserDynSQLCondition;A.ID in (' + QuotedStr(mDataset.CurrentObject.OID) + ') ');
    //NxShowSimpleMessage(mDataset.CurrentObject.DisplayName,msite);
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