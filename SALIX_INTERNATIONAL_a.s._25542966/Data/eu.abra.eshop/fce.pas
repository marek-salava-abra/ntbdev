function MakeOutputStreamFromFile(const AFileName : string; ADelete : boolean) : string;
var
  mStream : TFileStream;
  i : int64;
  mRes : string;
  mBuff : integer;
  pBuff : pointer;
begin
  Result := '';
  if FileExists(AFileName) then begin
    mStream := TFileStream.Create(AFileName, fmOpenRead, 0);
    try
      try
        mStream.Position := 0;
        mRes := '';
        pBuff := @mBuff;
        for i := 0 to mStream.Size - 1 do begin
          mBuff := 0;
          mStream.Read(pBuff, 1);
          mRes := mRes + IntToHex(mBuff, 2);
        end;
        Result := mRes;
      finally
        mStream.Free;
      end;
    finally
      if ADelete then
        DeleteFile(AFileName);
    end;
  end;
end;





function scrFirm_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM Firms WHERE %s like ''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function scrFirm_IDFromEmail(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT f.ID FROM Firms f left join addresses a on a.id=f.ResidenceAddress_ID WHERE %s like ''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function scrOrder_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM ReceivedOrders WHERE %s like ''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

begin
end.