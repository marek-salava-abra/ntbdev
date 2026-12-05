uses '.const';

Function GetDate(var ASite : TSiteform; var aDate:Extended):Boolean;
var
    mLabel: TLabel;
    mAllowed:TStringList;
    mButOk, mButCancel : TButton;
    mResult, mCount : integer;
    mForm : TForm;
    mDateEd:TDateEdit;
 begin
 if ASite <> nil then begin
    Result:=False;
    mCount:=0;
    mForm:= TForm.Create(ASite);
    mForm.Width:= 350;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Date of Inventory:';
    mForm.OnCloseQuery:= @OnFormCloseAction;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Date:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mDateEd:= TDateEdit.Create(mForm);
    mDateEd.Parent:= mForm;
    mDateEd.Left:= 140;
    mDateEd.Top:= (mCount*25)+12;
    mDateEd.Width:= 80;
    mDateEd.Date:=aDate;

    mCount:= mCount+1;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Default:= true;
    mButOk.Caption := 'OK';
    mButOk.Top := (mCount*25)+20;
    mButOk.Left := 152;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Cancel';
    mButCancel.Top := (mCount*25)+20;
    mButCancel.Left := 220;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;
    mForm.Height:= (mCount*25)+95;

    mResult := mForm.ShowModal(ASite);
    if mResult = 1 then begin
         aDate:=mDateEd.Date;
         Result:=True;
     end;
    mForm.free;
  end;
end;

procedure OnFormCloseAction(Sender: TObject; var Action: TCloseAction);
begin
  if Action = caHide then TForm(Sender).ModalResult := mrCancel;
end;

procedure AddStringsToSelDat(AOS : TNxCustomObjectSpace; AStation_ID: String; AValues: TStringList);
// Přidá do SelDat hodnoty ze StringListu pod AStation
var
  mStation_ID : String;
  i : Integer;
begin
  mStation_ID := aos.SQLSelectFirstAsString('Select ID from SelDef where ID = '+QuotedStr(AStation_ID), '');
  if NxIsEmptyOID(mStation_ID) then begin
    mStation_ID := AStation_ID;
    AOS.SQLExecute('Insert into SelDef (ID, Station) values ('+QuotedStr(mStation_ID) +', ''GeneratedByScript'')');
  end;
  For i:=0 to AValues.Count-1 do begin
    AOS.SQLExecute('Insert into SelDat (Sel_ID, Obj_ID) values ('+QuotedStr(mStation_ID) +', '+QuotedStr(AValues.Strings[i]) +')');
  end;
end;

procedure ClearSelDat(AOS : TNxCustomObjectSpace; AStation_ID: String);
// Smaže ze SelDat hodnoty pod AStation
begin
  AOS.SQLExecute('Delete from SelDef where ID = '+QuotedStr(AStation_ID));
end;

procedure StringsToSelDat(AOS : TNxCustomObjectSpace; AStation_ID: String; AValues: TStringList);
begin
  ClearSelDat(AOS, AStation_ID);
  AddStringsToSelDat(AOS, AStation_ID, AValues);
end;

function PosEx(const SubStr, S: string; Offset: Integer): Integer;
var
  i: Integer;
begin
  Result := 0;
  if (SubStr = '') or (Offset < 1) or (Offset > Length(S)) then
    Exit;

  for i := Offset to Length(S) do
  begin
    if S[i] = SubStr[1] then
      if Copy(S, i, Length(SubStr)) = SubStr then
      begin
        Result := i;
        Exit;
      end;
  end;
end;

function ExtractKey(const Line: string): string;
var
  p1, p2: Integer;
begin
  // první ;
  p1 := Pos(';', Line);
  if p1 = 0 then
  begin
    Result := Line;
    Exit;
  end;

  // druhý ;
  p2 := PosEx(';', Line, p1 + 1);
  if p2 = 0 then
  begin
    Result := Line;
    Exit;
  end;

  // klíč = StoreCard_ID;StoreBatch_ID
  Result := Copy(Line, 1, p2 - 1);
end;

function ExtractQty(const Line: string): Extended;
var
  p1, p2: Integer;
begin
  Result := 0;

  p1 := Pos(';', Line);
  if p1 = 0 then Exit;

  p2 := PosEx(';', Line, p1 + 1);
  if p2 = 0 then Exit;

  Result := NxIBStrToFloat(Copy(Line, p2 + 1, 50));
end;



procedure FindStoreNotInExcelOrDiffQty(const StoreList, ExcelList, ResultList: TStringList);
var
  ExcelKeys, ExcelQty: TStringList;
  i, idx: Integer;
  Key: string;
  Qty, QtyExcel: Extended;
begin
  ResultList.Clear;

  ExcelKeys := TStringList.Create;
  ExcelQty  := TStringList.Create;
  try
    ExcelKeys.Sorted := True;
    ExcelKeys.Duplicates := dupIgnore;

    // 1) Přečteme Excel: Key -> součet Quantity
    for i := 0 to ExcelList.Count - 1 do
    begin
      Key := ExtractKey(ExcelList[i]);  // StoreCard_ID;StoreBatch_ID
      Qty := ExtractQty(ExcelList[i]);  // Quantity

      idx := ExcelKeys.IndexOf(Key);
      if idx = -1 then
      begin
        ExcelKeys.Add(Key);
        ExcelQty.Add(NxFloatToIBStr(Qty));
      end
      else
      begin
        QtyExcel := NxIBStrToFloat(ExcelQty[idx]);
        ExcelQty[idx] := NxFloatToIBStr(QtyExcel + Qty);
      end;
    end;

    // 2) Porovnání se skladem
    for i := 0 to StoreList.Count - 1 do
    begin
      Key := ExtractKey(StoreList[i]);
      Qty := ExtractQty(StoreList[i]);

      idx := ExcelKeys.IndexOf(Key);
      if idx = -1 then
      begin
        // Klíč vůbec není v Excelu
        ResultList.Add(StoreList[i]);
      end
      else
      begin
        QtyExcel := StrToIntDef(ExcelQty[idx], 0);
        if QtyExcel <> Qty then
        begin
          // Klíč je, ale Quantity se liší
          ResultList.Add(StoreList[i]);
        end;
      end;
    end;

  finally
    ExcelKeys.Free;
    ExcelQty.Free;
  end;
end;

procedure FindExcelMoreThanStore(const StoreList, ExcelList, ResultList: TStringList);
var
  StoreKeys, StoreQty: TStringList;
  i, idx: Integer;
  Key: string;
  Qty, QtyStore: Extended;
begin
  ResultList.Clear;

  StoreKeys := TStringList.Create;
  StoreQty  := TStringList.Create;
  try
    StoreKeys.Sorted := True;
    StoreKeys.Duplicates := dupIgnore;

    // 1) Načteme sklad: Key -> celkové Quantity (sčítá se, pokud je klíč víckrát)
    for i := 0 to StoreList.Count - 1 do
    begin
      Key := ExtractKey(StoreList[i]);
      Qty := ExtractQty(StoreList[i]);

      idx := StoreKeys.IndexOf(Key);
      if idx = -1 then
      begin
        StoreKeys.Add(Key);
        StoreQty.Add(NxFloatToIBStr(Qty));
      end
      else
      begin
        QtyStore := NxIBStrToFloat(StoreQty[idx]);
        StoreQty[idx] := NxFloatToIBStr(QtyStore + Qty);
      end;
    end;

    // 2) Procházíme Excel řádek po řádku
    //    a "odečítáme" ho ze skladu. Problém = když na něj ve skladu není dost.
    for i := 0 to ExcelList.Count - 1 do
    begin
      Key := ExtractKey(ExcelList[i]);   // StoreCard_ID;StoreBatch_ID
      Qty := ExtractQty(ExcelList[i]);   // množství v Excelu

      idx := StoreKeys.IndexOf(Key);
      if idx = -1 then
      begin
        // Klíč ve skladu vůbec není -> problém
        ResultList.Add(ExcelList[i]);
      end
      else
      begin
        QtyStore := NxIBStrToFloat(StoreQty[idx]);

        if QtyStore < Qty then
        begin
          // Ve skladu už není dost kusů na pokrytí tohoto řádku z Excelu
          ResultList.Add(ExcelList[i]);
          // volitelně: StoreQty[idx] := '0';  // zásoba vyčerpána
        end
        else
        begin
          // Sklad tento řádek pokrývá -> odečteme množství ze "zásoby"
          StoreQty[idx] := NxFloatToIBStr(QtyStore - Qty);
        end;
      end;
    end;

  finally
    StoreKeys.Free;
    StoreQty.Free;
  end;
end;

function CreateBillOfDelivery(var mOS:TNxCustomObjectSpace; var mDocList:TStringList; var mStore_ID, mFirm_ID:string; var mDate:Extended):string;
var
 mDocBO, mDocRowBO, mDocRowBatchBO:TNxCustomBusinessObject;
 mRows, mDRBRows:TNxCustomBusinessMonikerCollection;
 mTempStr, mStoreCard_ID, mStoreBatch_ID:string;
 i:integer;
 mQuantity:Extended;
begin
 Result:='';
 try
   mDocBO:=mOS.CreateObject(Class_BillOfDelivery);
   mDocBO.new;
   mDocBO.Prefill;
   mDocBO.SetFieldValueAsString('DocQueue_ID', cBoDDocQueue_ID);
   mDocBO.SetFieldValueAsString('Firm_ID', mFirm_ID);
   mDocBO.SetFieldValueAsDateTime('DocDate$Date', mDate);
   mDocBO.SetFieldValueAsString('Period_ID', GetPeriodID(mOS, mDate));
   mDocBO.SetFieldValueAsString('Description', 'Inventory document');
   mRows:=mDocBO.GetLoadedCollectionMonikerForFieldCode(mDocBO.GetFieldCode('Rows'));
   for i:=0 to mDocList.count-1 do begin
     mTempStr:=mDocList.strings[i];
     mStoreCard_ID:=NxTrapStrTrim(mTempStr,';');
     mStoreBatch_ID:=NxTrapStrTrim(mTempStr,';');
     mQuantity:=NxIBStrToFloat(NxTrapStrTrim(mTempStr,';'));
     if mQuantity>0 then begin
       mDocRowBO:=mRows.AddNewObject;
       mDocRowBO.prefill;
       mDocRowBO.SetFieldValueAsInteger('RowType',3);
       mDocRowBO.SetFieldValueAsString('Store_ID', mStore_ID);
       mDocRowBO.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
       mDocRowBO.SetFieldValueAsFloat('Quantity', mQuantity);
       mDocRowBO.SetFieldValueAsString('Division_ID', cDivision_ID);
       if not(NxIsEmptyOID(mStoreBatch_ID)) then begin
         mDRBRows:=mDocRowBO.GetLoadedCollectionMonikerForFieldCode(mDocRowBO.GetFieldCode('DocRowBatches'));
         mDocRowBatchBO:=mDRBRows.AddNewObject;
         mDocRowBatchBO.SetFieldValueAsString('StoreBatch_ID', mStoreBatch_ID);
         mDocRowBatchBO.SetFieldValueAsFloat('Quantity', mQuantity);
       end;
     end;
   end;
   mDocBO.save;
   Result:=mDocBO.OID;
   mDocBO.free;
 except
   NxShowSimpleMessage(ExceptionMessage,nil);
 end;
end;

function CreateReceiptCard(var mOS:TNxCustomObjectSpace; var mDocList:TStringList; var mStore_ID, mFirm_ID:string; var mDate:Extended):string;
var
 mDocBO, mDocRowBO, mDocRowBatchBO:TNxCustomBusinessObject;
 mRows, mDRBRows:TNxCustomBusinessMonikerCollection;
 mTempStr, mStoreCard_ID, mStoreBatch_ID:string;
 i:integer;
 mQuantity:Extended;
begin
 Result:='';
 try
   mDocBO:=mOS.CreateObject(Class_ReceiptCard);
   mDocBO.new;
   mDocBO.Prefill;
   mDocBO.SetFieldValueAsString('DocQueue_ID', cRCDocQueue_ID);
   mDocBO.SetFieldValueAsString('Firm_ID', mFirm_ID);
   mDocBO.SetFieldValueAsDateTime('DocDate$Date', mDate);
   mDocBO.SetFieldValueAsString('Period_ID', GetPeriodID(mOS, mDate));
   mDocBO.SetFieldValueAsString('Description', 'Inventory document');
   mRows:=mDocBO.GetLoadedCollectionMonikerForFieldCode(mDocBO.GetFieldCode('Rows'));
   for i:=0 to mDocList.count-1 do begin
     mTempStr:=mDocList.strings[i];
     mStoreCard_ID:=NxTrapStrTrim(mTempStr,';');
     mStoreBatch_ID:=NxTrapStrTrim(mTempStr,';');
     mQuantity:=NxIBStrToFloat(NxTrapStrTrim(mTempStr,';'));
     if mQuantity>0 then begin
       mDocRowBO:=mRows.AddNewObject;
       mDocRowBO.prefill;
       mDocRowBO.SetFieldValueAsString('Store_ID', mStore_ID);
       mDocRowBO.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
       mDocRowBO.SetFieldValueAsFloat('Quantity', mQuantity);
       mDocRowBO.SetFieldValueAsString('Division_ID', cDivision_ID);
       if not(NxIsEmptyOID(mStoreBatch_ID)) then begin
         mDRBRows:=mDocRowBO.GetLoadedCollectionMonikerForFieldCode(mDocRowBO.GetFieldCode('DocRowBatches'));
         mDocRowBatchBO:=mDRBRows.AddNewObject;
         mDocRowBatchBO.SetFieldValueAsString('StoreBatch_ID', mStoreBatch_ID);
         mDocRowBatchBO.SetFieldValueAsFloat('Quantity', mQuantity);
       end;
     end;
   end;
   mDocBO.save;
   Result:=mDocBO.OID;
   mDocBO.free;
 except
   NxShowSimpleMessage(ExceptionMessage,nil);
 end;
end;

Function GetPeriodID(var aOS:TNxCustomObjectSpace;var aDate:Extended):string;
var
 mSQL:string;
begin
  Result:=aOS.SQLSelectFirstAsString('select id from periods where datefrom$date<='+IntToStr(trunc(adate))+' and dateto$date>'+IntToStr(trunc(adate)),'');
end;

begin
end.