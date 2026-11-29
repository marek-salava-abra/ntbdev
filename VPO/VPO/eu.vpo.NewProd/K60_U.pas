uses 'eu.vpo.NewProd.fce';
const
  cRowDescriptionk60 = ['Position', 'Storecard_code', 'quantity_ks', 'price','Glass_X', 'Glass_Y', 'Glass_colour', 'Quantity_m', 'qunit', 'Storecard_name'];
  cSeparatorK60 = ';';

{
  funkce rozloží vstupní parametry a uloží je do TNxParameters > hierarchická struktura s pojmenovanými parametry
  pořadí parametru v řetězcích a jejich pojmenování je definováno poli cHeadDescription a cRowDescription
}
function ParseDataK60(ARows : TStrings ) : TNxParameters;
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
   for i := 0 to  Length(cRowDescriptionk60) - 1 do begin
      mPos := AnsiPos(cSeparatork60, mStr);
      if mPos = 0 then
        mPos := Length(mStr) + 1;
      mToken := NxLeft(mStr, mPos - 1);
      mStr := copy(mStr, mPos + 1, Length(mStr) - mPos);
      mRow.GetOrCreateParam(dtString, cRowDescriptionk60[i], pkInput).AsString := Trim(mToken);
    end;
  end;

//  Result.GetOrCreateParam(dtString, 'id', pkInput).AsString := '0000000000';
  OutputDebugString('Leave procedure ParseData');
end;




procedure  Parse_K60_U(OS: TNxCustomObjectSpace;var aDirectory: string; var aFileName: string; var aBusOrder_ID:string);
Var
  mFile : TstringList;
  mHeader, mStoreCard_id, mBusOrder_id, mparent_ID, mPosition, mDefrollData_ID : string;
  mParams, mParRow : TNxParameters;
  i : integer;
  mPrice: double;
  mHead,mRow, mStoreCard, mBusOrder, mBusOrder2, mUnitBO: TNxCustomBusinessObject;
  mRows, mUnits : TNxCustomBusinessMonikerCollection;
  mMemory:TMemoryStream;
  mBytes:TBytes;
  mQuantity, mProrez:Extended;
  mHSPortalCard, mHSPortalfile:boolean;
begin
  try
    mFile := TStringList.Create();
    mHSPortalfile:=false;
    mPosition:='';
    NxScriptingLog.EnterSection('K60_U',logInfo);
    try
      mMemory:= TMemoryStream.Create;
      mMemory.LoadFromFile(aDirectory +'\'+ aFileName);
      mBytes:=mMemory.GetBytes;
      mFile.Text := TEncoding.UTF8.GetString(mBytes);
      if mFile.Count <=1 then
        RaiseException(format('Soubor %s má málo řádku', [aFileName]));
      mHeader := mFile.Strings[0];
      mFile.Delete(0);
      mParams := ParseDatak60(mFile);
      try
      mHead := OS.CreateObject('01CPMINJW3DL342X01C0CX3FCC');
      mBusOrder_id:=aBusOrder_ID;

      mBusOrder:=OS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
      mBusOrder.Load(mBusOrder_id,nil);
      if AnsiRightStr(mBusOrder.GetFieldValueAsString('Code'),1)='E' then mHSPortalfile:=true;
      {if mBusOrder.GetFieldValueAsString('X_stav')='1U10000101' then mBusOrder.SetFieldValueAsString('X_stav','2Q10000101');
      mBusOrder.save; // je to v pol2}
      mHead.New;
      mHead.Prefill;
      //mHead.SetFieldValueAsString('firm_id','10G0000101');
      mHead.SetFieldValueAsString('Description','Profily pro zakázku '+ mBusOrder.GetFieldValueAsString('Code'));
        mhead.SetFieldValueAsString('Docqueue_id','1Z20000101');
        mHead.SetFieldValueAsString('Firm_ID',mBusOrder.GetFieldValueAsString('Firm_ID'));
        if not(NxIsEmptyOID(mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'))) then mHead.SetFieldValueAsString('FirmOffice_ID',mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'));
        mHead.SetFieldValueAsBoolean('Confirmed',true);
       mRows := mHead.GetCollectionMonikerForFieldCode(mHead.GetFieldCode('Rows'));
      for i := 0 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin

        mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
        if not(NxIsBlank(mParRow.ParamByName('Position').AsString)) then begin
          if not(mHSPortalfile) then begin
                if  not(UpperCase(AnsiLeftStr(mParRow.ParamByName('Storecard_code').AsString,2))='PU') then begin

                mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes', TrimRight(NxLeft(mParRow.ParamByName('Storecard_code').AsString,60)));
                if mStoreCard_id='' then mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes2', TrimRight(NxLeft(mParRow.ParamByName('Storecard_code').AsString,60)));
                if mStoreCard_id='' then mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes3', TrimRight(NxLeft(mParRow.ParamByName('Storecard_code').AsString,60)));
                if mStoreCard_id='' then mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes4', TrimRight(NxLeft(mParRow.ParamByName('Storecard_code').AsString,60)));
                if mStoreCard_id='' then  mStoreCard_ID := scrGetStoreCard_ID(OS, 'Code', TrimRight(NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));
                    if mStoreCard_ID='' then begin
                     mStoreCard := OS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
                     mStorecard.New;
                     mStorecard.Prefill;
                     mStorecard.SetFieldValueAsString('Code',NxLeft(mParRow.ParamByName('Storecard_code').AsString,40));
                     mStoreCard.SetFieldValueAsString('X_Klaes',TrimRight(mParRow.ParamByName('Storecard_code').AsString));
                     mStorecard.SetFieldValueAsString('StoreCardCategory_id','B000000101');
                     mStoreCard.SetFieldValueAsString('VatRate_id','02100X0000');
                     mStoreCard.SetFieldValueAsString('Name',(mParRow.ParamByName('Storecard_name').AsString));
                     mStoreCard.SetFieldValueAsString('Specification','IMPORT K60');
                     if mParRow.ParamByName('Qunit').AsString='m' then begin
                       mUnits:=mStoreCard.GetLoadedCollectionMonikerForFieldCode(mStoreCard.GetFieldCode('StoreUnits'));
                       mUnitBO:=mUnits.BusinessObject[0];
                       mUnitbo.SetFieldValueAsString('Code','m');
                       mStoreCard.SetFieldValueAsString('MainUnitCode','m');

                     end;
                     mStoreCard.Save;
                     mStoreCard_id:=mStoreCard.OID;
                     mStorecard.Free;
                    end;
                mStoreCard:=os.CreateObject(Class_StoreCard);
                mstorecard.Load(mStoreCard_id,nil);
                if (NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)>0) then mQuantity:=NxRoundByValue((NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)/1000)*mStoreCard.GetFieldValueAsFloat('X_prorez'),ctArithmetic, 0.01);
                if not(NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)>0) then mQuantity:=NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
                //NxShowSimpleMessage(mParRow.ParamByName('Storecard_code').AsString+' '+ FloatToStr(mQuantity),nil);




                mRow := mRows.AddNewObject;
                mRow.Prefill;
                mRow.SetFieldValueAsInteger('RowType', 3);
                mRow.SetFieldValueAsString('Store_ID','1000000101');
                mRow.SetFieldValueAsString('Division_ID', mbusOrder.GetFieldValueAsString('Division_ID'));
                mRow.SetFieldValueAsString('BusOrder_ID', mBusOrder_id);
                mrow.SetFieldValueAsString('U_Position',mParRow.ParamByName('Position').AsString);
                mRow.SetFieldValueAsString('StoreCard_ID', mStoreCard_ID);
                mrow.SetFieldValueAsFloat('Quantity',mQuantity);
                if mrow.GetFieldValueAsFloat('Quantity')=0 then mrow.SetFieldValueAsFloat('Quantity',1);
                mRow.SetFieldValueAsString('qunit', mStoreCard.GetFieldValueAsString('MainUnitCode'));
                mRow.SetFieldValueAsString('VATRate_ID', mStoreCard.GetFieldValueAsString('VatRate_ID'));
                mRow.SetFieldValueAsFloat('UnitPrice', NxIBStrToFloat(mParRow.ParamByName('price').AsString));
                mRow.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));

                 mStoreCard.Free;
                end;
            end;
            // hs portal

            if (mHSPortalfile) then begin
                if  not(UpperCase(AnsiLeftStr(mParRow.ParamByName('Storecard_code').AsString,2))='PU') then begin
                    mDefrollData_ID:=GetDefrollData_ID(OS,AnsiLeftStr((mParRow.ParamByName('Storecard_code').AsString),6));
                    NxScriptingLog.WriteEvent(logInfo,' řádek '+IntToStr(i)+' '+ AnsiLeftStr((mParRow.ParamByName('Storecard_code').AsString),6)+' id '+mDefrollData_ID+' mpozice:#'+mPosition+'# doheldani:#'+mParRow.ParamByName('Position').AsString+mBusOrder.GetFieldValueAsString('Code')+'#');
                    if not(NxIsEmptyOID(mDefrollData_ID)) then begin
                     if not(mPosition=mParRow.ParamByName('Position').AsString+mBusOrder.GetFieldValueAsString('Code')) then begin
                      mStoreCard_ID := scrGetStoreCard_ID(OS, 'code', mBusOrder.GetFieldValueAsString('Code')+'_HST_mat');
                              if mStoreCard_ID='' then begin
                               mStoreCard := OS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
                               mStorecard.New;
                               mStorecard.Prefill;
                               mStorecard.SetFieldValueAsString('Code',mBusOrder.GetFieldValueAsString('Code')+'_HST_mat');
                               mStorecard.SetFieldValueAsString('StoreCardCategory_id','B000000101');
                               mStoreCard.SetFieldValueAsString('VatRate_id','02100X0000');
                               mStoreCard.SetFieldValueAsString('Name','Materiál pro HST portál');
                               mStoreCard.SetFieldValueAsString('Specification','IMPORT K60');
                               mStoreCard.Save;
                               mStoreCard_id:=mStoreCard.OID;
                               mStorecard.Free;
                              end;
                      mStoreCard:=os.CreateObject(Class_StoreCard);
                      mstorecard.Load(mStoreCard_id,nil);
                      mRow := mRows.AddNewObject;
                      mRow.Prefill;
                      mRow.SetFieldValueAsInteger('RowType', 3);
                      mRow.SetFieldValueAsString('Store_ID','1000000101');
                      mRow.SetFieldValueAsString('Division_ID', mbusOrder.GetFieldValueAsString('Division_ID'));
                      mRow.SetFieldValueAsString('BusOrder_ID', mBusOrder_id);
                      mrow.SetFieldValueAsString('U_Position',mParRow.ParamByName('Position').AsString);
                      mRow.SetFieldValueAsString('StoreCard_ID', mStoreCard_ID);
                      mrow.SetFieldValueAsFloat('Quantity',1);
                      mRow.SetFieldValueAsString('qunit', mStoreCard.GetFieldValueAsString('MainUnitCode'));
                      mRow.SetFieldValueAsString('VATRate_ID', mStoreCard.GetFieldValueAsString('VatRate_ID'));
                      //mRow.SetFieldValueAsFloat('UnitPrice', NxIBStrToFloat(mParRow.ParamByName('price').AsString));
                      mRow.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
                      mPosition:=mParRow.ParamByName('Position').AsString+mBusOrder.GetFieldValueAsString('Code');
                      mStoreCard.Free;
                      end;
                     end else begin
                      mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes', TrimRight(NxLeft(mParRow.ParamByName('Storecard_code').AsString,60)));
                if mStoreCard_id='' then mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes2', TrimRight(NxLeft(mParRow.ParamByName('Storecard_code').AsString,60)));
                if mStoreCard_id='' then mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes3', TrimRight(NxLeft(mParRow.ParamByName('Storecard_code').AsString,60)));
                if mStoreCard_id='' then mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes4', TrimRight(NxLeft(mParRow.ParamByName('Storecard_code').AsString,60)));
                if mStoreCard_id='' then  mStoreCard_ID := scrGetStoreCard_ID(OS, 'Code', TrimRight(NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));
                    if mStoreCard_ID='' then begin
                     mStoreCard := OS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
                     mStorecard.New;
                     mStorecard.Prefill;
                     mStorecard.SetFieldValueAsString('Code',NxLeft(mParRow.ParamByName('Storecard_code').AsString,40));
                     mStoreCard.SetFieldValueAsString('X_Klaes',TrimRight(mParRow.ParamByName('Storecard_code').AsString));
                     mStorecard.SetFieldValueAsString('StoreCardCategory_id','B000000101');
                     mStoreCard.SetFieldValueAsString('VatRate_id','02100X0000');
                     mStoreCard.SetFieldValueAsString('Name',(mParRow.ParamByName('Storecard_name').AsString));
                     mStoreCard.SetFieldValueAsString('Specification','IMPORT K60');
                     if mParRow.ParamByName('Qunit').AsString='m' then begin
                       mUnits:=mStoreCard.GetLoadedCollectionMonikerForFieldCode(mStoreCard.GetFieldCode('StoreUnits'));
                       mUnitBO:=mUnits.BusinessObject[0];
                       mUnitbo.SetFieldValueAsString('Code','m');
                       mStoreCard.SetFieldValueAsString('MainUnitCode','m');

                     end;
                     mStoreCard.Save;
                     mStoreCard_id:=mStoreCard.OID;
                     mStorecard.Free;
                    end;
                mStoreCard:=os.CreateObject(Class_StoreCard);
                mstorecard.Load(mStoreCard_id,nil);
                if (NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)>0) then mQuantity:=NxRoundByValue((NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)/1000)*mStoreCard.GetFieldValueAsFloat('X_prorez'),ctArithmetic, 0.01);
                if not(NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)>0) then mQuantity:=NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
                //NxShowSimpleMessage(mParRow.ParamByName('Storecard_code').AsString+' '+ FloatToStr(mQuantity),nil);




                mRow := mRows.AddNewObject;
                mRow.Prefill;
                mRow.SetFieldValueAsInteger('RowType', 3);
                mRow.SetFieldValueAsString('Store_ID','1000000101');
                mRow.SetFieldValueAsString('Division_ID', mbusOrder.GetFieldValueAsString('Division_ID'));
                mRow.SetFieldValueAsString('BusOrder_ID', mBusOrder_id);
                mrow.SetFieldValueAsString('U_Position',mParRow.ParamByName('Position').AsString);
                mRow.SetFieldValueAsString('StoreCard_ID', mStoreCard_ID);
                mrow.SetFieldValueAsFloat('Quantity',mQuantity);
                if mrow.GetFieldValueAsFloat('Quantity')=0 then mrow.SetFieldValueAsFloat('Quantity',1);
                mRow.SetFieldValueAsString('qunit', mStoreCard.GetFieldValueAsString('MainUnitCode'));
                mRow.SetFieldValueAsString('VATRate_ID', mStoreCard.GetFieldValueAsString('VatRate_ID'));
                mRow.SetFieldValueAsFloat('UnitPrice', NxIBStrToFloat(mParRow.ParamByName('price').AsString));
                mRow.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));

                 mStoreCard.Free;

                     end;
              end;
            end;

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
   NxScriptingLog.LeaveSection('K60_U',logInfo);
  except
    RaiseException(ExceptionMessage);
  end;
end;

begin
end.