uses 'eu.abra.tour.ProjectManagement.Lib';
const cSQL =
'Select  id.id, id.parent_id,  BLD.Code as ObjektStavby, ' +
      ' CAT.Code||'+QuotedStr(' - ')+'||CAT.name as KrosKategorie, ' +
      'id.x_code as Polozka, trim(id.Text) as Text, id.quantity  as Rozpoctovano , id.unitprice , id.DeliveredQuantity as Objednano,' +
      ' case when id.quantity < id.DeliveredQuantity then 100 when id.quantity = 0 then 0 else  cast(id.DeliveredQuantity/id.quantity as numeric (15,2)) * 100 end as Cerpano, ' +
      ' id.qunit as MJ, f.name as FirmName,id.X_PlanPrice as PlanPrice, id.LocalTAmountWithoutVAT as RozpoctovanoPrice,  '  +
      '  id.x_PoznamkaVelkaN  as NOTE' +
' from issuedoffers2 ID  '+
'join DefRollData BLD on BLD.ID=ID.X_Building_ID  '+
'join DefRollData CAT on CAT.ID=ID.X_KrosCategory_ID  '+
'left join firms f on f.id = id.x_planfirm_id '+
'left join (select x.x_issuedofferrow_id, sum(case when io.localamountwithoutvat = 0 then 1 else 0 end) as objbezceny from crmactivities x join issuedorders io on io.x_orderbusorder_id = x.busorder_id  '+
          ' where io.x_masterbusorder_id = %s and  x.activityarea_id = ''1100000101'' group by x.x_issuedofferrow_id order by x.x_issuedofferrow_id) xx on xx.x_issuedofferrow_id = id.id ' +
'Where rowtype = 2 and ID.BusOrder_ID=%s ' ;

const cSQLSum =
'Select  sum( case when id.quantity < id.DeliveredQuantity then 0 else id.quantity - id.DeliveredQuantity end * id.unitprice ) as RES ' +
'from issuedoffers2 ID  '+
'join DefRollData BLD on BLD.ID=ID.X_Building_ID  '+
'join DefRollData CAT on CAT.ID=ID.X_KrosCategory_ID  '+
'Where rowtype = 2 and ID.BusOrder_ID=%s  ' ;

const cSQLOrder = ' order by bld.code, id.x_code';

var  mFindDocsql : string;
     fBusOrderID : string;
     fRefresh :boolean;
function CreateFormUpdate (aSite : TBusRollSiteForm;  ) : TForm;
var
     pnMain, pnButton, pnfilter : TPanel;
    mGrid : TDBGrid;
    mEnable: boolean;
  //  mButton : TButton;
    mDataSource: TDataSource ;
    mDataSet : TMemoryDataset;
    mEditFilter : TEdit;
    mBO : TNxCustomBusinessobject;
begin
  mBO := aSite.CurrentObject;

  Result := TForm.Create(aSite);
  fBusOrderID :=  aSite.CurrentObject.OID;
  mDataSet := TMemoryDataset.Create(result);
  try
    with Result do begin
      Name := 'frmPricing';
      AutoSize := false;
      BorderStyle := bsSingle;
      Caption := 'Ocenění plánu '+  aSite.CurrentObject.DisplayName;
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
      Parameters.Add('_Allowed='+GetAllowedBuildingValues(aSite.BaseObjectSpace, aSite.CurrentObject.OID )); // Allowed
      Top:= 25+7;
      Left:= 10;
      Width := 80;
      Name:= 'cedBuilding';
      DataText := '0000000000';
    end;

    with TLabel.Create(Result) do
    begin
      Name := 'lblKros';
      Parent:= pnFilter;
      Left := 100;
      Top := 11;
      Width := 240;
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
      Left:= 100;
      Width := 240;
      Name:= 'cedKros';
      DataText := '0000000000';
    end;

    with TLabel.Create(Result) do
    begin
      Name := 'lblFultext';
      Parent:= pnFilter;
      Left := 400;
      Top := 11;
      Width := 490;
      Caption := 'Fulltext (položka, text, poznámka):';
    end;


    with TEdit.Create(Result) do
    begin
      Name := 'edtFilter';
      Parent:= pnFilter;
      Left := 400;
      Top := 25+7;
      Width := 490;
      text := '';
    end;


    with TButton.Create(Result)  do
    begin
      Name := 'btnRefresh';
      Caption := 'Občerstvit';
      Parent := pnFilter;
      Left := 910;
      Top := 25+5;
      Width := 95;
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
      Left := 1015;
      Top := 25+5;
      Width := 95;
      Height := 25;
      Tag := ObjToInt( mDataSet  );
      OnClick  := @BtnClearOnClick;
    end;

    with TLabel.Create(Result) do
    begin
      Parent := pnFilter;
      Name := 'lblsupplier';
      Caption := 'Plánovaný dodavatel';
      Left := 1150;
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
      Left:= 1150 ;
      Width := 140;
      Name:= 'cedFirm';
      DataText := '0000000000';
    end;



    with TLabel.Create(Result) do
    begin
      Name := 'lblType';
      Parent:= pnFilter;
      Left := 1315;
      Top := 11;
      Width := 490;
      Caption := 'Stav čerpání/ocenění:';
    end;
    with TComboBox.Create(Result) do
    begin
      Name := 'cbType';
      Parent := pnFilter;
      Left := 1315;
      Top := 25+7;
      Width := 150;
      Items.Add('Vše');
      Items.Add('Neoceněno, vše');
      Items.Add('Neoceněno, nečerpáno');
      Items.Add('Neoceněno, čerpáno');
      Items.Add('Oceněno, vše');
      Items.Add('Oceněno, nečerpáno');
      Items.Add('Oceněno, čerpáno');
      ItemIndex := 0 ;
    end;


   with TLabel.Create(Result) do
    begin
      Parent := pnFilter;
      Name := 'lblOrdernum';
      Caption := aSite.CurrentObject.GetFieldValueAsString('IssuedOffer_ID.DisplayName');
      Left := 1630;
      Top := 17+10;
      Width := 80;
      AutoSize := True;
      Font.Style := [fsBold];
    end;

   with TLabel.Create(Result) do
    begin
      Parent := pnButton;
      Name := 'lblOrderValue';
      Caption := 'Rozpočet:';
      Left := 10;
      Top := 11;
      Width := 80;
      AutoSize := True;
    end;
   with TLabel.Create(Result) do
    begin
      Parent := pnButton;
      Name := 'lblRevenuePlanValue';
      Caption := 'Plánovaný zisk:';
      Left := 10;
      Top := 37;
      Width := 80;
      AutoSize := True;
    end;
  {  with TLabel.Create(Result) do
    begin
      Parent := pnButton;
      Name := 'lblRevenueOrderValue';
      Caption := 'Zisk z OV:';
      Left := 10;
      Top := 63;
      Width := 80;
      AutoSize := True;
    end;}

   with TNumEdit.Create(Result) do
    begin
      Name := 'edtOrderValue';
      Parent:= pnButton;
      Left := 100;
      Top := 7;
      Width := 90;
      HasButton := false;
      ReadOnly := true;
      Value := aSite.CurrentObject.GetFieldValueAsFloat('IssuedOffer_ID.LocalAmountWithoutVAT') ;
    end;

    with TNumEdit.Create(Result) do
    begin
      Name := 'edtRevenueValue';
      Parent:= pnButton;
      Left := 100;
      Top := 33;
      Width := 90;
      HasButton := false;
      ReadOnly := true;
      Value := TNumEdit(pnButton.FindChildControl('edtOrderValue')).Value  -  GetSumNC(aSite);
    end;

 { with TNumEdit.Create(Result) do
    begin
      Name := 'edtRevenueOrderValue';
      Parent:= pnButton;
      Left := 100;
      Top := 59;
      Width := 90;
      HasButton := false;
      ReadOnly := true;
      Value := GetSumFromOV (aSite);
    end;
  }

    with TButton.Create(Result)  do
    begin
      Name := 'btnEdit';
      Caption := 'Upravit';
      Parent := pnButton;
      Left := 10;
      Top := 100;
      Width := 180;
      Height := 25;
      Tag := ObjToInt( mDataSet  );
      OnClick  := @BtnEditOnClick;
    end;

    with TButton.Create(Result)  do
    begin
      Name := 'btnClone';
      Caption := 'Rozdělit';
      Parent := pnButton;
      Left := 10;
      Top := 130;
      Width := 180;
      Height := 25;
      Tag := ObjToInt( mDataSet  );
      OnClick  := @BtnCloneOnClick;
    end;

    with TButton.Create(Result)  do
    begin
      Name := 'btnAddMass';
      Caption := 'Ocenit';
      Parent := pnButton;
      Left := 10;
      Top := 160;
      Width := 180;
      Height := 25;
      Tag := ObjToInt( mDataSet  );
      OnClick  := @BtnSetPriceMassOnClick;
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

    with TButton.Create(Result)  do
    begin
      Name := 'btnDelAllRelation';
      Caption := 'Zrušit vybrané';
      Parent := pnButton;
      Left := 10;
      Top := 220;
      Width := 180;
      Height := 25;
      Tag := ObjToInt( mDataSet  );
      OnClick  := @BtnDelSelectedPriceOnClick;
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

    if not mDataSet.Active then RaiseException('Neexistuje nabídka pro ocenění rozpočtu.');
    mDataSource := TDataSource.Create(result);
    mDataSource.Name := 'dsDataSource';
    mDataSource.DataSet := mDataSet;
    mGrid := CreateMainGrid(result,pnMain);
    mGrid.DataSource := mDataSource;
    with TSplitter.Create(result) do
    begin
      Name := 'split1';
      Parent := pnMain;
      Top := 1;
      Align := alBottom;
    end;
    with TMemo.Create(Result) do
    begin
      Name := 'memNote';
      Parent := pnMain;
      Top := 2;
      Align := alBottom;
      DataSource := mDataSource;
      DataField := 'NOTE';
      ReadOnly := true;
      Enabled := false;
    end;



  except
    Result.Free;
    Result := nil;
    RaiseException(ExceptionMessage);
  end;
end;

function GetSumNC (aSite :TBusRollsiteForm) : real;
var mValue : real;
begin
  mValue := NxIBStrToFloat(GetFirstSQLResult(
    'select sum(d.planprice) from TOMEK_PLAN d where d.mainbusorder_id = ' + quotedStr(aSite.CurrentObject.OID) ,
  aSite.BaseObjectSpace,'0'));
  result  := mValue;
end;



procedure BtnShowRelationOnClick(Sender: TComponent);
var mList : TStringList ;
begin
  mList := TStringList.Create();
  try
    Sender.Site.BaseObjectSpace.SQLSelect(
    'select max(q.code)||''-''||max(a.ordnumber)||''/''||max(p.code)||''  -  ''||max(f.name)||''  (''||max(a.description)||''),'+
          '''||case when max(a.closed) = ''A'' then '' (ve stavu uzavřeno)'' else ''''end||''  napojeno   ''||max(c.x_quantity)||'' ''||max(c.x_qUnit)||'' s cenou OV = ''||max(coalesce(nullif(a.LocalAmountWithoutVAT,0),a.x_amountwithoutvat)||'' Kč., napojené náklady ''||' +
          'coalesce((select sum(gl.amount) from generalledgersingle_view gl join accounts ac on ac.id = gl.account_id where gl.busorder_id = a.x_orderbusorder_id and ac.accounttype = ''C''),0)||'' Kč.'' '+
          '  as RES ' +
    ' from crmactivities c join  issuedorders a  on c.busorder_id = a.x_orderbusorder_id join periods p on p.id = a.period_id '+
    ' join docqueues q on q.id = a.docqueue_id  join firms f on f.id = a.firm_id   ' +
    ' where c.x_issuedofferrow_id = '+ QuotedStr(TDBGrid(Sender.owner.FindComponent('selgrid')).DataSource.DataSet.FieldByName('ID').AsString) + ' group by a.x_orderbusorder_id'
     , mList);




   if mList.Count > 0 then
     ShowMessage('Napojené doklady'+  #13#10 + mList.Text , Sender.Site)
   else
     ShowMessage('Nejsou napojeny žádné doklady' , Sender.Site);
  finally
    mList.Free;
    BtnRefreshOnClick(Sender);
  end;
end;


procedure BtnEditOnClick(Sender: TComponent);
var mForm : TForm;
    mDataSet : TMemoryDataset;
    mBO, mBODoc : TNxCustomBusinessobject;
    mBOColl : TNxCustomBusinessMonikerCollection;
begin
  mDataSet := TMemoryDataSet( TDBGrid(Sender.owner.FindComponent('selgrid')).DataSource.DataSet);
  mBODoc := Sender.Site.BaseObjectSpace.CreateObject(Class_IssuedOffer);
  mBODoc.Load(mDataSet.FieldByname('Parent_ID').AsString,nil);
  mBOColl := mBODoc.GetLoadedCollectionMonikerForFieldCode(mBODoc.GetFieldCode('Rows'));
  mBO := mBOColl.BusinessObject[mBOColl.IndexOfOID(mDataSet.FieldByname('ID').AsString)];
  if Assigned(mBO) then
  try
    mForm := CloneForm(Sender.BusRollSite, mBO, false);
    if mForm.ShowModal(Sender.Site) = mROK then
    begin
      if SaveOfferItem(mBO,'', mForm) then
      begin
        mBODoc.Save;
        BtnRefreshOnClick(Sender);
      end;
    end;
  finally
    mForm.Free;
    mBODoc.FRee;
  end;
end;


function SaveOfferItem(aBO : TNxCustomBusinessObject; aPrefix : string; aForm :TForm) :boolean;
var mPanel : TComponent;
begin
  result := true;
  try
    mPanel := aForm.FindComponent('pnMain');

   aBO.SetFieldValueAsString('X_Building_ID', TRollComboEdit(mPanel.FindComponent('ed_'+ aPrefix +'Building')).DataText);
   aBO.SetFieldValueAsString('X_KrosCategory_ID', TRollComboEdit(mPanel.FindComponent('ed_'+ aPrefix +'KrosCategory')).DataText);
   aBO.SetFieldValueAsString('X_PlanFirm_ID', TRollComboEdit(mPanel.FindComponent('ed_'+ aPrefix +'Supplier')).DataText);
   aBO.SetFieldValueAsString('X_Code', TEdit(mPanel.FindComponent('ed_'+ aPrefix +'Code')).Text);
   aBO.SetFieldValueAsString('Text', TEdit(mPanel.FindComponent('ed_'+ aPrefix +'Text')).Text);
   aBO.SetFieldValueAsString('X_PoznamkaVelkaN', TMemo(mPanel.FindComponent('ed_'+ aPrefix +'Note')).Text);
   aBO.SetFieldValueAsFloat('Quantity',  TNumEdit(mPanel.FindComponent('ed_'+ aPrefix +'Quantity')).Value);
   aBO.SetFieldValueAsString('QUnit', TEdit(mPanel.FindComponent('ed_'+ aPrefix +'QUnit')).Text);
   aBO.SetFieldValueAsFloat('UnitPrice',  TNumEdit(mPanel.FindComponent('ed_'+ aPrefix +'UnitPrice')).Value);
   aBO.SetFieldValueAsFloat('X_PlanPrice',  TNumEdit(mPanel.FindComponent('ed_'+ aPrefix +'PlanTotalPrice')).Value);
  except
    result := false;
  end;
end;


procedure BtnCloneOnClick(Sender: TComponent);
var mForm : TForm;
    mDataSet : TMemoryDataset;
    mBO,mBONewOne,  mBODoc : TNxCustomBusinessobject;
    mBOColl : TNxCustomBusinessMonikerCollection;
   i : integer;
begin
  mDataSet := TMemoryDataSet( TDBGrid(Sender.owner.FindComponent('selgrid')).DataSource.DataSet);
  mBODoc := Sender.Site.BaseObjectSpace.CreateObject(Class_IssuedOffer);
  mBODoc.Load(mDataSet.FieldByname('Parent_ID').AsString,nil);
  mBOColl := mBODoc.GetLoadedCollectionMonikerForFieldCode(mBODoc.GetFieldCode('Rows'));
  mBO := mBOColl.BusinessObject[mBOColl.IndexOfOID(mDataSet.FieldByname('ID').AsString)];
  if Assigned(mBO) then
  try
    mForm := CloneForm(Sender.BusRollSite, mBO, true);
    if mForm.ShowModal(Sender.Site) = mROK then
    begin
      i:= mBO.GetFieldValueAsInteger('PosIndex');
      mBONewOne := mBOColl.AddNewObject;
      mBONewOne.Prefill;
      mBONewOne.SetFieldValueAsInteger('posIndex',i+1);
      mBONewOne.SetFieldValueAsInteger('RowType',2);
      mBONewOne.SetFieldValueAsString('Division_ID', mBO.GetFieldValueAsString('Division_ID'));
      mBONewOne.SetFieldValueAsString('BusOrder_ID', mBO.GetFieldValueAsString('BusOrder_ID'));
      mBONewOne.SetFieldValueAsString('VatRate_ID', mBONewOne.GetFieldValueAsString('BusOrder_ID.X_VatRate_ID'));
      if mBONewOne.GetFieldValueAsBoolean('BusOrder_ID.X_TransferedVAT') then
      begin
        mBONewOne.SetFieldValueAsInteger('VATMode',1);
        mBONewOne.SetFieldValueAsString('DRCArticle_ID','1100000000')
      end;

      if SaveOfferItem(mBONewOne,'Clone', mForm) then
      begin
        if SaveOfferItem(mBO,'', mForm) then
        begin
          mBODoc.Save;
          BtnRefreshOnClick(Sender)
        end;
      end;
    end;

  finally
    mForm.Free;
    mBODoc.FRee;
  end;
end;

function  SetPriceForm(aSite : TSiteForm; var edSupplier :TRollComboEdit ;var edPriceValue :TnumEdit;aValue, aQuantity : real;aPocet :integer) : tForm;
var
    pnMain,pnButton  : TPanel;
begin


  Result := TForm.Create(aSite);
  try
    with Result do begin
      Name := 'frmSetPrice';
      AutoSize := false;
      BorderStyle := bsSingle;
      Caption := 'Ocenění ' + inttostr(aPocet) + ' položek .';
      ClientWidth := 450;
      ClientHeight := 300;
      Width := 450;
      Height := 300;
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
    pnButton.Align := alBottom;
    pnButton.Parent := Result;
    pnButton.Height := 50;
    pnButton.Caption := '';
    pnButton.BevelInner := bvNone;
    pnButton.BevelOuter := bvNone;

    pnMain := TPanel.Create(Result);
    pnMain.Name := 'pnMain';
    pnMain.Top := 100;
    pnMain.Align := alClient;
    pnMain.Parent := Result;
//    pnMain.Width := 400;
    pnMain.Caption := '';
    pnMain.BevelInner := bvNone;
    pnMain.BevelOuter := bvNone;
    with CreateNumEdit('Source','Rozpočtováno',aValue,10,10,300,150,pnMain) do
    begin
     Enabled := false;
     Value :=  aValue;
    end;


    edSupplier :=  CreateBussRollEdit('Supplier','Dodavatel',Roll_Firms,'Name','0000000000',10,40,420,150,pnMain);
    edSupplier.DataText := '0000000000';
    CreateNumEdit('PlanPriceUnit','Plánovaná cena / MJ',0,10,70,300,150,pnMain).OnExit := @OnChangePrice;
    CreateNumEdit('PlanQuantity','Plánovaný počet MJ'        ,aQuantity,10,100,300,150,pnMain).Enabled := false;
    edPriceValue := CreateNumEdit('PlanPriceTotal','Plánovaná cena celkem  ',0,10,130,300,150,pnMain);
    edPriceValue.OnExit := @OnChangePrice;

    with TButton.Create(Result)  do
    begin
      Name := 'btnOK';
      Caption := 'Uložit';
      Parent := pnButton;
      Left := 110;
      Top := 10;
      Width := 100;
      Height := 25;
      ModalResult := mrOK;
    end;


    with TButton.Create(Result)  do
    begin
      Name := 'btnCancel';
      Caption := 'Zrušit';
      Parent := pnButton;
      Left := 250;
      Top := 10;
      Width := 100;
      Height := 25;
      ModalResult := mrCancel;
    end;


 except
    Result.Free;
    Result := nil;
    RaiseException(ExceptionMessage);
  end;
end;



procedure OnChangePrice(sender:TComponent);
begin
  if Sender.name = 'ed_PlanPriceUnit' then
    TNumEdit(Sender.owner.FindComponent('ed_PlanPriceTotal')).Value := TNumEdit(Sender).Value * TNumEdit(Sender.owner.FindComponent('ed_PlanQuantity')).Value
  else
    TNumEdit(Sender.owner.FindComponent('ed_PlanPriceUnit')).Value := TNumEdit(Sender).Value / TNumEdit(Sender.owner.FindComponent('ed_PlanQuantity')).Value;
end;





procedure BtnSetPriceMassOnClick(Sender: TComponent);
var mGrid :TDBGrid;
    mList : TStringlist ;
    mLogInfo : string;
var mForm : TForm;
    edSupplier : TRollComboEdit;
    edPriceValue : TnumEdit;
    mDataSet : TMemoryDataset;
    i : integer;
    mValue, mPocet : real;
begin
  try
    mList := tStringList.Create();
    mGrid := TDBGrid(Sender.owner.FindComponent('selgrid'));
    mValue := 0;
    mPocet := 0;
    for i := 0 to  mGrid.SelectedRows.Count - 1 do
    begin
      mLogInfo := '';
      mGrid.DataSource.DataSet.GotoBookmark(((mGrid.SelectedRows.Items[i])));
      mList.Add(mGrid.Datasource.DataSet.FieldByName('ID').AsString);
      mValue :=  mValue + mGrid.Datasource.DataSet.FieldByName('RozpoctovanoPrice').AsFloat;
      mPocet := mPocet + mGrid.Datasource.DataSet.FieldByName('Rozpoctovano').AsFloat;

    end;

    mForm := SetPriceForm(Sender.Site, edSupplier, edPriceValue, mValue,mPocet, mGrid.SelectedRows.Count);

    if mForm.ShowModal(Sender.Site) = mROK then
    begin
      SetPrice(Sender.Site.BaseObjectSpace,edSupplier.DataText, edPriceValue.Value, mValue, mList);
      BtnRefreshOnClick(Sender);
    end;

  finally
    mList.Free;
    mForm.Free;
  end;
end;


procedure SetPrice(aOS: TNxcustomObjectSpace;aFirmID: string; aPlanPrice, aSourcePrice : real; aList : tStringList);
var i : Integer;
    mBO : TNxCustomBusinessObject;
begin
  try
    mBO := aOs.CreateObject(Class_IssuedOfferRow);
    for i := 0 to aList.Count - 1 do
    begin
      mBO.Load(aList[i],nil);
      mBO.SetfieldValueAsString('X_PlanFirm_ID',aFirmID );
      if asourcePrice = 0 then
        mBO.SetFieldvalueAsFloat('X_PlanPrice', aPlanPrice )
      else
        mBO.SetFieldvalueAsFloat('X_PlanPrice', aPlanPrice * (mBO.GetFieldValueAsFloat('LocalTAmountWithoutVAT') / aSourcePrice));
      mBO.Save;
    end;
  finally
   mBo.Free;
  end;
end;



procedure BtnDelPriceOnClick(Sender: TComponent);
var mID, mLogInfo : string;
    mDataSet : TMemoryDataset;


begin
  try
    mDataSet := TMemoryDataSet( TDBGrid(Sender.owner.FindComponent('selgrid')).DataSource.DataSet);
    DeletePrice(mDataSet, Sender.Site.BaseObjectSpace);
  finally
    BtnRefreshOnClick(Sender);
  end;
end;

procedure DeletePrice( aDataSet:TDataSet; aOS: TNxCustomObjectSpace);
var mBO : TNxCustomBusinessObject;
begin
  try
    mBO := aOS.CreateObject(Class_IssuedOfferRow);
    mBO.Load(aDataSet.FieldByName('ID').AsString, nil);
    mBO.SetFieldValueAsString('X_PlanFirm_ID','0000000000');
    mBO.SetFieldValueAsFloat('X_PlanPrice',0);
    mBO.Save;
  finally
    mBO.Free;
  end;
end;

procedure BtnDelSelectedPriceOnClick(Sender: TComponent);
var mGrid :TDBGrid;
    i : integer;
begin
  try
    mGrid := TDBGrid(Sender.owner.FindComponent('selgrid'));
    for i := 0 to  mGrid.SelectedRows.Count - 1 do
    begin
      mGrid.DataSource.DataSet.GotoBookmark(((mGrid.SelectedRows.Items[i])));
      DeletePrice(mGrid.DataSource.DataSet, Sender.Site.BaseObjectSpace);
    end;
  finally
    BtnRefreshOnClick(Sender);
  end;
end;




procedure BtnRefreshOnClick(Sender: TComponent);
var mDataSet : TMemoryDataSet ;
    mControl :TControl;
    mNumEdit : TNumEdit;
    mText, mKrosID, mBuildingID, mFirmID, mSQL,mSQLSum, mSQLCond, mID : string;
    i : integer;
    mField :TField;
begin
  mDataSet :=  TMemoryDataSet(IntToObj( Sender.Tag )  );
  mDataSet.DisableControls;


  try
    try
      mID := '';
      if mDataSet.Active then
      begin
        mID := mDataSet.FieldByName('ID').AsString;
        mDataSet.Close;
      end;

      mDataSet.Open;
      mDataSet.Fields.Clear;

      msql:=  format(cSQL,[ quotedStr( Sender.BusRollSite.CurrentObject.OID), quotedStr( Sender.BusRollSite.CurrentObject.OID)]) ;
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
        mSQLCond := mSQLCond + ' and ( id.x_PlanFirm_ID =  '+QuotedStr(mFirmID)+
                  '   or id.x_planFirm_Id in (select x.firm_id from firms x where x.id = '+QuotedStr(mFirmID)+')) ' ;





      case TComboBox(TButton(Sender ).owner.FindComponent('cbType')).ItemIndex of
        1 : mSQLCond := mSQLCond + ' and  ((id.X_PlanPrice = 0) and (coalesce(xx.objbezceny,1) > 0))  ' ;  // neoceneno,  vše
        2 : mSQLCond := mSQLCond + ' and  ((id.X_PlanPrice = 0) and (coalesce(xx.objbezceny,1) > 0)) and (id.deliveredquantity < id.quantity ) ' ;  // neoceneno,  necerpano
        3 : mSQLCond := mSQLCond + ' and  ((id.X_PlanPrice = 0) and (coalesce(xx.objbezceny,1) > 0)) and (id.deliveredquantity   >= id.quantity ) ' ;  // neoceneno,  cerpano
        4 : mSQLCond := mSQLCond + ' and  ((id.X_PlanPrice > 0) or ((coalesce(xx.objbezceny,0) = 0) and (id.deliveredquantity   >= id.quantity  ) ))   ' ;  // oceneno,  vše
        5 : mSQLCond := mSQLCond + ' and  (id.X_PlanPrice > 0)  and (id.deliveredquantity  < id.quantity  ) ' ;  // oceneno,  necerpano
        6 : mSQLCond := mSQLCond + ' and  ((id.X_PlanPrice > 0) or (coalesce(xx.objbezceny,0) = 0)) and (id.deliveredquantity   >= id.quantity  ) ' ;  // oceneno,  cerpano
      end;

 {     TNumEdit(TButton(Sender ).Parent.FindChildControl('edtNotRealized')).Value :=
          NxIBStrToFloat(GetFirstSQLResult(
          format(cSQLSum,[ quotedStr( Sender.BusRollSite.CurrentObject.OID)])+mSQLCond ,Sender.BusRollSite.BaseObjectSpace,'0'));
  }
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
        mField := mDataSet.FieldByName('Cerpano');
        RTTI.SetStrProp(mField, 'DisplayFormat', '0.000,');
        mField.EditMask :='';
        mField := mDataSet.FieldByName('PlanPrice');
        RTTI.SetStrProp(mField, 'DisplayFormat', '0.00,');
        mField.EditMask :='';
        mField := mDataSet.FieldByName('RozpoctovanoPrice');
        RTTI.SetStrProp(mField, 'DisplayFormat', '0.00,');
        mField.EditMask :='';
        mField := mDataSet.FieldByName('UnitPrice');
        RTTI.SetStrProp(mField, 'DisplayFormat', '0.000,');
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
    mControl := TForm(mDataSet.Owner).FindChildControl('pnButton');
    if Assigned (mControl) then
    begin
      if Assigned( mControl.Owner.FindComponent('edtRevenueValue'))  then
      begin
        mNumEdit := TNumEdit(  mControl.Owner.FindComponent('edtRevenueValue'));
        if Assigned(mNumEdit) and Assigned( mControl.Owner.FindComponent('edtOrderValue')) then
          mNumEdit.Value :=   TNumEdit(mControl.Owner.FindComponent('edtOrderValue')).Value -  GetSumNC(Sender.BusRollSite);
      end;
    end;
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




function CreateMainGrid(AOwner: TComponent; AParent: TWinControl): TDBGrid;
begin
  Result := TDBGrid.Create(AOwner);
  Result.Parent := AParent;
  Result.Align := alClient;
//  Result.Height := 400;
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
      Width := 80;
      Visible := True;
    end;

    with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'KrosKategorie';
      ReadOnly := True;
      Title.Caption := 'Kros kategorie';
      Width := 200;
      Visible := True;
    end;
   with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'Polozka';
      ReadOnly := True;
      Title.Caption := 'Položka';
      Width := 100;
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
      Title.Caption := 'Množství';
      Width := 70;
      Visible := True;
    end;
  with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'UnitPrice';
      ReadOnly := True;
      Title.Caption := 'J. Cena';
      Width := 80;
      Visible := True;
    end;
   with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'MJ';
      ReadOnly := True;
      Title.Caption := 'MJ';
      Width := 40;
      Visible := True;
    end;
   with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'RozpoctovanoPrice';
      ReadOnly := True;
      Title.Caption := 'Rozpočtováno Kč';
      Width := 80;
      Visible := True;
    end;
  with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'FirmName';
      ReadOnly := True;
      Title.Caption := 'Plánovaný dod.';
      Width := 150;
      Visible := True;
    end;
  with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'PlanPrice';
      ReadOnly := True;
      Title.Caption := 'Plán Kč.';
      Width := 80;
      Visible := True;
    end;
  with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'Objednano';
      ReadOnly := True;
      Title.Caption := 'Čerpáno do OV';
      Width := 80;
      Visible := True;
    end;
  with Result.Columns.Add do
    begin
      Expanded := False;
      FieldName := 'Cerpano';
      ReadOnly := True;
      Title.Caption := 'Čerpáno v %';
      Width := 80;
      Visible := True;
    end;

end;



function  CloneForm(aSite : TBusRollSiteForm; aBO : TNxCustombusinessObject; aClone :boolean) : tForm;
var
    pnMain,pnButton  : TPanel;

begin


  Result := TForm.Create(aSite);

  try
    with Result do begin
      Name := 'frmClonePrice';
      AutoSize := false;
      BorderStyle := bsSingle;
      if aClone then
      begin
        Caption := 'Rozdělení '  + ' položky ' + aBO.GetfieldValueAsString('X_Code')  ;
        ClientWidth := 1000;
        Width := 1000;
      end
      else
      begin
        Caption := 'Oprava '  + ' položky ' + aBO.GetfieldValueAsString('X_Code')  ;
        ClientWidth := 500;
        Width := 500;
      end;
      ClientHeight := 580;
      Height := 580;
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
    pnButton.Align := alBottom;
    pnButton.Parent := Result;
    pnButton.Height := 50;
    pnButton.Caption := '';
    pnButton.BevelInner := bvNone;
    pnButton.BevelOuter := bvNone;

    pnMain := TPanel.Create(Result);
    pnMain.Name := 'pnMain';
    pnMain.Top := 100;
    pnMain.Align := alClient;
    pnMain.Parent := Result;
//    pnMain.Width := 400;
    pnMain.Caption := '';
    pnMain.BevelInner := bvNone;
    pnMain.BevelOuter := bvNone;




    with CreateBussRollEdit('Building','Stavba',Roll_Buildings,'Name', aBO.GetFieldValueAsString('X_Building_ID') ,10,25,420,150,pnMain) do
    begin
      Parameters.Add('_Allowed='+GetAllowedBuildingValues(aSite.BaseObjectSpace, aSite.CurrentObject.OID));
      Enabled := false;
    end;

    CreateBussRollEdit('KrosCategory','Kross kategorie',Roll_KrossCategories,'Name',aBO.GetFieldValueAsString('X_KrosCategory_ID'),10,50,420,150,pnMain) ;
    CreateEdit('Code','Položka',aBO.GetFieldValueAsString('X_Code'),10,75,300,150,pnMain).Enabled := false;
    CreateEdit('Text','Popis',aBO.GetFieldValueAsString('Text'),10,100,420,150,pnMain);
    CreateNumEdit('Quantity','Množství',aBO.GetFieldValueAsFloat('Quantity'),10,125,300,150,pnMain).OnExit := @OnChangePriceEdit;
    CreateEdit('QUnit','Jednotka',aBO.GetFieldValueAsString('Qunit'),10,150,300,150,pnMain);
    CreateNumEdit('UnitPrice','Rozpočet/MJ',aBO.GetFieldValueAsFloat('UnitPrice'),10,175,300,150,pnMain).OnExit := @OnChangePriceEdit;
    CreateNumEdit('TotalPrice','Rozpočet',aBO.GetFieldValueAsFloat('TotalPrice'),10,200,300,150,pnMain).OnExit := @OnChangePriceEdit;
    CreateBussRollEdit('Supplier','Plán. dodavatel',Roll_Firms,'Name',aBO.GetFieldValueAsString('X_PlanFirm_ID'),10,225,420,150,pnMain)  ;

    CreateNumEdit('PlanUnitPrice','Plánovaná cena / MJ',aBO.GetFieldValueAsFloat('CostPrice'),10,250,300,150,pnMain).OnExit := @OnChangePriceEdit;
    CreateNumEdit('PlanTotalPrice','Plánovaná cena celkem',aBO.GetFieldValueAsFloat('X_PlanPrice'),10,275,300,150,pnMain).OnExit := @OnChangePriceEdit;
    CreateMemo('Note','Poznámka', aBO.GetFieldValueAsString('X_PoznamkaVelkaN'),10,300,420,150,145, pnMain).Font.Size := 8;


    if aClone then
    begin
      CreateNumEdit('Source','Původní rozpočet',aBO.GetFieldValueAsFloat('TotalPrice'),10,450,300,150,pnMain).Enabled := false;

      with CreateBussRollEdit('CloneBuilding','Stavba',Roll_Buildings,'Name', aBO.GetFieldValueAsString('X_Building_ID') ,500,25,420,150,pnMain) do
      begin
        Parameters.Add('_Allowed='+GetAllowedBuildingValues(aSite.BaseObjectSpace, aSite.CurrentObject.OID ));
        Enabled := false;
      end;
      CreateBussRollEdit('CloneKrosCategory','Kross kategorie',Roll_KrossCategories,'Name',aBO.GetFieldValueAsString('X_KrosCategory_ID') ,500,50,420,150,pnMain);

      CreateEdit('CloneCode','Položka',GetNextCode(aBO),500,75,300,150,pnMain).Enabled := false;
      CreateEdit('CloneText','Popis',aBO.GetFieldValueAsString('Text'),500,100,420,150,pnMain);
      CreateNumEdit('CloneQuantity','Množství',0,500,125,300,150,pnMain).OnExit := @OnChangePriceClone;
      CreateEdit('CloneQUnit','Jednotka',aBO.GetFieldValueAsString('Qunit'),500,150,300,150,pnMain);
      CreateNumEdit('CloneUnitPrice','Rozpočet/MJ',aBO.GetFieldValueAsFloat('UnitPrice'),500,175,300,150,pnMain).OnExit := @OnChangePriceClone;
      CreateNumEdit('CloneTotalPrice','Rozpočet',0,500,200,300,150,pnMain).OnExit := @OnChangePriceClone;
      CreateBussRollEdit('CloneSupplier','Plán. dodavatel',Roll_Firms,'Name',aBO.GetFieldValueAsString('X_PlanFirm_ID'),500,225,420,150,pnMain)  ;

      CreateNumEdit('ClonePlanUnitPrice','Plánovaná cena / MJ',aBO.GetFieldValueAsFloat('CostPrice'),500,250,300,150,pnMain).OnExit := @OnChangePriceClone;
      CreateNumEdit('ClonePlanTotalPrice','Plánovaná cena celkem  ',0,500,275,300,150,pnMain).OnExit := @OnChangePriceClone;
      CreateMemo('CloneNote', 'Poznámka', aBO.GetFieldValueAsString('X_PoznamkaVelkaN'),500,300,420,150,145, pnMain).Font.Size := 8;
      CreateNumEdit('Difference','Rozdíl',0,500,450,300,150,pnMain).Enabled := false;
    end;



    with TButton.Create(Result)  do
    begin
      Name := 'btnOK';
      Caption := 'Uložit';
      Parent := pnButton;
      Left := pnButton.Width -  210 - 130;
      Top := 10;
      Width := 100;
      Height := 25;
   //   OnClick := @btnOKOnClick;
      ModalResult := mrOK;
    end;


    with TButton.Create(Result)  do
    begin
      Name := 'btnCancel';
      Caption := 'Zrušit';
      Parent := pnButton;
      Left := pnButton.Width -  210;
      Top := 10;
      Width := 100;
      Height := 25;
      ModalResult := mrCancel;
    end;


 except
    Result.Free;
    Result := nil;
    RaiseException(ExceptionMessage);
  end;
end;



function GetNextCode(aBO : TNxCustomBusinessObject): string;
var mSourceCode, mMaxCode, mTargetCode : string;
begin

      // ziskani maximalniho kodu a pokud je treti znak z prava pomlcka, tak se posledni dva znaky prevedou na cislo, povisi o jedna a vrati zpet

  if  Nxleft(NxRight( trim(aBO.GetFieldValueAsString('X_Code')),3),1) = '-' then
    mSourceCode := copy(  trim(aBO.GetFieldValueAsString('X_Code')),1,length(trim(aBO.GetFieldValueAsString('X_Code')))-3)
  else
    mSourceCode :=  aBO.GetFieldValueAsString('X_Code');

  mMaxCode := GetFirstSQLResult('select max(x_code) from issuedoffers2 '+
       ' where parent_id =' + QuotedStr(aBO.GetFieldValueAsString('Parent_ID'))  +
       '   and x_code like ' + QuotedStr(mSourceCode + '%') +
       '   and x_building_id =  ' + quotedStr(aBO.GetFieldValueAsString('X_Building_ID')) ,aBO.ObjectSpace, mSourceCode);

  if  Nxleft(NxRight( trim(mMaxCode),3),1) = '-' then
    mTargetCode :=  mSourceCode + '-'+NxPadL( inttostr(strtoint(Nxright(trim(mMaxCode),2))+1) ,2,'0')
  else
    mTargetCode :=  mSourceCode + '-01';
  result := mTargetCode;
end;

procedure OnChangePriceEdit(sender:TComponent);
begin
  case Sender.name  of
  'ed_UnitPrice' :  TNumEdit(Sender.owner.FindComponent('ed_TotalPrice')).Value := TNumEdit(Sender).Value * TNumEdit(Sender.owner.FindComponent('ed_Quantity')).Value;
  'ed_TotalPrice' :  TNumEdit(Sender.owner.FindComponent('ed_UnitPrice')).Value := TNumEdit(Sender).Value / TNumEdit(Sender.owner.FindComponent('ed_Quantity')).Value;
  'ed_PlanUnitPrice' : if TNumEdit(Sender.owner.FindComponent('ed_Quantity')).Value <> 0 then TNumEdit(Sender.owner.FindComponent('ed_PlanTotalPrice')).Value := TNumEdit(Sender).Value * TNumEdit(Sender.owner.FindComponent('ed_Quantity')).Value;
  'ed_PlanTotalPrice' :  if TNumEdit(Sender.owner.FindComponent('ed_Quantity')).Value <> 0 then TNumEdit(Sender.owner.FindComponent('ed_PlanUnitPrice')).Value := TNumEdit(Sender).Value / TNumEdit(Sender.owner.FindComponent('ed_Quantity')).Value;
  'ed_Quantity' :
     begin
       TNumEdit(Sender.owner.FindComponent('ed_TotalPrice')).Value := TNumEdit(Sender).Value * TNumEdit(Sender.owner.FindComponent('ed_UnitPrice')).Value;
       TNumEdit(Sender.owner.FindComponent('ed_PlanTotalPrice')).Value := TNumEdit(Sender).Value * TNumEdit(Sender.owner.FindComponent('ed_PlanUnitPrice')).Value;
       if TNumEdit(Sender).Value <> 0 then
       begin
         TNumEdit(Sender.owner.FindComponent('ed_UnitPrice')).Value := TNumEdit(Sender.owner.FindComponent('ed_TotalPrice')).Value /TNumEdit(Sender).Value;
         TNumEdit(Sender.owner.FindComponent('ed_PlanUnitPrice')).Value := TNumEdit(Sender.owner.FindComponent('ed_PlanTotalPrice')).Value /TNumEdit(Sender).Value;
       end
       else
       begin
         TNumEdit(Sender.owner.FindComponent('ed_UnitPrice')).Value := 0;
         TNumEdit(Sender.owner.FindComponent('ed_PlanUnitPrice')).Value := 0;
       end;


     end;
  end;
  if Assigned (Sender.owner.FindComponent('ed_Difference')) then
     TNumEdit(Sender.owner.FindComponent('ed_Difference')).Value :=  TNumEdit(Sender.owner.FindComponent('ed_Source')).Value
                                                                           - TNumEdit(Sender.owner.FindComponent('ed_TotalPrice')).Value
                                                                           - TNumEdit(Sender.owner.FindComponent('ed_CloneTotalPrice')).Value;



end;




procedure OnChangePriceClone(sender:TComponent);
begin
  case Sender.name  of
  'ed_CloneUnitPrice' :
     begin
       TNumEdit(Sender.owner.FindComponent('ed_CloneTotalPrice')).Value := TNumEdit(Sender).Value * TNumEdit(Sender.owner.FindComponent('ed_CloneQuantity')).Value;
     end;
  'ed_CloneTotalPrice' :
     begin
       if TNumEdit(Sender.owner.FindComponent('ed_CloneQuantity')).Value <> 0 then
         TNumEdit(Sender.owner.FindComponent('ed_CloneUnitPrice')).Value := TNumEdit(Sender).Value / TNumEdit(Sender.owner.FindComponent('ed_CloneQuantity')).Value;
     end;
  'ed_ClonePlanUnitPrice' :  TNumEdit(Sender.owner.FindComponent('ed_ClonePlanTotalPrice')).Value := TNumEdit(Sender).Value * TNumEdit(Sender.owner.FindComponent('ed_CloneQuantity')).Value;
  'ed_ClonePlanTotalPrice' : if TNumEdit(Sender.owner.FindComponent('ed_CloneQuantity')).Value <> 0 then  TNumEdit(Sender.owner.FindComponent('ed_ClonePlanUnitPrice')).Value := TNumEdit(Sender).Value / TNumEdit(Sender.owner.FindComponent('ed_CloneQuantity')).Value;
  'ed_CloneQuantity' :
     begin
       TNumEdit(Sender.owner.FindComponent('ed_CloneTotalPrice')).Value := TNumEdit(Sender).Value * TNumEdit(Sender.owner.FindComponent('ed_CloneUnitPrice')).Value;
       TNumEdit(Sender.owner.FindComponent('ed_ClonePlanTotalPrice')).Value := TNumEdit(Sender).Value * TNumEdit(Sender.owner.FindComponent('ed_ClonePlanUnitPrice')).Value;
       if  TNumEdit(Sender).Value <> 0 then
       begin
         TNumEdit(Sender.owner.FindComponent('ed_CloneUnitPrice')).Value := TNumEdit(Sender.owner.FindComponent('ed_CloneTotalPrice')).Value /TNumEdit(Sender).Value;
         TNumEdit(Sender.owner.FindComponent('ed_ClonePlanUnitPrice')).Value := TNumEdit(Sender.owner.FindComponent('ed_ClonePlanTotalPrice')).Value /TNumEdit(Sender).Value;
       end
       else
       begin
         TNumEdit(Sender.owner.FindComponent('ed_CloneUnitPrice')).Value := 0;
         TNumEdit(Sender.owner.FindComponent('ed_ClonePlanUnitPrice')).Value := 0;
       end;

     end;
  end;
  TNumEdit(Sender.owner.FindComponent('ed_Difference')).Value :=  TNumEdit(Sender.owner.FindComponent('ed_Source')).Value
                                                                           - TNumEdit(Sender.owner.FindComponent('ed_TotalPrice')).Value
                                                                           - TNumEdit(Sender.owner.FindComponent('ed_CloneTotalPrice')).Value;
  TNumEdit(Sender.owner.FindComponent('ed_TotalPrice')).Value :=  TNumEdit(Sender.owner.FindComponent('ed_Source')).Value
                                                                           - TNumEdit(Sender.owner.FindComponent('ed_CloneTotalPrice')).Value;
  OnChangePriceEdit(Sender.owner.FindComponent('ed_TotalPrice'));



end;





begin
end.

