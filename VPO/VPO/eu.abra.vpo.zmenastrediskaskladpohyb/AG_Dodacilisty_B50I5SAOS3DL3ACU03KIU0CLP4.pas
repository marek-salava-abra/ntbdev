
procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TBasicAction;

  mUser : TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;
  mUser := Self.BaseObjectSpace.CreateObject('22AHIVDVAVE13C5S00CA141B44');
  mUser.Load(Self.CompanyCache.GetUserID, nil);
  if (mUser.GetFieldCode('U_StoreChanges')>0) and mUser.GetFieldValueAsBoolean('U_StoreChanges') then begin
mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := '+ Změna střediska';
mBut.Category := 'tabList';
mBut.OnExecute := @ChangeDeliverDate;
end;
end;



procedure ChangeDeliverDate(Sender: TObject);
var mSite : TSiteForm;
    mGrid : TDBGrid;
    mList : TStringList;
    mBO: TNxCustomHeaderBusinessObject;
    mBo2, mStoreCard, mBOReservation : TNxCustomBusinessObject;
    mRows: TNxCustomBusinessMonikerCollection;
    mStoreCard_ID, mReservation_ID : String;
    i,j : integer;
    mProrez: Extended;

begin
mList := TStringList.Create;
try
 mSite := NxFindSiteForm(TComponent(Sender));
// mGrid := TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnList')), 'grdList'));
 if Assigned(mSite) then begin
  TDynSiteForm(mSite).FillListWithSelectedRows(mList);
   if (mList.count) > 0 then begin
     mStoreCard_ID := GetStoreCard2(mList.count,mSite);
     if not(NxIsEmptyOID(mStoreCard_ID))then begin

       if not(NxIsEmptyOID(mStoreCard_ID)) then begin
         mBO2 := mSite.BaseObjectSpace.CreateObject('050I5SAOS3DL3ACU03KIU0CLP4');
         mbo:=TNxCustomHeaderBusinessObject(mbo2);
         try
         for i := 0 to (mList.Count - 1) do begin
          mBO.Load(mList.strings[i], nil);
          mrows:= mbo.Collections(mbo.GetFieldCode('Rows'));
          for j := 0 to mrows.Count-1 do begin
          
          mrows.BusinessObject[j].SetFieldValueAsString('Division_ID', mStoreCard_ID);
          //showmessage(mbo.GetFieldValueAsString('id'));
          end;
          mBO.save;
         end;
          RefreshDataset(TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnList')), 'grdList')));
         except showmessage('Chyba při přepsání střediska!');
         end;
       end
       else
         MessageDlg('Nekorektně vybrané středisko', mtError,[mbOk],0);
     end;
    End
   else
    MessageDlg('Nevybrán žádný záznam', mtError,[mbOk],0);
 end;

finally mList.free;
end;
end;

procedure RefreshDataset(AGrid : TDBGrid);
begin
NxRefreshDataSetWithoutValidate(TNxDataDataSet(AGrid.DataSource.DataSet), true);
end;


function GetStoreCard2(ACount : Integer; ASite : TSiteform) : string;
var mForm : TForm;
    mCb: TRollComboEdit;
    mCbCc: TLabel;
    mLabel1, mLabel2, mLabel3 : TLabel;
    mButOk, mButCancel : TButton;
    mResult : integer;
begin
  if ASite <> nil then begin
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 409;
    mForm.Height:= 148;
    mForm.Caption := 'Výběr střediska';

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Počet označených řádků:';
    mLabel1.Top := 8;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 128;

    mLabel2 := TLabel.Create(mForm);
    mLabel2.Parent := mForm;
    mLabel2.Caption := IntToStr(ACount);
    mLabel2.Top := 8;
    mLabel2.Left := 150;
    mLabel2.Height := 13;
    mLabel2.Width := 20;
    mLabel2.Font.Style := [fsBold];

    mLabel3 := TLabel.Create(mForm);
    mLabel3.Parent := mForm;
    mLabel3.Caption := 'Vyběr střediska:';
    mLabel3.Top := 29;
    mLabel3.Left := 17;
    mLabel3.Height := 13;
    mLabel3.Width := 200;
    mLabel3.Font.Size := 10;
    mLabel3.Font.Style := [fsUnderline];

    mCbCc:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCc.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;
    mCbCc.Left:= 128;
    mCbCc.Top:= 52;
    mCbCc.Width:= 255;

    mCb:= TRollComboEdit.Create(mForm);
    mCb.Parent:= mForm;

    mCb.ClassID:= 'OA5JMX4J2FD135CH000ILPWJF4';
    mCb.Complete:= True;
    mCb.ForcedField:= True;
    mCb.Prefilling:= pmNone;
    mCb.TextField:= 'CODE';  // položka podle které se bude vyhledávat
    mCb.Top:= 52;
    mCb.Left:= 17;
    mCb.Width:= 108;
    mCb.ConnectedControl:= mCbCc;
    mCb.ConnectedControlField:= 'Name';  //položka která bude zobrazena v containeru

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'Ok';
    mButOk.Top := 79;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Cancel';
    mButCancel.Top := 79;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
   // if mButCancel.OnC
    if mResult = 1 then
        Result := mCb.DataText
    else Result := '';
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;
  end;
end;



function scrGetReservation_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM Reservations WHERE %s like ''%s''';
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
function scrGetStoreCard_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM StoreCards WHERE %s like ''%s'' and hidden=''N''';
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



begin
end.