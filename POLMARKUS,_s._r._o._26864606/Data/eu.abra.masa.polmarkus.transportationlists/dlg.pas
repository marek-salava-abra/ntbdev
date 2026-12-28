Function GetDataForTransportation (var ASite : TSiteform; var aResult:integer; var aDriver_ID, aCar_ID, aTrasa:string; var aDate:Extended; var aJourney_ID:string;):Boolean;
var
    mLabel, mCbCCDriver, mCbCCCar, mCbCCWorkplace, mCbCCJourney: TLabel;
    mNumEd, mTACEd, mTBCEd:TNumEdit;
    mButOk, mButCancel : TButton;
    mResult, mCount : integer;
    mForm : TForm;
    mCbDriver, mCbCar, mCbJourney: TRollComboEdit;
    mCBTACunit, mCBTBCunit:TComboBox;
    mUnits:TStringList;
    mBEd01, mBEd02:TCheckBox;
    mDateEd:TDateEdit;
    mED:TEdit;
 begin
 if ASite <> nil then begin
    //mOS:=ASite.BaseObjectSpace;
    Result:=False;
    mCount:=0;
    mForm:= TForm.Create(ASite);
    mForm.Width:= 510;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Údaje pro nový transportní list:';
    mForm.OnCloseQuery:= @OnFormCloseAction;


    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Datum rozvozu:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mDateEd := TDateEdit.Create(mForm);
    mDateEd.Left := 140;
    mDateEd.Top := (mCount*25)+10;
    mDateEd.Width := 80;
    mDateEd.Date := aDate;
    mDateEd.Parent := mForm;

    mCount:= mCount+1;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Řidič:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCCDriver:= TLabel.Create(mForm);
    mCbCCDriver.Parent:= mForm;
    mCbCCDriver.Left:= 236;
    mCbCCDriver.Top:= (mCount*25)+12;
    mCbCCDriver.Width:= 255;

    mCbDriver:= TRollComboEdit.Create(mForm);
    mCbDriver.Parent:= mForm;
    mCbDriver.ClassID:= Roll_URTLDrivers;
    mCbDriver.Complete:= True;
    mCbDriver.Prefilling:= pmNone;
    mCbDriver.TextField:= 'Code';  // položka podle které se bude vyhledávat TPOperation_ID
    mCbDriver.Top:= (mCount*25)+10;
    mCbDriver.Left:= 140;
    mCbDriver.Width:= 80;
    mCbDriver.ConnectedControl:= mCbCCDriver;
    mCbDriver.ConnectedControlField:= 'Name';

    mCount:= mCount+1;


    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Auto:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCCCar:= TLabel.Create(mForm);
    mCbCCCar.Parent:= mForm;
    mCbCCCar.Left:= 236;
    mCbCCCar.Top:= (mCount*25)+12;
    mCbCCCar.Width:= 255;

    mCbCar:= TRollComboEdit.Create(mForm);
    mCbCar.Parent:= mForm;
    mCbCar.ClassID:= Roll_URTLCars;
    mCbCar.Complete:= True;
    mCbCar.Prefilling:= pmNone;
    mCbCar.TextField:= 'Code';  // položka podle které se bude vyhledávat TPOperation_ID
    mCbCar.Top:= (mCount*25)+10;
    mCbCar.Left:= 140;
    mCbCar.Width:= 80;
    mCbCar.ConnectedControl:= mCbCCCar;
    mCbCar.ConnectedControlField:= 'Name';

    mCount:= mCount+1;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Trasa:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mEd := TEdit.Create(mForm);
    mEd.Left := 140;
    mEd.Top := (mCount*25)+10;
    mEd.Width := 380;
    mEd.Text := '';
    mEd.Parent := mForm;


    mCount:= mCount+1;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Trasa:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCCJourney:= TLabel.Create(mForm);
    mCbCCJourney.Parent:= mForm;
    mCbCCJourney.Left:= 236;
    mCbCCJourney.Top:= (mCount*25)+12;
    mCbCCJourney.Width:= 255;

    mCbJourney:= TRollComboEdit.Create(mForm);
    mCbJourney.Parent:= mForm;
    mCbJourney.ClassID:= Roll_URTLJourneys;
    mCbJourney.Complete:= True;
    mCbJourney.Prefilling:= pmNone;
    mCbJourney.TextField:= 'Code';  // položka podle které se bude vyhledávat TPOperation_ID
    mCbJourney.Top:= (mCount*25)+10;
    mCbJourney.Left:= 140;
    mCbJourney.Width:= 80;
    mCbJourney.ConnectedControl:= mCbCCJourney;
    mCbJourney.ConnectedControlField:= 'Name';

    mCount:= mCount+1;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Default := True;
    mButOk.Top := (mCount*25)+20;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := (mCount*25)+20;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;
    mForm.Height:= (mCount*25)+95;

    mResult := mForm.ShowModal(ASite);
    if mResult = 1 then begin
         aResult:=1;
         aDate:=mDateEd.date;
         aDriver_ID:=mCbDriver.DataText;
         aCar_ID:=mCbCar.DataText;
         aTrasa:=mED.Text;
         aJourney_ID:=mCbJourney.DataText;
         Result:=True;
     end;
    mForm.free;
  end;
end;

Function GetDataForAddTransportation(var ASite : TSiteform; var aResult:integer; var aTransportationList_ID:String):Boolean;
var
    mLabel, mCbCCTransportationList, mCbCCCar, mCbCCWorkplace, mCbCCSalaryClass: TLabel;
    mNumEd, mTACEd, mTBCEd:TNumEdit;
    mButOk, mButCancel : TButton;
    mResult, mCount : integer;
    mForm : TForm;
    mCbTransportationList, mCbCar, mCbSalaryClass: TRollComboEdit;
    mCBTACunit, mCBTBCunit:TComboBox;
    mUnits:TStringList;
    mBEd01, mBEd02:TCheckBox;
    mDateEd:TDateEdit;
 begin
 if ASite <> nil then begin
    //mOS:=ASite.BaseObjectSpace;
    Result:=False;
    mCount:=0;
    mForm:= TForm.Create(ASite);
    mForm.Width:= 510;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Vyberte převozní list:';
    mForm.OnCloseQuery:= @OnFormCloseAction;


    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Převozní list:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCCTransportationList:= TLabel.Create(mForm);
    mCbCCTransportationList.Parent:= mForm;
    mCbCCTransportationList.Left:= 236;
    mCbCCTransportationList.Top:= (mCount*25)+12;
    mCbCCTransportationList.Width:= 255;

    mCbTransportationList:= TRollComboEdit.Create(mForm);
    mCbTransportationList.Parent:= mForm;
    mCbTransportationList.ClassID:= Roll_UserRollTransportationLists;
    mCbTransportationList.Complete:= True;
    mCbTransportationList.Prefilling:= pmNone;
    mCbTransportationList.TextField:= 'Code';  // položka podle které se bude vyhledávat TPOperation_ID
    mCbTransportationList.Top:= (mCount*25)+10;
    mCbTransportationList.Left:= 140;
    mCbTransportationList.Width:= 80;
    mCbTransportationList.ConnectedControl:= mCbCCTransportationList;
    mCbTransportationList.ConnectedControlField:= 'Name';

    mCount:= mCount+1;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Default := True;
    mButOk.Top := (mCount*25)+20;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := (mCount*25)+20;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;
    mForm.Height:= (mCount*25)+95;

    mResult := mForm.ShowModal(ASite);
    if mResult = 1 then begin
         aResult:=1;
         aTransportationList_ID:=mCbTransportationList.DataText;
         Result:=True;
     end;
    mForm.free;
  end;
end;

Function GetDataForReturn(var ASite : TSiteform; var aResult:integer; var aStart,aEnd:extended;var aDescription:String):Boolean;
var
    mLabel, mCbCCTransportationList, mCbCCCar, mCbCCWorkplace, mCbCCSalaryClass: TLabel;
    mNumEd, mNumEd1, mTBCEd:TNumEdit;
    mButOk, mButCancel : TButton;
    mResult, mCount : integer;
    mForm : TForm;
    mCbTransportationList, mCbCar, mCbSalaryClass: TRollComboEdit;
    mCBTACunit, mCBTBCunit:TComboBox;
    mUnits:TStringList;
    mBEd01, mBEd02:TCheckBox;
    mDateEd:TDateEdit;
 begin
 if ASite <> nil then begin
    //mOS:=ASite.BaseObjectSpace;
    Result:=False;
    mCount:=0;
    mForm:= TForm.Create(ASite);
    mForm.Width:= 510;
    mForm.Position:=poScreenCenter;
    mForm.Caption := aDescription;
    mForm.OnCloseQuery:= @OnFormCloseAction;


    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Počáteční stav:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mNumEd := TNumEdit.Create(mForm);
    mNumEd.Left := 140;
    mNumEd.Top := (mCount*25)+10;
    mNumEd.Width := 80;
    mNumEd.Value := aStart;
    mNumEd.DecimalPlaces := 0;
    mNumEd.Parent := mForm;

    mCount:= mCount+1;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Koncový stav:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mNumEd1 := TNumEdit.Create(mForm);
    mNumEd1.Left := 140;
    mNumEd1.Top := (mCount*25)+10;
    mNumEd1.Width := 80;
    mNumEd1.Value := aEnd;
    mNumEd1.DecimalPlaces := 0;
    mNumEd1.Parent := mForm;

    mCount:= mCount+1;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Default := True;
    mButOk.Top := (mCount*25)+20;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := (mCount*25)+20;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;
    mForm.Height:= (mCount*25)+95;

    mResult := mForm.ShowModal(ASite);
    if mResult = 1 then begin
         aResult:=1;
         aStart:=mNumEd.Value;
         aEnd:=mNumEd1.Value;
         Result:=True;
     end;
    mForm.free;
  end;
end;

procedure OnFormCloseAction(Sender: TObject; var Action: TCloseAction);
begin
  if Action = caHide then TForm(Sender).ModalResult := mrCancel;
end;

function GetDynSource (AOS : TNxCustomObjectSpace; AValue : string) : String;

const
  cSQL = 'SELECT DataSource FROM Reports WHERE ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [ AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

Function NextBusinessDay(var aOS:TNxCustomObjectSpace; var aDate:Extended):Extended;
var
 mISholiday:Boolean;
 i:Integer;
 mDate:Extended;
begin
   mDate:=0;
   for i:=1 to 7 do begin
     if not((DayOfWeek(aDate+i)=7) or (DayOfWeek(aDate+i)=1)) then begin
         mISHoliday:=NxEvalParametersExprAsBooleanDef(aOS,nil,'NxDayIsHoliday('+NxFloatToIBStr(aDate+i)+'.0)',false);
         if not(mISHoliday) then begin
           if mDate=0 then mDate:=aDate+i;
         end;
     end;
   end;
   Result:=mDate;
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
  mForm.Caption := 'Výběr dokladu';

  mLbl := TLabel.Create(mForm);
  mLbl.Caption := 'Doklad:';
  mLbl.Left := 10;
  mLbl.Top := 10;
  mLbl.Name := 'lblDocNumber';
  mForm.InsertControl(mLbl);

  mBarCodeEdt := TEdit.Create(mForm);
  mBarCodeEdt.Left := 90;
  mBarCodeEdt.Top := 8;
  mBarCodeEdt.Width := mForm.Width - mBarCodeEdt.Left - 22; //140;
  mBarCodeEdt.Name := 'edtDocNumber';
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

begin
end.