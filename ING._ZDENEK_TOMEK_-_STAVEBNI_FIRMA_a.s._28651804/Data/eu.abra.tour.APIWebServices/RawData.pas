uses      'eu.abra.tour.APIWebServices.Lib' ;


procedure GetLogo(aOS:TNxCustomObjectSpace;aXML, aErrorXML :TNxScriptingXMLWrapper) ;
var mOID : string;
    mBO :TNxCustombusinessobject;
    mBit : TBytes;
    mStr : string;
begin
  try
    mBO := aOS.CreateObject(class_GlobData);
    mOID := GetFirstSQLResult( 'select ID from GLOBDATA', aOS,'');
    try
      mBO.Load(mOID,nil);
      mBit := mBO.GetFieldValueAsBytes('LOGO');
      if Length(mBit) > 0 then
      begin
        mStr := EncodeBase64(mBit);
        aXML.SetElementAsString('data', mStr);
        mStr := '';
        mBit := nil;
      end;
    except
      ErrorPost(aErrorXML,99,ExceptionClassName + ' - '+ EXceptionMessage, 'eu.abra.tour.UserWebServices.RawData.GetLogo');
    end;
  finally
    mBO.Free;
  end;
end;

procedure GetDocumentContent(aOS:TNxCustomObjectSpace;aXML , aErrorXML :TNxScriptingXMLWrapper; aID : string) ;
var mBO, mBO2 : TNxCustomBusinessObject;
    mBit : TBytes;
    mStr : string;
begin
  mBO := aOS.CreateObject(Class_DocumentContent);
  try
    Try
      mBO.Load(aID, nil);
      mBO2 := mbo.GetMonikerForFieldCode(mBO.GetFieldCode('DATA_ID')).BusinessObject;
      mBit :=  mBO2.GetFieldValueAsBytes('BLOBDATA');
      if Length(mBit) > 0 then
      begin
        mStr := EncodeBase64(mBit);
        aXML.SetElementAsString('data', mStr);
        mStr := '';
        mBit := nil;
      end;
    Except
      ErrorPost(aErrorXML,99,ExceptionClassName + ' - '+ EXceptionMessage,'eu.abra.tour.UserWebServices.RawData.GetDocumentContent');
    end;
  finally
    mBO.Free;
  end;
end;


procedure DeleteDocumentContent(aOS:TNxCustomObjectSpace;aXML, aErrorXML :TNxScriptingXMLWrapper; aID : string) ;
var mBO, mBO2 : TNxCustomBusinessObject;
    mBit : TBytes;
    mStr : string;
begin
  mBO := aOS.CreateObject(Class_DocumentContent);
  mBO2 := aOS.CreateObject(Class_Document);
  try
    Try
      mBO.Load(aID, nil);
      mBO2.Load(mBO.GetfieldValueAsString('Parent_ID'),nil);
      mBO.Free;
      if mBO2.GetFieldValueAsString('CreatedBy_ID') = NxGetActualUserID(aOS) then
        mBO2.Delete
      else
        ErrorPost(aErrorXML,97,'Uživatel doklad nezaložil a nemá právo jej smazat.', 'eu.abra.tour.UserWebServices.XMLDataDelete.DeleteDataObject');
      aXML.SetElementAsString('data','');
   Except
      ErrorPost(aErrorXML,99,ExceptionClassName + ' - '+ EXceptionMessage,'eu.abra.tour.UserWebServices.RawData.DeleteDocumentContent');
    end;
  finally
    if Assigned(mBO) then   mBO.Free;
  end;
end;


begin
end.