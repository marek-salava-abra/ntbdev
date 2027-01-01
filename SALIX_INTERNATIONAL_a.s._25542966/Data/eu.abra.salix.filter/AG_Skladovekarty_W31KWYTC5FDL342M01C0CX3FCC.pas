var
 mEd1, mEd2, mEd3, mEd4, mEd5, mEd6,:TNumEdit;


procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption:= 'Filtr';
  mAction.ShortCut:=TextToShortCut('Ctrl+w');
  mAction.Hint := 'Filtruje karty dle rozměrů';
  mAction.Category := 'tabList';
  mAction.OnExecute:= @CreateFilter;
end;

procedure CreateFilter(Sender:TComponent);
var
 mSite:TSiteForm;
 mD1, mD2, mD3, mD4, mD5, mD6:Extended;
 mOS:TNxCustomObjectSpace;
 mList:TStringList;
 mIds:String;
 i:Integer;
begin
  mD1:=0;
  mD2:=0;
  mD3:=0;
  mD4:=0;
  mD5:=0;
  mD6:=0;
  mSite:=TComponent(sender).BusRollSite;
  mList:=TstringList.Create;
  mids:='';
  mOS:=mSite.BaseObjectSpace;
  if DialogForFilter(mSite,mD1, mD2, mD3, mD4, mD5, mD6) then begin
    if ((mD1+md2)>0) and ((md3+md4+md5+md6)=0) then
    mos.SQLSelect(format('select FIRST 1499 id from storecards where ((X_R1>=%s and x_R1<=%s)) and (Hidden = ''N'')',[NxSearchReplace(FloatToStr(md1),',','.',[srAll]),
    NxSearchReplace(floattostr(md2),',','.',[srall])]),mList);
    if ((mD3+md4)>0) and ((md1+md2+md5+md6)=0) then
    mos.SQLSelect(format('select FIRST 1499 id from storecards where (X_R2>=%s and x_R2<=%s) and (Hidden = ''N'')',[NxSearchReplace(FloatToStr(md3),',','.',[srAll]),
    NxSearchReplace(floattostr(md4),',','.',[srall])]),mList);
    if ((mD5+md6)>0) and ((md1+md2+md3+md4)=0) then
    mos.SQLSelect(format('select FIRST 1499 id from storecards where (X_R3>=%s and x_R3<=%s) and (Hidden = ''N'')',[NxSearchReplace(FloatToStr(md5),',','.',[srAll]),
    NxSearchReplace(floattostr(md6),',','.',[srall])]),mList);
    if ((md1+md2)>0) and ((mD3+md4)>0) and ((md5+md6)=0) then
    mos.SQLSelect(format('select FIRST 1499 id from storecards where (X_R1>=%s and x_R1<=%s) and (X_R2>=%s and x_R2<=%s) and (Hidden = ''N'')',[NxSearchReplace(FloatToStr(md1),',','.',[srAll]),
    NxSearchReplace(floattostr(md2),',','.',[srall]),NxSearchReplace(FloatToStr(md3),',','.',[srAll]),
    NxSearchReplace(floattostr(md4),',','.',[srall])]),mList);
    if ((md1+md2)>0) and ((mD5+md6)>0) and ((md3+md4)=0) then
    mos.SQLSelect(format('select FIRST 1499 id from storecards where (X_R1>=%s and x_R1<=%s) and (X_R3>=%s and x_R3<=%s) and (Hidden = ''N'')',[NxSearchReplace(FloatToStr(md1),',','.',[srAll]),
    NxSearchReplace(floattostr(md2),',','.',[srall]),NxSearchReplace(FloatToStr(md5),',','.',[srAll]),
    NxSearchReplace(floattostr(md6),',','.',[srall])]),mList);
    if ((md3+md4)>0) and ((mD5+md6)>0) and ((md1+md2)=0) then
    mos.SQLSelect(format('select FIRST 1499 id from storecards where (X_R2>=%s and x_R2<=%s) and (X_R3>=%s and x_R3<=%s) and (Hidden = ''N'')',[NxSearchReplace(FloatToStr(md3),',','.',[srAll]),
    NxSearchReplace(floattostr(md4),',','.',[srall]),NxSearchReplace(FloatToStr(md5),',','.',[srAll]),
    NxSearchReplace(floattostr(md6),',','.',[srall])]),mList);
    if ((md3+md4)>0) and ((mD5+md6)>0) and ((md1+md2)>0) then
    mos.SQLSelect(format('select FIRST 1499 id from storecards where (X_R1>=%s and x_R1<=%s) and (X_R2>=%s and x_R2<=%s) and (X_R3>=%s and x_R3<=%s) and (Hidden = ''N'')',[NxSearchReplace(FloatToStr(md1),',','.',[srAll]),
    NxSearchReplace(floattostr(md2),',','.',[srall]),NxSearchReplace(FloatToStr(md3),',','.',[srAll]),
    NxSearchReplace(floattostr(md4),',','.',[srall]),NxSearchReplace(FloatToStr(md5),',','.',[srAll]),
    NxSearchReplace(floattostr(md6),',','.',[srall])]),mList);
    if mList.Count = 1499 then ShowMessage('Výběr zahrnuje příliš mnoho položek, bude proto zobrazeno pouze 1499 skladových karet');
    if mList.count>0 then begin
      for i := 0 to mList.Count - 1 do begin
          mIDs := mIDs + QuotedStr(mlist.strings[i]);
          if i < mlist.Count - 1 then
            mIDs := mIDs + ',';
        end;

    NxShowSite('W31KWYTC5FDL342M01C0CX3FCC', msite.SiteContext, nil,nil, 0,False, 'FilterByUserDynSQLCondition;A.ID IN (' + mIDs+ ')');

   end;
   mlist.clear;
  end;
end;

Procedure Change1(sender:TNumEdit);

   begin
     mEd2.value:=med1.value;
   end;

Procedure Change2(sender:TNumEdit);

   begin
     mEd4.value:=med3.value;
   end;

Procedure Change3(sender:TNumEdit);

   begin
     mEd6.value:=med5.value;
   end;

function DialogForFilter(var ASite:TSiteForm;var mNum1, mNum2, mNum3, mNum4, mNum5, mNum6:Extended):Boolean;
var
 mForm:TForm;
 mButOk, mButCancel : TButton;
 mLabel:TLabel;
 mResult:Integer;
begin

    Result:=False;
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Width:= 410;
    mForm.Height:= 255;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Filtr';

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Vnitřní průměr:';
    mLabel.Top := 10;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'od:';
    mLabel.Top := 35;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;


    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'do:';
    mLabel.Top := 35;
    mLabel.Left := 157;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Vnější průměr:';
    mLabel.Top := 60;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'od:';
    mLabel.Top := 85;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;


    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'do:';
    mLabel.Top := 85;
    mLabel.Left := 157;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Výška:';
    mLabel.Top := 110;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'od:';
    mLabel.Top := 135;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;


    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'do:';
    mLabel.Top := 135;
    mLabel.Left := 157;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mED1 := TNumEdit.Create(mForm);
    mED1.Left := 57;
    mED1.Top := 33;
    mED1.Width := 80;
    mED1.Value := mNum1;
    mED1.DecimalPlaces:=3;
    mEd1.OnExit:= @Change1;
    mED1.Parent := mForm;

    mED2 := TNumEdit.Create(mForm);
    mED2.Left := 197;
    mED2.Top := 33;
    mED2.Width := 80;
    mED2.Value := mNum2;
    mED2.DecimalPlaces:=3;
    mED2.Parent := mForm;

    mED3 := TNumEdit.Create(mForm);
    mED3.Left := 57;
    mED3.Top := 83;
    mED3.Width := 80;
    mED3.Value := mNum3;
    mED3.DecimalPlaces:=3;
    mEd3.OnExit:= @Change2;
    mED3.Parent := mForm;

    mED4 := TNumEdit.Create(mForm);
    mED4.Left := 197;
    mED4.Top := 83;
    mED4.Width := 80;
    mED4.Value := mNum4;
    mED4.DecimalPlaces:=3;
    mED4.Parent := mForm;

    mED5 := TNumEdit.Create(mForm);
    mED5.Left := 57;
    mED5.Top := 133;
    mED5.Width := 80;
    mED5.Value := mNum5;
    mED5.DecimalPlaces:=3;
    mEd5.OnExit:= @Change3;
    mED5.Parent := mForm;

    mED6 := TNumEdit.Create(mForm);
    mED6.Left := 197;
    mED6.Top := 133;
    mED6.Width := 80;
    mED6.Value := mNum6;
    mED6.DecimalPlaces:=3;
    mED6.Parent := mForm;


    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'Ok';
    mButOk.Top := 185;
    mButOk.Left := 152;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 185;
    mButCancel.Left := 220;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    if mResult = 1 then begin
      Result:=True;
      mNum1:=mEd1.Value;
      mNum2:=mEd2.Value;
      mNum3:=mEd3.Value;
      mNum4:=mEd4.Value;
      mNum5:=mEd5.Value;
      mNum6:=mEd6.Value;
    end;

end;

begin
end.