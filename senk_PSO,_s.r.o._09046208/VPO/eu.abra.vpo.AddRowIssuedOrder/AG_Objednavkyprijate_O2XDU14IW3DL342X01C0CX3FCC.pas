uses 'eu.abra.vpo.AddRowIssuedOrder.fce';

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
mBut.Caption := '+ Přidání položky';
mBut.Category := 'tabList';
mBut.OnExecute := @AddRows;

end;
end;


procedure AddRows(Sender: TObject);
var mSite : TSiteForm;
    mGrid : TDBGrid;
    mList : TStringList;
    mBO, mBORows, mBOReservation : TNxCustomBusinessObject;
    mRows :TNxCustomBusinessMonikerCollection;
    mStoreCard_ID, mDivision_ID, mBusOrder_ID, mStore_ID : String;
    i, mCount: integer;
    mQuantity: Extended;

begin
mList := TStringList.Create;
try
 mSite := NxFindSiteForm(TComponent(Sender));
// mGrid := TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnList')), 'grdList'));
 if Assigned(mSite) then begin
  TDynSiteForm(mSite).FillListWithSelectedRows(mList);
   if (mList.count) > 0 then begin
     GetStoreCard2(mList.count,mSite,mStoreCard_ID,mQuantity);
     

     if not(NxIsEmptyOID(mStoreCard_ID))then begin
       if not(NxIsEmptyOID(mStoreCard_ID)) then begin
         mBO := mSite.BaseObjectSpace.CreateObject('01CPMINJW3DL342X01C0CX3FCC');

         try
         for i := 0 to (mList.Count - 1) do begin
          mBO.Load(mList.strings[i], nil);
            mrows:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
            mDivision_ID:=scrGetDivision_ID(mbo.ObjectSpace,'Parent_ID',mlist.strings[i]);
            mBusOrder_ID:=scrGetBusOrder_ID(mbo.ObjectSpace,'Parent_ID',mlist.strings[i]);
            mStore_ID:=scrGetStore_ID(mbo.ObjectSpace,'Parent_ID',mlist.strings[i]);
            mBORows:=mrows.AddNewObject;
            mBORows.SetFieldValueAsInteger('RowType',3);
            mBORows.SetFieldValueAsString('Store_ID',mStore_ID);
            mBORows.SetFieldValueAsString('StoreCard_id', mStoreCard_ID);
            mBORows.SetFieldValueAsFloat('Quantity', mQuantity/mlist.count);
            mBORows.SetFieldValueAsString('Division_ID',mDivision_ID);
            mBORows.SetFieldValueAsString('Busorder_ID',mBusOrder_ID);
            mborows.SetFieldValueAsInteger('Posindex',1+scrPosindex(mbo.ObjectSpace,'Parent_ID',mlist.strings[i]));

          mBO.save;
         end;
          RefreshDataset(TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnList')), 'grdList')));
         except showmessage('Chyba při přepsání objednávky');
         end;
       end
       else
         MessageDlg('Nekorektně zadané hodnoty', mtError,[mbOk],0);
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


function GetStoreCard2(ACount : Integer; ASite : TSiteform; var aStoreCard:string;var aQuantity:Extended) : boolean;
var mForm : TForm;
    mCb: TRollComboEdit;
    mCbCc: TLabel;
    mLabel1, mLabel2, mLabel3, mLabel4 : TLabel;
    mButOk, mButCancel : TButton;
    mResult : integer;
    mEdt : TNumEdit;
begin
  if ASite <> nil then begin
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 409;
    mForm.Height:= 188;
    mForm.Caption := 'Výběr karty';

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Počet označených objednávek:';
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
    mLabel3.Caption := 'Vyběr karty:';
    mLabel3.Top := 29;
    mLabel3.Left := 17;
    mLabel3.Height := 13;
    mLabel3.Width := 200;
    mLabel3.Font.Size := 10;
    mLabel3.Font.Style := [fsUnderline];
    
    mLabel4 := Tlabel.create(mForm);
    mlabel4.parent := mForm;
    mLabel4.Caption := 'Množství:';
    mLabel4.Top := 76;
    mLabel4.Left := 17;
    mLabel4.Height :=13;

    mCbCc:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCc.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;
    mCbCc.Left:= 128;
    mCbCc.Top:= 52;
    mCbCc.Width:= 255;

    mEdt := TNumEdit.Create(mForm);
    mform.InsertControl(medt);
    mEdt.top := 100;
    mEdt.Left := 17;
    mEdt.Height := 13;
    mEdt.Width :=108;
    medt.DecimalPlaces :=3;

    mCb:= TRollComboEdit.Create(mForm);
    mCb.Parent:= mForm;

    mCb.ClassID:= 'S3WZQKDB5FDL342M01C0CX3FCC';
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
    mButOk.Top := 120;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Cancel';
    mButCancel.Top := 120;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
   // if mButCancel.OnC
    if mResult = 1 then begin
        aStoreCard:= mCb.DataText;
        aQuantity:= medt.Value;
        end else Result := false;
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;
  end;
end;
function scrGetDivision_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT max(Division_ID) FROM receivedorders2 WHERE %s like ''%s''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;
function scrGetBusOrder_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT max(busorder_ID) FROM receivedorders2 WHERE %s like ''%s''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function scrGetStore_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT max(store_ID) FROM receivedorders2 WHERE %s like ''%s''';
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



function scrPosindex(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : Integer;
const
  cSQL = 'SELECT max(posindex) FROM receivedorders2 WHERE %s like ''%s''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := strtoint(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;


begin
end.