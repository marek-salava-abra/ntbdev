uses 'abra.eu.masa.vpo.queue.pzn.fce';
const
  cRowDescription = ['Text'];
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
  mText: String;
  mHead, mBusOrder: TNxCustomBusinessObject;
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
      {if mFile.Count <=1 then
        RaiseException(format('Soubor %s má málo řádku', [FileName]));}
      mHeader := mFile.Strings[0];
      mFile.Delete(0);
      mParams := ParseData(mFile);
      try

      mBusOrder_id:=scrGetBusOrder_ID(OS,'code',trim(nxleft(mheader,Length(mheader)-1)));

      mBusOrder:=OS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
      mBusOrder.Load(mBusOrder_id,nil);
      if mBusOrder.GetFieldValueAsBoolean('X_uvolneno') then begin
          //NxCopyFile(Directory +'\'+ FileName, '\\term00\klaes\vyroba\exporty\plast_o\zpracovano\'+Filename);
          DeleteFile(Directory +'\'+ FileName);
        exit;
        end;
      mText:='';

      for i := 0 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
        mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
         mText:=mText+(mParRow.ParamByName('Text').AsString)+chr(13)+chr(10);
      end;
          mbusorder.SetFieldValueAsString('Note',mText);
      mBusOrder.Save;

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