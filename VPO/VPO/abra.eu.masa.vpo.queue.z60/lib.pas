uses 'abra.eu.masa.vpo.queue.z60.fce';
const
  cRowDescription = ['Position', 'Storecard_code', 'quantity_ks', 'price','Glass_X', 'Glass_Y', 'Glass_colour', 'Quantity_m', 'qunit', 'Storecard_name'];
  cSeparator = ';';
  errStoreCardNotFound = 'Skladová karta s kodem %s nenalezena.';

{
  funkce rozloží vstupní parametry a uloží je do TNxParameters > hierarchická struktura s pojmenovanými parametry
  pořadí parametru v řetězcích a jejich pojmenování je definováno poli cHeadDescription a cRowDescription
}
function ParseData(ARows : TStrings ) : TNxParameters;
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
   for i := 0 to  Length(cRowDescription) - 1 do begin
      mPos := AnsiPos(cSeparator, mStr);
      if mPos = 0 then
        mPos := Length(mStr) + 1;
      mToken := NxLeft(mStr, mPos - 1);
      mStr := copy(mStr, mPos + 1, Length(mStr) - mPos);
      mRow.GetOrCreateParam(dtString, cRowDescription[i], pkInput).AsString := Trim(mToken);
    end;
  end;

//  Result.GetOrCreateParam(dtString, 'id', pkInput).AsString := '0000000000';
  OutputDebugString('Leave procedure ParseData');
end;




procedure  ReveivedOrders2(OS: TNxCustomObjectSpace; var ProcessContinue: Boolean; Directory: string; FileName: string);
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
      mMemory.LoadFromFile(Directory +'\'+ FileName);
      mBytes:=mMemory.GetBytes;
      mFile.Text := TEncoding.CP852.GetString(mBytes);
      if mFile.Count <=1 then
        RaiseException(format('Soubor %s má málo řádku', [FileName]));
      mHeader := mFile.Strings[0];
      mFile.Delete(0);
      mParams := ParseData(mFile);
      try
      mHead := OS.CreateObject('01CPMINJW3DL342X01C0CX3FCC');
      mBusOrder_id:=scrGetBusOrder_ID(OS,'code',trim(nxleft(mheader,Length(mheader)-1)));
      if mBusOrder_ID='' then begin
        mBusOrder:=OS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
        mBusOrder2:=OS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
        mBusOrder.New;
        mBusORder.Prefill;
        mBusOrder.SetFieldValueAsString('Code',trim(nxleft(mheader,Length(mheader)-1)));
        mparent_ID:=scrGetBusOrder_ID(OS,'code',trim(nxleft(mheader,Length(mheader)-2)));
        if mParent_ID<>'' then begin
        mbusorder.SetFieldValueAsString('Parent_ID',mParent_ID);
        mbusorder2.Load(mparent_id,nil);
        mbusorder.SetFieldValueAsString('Division_ID',mbusorder2.GetFieldValueAsString('Division_ID'));
        if AnsiRightStr(mBusOrder.GetFieldValueAsString('Code'),1)='J' then mbusorder.SetFieldValueAsString('Division_ID','1P10000101');
        mbusorder.SetFieldValueAsString('Firm_ID',mbusorder2.GetFieldValueAsString('Firm_ID'));
        mBusOrder.SetFieldValueAsString('Name',mBusorder2.GetFieldValueAsString('Name'));
        mbusorder.SetFieldValueAsDateTime('PlannedEnddate$date',mbusorder2.GetFieldValueAsDateTime('PlannedEnddate$date'));
        mBusOrder.SetFieldValueAsDateTime('X_datummontaze',mbusorder2.GetFieldValueAsDateTime('X_datummontaze'));
        mBusOrder.SetFieldValueAsInteger('X_typ_zakazky',2);
        end;
        mBusOrder.Save;
        mBusOrder_ID:=mBusOrder.OID;
        mBusOrder.free;
    end;
      mBusOrder:=OS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
      mBusOrder.Load(mBusOrder_id,nil);
      mOrder_id:=scrGetReceivedOrder_ID(OS,'X_zakazkaz','Z'+trim(nxleft(mheader,Length(mheader)-1)));
      if NxIsEmptyOID(mOrder_ID) then begin
      mHead.New;
      mHead.Prefill;
      //mHead.SetFieldValueAsString('firm_id','10G0000101');
      mHead.SetFieldValueAsString('Description','Příslušenství pro zakázku '+ trim(nxleft(mheader,Length(mheader)-1)));
      mHead.SetFieldValueAsString('X_zakazkaz','Z'+trim(nxleft(mheader,Length(mheader)-1)));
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
        if (not(nxleft(mParRow.ParamByName('Storecard_code').AsString,4)='MOPR') and not(nxleft(mParRow.ParamByName('Storecard_code').AsString,4)='INFO')) then begin
        mRow := mRows.AddNewObject;
        mRow.Prefill;
        mRow.SetFieldValueAsInteger('RowType', 3);
        mRow.SetFieldValueAsString('Store_ID','1000000101');
        mRow.SetFieldValueAsString('Division_ID', mbusOrder.GetFieldValueAsString('Division_ID'));
        if AnsiRightStr(mBusOrder.GetFieldValueAsString('Code'),1)='J' then begin
        mRow.SetFieldValueAsString('Store_ID','2A00000101');
        mRow.SetFieldValueAsString('Division_ID','1P10000101');
        end;
        mRow.SetFieldValueAsString('BusOrder_ID', mBusOrder_id);
        mrow.SetFieldValueAsString('U_Position',mParRow.ParamByName('Position').AsString);
        mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes', (NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));
        if mStoreCard_id='' then mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes2', (NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));
        if mStoreCard_id='' then mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes3', (NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));
        if mStoreCard_id='' then mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes4', (NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));
        if mStoreCard_id='' then  mStoreCard_ID := scrGetStoreCard_ID(OS, 'Code', (NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));
        if mStoreCard_ID='' then begin
         mStoreCard := OS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
         mStorecard.New;
         mStorecard.Prefill;
         mStorecard.SetFieldValueAsString('Code',(NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));
         mStorecard.SetFieldValueAsString('StoreCardCategory_id','B000000101');
         mStoreCard.SetFieldValueAsString('VatRate_id','02100X0000');
         mStoreCard.SetFieldValueAsString('Name',(mParRow.ParamByName('Storecard_name').AsString));
         mStoreCard.SetFieldValueAsString('X_Klaes',(NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));
         mStoreCard.SetFieldValueAsString('Specification','IMPORT');
         mStoreCard.Save;
         mStoreCard_id:=mStoreCard.OID;
         mStorecard.Free;
        end;
        //  RaiseException(Format(errStoreCardNotFound, [mParRow.ParamByName('Storecard_code').AsString]));
        mRow.SetFieldValueAsString('StoreCard_ID', mStoreCard_ID);
        mStoreCard := OS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
        mStoreCard.Load(mStoreCard_ID, nil);
        //showmessage(mStoreCard.GetFieldValueAsString('code'));
        //if not(mParRow.ParamByName('qunit').AsString='ks') then mRow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString));
        //if (mParRow.ParamByName('qunit').AsString='ks') then mRow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString));
        if (NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)>0) then mRow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString));
        if not(NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)>0) then mRow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString));
        mRow.SetFieldValueAsString('qunit', mStoreCard.GetFieldValueAsString('MainUnitCode'));
        mRow.SetFieldValueAsString('VATRate_ID', mStoreCard.GetFieldValueAsString('VatRate_ID'));
        mRow.SetFieldValueAsFloat('UnitPrice', NxIBStrToFloat(mParRow.ParamByName('price').AsString));
        mRow.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
       end;
       {if (nxleft(mParRow.ParamByName('Storecard_code').AsString,4)='MOPR') and (NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)>0) then begin
        mstorecard_id:= scrGetStoreCardRel_ID(OS, mbusOrder.GetFieldValueAsString('Division_ID'), mParRow.ParamByName('Storecard_code').AsString);
        if not(mStoreCard_id='') then begin
        mStoreCard := OS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
        mStoreCard.Load(mStoreCard_ID, nil);
        mRow := mRows.AddNewObject;
        mRow.Prefill;
        mRow.SetFieldValueAsInteger('RowType', 3);
        mRow.SetFieldValueAsString('Store_ID','1000000101');
        mRow.SetFieldValueAsString('StoreCard_ID',mStoreCard_id);
        mRow.SetFieldValueAsString('Division_ID', mbusOrder.GetFieldValueAsString('Division_ID'));
        mRow.SetFieldValueAsString('BusOrder_ID', mBusOrder_id);
        mrow.SetFieldValueAsString('U_Position',mParRow.ParamByName('Position').AsString);
        //showmessage(mStoreCard.GetFieldValueAsString('code'));
        if not(mParRow.ParamByName('qunit').AsString='ks') then mRow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString));
        if (mParRow.ParamByName('qunit').AsString='ks') then mRow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString));
        mRow.SetFieldValueAsString('qunit', mStoreCard.GetFieldValueAsString('MainUnitCode'));
        mRow.SetFieldValueAsString('VATRate_ID', mStoreCard.GetFieldValueAsString('VatRate_ID'));
        mRow.SetFieldValueAsFloat('UnitPrice', NxIBStrToFloat(mParRow.ParamByName('price').AsString));
        mRow.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
        end;
       end;}
      end;
         if mrows.count>0 then mHead.Save;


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
    ProcessContinue := False;
    RaiseException(ExceptionMessage);
  end;
end;

begin
end.