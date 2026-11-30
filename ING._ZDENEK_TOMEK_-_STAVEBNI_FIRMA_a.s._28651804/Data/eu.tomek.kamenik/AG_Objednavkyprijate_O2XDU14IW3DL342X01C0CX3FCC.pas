uses 'eu.tomek.kamenik.const', 'eu.tomek.kamenik.fce';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAct, mAct2: TBasicAction;
  mAlist:TActionList;
  i:Integer;
begin
  mAlist:=self.GetMainActionList;
  mAct := Self.GetNewAction;
  mAct.Caption := 'Založit výrobek';
  mAct.Category := 'tabDetail';
  mAct.OnExecute := @CreatePLMCard;
  mAct2:=self.GetNewAction;
  mAct2.Caption := 'Pohyby pro výrobu';
  mAct2.Category := 'tabList, tabDetail';
  mAct2.OnExecute := @ShowROMovements;
end;

procedure ShowROmovements(Sender: TComponent);
var
  mSiteForm: TSiteForm;
  mBO: TNxCustomBusinessObject;
begin
  mSiteForm := TComponent(Sender).DynSite;
  mBO := TDynSiteForm(mSiteForm).CurrentObject;
  if Assigned(mBO) then begin
     mSiteForm.ShowSite('T2FWDKF0NSSOBC2KLELLUBPBXW', True, 'QueryByUserDynSQLCondition;A.Parent_ID='+QuotedStr(mBO.OID)+';Omezení za objednávku');
  end;
end;


procedure CreatePLMCard(sender:TComponent);
var
 mSite:TSiteForm;
 mCurrBO, mRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mStoreCard_ID,mBusOrder_ID, mMaterial_ID, mPrefix, mKamen_ID, mPovrch_ID, mKomise:string;
 mGRows:TMultiGrid;
 dtRows: TNxRowsObjectDataSet;
 mQuantity, mRozmerA, mRozmerB, mProcOdpad, mTloustka: Extended;
 mResult:Integer;
begin
  mSite:=TComponent(Sender).DynSite;
  if Assigned(msite) then begin
     mCurrBO:=TDynSiteForm(mSite).CurrentObject;
     if Assigned(mCurrBO) then begin
       if TDynSiteForm(mSite).Edit then begin
          mRows:=mCurrBO.GetLoadedCollectionMonikerForFieldCode(mCurrBO.GetFieldCode('Rows'));
          if mrows.Count=0 then begin
            NxShowSimpleMessage('Nemohu získat číslo zakázky z prvního řádku, ukončuji.',mSite);
            exit;
          end;
          mBusOrder_ID:=mRows.BusinessObject[0].GetFieldValueAsString('BusOrder_ID');
          if NxIsEmptyOID(mBusOrder_ID) then begin
             NxShowSimpleMessage('Řádek číslo 1 nemá číslo zakázky, ukončuji.',mSite);
             exit;
          end;
          mPrefix:=AnsiLeftStr(mRows.BusinessObject[0].GetFieldValueAsString('BusOrder_ID.Code'),6);
          mStoreCard_ID:='';
          mMaterial_ID:='';
          mRozmerA:=0;
          mRozmerB:=0;
          mQuantity:=1;
          mTloustka:=0;
          mResult:=0;
          mProcOdpad:=0;
          mKomise:='';
          CreatePLMStoreCard(mSite, mStoreCard_ID, mKamen_ID, mPovrch_ID, mPrefix, mKomise, mRozmerA, mRozmerB, mQuantity, mProcOdpad, mTloustka, mResult);
          //NxShowSimpleMessage(mStoreCard_ID +' množství:'+FloatToStr(mQuantity),mSite);
          if not(NxIsEmptyOID(mStoreCard_ID)) and (mQuantity>0) then begin
            mRowBO := mRows.AddNewObject;
            mRowBO.Prefill;
            mRowBO.SetFieldValueAsInteger('RowType',3);
            mRowBO.SetFieldValueAsString('Store_ID', cStore_ID);
            mRowBO.SetFieldValueAsString('StoreCard_ID', mStoreCard_ID);
            mRowBo.SetFieldValueAsString('Division_ID', cDivision_ID);
            mRowBO.SetFieldValueAsString('BusOrder_ID', mBusOrder_ID);
            mRowBO.SetFieldValueAsFloat('Quantity', mQuantity);
            mRowBo.SetFieldValueAsInteger('U_rozmer_A',Trunc(mRozmerA));
            mRowBo.SetFieldValueAsInteger('U_rozmer_B',Trunc(mRozmerB));
            mRowBo.SetFieldValueAsInteger('U_procento',Trunc(mProcOdpad));
            mRowBo.SetFieldValueAsInteger('U_tloustka',Trunc(mTloustka));
            mRowBO.SetFieldValueAsString('X_Material_ID',mMaterial_ID);
            mRowBo.SetFieldValueAsString('X_Povrch_ID',mPovrch_ID);
            mrowbo.SetFieldValueAsString('X_kamen_ID',mKamen_ID);
            mGRows := TMultiGrid(NxFindChildControl(NxGetSiteAppForm(mSite), 'grdRows'));
            if Assigned(mGRows) then begin
              mGRows.DataSource.DataSet.Refresh;
              mGRows.DataSource.DataSet.Last;
              mGRows.SetFocus;
              //NxRefreshDataSetWithKeptPosition(TNxCustomObjectDataSet(mGRows.DataSource.DataSet));
              dtRows := TNxRowsObjectDataSet(mGRows.DataSource.DataSet);

            end;
           end;
       end;
     end;
  end;
end;

Function CreatePLMStoreCard(var dSite:TSiteForm; var dStoreCard_ID, dKamen_ID, dPovrch_ID, dPrefix, dKomise:string;
                            var dRozmerA, dRozmerB, dQuantity, dProcOdpad, dTloustka:Extended;var dResult:integer):boolean;
var
 mStoreCardBO:TNxCustomBusinessObject;
 mUnits:TNxCustomBusinessMonikerCollection;
 mPlocha:Extended;
 dName, dCode:string;
 bResult:integer;
 mList:TStringList;
 mCbPovrch, mCbKamen :TRollComboEdit;
 mForm: TForm;
 mButOk, mButCancel : TButton;
 mResult:integer;
 mLabel:TLabel;
 mCbCcPovrch, mCbCcKamen:TLabel;
 mEd, med2:TEdit;
 mNumEd1, mNumEd2, mNumEd3, mNumEd4, mNumEd5 :TNumEdit;
begin
   if dSite <> nil then begin
    mForm:= TForm.Create(dSite);
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 600;
    mForm.Height:= 315;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Zadejte údaje pro kartu:';

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Název výrobku:';
    mLabel.Top := 10;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mEd := TEdit.Create(mForm);
    mEd.Left := 125;
    mEd.Top := 10;
    mEd.Width := 400;
    mEd.Text := dName;
    mEd.Parent := mForm;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Rozměr A v mm';
    mLabel.Top := 36;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mNumEd1 := TNumEdit.Create(mForm);
    mNumEd1.Left := 125;
    mNumEd1.Top := 36;
    mNumEd1.Width := 80;
    mNumed1.DecimalPlaces:=0;
    mNumEd1.Value := dRozmerA;
    mNumEd1.Parent := mForm;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Rozměr B v mm:';
    mLabel.Top := 61;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mNumEd2 := TNumEdit.Create(mForm);
    mNumEd2.Left := 125;
    mNumEd2.Top := 61;
    mNumEd2.Width := 80;
    mNumed2.DecimalPlaces:=0;
    mNumEd2.Value := dRozmerB;
    mNumEd2.Parent := mForm;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Tloušťka v mm:';
    mLabel.Top := 86;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mNumEd5 := TNumEdit.Create(mForm);
    mNumEd5.Left := 125;
    mNumEd5.Top := 86;
    mNumEd5.Width := 80;
    mNumed5.DecimalPlaces:=0;
    mNumEd5.Value := dTloustka;
    mNumEd5.Parent := mForm;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Počet kusů:';
    mLabel.Top := 111;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mNumEd3 := TNumEdit.Create(mForm);
    mNumEd3.Left := 125;
    mNumEd3.Top := 111;
    mNumEd3.Width := 80;
    mNumed3.DecimalPlaces:=0;
    mNumEd3.Value := dQuantity;
    mNumEd3.Parent := mForm;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Procento odpadu:';
    mLabel.Top := 136;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mNumEd4 := TNumEdit.Create(mForm);
    mNumEd4.Left := 125;
    mNumEd4.Top := 136;
    mNumEd4.Width := 80;
    mNumed4.DecimalPlaces:=0;
    mNumEd4.Value := dProcOdpad;
    mNumEd4.Parent := mForm;






    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Kámen:';
    mLabel.Top := 161;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCcKamen:= TLabel.Create(mForm);
    mCbCcKamen.Parent:= mForm;
    mCbCcKamen.Left:= 236;
    mCbCcKamen.Top:= 161;
    mCbCcKamen.Width:= 255;

    mCbKamen:= TRollComboEdit.Create(mForm);
    mCbKamen.Parent:= mForm;

    mCbKamen.ClassID:= 'AE1PFJGAHK24V5F2OPNBX3L3C0';
    mCbKamen.Complete:= True;
    mCbKamen.Prefilling:= pmNone;
    mCbKamen.TextField:= 'Code';
    mCbKamen.Top:= 161;
    mCbKamen.Left:= 125;
    mCbKamen.Width:= 108;
    mCbKamen.DataText:=dKamen_ID;
    mCbKamen.ConnectedControl:= mCbCcKamen;
    mCbKamen.ConnectedControlField:= 'Name';

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Povrch:';
    mLabel.Top := 186;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCcPovrch:= TLabel.Create(mForm);
    mCbCcPovrch.Parent:= mForm;
    mCbCcPovrch.Left:= 236;
    mCbCcPovrch.Top:= 186;
    mCbCcPovrch.Width:= 255;

    mCbPovrch:= TRollComboEdit.Create(mForm);
    mCbPovrch.Parent:= mForm;

    mCbPovrch.ClassID:= '0OTSUOYQW1T4R5UETUQHCSPUXW';
    mCbPovrch.Complete:= True;
    mCbPovrch.Prefilling:= pmNone;
    mCbPovrch.TextField:= 'Code';
    mCbPovrch.Top:= 186;
    mCbPovrch.Left:= 125;
    mCbPovrch.Width:= 108;
    mCbPovrch.DataText:=dPovrch_ID;
    mCbPovrch.ConnectedControl:= mCbCcPovrch;
    mCbPovrch.ConnectedControlField:= 'Name';

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Komisní číslo:';
    mLabel.Top := 211;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mEd2 := TEdit.Create(mForm);
    mEd2.Left := 125;
    mEd2.Top := 211;
    mEd2.Width := 400;
    mEd2.Text := dKomise;
    mEd2.Parent := mForm;



    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 240;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 240;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(dSite);
    if mResult=1 then begin
     if Length(dPrefix)>0 then begin
        mList:=TStringList.Create;
        dSite.BaseObjectSpace.SQLSelect(format('Select count(code) from storecards where code like ''%s-__'' ',[dPrefix]),mList);
        dCode:=dPrefix+'-'+ AnsiRightStr('0'+IntToStr(StrToInt(mlist.Strings[0])+1),2);
        mList.Free;
     end;
       mStoreCardBO:=dSite.BaseObjectSpace.CreateObject(Class_StoreCard);
       mStoreCardBO.new;
       mStoreCardBO.Prefill;
       mStorecardBO.SetFieldValueAsString('Code',dCode);
       mStoreCardBo.SetFieldValueAsString('Name',mEd.Text);
       mStoreCardBO.SetFieldValueAsString('StoreCardCategory_ID','4000000101');
       mStoreCardBO.SetFieldValueAsString('VatRate_ID','02100X0000');
       mStoreCardBO.SetFieldValueAsInteger('X_rozmer_A', trunc(mNumEd1.Value));
       mStoreCardBO.SetFieldValueAsInteger('X_rozmer_B', trunc(mNumEd2.Value));
       mStoreCardBO.SetFieldValueAsString('X_Povrch_ID', mCbPovrch.DataText);
       mstorecardbo.SetFieldValueAsString('X_Kamen_ID', mCbKamen.DataText);
       mStoreCardBO.SetFieldValueAsString('StoreMenuItem_ID','2000000101');
       mStoreCardBO.SetFieldValueAsString('X_Tloustka_ID',GetTloustka_ID(dsite.BaseObjectSpace,IntToStr(Trunc(mnumed5.value))));
       mStoreCardBO.SetFieldValueAsString('Specification', med2.Text);
       mUnits:=mStoreCardBO.GetLoadedCollectionMonikerForFieldCode(mStoreCardBO.GetFieldCode('StoreUnits'));
       mPlocha:=(mStoreCardBO.GetFieldValueAsInteger('X_Rozmer_A')/1000)*(mStoreCardBO.GetFieldValueAsInteger('X_Rozmer_B')/1000);
       mUnits.BusinessObject[0].SetFieldValueAsFloat('Weight',mPlocha*mstorecardbo.GetFieldValueAsFloat('X_tloustka_ID.X_FieldSize'));
       mStoreCardBO.save;
       dStoreCard_ID:=mStoreCardBO.OID;
       mStoreCardBO.free;
       dQuantity:=mNumEd3.Value;
       dRozmerA:=mNumEd1.Value;
       dRozmerB:=mnumed2.Value;
       dProcOdpad:=mNumEd4.Value;
       dTloustka:=mNumEd5.value;
       dPovrch_ID:=mCbPovrch.DataText;
       dKamen_ID:=mCbKamen.DataText;
     Result:=True;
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
      if mMG.Columns[i].FieldName = 'U_rozmer_A' then
        b := False;
    if b then begin
      mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'U_rozmer_A', ftInteger, 0, False, 306);
      with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'U_rozmer_A', False) do begin
        ReadOnly:= False;
        FieldName:= 'U_rozmer_A';
        FieldKind:= fkData;
      end;
      iPreparePosition(3, 0, 6);
      mMGCol := TNxMultiGridColumn.Create(mMG.Owner);
      mMGCol.FieldName := 'U_rozmer_A';
      mMGCol.Caption := 'Rozměr A';
      mMGCol.ReadOnly := False;
      mMGCol.Kind := ckText;
      mMGCol.Elastic := True;
      mMGCol.Width := 60;
      mMGCol.Layout := 3;
      mMGCol.Line := 0;
      mMGCol.Order := 6;
      mMG.AddColumn(mMGCol);
    end;
      b := True;
    for i:=mMG.ColumnCount-1 downto 0 do
      if mMG.Columns[i].FieldName = 'U_rozmer_B' then
        b := False;
    if b then begin
      mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'U_rozmer_B', ftInteger, 0, False, 307);
      with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'U_rozmer_B', False) do begin
        ReadOnly:= False;
        FieldName:= 'U_rozmer_B';
        FieldKind:= fkData;
      end;
      iPreparePosition(3, 0, 7);
      mMGCol := TNxMultiGridColumn.Create(mMG.Owner);
      mMGCol.FieldName := 'U_rozmer_B';
      mMGCol.Caption := 'Rozměr B';
      mMGCol.ReadOnly := False;
      mMGCol.Kind := ckText;
      mMGCol.Elastic := True;
      mMGCol.Width := 60;
      mMGCol.Layout := 3;
      mMGCol.Line := 0;
      mMGCol.Order := 7;
      mMG.AddColumn(mMGCol);
    end;

      b := True;
    for i:=mMG.ColumnCount-1 downto 0 do
      if mMG.Columns[i].FieldName = 'U_tloustka' then
        b := False;
    if b then begin
      mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'U_tloustka', ftInteger, 0, False, 308);
      with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'U_tloustka', False) do begin
        ReadOnly:= False;
        FieldName:= 'U_tloustka';
        FieldKind:= fkData;
      end;
      iPreparePosition(3, 0, 8);
      mMGCol := TNxMultiGridColumn.Create(mMG.Owner);
      mMGCol.FieldName := 'U_tloustka';
      mMGCol.Caption := 'Tloušťka';
      mMGCol.ReadOnly := False;
      mMGCol.Kind := ckText;
      mMGCol.Elastic := True;
      mMGCol.Width := 60;
      mMGCol.Layout := 3;
      mMGCol.Line := 0;
      mMGCol.Order := 8;
      mMG.AddColumn(mMGCol);
    end;



      b := True;
    for i:=mMG.ColumnCount-1 downto 0 do
      if mMG.Columns[i].FieldName = 'U_procento' then
        b := False;
    if b then begin
      mFieldDef := TFieldDef.Create(mMG.DataSource.DataSet.FieldDefs, 'U_procento', ftInteger, 0, False, 309);
      with mFieldDef.CreateField(mMG.DataSource.DataSet, nil, 'U_procento', False) do begin
        ReadOnly:= False;
        FieldName:= 'U_procento';
        FieldKind:= fkData;
      end;
      iPreparePosition(3, 0, 9);
      mMGCol := TNxMultiGridColumn.Create(mMG.Owner);
      mMGCol.FieldName := 'U_procento';
      mMGCol.Caption := '% odpadu';
      mMGCol.ReadOnly := False;
      mMGCol.Kind := ckText;
      mMGCol.Elastic := True;
      mMGCol.Width := 60;
      mMGCol.Layout := 3;
      mMGCol.Line := 0;
      mMGCol.Order := 9;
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



begin
end.


begin
end.