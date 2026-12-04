uses 'abra.eu.masa.vena.importOP.fce';
const
  cRowDescription = ['prijmeni','ulice','mesto','psc','telefon',
  'email','order_id','order_number','created','platba','zeme',
  'jmeno_produktu','identifikator','cenabezDPH','DPH','cena','balast','doprava','nic','cenaDPbezDPH','DPH','cenaDP','sleva','mnozstvi','ic','dic',
  'id_zasilkovna','vaha','VATZeme', 'stredisko'
];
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




procedure  ReveivedOrders(OS: TNxCustomObjectSpace; var ProcessContinue: Boolean; Directory: string; FileName: string);
Var
  mFile : TstringList;
  mHeader, mStoreCard_id,mPrice, mFirm_id, mOrder_ID : string;
  mParams, mParRow : TNxParameters;
  i : integer;
  mHead, mRow, mFirm, mReceivedOrder  : TNxCustomBusinessObject;
  mRows : TNxCustomBusinessMonikerCollection;
begin
  //NxScriptingLog.EnterSection('ReveivedOrders', logNotice);
  try
  try
    mFile := TStringList.Create();
    try
      mFile.LoadFromFile(Directory +'\'+ FileName);
      if mFile.Count <=0 then
        RaiseException(format('Soubor %s má málo řádku', [FileName]));
      //mHeader := mFile.Strings[0];
      //mFile.Delete(0);
      mParams := ParseData(mFile);
      try
      //NxScriptingLog.WriteEvent(logDebug, 'Before for TNxParameters(mParams.GetOrCreateParam(dtList, ''rows'', pkInput)).Count');
      for i := 0 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin

        mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
        mStoreCard_id:=scrGetStoreCard_ID(OS,'EAN',mParRow.ParamByName('identifikator').AsString);
        mOrder_id:= scrGetOrder_ID(OS, mParRow.ParamByName('order_number').AsString,  mParRow.ParamByName('order_id').AsString);
        //NxScriptingLog.WriteEvent(logDebug, 'Order_ID' + mOrder_id);
        if NxIsEmptyOID(mOrder_ID) then begin
          mFirm_ID:='';
          mHead := OS.CreateObject('01CPMINJW3DL342X01C0CX3FCC');
          mHead.New;
          mHead.Prefill;
          mHead.SetFieldValueAsString('DocQueue_ID','E110000101');
          mFirm_id:=GetFirm_ID(OS,'OrgIdentNumber',mParRow.ParamByName('ic').AsString);
          if nxisemptyOID(mfirm_ID) then mFirm_id:=GetFirm_ID(OS,'VatIdentNumber',mParRow.ParamByName('dic').AsString);
          if NxIsEmptyOID(mFirm_id) then
          mHead.SetFieldValueAsString('firm_id','T210000102')
          else
          mhead.SetFieldValueAsString('Firm_id',mFirm_id);
          mHead.SetFieldValueAsBoolean('PricesWithVAT',False);
          mHead.SetFieldValueAsString('ExternalNumber',mParRow.ParamByName('order_number').AsString);
          mHead.SetFieldValueAsString('X_order_id',mParRow.ParamByName('order_id').AsString);
          mHead.SetFieldValueAsString('X_name',mParRow.ParamByName('prijmeni').AsString);
          mHead.SetFieldValueAsString('X_street',mParRow.ParamByName('ulice').AsString);
          mHead.SetFieldValueAsString('X_city',mParRow.ParamByName('mesto').AsString);
          mHead.SetFieldValueAsString('X_PostCode',mParRow.ParamByName('psc').AsString);
          mHead.SetFieldValueAsString('X_PhoneNumber',mParRow.ParamByName('telefon').AsString);
          mHead.SetFieldValueAsString('X_email',mParRow.ParamByName('email').AsString);
          mHead.SetFieldValueAsString('PaymentType_ID',GetPT_ID(OS,mParRow.ParamByName('platba').AsString));
          mHead.SetFieldValueAsString('TransportationType_ID',GetTT_ID(OS,mParRow.ParamByName('doprava').AsString));
          mHead.SetFieldValueAsString('X_LP_DeliveryPointID',mParRow.ParamByName('id_zasilkovna').AsString);
          mHead.SetFieldValueAsFloat('X_LP_Weight',NxIBStrToFloat(mParRow.ParamByName('Vaha').AsString));
          mhead.SetFieldValueAsInteger('TotalRounding',257);
          mHead.SetFieldValueAsDateTime('DocDate$DATE', StrToDate(mParRow.ParamByName('created').AsString));
          if not(mParRow.ParamByName('zeme').AsString='CZ') then begin
            mHead.SetFieldValueAsInteger('TradeType',7);
            mhead.SetFieldValueAsString('Country_ID','00000'+mParRow.ParamByName('zeme').AsString+'000');
            mhead.SetFieldValueAsString('Currency_ID','0000EUR000');
            mhead.SetFieldValueAsInteger('TotalRounding',-16776959);
            
            
          end;
           if (mParRow.ParamByName('zeme').AsString='SK') and (mhead.GetFieldValueAsDateTime('DocDate$Date')>42438) then begin
            mHead.SetFieldValueAsInteger('TradeType',7);
            mhead.SetFieldValueAsString('VATCountry_ID','00000CZ000');
           end;
          if (mParRow.ParamByName('zeme').AsString='PL') then begin
            mhead.SetFieldValueAsString('Currency_ID','0000PLN000');
            mhead.SetFieldValueAsString('VATCountry_ID','00000CZ000');
            mhead.SetFieldValueAsInteger('TotalRounding',-16776959);
          end;
          //cenaDPbezDPH
          if strtofloat(NxSearchReplace(mParRow.ParamByName('cenaDPbezDPH').Asstring,'.',',',2))>0 then begin
          mRows := mHead.GetCollectionMonikerForFieldCode(mHead.GetFieldCode('Rows'));
          mRow := mRows.AddNewObject;
          mRow.Prefill;
          mRow.SetFieldValueAsInteger('RowType', 1);
          mRow.SetFieldValueAsString('Division_ID', '7200000101');
          if AnsiRightStr(mParRow.ParamByName('stredisko').Asstring,2)='15' then mRow.SetFieldValueAsString('Division_ID', 'A200000101');
          mRow.SetFieldValueAsString('VATRate_ID', '02100X0000');
          if (mParRow.ParamByName('zeme').AsString='SK') and (mHead.GetFieldValueAsInteger('TradeType')=7) then begin
           mRow.SetFieldValueAsString('VATRate_ID', '3660000101');
           mRow.SetFieldValueAsFloat('VATRate', 23);
           //
           mRow.SetFieldValueAsInteger('OSSSupplyType',1);
           //NxShowSimpleMessage(FloatToStr(mRow.GetFieldValueAsFloat('VatRate')),nil);
          end;
          if (mParRow.ParamByName('zeme').AsString='PL') and (mHead.GetFieldValueAsInteger('TradeType')=7) then begin
           mRow.SetFieldValueAsString('VATRate_ID', '02300XPL00');
           mRow.SetFieldValueAsFloat('VATRate', 23);
           mRow.SetFieldValueAsInteger('OSSSupplyType',1);
          end;
          mRow.SetFieldValueAsString('Text',mParRow.ParamByName('doprava').Asstring);
          mrow.SetFieldValueAsFloat('TotalPrice',strtofloat(NxSearchReplace(mParRow.ParamByName('cenaDPbezDPH').Asstring,'.',',',2)));
          mRow.SetFieldValueAsInteger('PosIndex',99);
          
          end;
          mhead.Save;
          mOrder_ID:=mhead.GetFieldValueAsString('ID');
          mhead.free;
        end;
      mHead := OS.CreateObject('01CPMINJW3DL342X01C0CX3FCC');
      mHead.load(mOrder_ID,nil);
       mRows := mHead.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('Rows'));
         if not(trim(mParRow.ParamByName('identifikator').AsString)='') then
         mStoreCard_id:=scrGetStoreCard_ID(OS,'EAN',mParRow.ParamByName('identifikator').AsString);
        if not(mStoreCard_id='') then begin
        mRow := mRows.AddNewObject;
        mRow.Prefill;
        mRow.SetFieldValueAsInteger('RowType', 3);
        mRow.SetFieldValueAsString('Store_ID', '1000000101');
        mRow.SetFieldValueAsString('Division_ID', '7200000101');
        if AnsiRightStr(mParRow.ParamByName('stredisko').Asstring,2)='15' then mRow.SetFieldValueAsString('Division_ID', 'A200000101');
        mRow.SetFieldValueAsString('VATRate_ID', '02100X0000');
        if (mParRow.ParamByName('zeme').AsString='SK') and (mHead.GetFieldValueAsInteger('TradeType')=7) then begin
           mRow.SetFieldValueAsString('VATRate_ID', '3660000101');
           mRow.SetFieldValueAsFloat('VATRate', 23);
           mRow.SetFieldValueAsInteger('OSSSupplyType',2);
          end;
        if (mParRow.ParamByName('zeme').AsString='PL') and (mHead.GetFieldValueAsInteger('TradeType')=7) then begin
           mRow.SetFieldValueAsString('VATRate_ID', '02300XPL00');
           mRow.SetFieldValueAsFloat('VATRate', 23);
           mRow.SetFieldValueAsInteger('OSSSupplyType',2);
          end;
        mRow.SetFieldValueAsString('StoreCard_ID',mStoreCard_id);
        if (mParRow.ParamByName('mnozstvi').asfloat>0) then mrow.SetFieldValueAsFloat('Quantity', mParRow.ParamByName('mnozstvi').AsFloat)
        else mRow.SetFieldValueAsFloat('Quantity',1);
        mRow.SetFieldValueAsFloat('UnitPrice',strtofloat(NxSearchReplace(mParRow.ParamByName('cenabezDPH').Asstring,'.',',',2))/mrow.GetFieldValueAsFloat('Quantity'));
        //mrow.SetFieldValueAsFloat('TotalPrice',strtofloat(NxSearchReplace(mParRow.ParamByName('cenabezDPH').Asstring,'.',',',2)));

        
        end;
        if (mStoreCard_id='') then begin
        mRow := mRows.AddNewObject;
        mRow.Prefill;
        mRow.SetFieldValueAsInteger('RowType', 2);
        mRow.SetFieldValueAsString('Division_ID', '7200000101');
        if AnsiRightStr(mParRow.ParamByName('stredisko').Asstring,2)='15' then mRow.SetFieldValueAsString('Division_ID', 'A200000101');
        mRow.SetFieldValueAsString('VATRate_ID', '02100X0000');
        if (mParRow.ParamByName('zeme').AsString='SK') and (mHead.GetFieldValueAsInteger('TradeType')=7) then begin
           mRow.SetFieldValueAsString('VATRate_ID', '3660000101');
           mRow.SetFieldValueAsFloat('VATRate', 23);
           mRow.SetFieldValueAsInteger('OSSSupplyType',1);
        end;
        if (mParRow.ParamByName('zeme').AsString='PL') and (mHead.GetFieldValueAsInteger('TradeType')=7) then begin
           mRow.SetFieldValueAsString('VATRate_ID', '02300XPL00');
           mRow.SetFieldValueAsFloat('VATRate', 23);
           mRow.SetFieldValueAsInteger('OSSSupplyType',1);
          end;
        mRow.SetFieldValueAsString('Text',mParRow.ParamByName('jmeno_produktu').Asstring);
        mRow.SetFieldValueAsString('Qunit','ks');
        if (mParRow.ParamByName('mnozstvi').asfloat>0) then mrow.SetFieldValueAsFloat('Quantity', mParRow.ParamByName('mnozstvi').AsFloat)
        else mRow.SetFieldValueAsFloat('Quantity',1);
        mRow.SetFieldValueAsFloat('UnitPrice',strtofloat(NxSearchReplace(mParRow.ParamByName('cenabezDPH').Asstring,'.',',',2))/mrow.GetFieldValueAsFloat('Quantity'));
        //mrow.SetFieldValueAsFloat('TotalPrice',strtofloat(NxSearchReplace(mParRow.ParamByName('cenabezDPH').Asstring,'.',',',2)));


        end;
        mStoreCard_id:='';
        if (mHead.GetFieldValueAsInteger('TradeType')=7) and (mRow.GetFieldValueAsInteger('RowType')= 3) then mRow.SetFieldValueAsInteger('OSSSupplyType',2);
        if (mHead.GetFieldValueAsInteger('TradeType')=7) and not(mRow.GetFieldValueAsInteger('RowType')= 3) then mRow.SetFieldValueAsInteger('OSSSupplyType',1);
        //NxShowSimpleMessage(mRow.GetFieldValueAsString('StoreCard_id.name')+#13#10+IntToStr(mRow.GetFieldValueAsInteger('OSSSupplyType'))+#13#10+IntToStr(mRow.GetFieldValueAsInteger('posindex')),nil);
        mHead.Save;
        mhead.free;
      end;

      
      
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
  finally
    NxScriptingLog.LeaveSection('ReveivedOrders', logNotice);
  end;
end;

begin
end.