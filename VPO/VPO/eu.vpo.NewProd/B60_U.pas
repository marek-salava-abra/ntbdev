uses 'eu.vpo.NewProd.fce';

const
  cRowDescriptionb = ['Position', 'Storecard_code', 'quantity_ks', 'price','Glass_X', 'Glass_Y', 'Glass_colour', 'Quantity_m', 'qunit', 'Storecard_name'];
  cSeparatorb = ';';

{
  funkce rozloží vstupní parametry a uloží je do TNxParameters > hierarchická struktura s pojmenovanými parametry
  pořadí parametru v řetězcích a jejich pojmenování je definováno poli cHeadDescription a cRowDescription
}
function ParseDatab(ARows : TStrings ) : TNxParameters;
var
  mRows, mRow : TNxParameters;
  i, j, mPos : integer;
  mToken, mStr : string;
  x : TStringList;
begin
  OutputDebugString('Enter procedure ParseData');
  Result := TNxParameters.Create;
  mRows := TNxParameters(Result.GetOrCreateParam(dtList, 'rows', pkInput));
  for j := 0 to ARows.Count - 1 do begin
    mRow := TNxParameters(mRows.GetOrCreateParam(dtList, IntToStr(j), pkInput));
    mStr := ARows.Strings[j];
   for i := 0 to  Length(cRowDescriptionb) - 1 do begin
      mPos := AnsiPos(cSeparatorb, mStr);
      if mPos = 0 then
        mPos := Length(mStr) + 1;
      mToken := NxLeft(mStr, mPos - 1);
      mStr := copy(mStr, mPos + 1, Length(mStr) - mPos);
      mRow.GetOrCreateParam(dtString, cRowDescriptionb[i], pkInput).AsString := Trim(mToken);
    end;
  end;

//  Result.GetOrCreateParam(dtString, 'id', pkInput).AsString := '0000000000';
  OutputDebugString('Leave procedure ParseData');
end;




procedure Parse_B60_U(var OS: TNxCustomObjectSpace;var aDirectory: string;var aFileName: string;var aBusOrder_ID:string;);
Var
  mFile : TstringList;
  mHeader, mStoreCard_id, mBusOrder_id, mDivision_ID,mParent_ID: string;
  mParams, mParRow : TNxParameters;
  i : integer;
  mPrice: double;
  mHead,mRow, mStoreCard, mBusOrder, mbusorder2: TNxCustomBusinessObject;
  mRows : TNxCustomBusinessMonikerCollection;
  mMemory:TMemoryStream;
  mBytes:TBytes;
begin
  try
    mFile := TStringList.Create();
    try
      mMemory:= TMemoryStream.Create;
      mMemory.LoadFromFile(aDirectory +'\'+ aFileName);
      mBytes:=mMemory.GetBytes;
      mFile.Text := TEncoding.UTF8.GetString(mBytes);
      if mFile.Count <=1 then
        RaiseException(format('Soubor %s má málo řádku', [aFileName]));
      mHeader := mFile.Strings[0];
      mFile.Delete(0);
      mParams := ParseDatab(mFile);
      try
      mHead := OS.CreateObject('01CPMINJW3DL342X01C0CX3FCC');
      mBusOrder_id:=aBusOrder_ID;
      mBusOrder:=OS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
      mBusOrder.Load(mBusOrder_id,nil);
      mHead.New;
      mHead.Prefill;
      //mHead.SetFieldValueAsString('firm_id','10G0000101');
      mHead.SetFieldValueAsString('Description','Kováni pro zakázku '+ mBusOrder.GetFieldValueAsString('Code'));
        mhead.SetFieldValueAsString('Docqueue_id','3Z20000101');
        mhead.SetFieldValueAsString('Firm_id',mBusOrder.GetFieldValueAsString('Firm_ID'));
        if not(NxIsEmptyOID(mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'))) then mHead.SetFieldValueAsString('FirmOffice_ID',mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'));
        mHead.SetFieldValueAsBoolean('Confirmed',true);
       mRows := mHead.GetCollectionMonikerForFieldCode(mHead.GetFieldCode('Rows'));
      for i := 0 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
        mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
        if mParRow.ParamByName('Quantity_ks').AsFloat>0 then begin
        mRow := mRows.AddNewObject;
        mRow.Prefill;
        mRow.SetFieldValueAsInteger('RowType', 3);
        mRow.SetFieldValueAsString('Store_ID','1000000101');
        mRow.SetFieldValueAsString('Division_ID', mBusOrder.GetFieldValueAsString('Division_ID'));
        mRow.SetFieldValueAsString('BusOrder_ID', mBusOrder_id);
        mrow.SetFieldValueAsString('U_Position',mParRow.ParamByName('Position').AsString);
        mStoreCard_ID := scrGetStoreCard_ID(OS, 'Code', mParRow.ParamByName('Storecard_code').AsString);
        if mStoreCard_id='' then mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes', mParRow.ParamByName('Storecard_code').AsString);
        if mStoreCard_id='' then mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes2', mParRow.ParamByName('Storecard_code').AsString);
        if mStoreCard_id='' then mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes3', mParRow.ParamByName('Storecard_code').AsString);
        if mStoreCard_id='' then mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes4', mParRow.ParamByName('Storecard_code').AsString);
        if mStoreCard_ID='' then begin
         mStoreCard := OS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
         mStorecard.New;
         mStorecard.Prefill;
         mStorecard.SetFieldValueAsString('Code',mParRow.ParamByName('Storecard_code').AsString);
         mStorecard.SetFieldValueAsString('StoreCardCategory_id','E000000101');
         mStoreCard.SetFieldValueAsString('VatRate_id','02100X0000');
         mStoreCard.SetFieldValueAsString('Name',mParRow.ParamByName('Storecard_name').AsString);
         mStoreCard.SetFieldValueAsString('Specification','IMPORT B60');
         mStoreCard.Save;
         mStoreCard_id:=mStoreCard.OID;
         mStorecard.Free;
        end;
        //  RaiseException(Format(errStoreCardNotFound, [mParRow.ParamByName('Storecard_code').AsString]));
        mRow.SetFieldValueAsString('StoreCard_ID', mStoreCard_ID);
        mStoreCard := OS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
        mStoreCard.Load(mStoreCard_ID, nil);
        //showmessage(mStoreCard.GetFieldValueAsString('code'));
        if (mParRow.ParamByName('qunit').AsString='') then mRow.SetFieldValueAsFloat('Quantity', mParRow.ParamByName('Quantity_ks').AsFloat);
        mRow.SetFieldValueAsString('qunit', mStoreCard.GetFieldValueAsString('MainUnitCode'));
        mRow.SetFieldValueAsString('VATRate_ID', mStoreCard.GetFieldValueAsString('VatRate_ID'));
        mRow.SetFieldValueAsFloat('UnitPrice', NxIBStrToFloat(mParRow.ParamByName('price').AsString));
        mRow.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
        end;
      end;
         mHead.Save;


{        mParams.SaveToFile('d:\params.dat');
        mFile.Clear;
        mFile.Text := mParams.Text;
        mFile.SaveToFile('d:\params.txt');}
      finally
        mParams.Free;
      end;
    finally
      mFile.Free;
    end;
  except
    RaiseException(ExceptionMessage);
  end;
end;


begin
end.