procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Vrať aktivity';
  mAction.Hint := 'Vrátí aktivity pro firmu a zadané datumy';
  mAction.Category := 'tabMain';
  mAction.OnExecute := @ActionOnExecute;
end;

Procedure ActionOnExecute(Sender:Tcomponent);
var
 mSite:TsiteForm;
 mList, mList2:TStringList;
 mParams: TNxParameters;
 mParam: TNxParameter;
 mActivityBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mDate,mDate2:Extended;
begin
  mSite := TComponent(Sender).Site;
  mList :=TStringList.create;
  mList2 := TstringList.Create;
  if Assigned(msite) then begin
      msite.List.GetSelectedId(mList);
      mOS:=msite.BaseObjectSpace;
      if mlist.Count>0 then begin
        mdate2:=now;
        mdate:=now-90;
        if DejData(mDate,mDate2, msite) then begin
        mActivityBO:=mOS.CreateObject(Class_CRMActivity);
        mActivityBO.Load(mlist.strings[0],nil);
        mOS.SQLSelect(format('Select id from crmactivities where firm_id=''%s'' and SheduledStart$Date>%s and SheduledStart$Date<=%s ',[mActivityBO.GetFieldValueAsString('Firm_ID'),IntToStr(Trunc(mDate)),IntToStr(Trunc(mDate2))]),mList2);
        mParams := TNxParameters.Create;
       try
        mParams.NewFromDataType(dtString, '_SelectionCaption', pkUnknown).AsString := 'Moje doklady';
        mParam := mParams.NewFromDataType(dtList, '_DefaultSelection', pkUnknown) ;
        mParam := mParam.AsList.NewFromDataType(dtList, 'CONDITIONS', pkUnknown) ;
        mParam := mParam.AsList.NewFromDataType(dtList, 'ID', pkUnknown) ;
        mParam.AsList.NewFromDataType(dtInteger, 'USEDKIND', pkUnknown).AsInteger := 3; //3 = ckList&#xD;
        mParam.AsList.NewFromDataType(dtString, 'VALUELIST', pkUnknown).AsString := NxStringsToCkListStr(mList2);
        ShowDynForm('OYC0P3TDDY1ORIJO2SKTP2KZKG',msite.SiteContext, mParams, nil, true);
       finally
        mParams.free;
       end;
       end;

      end;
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
    med2.Date:=aDateFrom;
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
    med3.date:=aDateTo;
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