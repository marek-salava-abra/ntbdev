function QuoteCsvField(const AValue: string): string;
begin
  Result := '"' + NxSearchReplace(AValue, '"', '""', [srAll]) + '"';
end;

procedure SaveListToFile(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
const
  cFileName = 'd:\abragen\filelist.csv';
  cSql =
    'select distinct SC.ID as Card_ID, SC.Code as CardCode, P.ID as Image_ID, P.PathAndFileName ' +
    'from StoreCards SC ' +
    'join StoreCardPictures SCP on SCP.Parent_ID = SC.ID ' +
    'join Pictures P on P.ID = SCP.Picture_ID ' +
    'where SC.Hidden = ''N'' ' +
    'and exists (select 1 from UserData UD ' +
    'where UD.CLSID = ''C3V5QDVZ5BDL342M01C0CX3FCC'' and UD.FieldCode = 2000017 ' +
    'and UD.ID = SC.ID and UD.StringFieldValue = ''A'') ' +
    'order by SC.Code, SC.ID, P.ID';
var
  mDataSet: TMemoryDataset;
  mFileList: TStringList;
  mImageID, mImageName, mExtension: string;
  mSkippedCount: Integer;
begin
  Success := False;
  LogInfoStr := '';
  mSkippedCount := 0;
  try
    mFileList := TStringList.Create;
    try
      mDataSet := TMemoryDataset.Create(nil);
      try
        OS.SQLSelect2(cSql, mDataSet);
        if not mDataSet.Active then
          RaiseException('Dotaz na obrázky skladových karet nevrátil otevřený dataset.');

        mFileList.Add('ID_karty;Kod_karty;Soubor');
        mDataSet.First;
        while not mDataSet.Eof do begin
          mImageID := Trim(mDataSet.FieldByName('Image_ID').AsString);
          mImageName := ExtractFileName(mDataSet.FieldByName('PathAndFileName').AsString);
          mExtension := ExtractFileExt(mImageName);
          // FTP export uloží výsledný název ID obrázku.přípona do PathAndFileName.
          if (Length(mExtension) > 1) and (mImageName = mImageID + mExtension) then
            mFileList.Add(
              QuoteCsvField(Trim(mDataSet.FieldByName('Card_ID').AsString)) + ';' +
              QuoteCsvField(mDataSet.FieldByName('CardCode').AsString) + ';' +
              QuoteCsvField(mImageName))
          else
            mSkippedCount := mSkippedCount + 1;
          mDataSet.Next;
        end;

        mFileList.SaveToFile(cFileName);
        LogInfoStr := 'Uloženo do ' + cFileName + ': ' + IntToStr(mFileList.Count - 1) +
          ' obrázků. Bez uloženého názvu z FTP exportu: ' + IntToStr(mSkippedCount) + '.';
        Success := True;
      finally
        mDataSet.Free;
      end;
    finally
      mFileList.Free;
    end;
  except
    LogInfoStr := 'Export seznamu obrázků selhal: ' + ExceptionMessage;
  end;
end;

begin
end.
