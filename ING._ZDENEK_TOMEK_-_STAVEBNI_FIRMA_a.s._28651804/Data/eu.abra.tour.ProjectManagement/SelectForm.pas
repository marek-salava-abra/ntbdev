uses 'eu.abra.tour.ProjectManagement.Lib' , 'eu.abra.tour.ProjectManagement.ItemsGrid';
const cSQL =
'Select  id.id, BLD.Code as ObjektStavby, ' +
      ' CAT.Code||'+QuotedStr(' - ')+'||CAT.name as KrosKategorie, ' +
      'id.x_code as Polozka, trim(id.Text) as Text, id.quantity  as Rozpoctovano , id.DeliveredQuantity as Objednano,' +
      ' case when id.quantity < id.DeliveredQuantity then 0 else id.quantity - id.DeliveredQuantity end as Nerealizovano, ' +
      ' id.qunit as MJ, id.unitprice as CenaMJ, f.name as FirmName, id.CostPrice * case when id.quantity < id.DeliveredQuantity then 0 else id.quantity - id.DeliveredQuantity end  as PlanPrice, '  +
      ' case when id.quantity < id.DeliveredQuantity then 0 else id.quantity - id.DeliveredQuantity end * id.unitprice as NerealizovanoCZK, id.x_PoznamkaVelkaN  as NOTE' +
' from issuedoffers2 ID  '+
'join DefRollData BLD on BLD.ID=ID.X_Building_ID  '+
'join DefRollData CAT on CAT.ID=ID.X_KrosCategory_ID  '+
'left join firms f on f.id = id.x_planfirm_id ' +
'Where rowtype > 0 and ID.BusOrder_ID=%s ' ;

const cSQLSum =
'Select  sum( case when id.quantity < id.DeliveredQuantity then 0 else id.quantity - id.DeliveredQuantity end * id.unitprice ) as RES ' +
'from issuedoffers2 ID  '+
'join DefRollData BLD on BLD.ID=ID.X_Building_ID  '+
'join DefRollData CAT on CAT.ID=ID.X_KrosCategory_ID  '+
'Where rowtype > 0 and ID.BusOrder_ID=%s ' ;

const cSQLOrder = ' order by bld.code, id.x_code';


var  mFindDocsql : string;

function CreateFormFind (aSite : TDynSiteForm;  ) : TForm;
var
     pnMain, pnButton, pnfilter : TPanel;
    mGrid, mGridDL : TDBGrid;
    mEnable: boolean;
  //  mButton : TButton;
    mDataSource, mDataSourceItems,mDataSourceDL: TDataSource ;
    mDataSet,mDataSetDL : TMemoryDataset;
    mEditFilter : TEdit;
    mBO : TNxCustomBusinessobject;
    mItemsGrid : TMultiGrid;
    mField :TField;
begin
  mBO := aSite.CurrentObject;

  Result := TForm.Create(aSite);
  fBusOrderID :=  aSite.CurrentObject.GetFieldValueAsString('X_OrderBusOrder_ID');
  mDataSet := TMemoryDataset.Create(result);
  mDataSetDL := TMemoryDataset.Create(result);
  fDataSet := CreateMainDataSet(result);
  try
    with Result do begin
      Name := 'frmFilter';
      AutoSize := false;
      BorderStyle := bsSingle;
      Caption := 'Čerpání z rozpočtu '+  aSite.CurrentObject.GetFieldValueAsString('X_MasterBusOrder_ID.DisplayName');
      ClientWidth := 1800;
      ClientHeight := 900;
      Width := 1800;
      Height := 900;
      Color := clBtnFace;
      Font.Color := clWindowText;
      Font.Height := -11;
      Font.Name := 'MS Sans Serif';
    //  Font.Style := [fsBold];
      FormStyle := fsNormal;
      OldCreateOrder := False;
      Position := poScreenCenter;
      PixelsPerInch := 96;
  //    OnKeyDown := @KeyDownFind;
    end;
    pnButton := TPanel.Create(Result);
    pnButton.Name := 'pnButton';
    pnButton.Align := alRight;
    pnButton.Parent := Result;
    pnButton.Width := 200;
    pnButton.Caption := '';
    pnButton.BevelInner := bvNone;
    pnButton.BevelOuter := bvNone;

    pnFilter := TPanel.Create(Result);
    pnFilter.Name := 'pnFilter';
    pnFilter.Align := alTop;
    pnFilter.Parent := Result;
    pnFilter.Height := 60;
    pnFilter.Caption := '';
    pnFilter.BevelInner := bvNone;
    pnFilter.BevelOuter := bvNone;


    pnMain := TPanel.Create(Result);
    pnMain.Name := 'pnMain';
    pnMain.Top := 100;
    pnMain.Align := alClient;
    pnMain.Parent := Result;
//    pnMain.Width := 400;
    pnMain.Caption := '';
    pnMain.BevelInner := bvNone;
    pnMain.BevelOuter := bvNone;


    with TLabel.Create(Result) do
    begin
      Name := 'lblBuilding';
      Parent:= pnFilter;
      Left := 10;
      Top := 11;
      Width := 80;
      Caption := 'Stav. objekt';
    end;



    with TRollComboEdit.Create(Result) do
    begin
      Parent:= pnFilter;
      ClassID:= Roll_Buildings;
      ForcedField:= True;
      Prefilling:= pmNone;
      TextField:= 'Code';
      Parameters.Add('_Allowed='+GetAllowedBuildingValues(aSite.BaseObjectSpace, aSite.CurrentObject.GetFieldValueAsString('X_MasterBusOrder_ID') )); // Allowed
      Top:= 25+7;
      Left:= 10;
      Width := 70;
      Name:= 'cedBuilding';
      DataText := '0000000000';
    end;

    with TLabel.Create(Result) do
    begin
      Name := 'lblKros';
      Parent:= pnFilter;
      Left := 90;
      Top := 11;
      Width := 220;
      Caption := 'Kros kategorie';
    end;



    with TRollComboEdit.Create(Result) do
    begin
      Parent:= pnFilter;
      ClassID:= Roll_KrossCategories;
      ForcedField:= True;
      Prefilling:= pmNone;
      TextField:= 'Name';
      Top:= 25+7;
      Left:= 90;
      Width := 220;
      Name:= 'cedKros';
      DataText := '0000000000';
    end;

    with TLabel.Create(Result) do
    begin
      Name := 'lblFultext';
      Parent:= pnFilter;
      Left := 440;
      Top := 11;
      Width := 490;
      Caption := 'Fulltext (položka, text, poznámka):';
    end;


    with TEdit.Create(Result) do
    begin
      Name := 'edtFilter';
      Parent:= pnFilter;
      Left := 440;
      Top := 25+7;
      Width := 490;
      text := '';
    end;



    with TLabel.Create(Result) do
    begin
      Parent := pnFilter;
      Name := 'lblsupplier';
      Caption := 'Plánovaný dodavatel';
      Left := 1210;
      Top := 11;
      Width := 105;
      AutoSize := True;
    end;

  with TRollComboEdit.Create(Result) do
    begin
      Parent:= pnFilter;
      ClassID:= Roll_Firms;
      ForcedField:= True;
      Prefilling:= pmNone;
      TextField:= 'Name';
      Top:= 25+7;
      Left:= 1210 ;
      Width := 140;
      Name:= 'cedFirm';
  ///    DataText :=  aSite.CurrentObject.GetFieldValueAsString('Firm_ID') ;
      DataText :=  '0000000000' ;
    end;

    with TLabel.Create(Result) do
    begin
      Name := 'lblType';
      Parent:= pnFilter;
      Left := 1110;
      Top := 11;
      Width := 490;
      Caption := 'Stav čerpání:';
    end;
    with TComboBox.Create(Result) do
    begin
      Name := 'cbType';
      Parent := pnFilter;
      Left := 1110;
      Top := 25+7;
      Width := 95;
      Items.Add('Vše');
      Items.Add('Částečně');
      Items.Add('Vyčerpáno');
      Items.Add('Nečerpáno');
      Items.Add('Čerpatelné');
      Items.Add('Přečerpané');
      ItemIndex := 0 ;
    end;


    with TLabel.Create(Result) do
    begin
      Parent := pnFilter;
      Name := 'lblNotRealized';
      Caption := 'Nečerpáno';
      Left := 1370;
      Top := 25+11;
      Width := 105;
      AutoSize := True;
      Font.Style := [fsBold];
    end;

    with TNumEdit.Create(Result) do
    begin
      Name := 'edtNotRealized';
      Parent:= pnFilter;
      Left := 1480;
      Top := 25+7;
      Width := 80;
      HasButton := false;
      ReadOnly := true;
     Value :=
          NxIBStrToFloat(GetFirstSQLResult(
          format(cSQLSum,[ quotedStr( aSite.CurrentObject.GetFieldValueAsString('X_MasterBusOrder_ID'))]) ,aSite.BaseObjectSpace,'0'));
    end;

    with TButton.Create(Result)  do
    begin
      Name := 'btnRefresh';
      Caption := 'Občerstvit';
      Parent := pnFilter;
      Left := 940;
      Top := 25+5;
      Width := 75;
      Height := 25;
      Tag := ObjToInt( mDataSet  );
      OnClick  := @BtnRefreshOnClick;
      Click;
    end;

    with TButton.Create(Result)  do
    begin
      Name := 'btnClear';
      Caption := 'Vyčistit';
      Parent := pnFilter;
      Left := 1020;
      Top := 25+5;
      Width := 75;
      Height := 25;
      Tag := ObjToInt( mDataSet  );
      OnClick  := @BtnClearOnClick;
    end;

   with TLabel.Create(Result) do
    begin
      Parent := pnFilter;
      Name := 'lblOrdernum';
      Caption := aSite.CurrentObject.DisplayName;
      Left := 1600;
      Top := 17;
      Width := 80;
      AutoSize := True;
      Font.Style := [fsBold];
    end;

   with TLabel.Create(Result) do
    begin
      Parent := pnFilter;
      Name := 'lblOrdernumFirm';
      Caption := aSite.CurrentObject.GetFieldValueAsString('Firm_ID.Name');
      Left := 1600;
      Top := 17+20;
      Width := 80;
      AutoSize := True;
      Font.Style := [fsBold];
    end;

   with TLabel.Create(Result) do
    begin
      Parent := pnButton;
      Name := 'lblOrderValue';
      Caption := 'Hodnota OV:';
      Left := 10;
      Top := 11;
      Width := 80;
      AutoSize := True;
    end;
   with TLabel.Create(Result) do
    begin
      Parent := pnButton;
      Name := 'lblUsedValue';
      Caption := 'Čerpáno z ROZ:';
      Left := 10;
      Top := 37;
      Width := 80;
      AutoSize := True;
    end;
     with TLabel.Create(Result) do
    begin
      Parent := pnButton;
      Name := 'lblUsedPlanValue';
      Caption := 'Čerpáno v NC:';
      Left := 10;
      Top := 63;
      Width := 80;
      AutoSize := True;
    end;
    with TLabel.Create(Result) do
    begin
      Parent := pnButton;
      Name := 'lblRevenueValue';
      Caption := 'Plánovaný zisk:';
      Left := 10;
      Top := 89;
      Width := 80;
      AutoSize := True;
    end;

   with TNumEdit.Create(Result) do
    begin
      Name := 'edtOrderValue';
      Parent:= pnButton;
      Left := 100;
      Top := 7;
      Width := 90;
      HasButton := false;
      ReadOnly := true;
      Value := aSite.CurrentObject.GetFieldValueAsFloat('LocalAmountWithoutVAT') ;
    end;

    with TNumEdit.Create(Result) do
    begin
      Name := 'edtUsedValue';
      Parent:= pnButton;
      Left := 100;
      Top := 33;
      Width := 90;
      HasButton := false;
      ReadOnly := true;
    end;



  with TNumEdit.Create(Result) do
    begin
      Name := 'edtPlanValue';
      Parent:= pnButton;
      Left := 100;
      Top := 59;
      Width := 90;
      HasButton := false;
      ReadOnly := true;
    end;


  with TNumEdit.Create(Result) do
    begin
      Name := 'edtRevenueValue';
      Parent:= pnButton;
      Left := 100;
      Top := 85;
      Width := 90;
      HasButton := false;
      ReadOnly := true;
    end;


    with TButton.Create(Result)  do
    begin
      Name := 'btnAdd';
      Caption := 'Vybrat';
      Parent := pnButton;
      Left := 10;
      Top := 130;
      Width := 180;
      Height := 25;
      Tag := ObjToInt( mDataSet  );
      OnClick  := @BtnAddOnClick;
    end;

    with TButton.Create(Result)  do
    begin
      Name := 'btnAddMass';
      Caption := 'Vybrat hromadně';
      Parent := pnButton;
      Left := 10;
      Top := 160;
      Width := 180;
      Height := 25;
      Tag := ObjToInt( mDataSet  );
      OnClick  := @BtnAddMassOnClick;
    end;


    with TButton.Create(Result)  do
    begin
      Name := 'btnShowRelation';
      Caption := 'Zobrazit vazby';
      Parent := pnButton;
      Left := 10;
      Top := 190;
      Width := 180;
      Height := 25;
      Tag := ObjToInt( mDataSet  );
      OnClick  := @BtnShowRelationOnClick;
    end;

    // tvorba gridu = seznam priloh objednavky


    aSite.BaseObjectSpace.SQLSelect2( 'select a.description, dc.PathAndFileName , a.x_quantity as Quantity,cast(''30.12.1899'' as date)+ a.docdate$DATE as docdate '+
       ' from documents a JOIN DOCUMENTContents DC on a.id = dc.parent_id  join relations rel on rel.rightside_id = a.id  ' +
       ' where rel.rel_def = 632 and rel.leftside_id  = '+ QuotedStr(aSite.CurrentObject.OID)  ,mDataSetDL);
    mDataSourceDL := TDataSource.Create(result);
    mDataSourceDL.Name := 'dsDataSourceDL';
    mDataSourceDL.DataSet := mDataSetDL;


    if mDataSetDL.Active then
    begin
      mDataSetDL.First;
      mField := mDataSetDL.FieldByName('Quantity');
      RTTI.SetStrProp(mField, 'DisplayFormat', '0.0,');
      mField.EditMask :='';

      mGridDL := CreateDLGrid(result,pnButton);
      mGridDL.DataSource := mDataSourceDL;
      mGridDL.Tag := ObjToInt( mDataSetDL  );
    end;



    with TLabel.Create(Result) do
    begin
      Parent := pnButton;
      Name := 'lblUsedQuantityValue';
      Caption := 'Čerpané množství:';
      Left := 10;
      Top := 560;
      Width := 100;
      AutoSize := True;
    end;
    with TLabel.Create(Result) do
    begin
      Parent := pnButton;
      Name := 'lblDeliveredValue';
      Caption := 'Dodané množství:';
      Left := 10;
      Top := 589;
      Width := 100;
      AutoSize := True;
    end;

   with TNumEdit.Create(Result) do
    begin
      Name := 'edtUsedQuantityValue';
      Parent:= pnButton;
      Left := 120;
      Top := 556;
      Width := 70;
      HasButton := false;
      ReadOnly := true;
    end;

    with TNumEdit.Create(Result) do
    begin
      Name := 'edtDeliveredQuantityValue';
      Parent:= pnButton;
      Left := 120;
      Top := 585;
      Width := 70;
      HasButton := false;
      ReadOnly := true;
      Value :=   NxDefaultRound(UsedSummary(aSite,cSQLDeliveredQuantitySum));
    end;

    with TButton.Create(Result)  do
    begin
      Name := 'btnDelRelation';
      Caption := 'Smazat vazbu';
      Parent := pnButton;
      Left := 10;
      Top := pnButton.Height - 150;
      Width := 180;
      Height := 25;
      Tag := ObjToInt( mDataSet  );
      OnClick  := @BtnDelRelationOnClick;
    end;


    with TButton.Create(Result)  do
    begin
      Name := 'btnDelAllRelation';
      Caption := 'Smazat vybrané';
      Parent := pnButton;
      Left := 10;
      Top := pnButton.Height - 120;
      Width := 180;
      Height := 25;
      Tag := ObjToInt( mDataSet  );
      OnClick  := @BtnDelSelectedRelationOnClick;
    end;

    with TButton.Create(Result)  do
    begin
      Name := 'btnCancel';
      Caption := 'Zavřít';
      Parent := pnButton;
      Left := 10;
      Top := pnButton.Height - 60;
      Anchors := [akbottom] ;
      Width := 180;
      Height := 25;
      ModalResult := 2;
    end;

    if not mDataSet.Active then RaiseException('Neexistuje nabídka pro čerpání rozpočtu.');
    mDataSource := TDataSource.Create(result);
    mDataSource.Name := 'dsDataSource';
    mDataSource.DataSet := mDataSet;
    mGrid := CreateMainGrid(result,pnMain);
    mGrid.DataSource := mDataSource;
    mDataSourceItems := TDataSource.Create(result);
    mDataSourceItems.Name := 'dsItems';
    mDataSourceItems.DataSet := fDataSet;
    with TSplitter.Create(result) do
    begin
      Name := 'split1';
      Parent := pnMain;
      Top := 1;
      Align := alTop;
    end;
    with TMemo.Create(Result) do
    begin
      Name := 'memNote';
      Parent := pnMain;
      Top := 2;
      Align := alTop;
      DataSource := mDataSource;
      DataField := 'NOTE';
      ReadOnly := true;
      Enabled := false;
    end;



    CommUpdateDatasets(aSite.BaseObjectSpace);
    mItemsGrid := CreateMainMultiGrid(result, pnMain);
    mItemsGrid.DataSource := mDataSourceItems;
    MGSetEvents(mItemsGrid);
    CommUpdateInfo(mItemsGrid);
  except
    Result.Free;
    Result := nil;
    RaiseException(ExceptionMessage);
  end;
end;

procedure BtnAddOnClick(Sender: TComponent);
var mID, mLogInfo : string;
begin
 mID := '';
 mLogInfo := '';
 mID :=  AddItem(TMemoryDataSet( TDBGrid(Sender.owner.FindComponent('selgrid')).DataSource.DataSet), Sender.Site.BaseObjectSpace, false, mLogInfo);
 if mLogInfo <> '' then
   NxShowMessage('Čerpání rozpočtu', 'Nastala chyba '+ #13#10 + mLogInfo,mdError, false,TForm( Sender.Owner) );

end;


procedure BtnAddMassOnClick(Sender: TComponent);
var mGrid :TDBGrid;
    mList : TStringlist ;
    mLogInfo : string;
    i : integer;
begin
  try
    fRefresh := false;
    if not fDataSet.Active then
      fDataSet.Open;
    CommDSSetEvents(fDataSet, false);
    fDataSet.DisableControls;

    mList := tStringList.Create();
    mGrid := TDBGrid(Sender.owner.FindComponent('selgrid'));
    for i := 0 to  mGrid.SelectedRows.Count - 1 do
    begin
      mLogInfo := '';
      mGrid.DataSource.DataSet.GotoBookmark(((mGrid.SelectedRows.Items[i])));
      AddItem(TMemoryDataSet( TDBGrid(Sender.owner.FindComponent('selgrid')).DataSource.DataSet), Sender.Site.BaseObjectSpace, true, mLogInfo);
      if mLogInfo <> '' then mList.Add(mLogInfo);
    end;
  finally
    if mList.Count > 0 then
      NxShowMessage('Čerpání rozpočtu', 'Nastala chyba '+ #13#10 + mList.Text,mdError, false,TForm( Sender.Owner) );
    mList.Free;

    fDataSet.EnableControls;
    CommDSSetEvents(fDataSet, true);
    CommUpdateDatasets( Sender.Site.BaseObjectSpace); //TODO: SEPE check Site


  end;
end;

procedure BtnShowRelationOnClick(Sender: TComponent);
var mList : TStringList ;
begin
  mList := TStringList.Create();
  try
    Sender.Site.BaseObjectSpace.SQLSelect(
    'select q.code||''-''||a.ordnumber||''/''||p.code||''  -  ''||f.name||''  (''||a.description||''),  napojeno   ''||c.x_quantity||'' ''||c.x_qUnit||'' s cenou OV = ''||coalesce(nullif(a.LocalAmountWithoutVAT,0),a.X_AmountWithoutVat)||'' Kč.'' as RES ' +
    ' from crmactivities c join  issuedorders a  on c.busorder_id = a.x_orderbusorder_id join periods p on p.id = a.period_id '+
    ' join docqueues q on q.id = a.docqueue_id  join firms f on f.id = a.firm_id   ' +
    ' where c.x_issuedofferrow_id = '+ QuotedStr(TDBGrid(Sender.owner.FindComponent('selgrid')).DataSource.DataSet.FieldByName('ID').AsString)
     , mList);

   if mList.Count > 0 then
     ShowMessage('Napojené doklady'+  #13#10 + mList.Text , Sender.Site)
   else
     ShowMessage('Nejsou napojeny žádné doklady' , Sender.Site);
  finally
    mList.Free;
  end;
end;


procedure BtnDelRelationOnClick(Sender: TComponent);
begin
  fDataSet.Delete;
end;

procedure BtnDelSelectedRelationOnClick(Sender: TComponent);
var mGrid : TMultiGrid;
     i : integer;
begin
    mGrid := TMultiGrid(Sender.owner.FindComponent('grdItems'));
    for i := 0 to  mGrid.SelectedRows.Count - 1 do
    begin
      fDataSet.GotoBookmark(((mGrid.SelectedRows.Items[i])));
      fDataSet.Delete;
    end;
end;



procedure BtnRefreshOnClick(Sender: TComponent);
var mDataSet : TMemoryDataSet ;
    mControl :TControl;
    mText, mKrosID, mBuildingID, mSQL,mSQLSum,mFirmID, mSQLCond : string;
    i : integer;
    mField :TField;
    mID : string;
begin
  mDataSet :=  TMemoryDataSet(IntToObj( Sender.Tag )  );
  mDataSet.DisableControls;

  try
    try
      mID :='';
      if mDataSet.Active then
      begin
        mDataSet.Close;
        mID := mDataSet.FieldByName('ID').AsString;
      end;

      mDataSet.Open;
      mDataSet.Fields.Clear;

      msql:=  format(cSQL,[ quotedStr( Sender.DynSite.CurrentObject.GetFieldValueAsString('X_MasterBusOrder_ID'))]) ;
      mSQLCond := '';
      mText :=  uppercase(trim( TEdit(TButton(Sender ).owner.FindComponent('edtFilter')).Text));
      if mText <> '' then
        mSQLCond := mSQLCond +
        ' and ((Upper(id.x_code Collate PXW_CSY) LIKE '+QuotedStr('%'+mText+'%') + ' ESCAPE ''~'' ) ' +
        ' or (Upper(id.text Collate PXW_CSY) LIKE '+QuotedStr('%'+mText+'%') + ' ESCAPE ''~'' ) ' +
        ' or (Upper(id.x_PoznamkaVelkaN Collate PXW_CSY) LIKE '+QuotedStr('%'+mText+'%') + ' ESCAPE ''~'' )) ' ;



      mBuildingID :=  uppercase(trim( TRollComboEdit(TButton(Sender ).owner.FindComponent('cedBuilding')).DataText));
      if not NxIsEmptyOID(mBuildingID) then
        mSQLCond := mSQLCond + ' and( id.x_Building_ID =  '+QuotedStr(mBuildingID)+')' ;

      mKrosID :=  uppercase(trim( TRollComboEdit(TButton(Sender ).owner.FindComponent('cedKros')).DataText));
      if not NxIsEmptyOID(mKrosID) then
        mSQLCond := mSQLCond + ' and ( id.x_KrosCategory_ID =  '+QuotedStr(mKrosID)+')' ;

     mFirmID := uppercase(trim( TRollComboEdit(TButton(Sender ).owner.FindComponent('cedFirm')).DataText));
      if not NxIsEmptyOID(mFirmID) then
        mSQLCond := mSQLCond + ' and (   id.x_PlanFirm_ID =  '+QuotedStr(mFirmID)+
                  '   or id.x_planFirm_Id in (select x.id from firms x where x.firm_id = '+QuotedStr(mFirmID)+')) ' ;


      case TComboBox(TButton(Sender ).owner.FindComponent('cbType')).ItemIndex of
        1 : mSQLCond := mSQLCond + ' and  (id.deliveredquantity > 0) and (id.deliveredquantity < id.quantity) ' ;  //Částečně
        2 : mSQLCond := mSQLCond + ' and  (id.deliveredquantity > 0) and (id.deliveredquantity >= id.quantity) ';         //Realizováno
        3 : mSQLCond := mSQLCond + ' and  (id.deliveredquantity <= 0) and (id.quantity > 0) ';         //Nerealizováno
        4 : mSQLCond := mSQLCond + ' and  (id.deliveredquantity < id.quantity) ';         //Realizovatelné
        5 : mSQLCond := mSQLCond + ' and  (id.deliveredquantity > id.quantity) ';         //Přerealizovatelné
      end;

      TNumEdit(TButton(Sender ).owner.FindComponent('edtNotRealized')).Value :=
          NxIBStrToFloat(GetFirstSQLResult(
          format(cSQLSum,[ quotedStr( Sender.DynSite.CurrentObject.GetFieldValueAsString('X_MasterBusOrder_ID'))])+mSQLCond ,Sender.DynSite.BaseObjectSpace,'0'));

    finally
      Sender.Site.BaseObjectSpace.SQLSelect2( mSQL +mSQLCond + cSQLOrder  ,mDataSet);
      if mDataSet.Active then
      begin
        mDataSet.First;
        mField := mDataSet.FieldByName('Rozpoctovano');
        RTTI.SetStrProp(mField, 'DisplayFormat', '0.000,');
        mField.EditMask :='';
        mField := mDataSet.FieldByName('Objednano');
        RTTI.SetStrProp(mField, 'DisplayFormat', '0.000,');
        mField.EditMask :='';
        mField := mDataSet.FieldByName('Nerealizovano');
        RTTI.SetStrProp(mField, 'DisplayFormat', '0.000,');
        mField.EditMask :='';
        mField := mDataSet.FieldByName('CenaMJ');
        RTTI.SetStrProp(mField, 'DisplayFormat', '0.00,');
        mField.EditMask :='';
        mField := mDataSet.FieldByName('PlanPrice');
        RTTI.SetStrProp(mField, 'DisplayFormat', '0.00,');
        mField.EditMask :='';

        mField := mDataSet.FieldByName('NerealizovanoCZK');
        RTTI.SetStrProp(mField, 'DisplayFormat', '0.00,');
        mField.EditMask :='';

        while (not mDataSet.Eof) do
        begin
          if mID = mDataSet.FieldByName('ID').AsString then break;
          mDataSet.Next;
        end;
        if mDataSet.Eof then mDataSet.First;

        if Assigned(TForm(TButton(Sender ).owner).FindChildControl('memNote')) then
        with TMemo(TForm(TButton(Sender ).owner).FindChildControl('memNote')) do
        begin
          if DataField = '' then
          begin
            DataSource := mDataSet.DataSource;
            DataField := 'NOTE';
            Refresh;
          end;
        end;
      end
      else
        if Assigned(TForm(TButton(Sender ).owner).FindChildControl('memNote')) then
        with TMemo(TForm(TButton(Sender ).owner).FindChildControl('memNote')) do
        begin
          DataSource := nil;
          DataField := '';
        end;


    end;


  finally

    mDataSet.EnableControls;
  end;

end;

procedure BtnClearOnClick(Sender: TComponent);
begin
  try
    TEdit(TButton(Sender ).Parent.FindChildControl('edtFilter')).Text := '';
    TRollComboEdit(TButton(Sender ).Parent.FindChildControl('cedBuilding')).DataText := '0000000000';
    TRollComboEdit(TButton(Sender ).Parent.FindChildControl('cedKros')).DataText := '0000000000';
    TRollComboEdit(TButton(Sender ).Parent.FindChildControl('cedFirm')).DataText := '0000000000';
  finally
    BtnRefreshOnClick(Sender);
  end;


end;





procedure OnDblClick(Sender : TObject);
var mFileName : string;
begin

  mFileName := TMemoryDataSet( TDBGrid(Sender).DataSource.DataSet).FieldByName('PathAndFileName').AsString;
  if fileexists(mFileName) then
    ShellAPI.OpenFile(mFileName)
  else
    NxShowMessage( 'Otevření souboru','Soubor ' + mFileName + ' neexistuje.',mdError, false, TComponent(sender).Site);


end;



function CreateMainGrid(AOwner: TComponent; AParent: TWinControl): TDBGrid;
begin
  Result := TDBGrid.Create(AOwner);
  Result.Parent := AParent;
  Result.Align := alTop;
  Result.Height := 400;
  Result.ReadOnly := false;
  Result.Enabled := true;
  Result.MultiSelect := true;
  Result.Name := 'selgrid';
  Result.Options := [dgTitles, dgIndicator, dgColLines, dgRowLines, dgMultiSelect];
//  Result. := ssVertical;
  Result.NxOptions := 0;
  Result.Font.Size := Result.Font.Size + 1;
  Result.RowsHeight := Result.RowsHeight + 4;
 // Result.OnDblClick :=@OnDblClick;

//  Result.OnCellClick := @OnCellClick;



    with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'ObjektStavby';
      ReadOnly := True;
      Title.Caption := 'Objekt';
      Width := 70;
      Visible := True;
    end;

    with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'KrosKategorie';
      ReadOnly := True;
      Title.Caption := 'Kros kategorie';
      Width := 230;
      Visible := True;
    end;
   with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'Polozka';
      ReadOnly := True;
      Title.Caption := 'Položka';
      Width := 120;
      Visible := True;
    end;
       with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'Text';
      ReadOnly := True;
      Title.Caption := 'Text';
      Width := 500;
      Visible := True;
    end;
   with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'Rozpoctovano';
      ReadOnly := True;
      Title.Caption := 'Rozpočtováno';
      Width := 80;
      Visible := True;
    end;
  with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'Objednano';
      ReadOnly := True;
      Title.Caption := 'Čerpáno';
      Width := 80;
      Visible := True;
    end;
  with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'Nerealizovano';
      ReadOnly := True;
      Title.Caption := 'Nečerpáno';
      Width := 80;
      Visible := True;
    end;
   with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'MJ';
      ReadOnly := True;
      Title.Caption := 'MJ';
      Width := 30;
      Visible := True;
    end;


  with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'FirmName';
      ReadOnly := True;
      Title.Caption := 'Plán. dodavatel';
      Width := 140;
      Visible := True;
    end;

  with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'PlanPrice';
      ReadOnly := True;
      Title.Caption := 'Nečerpáno v Plan';
      Width := 110;
      Visible := True;
    end;

  with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'NerealizovanoCZK';
      ReadOnly := True;
      Title.Caption := 'Nečerpáno v Real';
      Width := 100;
      Visible := True;
    end;


end;


function CreateDLGrid(AOwner: TComponent; AParent: TWinControl): TDBGrid;
begin
  Result := TDBGrid.Create(AOwner);
  Result.Parent := AParent;
  Result.Top := 250;
  Result.Left := 10;
  Result.Height := 300;
  Result.Width := 180;
  Result.ReadOnly := false;
  Result.Enabled := true;
  Result.MultiSelect := false;
  Result.Name := 'DLgrid';
  Result.Options := [dgTitles, dgColLines, dgRowLines, dgColumnResize];
  Result.NxOptions := 0;
  Result.Font.Size := Result.Font.Size + 1;
  Result.RowsHeight := Result.RowsHeight + 4;
  Result.OnDblClick :=@OnDblClick;

//  Result.OnCellClick := @OnCellClick;



    with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'DocDate';
      ReadOnly := True;
      Title.Caption := 'Datum';
      Width := 70;
      Visible := True;
    end;

    with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'Description';
      ReadOnly := True;
      Title.Caption := 'Popis';
      Width := 140;
      Visible := True;
    end;

    with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'Quantity';
      ReadOnly := True;
      Title.Caption := 'Množ.';
      Width := 35;
      Visible := True;
    end;

end;



function AddItem(aDataSet :TMemoryDataset; aOS :TNxCustomObjectSpace; aisMass :boolean; var aLogString :string ):string;
var mBOAct, mBOOfferRow : TNxCustomBusinessObject;
begin
aLogString :='';
 try
  try
    mBOAct := aOS.CreateObject(Class_CRMActivity);
    mBOOfferRow := aOS.CreateObject(Class_IssuedOfferRow);
    mBOOfferRow.Load(aDataSet.FieldByName('ID').AsString,nil);
  // zjisteni, zda je volno podle ID radku nabidky
    if  mBOOfferRow.GetFieldValueAsFloat('Quantity') <= mBOOfferRow.GetFieldValueAsFloat('DeliveredQuantity') then
    begin
      if not aisMass then
      begin
        if NxMessageBox('Přečerpání řádku', 'Řádek je již přečerpán. Chcete založit řádek vazby s nulovým počtem ?',
              mdConfirm,mdbYesNo,0,nil, false, ADataSet.Owner.Site) <> mrYes then
        begin
          result := '';
          aLogString := 'Záznam ' + aDataSet.FieldByName('Polozka').AsString + ' není čerpatelný.';
          exit;
        end;
      end
      else
      begin
        result := '';
        aLogString := 'Záznam ' + aDataSet.FieldByName('Polozka').AsString + ' není čerpatelný.';
        exit;
      end;
    end;

    if not aisMass then
    begin
      fDataSet.First;
      CommDSSetEvents(fDataSet, false);
    end;
  //  aOS.StartTransaction(taReadCommited);
    try
      mBOAct.New;
      mBOAct.Prefill;
      mBOAct.SetFieldValueAsString('ActivityArea_ID','1100000101');
      mBOAct.SetFieldValueAsString('BusOrder_ID',fBusOrderID);
      mBOAct.SetFieldValueAsString('X_Building_ID', mBOOfferRow.GetFieldValueAsString('X_Building_ID'));
      mBOAct.SetFieldValueAsString('X_IssuedOfferTextRelation', mBOOfferRow.GetFieldValueAsString('X_Code'));
      if  mBOOfferRow.GetFieldValueAsFloat('Quantity') <= mBOOfferRow.GetFieldValueAsFloat('DeliveredQuantity') then
        mBOAct.SetFieldValueAsFloat('X_Quantity', 0)
      else
        mBOAct.SetFieldValueAsFloat('X_Quantity', mBOOfferRow.GetFieldValueAsFloat('Quantity') - mBOOfferRow.GetFieldValueAsFloat('DeliveredQuantity') );

      mBOAct.Save;
      result := mBOAct.OID;
      if (not aisMass) then
      begin
        fDataSet.Last;
        fDataSet.Append;
        fDataSet.FieldByName('ID').AsString := mBOAct.OID ;
        fDataSet.FieldByName('fldActNum').AsString := mBOAct.DisplayName ;
        fDataSet.FieldByName('fldBuildingName').AsString := mBOAct.GetFieldValueAsString('X_Building_ID.Code') ;
        fDataSet.FieldByName('fldKrosCategoryName').AsString := mBOAct.GetFieldValueAsString('X_KrosCategory_ID.Name') ;
        fDataSet.FieldByName('fldItemCode').AsString := mBOOfferRow.GetFieldValueAsString('X_Code') ;
        fDataSet.FieldByName('fldText').AsString := mBOAct.GetFieldValueAsString('Subject') ;
        fDataSet.FieldByName('fldQUnit').AsString := mBOAct.GetFieldValueAsString('X_QUnit') ;
        fDataSet.FieldByName('fldUnitPrice').AsFloat := mBOAct.GetFieldValueAsFloat('X_UnitPrice') ;

        fDataSet.FieldByName('fldQuantity').AsFloat := mBOAct.GetFieldValueAsFloat('X_Quantity') ;
        fDataSet.FieldByName('fldTotalPrice').AsFloat := mBOAct.GetFieldValueAsFloat('X_TotalPrice') ;
        fDataSet.FieldByName('fldIndex').AsString := mBOAct.OID  ;
        fDataSet.Post;
      end;
    finally
     // if aOS.InTransaction then
//        aOS.Commit;
      if not aisMass then
        CommDSSetEvents(fDataSet, true);
    end;
    if not aisMass then
      CommUpdateInfo(fDataSet, false);
  except
    aLogString :=  mBOOfferRow.GetFieldValueAsString('X_Building_ID.Code') + ' - ' + mBOOfferRow.GetFieldValueAsString('X_Code') + '  ' +  ExceptionMessage;
  end;
  finally
    mBOAct.Free;
    mBOOfferRow.Free;
  end;

end;



begin
end.

