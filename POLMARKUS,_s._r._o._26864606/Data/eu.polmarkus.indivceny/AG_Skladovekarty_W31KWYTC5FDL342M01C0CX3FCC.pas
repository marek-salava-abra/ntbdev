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
    mAction.Caption := 'Indiv. ceny';
    mAction.Hint := 'Dialog pro individuální ceny';
    mAction.Category := 'tabList';
    mAction.OnExecute := @UpdatePrices;


end;

procedure UpdatePrices(Sender:TComponent);
var
 mSite:TSiteForm;
 mBO, mPrice:TNxCustomBusinessObject;
 mList:TStringList;
 i:Integer;
 mText:String;
begin
 mSite:=TComponent(sender).BusRollSite;
 mBO:=TBusRollSiteForm(mSite).CurrentObject;
 mList:=Tstringlist.Create;
 msite.BaseObjectSpace.SQLSelect(format('Select sp2.id, f.name, sp2.amount from storeprices sp left join storeprices2 sp2 on sp.id=sp2.parent_id left join firms f on f.pricelist_id=sp.pricelist_id where sp.storecard_id=''%s'' and not sp.pricelist_id=''1F00000101'' order by f.name',[mBO.OID]),mList);
 if mList.Count>0 then begin
 MyDialog(msite, mList,trunc((mlist.count-1)/10));

 for i:=0 to mList.Count-1 do begin
   mPrice:=mSite.BaseObjectSpace.CreateObject(Class_StorePriceRow);
   mprice.load(NxToken(mlist.strings[i],';'),nil);
   mprice.SetFieldValueAsFloat('Amount',StrToFloat(NxToken(mlist.strings[i],';')));
   mprice.save;
   mprice.Free


 end;
 end;
 NxShowSimpleMessage('hotovo',mSite);
end;

Function MyDialog(var asite:TSiteForm; var aList:TStringList; var aInt:Integer):boolean;

var
  mForm: TForm;
  mLab0, mLab1, mLab2, mLab3,mlab4, mLab5, mLab6, mLab7, mLab8, mLab9: TLabel;
  mEd0, mEd1, mEd2, mEd3, mEd4, mEd5, mEd6, mEd7, mEd8, mEd9: TNumEdit;
  mID0, mID1, mID2, mID3, mID4, mID5, mID6, mID7, mID8, mID9: String;
  mResult: integer;
  mButOK, mButCancel: TButton;
  mList, mList2:TStringList;
  i,j, k:Integer;
begin
  Result:=False;
  mList:=TStringList.create;
  mList2:=TStringList.create;
  for j:=0 to aList.count-1 do begin
    mlist.Add(aList.Strings[i])
  end;
  k:=aList.Count;
  for i:=0 to aInt do begin
  try
    mForm := TForm.Create(aSite);
    mid0:='';
    mid1:='';
    mid2:='';
    mid3:='';
    mid4:='';
    mid5:='';
    mid6:='';
    mid7:='';
    mid8:='';
    mid9:='';
    mForm.Caption := 'Indiv. ceny';
    mForm.FormStyle := fsStayOnTop;
    mForm.BorderStyle := bsDialog;
    mform.Position:=poScreenCenter;
    mForm.Width := 400;
    mForm.Height := 545;
    mForm.Scaled := False;
    if ((0+i*10)<k)  then begin
      mID0:=NxToken(aList.strings[0+i*10],';');
      mLab0 := TLabel.Create(mForm);
      mLab0.Left := 10;
      mLab0.Top := 12+(0*25);
      mLab0.Caption := NxSearchReplace(NxToken(aList.strings[0+i*10],';'),'"','',[srAll]);
      mLab0.Parent := mForm;

      mED0:=TNumEdit.create(mForm);
      mED0.Parent := mForm;
      med0.Left:=220;
      med0.top :=10+(0*25);
      med0.Value:=NxIBStrToFloat(NxToken(aList.strings[0+i*10],';'));



    end;
    if ((1+i*10)<k) then begin
      mID1:=NxToken(aList.strings[1+i*10],';');
      mLab1 := TLabel.Create(mForm);
      mLab1.Left := 10;
      mLab1.Top := 12+(1*25);
      mLab1.Caption := NxSearchReplace(NxToken(aList.strings[1+i*10],';'),'"','',[srAll]);
      mLab1.Parent := mForm;

      mED1:=TNumEdit.create(mForm);
      mED1.Parent := mForm;
      med1.Left:=220;
      med1.top :=10+(1*25);
      med1.Value:=NxIBStrToFloat(NxToken(aList.strings[1+i*10],';'));



    end;
    if ((2+i*10)<k) then begin
      //NxShowSimpleMessage(aList.strings[2+i*10],asite);
      mID2:=NxToken(aList.strings[2+i*10],';');
      mLab2 := TLabel.Create(mForm);
      mLab2.Left := 10;
      mLab2.Top := 12+(2*25);
      mLab2.Caption := NxSearchReplace(NxToken(aList.strings[2+i*10],';'),'"','',[srAll]);
      mLab2.Parent := mForm;

      mED2:=TNumEdit.create(mForm);
      mED2.Parent := mForm;
      med2.Left:=220;
      med2.top :=10+(2*25);
      med2.Value:=NxIBStrToFloat(NxToken(aList.strings[2+i*10],';'));



    end;
    if ((3+i*10)<k) then begin
      mID3:=NxToken(aList.strings[3+i*10],';');
      mLab3 := TLabel.Create(mForm);
      mLab3.Left := 10;
      mLab3.Top := 12+(3*25);
      mLab3.Caption := NxSearchReplace(NxToken(aList.strings[3+i*10],';'),'"','',[srAll]);
      mLab3.Parent := mForm;

      mED3:=TNumEdit.create(mForm);
      mED3.Parent := mForm;
      med3.Left:=220;
      med3.top :=10+(3*25);
      med3.Value:=NxIBStrToFloat(NxToken(aList.strings[3+i*10],';'));



    end;
    if ((4+i*10)<k) then begin
      mID4:=NxToken(aList.strings[4+i*10],';');
      mLab4 := TLabel.Create(mForm);
      mLab4.Left := 10;
      mLab4.Top := 12+(4*25);
      mLab4.Caption := NxSearchReplace(NxToken(aList.strings[4+i*10],';'),'"','',[srAll]);
      mLab4.Parent := mForm;

      mED4:=TNumEdit.create(mForm);
      mED4.Parent := mForm;
      med4.Left:=220;
      med4.top :=10+(4*25);
      med4.Value:=NxIBStrToFloat(NxToken(aList.strings[4+i*10],';'));



    end;
    if ((5+i*10)<k) then begin
      mID5:=NxToken(aList.strings[5+i*10],';');
      mLab5 := TLabel.Create(mForm);
      mLab5.Left := 10;
      mLab5.Top := 12+(5*25);
      mLab5.Caption := NxSearchReplace(NxToken(aList.strings[5+i*10],';'),'"','',[srAll]);
      mLab5.Parent := mForm;

      mED5:=TNumEdit.create(mForm);
      mED5.Parent := mForm;
      med5.Left:=220;
      med5.top :=10+(5*25);
      med5.Value:=NxIBStrToFloat(NxToken(aList.strings[5+i*10],';'));
    end;
    if ((6+i*10)<k) then begin
      mID6:=NxToken(aList.strings[6+i*10],';');
      mLab6 := TLabel.Create(mForm);
      mLab6.Left := 10;
      mLab6.Top := 12+(6*25);
      mLab6.Caption := NxSearchReplace(NxToken(aList.strings[6+i*10],';'),'"','',[srAll]);
      mLab6.Parent := mForm;

      mED6:=TNumEdit.create(mForm);
      mED6.Parent := mForm;
      med6.Left:=220;
      med6.top :=10+(6*25);
      med6.Value:=NxIBStrToFloat(NxToken(aList.strings[6+i*10],';'));
    end;
    if ((7+i*10)<k) then begin
      mID7:=NxToken(aList.strings[7+i*10],';');
      mLab7 := TLabel.Create(mForm);
      mLab7.Left := 10;
      mLab7.Top := 12+(7*25);
      mLab7.Caption := NxSearchReplace(NxToken(aList.strings[7+i*10],';'),'"','',[srAll]);
      mLab7.Parent := mForm;

      mED7:=TNumEdit.create(mForm);
      mED7.Parent := mForm;
      med7.Left:=220;
      med7.top :=10+(7*25);
      med7.Value:=NxIBStrToFloat(NxToken(aList.strings[7+i*10],';'));
    end;
    if ((8+i*10)<k) then begin
      mID8:=NxToken(aList.strings[8+i*10],';');
      mLab8 := TLabel.Create(mForm);
      mLab8.Left := 10;
      mLab8.Top := 12+(8*25);
      mLab8.Caption := NxSearchReplace(NxToken(aList.strings[8+i*10],';'),'"','',[srAll]);
      mLab8.Parent := mForm;

      mED8:=TNumEdit.create(mForm);
      mED8.Parent := mForm;
      med8.Left:=220;
      med8.top :=10+(8*25);
      med8.Value:=NxIBStrToFloat(NxToken(aList.strings[8+i*10],';'));
    end;
    if ((9+i*10)<k) then begin
      mID9:=NxToken(aList.strings[9+i*10],';');
      mLab9 := TLabel.Create(mForm);
      mLab9.Left := 10;
      mLab9.Top := 12+(9*25);
      mLab9.Caption := NxSearchReplace(NxToken(aList.strings[9+i*10],';'),'"','',[srAll]);
      mLab9.Parent := mForm;

      mED9:=TNumEdit.create(mForm);
      mED9.Parent := mForm;
      med9.Left:=220;
      med9.top :=10+(9*25);
      med9.Value:=NxIBStrToFloat(NxToken(aList.strings[9+i*10],';'));
    end;
    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 410;
    mButOk.Left := 152;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 410;
    mButCancel.Left := 220;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;
    mResult := mForm.Showmodal(asite);
    if mResult = 1 then begin
      if not(NxIsEmptyOID(mid0)) then mList2.Add(mid0+';'+FloatToStr(med0.Value));
      if not(NxIsEmptyOID(mid1)) then mList2.Add(mid1+';'+FloatToStr(med1.Value));
      if not(NxIsEmptyOID(mid2)) then mList2.Add(mid2+';'+FloatToStr(med2.Value));
      if not(NxIsEmptyOID(mid3)) then mList2.Add(mid3+';'+FloatToStr(med3.Value));
      if not(NxIsEmptyOID(mid4)) then mList2.Add(mid4+';'+FloatToStr(med4.Value));
      if not(NxIsEmptyOID(mid5)) then mList2.Add(mid5+';'+FloatToStr(med5.Value));
      if not(NxIsEmptyOID(mid6)) then mList2.Add(mid6+';'+FloatToStr(med6.Value));
      if not(NxIsEmptyOID(mid7)) then mList2.Add(mid7+';'+FloatToStr(med7.Value));
      if not(NxIsEmptyOID(mid8)) then mList2.Add(mid8+';'+FloatToStr(med8.Value));
      if not(NxIsEmptyOID(mid9)) then mList2.Add(mid9+';'+FloatToStr(med9.Value));
    end;
    mform.Free;
  finally

  end;
  end;
  aList.clear;
  for j:=0 to mList2.count-1 do begin
    aList.Add(mlist2.strings[j]);
  end;
end;

begin
end.