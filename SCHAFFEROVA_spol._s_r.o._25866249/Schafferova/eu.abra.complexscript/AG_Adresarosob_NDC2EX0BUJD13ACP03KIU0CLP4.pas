uses
 'eu.abra.complexscript.mail';

procedure InitSite_Hook(Self: TSiteForm);
var
  mBut: TBasicAction;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;
mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := 'Odeslání EMAILů';
mBut.Category := 'tabList';
mBut.OnExecute := @SendEmail;
end;

procedure SendEmail(Sender: TObject);
var mSite : TSiteForm;
    mGrid : TDBGrid;
    mList, mMailList : TStringList;
    mBO: TNxCustomBusinessObject;
    mOpendlg:TOpenDialog;
    mFirmMoniker: TNxBusinessMoniker;
    i : integer;
    mMailRecipient, mReport_ID, mFirmReport_ID, mMail_ID, mFile: String;


begin

  mList := TStringList.Create;
    try
      mSite := NxFindSiteForm(TComponent(Sender));
      if Assigned(mSite) then begin
        TBusRollSiteForm(mSite).FillListWithSelectedRows(mList);
        if (mList.count) > 0 then begin
          if NxMessageBox('Dotaz', 'Přejete odeslat email pro '+inttostr(mlist.Count)+' příjemců?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
          mOpenDlg := TOpenDialog.Create(TComponent(Sender));
          if mOpenDlg.Execute then mFile:=mOpendlg.FileName;
           mMailList:=TStringList.create;
           for i := 0 to (mList.Count - 1) do begin
              mBO := mSite.BaseObjectSpace.CreateObject('WEC02QYERNCL35CH000ILPWJF4');
              mBO.Load(mList.strings[i], nil);
                 mMailRecipient:=mbo.GetMonikerForFieldCode(mBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');
                 if not(Trim(mMailRecipient)='') then  mMailList.Add(mMailRecipient);


               end;
                mmail_ID:=SendInterlMail(mbo.ObjectSpace, 'cintala@base-ic.cz','',mMailList,
                         'Hromadný email','',mFile,'','1000000101','');
              mbo.Free;
              mMailList.Free;
             mSite.ShowSite('KJAGOM3EAOI45GTB45MXJQTD0S', True, 'QueryByUserDynSQLCondition;A.ID='+QuotedStr(mMail_ID)+';Omezení za vytvořený email');
          end;
        end;
      end;
RefreshDataset(TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnList')), 'grdList')));
    finally
      mList.free;
    end;
end;



procedure RefreshDataset(AGrid : TDBGrid);
begin
NxRefreshDataSetWithoutValidate(TNxDataDataSet(AGrid.DataSource.DataSet), true);
end;



function scrGetReservation_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM Reservations WHERE %s like ''%s''';
var
  mList : TStringList;
begin
  mList := TStringList;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;
function scrGetStoreCard_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM StoreCards WHERE %s like ''%s'' and hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;



begin
end.