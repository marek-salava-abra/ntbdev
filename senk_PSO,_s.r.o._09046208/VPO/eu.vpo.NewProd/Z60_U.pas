uses 'eu.vpo.NewProd.fce';
const
  cRowDescriptionZ60 = ['Position', 'Storecard_code', 'quantity_ks', 'price','Glass_X', 'Glass_Y', 'Glass_colour', 'Quantity_m', 'qunit', 'Storecard_name'];
  cSeparatorz60 = ';';

{
  funkce rozloží vstupní parametry a uloží je do TNxParameters > hierarchická struktura s pojmenovanými parametry
  pořadí parametru v řetězcích a jejich pojmenování je definováno poli cHeadDescription a cRowDescription
}
function ParseDataZ60(ARows : TStrings ) : TNxParameters;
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
   for i := 0 to  Length(cRowDescriptionZ60) - 1 do begin
      mPos := AnsiPos(cSeparatorz60, mStr);
      if mPos = 0 then
        mPos := Length(mStr) + 1;
      mToken := NxLeft(mStr, mPos - 1);
      mStr := copy(mStr, mPos + 1, Length(mStr) - mPos);
      mRow.GetOrCreateParam(dtString, cRowDescriptionZ60[i], pkInput).AsString := Trim(mToken);
    end;
  end;

//  Result.GetOrCreateParam(dtString, 'id', pkInput).AsString := '0000000000';
  OutputDebugString('Leave procedure ParseData');
end;




procedure  Parse_Z60_U(OS: TNxCustomObjectSpace; var aDirectory: string;var aFileName: string; var aBusOrder_ID:String);
Var
  mFile : TstringList;
  mHeader, mStoreCard_id, mBusOrder_id, mparent_ID, mOrder_ID : string;
  mParams, mParRow : TNxParameters;
  i,j : integer;
  mPrice: double;
  mHead,mRow, mStoreCard, mBusOrder, mBusOrder2: TNxCustomBusinessObject;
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
      mParams := ParseDataZ60(mFile);
      try
      mHead := OS.CreateObject('01CPMINJW3DL342X01C0CX3FCC');
      mBusOrder_id:=aBusOrder_ID;
      mBusOrder:=OS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
      mBusOrder.Load(mBusOrder_id,nil);
      mOrder_id:=scrGetReceivedOrder_ID(OS,'X_zakazkaz','Z'+mBusOrder.GetFieldValueAsString('Code'));
      if NxIsEmptyOID(mOrder_ID) then begin
      mHead.New;
      mHead.Prefill;
      //mHead.SetFieldValueAsString('firm_id','10G0000101');
      mHead.SetFieldValueAsString('Description','Příslušenství pro zakázku '+mBusOrder.GetFieldValueAsString('Code'));
      mHead.SetFieldValueAsString('X_zakazkaz','Z'+mBusOrder.GetFieldValueAsString('Code'));
        mhead.SetFieldValueAsString('Docqueue_id','1230000101');
        mHead.SetFieldValueAsString('Firm_ID',mBusOrder.GetFieldValueAsString('Firm_ID'));
        if not(NxIsEmptyOID(mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'))) then mHead.SetFieldValueAsString('FirmOffice_ID',mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'));
        mHead.SetFieldValueAsBoolean('Confirmed',true);
      end;
      if not (NxIsEmptyOID(mOrder_ID)) then begin
      mhead.load(mOrder_ID,nil);
      if not(NxIsEmptyOID(mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'))) then mHead.SetFieldValueAsString('FirmOffice_ID',mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'));
      mrows:=mhead.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('Rows'));
      for j:=0 to mrows.Count-1 do begin
      mRow:=mrows.BusinessObject[j];
         if mRow.getfieldvalueasinteger('RowType')>0 then mRow.MarkForDelete;
      end;
      end;
       mRows := mHead.GetCollectionMonikerForFieldCode(mHead.GetFieldCode('Rows'));
      for i := 0 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
        mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
        if {(not(nxleft(mParRow.ParamByName('Storecard_code').AsString,4)='MOPR') and} not(nxleft(mParRow.ParamByName('Storecard_code').AsString,4)='INFO') then begin
        if not(NxIsBlank(mParRow.ParamByName('Position').AsString)) then begin
         mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes', (NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));
        if mStoreCard_id='' then mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes2', (NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));
        if mStoreCard_id='' then mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes3', (NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));
        if mStoreCard_id='' then mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes4', (NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));
        if mStoreCard_id='' then  mStoreCard_ID := scrGetStoreCard_ID(OS, 'Code', (NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));
        if (mStoreCard_ID='') and not(nxleft(mParRow.ParamByName('Storecard_code').AsString,4)='MOPR')  then begin
         mStoreCard := OS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
         mStorecard.New;
         mStorecard.Prefill;
         mStorecard.SetFieldValueAsString('Code',(NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));
         mStorecard.SetFieldValueAsString('StoreCardCategory_id','B000000101');
         mStoreCard.SetFieldValueAsString('VatRate_id','02100X0000');
         mStoreCard.SetFieldValueAsString('Name',(mParRow.ParamByName('Storecard_name').AsString));
         mStoreCard.SetFieldValueAsString('X_Klaes', mParRow.ParamByName('Storecard_code').AsString);
         mStoreCard.SetFieldValueAsString('Specification','IMPORT Z60');
         mStoreCard.Save;
         mStoreCard_id:=mStoreCard.OID;
         mStorecard.Free;
        end;
        if not(NxIsEmptyOID(mStoreCard_id)) then begin
        mRow := mRows.AddNewObject;
        mRow.Prefill;
        mRow.SetFieldValueAsInteger('RowType', 3);
        mRow.SetFieldValueAsString('Store_ID','1000000101');
        mRow.SetFieldValueAsString('Division_ID', mbusOrder.GetFieldValueAsString('Division_ID'));
        mRow.SetFieldValueAsString('BusOrder_ID', mBusOrder_id);
        mrow.SetFieldValueAsString('U_Position',mParRow.ParamByName('Position').AsString);
        if (nxleft(mParRow.ParamByName('Storecard_code').AsString,4)='MOPR') then mStoreCard_id:=scrGetStoreCardRel_ID(os,(NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));

        //  RaiseException(Format(errStoreCardNotFound, [mParRow.ParamByName('Storecard_code').AsString]));
        mRow.SetFieldValueAsString('StoreCard_ID', mStoreCard_ID);
        mStoreCard := OS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
        mStoreCard.Load(mStoreCard_ID, nil);
        //showmessage(mStoreCard.GetFieldValueAsString('code')+' '+inttostr(i));
        //if not(mParRow.ParamByName('qunit').AsString='ks') then mRow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString));
        //if (mParRow.ParamByName('qunit').AsString='ks') then mRow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString));
        if (NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)>0) then mRow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString));
        if not(NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)>0) then mRow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString));
        if mrow.GetFieldValueAsFloat('Quantity')=0 then mrow.SetFieldValueAsFloat('Quantity',1);
        mRow.SetFieldValueAsString('qunit', mStoreCard.GetFieldValueAsString('MainUnitCode'));
        mRow.SetFieldValueAsString('VATRate_ID', mStoreCard.GetFieldValueAsString('VatRate_ID'));
        mRow.SetFieldValueAsFloat('UnitPrice', NxIBStrToFloat(mParRow.ParamByName('price').AsString));
        mrow.SetFieldValueAsString('U_Position',mParRow.ParamByName('Position').AsString);
        mRow.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));

        end;
       end;
       end;
      end;
         if mrows.count>0 then mHead.Save;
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