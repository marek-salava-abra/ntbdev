
procedure _AfterSave_PostHook(Self: TDynSiteForm);
var
 mBO, mRowBO, mStorePrice, mSMBO:TNxCustomBusinessObject;
 mRows,mStorePrices:TNxCustomBusinessMonikerCollection;
 i,j:integer;
 mStorePrice_ID:string;
begin

  mBO:=TDynSiteForm(Self).CurrentObject;
  if not(NxGetActualUserID_1(mBO)='SUPER00000') then begin
    if not(mBO.GetFieldValueAsBoolean('X_PriceSet')) then begin
     if NxMessageBox('Dotaz', 'Přejete si zapsat ceny z příjemky '+mbo.DisplayName+' do hlavního ceníku?'+#13#10+' POZOR, AKCE NENÍ VRATNÁ, PROVÁDÍ SE JEN JEDNOU.', mdConfirm, mdbYesNo, 0, 0, False, Self)=mrYes then begin
        mRows:=mbo.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
        for i:=0 to mrows.CountOfNotDeleted-1 do begin
           mRowBO:=mrows.BusinessObject[i];
           if mRowBO.GetFieldValueAsFloat('X_SellPrice')>0 then begin
             mStorePrice_ID:=GetStorePrice_ID(mBO.ObjectSpace,mRowBO.GetFieldValueAsString('StoreCard_ID'), '1F00000101');
             if  not(NxIsEmptyOID(mStorePrice_ID)) then begin
               try
                 mSMBO:=mBO.ObjectSpace.CreateObject(Class_StorePrice);
                 mSMBO.load(mStorePrice_ID,nil);
                 mStorePrices:=mSMBO.GetLoadedCollectionMonikerForFieldCode(mSMBO.GetFieldCode('PriceRows'));
                 for j:=0 to mStorePrices.count-1 do begin
                   mStorePrice:=mStorePrices.BusinessObject[j];
                   if mStorePrice.GetFieldValueAsString('Price_ID')='1000000101' then  mStorePrice.SetFieldValueAsFloat('Amount',mRowBO.GetFieldValueAsFloat('X_SellPrice'));
                 end;
                 msmbo.save;
                 mSMBO.Free;
               except
                CFxLog.SaveLog(NxCreateContext_1(mBO),'ERR','chyba skriptu',ExceptionMessage,2,Now);
               end;
             end;
           end;
        end;
        mbo.SetFieldValueAsBoolean('X_PriceSet',true);
        mBO.Save;
        TDynSiteForm(Self).ActiveDataSet.RefreshCurrentItem;
     end;
    end;
  end;
end;

procedure _InitSelf_PostHook(Self: TSiteForm);
var
  mMG: TMultiGrid;
  mFieldDef: TFieldDef;
  i, mLayout, mLine, mOrder: Integer;
  mMGCol: TNxMultiGridColumn;
  b: Boolean;

  procedure iPreparePosition(ALayout, ALine, ARequestPosition: Integer);
  var
    ii: Integer;
  begin
    for ii:=mMG.ColumnCount-1 downto 0 do
      if (mMG.Columns[ii].Layout = ALayout) and (mMG.Columns[ii].Line = ALine) and
        (mMG.Columns[ii].Order >= ARequestPosition) then
        mMG.Columns[ii].Order := mMG.Columns[ii].Order + 1;
  end;

begin
  mMG := TMultiGrid(NxFindChildControl(Self.GetSiteAppForm, 'grdRows'));
  if Assigned(mMG) then begin
    b := True;

    for i:=mMG.ColumnCount-1 downto 0 do
      if mMG.Columns[i].FieldName = 'X_OldMargin' then
        b := False;
    if b then begin
      mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'X_OldMargin', ftFloat, 0, False, 019);
      with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'X_OldMargin', False) do begin
        ReadOnly:= True;
        FieldName:= 'X_OldMargin';
        FieldKind:= fkData;
      end;
      iPreparePosition(0, 1, 9);
      mMGCol := TNxMultiGridColumn.Create(mMG.Owner);
      mMGCol.FieldName := 'X_OldMargin';
      mMGCol.Caption := 'Stará marže';
      mMGCol.ReadOnly := False;
      mMGCol.Kind := ckText;
      mMGCol.Elastic := True;
      mMGCol.Width := 80;
      mMGCol.Layout := 0;
      mMGCol.Line := 0;
      mMGCol.Order := 9;
      mMG.AddColumn(mMGCol);
    end;

    b := True;

    for i:=mMG.ColumnCount-1 downto 0 do
      if mMG.Columns[i].FieldName = 'X_Margin' then
        b := False;
    if b then begin
      mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'X_Margin', ftFloat, 0, False, 020);
      with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'X_Margin', False) do begin
        ReadOnly:= False;
        FieldName:= 'X_Margin';
        FieldKind:= fkData;
      end;
      iPreparePosition(0, 0, 10);
      mMGCol := TNxMultiGridColumn.Create(mMG.Owner);
      mMGCol.FieldName := 'X_Margin';
      mMGCol.Caption := 'Marže';
      mMGCol.ReadOnly := False;
      mMGCol.Kind := ckText;
      mMGCol.Elastic := True;
      mMGCol.Width := 80;
      mMGCol.Layout := 0;
      mMGCol.Line := 0;
      mMGCol.Order := 10;
      mMG.AddColumn(mMGCol);
    end;

    b := True;

    for i:=mMG.ColumnCount-1 downto 0 do
      if mMG.Columns[i].FieldName = 'X_SellPrice' then
        b := False;
    if b then begin
      mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'X_SellPrice', ftFloat, 0, False, 020);
      with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'X_SellPrice', False) do begin
        ReadOnly:= True;
        FieldName:= 'X_SellPrice';
        FieldKind:= fkData;
      end;
      iPreparePosition(0, 0, 11);
      mMGCol := TNxMultiGridColumn.Create(mMG.Owner);
      mMGCol.FieldName := 'X_SellPrice';
      mMGCol.Caption := 'Nová PC';
      mMGCol.ReadOnly := False;
      mMGCol.Kind := ckText;
      mMGCol.Elastic := True;
      mMGCol.Width := 80;
      mMGCol.Layout := 0;
      mMGCol.Line := 0;
      mMGCol.Order := 11;
      mMG.AddColumn(mMGCol);
    end;

  end;
end;

function FindColumnByFieldName(ASiteForm: TSiteForm; AFieldName: String): TNxMultiGridColumn;
var
  mMG: TMultiGrid;
  i: Integer;
begin
  Result := nil;
  mMG := TMultiGrid(NxFindChildControl(ASiteForm.GetSiteAppForm, 'grdRows'));
  if Assigned(mMG) then
    for i:=mMG.ColumnCount-1 downto 0 do
      if mMG.Columns[i].FieldName = AFieldName then
        Result := TNxMultiGridColumn(mMG.Columns[i]);
end;

function FindColumnByFieldName2(AMG: TMultiGrid; AFieldName: String): TNxMultiGridColumn;
var
  i: Integer;
begin
  Result := nil;
  if Assigned(AMG) then
    for i:=AMG.ColumnCount-1 downto 0 do
      if AMG.Columns[i].FieldName = AFieldName then
        Result := TNxMultiGridColumn(AMG.Columns[i]);
end;

function GetStorePrice_ID(AOS : TNxCustomObjectSpace; aStoreCard_ID, aPriceList_ID : string) : string;
const
  cSQL = 'SELECT ID FROM StorePrices WHERE StoreCard_ID=''%s'' and pricelist_id=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aStoreCard_ID, aPriceList_ID]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;


begin
end.
