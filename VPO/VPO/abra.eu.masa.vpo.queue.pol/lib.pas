uses
'abra.eu.masa.vpo.queue.pol.fce';
const
  cRowDescription = ['Position', 'Quantity', 'Unit', 'UnitPrice','ColourCode','Colour','Type','StoreCard_code','StoreCard_Name'];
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




procedure  CrmActivityCreate(OS: TNxCustomObjectSpace; var ProcessContinue: Boolean; Directory: string; FileName: string);
Var
  mFile : TstringList; mBusOrder_id, mOrder_ID, mHeader, mstorecard_ID, mDivision_ID,mTo, AStoreCard_ID : string;
  mParams, mParRow : TNxParameters;
  i, j, MOPRIndex : integer;
  mTime1, mTime2: double;
  mPoznamka, MOPRName, MOPRSuffix, MOPRCategory: string;
  mbarva, mbarvakod, mRam, mDPH, mText: String;
  mLock: Boolean;
  mHead, mBusOrder, mReceivedOrderBO, mReceivedOrderRowBO, mstorecard, mDivisionBO: TNxCustomBusinessObject;
  mRows : TNxCustomBusinessMonikerCollection;
  mInt: Integer;
  mMemory:TMemoryStream;
  mBytes:TBytes;
  mReceivedORder_ID:String;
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
        mReceivedORder_ID:='';
        mBusOrder_id:=scrGetBusOrder_ID(OS,'code',trim(nxleft(mheader,Length(mheader)-1)));
        if NxIsEmptyOID(mBusOrder_id) then begin
        ProcessContinue := False;
        RaiseException('neni zakázka');
        exit;
        end;
        mBusOrder:=OS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
        mBusOrder.Load(mBusOrder_id,nil);
        mDivision_ID:=mBusOrder.GetFieldValueAsString('Division_ID');
        mDivisionBO:=OS.CreateObject('O1X54EUXPZCL35CH000ILPWJF4');
        mDivisionBO.Load(mDivision_ID,nil);
        if not(NxIsBlank(mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak'))) then mTo:=mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak') else
        mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');;
        if mBusOrder.GetFieldValueAsBoolean('X_uvolneno') then begin
          SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(OS) ,trim(nxleft(mheader,Length(mheader)-1))+ ' byla již uvolněna do TPV, POL soubor nebyl znovu zpracován', 'Kontaktujte dispečera výroby!!!', '', 1);
          DeleteFile(Directory +'\'+ FileName);
        exit;
        end;
        mOrder_id:=scrGetReceivedOrder_ID(OS,'X_zakazka',mBusOrder.GetFieldValueAsString('Code'));
        mReceivedOrderBO:=OS.CreateObject('01CPMINJW3DL342X01C0CX3FCC');

        mReceivedOrderBO.Load(mOrder_ID,nil);
        if (mReceivedOrderBO.GetFieldValueAsString('DocQueue_ID')='1F30000101') then mReceivedOrderBO.SetFieldValueAsBoolean('Confirmed',false);
        mDPH:=mReceivedOrderBO.GetFieldValueAsString('X_dph');
        mrows:=mReceivedOrderBO.GetLoadedCollectionMonikerForFieldCode(mReceivedOrderBO.GetFieldCode('Rows'));
          for j:=0 to mrows.Count-1 do begin
              mReceivedOrderRowBO:=mrows.BusinessObject[j];
          if mReceivedOrderRowBO.getfieldvalueasinteger('RowType')>0 then mReceivedOrderRowBO.MarkForDelete;
         //ShowMessage(mReceivedOrderRowBO.OID);
          end;

      mTime1 := 0;
      mtime2 := 0;
      mLock:= false;
      mPoznamka:='';
      mRam:='';
      mReceivedOrderBO.SetFieldValueAsString('Firm_ID', mBusOrder.GetFieldValueAsString('firm_ID'));
      if not(NxIsEmptyOID(mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'))) then mReceivedOrderBO.SetFieldValueAsString('FirmOffice_ID',mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'));
      for i := 0 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
         mstorecard_ID:='';
        mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
        if not(mParRow.ParamByName('Position').AsString='sumklaes') then begin
          if Not(mParRow.ParamByName('Type').AsString='') then begin
            mInt:= NxSearch(mRam, mParRow.ParamByName('Type').AsString,0,0);
            if mInt=0 then begin
              if NxIsBlank(mRam) then mRam:=mParRow.ParamByName('Type').AsString;
              if not(nxisblank(mParRow.ParamByName('Type').AsString)) and (NxSearch(mRam,mParRow.ParamByName('Type').AsString,[srAll],0)=0) then mRam:=NxLeft(mRam+'|'+mParRow.ParamByName('Type').AsString,100);
              //if not(nxisblank(mRam)) then mRam := mRam+'|' + mParRow.ParamByName('Type').AsString;
            end;
          end;
        if Not(mParRow.ParamByName('Type').AsString='') and (mParRow.ParamByName('UnitPrice').AsFloat>0) then begin
          mReceivedOrderRowBO:=mrows.AddNewObject;
          mReceivedOrderRowBO.Prefill;
          mReceivedOrderRowBO.SetFieldValueAsInteger('RowType',3);
        //mReceivedOrderRowBO.SetFieldValueAsString('Store_ID','1000000101');
          mReceivedOrderRowBO.SetFieldValueAsString('Store_ID',scrGetStore_ID(OS,'Code',Trim(NxLeft(mheader,2))));
          AStoreCard_id:=scrGetStoreCard_ID(OS,'Code',mBusOrder.GetFieldValueAsString('Code')+'-PLV');
          if NxIsEmptyOID(astorecard_id) then begin
              mStoreCard := OS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
              mStoreCard.New;
              mStoreCard.Prefill;
              mStoreCard.SetFieldValueAsString('Code',mBusOrder.GetFieldValueAsString('Code')+'-PLV');
              mStoreCard.SetFieldValueAsString('name', 'Okna,dveře zakázka '+mBusOrder.GetFieldValueAsString('Code'));
              mStoreCard.SetFieldValueAsString('VatRate_ID', mReceivedOrderBO.GetFieldValueAsString('X_dph'));
              mStorecard.SetFieldValueAsString('StoreCardCategory_id','K100000101');
              mStoreCard.Save;
              astorecard_id:=mStoreCard.OID;
              mstorecard.free;
          
          end;
          mReceivedOrderRowBO.SetFieldValueAsString('StoreCard_ID', AStoreCard_ID);
          //mReceivedOrderRowBO.SetFieldValueAsString('StoreCard_ID', scrGetStoreCardRel2_ID(OS, mbusOrder.GetFieldValueAsString('Division_ID')));
          mReceivedOrderRowBO.SetFieldValueAsFloat('Quantity', mParRow.ParamByName('Quantity').AsFloat);
          mReceivedOrderRowBO.setFieldVAlueasfloat('UnitPrice',mParRow.ParamByName('UnitPrice').AsFloat);
          mReceivedOrderRowBO.SetFieldValueAsString('Division_id', mBusOrder.GetFieldValueAsString('Division_ID'));
          mReceivedOrderRowBO.SetFieldValueAsString('BusOrder_id',mBusOrder_id);
          //mReceivedOrderRowBO.SetFieldValueAsString('VatRate',mReceivedOrderBO.GetFieldValueAsString('X_dph_sazba'));
          mReceivedOrderRowBO.SetFieldValueAsString('VatRate_ID',mReceivedOrderBO.GetFieldValueAsString('X_dph'));
          mReceivedOrderRowBO.SetFieldValueAsString('U_Position',mParRow.ParamByName('Position').AsString);
          mReceivedOrderRowBO.SetFieldValueAsInteger('Posindex',mReceivedOrderRowBO.GetFieldValueAsInteger('Posindex'));
          mReceivedOrderRowBO.SetFieldValueAsString('X_kod_MOPR',mParRow.ParamByName('Storecard_code').AsString);
          mReceivedOrderRowBO.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
          if not(nxisblank((mParRow.ParamByName('Colour').AsString))) then mReceivedOrderRowBO.SetFieldValueAsString('U_Poznamka',(mParRow.ParamByName('Colour').AsString));
        
        end;
        
        if (nxleft(mParRow.ParamByName('Storecard_code').AsString,4)='MOPR') and (mParRow.ParamByName('Quantity').AsFloat>0) then begin
         //Nove dohledavani
            AStoreCard_ID:= scrgetStorecardnewMOPR_ID(OS,mParRow.ParamByName('Storecard_code').AsString);
            if not(NxIsEmptyOID(AStoreCard_ID)) then mstorecard_ID:=AStoreCard_ID;
            if NxIsEmptyOID(astorecard_id) then begin
                MOPRSuffix:=scrgetStorecardnewMOPRsuffix_ID(OS,mParRow.ParamByName('Storecard_code').AsString);
                MOPRSuffix:=(NxSearchReplace(MOPRSuffix,'"','',[srAll]));
                MOPRIndex:= scrgetStorecardnewMOPRIndex_ID(OS,mParRow.ParamByName('Storecard_code').AsString);
                MOPRName:= scrgetStorecardnewMOPRName_ID(OS,mParRow.ParamByName('Storecard_code').AsString);
                MOPRName:=(NxSearchReplace(MOPRName,'"','',[srAll]));
                MOPRCategory:=scrgetStorecardnewMOPRCategory_ID(OS,mParRow.ParamByName('Storecard_code').AsString);
                AStoreCard_id:=scrGetStoreCard_ID(OS,'Code',mBusOrder.GetFieldValueAsString('Code')+'-'+MOPRSuffix);
                if NxIsEmptyOID(astorecard_id) and not(NxIsBlank(MOPRSuffix))then begin
                  mStoreCard := OS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
                  mStoreCard.New;
                  mStoreCard.Prefill;
                  mStoreCard.SetFieldValueAsString('Code',mBusOrder.GetFieldValueAsString('Code')+'-'+MOPRSuffix);
                  mStoreCard.SetFieldValueAsString('name', MOPRName+' '+mBusOrder.GetFieldValueAsString('Code'));
                  mStoreCard.SetFieldValueAsString('VatRate_ID', mReceivedOrderBO.GetFieldValueAsString('X_dph'));
                  mStorecard.SetFieldValueAsString('StoreCardCategory_id',MOPRCategory);
                  mStoreCard.Save;
                  astorecard_id:=mStoreCard.OID;
                  mstorecard.free;

                end;
                mstorecard_id:=AStoreCard_ID;
                
                
            end;
         //konec noveho dohledavani

          if not(mStoreCard_id='') then begin
            mStoreCard := OS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
            mStoreCard.Load(mStoreCard_ID, nil);
            mReceivedOrderRowBO:= mRows.AddNewObject;
            mReceivedOrderRowBO.Prefill;
            mReceivedOrderRowBO.SetFieldValueAsInteger('RowType', 3);
            mReceivedOrderRowBO.SetFieldValueAsString('Store_ID',scrGetStore_ID(OS,'Code',Trim(NxLeft(mheader,2))));
            mReceivedOrderRowBO.SetFieldValueAsString('StoreCard_ID',mStoreCard_id);
            mReceivedOrderRowBO.SetFieldValueAsString('Division_ID', mbusOrder.GetFieldValueAsString('Division_ID'));
            mReceivedOrderRowBO.SetFieldValueAsString('BusOrder_ID', mBusOrder_id);
            mReceivedOrderRowBO.SetFieldValueAsString('U_Position',mParRow.ParamByName('Position').AsString);
            if mParRow.ParamByName('Storecard_code').AsString='MOPR1202132222' then mReceivedOrderRowBO.SetFieldValueAsString('U_poznamka', (mParRow.ParamByName('Storecard_name').AsString));
            if mParRow.ParamByName('Storecard_code').AsString='MOPR1303050947' then mReceivedOrderRowBO.SetFieldValueAsString('U_poznamka', (mParRow.ParamByName('Storecard_name').AsString));
        //showmessage(mStoreCard.GetFieldValueAsString('code'));

            mReceivedOrderRowBO.SetFieldValueAsFloat('Quantity',mParRow.ParamByName('Quantity').AsFloat);
            mReceivedOrderRowBO.SetFieldValueAsString('qunit', mStoreCard.GetFieldValueAsString('MainUnitCode'));
            //mReceivedOrderRowBO.SetFieldValueAsString('VatRate',mReceivedOrderBO.GetFieldValueAsString('X_dph_sazba'));
            mReceivedOrderRowBO.SetFieldValueAsString('VatRate_ID',mReceivedOrderBO.GetFieldValueAsString('X_dph'));
            mReceivedOrderRowBO.SetFieldValueAsFloat('UnitPrice', NxIBStrToFloat(mParRow.ParamByName('Unitprice').AsString));
            mReceivedOrderRowBO.SetFieldValueAsString('X_kod_MOPR',mParRow.ParamByName('Storecard_code').AsString);
            mReceivedOrderRowBO.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
            mReceivedOrderRowBO.SetFieldValueAsInteger('Posindex',1+mReceivedOrderRowBO.GetFieldValueAsInteger('Posindex'));
            AStoreCard_ID:='';
          end;
          if NxIsEmptyOID(mstorecard_ID) then begin
             mtext:='';
             mText:=mParRow.ParamByName('Storecard_name').AsString;
             mReceivedOrderRowBO:= mRows.AddNewObject;
             mReceivedOrderRowBO.Prefill;
             mReceivedOrderRowBO.SetFieldValueAsInteger('RowType', 2);
             if mtext='' then mReceivedOrderRowBO.SetFieldValueAsString('Text', 'Příslušenství nepřiřazené');
             if not(mtext='') then mReceivedOrderRowBO.SetFieldValueAsString('Text', (mText));
             mReceivedOrderRowBO.SetFieldValueAsString('Division_ID', mbusOrder.GetFieldValueAsString('Division_ID'));
             mReceivedOrderRowBO.SetFieldValueAsString('BusOrder_ID', mBusOrder_id);
             mReceivedOrderRowBO.SetFieldValueAsString('U_Position',mParRow.ParamByName('Position').AsString);
             mReceivedOrderRowBO.SetFieldValueAsFloat('Quantity',mParRow.ParamByName('Quantity').AsFloat);
             mReceivedOrderRowBO.SetFieldValueAsString('Qunit',mParRow.ParamByName('Unit').AsString);
             //mReceivedOrderRowBO.SetFieldValueAsString('VatRate',mReceivedOrderBO.GetFieldValueAsString('X_dph_sazba'));
             mReceivedOrderRowBO.SetFieldValueAsString('VatRate_ID',mReceivedOrderBO.GetFieldValueAsString('X_dph'));
             mReceivedOrderRowBO.SetFieldValueAsString('X_kod_MOPR',mParRow.ParamByName('Storecard_code').AsString);
             mReceivedOrderRowBO.SetFieldValueAsFloat('TotalPrice', NxRoundByValue((mParRow.ParamByName('Quantity').AsFloat*NxIBStrToFloat(mParRow.ParamByName('Unitprice').AsString)),1,1));
             mReceivedOrderRowBO.SetFieldValueAsInteger('Posindex',1+mReceivedOrderRowBO.GetFieldValueAsInteger('Posindex'));
          end;
          mstorecard_ID:='';
    end;

         if (not(nxleft(mParRow.ParamByName('Storecard_code').AsString,4)='MOPR') and not(nxleft(mParRow.ParamByName('Storecard_code').AsString,4)='INFO')) and (mParRow.ParamByName('Quantity').AsFloat>0) and (mParRow.ParamByName('Type').AsString='') then begin
              mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes', (NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));
        if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes2', (NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));
        if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes3', (NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));
        if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(OS, 'X_Klaes4', (NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));
        if NxIsEmptyOID(mStoreCard_id) then  mStoreCard_ID := scrGetStoreCard_ID(OS, 'Code', (NxLeft(mParRow.ParamByName('Storecard_code').AsString,40)));
                if NxIsEmptyOID(mstorecard_ID) then begin
                    mStoreCard := OS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
                  mStoreCard.New;
                  mStoreCard.Prefill;
                  mStoreCard.SetFieldValueAsString('Code',mParRow.ParamByName('Storecard_code').AsString);
                  mStoreCard.SetFieldValueAsString('name',  (mParRow.ParamByName('Storecard_name').AsString));
                  mStoreCard.SetFieldValueAsString('VatRate_ID', mReceivedOrderBO.GetFieldValueAsString('X_dph'));
                  mStorecard.SetFieldValueAsString('StoreCardCategory_id','1F00000101');
                  mStoreCard.Save;
                  astorecard_id:=mStoreCard.OID;
                  mstorecard.free;
                  mstorecard_ID:=AStoreCard_ID;
                
                end;
                if not(mStoreCard_id='') then begin
                    mStoreCard := OS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
                    mStoreCard.Load(mStoreCard_ID, nil);
                    mReceivedOrderRowBO:= mRows.AddNewObject;
                    mReceivedOrderRowBO.Prefill;
                    mReceivedOrderRowBO.SetFieldValueAsInteger('RowType', 3);
                    mReceivedOrderRowBO.SetFieldValueAsString('Store_ID',scrGetStore_ID(OS,'Code',Trim(NxLeft(mheader,2))));
                    mReceivedOrderRowBO.SetFieldValueAsString('StoreCard_ID',mStoreCard_id);
                    mReceivedOrderRowBO.SetFieldValueAsString('Division_ID', mbusOrder.GetFieldValueAsString('Division_ID'));
                    mReceivedOrderRowBO.SetFieldValueAsString('BusOrder_ID', mBusOrder_id);
                    mReceivedOrderRowBO.SetFieldValueAsString('U_Position',mParRow.ParamByName('Position').AsString);
        //showmessage(mStoreCard.GetFieldValueAsString('code'));

                    mReceivedOrderRowBO.SetFieldValueAsFloat('Quantity',mParRow.ParamByName('Quantity').AsFloat);
                    mReceivedOrderRowBO.SetFieldValueAsString('qunit', mStoreCard.GetFieldValueAsString('MainUnitCode'));
                    //mReceivedOrderRowBO.SetFieldValueAsString('VatRate',mReceivedOrderBO.GetFieldValueAsString('X_dph_sazba'));
                    mReceivedOrderRowBO.SetFieldValueAsString('VatRate_ID',mReceivedOrderBO.GetFieldValueAsString('X_dph'));
                    mReceivedOrderRowBO.SetFieldValueAsString('X_kod_MOPR',mParRow.ParamByName('Storecard_code').AsString);
                    mReceivedOrderRowBO.SetFieldValueAsFloat('UnitPrice', NxIBStrToFloat(mParRow.ParamByName('Unitprice').AsString));
                    mReceivedOrderRowBO.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
                    mReceivedOrderRowBO.SetFieldValueAsInteger('Posindex',1+mReceivedOrderRowBO.GetFieldValueAsInteger('Posindex'));
                end;
          end;

         end;


          
{           if (mParRow.ParamByName('Position').AsString='sumklaes') then begin
              if mReceivedOrderBO.GetFieldValueAsFloat('AmountWithoutVAT')<>NxIBStrToFloat(mParRow.ParamByName('Quantity').AsString) then begin
                mReceivedOrderRowBO:= mRows.AddNewObject;
                mReceivedOrderRowBO.Prefill;
                mReceivedOrderRowBO.SetFieldValueAsInteger('RowType', 1);
                mReceivedOrderRowBO.SetFieldValueAsString('Text', 'Zaokrouhlení');
                mReceivedOrderRowBO.SetFieldValueAsFloat('TotalPrice', NxIBStrToFloat(mParRow.ParamByName('Quantity').AsString)-mReceivedOrderBO.GetFieldValueAsFloat('AmountWithoutVAT'));
                mReceivedOrderRowBO.SetFieldValueAsString('Division_ID', mbusOrder.GetFieldValueAsString('Division_ID'));
                mReceivedOrderRowBO.SetFieldValueAsString('BusOrder_ID', mBusOrder_id);
                mReceivedOrderRowBO.SetFieldValueAsString('VatRate',mReceivedOrderBO.GetFieldValueAsString('X_dph_sazba'));
                mReceivedOrderRowBO.SetFieldValueAsString('VatRate_ID',mReceivedOrderBO.GetFieldValueAsString('X_dph'));
                mReceivedOrderRowBO.SetFieldValueAsInteger('Posindex',1+mReceivedOrderRowBO.GetFieldValueAsInteger('Posindex'));
              end;
           end;}

        
        
        
        if mlock=false then begin
        if i=0 then begin
        mbarvakod:=(mParRow.ParamByName('ColourCode').AsString);
        mPoznamka:=(mParRow.ParamByName('Colour').AsString);
        end;
        if not(nxisblank((mParRow.ParamByName('Colour').AsString))) and (NxSearch(mPoznamka,(mParRow.ParamByName('Colour').AsString),[srAll],0)=0) then mPoznamka:=NxLeft(mPoznamka+'|'+(mParRow.ParamByName('Colour').AsString),100);
        end;
        if mlock=true then mPoznamka:='Různá';
      end;
      mbusorder.SetFieldValueAsstring('X_Colour',NxLeft(mPoznamka,50));
      mbusorder.SetFieldValueAsString('X_profil',NxLeft(NxTriml(Trim(mRam),';'),100));

      mReceivedOrderBO.SetFieldValueAsString('Description','smlouva obchod '+ FloatToStr(mReceivedOrderBO.GetFieldValueAsFloat('AmountWithoutVAT'))+ ' Kč');
      mReceivedOrderBO.SetFieldValueAsBoolean('Confirmed',true);
      if (mReceivedOrderBO.GetFieldValueAsString('DocQueue_ID')='1F30000101') then mReceivedOrderBO.SetFieldValueAsBoolean('Confirmed',false);
      if (mReceivedOrderBO.GetFieldValueAsString('DocQueue_ID')='1I30000101') then mReceivedOrderBO.SetFieldValueAsBoolean('Confirmed',false);

       mBusOrder.Save;

      mReceivedOrderBO.Save;
      mReceivedORder_ID:=mReceivedOrderBO.OID;
      mReceivedOrderBO.Free;
      if not(NxIsEmptyOID(mReceivedORder_ID)) then SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(OS) ,mbusorder.GetFieldValueAsString('Code')+ ' zpracovana do abry', 'Právě byla zpracována zakázka do abry', '', 1);

      mBusOrder.Free;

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