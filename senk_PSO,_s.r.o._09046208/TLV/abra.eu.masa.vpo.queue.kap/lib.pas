uses 'abra.eu.masa.vpo.queue.kap.fce';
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




procedure  CrmActivityCreate(OS: TNxCustomObjectSpace; var ProcessContinue: Boolean; Directory: string; FileName: string);
Var
  mFile : TstringList; mBusOrder_id, mHeader : string;
  mParams, mParRow : TNxParameters;
  i : integer;
  mTime1, mTime2: double;
  mHead, mBusOrder: TNxCustomBusinessObject;
  mRows : TNxCustomBusinessMonikerCollection;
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
      if not(NxIsEmptyOID(mBusOrder_id)) then begin

      mBusOrder.Load(mBusOrder_id,nil);
      if mBusOrder.GetFieldValueAsBoolean('X_uvolneno') then begin
          //NxCopyFile(Directory +'\'+ FileName, '\\term00\klaes\vyroba\exporty\plast_o\zpracovano\'+Filename);
          DeleteFile(Directory +'\'+ FileName);
        exit;
        end;
      mTime1 := 0;
      mtime2 := 0;

      for i := 0 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
        mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
        if mParRow.ParamByName('Type').AsString='7401' then mTime1:=mTime1+strtofloat(NxSearchReplace(NxLeft(mParRow.ParamByName('Time').AsString,Length(mParRow.ParamByName('Time').AsString)-3),'.',',',2));
        if mParRow.ParamByName('Type').AsString='7501' then mTime2:=mTime2+strtofloat(NxSearchReplace(NxLeft(mParRow.ParamByName('Time').AsString,Length(mParRow.ParamByName('Time').AsString)-3),'.',',',2));
      end;
      mbusorder.SetFieldValueAsFloat('X_kap_ob_std',mTime1);
      mbusorder.SetFieldValueAsFloat('X_kap_ob_atyp',mTime2);
      mBusOrder.Save;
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