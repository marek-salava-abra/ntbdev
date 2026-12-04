uses
'abra.eu.masa.vpo.queue.pol2.fce';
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
  mFile : TstringList; mBusOrder_id, mOrder_ID, mHeader, mstorecard_ID, mDivision_ID,mTo : string;
  mParams, mParRow : TNxParameters;
  i, j, k : integer;
  mTime1, mTime2: double;
  mPoznamka: string;
  mbarva, mbarvakod, mRam, mDPH, mText: String;
  mLock: Boolean;
  mHead, mBusOrder, mReceivedOrderBO, mReceivedOrderRowBO, mstorecard, mDivisionBO: TNxCustomBusinessObject;
  mIssuedOrderBO, mIssuedOrderRowBO: TNxCustomBusinessObject;
  mIssuedOrder_ID:String;
  mRows : TNxCustomBusinessMonikerCollection;
  mInt: Integer;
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

        mBusOrder_id:=scrGetBusOrder_ID(OS,'code',trim(nxleft(mheader,Length(mheader)-1)));
       if not(NxIsEmptyOID(mBusOrder_id)) then begin
        mBusOrder:=OS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
        mBusOrder.Load(mBusOrder_id,nil);

        if mBusOrder.GetFieldValueAsString('X_stav')='1U10000101' then mBusOrder.SetFieldValueAsString('X_stav','2Q10000101');



      mTime1 := 0;
      mtime2 := 0;
      mLock:= false;
      mPoznamka:='';
      mRam:='';
      
      for i := 0 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
          mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
            // update OVV, doplnění ceny na řádek
            mIssuedOrder_ID:=scrGetIsssuedOrder_ID(OS,'IO2.BusOrder_ID',mBusOrder.GetFieldValueAsString('Parent_ID'));
            if not(NxIsEmptyOID(mIssuedOrder_ID)) then begin
                mIssuedOrderBO:=OS.CreateObject('CDMK5QAWZZDL342X01C0CX3FCC');
                mIssuedOrderBO.Load(mIssuedOrder_ID,nil);
                mrows:= mIssuedOrderBO.GetLoadedCollectionMonikerForFieldCode(mIssuedOrderBO.GetFieldCode('Rows'));
                 for k:=0 to mRows.Count-1 do begin
                     mIssuedOrderRowBO:=mrows.BusinessObject[k];
                     if mIssuedOrderRowBO.GetFieldValueAsString('U_Position')=mParRow.ParamByName('Position').AsString then begin
                        mIssuedOrderRowBO.SetFieldValueAsFloat('UnitPrice',mParRow.ParamByName('UnitPrice').AsFloat);
                     end;
                     
                 end;
                mIssuedOrderBO.save;
                mIssuedOrderBO.Free;
            end;
            // konec update OVV
         if Not(mParRow.ParamByName('Type').AsString='') then begin
            mInt:= NxSearch(mRam, mParRow.ParamByName('Type').AsString,0,0);
            if mInt=0 then begin
              if NxIsBlank(mRam) then mRam:=mParRow.ParamByName('Type').AsString;
              if not(nxisblank(mParRow.ParamByName('Type').AsString)) and (NxSearch(mRam,mParRow.ParamByName('Type').AsString,[srAll],0)=0) then mRam:=NxLeft(mRam+'|'+mParRow.ParamByName('Type').AsString,100);
              //if not(nxisblank(mRam)) then mRam := mRam+'|' + mParRow.ParamByName('Type').AsString;
            end;
          end;
        
        if mlock=false then begin
        if i=0 then begin
        mbarvakod:= (mParRow.ParamByName('ColourCode').AsString);
        mPoznamka:= (mParRow.ParamByName('Colour').AsString);
        end;
     if not(nxisblank((mParRow.ParamByName('Colour').AsString))) and (NxSearch(mPoznamka,(mParRow.ParamByName('Colour').AsString),[srAll],0)=0) then mPoznamka:=NxLeft(mPoznamka+'|'+(mParRow.ParamByName('Colour').AsString),100);
       end;
        if mlock=true then mPoznamka:='Různá';
      end;
      mbusorder.SetFieldValueAsstring('X_Colour',NxLeft(mPoznamka,50));
      mbusorder.SetFieldValueAsString('X_profil',NxLeft(NxTriml(Trim(mRam),';'),100));
      mBusOrder.Save;
      mBusOrder.Free;
     end;

{        mParams.SaveToFile('d:\params.dat');
        mFile.Clear;
        mFile.Text := mParams.Text;
        mFile.SaveToFile('d:\params.txt');}
      finally
        mParams.Free;
        mMemory.Free;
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