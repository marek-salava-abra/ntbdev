
procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TBasicAction;
  mMAction, mMAction2: TMultiAction;
  mUser : TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;
  mUser := Self.BaseObjectSpace.CreateObject('22AHIVDVAVE13C5S00CA141B44');
  mUser.Load(Self.CompanyCache.GetUserID, nil);
  if (mUser.GetFieldCode('U_ChangeQuantity')>0) and mUser.GetFieldValueAsBoolean('U_ChangeQuantity') then begin
  mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Hint := 'Změní hodnotu minima dle požadavku';
  mMAction.Caption := 'Změna minima';
  mMAction.Items.Add('Změna minima OL');
  mMAction.Items.Add('Změna minima OV');
  mMAction.Items.Add('Změna minima Servis');
  mMAction.Category := 'tabList';
  mMAction.OnExecuteItem := @ChangeDeliverDate;
  mMAction2 := Self.GetNewMultiAction;
  mMAction2.ShowControl := True;
  mMAction2.ShowMenuItem := True;
  mMAction2.Hint := 'Změní hodnotu maxima dle požadavku';
  mMAction2.Caption := 'Změna maxima';
  mMAction2.Items.Add('Změna maxima OL');
  mMAction2.Items.Add('Změna maxima OV');
  mMAction2.Items.Add('Změna maxima Servis');
  mMAction2.Category := 'tabList';
  mMAction2.OnExecuteItem := @ChangeDeliverDate2;
end;
end;


procedure ChangeDeliverDate(Sender: TObject; Index: integer);
var mSite : TSiteForm;
    mGrid : TDBGrid;
    mList : TStringList;
    mBO, mStoreCard, mBOReservation : TNxCustomBusinessObject;
    mStoreCard_ID, mStoreSubCard_ID, mdate : String;
    mKoef:Extended;
    i, j : integer;
    mQuantity: Extended;

begin
if Index=0 then begin
mList := TStringList.Create;
j:=0;
try
 mSite := TComponent(Sender).BusRollSite;
// mGrid := TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnList')), 'grdList'));
 if Assigned(mSite) then begin
  TBusRollSiteForm(mSite).FillListWithSelectedRows(mList);
   mKoef:=StrToFloat(InputBox('Počet měsíců','Kolik měsíců brát?','2'));
   if (mList.count) > 0 then begin
        for i:=0 to mList.Count - 1 do begin
            mStoreCard_ID := mList.Strings[i];
            mStoreSubCard_ID:=scrGetStoreSubcard_ID(msite.BaseObjectSpace,'StoreCard_id',mStoreCard_ID);
              if not(NxIsEmptyOID(mStoreSubCard_ID)) then begin
                  mbo:=msite.BaseObjectSpace.CreateObject('GAWVAN4GFNDL342T01C0CX3FCC');
                  mbo.load(mStoreSubCard_ID,nil);
                  mdate:=inttostr(trunc(Date)-365);
                  mQuantity:=scrGetQuantity_ID(mSite.BaseObjectSpace,mStoreCard_ID,mdate);

                  if (mQuantity<3) then mQuantity:=0;
                  if (mquantity>=3) then mQuantity:=mQuantity/(12/mkoef);

                  //showmessage(FloatToStr(mQuantity));
                  mQuantity:=NxRoundByValue(mQuantity,ctArithmetic,1);
                  //showmessage(FloatToStr(mQuantity));
                      mbo.SetFieldValueAsFloat('LowLimitQuantity',mQuantity);
                      if (mQuantity=0) and mbo.GetFieldValueAsBoolean('StoreCard_ID.X_ToStore') then mbo.SetFieldValueAsFloat('LowLimitQuantity',1);
                      //mbo.SetFieldValueAsFloat('HighLimitQuantity',mQuantity);
                      //ShowMessage(FloatToStr(mQuantity));
                      j:=j+1;
                   mbo.Save;

                 mbo.Free;
              end;
        end;
    end
    else
    MessageDlg('Nevybrán žádný záznam', mtError,[mbOk],0);

    end;
    finally
  mList.free;
   TBusRollSiteForm(mSite).RefreshData;
   NxShowSimpleMessage('Opravil jsem minimální množství na '+IntToStr(j)+' kartách',msite);
  end;
  end;

  if Index=1 then begin
mList := TStringList.Create;
j:=0;
try
 mSite := TComponent(Sender).BusRollSite;
// mGrid := TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnList')), 'grdList'));
 if Assigned(mSite) then begin
  TBusRollSiteForm(mSite).FillListWithSelectedRows(mList);
   mKoef:=StrToFloat(InputBox('Počet měsíců','Kolik měsíců brát?','2'));
   if (mList.count) > 0 then begin
        for i:=0 to mList.Count - 1 do begin
            mStoreCard_ID := mList.Strings[i];
            mStoreSubCard_ID:=scrGetStoreSubcard2_ID(msite.BaseObjectSpace,'StoreCard_id',mStoreCard_ID);
              if not(NxIsEmptyOID(mStoreSubCard_ID)) then begin
                  mbo:=msite.BaseObjectSpace.CreateObject('GAWVAN4GFNDL342T01C0CX3FCC');
                  mbo.load(mStoreSubCard_ID,nil);
                  mdate:=inttostr(trunc(Date)-365);
                  mQuantity:=scrGetQuantity2_ID(mSite.BaseObjectSpace,mStoreCard_ID,mdate);

                  if (mQuantity<3) then mQuantity:=0;
                  if (mquantity>=3) then mQuantity:=mQuantity/(12/mkoef);

                  //showmessage(FloatToStr(mQuantity));
                  mQuantity:=NxRoundByValue(mQuantity,ctArithmetic,1);
                  //showmessage(FloatToStr(mQuantity));
                      mbo.SetFieldValueAsFloat('LowLimitQuantity',mQuantity);
                      if (mQuantity=0) and mbo.GetFieldValueAsBoolean('StoreCard_ID.X_ToStore') then mbo.SetFieldValueAsFloat('LowLimitQuantity',1);
                      //mbo.SetFieldValueAsFloat('HighLimitQuantity',mQuantity);
                      //ShowMessage(FloatToStr(mQuantity));
                      j:=j+1;
                   mbo.Save;

                 mbo.Free;
              end;
        end;
    end
    else
    MessageDlg('Nevybrán žádný záznam', mtError,[mbOk],0);

    end;
    finally
  mList.free;
   TBusRollSiteForm(mSite).RefreshData;
   NxShowSimpleMessage('Opravil jsem minimální množství na '+IntToStr(j)+' kartách',msite);
  end;
  end;
   if Index=2 then begin
mList := TStringList.Create;
j:=0;
try
 mSite := TComponent(Sender).BusRollSite;
// mGrid := TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnList')), 'grdList'));
 if Assigned(mSite) then begin
  TBusRollSiteForm(mSite).FillListWithSelectedRows(mList);
   mKoef:=StrToFloat(InputBox('Počet měsíců','Kolik měsíců brát?','2'));
   if (mList.count) > 0 then begin
        for i:=0 to mList.Count - 1 do begin
            mStoreCard_ID := mList.Strings[i];
            mStoreSubCard_ID:=scrGetStoreSubcard3_ID(msite.BaseObjectSpace,'StoreCard_id',mStoreCard_ID);
              if not(NxIsEmptyOID(mStoreSubCard_ID)) then begin
                  mbo:=msite.BaseObjectSpace.CreateObject('GAWVAN4GFNDL342T01C0CX3FCC');
                  mbo.load(mStoreSubCard_ID,nil);
                  mdate:=inttostr(trunc(Date)-365);
                  mQuantity:=scrGetQuantity2_ID(mSite.BaseObjectSpace,mStoreCard_ID,mdate);

                  if (mQuantity<3) then mQuantity:=0;
                  if (mquantity>=3) then mQuantity:=mQuantity/(12/mkoef);

                  //showmessage(FloatToStr(mQuantity));
                  mQuantity:=NxRoundByValue(mQuantity,ctArithmetic,1);
                  //showmessage(FloatToStr(mQuantity));
                      mbo.SetFieldValueAsFloat('LowLimitQuantity',mQuantity);
                      if (mQuantity=0) and mbo.GetFieldValueAsBoolean('StoreCard_ID.X_ToStore') then mbo.SetFieldValueAsFloat('LowLimitQuantity',1);
                      //mbo.SetFieldValueAsFloat('HighLimitQuantity',mQuantity);
                      //ShowMessage(FloatToStr(mQuantity));
                      j:=j+1;
                   mbo.Save;

                 mbo.Free;
              end;
        end;
    end
    else
    MessageDlg('Nevybrán žádný záznam', mtError,[mbOk],0);

    end;
    finally
  mList.free;
   TBusRollSiteForm(mSite).RefreshData;
   NxShowSimpleMessage('Opravil jsem minimální množství na '+IntToStr(j)+' kartách',msite);
  end;
  end;
end;

procedure ChangeDeliverDate2(Sender: TObject; Index: integer);
var mSite : TSiteForm;
    mGrid : TDBGrid;
    mList : TStringList;
    mBO, mStoreCard, mBOReservation : TNxCustomBusinessObject;
    mStoreCard_ID, mStoreSubCard_ID, mdate : String;
    mKoef:Extended;
    i, j : integer;
    mQuantity: Extended;

begin
if index=0 then begin
mList := TStringList.Create;
j:=0;
try
 mSite := TComponent(sender).BusRollSite;
// mGrid := TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnList')), 'grdList'));
 if Assigned(mSite) then begin
  TBusRollSiteForm(mSite).FillListWithSelectedRows(mList);
   mKoef:=StrToFloat(InputBox('Počet měsíců','Kolik měsíců brát?','2'));
   if (mList.count) > 0 then begin
        for i:=0 to mList.Count - 1 do begin
            mStoreCard_ID := mList.Strings[i];
            mStoreSubCard_ID:=scrGetStoreSubcard_ID(msite.BaseObjectSpace,'StoreCard_id',mStoreCard_ID);
              if not(NxIsEmptyOID(mStoreSubCard_ID)) then begin
                  mbo:=msite.BaseObjectSpace.CreateObject('GAWVAN4GFNDL342T01C0CX3FCC');
                  mbo.load(mStoreSubCard_ID,nil);
                  mdate:=inttostr(trunc(Date)-365);
                  mQuantity:=scrGetQuantity_ID(mSite.BaseObjectSpace,mStoreCard_ID,mdate);

                  if (mQuantity<3) then mQuantity:=0;
                  if (mquantity>=3) then mQuantity:=mQuantity/(12/mkoef);

                  //showmessage(FloatToStr(mQuantity));
                  mQuantity:=NxRoundByValue(mQuantity,ctArithmetic,1);
                  //showmessage(FloatToStr(mQuantity));
                      //mbo.SetFieldValueAsFloat('LowLimitQuantity',mQuantity);
                      mbo.SetFieldValueAsFloat('HighLimitQuantity',mQuantity);
                      if (mQuantity=0) and mbo.GetFieldValueAsBoolean('StoreCard_ID.X_ToStore') then mbo.SetFieldValueAsFloat('HighLimitQuantity',1);
                      //ShowMessage(FloatToStr(mQuantity));
                      j:=j+1;
                   mbo.Save;

                 mbo.Free;
              end;
        end;
    end
    else
    MessageDlg('Nevybrán žádný záznam', mtError,[mbOk],0);

    end;
    finally
  mList.free;
   TBusRollSiteForm(mSite).RefreshData;
   NxShowSimpleMessage('Opravil jsem maximální množství na '+IntToStr(j)+' kartách',msite);
  end;
  end;
  if index=1 then begin
mList := TStringList.Create;
j:=0;
try
 mSite := TComponent(sender).BusRollSite;
// mGrid := TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnList')), 'grdList'));
 if Assigned(mSite) then begin
  TBusRollSiteForm(mSite).FillListWithSelectedRows(mList);
   mKoef:=StrToFloat(InputBox('Počet měsíců','Kolik měsíců brát?','2'));
   if (mList.count) > 0 then begin
        for i:=0 to mList.Count - 1 do begin
            mStoreCard_ID := mList.Strings[i];
            mStoreSubCard_ID:=scrGetStoreSubcard2_ID(msite.BaseObjectSpace,'StoreCard_id',mStoreCard_ID);
              if not(NxIsEmptyOID(mStoreSubCard_ID)) then begin
                  mbo:=msite.BaseObjectSpace.CreateObject('GAWVAN4GFNDL342T01C0CX3FCC');
                  mbo.load(mStoreSubCard_ID,nil);
                  mdate:=inttostr(trunc(Date)-365);
                  mQuantity:=scrGetQuantity2_ID(mSite.BaseObjectSpace,mStoreCard_ID,mdate);

                  if (mQuantity<3) then mQuantity:=0;
                  if (mquantity>=3) then mQuantity:=mQuantity/(12/mkoef);

                  //showmessage(FloatToStr(mQuantity));
                  mQuantity:=NxRoundByValue(mQuantity,ctArithmetic,1);
                  //showmessage(FloatToStr(mQuantity));
                      //mbo.SetFieldValueAsFloat('LowLimitQuantity',mQuantity);
                      mbo.SetFieldValueAsFloat('HighLimitQuantity',mQuantity);
                      if (mQuantity=0) and mbo.GetFieldValueAsBoolean('StoreCard_ID.X_ToStore') then mbo.SetFieldValueAsFloat('HighLimitQuantity',1);
                      //ShowMessage(FloatToStr(mQuantity));
                      j:=j+1;
                   mbo.Save;

                 mbo.Free;
              end;
        end;
    end
    else
    MessageDlg('Nevybrán žádný záznam', mtError,[mbOk],0);

    end;
    finally
  mList.free;
   TBusRollSiteForm(mSite).RefreshData;
   NxShowSimpleMessage('Opravil jsem maximální množství na '+IntToStr(j)+' kartách',msite);
  end;
  end;
   if index=2 then begin
mList := TStringList.Create;
j:=0;
try
 mSite := TComponent(sender).BusRollSite;
// mGrid := TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnList')), 'grdList'));
 if Assigned(mSite) then begin
  TBusRollSiteForm(mSite).FillListWithSelectedRows(mList);
   mKoef:=StrToFloat(InputBox('Počet měsíců','Kolik měsíců brát?','2'));
   if (mList.count) > 0 then begin
        for i:=0 to mList.Count - 1 do begin
            mStoreCard_ID := mList.Strings[i];
            mStoreSubCard_ID:=scrGetStoreSubcard3_ID(msite.BaseObjectSpace,'StoreCard_id',mStoreCard_ID);
              if not(NxIsEmptyOID(mStoreSubCard_ID)) then begin
                  mbo:=msite.BaseObjectSpace.CreateObject('GAWVAN4GFNDL342T01C0CX3FCC');
                  mbo.load(mStoreSubCard_ID,nil);
                  mdate:=inttostr(trunc(Date)-365);
                  mQuantity:=scrGetQuantity3_ID(mSite.BaseObjectSpace,mStoreCard_ID,mdate);

                  if (mQuantity<3) then mQuantity:=0;
                  if (mquantity>=3) then mQuantity:=mQuantity/(12/mkoef);

                  //showmessage(FloatToStr(mQuantity));
                  mQuantity:=NxRoundByValue(mQuantity,ctArithmetic,1);
                  //showmessage(FloatToStr(mQuantity));
                      //mbo.SetFieldValueAsFloat('LowLimitQuantity',mQuantity);
                      mbo.SetFieldValueAsFloat('HighLimitQuantity',mQuantity);
                      if (mQuantity=0) and mbo.GetFieldValueAsBoolean('StoreCard_ID.X_ToStore') then mbo.SetFieldValueAsFloat('HighLimitQuantity',1);
                      //ShowMessage(FloatToStr(mQuantity));
                      j:=j+1;
                   mbo.Save;

                 mbo.Free;
              end;
        end;
    end
    else
    MessageDlg('Nevybrán žádný záznam', mtError,[mbOk],0);

    end;
    finally
  mList.free;
   TBusRollSiteForm(mSite).RefreshData;
   NxShowSimpleMessage('Opravil jsem maximální množství na '+IntToStr(j)+' kartách',msite);
  end;
  end;
end;






function scrGetStoreSubcard_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM StoreSubcards WHERE %s like ''%s'' and store_id=''6510000101''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function scrGetStoreSubcard2_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM StoreSubcards WHERE %s like ''%s'' and store_id=''3000000102''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function scrGetStoreSubcard3_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM StoreSubcards WHERE %s like ''%s'' and store_id=''5500000101''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;


function scrGetQuantity_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : double;
const
  cSQL = 'Select sum(sd2.Quantity) from StoreDocuments2 sd2 left join storedocuments sd on sd.id=SD2.parent_id where sd2.storecard_id=''%s'' and (sd.documenttype=''21'') and not(sd.docqueue_Id=''A210000101'') and sd.docdate$date>=%s ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := strtofloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function scrGetQuantity2_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : double;
const
  cSQL = 'Select sum(sd2.Quantity) from StoreDocuments2 sd2 left join storedocuments sd on sd.id=SD2.parent_id where sd2.storecard_id=''%s'' and sd2.store_id=''3000000102'' and (sd.documenttype=''21'') and not(sd.docqueue_Id=''A210000101'') and sd.docdate$date>=%s ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := strtofloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;


function scrGetQuantity3_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : double;
const
  cSQL = 'Select sum(sd2.Quantity) from StoreDocuments2 sd2 left join storedocuments sd on sd.id=SD2.parent_id where sd2.storecard_id=''%s'' and (sd2.store_id in (''5500000101'',''9550000101'',''6550000101'',''8550000101'',''7550000101'',''6560000101'')) and not(sd.docqueue_Id=''A210000101'') and (sd.documenttype=''21'')  and sd.docdate$date>=%s ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := strtofloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;


begin
end.