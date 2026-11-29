uses 'eu.vpo.NewProd.fce';

const
  cRowDescriptiongg61 = ['Position', 'Storecard_code', 'quantity_ks', 'price','Glass_X', 'Glass_Y', 'Glass_colour', 'Quantity_m', 'qunit', 'Storecard_name'];
  cSeparatorg61 = ';';

{
  funkce rozloží vstupní parametry a uloží je do TNxParameters > hierarchická struktura s pojmenovanými parametry
  pořadí parametru v řetězcích a jejich pojmenování je definováno poli cHeadDescription a cRowDescription
}
function ParseDataG61(ARows : TStrings ) : TNxParameters;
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
   for i := 0 to  Length(cRowDescriptiongg61) - 1 do begin
      mPos := AnsiPos(cSeparatorg61, mStr);
      if mPos = 0 then
        mPos := Length(mStr) + 1;
      mToken := NxLeft(mStr, mPos - 1);
      mStr := copy(mStr, mPos + 1, Length(mStr) - mPos);
      mRow.GetOrCreateParam(dtString, cRowDescriptiongg61[i], pkInput).AsString := Trim(mToken);
    end;
  end;

//  Result.GetOrCreateParam(dtString, 'id', pkInput).AsString := '0000000000';
  OutputDebugString('Leave procedure ParseData');
end;




procedure  Parse_G61_U(OS: TNxCustomObjectSpace;var aDirectory: string; var aFileName: string; var aBusOrder_ID:string);
Var
  mFile : TstringList;
  mHeader, mStoreCard_id, mBusOrder_id, mparent_id, aStoreCard_ID : string;
  mParams, mParRow : TNxParameters;
  i : integer;
  mString: String;
  mHead,mRow, mStoreCard, mBusOrder, mBusOrder2: TNxCustomBusinessObject;
  mRows : TNxCustomBusinessMonikerCollection;
begin
  try
    mFile := TStringList.Create();
    try
      mFile.LoadFromFile(aDirectory +'\'+ aFileName);
      if mFile.Count <=1 then
        RaiseException(format('Soubor %s má málo řádku', [aFileName]));
      mHeader := mFile.Strings[0];
      mFile.Delete(0);
      mParams := ParseDataG61(mFile);
      try
      mHead := OS.CreateObject('01CPMINJW3DL342X01C0CX3FCC');
      mBusOrder_id:=aBusOrder_ID;
      mBusOrder:=OS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
      mBusOrder.Load(mBusOrder_id,nil);

      mHead.New;
      mHead.Prefill;
      //mHead.SetFieldValueAsString('firm_id','10G0000101');
      mHead.SetFieldValueAsString('Description','Výplně pro zakázku '+ mBusOrder.GetFieldValueAsString('Code'));
      mhead.SetFieldValueAsString('Docqueue_id','2Z20000101');
      mHead.SetFieldValueAsString('Firm_ID',mBusOrder.GetFieldValueAsString('Firm_ID'));
      if not(NxIsEmptyOID(mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'))) then mHead.SetFieldValueAsString('FirmOffice_ID',mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'));
      mHead.SetFieldValueAsBoolean('Confirmed',true);
       mRows := mHead.GetCollectionMonikerForFieldCode(mHead.GetFieldCode('Rows'));
      for i := 0 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
        mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
        if not (trim(mParRow.ParamByName('Storecard_code').asstring)='') and (mParRow.ParamByName('Quantity_ks').AsFloat>0) then begin
        mRow := mRows.AddNewObject;
        mRow.Prefill;
        mRow.SetFieldValueAsInteger('RowType', 3);
        mRow.SetFieldValueAsString('Store_ID','1000000101');
        mRow.SetFieldValueAsString('Division_ID', mBusOrder.GetFieldValueAsString('Division_ID'));
        mRow.SetFieldValueAsString('BusOrder_ID', mBusOrder_id);
        AStoreCard_id:=scrGetStoreCard_ID(OS,'Code',mBusOrder.GetFieldValueAsString('Code')+'-Vypln');
          if NxIsEmptyOID(astorecard_id) then begin
              mStoreCard := OS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
              mStoreCard.New;
              mStoreCard.Prefill;
              mStoreCard.SetFieldValueAsString('Code',mBusOrder.GetFieldValueAsString('Code')+'-Vypln');
              mStoreCard.SetFieldValueAsString('name', 'Výplň '+mBusOrder.GetFieldValueAsString('Code'));
              mStoreCard.SetFieldValueAsString('VatRate_ID', '02100X0000');
              mStorecard.SetFieldValueAsString('StoreCardCategory_id','2000000101');
              mStoreCard.Save;
              astorecard_id:=mStoreCard.OID;
              mstorecard.free;

          end;


        mStoreCard_ID := aStoreCard_ID;
        //  RaiseException(Format(errStoreCardNotFound, [mParRow.ParamByName('Storecard_code').AsString]));
        mRow.SetFieldValueAsString('StoreCard_ID', mStoreCard_ID);
        mStoreCard := OS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
        mStoreCard.Load(mStoreCard_ID, nil);
        //showmessage(mStoreCard.GetFieldValueAsString('code'));
        mRow.SetFieldValueAsFloat('Quantity', mParRow.ParamByName('Quantity_ks').AsFloat);
        mRow.SetFieldValueAsFloat('U_glass_x', mParRow.ParamByName('glass_x').AsFloat);
        mRow.SetFieldValueAsFloat('U_glass_y', mParRow.ParamByName('glass_Y').AsFloat);
        mRow.SetFieldValueAsString('qunit', mStoreCard.GetFieldValueAsString('MainUnitCode'));
        mRow.SetFieldValueAsString('VATRate_ID', mStoreCard.GetFieldValueAsString('VatRate_ID'));
        mRow.SetFieldValueAsFloat('UnitPrice', NxIBStrToFloat(mParRow.ParamByName('price').AsString));
        mrow.SetFieldValueAsString('U_Position',mParRow.ParamByName('Position').AsString);
        //mRow.SetFieldValueAsDateTime('DeliveryDate$date', mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
        //ShowMessage(DateToStr(mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date')));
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