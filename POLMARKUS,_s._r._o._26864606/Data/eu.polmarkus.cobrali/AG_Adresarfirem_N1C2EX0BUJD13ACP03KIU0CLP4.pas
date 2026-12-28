
procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mUser : TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;

    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Co brali';
    mAction.Hint := 'Zobrazí co brali';
    mAction.Category := 'tabList';
    mAction.OnExecute := @GetStoreMO;

    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Založ ceník';
    mAction.Hint := 'Založí ceník pro firm';
    mAction.Category := 'tabList';
    mAction.OnExecute := @CreatePL;
    //mAction.OnUpdate := @ImportOnUpdate;

end;

Procedure CreatePL(Sender:TComponent);
var
 mSite:TSiteForm;
 mBO, mPriceListBO:TNxCustomBusinessObject;

begin
  mSite:=TComponent(Sender).BusRollSite;
  mBO:=TBusRollSiteForm(mSite).CurrentObject;
  if NxIsEmptyOID(mbo.GetFieldValueAsString('Pricelist_ID')) then begin
    if NxMessageBox('Dotaz', 'Přejete si založit ceník?', mdConfirm, mdbYesNo, 0, 0, False, msite)=mrYes then begin
       mPriceListBO:=mbo.ObjectSpace.CreateObject(Class_PriceList);
       mpricelistbo.New;
       mpricelistbo.SetFieldValueAsString('Code',mbo.GetFieldValueAsString('OrgIdentNumber'));
       mpricelistbo.SetFieldValueAsString('Name',AnsiLeftStr(mbo.GetFieldValueAsString('Name'),30));
       mpricelistbo.save;
       mbo.SetFieldValueAsString('PriceList_ID',mPriceListBO.OID);
       mbo.save;
       TBusRollSiteForm(msite).DataSet.RefreshCurrentItem;
       NxShowSimpleMessage('Ceník byl založen',mSite);
     end;
  end;
end;


procedure GetStoreMO(Sender:Tcomponent);
var
 mSite:TSiteForm;
 mList:TStringList;
 mBO:TNxCustomBusinessObject;
 mDate, mDate2:extended;
begin
 mSite:=TComponent(Sender).BusRollSite;
 mBO:=TBusRollSiteForm(mSite).CurrentObject;
 if DejData(mDate,mDate2, msite) then begin
     mList:=TStringList.Create;
     mbo.ObjectSpace.SQLSelect(format('select sd2.id from storedocuments sd left join storedocuments2 sd2 on sd.id=sd2.parent_id where sd.documenttype=''21'' and sd.firm_id=''%s'' and sd.docdate$date>%s and sd.docdate$date<%s',[mbo.oid,IntToStr(Trunc(mDate)),IntToStr(Trunc(mDate2))]),mList);
     if mlist.Count>0 then begin
      CFxReportManager.PrintByIDs(NxCreateContext_1(mBO),mlist,'WBFDIVPW1ZE13HBT00C5OG4NF4','1K00000101',rtoPreview,pekPDF,'','');


     end;
     mlist.Free;
 end;

end;


Function DejData(var aDateFrom, aDateTo:Extended; var asite:TSiteForm):boolean;

 var
  mForm: TForm;
  mLab: TLabel;
  mEd1: TNumEdit;
  mEd2, mEd3: TDateEdit;
  mResult: integer;
  mButOK, mButCancel: TButton;
begin
  mForm := TForm.Create(aSite);
  try
    Result:=False;
    mForm.Caption := 'Zadejte datumy';
    mForm.FormStyle := fsStayOnTop;
    mForm.BorderStyle := bsDialog;
    mform.Position:=poScreenCenter;
    mForm.Width := 350;
    mForm.Height := 145;
    mForm.Scaled := False;
    mLab := TLabel.Create(mForm);
    mLab.Left := 10;
    mLab.Top := 10;
    mLab.Caption := 'Datum od';
    mLab.Parent := mForm;
    mLab := TLabel.Create(mForm);
    mLab.Left := 10;
    mLab.Top := 35;
    mLab.Parent := mForm;
    mEd2 := tDateEdit.Create(mForm);
    mEd2.Left := 110;
    mEd2.Top := 6;
    mEd2.Width := 100;
    mEd2.Parent := mForm;
    mLab := TLabel.Create(mForm);
    mLab.Left := 10;
    mLab.Top := 35;
    mLab.Caption := 'Datum do';
    mLab.Parent := mForm;
    mLab := TLabel.Create(mForm);
    mLab.Left := 10;
    mLab.Top := 35;
    mLab.Parent := mForm;
    mEd3 := tDateEdit.Create(mForm);
    mEd3.Left := 110;
    mEd3.Top := 31;
    mEd3.Width := 100;
    mEd3.Parent := mForm;
    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 70;
    mButOk.Left := 152;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 70;
    mButCancel.Left := 220;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;
    mResult := mForm.Showmodal(asite);
    if mResult = 1 then
      //ShowMessage('Řádně jste zadal:' + Chr(13) + Chr(10) + mEd1.Text + Chr(13) + Chr(10) + mEd2.Text);

      aDateFrom:=mEd2.Date;
      aDateTo:=mEd3.Date;
      Result:=True;
  finally
    mForm.Free;
  end;
end;

begin
end.