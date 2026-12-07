Function GetDates(var ASite : TSiteform; var aDateFrom, aDateTo:Extended):Boolean;
var
    mLabel: TLabel;
    mAllowed:TStringList;
    mButOk, mButCancel : TButton;
    mResult, mCount : integer;
    mForm : TForm;
    mDate1, mDate2:TDateEdit;
 begin
 if ASite <> nil then begin
    mAllowed:=TStringList.Create;
    //ASite.BaseObjectSpace.SQLSelect('Select id from defrolldata where clsid='+QuotedStr(Class_BO_EmailTemplates)+' and X_TemplateType='+IntToStr(aType),mAllowed);
    Result:=False;
    mCount:=0;
    mForm:= TForm.Create(ASite);
    mForm.Width:= 310;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Zadejte data';
    mForm.OnCloseQuery:= @OnFormCloseAction;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Datum od:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mDate1:=TDateEdit.Create(mForm);
    mDate1.Parent:=mForm;
    mDate1.Left:=120;
    mDate1.Top:= (mCount*25)+12;
    mDate1.Width:=80;
    mdate1.Date:=aDateFrom;

    mCount:= mCount+1;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Datum do:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mDate2:=TDateEdit.Create(mForm);
    mDate2.Parent:=mForm;
    mDate2.Left:=120;
    mDate2.Top:= (mCount*25)+12;
    mDate2.Width:=80;
    mdate2.Date:=aDateTo;



    mCount:= mCount+1;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Default:= true;
    mButOk.Caption := 'OK';
    mButOk.Top := (mCount*25)+20;
    mButOk.Left := 122;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := (mCount*25)+20;
    mButCancel.Left := 190;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;
    mForm.Height:= (mCount*25)+95;

    mResult := mForm.ShowModal(ASite);
    if mResult = 1 then begin
         aDateFrom:=mDate1.Date;
         aDateTo:=mdate2.Date;
         Result:=True;
     end;
    mForm.free;
  end;
end;

function GetBODName(var AOS:TNxCustomObjectSpace; var aID:string):string;
var
 mBO:TNxCustomBusinessObject;
begin
 Result:='';
 try
   mBO:=AOS.CreateObject(Class_BillOfDelivery);
   mBO.Load(aID,nil);
   Result:=mbo.DisplayName;
   mbo.free;
 Except

 end;
end;

procedure OnFormCloseAction(Sender: TObject; var Action: TCloseAction);
begin
  if Action = caHide then TForm(Sender).ModalResult := mrCancel;
end;

begin
end.