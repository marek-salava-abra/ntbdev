{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
begin
   if self.GetFieldValueAsBoolean('U_SendToES') then GetEmployeesPicture(self.ObjectSpace,0,self.oid);
   //if self.GetFieldValueAsBoolean('X_eshop_b2b') then GetEmployeesPicture(self.ObjectSpace,0,self.oid);
end;

function GetEmployeesPicture(aobjspace: TNxCustomObjectSpace; index:integer; mStoreCard_id:string): string;
  function GetExtension(mExt: string): string;
  begin
    if mExt = 'TNxGDIPPicture' then Result:='jpg';
    if mExt = 'TJPEGImage' then
      Result:= 'jpg';
  end;

var
  mFileStream: TFileStream;
  mFieldValue: TNxParameters;
  mFieldName, mRes: TStringList;
  mPictureID, mSQL, mS, mExt: string;
  mBO: TNxCustomBusinessObject;
  p1, p2: Pointer;
  j,k: Integer;
  mFTP:TFTP;
begin
  if DirectoryExists(NxGetTempDir) then begin
  Result:= '';
  begin
    if index=0 then begin
     mSQL:= 'select a.picture_id from storecardpictures A where a.parent_id=''%s'' ';
     mSQL:=Format(mSQL,[mStoreCard_id]);
     end;
    if index=1 then mSQL:= 'select A.Picture_ID from StorecardPICTURES A';

  end;
  mRes:= TStringList.Create;
  mPictureID:= '0000000000';
  try
    aObjSpace.SQLSelect(mSQl, mRes);
    if mRes.Count > 0 then
      begin

      for k:=0 to mres.count -1 do begin

      mPictureID:= mRes[k];

      mFieldValue:= TNxParameters.Create;
      mFieldName:= TStringList.Create;
      try
    mFieldName.Text:= 'BlobData';
    mBO:= aObjSpace.CreateObject('S1AUUMOM3REL3C5V00CA141B44');
   { try
      mBO.Load(mPictureID, nil);
      mBO.GetFields(mFieldName, mFieldValue);
      mBO.GetFieldValues(mFieldValue);
      mS:= mFieldValue.Params[0].AsString;
      if Length(mS) > 4 then
      begin
        //ShowDebugMessage('Create image file ' + aEmployees_ID);
        p1:= @J;
        p2:= @mS;
        move(p2, p1, 4);
        mExt:= Copy(mS, 5, j);
        Result:= NxGetTempDir+mPictureID+ '.' + GetExtension(mExt);
        mFileStream:= TFileStream.Create(Result, fmCreate, 0);
        try
          NxWriteString(mFileStream, Copy(mS, 5 + j, Length(mS)));
        finally
         mFileStream.Free;
         //CFxInternet.FTPPutFile('ftp-veba.programia.eu','21', 'Full\'+mPictureID+'.'+GetExtension(mExt),Result,'ftp-veba.programia.eu|ftp_VebaImage','fvf9*9@fd899zaa');
         //CFxInternet.FTPPutFile('ftp-veba.programia.eu','21', 'FullAdd\'+mPictureID+'.'+GetExtension(mExt),Result,'ftp-veba.programia.eu|ftp_VebaImage','fvf9*9@fd899zaa');
         mFTP:= TFTP.Create;
         mFTP.Host:='25337.w37.wedos.net';
         mFTP.Port:=21;
         mftp.UserName:='w25337_abra';
         mFTP.Password:='Ef9bX7RW';
         mftp.Connect;
         mFTP.Passive:=true;
         mftp.Put(Result, mPictureID+'.'+GetExtension(mExt));
         //mftp.Put(Result, 'FullAdd\'+mPictureID+'.'+GetExtension(mExt));
         mFTP.Free;
        end;
      end;
    finally
      mBO.Free;
    end; }
  finally
    mFieldName.Free;
    mFieldValue.Free;

 end;
   end;


      End;
  finally
    mRes.Free;
  end;
  if NxIsEmptyOID(mPictureID) then
  begin
    //ShowDebugMessage('Err: ' + mSQL);
    Exit;
  end;
 end;
end;


begin
end.