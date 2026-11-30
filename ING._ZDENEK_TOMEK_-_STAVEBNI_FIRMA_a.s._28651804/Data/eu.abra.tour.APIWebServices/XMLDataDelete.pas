uses 'eu.abra.tour.APIWebServices.Const',
     'eu.abra.tour.APIWebServices.Lib',
     'eu.abra.tour.APIWebServices.XMLLogon',
     'eu.abra.tour.APIWebServices.XMLData';

procedure DeleteDataObject(
   aOS :TNxCustomObjectSpace;
   aRequestXML,aXML,aErrorXML :TNxScriptingXMLWrapper;
   aXMLPath, aObject, aID : string;);
var mDataFields : TMemoryDataset;
    mBO: TNxCustomBusinessObject;
    mPartXMLPath, mCyclePath : string;
    mList :tStringList;
    mForSave : boolean;
    mListModuleID, mScript : string;

    i,j : integer;
begin
  try
  try
    try
      mDataFields := GetDataFields(aOS, aObject, 'edit',false);
      if not mDataFields.Eof then
      begin
        mDataFields.First;


        mPartXMLPath:= aXMLPath + '.' +  mDataFields.FieldByName('FIELDCLASS').AsString;
        if aRequestXML.getElementsCountInArray(mPartXMLPath) > 1 then mCyclePath := '[0]'
        else  mCyclePath := '';

        if mCyclePath <> '' then aID := ''
        else
          if aID = '' then
            aID := aRequestXML.getElementAsString(mPartXMLPath + '.' + 'ID');

        mForSave := false;

        for j := 0 to aRequestXML.getElementsCountInArray(mPartXMLPath) - 1 do
        try
          if  mCyclePath <> '' then mCyclePath := '['+ IntToStr(j)+']';
          mBO := aOS.CreateObject(mDataFields.FieldByName('FIELDCLSID').AsString);
          if mCyclePath <> '' then aID := aRequestXML.getElementAsString(mPartXMLPath + mCyclePath + '.' + 'ID');
          if aID <> '' then
          begin
            mBO.Load(aID,nil);
            mBO.Delete;
          end;
        except
          ErrorPost(aErrorXML,97,'SCript '+ExceptionClassName + ' - '+ EXceptionMessage, 'eu.abra.tour.UserWebServices.XMLDataDelete.DeleteDataObject');
        end;
      end
      else
        ErrorPost(aErrorXML,10,'Object ''' + aObject + ''' nema pro akci edit sestavenu definici v agendě Popis webových služeb.', 'eu.abra.tour.UserWebServices.XMLDataDelete.DeleteDataObject');

    except
      ErrorPost(aErrorXML,99,ExceptionClassName + ' - '+ EXceptionMessage, 'eu.abra.tour.UserWebServices.XMLDataDelete.DeleteDataObject')
    end;
  finally
    if (mDataFields <> nil) then mDataFields.Free;
    if (mBO <> nil) then mBO.Free;
  end;
  finally

  end;


end;


begin
end.
