procedure convertTXT (OS: TNxCustomObjectSpace; var ProcessContinue: Boolean;
  Directory: string; FileName: string);
var
 mFile: TStringList;
 i, j : integer;
 mMemory:TMemoryStream;
 mBytes:TBytes;
begin
  mFile := TStringList.Create();
  ProcessContinue := True;
                    mMemory:= TMemoryStream.Create;
                    mMemory.LoadFromFile(Directory +'\'+ FileName);
                    mBytes:=mMemory.GetBytes;
                    mFile.Text := TEncoding.CP852.GetString(mBytes);

                     mFile.SaveToFile(Directory+'\'+FileName);
  mFile.free;
end;

begin
end.