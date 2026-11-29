procedure InitSite_Hook(Self: TSiteForm);

var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  //mAction.Name := 'Import dokladu';
  mAction.Caption := '+ Nedostupnost, nepříto.';
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Category := 'tabList';
  mAction.Hint := 'Vygeneruje hromadně aktivity typu V od data do data pro vybranou roli';
  mAction.OnExecute := @CreateHoliday;
end;

Procedure CreateHoliday(Sender:TComponent);
var
 mSite:TSiteForm;
 mRole_ID:string;
 mDateFrom, mDateTo:Extended;
 mOS:TNxCustomObjectSpace;
 mResult:integer;
 mList:TStringList;
 mBO:TNxCustomBusinessObject;
 mDays,i,k:integer;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 mRole_ID:='';
 mDateFrom:=Date;
 mDateTo:=Date+1;
 k:=0;
 GetDataForHoliday(msite,mRole_ID,mDateFrom,mDateTo,mResult);
 if mResult=1 then begin
     mDays:=Trunc(mDateTo)-Trunc(mDateFrom);
     //NxShowSimpleMessage(IntToStr(mDays),mSite);
     for i:=0 to mDays do begin
      if not((DayOfWeek(mDateFrom+i)=1) or (DayOfWeek(mDateFrom+i)=7)) then begin
        mBO:=mos.CreateObject(Class_CRMActivity);
        mBO.New;
        mbo.Prefill;
        mbo.SetFieldValueAsString('ActivityArea_ID','1000000101');
        mbo.SetFieldValueAsString('ActivityType_ID','1000000101');
        mbo.SetFieldValueAsString('ActQueue_id','1700000101');
        mbo.SetFieldValueAsString('SolverRole_ID',mRole_ID);
        mbo.SetFieldValueAsDateTime('SheduledStart$DATE',trunc(mDateFrom)+i+(8/24));
        mbo.SetFieldValueAsDateTime('SheduledEnd$DATE',trunc(mDateFrom)+i+(16/24));
        mbo.save;
        mbo.free;
        k:=k+1;
      end;
  end;
  NxShowSimpleMessage('Vygeneroval jsem '+IntToStr(k)+' dovolených.',mSite);
 end;
end;




Function GetDataForHoliday(var ASite : TSiteform; var aRole_ID : string; var aDateFrom, aDateTo:Extended;var aResult:integer;):Boolean;
var
    mLabel1,mCbCCMaterialComposition, mCbCCDivision, mCBBOD, mCBVR: TLabel;
    mEd1, mEd2, mEd3, mEd4, mEd5, mEd6:TEdit;
    mNumEd:TNumEdit;
    mButOk, mButCancel : TButton;
    mResult : integer;
    mForm : TForm;
    mDed, mDed1:TDateEdit;
    mCbMaterialComposition, mCbDivision, mBODDQ, mVRDQ: TRollComboEdit;
    mAllowedBOD, mAllowedVR:TStringList;
    mParBOD, mParVR:String;
    {mAllowed:=TStringList.create;
    mSQL3 := 'select id from StoreCards where hidden=''N'' ';
    dSite.BaseObjectSpace.SQLSelect(mSQL3,mAllowed);
    mParam3:=mAllowed.DelimitedText;
    mCbMaterial.Parameters.Clear;
    mCbMaterial.Parameters.Add('_Allowed='+mParam3);}
begin
 if ASite <> nil then begin
    Result:=False;
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 510;
    mForm.Height:= 150;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Údaje pro dovolené:';


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Role:';
    mLabel1.Top := 12;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCbCCMaterialComposition:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCCMaterialComposition.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;              FIRMA
    mCbCCMaterialComposition.Left:= 236;
    mCbCCMaterialComposition.Top:= 12;
    mCbCCMaterialComposition.Width:= 255;

    mCbMaterialComposition:= TRollComboEdit.Create(mForm);
    mCbMaterialComposition.Parent:= mForm;

    mCbMaterialComposition.ClassID:= '0FKKTBSSQKB4B3RLYBSJFFAFUW';
    mCbMaterialComposition.Complete:= True;
    mCbMaterialComposition.Prefilling:= pmNone;
    mCbMaterialComposition.TextField:= 'ShortName';  // položka podle které se bude vyhledávat středisko
    mCbMaterialComposition.Top:= 10;
    mCbMaterialComposition.Left:= 110;
    mCbMaterialComposition.Width:= 108;
    mCbMaterialComposition.DataText:=aRole_ID;
    mCbMaterialComposition.ConnectedControl:= mCbCCMaterialComposition;
    mCbMaterialComposition.ConnectedControlField:= 'Name';



    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Datum od:';
    mLabel1.Top := 37;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mDed := TDateEdit.Create(mForm);
    mDed.Left := 110;
    mDed.Top := 35;
    mDed.Width := 80;
    mDed.Date := aDateFrom;
    mDed.Parent := mForm;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'do:';
    mLabel1.Top := 37;
    mLabel1.Left := 197;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mDed1 := TDateEdit.Create(mForm);
    mDed1.Left := 220;
    mDed1.Top := 35;
    mDed1.Width := 80;
    mDed1.Date := aDateTo;
    mDed1.Parent := mForm;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 75;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 75;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    //aresult:=mresult;
   // if mButCancel.OnC
    if mResult = 1 then
         aResult:=1;
         aRole_ID:=mCbMaterialComposition.DataText;
         aDateFrom:=mDed.Date;
         aDateTo:=mDed1.Date;
         Result:=true;
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;
  end;
end;


begin
end.