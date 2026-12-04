uses 'abra.eu.masa.vpo.kn.pol.fce';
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
  mFile : TstringList;
  mBusProject_id, mOrder_ID, mHeader, mstorecard_ID : string;
  mParams, mParRow : TNxParameters;
  i, j : integer;
  mTime1, mTime2: double;
  mPoznamka: string;
  mbarva, mbarvakod, mRam, mDPH, mText: String;
  mLock: Boolean;
  mHead, mBusProject, mReceivedOrderBO, mReceivedOrderRowBO, mstorecard: TNxCustomBusinessObject;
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

      mBusProject_id:=scrGetBusProject_ID(OS,'code',trim(nxleft(mheader,Length(mheader)-1)));
      mBusProject:=OS.CreateObject('QOKMKIQUJF34L3DUICTBWEDQJC');
      mBusProject.Load(mBusProject_id,nil);

      mTime1 := 0;
      mtime2 := 0;
      mLock:= false;
      mPoznamka:='';
      mRam:='';
      
      for i := 0 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin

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
      mBusProject.SetFieldValueAsstring('X_Colour',NxLeft(mPoznamka,50));
      mBusProject.SetFieldValueAsString('X_profil',NxLeft(NxTriml(Trim(mRam),';'),100));
      mBusProject.Save;
      mBusProject.Free;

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