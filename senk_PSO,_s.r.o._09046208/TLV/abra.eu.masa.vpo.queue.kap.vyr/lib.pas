uses 'abra.eu.masa.vpo.queue.kap.vyr.fce';
const
  cRowDescription = ['Position', 'Type', 'Description', 'Time'];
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




procedure  UpdateBusOrder(OS: TNxCustomObjectSpace; var ProcessContinue: Boolean; Directory: string; FileName: string);
Var
  mFile : TstringList; mBusOrder_id, mHeader : string;
  mParams, mParRow : TNxParameters;
  i : integer;
  mTime1, mTime2: double;
  mHead, mBusOrder, mTypZakazky: TNxCustomBusinessObject;
  mRows : TNxCustomBusinessMonikerCollection;
  mTyp, mTypZakazky_ID:String;
  mStandart:Boolean;
begin
  try
    mFile := TStringList.Create();
    try
      mFile.LoadFromFile(Directory +'\'+ FileName);
      if mFile.Count <=1 then
        RaiseException(format('Soubor %s má málo řádku', [FileName]));
      mHeader := mFile.Strings[0];
      mFile.Delete(0);
      mParams := ParseData(mFile);
      try
      mBusOrder:=OS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
      mBusOrder_id:=scrGetBusOrder_ID(OS,'code',trim(nxleft(mheader,Length(mheader)-1)));
      mTypZakazky_ID:=scrGetTypZakazky_ID(OS,'code',AnsiRightStr(trim(nxleft(mheader,Length(mheader)-1)),1));
      if not(NxIsEmptyOID(mTypZakazky_ID)) then begin
      mTypZakazky:= os.CreateObject('I4W1NZ3IIU5OZHRVFPGGXLOVJ4');
      mTypZakazky.Load(mTypZakazky_ID,nil);
      mStandart:=mTypZakazky.GetFieldValueAsBoolean('U_standart');

      mBusOrder.Load(mBusOrder_id,nil);
      mTime1 := 0;
      mtime2 := 0;

      for i := 0 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
        mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
        if mStandart then mTime1:=mTime1+strtofloat(NxSearchReplace(NxLeft(mParRow.ParamByName('Time').AsString,Length(mParRow.ParamByName('Time').AsString)-3),'.',',',2));
        if not(mStandart) then mTime2:=mTime2+strtofloat(NxSearchReplace(NxLeft(mParRow.ParamByName('Time').AsString,Length(mParRow.ParamByName('Time').AsString)-3),'.',',',2));
      end;
      mbusorder.SetFieldValueAsFloat('X_kap_vyr_std',mTime1);
      mbusorder.SetFieldValueAsFloat('X_kap_vyr_atyp',mTime2);
      mBusOrder.Save;
      mTypZakazky_ID:='';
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
end;

begin
end.