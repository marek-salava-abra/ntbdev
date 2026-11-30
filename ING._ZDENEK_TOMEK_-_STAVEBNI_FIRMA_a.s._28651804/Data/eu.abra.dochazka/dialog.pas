const
 cHourFrom=(7/24);   // 7 hodin ráno
 //cLunchPauseFrom=0.5208334;
 cLunchPauseFrom=(13/24);
 cLunchPauseTo=0.5625;
 cLunchPauseFrom2=(12/24);
 cLunchPauseTo2=(12.5/24);
 cSpare=0.0000000001;
Var
 mCbWLWorker:TRollComboEdit;
 dSite:TSiteForm;
 mTimeEdit:TTimeEdit;
 mDateEdit:TDateEdit;

Procedure SetStart(sender:TRollComboEdit);
var
 mList:TStringList;
begin
 mList:=TStringList.Create;
 dsite.BaseObjectSpace.SQLSelect(format('select max(enddate$date) from wlworklogs where worker_id=''%s'' and begindate$date>=%s and enddate$date<=%s ',[mCbWLWorker.DataText,inttostr(trunc(mDateEdit.Date)),inttostr(trunc(mDateEdit.Date))]),mList);
   if StrTofloat(mlist.strings[0])>0 then mTimeEdit.Time:=StrToFloat(mlist.strings[0])-Trunc(mDateEdit.Date) else mTimeEdit.time:=cHourFrom;

end;

Procedure SetStart2(sender:TDateEdit);
var
 mList:TStringList;
begin
 mList:=TStringList.Create;
 dsite.BaseObjectSpace.SQLSelect(format('select max(enddate$date) from wlworklogs where worker_id=''%s'' and begindate$date>=%s and enddate$date<=%s ',[mCbWLWorker.DataText,inttostr(trunc(mDateEdit.Date)),inttostr(1+trunc(mDateEdit.Date))]),mList);
  //NxShowSimpleMessage(mlist.strings[0]+#13#10+FloatToStr(StrToFloat(mlist.strings[0])-Trunc(mDateEdit.Date))+#13#10+format('select max(enddate$date) from wlworklogs where worker_id=''%s'' and begindate$date>%s and enddate$date<=%s ',[mCbWLWorker.DataText,inttostr(trunc(mDateEdit.Date)),inttostr(trunc(mDateEdit.Date))]),dsite);

   if StrTofloat(mlist.strings[0])>0 then mTimeEdit.Time:=StrToFloat(mlist.strings[0])-Trunc(mDateEdit.Date) else mTimeEdit.Time:=cHourFrom;
end;

Procedure CheckTime(Sender:TTimeEdit);
var
 mList, mList2:TStringList;
begin
 mList:=TStringList.Create;
 dsite.BaseObjectSpace.SQLSelect(format('Select id from wlworklogs where worker_ID=''%s'' and begindate$date<=%s and enddate$date>%s ', [mCbWLWorker.DataText,NxSearchReplace(FloatToStr(mDateEdit.Date+mTimeEdit.time),',','.',[srAll]),NxSearchReplace(FloatToStr(mDateEdit.Date+mTimeEdit.time+cSpare),',','.',[srAll])]),mList);
 //NxShowSimpleMessage(format('Select id from wlworklogs where worker_ID=''%s'' and begindate$date<=%s and enddate$date>%s ', [mCbWLWorker.DataText,NxSearchReplace(FloatToStr(mDateEdit.Date+mTimeEdit.time),',','.',[srAll]),NxSearchReplace(FloatToStr(mDateEdit.Date+mTimeEdit.time),',','.',[srAll])]),dSite);
 if mlist.Count>0 then begin
   NxShowSimpleMessage('Pozor na kolizi, zadáváte duplicitní vstup.'+#13#10+'Opravím start...', dSite);
   mList2:=TStringList.Create;
   dsite.BaseObjectSpace.SQLSelect(format('select max(enddate$date) from wlworklogs where worker_id=''%s'' and begindate$date>=%s and enddate$date<=%s ',[mCbWLWorker.DataText,inttostr(trunc(mDateEdit.Date)),inttostr(1+trunc(mDateEdit.Date))]),mList2);
   if StrTofloat(mlist2.strings[0])>0 then mTimeEdit.Time:=StrToFloat(mlist2.strings[0])-Trunc(mDateEdit.Date) else mTimeEdit.time:=cHourFrom;
   end;
end;


Function GetWLWorkLogData(var aSite:TSiteForm; var aWLWorker_ID, aDivision_ID, aBusOrder_ID:string; var mDate,mHourFrom, mHours:extended; var aEntryType_ID, aNote, aParent_ID:string):boolean;
var
 mCbBusOrder, mCbDivision, mCbEntryType:TRollComboEdit;
 mForm: TForm;
 mButOk, mButCancel : TButton;
 mResult:Integer;
 mCbCcBusOrder, mCbCcDivision, mCbCcWlWorker, mCbCcEntryType:TLabel;
 mLabel1:TLabel;
 mEd:TEdit;
 mNumEd:TNumEdit;
 mAllowed, mAllowed2:TstringList;
 mParam, mParam2:string;
begin
  Result:=False;
  if ASite <> nil then begin
    dSite:=asite;
    mForm:= TForm.Create(ASite);
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 600;
    mForm.Height:= 315;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Zadejte údaje pro docházku';



    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Pracovník:';
    mLabel1.Top := 10;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCbCcWlWorker:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCcWlWorker.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;              FIRMA
    mCbCcWlWorker.Left:= 236;
    mCbCcWlWorker.Top:= 12;
    mCbCcWlWorker.Width:= 255;

    mCbWlWorker:= TRollComboEdit.Create(mForm);
    mCbWlWorker.Parent:= mForm;

    mCbWlWorker.ClassID:= 'V2GUFQAVRLROZ4WSEARHYT42OS';
    mCbWlWorker.Complete:= True;
    mCbWlWorker.Prefilling:= pmNone;
    mCbWlWorker.TextField:= 'PersonName';  // položka podle které se bude vyhledávat středisko
    mCbWlWorker.Top:= 10;
    mCbWlWorker.Left:= 125;
    mCbWlWorker.Width:= 108;
    mCbWlWorker.DataText:=aWLWorker_ID;
    if not(NxIsEmptyOID(aWLWorker_ID)) then begin
     mAllowed:=Tstringlist.create;
     if (NxIsEmptyOID(aParent_ID)) then
     aSite.BaseObjectSpace.SQLSelect(format('select id from wlworkeRS where ID=''%s'' or Superior_id=''%s'' ',[aWLWorker_ID,aWLWorker_ID]),mAllowed) else
     mAllowed.Add(aWLWorker_ID);
     if mAllowed.count>0 then begin
      mParam:=mAllowed.DelimitedText;
      mCbWlWorker.Parameters.Clear;
      mCbWlWorker.Parameters.Add('_Allowed='+mParam);
     end;
    end;
    mCbWLWorker.OnExit:=@SetStart;
    mCbWlWorker.ConnectedControl:= mCbCcWlWorker;
    mCbWlWorker.ConnectedControlField:= 'PersonName';


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Zakázka:';
    mLabel1.Top := 35;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCbCcBusOrder:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCcBusOrder.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;              FIRMA
    mCbCcBusOrder.Left:= 236;
    mCbCcBusOrder.Top:= 37;
    mCbCcBusOrder.Width:= 255;

    mCbBusOrder:= TRollComboEdit.Create(mForm);
    mCbBusOrder.Parent:= mForm;

    mCbBusOrder.ClassID:= '03OXHKRF4VD13ACL03KIU0CLP4';
    mCbBusOrder.Complete:= True;
    mCbBusOrder.Prefilling:= pmNone;
    mCbBusOrder.TextField:= 'Code';  // položka podle které se bude vyhledávat středisko
    mCbBusOrder.Top:= 35;
    mCbBusOrder.Left:= 125;
    mCbBusOrder.Width:= 108;
    mCbBusOrder.DataText:=aBusOrder_ID;
    {mAllowed2:=TStringList.create;
    aSite.BaseObjectSpace.SQLSelect('select id from busorders where code like '+Quotedstr('_____-_')+' or code like '+Quotedstr('______-_')+' or code like '+Quotedstr('______-__')+' or code like '+Quotedstr('______INT'),mAllowed2);
    if mAllowed2.count>0 then begin
      mParam2:=mAllowed2.DelimitedText;
      mCbBusOrder.Parameters.Clear;
      mCbBusOrder.Parameters.Add('_Allowed='+mParam2);
    end; }
    mCbBusOrder.ConnectedControl:= mCbCcBusOrder;
    mCbBusOrder.ConnectedControlField:= 'Name';


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Středisko:';
    mLabel1.Top := 60;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCbCcDivision:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCcDivision.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;              FIRMA
    mCbCcDivision.Left:= 236;
    mCbCcDivision.Top:= 62;
    mCbCcDivision.Width:= 255;

    mCbDivision:= TRollComboEdit.Create(mForm);
    mCbDivision.Parent:= mForm;

    mCbDivision.ClassID:= 'OA5JMX4J2FD135CH000ILPWJF4';
    mCbDivision.Complete:= True;
    mCbDivision.Prefilling:= pmNone;
    mCbDivision.TextField:= 'Code';  // položka podle které se bude vyhledávat středisko
    mCbDivision.Top:= 60;
    mCbDivision.Left:= 125;
    mCbDivision.Width:= 108;
    mCbDivision.DataText:=aDivision_ID;
    mCbDivision.ConnectedControl:= mCbCcDivision;
    mCbDivision.ConnectedControlField:= 'Name';

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Druh:';
    mLabel1.Top := 85;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCbCcEntryType:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCcEntryType.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;              FIRMA
    mCbCcEntryType.Left:= 236;
    mCbCcEntryType.Top:= 87;
    mCbCcEntryType.Width:= 255;

    mCbEntryType:= TRollComboEdit.Create(mForm);
    mCbEntryType.Parent:= mForm;

    mCbEntryType.ClassID:= 'VZQWDLOJLM04PAQUSYEUZOXBTG';
    mCbEntryType.Complete:= True;
    mCbEntryType.Prefilling:= pmNone;
    mCbEntryType.TextField:= 'Code';  // položka podle které se bude vyhledávat středisko
    mCbEntryType.Top:= 85;
    mCbEntryType.Left:= 125;
    mCbEntryType.Width:= 108;
    mCbEntryType.DataText:=aEntryType_ID;
    mCbEntryType.ConnectedControl:= mCbCcEntryType;
    mCbEntryType.ConnectedControlField:= 'Name';

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Datum:';
    mLabel1.Top := 110;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mDateEdit := TDateEdit.Create(mForm);
    mDateEdit.Left := 125;
    mDateEdit.Top := 111;
    mDateEdit.Width := 80;
    mDateEdit.Date := date;
    mDateEdit.OnExit := @SetStart2;
    mDateEdit.Parent := mForm;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Hodina od:';
    mLabel1.Top := 135;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mTimeEdit := TTimeEdit.Create(mForm);
    mTimeEdit.Left := 125;
    mTimeEdit.Top := 135;
    mTimeEdit.Width := 80;
    mTimeEdit.Time := mHourFrom;
    mTimeEdit.OnExit := @CheckTime;
    mTimeEdit.Parent := mForm;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Hodin:';
    mLabel1.Top := 160;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mNumEd := TNumEdit.Create(mForm);
    mNumEd.Left := 125;
    mNumEd.Top := 160;
    mNumEd.Width := 80;
    mNumed.DecimalPlaces:=2;
    mNumEd.Value := mHours;
    mNumEd.Parent := mForm;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Popis:';
    mLabel1.Top := 185;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mEd := TEdit.Create(mForm);
    mEd.Left := 125;
    mEd.Top := 185;
    mEd.Width := 400;
    mEd.Text := aNote;
    mEd.Parent := mForm;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 230;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 230;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    if mResult = 1 then begin
        aWLWorker_ID:=mCbWlWorker.DataText;
        aDivision_ID:=mCbDivision.DataText;
        aBusOrder_ID:=mCbBusOrder.DataText;
        mDate:=mDateEdit.Date;
        mHourFrom:=mTimeEdit.Time;
        mHours:=mNumEd.Value;
        aEntryType_ID:=mCbEntryType.datatext;
        aNote:=mEd.Text;

        Result:=true;
    end;

  end;
end;

Function GetcorrectData(var aSite:TSiteForm; var aDivision_ID, aBusOrder_ID:string; var aResult:integer):boolean;
var
 mCbBusOrder, mCbDivision, mCbEntryType:TRollComboEdit;
 mForm: TForm;
 mButOk, mButCancel : TButton;
 mResult:Integer;
 mCbCcBusOrder, mCbCcDivision, mCbCcWlWorker, mCbCcEntryType:TLabel;
 mLabel1:TLabel;
 mEd:TEdit;
 mNumEd:TNumEdit;
 mAllowed:TstringList;
 mParam:string;
begin
  Result:=False;
  if ASite <> nil then begin
    dSite:=asite;
    mForm:= TForm.Create(ASite);
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 600;
    mForm.Height:= 315;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Zadejte údaje pro opravu';



    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Zakázka:';
    mLabel1.Top := 10;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCbCcBusOrder:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCcBusOrder.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;              FIRMA
    mCbCcBusOrder.Left:= 236;
    mCbCcBusOrder.Top:= 12;
    mCbCcBusOrder.Width:= 255;

    mCbBusOrder:= TRollComboEdit.Create(mForm);
    mCbBusOrder.Parent:= mForm;

    mCbBusOrder.ClassID:= '03OXHKRF4VD13ACL03KIU0CLP4';
    mCbBusOrder.Complete:= True;
    mCbBusOrder.Prefilling:= pmNone;
    mCbBusOrder.TextField:= 'Code';  // položka podle které se bude vyhledávat středisko
    mCbBusOrder.Top:= 10;
    mCbBusOrder.Left:= 125;
    mCbBusOrder.Width:= 108;
    mCbBusOrder.DataText:=aBusOrder_ID;
    mCbBusOrder.ConnectedControl:= mCbCcBusOrder;
    mCbBusOrder.ConnectedControlField:= 'Name';


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Středisko:';
    mLabel1.Top := 35;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCbCcDivision:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCcDivision.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;              FIRMA
    mCbCcDivision.Left:= 236;
    mCbCcDivision.Top:= 37;
    mCbCcDivision.Width:= 255;

    mCbDivision:= TRollComboEdit.Create(mForm);
    mCbDivision.Parent:= mForm;

    mCbDivision.ClassID:= 'OA5JMX4J2FD135CH000ILPWJF4';
    mCbDivision.Complete:= True;
    mCbDivision.Prefilling:= pmNone;
    mCbDivision.TextField:= 'Code';  // položka podle které se bude vyhledávat středisko
    mCbDivision.Top:= 35;
    mCbDivision.Left:= 125;
    mCbDivision.Width:= 108;
    mCbDivision.DataText:=aDivision_ID;
    mCbDivision.ConnectedControl:= mCbCcDivision;
    mCbDivision.ConnectedControlField:= 'Name';


    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 105;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 105;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    aResult:=mResult;
    if mResult = 1 then begin
        aDivision_ID:=mCbDivision.DataText;
        aBusOrder_ID:=mCbBusOrder.DataText;
        Result:=true;
    end;

  end;
end;

begin
end.