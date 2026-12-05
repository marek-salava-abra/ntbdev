procedure AfterDelete_Hook(Self: TNxCustomBusinessObject);
var
  mPic: TNxCustomBusinessObject;
  mOS: TNxCustomObjectSpace;
  mPath: String;
begin
  try
    mOS:=Self.ObjectSpace;
    mPic:=mOS.CreateObject(Class_Picture);
    mPic.Load(self.GetFieldValueAsString('Picture_id'), nil);
    if mPic.GetFieldValueAsBoolean('externalfile') = True then begin
      mPath:=mPic.GetFieldValueAsString('pathandfilename');
      mPic.MarkForDelete;
    end;

    if not NxIsBlank(mPath) then begin
      DeleteFile(mPath);
    end;

    if mPic.NeedSave then mPic.Save;
  finally
    mPic.Free;
  end;
end;

begin
end.