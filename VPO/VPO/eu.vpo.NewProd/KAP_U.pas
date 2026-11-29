const
  cRowDescriptionjednotky = ['Position', 'Type', 'Description', 'Time'];
  cSeparatorjednotky = ';';
  cerrStoreCardNotFound = 'Skladová karta s kodem %s nenalezena.';



Procedure Parse_KAP_U(var OS:TNxCustomObjectSpace; var aDirectory:string;var aFilename:String;var aBusOrder_id:String);
var
 mBO:TNxCustomBusinessObject;
 mFile:TStringList;
 mMemory:TMemoryStream;
 mBytes:TBytes;
 mTime1,mTime2:extended;
 mParams, mParRow : TNxParameters;
 i:Integer;
begin

       mBO:=OS.CreateObject(Class_BusOrder);
       mbo.Load(aBusOrder_id,nil);
       mFile := TStringList.Create();
       mMemory:= TMemoryStream.Create;
       mMemory.LoadFromFile(aDirectory +'\'+aFilename);
       mBytes:=mMemory.GetBytes;
       mFile.Text := TEncoding.UTF8.GetString(mBytes);
       mParams := ParseDataJednotky(mFile);
       mTime1 := 0;
       mtime2 := 0;

      for i := 0 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
        mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
        if mParRow.ParamByName('Type').AsString='7401' then mTime1:=mTime1+strtofloat(NxSearchReplace(NxLeft(mParRow.ParamByName('Time').AsString,Length(mParRow.ParamByName('Time').AsString)-3),'.',',',2));
        if mParRow.ParamByName('Type').AsString='7501' then mTime2:=mTime2+strtofloat(NxSearchReplace(NxLeft(mParRow.ParamByName('Time').AsString,Length(mParRow.ParamByName('Time').AsString)-3),'.',',',2));
      end;
      {if mTime1>0 then}  mBO.SetFieldValueAsFloat('X_kap_vyr_std',mTime1);
      {if mTime2>0 then} mBO.SetFieldValueAsFloat('X_kap_vyr_atyp',mTime2);

      mbo.save;
      mbo.free;
end;


function ParseDataJednotky(ARows : TStrings ) : TNxParameters;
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
   for i := 0 to  Length(cRowDescriptionjednotky) - 1 do begin
      mPos := AnsiPos(cSeparatorjednotky, mStr);
      if mPos = 0 then
        mPos := Length(mStr) + 1;
      mToken := NxLeft(mStr, mPos - 1);
      mStr := copy(mStr, mPos + 1, Length(mStr) - mPos);
      mRow.GetOrCreateParam(dtString, cRowDescriptionjednotky[i], pkInput).AsString := Trim(mToken);
    end;
  end;

//  Result.GetOrCreateParam(dtString, 'id', pkInput).AsString := '0000000000';
  OutputDebugString('Leave procedure ParseData');
end;


begin
end.