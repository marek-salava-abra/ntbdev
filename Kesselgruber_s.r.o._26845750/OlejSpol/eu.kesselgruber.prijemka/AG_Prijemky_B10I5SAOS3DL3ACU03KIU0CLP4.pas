Procedure SetBackgroundColor(Sender : TObject; AColumn: TNxMultiGridCustomColumn; const AIndex: Integer; const AMultiSelect: Boolean; const ASelectedActiveRow: Boolean; var ABckColor: TColor);
Var
   mDataSetList: TDataSet;
   mDataSetRows: TDataSet;
   ColorS, mSQL1: String;
   Color: Integer;
   mSite: TSiteForm;
   mGrdList: TMultiGrid;
   mPriceList: TStringList;
   mPrice:Extended;
begin

   if AColumn.Name = 'colUnitPrice' then begin
      mDataSetRows:= AColumn.Grid.DataSource.DataSet;
      begin
        mPriceList:=TStringList.Create;
        mSQL1:='Select Purchaseprice from storesubcards where storecard_id=''%s'' and store_id=''%s'' ';
        mDataSetRows.Site.BaseObjectSpace.SQLSelect(Format(mSQL1,[mDataSetRows.FieldByName('StoreCard_ID').AsString,mDataSetRows.FieldByName('Store_ID').AsString]),mPricelist);
        mprice:=0;
        if mPriceList.count>0 then mPrice:=StrToFloat(mPriceList.Strings[0])*mDataSetRows.FieldByName('UnitRate').AsFloat;
        if mprice>0 then begin
        if  not((mDataSetRows.FieldByName('UnitPrice').AsFloat-mPrice)=0) then
                  ABckColor:=clRed;
        end;
      end;
      end;
end;

{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var mGrdRows: TMultiGrid;
 i:Integer;
 mText:string;
 mAction: TAction;
begin
    mGrdRows:= TMultiGrid(NxFindChildControl(Self, 'grdRows'));
    mGrdRows.OnGetBackgroundColor:= @SetBackgroundColor;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Změnit cenu';
  mAction.ShortCut := TextToShortCut('Ctrl+Q'); //16450;
  mAction.Hint := 'Změní cenu aktuálního řádku';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @ChangePrice;
end;



Procedure ChangePrice(sender:Tcomponent);
var
 msite:TSiteForm;
 mGRows:TMultiGrid;
 mList:TStringList;
 mBO, mStoreCardBO, mStorePriceRow:TNxCustomBusinessObject;
 mRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 i, j:integer;
 mBool:integer;
 mStockType_ID:String;
 mPrice1, mPrice2,mPrice3,mPrice4:Extended;
 mNewPrice1, mNewPrice2,mNewPrice3,mNewPrice4:Extended;
begin
     mbool:=0;
     msite:=TComponent(sender).DynSite;
     mBO:=TDynSiteForm(msite).CurrentObject;
     mGRows :=  TMultiGrid(TWinControl(msite.FindChildControl('tabRows')).FindChildControl('grdRows'));
     if not(NxIsEmptyOID(mGRows.DataSource.DataSet.FieldByName('StoreCard_ID').AsString)) then begin
     mStoreCardBO:=msite.BaseObjectSpace.CreateObject(Class_StoreCard);
     mstorecardbo.Load(mGRows.DataSource.DataSet.FieldByName('StoreCard_ID').AsString,nil);
     mPrice1:=NxEvalObjectExprAsFloatDef(mbo,'NxGetStoreCardUnitPriceDef('+Quotedstr('')+', '+Quotedstr('')+', '
     + QuotedStr(mGRows.DataSource.DataSet.FieldByName('StoreCard_ID').AsString) + ','+Quotedstr('1000000101')+', '+Quotedstr(mGRows.DataSource.DataSet.FieldByName('Qunit').AsString)+',true,'+QuotedStr('0000CZK000')+','+inttostr(trunc(Date))+')',0);
     mPrice2:=NxEvalObjectExprAsFloatDef(mbo,'NxGetStoreCardUnitPriceDef('+Quotedstr('')+', '+Quotedstr('')+', '
     + QuotedStr(mGRows.DataSource.DataSet.FieldByName('StoreCard_ID').AsString) + ','+Quotedstr('2000000101')+', '+Quotedstr(mGRows.DataSource.DataSet.FieldByName('Qunit').AsString)+',true,'+QuotedStr('0000CZK000')+','+inttostr(trunc(Date))+')',0);
     mPrice3:=NxEvalObjectExprAsFloatDef(mbo,'NxGetStoreCardUnitPriceDef('+Quotedstr('')+', '+Quotedstr('')+', '
     + QuotedStr(mGRows.DataSource.DataSet.FieldByName('StoreCard_ID').AsString) + ','+Quotedstr('3000000101')+', '+Quotedstr(mGRows.DataSource.DataSet.FieldByName('Qunit').AsString)+',true,'+QuotedStr('0000CZK000')+','+inttostr(trunc(Date))+')',0);
     mPrice4:=NxEvalObjectExprAsFloatDef(mbo,'NxGetStoreCardUnitPriceDef('+Quotedstr('')+', '+Quotedstr('')+', '
     + QuotedStr(mGRows.DataSource.DataSet.FieldByName('StoreCard_ID').AsString) + ','+Quotedstr('4000000101')+', '+Quotedstr(mGRows.DataSource.DataSet.FieldByName('Qunit').AsString)+',true,'+QuotedStr('0000CZK000')+','+inttostr(trunc(Date))+')',0);
     mNewPrice1:=mGRows.DataSource.DataSet.FieldByName('UnitPrice').AsFloat*((100+mStoreCardBO.GetFieldValueAsFloat('U_marze1'))/100)*((100+mStoreCardBO.GetFieldValueAsFloat('VATRate'))/100);
     mNewPrice2:=mGRows.DataSource.DataSet.FieldByName('UnitPrice').AsFloat*((100+mStoreCardBO.GetFieldValueAsFloat('U_marze2'))/100)*((100+mStoreCardBO.GetFieldValueAsFloat('VATRate'))/100);
     mNewPrice3:=mGRows.DataSource.DataSet.FieldByName('UnitPrice').AsFloat*((100+mStoreCardBO.GetFieldValueAsFloat('U_marze3'))/100)*((100+mStoreCardBO.GetFieldValueAsFloat('VATRate'))/100);
     mNewPrice4:=mGRows.DataSource.DataSet.FieldByName('UnitPrice').AsFloat*((100+mStoreCardBO.GetFieldValueAsFloat('U_marze4'))/100)*((100+mStoreCardBO.GetFieldValueAsFloat('VATRate'))/100);
     GetPrices(msite,mPrice1, mPrice2,mPrice3,mPrice4,mNewPrice1, mNewPrice2,mNewPrice3,mNewPrice4, mStoreCardBO.GetFieldValueAsString('Name'),mBool);
      if mbool=1 then begin
         //NxShowSimpleMessage('jdeme cenit',msite);
         mList:=TStringList.Create;
         msite.BaseObjectSpace.SQLSelect(format('select sp2.id from storeprices sp left join storeprices2 sp2 on sp2.parent_id=sp.id where sp.pricelist_id=''%s'' and sp.storecard_id=''%s'' and sp2.price_id=''%s'' and sp2.qunit=''%s'' ',
              ['1000000101',mStoreCardBO.oid,'1000000101',mGRows.DataSource.DataSet.FieldByName('Qunit').AsString]),mlist);

         if mlist.Count>0 then begin
           mStorePriceRow:=msite.BaseObjectSpace.CreateObject(Class_StorePriceRow);
           mStorePriceRow.load(mList.strings[0],nil);
           mStorePriceRow.SetFieldValueAsFloat('Amount', mNewPrice1);
           mStorePriceRow.save;
         end;
         mlist.free;
         mList:=TStringList.Create;
         msite.BaseObjectSpace.SQLSelect(format('select sp2.id from storeprices sp left join storeprices2 sp2 on sp2.parent_id=sp.id where sp.pricelist_id=''%s'' and sp.storecard_id=''%s'' and sp2.price_id=''%s'' and sp2.qunit=''%s'' ',
              ['1000000101',mStoreCardBO.oid,'2000000101',mGRows.DataSource.DataSet.FieldByName('Qunit').AsString]),mlist);
         if mlist.Count>0 then begin
           mStorePriceRow:=msite.BaseObjectSpace.CreateObject(Class_StorePriceRow);
           mStorePriceRow.load(mList.strings[0],nil);
           mStorePriceRow.SetFieldValueAsFloat('Amount', mNewPrice2);
           mStorePriceRow.save;
         end;
         mlist.free;
         mList:=TStringList.Create;
         msite.BaseObjectSpace.SQLSelect(format('select sp2.id from storeprices sp left join storeprices2 sp2 on sp2.parent_id=sp.id where sp.pricelist_id=''%s'' and sp.storecard_id=''%s'' and sp2.price_id=''%s'' and sp2.qunit=''%s'' ',
              ['1000000101',mStoreCardBO.oid,'3000000101',mGRows.DataSource.DataSet.FieldByName('Qunit').AsString]),mlist);
         if mlist.Count>0 then begin
           mStorePriceRow:=msite.BaseObjectSpace.CreateObject(Class_StorePriceRow);
           mStorePriceRow.load(mList.strings[0],nil);
           mStorePriceRow.SetFieldValueAsFloat('Amount', mNewPrice3);
           mStorePriceRow.save;
         end;
         mlist.free;
         mList:=TStringList.Create;
         msite.BaseObjectSpace.SQLSelect(format('select sp2.id from storeprices sp left join storeprices2 sp2 on sp2.parent_id=sp.id where sp.pricelist_id=''%s'' and sp.storecard_id=''%s'' and sp2.price_id=''%s'' and sp2.qunit=''%s'' ',
              ['1000000101',mStoreCardBO.oid,'4000000101',mGRows.DataSource.DataSet.FieldByName('Qunit').AsString]),mlist);
         if mlist.Count>0 then begin
           mStorePriceRow:=msite.BaseObjectSpace.CreateObject(Class_StorePriceRow);
           mStorePriceRow.load(mList.strings[0],nil);
           mStorePriceRow.SetFieldValueAsFloat('Amount', mNewPrice4);
           mStorePriceRow.save;
         end;
         mlist.free;

     end;
    end;
end;


Function GetPrices(var aSite:TSiteForm;var mPrice1, mPrice2,mPrice3,mPrice4,mNewPrice1, mNewPrice2,mNewPrice3,mNewPrice4:Extended; var aName:string;var abool:Integer):boolean;
var
 mLabel1:TLabel;
 mButOk, mButCancel : TButton;
 mResult : integer;
 mForm : TForm;
 mNum1, mNum2, mNum3,mNum4, mNum5, mNum6, mNum7, mNum8: TNumEdit;

begin
    Result:=False;
    mForm:= TForm.Create(aSite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 410;
    mForm.Height:= 230;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Změna ceny '+aName;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Cena 1:';
    mLabel1.Top := 10;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Cena 2:';
    mLabel1.Top := 30;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Cena 3:';
    mLabel1.Top := 50;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Cena 4:';
    mLabel1.Top := 70;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mNum1:= tNumEdit.Create(mForm);
    mNum1.Left := 140;
    mNum1.Top := 10;
    mNum1.Value:=mPrice1;
    mNum1.DecimalPlaces := 2;
    mNum1.Width := 50;
    mNum1.Parent := mForm;
    mnum1.ReadOnly:=True;

    mNum2:= tNumEdit.Create(mForm);
    mNum2.Left := 140;
    mNum2.Top := 30;
    mNum2.Value:=mPrice2;
    mNum2.DecimalPlaces := 2;
    mNum2.Width := 50;
    mNum2.Parent := mForm;
    mnum2.ReadOnly:=True;

    mNum3:= tNumEdit.Create(mForm);
    mNum3.Left := 140;
    mNum3.Top := 50;
    mNum3.Value:=mPrice3;
    mNum3.DecimalPlaces := 2;
    mNum3.Width := 50;
    mNum3.Parent := mForm;
    mnum3.ReadOnly:=True;

    mNum4:= tNumEdit.Create(mForm);
    mNum4.Left := 140;
    mNum4.Top := 70;
    mNum4.Value:=mPrice4;
    mNum4.DecimalPlaces := 2;
    mNum4.Width := 50;
    mNum4.Parent := mForm;
    mnum4.ReadOnly:=True;

    mNum5:= tNumEdit.Create(mForm);
    mNum5.Left := 210;
    mNum5.Top := 10;
    mNum5.Value:=mNewPrice1;
    mNum5.DecimalPlaces := 2;
    mNum5.Width := 50;
    mNum5.Parent := mForm;

    mNum6:= tNumEdit.Create(mForm);
    mNum6.Left := 210;
    mNum6.Top := 30;
    mNum6.Value:=mNewPrice2;
    mNum6.DecimalPlaces := 2;
    mNum6.Width := 50;
    mNum6.Parent := mForm;

    mNum7:= tNumEdit.Create(mForm);
    mNum7.Left := 210;
    mNum7.Top := 50;
    mNum7.Value:=mNewPrice3;
    mNum7.DecimalPlaces := 2;
    mNum7.Width := 50;
    mNum7.Parent := mForm;

    mNum8:= tNumEdit.Create(mForm);
    mNum8.Left := 210;
    mNum8.Top := 70;
    mNum8.Value:=mNewPrice4;
    mNum8.DecimalPlaces := 2;
    mNum8.Width := 50;
    mNum8.Parent := mForm;


    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'Přecenit';
    mButOk.Top := 145;
    mButOk.Left := 202;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Nechat původní';
    mButCancel.Top := 145;
    mButCancel.Left := 280;
    mButCancel.Height := 24;
    mButCancel.Width := 100;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    abool:=mresult;
   // if mButCancel.OnC
    if mResult = 1 then
        mNewPrice1:=mnum5.Value;
        mNewPrice2:=mnum6.Value;
        mNewPrice3:=mnum7.Value;
        mNewPrice4:=mnum8.Value;
        //abool:=1;
        Result:=true;
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;

end;

begin
end.
