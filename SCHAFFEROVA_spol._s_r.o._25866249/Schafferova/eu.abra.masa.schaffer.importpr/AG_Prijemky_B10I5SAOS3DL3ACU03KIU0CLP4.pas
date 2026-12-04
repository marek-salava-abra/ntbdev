procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TBasicAction;
  mGrdRows: TMultiGrid;
  i:Integer;
  mText:string;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;

  mBut:= Self.GetNewAction;
  mBut.ShowControl := True;
  mBut.ShowMenuItem := True;
  mBut.Caption := 'Import Signys PR';
  mBut.Category := 'tabList';
  mBut.OnExecute := @ImportSignys;

   mGrdRows:= TMultiGrid(NxFindChildControl(Self, 'grdRows'));
   mGrdRows.OnGetBackgroundColor:= @SetBackgroundColor;
   mGrdRows.OnGetCellFontProps:= @SetCellFontProps;
end;

Procedure ImportSignys(sender:tcomponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 i,j:integer;
 mOpenDlg:TOpenDialog;
 mXMLHead:TNxScriptingXMLWrapper;
 mBO, mSMBO, mStorePrice:TNxCustomBusinessObject;
 mStoreCard_ID:string;
 mUnits, mEans, mStorePrices:TNxCustomBusinessMonikerCollection;
 mCena:Extended;
 mCountry_ID:string;
 mIORowsFound, mIOFound, mIONotFound:TStringList;
 mOrderRow_ID, mOrder_ID, mIO_ID:string;
 mIOProvideRow_ID:string;
 mImportManager: TNxDocumentImportManager;
 mInputParams: TNxParameters;
 mParam: TNxParameter;
 mRows:TNxCustomBusinessMonikerCollection;
 mRowBO, mIOBO:TNxCustomBusinessObject;
 mDelete:Boolean;
 mPrice, mMessage:string;
begin
 mSite:=TComponent(sender).DynSite;
 mOS:=mSite.BaseObjectSpace;
 mOpenDlg := TOpenDialog.Create(Sender);
 mIOFound:=TStringList.create;
 mIORowsFound:=TStringList.create;
 mIONotfound:=TStringList.create;
 mMessage:='';
 if mOpenDlg.Execute then begin
       mXMLHead:=TNxScriptingXMLWrapper.create;
       mXMLHead.loadFromFile(mOpenDlg.FileName);
       if mXMLHead.getElementsCountInArray('faktura_inter')>0 then begin
         j:=mXMLHead.getElementsCountInArray('faktura_inter');
         WaitWin.StartProgress('Čekejte, prosím ...', '', mXMLHead.getElementsCountInArray('faktura_inter'));
         for i:=0 to mXMLHead.getElementsCountInArray('faktura_inter')-1 do begin
          mOrderRow_ID:=GetOrderRow_ID(mOS,mXMLHead.getElementAsString('faktura_inter['+IntToStr(i)+'].OID_OBJ'));
          if not(NxIsEmptyOID(mOrderRow_ID)) then mIORowsFound.Add(mOrderRow_ID);
          if NxIsEmptyOID(mOrderRow_ID) then begin
            mIONotFound.Add(mXMLHead.getElementAsString('faktura_inter['+IntToStr(i)+'].KTGREF')+'  Množství:'+
                            mXMLHead.getElementAsString('faktura_inter['+IntToStr(i)+'].POCET')+'  Cena:'+
                            mXMLHead.getElementAsString('faktura_inter['+IntToStr(i)+'].PRODEJ'));
          end;
          mOrder_ID:=GetOrder_ID(mOS,mOrderRow_ID);
          if not(NxIsEmptyOID(mOrder_ID)) then begin
           if mIOFound.IndexOf(mOrder_ID)<0 then mIOFound.add(mOrder_ID);
          end;
          if NxIsEmptyOID(mIO_ID) then mIO_ID:=GetOrder_ID(mOS,mOrderRow_ID);
          WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(j));
          WaitWin.StepIt;
          end;
         WaitWin.Stop;
         mIOBO:=mos.CreateObject(Class_IssuedOrder);
         mIOBO.Load(mIO_ID,nil);
          mInputParams := TNxParameters.Create;
          mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
          mParam.AsString := 'BFE0000101';
          mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedRows'); // jen povolene radky
          mParam.AsString := mIORowsFound.Text;
          mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
          mParam.AsString := mIO_ID;
          mImportManager := NxCreateDocumentImportManager(mOS, Class_IssuedOrder, Class_ReceiptCard);
            try
              mImportManager.AddInputDocuments(mIOFound);
              mImportManager.LoadParams(mInputParams);
              //mImportManager.ExecuteWizard(mSite);
              mImportManager.Execute;
              mImportManager.CheckOutputDocument;
              mImportManager.OutputDocument.SetFieldValueAsString('DocQueue_ID', 'BFE0000101');
              mImportManager.OutputDocument.SetFieldValueAsString('Firm_ID', mIOBO.GetFieldValueAsString('Firm_Id'));
              mImportManager.OutputDocument.SetFieldValueAsString('FirmOffice_ID', mIOBO.GetFieldValueAsString('FirmOffice_ID'));
              mImportManager.OutputDocument.Save;
              mRows:=mImportManager.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportManager.OutputDocument.GetFieldCode('Rows'));
              for i:=0 to mRows.count-1 do begin

                mDelete:=True;

                mRowBO := mrows.BusinessObject[i];
                for j:= 0 to mXMLHead.getElementsCountInArray('faktura_inter') -1 do begin
                mIOProvideRow_ID:=GetOrderRow_ID(mOS,mXMLHead.getElementAsString('faktura_inter['+IntToStr(j)+'].OID_OBJ'));
                 //NxShowSimpleMessage(mRowBO.GetFieldValueAsString('ProvideRow_ID')+' ###'+mIOProvideRow_ID,mSite);
                  if mRowBO.GetFieldValueAsString('ProvideRow_ID')=mXMLHead.getElementAsString('faktura_inter['+IntToStr(j)+'].OID_OBJ') then begin
                   if mRowBO.GetFieldValueAsInteger('RowType')=3 then begin
                   mRowBO.SetFieldValueAsFloat('UnitPrice',0);
                   mRowBO.SetFieldValueAsFloat('TotalPrice',0);
                   mPrice:=NxSearchReplace(mXMLHead.getElementAsString('faktura_inter['+IntToStr(j)+'].PRODEJ'),Chr(192),'',[srall]);
                   mPrice:=NxSearchReplace(mprice,Chr(160),'',[srall]);
                   if not(NxIsEmptyOID(mRowBO.GetFieldValueAsString('ProvideRow_ID'))) then
                   mRowBO.SetFieldValueAsFloat('UnitPrice',NxIbStrToFloat(mprice));
                   mRowBO.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('faktura_inter['+IntToStr(j)+'].POCET')));

                   mDelete:=false;
                   end;
                  end;
              end;
              if mDelete then mRowBO.MarkForDelete;
            end;
            mImportManager.OutputDocument.save;
            if mIONotFound.count>0 then begin
              for i:=0 to mIONotFound.count-1 do begin
               mMessage:=mMessage+#13#10+mIONotFound.strings[i];
              end;
              NxShowSimpleMessage('Nenalezeno: '+mMessage,mSite);
            end else begin
              NxShowSimpleMessage('Provedeno',msite);
            end;
            Except
              NxShowSimpleMessage(ExceptionMessage,mSite);
            end;
       end;

  end;
end;

function GetOrderRow_ID(var BOS : TNxCustomObjectSpace;var aOBJ_ID : string) : string;
const
  cSQL = 'SELECT ID FROM issuedorders2 where ID=''%s''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    BOS.SQLSelect(Format(cSQL, [aOBJ_ID]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetOrder_ID(var BOS : TNxCustomObjectSpace;var aOrderRow_ID : string) : string;
const
  cSQL = 'SELECT distinct parent_ID FROM issuedorders2 where ID=''%s''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    BOS.SQLSelect(Format(cSQL, [aOrderRow_ID]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function RGBToColor(const R, G, B: Byte): Integer;
begin
	  Result := R or (G shl 8) or (B shl 16);
end;

Procedure SetCellFontProps  (Sender : TObject; var AActColumn: TNxMultiGridCustomColumn; var AFont : TFont);
  begin
    AFont.Color:= RGBToColor(0,0,0);
  end;

Procedure SetBackgroundColor(Sender : TObject; AColumn: TNxMultiGridCustomColumn; const AIndex: Integer; const AMultiSelect: Boolean; const ASelectedActiveRow: Boolean; var ABckColor: TColor);
Var
   mDataSetList: TDataSet;
   mDataSetRows: TDataSet;
   ColorS, mSQL1, mSQL2: String;
   Color: Integer;
   mSite: TSiteForm;
   mGrdList: TMultiGrid;
   mPriceList, mQuantityList: TStringList;
   mPrice, mQuantity:Extended;
   i:integer;
   mDataset: TNxRowsObjectDataSet;
   mObj: TNxCustomBusinessObject;
begin

      mDataSetRows:= AColumn.Grid.DataSource.DataSet;
      mDataset := TNxRowsObjectDataSet(AColumn.Grid.DataSource.DataSet);
      if not Assigned(mDataset.ActiveObject) then Exit;
      mObj := mDataset.ActiveObject;
      //if mDataSetRows.FieldByName('RowType').AsInteger = 3 then
      //begin
        mPriceList:=TStringList.Create;
        mSQL1:='Select ro2.UnitPrice from issuedorders2 ro2 where ro2.ID=''%s'' ';
        mobj.ObjectSpace.SQLSelect(Format(mSQL1,[mObj.GetFieldValueAsString('ProvideRow_ID')]),mPricelist);
        mprice:=0;
        //ABckColor:=RGBToColor(255,228,181);
        if mPriceList.count>0 then mPrice:=NxibStrToFloat(mPriceList.Strings[0]);
        //NxShowSimpleMessage(Format(mSQL1,[mObj.GetFieldValueAsString('ProvideRow_ID')]),nil);
        if mPrice>0 then begin
        if  mprice>mObj.GetFieldValueAsFloat('UnitPrice') then ABckColor:=RGBToColor(255,228,181);
        if  mprice<mObj.GetFieldValueAsFloat('UnitPrice') then ABckColor:=RGBToColor(255,182,193);
       end;
   ///end;  }
end;



begin
end.