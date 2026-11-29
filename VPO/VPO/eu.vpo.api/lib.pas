function GET_document(AContext: TNxContext; ADocument_ID: String): TJSONSuperObject;
var
  mDocument, mContent: TNxCustomBusinessObject;
  mContents:TNxCustomBusinessMonikerCollection;
  mOS: TNxCustomObjectSpace;
  mPath: String;
  mStream: TMemoryStream;
begin
  ADocument_ID:=NxRight(ADocument_ID, Length(ADocument_ID)-1);
  if Length(ADocument_ID) = 0 then RaiseException('Musí být zadán ID dokumentu!');
  Result := TJSONSuperObject.Create;
  mOS := AContext.GetObjectSpace;
  mDocument := mOS.CreateObject(Class_Document);
  mStream:=TMemoryStream.create;
  try
    if mDocument.Test(ADocument_ID) then
    begin
      mDocument.Load(ADocument_ID, nil);
      mContents:=mDocument.GetLoadedCollectionMonikerForFieldCode(mDocument.GetFieldCode('Contents'));
      mContent:=mContents.BusinessObject[0];
      Result.S['name'] := mDocument.GetFieldValueAsString('Description');
      Result.S['FileName'] := mContent.GetFieldValueAsString('FileName');
      Result.B['isExternal'] := mContent.GetFieldValueAsBoolean('ExternalFile');
      Result.S['PathAndFileName'] := mContent.GetFieldValueAsString('PathAndFileName');
      mStream.LoadFromFile(mContent.GetFieldValueAsString('PathAndFileName'));
      Result.S['ContentBase64'] := EncodeBase64(mStream.GetBytes);
    end else RaiseException('Musí být zadáno existující ID dokumentu! Příklad URL: ../eu.vpo.api/lib/document/1000000101');
  finally
    mDocument.Free;
    mStream.free;
  end;
end;

begin
end.