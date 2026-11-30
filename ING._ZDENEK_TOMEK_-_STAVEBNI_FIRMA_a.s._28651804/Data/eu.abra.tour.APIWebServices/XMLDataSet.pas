uses 'eu.abra.tour.APIWebServices.Const',
     'eu.abra.tour.APIWebServices.Lib',
     'eu.abra.tour.APIWebServices.XMLLogon',
     'eu.abra.tour.APIWebServices.XMLData',
     'eu.abra.tour.APIWebServices.XMLPDMReceivedDocsConfirmation';

procedure SetDataObjectOwned(
   aXML,aErrorXML :TNxScriptingXMLWrapper;
   aBO:TNxCustomBusinessObject;
   aXMLPath: string;
   aObject : string);
var mDataFields : TMemoryDataset;
    mBOOwned : TNxCustomBusinessObject;
begin
  try
    try
      mDataFields := GetDataFields(aBO.ObjectSpace, aObject, 'edit',true);
      if not mDataFields.Eof then
      begin
        mDataFields.First;
        while not mDataFields.Eof do
        begin
         if aXML.getElementsCountInArray(aXMLPath+'.'+mDataFields.FieldByName('FIELDNAME').AsString ) > 0 then
         begin
          case GetFieldType(mDataFields.FieldByName('FIELDTYPE').AsInteger) of
            'dtString', 'dtNote','dtStringReference':

                  aBO.SetFieldValueAsString(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                            ( aXML.getElementAsString(aXMLPath+'.'+mDataFields.FieldByName('FIELDNAME').AsString )));
            'dtStringUTF', 'dtNoteUTF' :
                  aBO.SetFieldValueAsBytes(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                            ( aXML.getElementXML(aXMLPath+'.'+mDataFields.FieldByName('FIELDNAME').AsString )));

            'dtFloat' :
                  aBO.SetFieldValueAsFloat(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                            aXML.getElementAsFloat(aXMLPath+'.'+mDataFields.FieldByName('FIELDNAME').AsString ));
            'dtInteger', 'dtIntegerReference' :
                  aBO.SetFieldValueAsInteger(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                            aXML.getElementAsInteger(aXMLPath+'.'+mDataFields.FieldByName('FIELDNAME').AsString ));
            'dtBoolean' :
                  aBO.SetFieldValueAsBoolean(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                            aXML.getElementAsBoolean(aXMLPath+'.'+mDataFields.FieldByName('FIELDNAME').AsString ));
            'dtDate' :
                begin

                  aBO.SetFieldValueAsDateTime(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,

                                              XMLDate(aXML.getElementAsString(aXMLPath+'.'+mDataFields.FieldByName('FIELDNAME').AsString )));
                end;

            'dtDateTime', 'dtTime':
                begin

                  aBO.SetFieldValueAsDateTime(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,

                                              XMLDateTime(aXML.getElementAsString(aXMLPath+'.'+mDataFields.FieldByName('FIELDNAME').AsString )));
                end;

            'dtList' :
                begin
                 // aXML.AddElement(mPartXMLPath + '.' +mDataFields.FieldByName('FIELDNAME').AsString);
                  {todo polozky dokladu}
                end;
            'dtSearchReference' :
                begin
                   if aXML.getElementsCountInArray(aXMLPath+'.'+mDataFields.FieldByName('FIELDNAME').AsString+'.ID' ) > 0 then
                     aBO.SetFieldValueAsString(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                     ( aXML.getElementAsString(aXMLPath+'.'+mDataFields.FieldByName('FIELDNAME').AsString+'.ID' )));
                end;
          {  'dtOwnedReference' :
                begin
                   mBOOwned := aBO.GetMonikerForFieldCode(aBO.GetFieldCode(mDataFields.FieldByName('FIELDNAME').AsString));
                   SetDataObjectOwned(mTokenContext, aXML, aErrorXML,
                          mPartXMLPath + '.' +mDataFields.FieldByName('FIELDNAME').AsString);
                end;
{            'dtStringCollection' :
                begin
                  //todo polozky dokladu
                end;}

          end;
         end;
         mDataFields.Next;
        end;
      end
      else
        ErrorPost(aErrorXML,10,'Object ''' + aObject + ''' nema pro akci edit sestavenu definici v agendě Popis webových služeb.',
          'eu.abra.tour.USerWebServices.XMLDataSet.SetDataObjectOwned');
    except
      ErrorPost(aErrorXML,99,ExceptionClassName + ' - '+ EXceptionMessage,
        'eu.abra.tour.USerWebServices.XMLDataSet.SetDataObjectOwned')
    end;
  finally
    if mDataFields <> nil then mDataFields.Free;
  end;
end;



procedure SetDataObject(
   aOS:TNxCustomObjectSpace;
   aXML,aErrorXML ,aRequestXML:TNxScriptingXMLWrapper;
   aXMLPath, aObject, aID : string; aSave :boolean);
var mDataFields : TMemoryDataset;
    mModuleBO, mBO,mBORow: TNxCustomBusinessObject;
    mColl : TNxCustomBusinessMonikerCollection;
    mPartXMLPath, mCyclePath : string;
    mList :tStringList;
    mForSave : boolean;
    mListModuleID, mScript : string;
    mResultOrder : integer;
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
        mScript := '';
        mListModuleID := GetFirstSQLResult(format(cSQLModuleListID,[Class_WebServiceModuleBusinessObject,aObject]),aOS,'');
        if (not NxIsEmptyOID(mListModuleID)) then
        begin
          mModuleBO := aOS.CreateObject(Class_WebServiceModuleBusinessObject);
          mModuleBO.Load(mListModuleID, nil);
          mScript := mModuleBO.GetFieldVAlueAsString('X_FieldObjectValue');
          mModuleBo.FRee;
        end;


        if mSCript = '' then
        for j := 0 to aRequestXML.getElementsCountInArray(mPartXMLPath) - 1 do
        begin
        if  mCyclePath <> '' then mCyclePath := '['+ IntToStr(j)+']';
        mDataFields.First;
        mBO := aOS.CreateObject(mDataFields.FieldByName('FIELDCLSID').AsString);
        if mCyclePath <> '' then aID := aRequestXML.getElementAsString(mPartXMLPath + mCyclePath + '.' + 'ID');


        if aID = '' then
        begin
          mBO.New;
          mBO.Prefill;
        end
        else
          mBO.Load(aID,nil);

        while not mDataFields.Eof do
        begin
        if aRequestXML.getElementsCountInArray(mPartXMLPath + mCyclePath + '.'+mDataFields.FieldByName('FIELDNAME').AsString ) > 0 then
        begin

          if  ((mDataFields.FieldByName('FIELDNAME').AsString = 'Firm_ID') or
              (mDataFields.FieldByName('FIELDNAME').AsString = 'X_partner_transakce'))
          then
          begin
            if (aRequestXML.GEtElementAsString(mPartXMLPath + mCyclePath + '.'+mDataFields.FieldByName('FIELDNAME').AsString+'.ID') = '') then
            begin
              mBO.SetFieldValueAsString(mDataFields.FieldByName('FIELDNAME').AsString,
                SetDataObjectWithID (aOS, aRequestXML, aErrorXML,
                  mPartXMLPath + mCyclePath  + '.' +mDataFields.FieldByName('FIELDNAME').AsString,
                  mDataFields.FieldByName('FIELDREFERENCE').AsString));
              mForSave := true;
            end
            else
            begin
              mBO.SetFieldValueAsString(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                 aRequestXML.getElementAsString(mPartXMLPath + mCyclePath + '.' + mDataFields.FieldByName('FIELDNAME').AsString  +'.ID'));
              mForSave := true;
            end;
          end
          else
          case GetFieldType(mDataFields.FieldByName('FIELDTYPE').AsInteger) of
            'dtString', 'dtNote','dtStringReference' :
                begin
                  mBO.SetFieldValueAsString(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                           ( aRequestXML.getElementAsString(mPartXMLPath + mCyclePath +'.'+mDataFields.FieldByName('FIELDNAME').AsString )));
                  mForSave := true;
                end;
            'dtStringUTF', 'dtNoteUTF' :
                begin

                  mBO.SetFieldValueAsString(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                           TEncoding.Unicode.GetString( aRequestXML.getElementXML(mPartXMLPath + mCyclePath +'.'+mDataFields.FieldByName('FIELDNAME').AsString )));
                  mForSave := true;
                end;

            'dtFloat' :
                begin
                  mBO.SetFieldValueAsFloat(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                            aRequestXML.getElementAsFloat(mPartXMLPath + mCyclePath +'.'+mDataFields.FieldByName('FIELDNAME').AsString ));
                  mForSave := true;
                end;

            'dtInteger', 'dtIntegerReference' :
                begin
                  mBO.SetFieldValueAsInteger(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                            aRequestXML.getElementAsInteger(mPartXMLPath + mCyclePath +'.'+mDataFields.FieldByName('FIELDNAME').AsString ));
                  mForSave := true;
                end;

            'dtBoolean' :
                begin
                  mBO.SetFieldValueAsBoolean(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                            aRequestXML.getElementAsBoolean(mPartXMLPath + mCyclePath +'.'+mDataFields.FieldByName('FIELDNAME').AsString ));
                  mForSave := true;
                end;

            'dtDate' :
                begin
                  mBO.SetFieldValueAsDateTime(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                              XMLDate (aRequestXML.getElementAsString(mPartXMLPath + mCyclePath +'.'+mDataFields.FieldByName('FIELDNAME').AsString )));
                  mForSave := true;
                end;

            'dtDateTime', 'dtTime' :
                begin
                  mBO.SetFieldValueAsDateTime(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                              XMLDateTime (aRequestXML.getElementAsString(mPartXMLPath + mCyclePath +'.'+mDataFields.FieldByName('FIELDNAME').AsString )));
                  mForSave := true;
                end;


            'dtList' :
                begin
                 // aXML.AddElement(mPartXMLPath + '.' +mDataFields.FieldByName('FIELDNAME').AsString);
                  {todo polozky dokladu}
                  mForSave := true;
                end;
            'dtOwnedReference' :
                begin
                   SetDataObjectOwned( aRequestXML, aErrorXML,
                          mBO.GetMonikerForFieldCode(mBO.GetFieldCode(mDataFields.FieldByName('FIELDNAME').AsString)).BusinessObject,
                          mPartXMLPath + mCyclePath  + '.' +mDataFields.FieldByName('FIELDNAME').AsString,
                          mDataFields.FieldByName('FIELDREFERENCE').AsString);
                  mForSave := true;
                end;
            'dtSearchReference' :
                begin
                  mBO.SetFieldValueAsString(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                           ( aRequestXML.getElementAsString(mPartXMLPath + mCyclePath +'.'+mDataFields.FieldByName('FIELDNAME').AsString + '.ID' )));
                  mForSave := true;
                end;


           'dtCollection', 'dtUserCollection' :
          //   if GetStorageUsePDMAlternateScenario( aContext )  then
                begin
                  // TODO
                end;

           'dtFileBlob' :
               begin
                 AddContentForDocument(mBO,aRequestXML, aErrorXML,
                  mPartXMLPath + mCyclePath +'.'+mDataFields.FieldByName('FIELDNAME').AsString );
                  mForSave := true;
               end;
           'dtOwnedCollection' :
                begin
                  SetDataObjectRowUpdate( aRequestXML, aErrorXML, mBO,
                          mPartXMLPath + mCyclePath  + '.' +mDataFields.FieldByName('FIELDNAME').AsString,
                          mDataFields.FieldByName('FIELDREFERENCE').AsString);
                  mForSave := true;
                end;
          end;
        end
        else
        begin
        // defaul hodnoty pokud neni v XML
          case GetFieldType(mDataFields.FieldByName('FIELDTYPE').AsInteger) of
            'dtStringHidden','dtString', 'dtNote','dtStringReference' :
                begin
                  if ( NxIsEmptyOID(aID ) and (mDataFields.FieldByName('FIELDCONDITION').AsString <> '')) then
                     mBO.SetFieldValueAsString(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                          NxEvalObjectExprAsStringDef(mBO,mDataFields.FieldByName('FIELDCONDITION').AsString,cErrorField));
                  mForSave := true;
                end;
          end;
        end;


        mDataFields.Next;

      end;
          mBO.ClearValidateErrors;
          if mForSave then
          begin

          end;
          mBO.ClearValidateErrors;
          if mForSave then
          begin
            if Not mBO.Validate() then
            begin
              mList := TStringList.Create;
              try
                mBO.GetValidateErrors(mList);
                ErrorPost(AErrorXML,20,'Objekt ''' + aObject + ''' chyba validace při uložení :' + mList.Text,
                  'eu.abra.tour.USerWebServices.XMLDataSet.SetDataObject');
              finally
                mList.Free;
              end;
            end
            else
            begin
              if aSave then
                mBO.Save;
              aXML.addElement('data.'+aObject);
              mResultOrder := aXML.GetElementsCountInArray('data.'+aObject) - 1;
              if mResultOrder < 0 then mResultOrder := 0;
              aXML.SetElementAsString('data.'+aObject+'['+IntTostr(mResultOrder)+'].ID', mBO.OID);
              aXML.SetElementAsInteger('data.'+aObject+'['+IntToStr(mResultOrder)+'].ItemOrder', j);
            end;
          end;
          if not aSave then
            GetDataObject( aOS, aXML, aErrorXML, aRequestXML,'data', aObject, 'object', aID,0,false,true,mBO);
        end
        else
        Try
          for j := 0 to aRequestXML.getElementsCountInArray(mPartXMLPath) - 1 do
          begin
            if  mCyclePath <> '' then mCyclePath := '['+ IntToStr(j)+']';
            RunAfterSaveScript(aOS, aErrorXML, aRequestXML, mPartXMLPath + mCyclePath , mScript,mDataFields.FieldByName('FIELDCLSID').AsString) ;
            aXML.addElement('data.'+aObject);
            mResultOrder := aXML.GetElementsCountInArray('data.'+aObject) - 1;
            if mResultOrder < 0 then mResultOrder := 0;
            aXML.SetElementAsString('data.'+aObject+'['+IntTostr(mResultOrder)+'].ID', aID);

          end;

        except
          ErrorPost(aErrorXML,97,'SCript '+ExceptionClassName + ' - '+ EXceptionMessage,
            'eu.abra.tour.USerWebServices.XMLDataSet.SetDataObject');
        end;
      end
      else
        ErrorPost(aErrorXML,10,'Object ''' + aObject + ''' nema pro akci edit sestavenu definici v agendě Popis webových služeb.',
          'eu.abra.tour.USerWebServices.XMLDataSet.SetDataObject');

    except
      ErrorPost(aErrorXML,99,ExceptionClassName + ' - '+ EXceptionMessage,
        'eu.abra.tour.USerWebServices.XMLDataSet.SetDataObject')
    end;
  finally
    if mDataFields <> nil then mDataFields.Free;
    if mBO <> nil then mBO.Free;
  end;
  finally
  end;
end;

procedure AddContentForDocument(
   aBO : TNxCustomBusinessObject;
   aXML,aErrorXML :TNxScriptingXMLWrapper;
   aXMLPath : string;);
var  mBODocContent, mBOData : TNxCustomBusinessObject;
     mDocContents : TNxCustomBusinessMonikerCollection;

     mStr, mStrEncoded: string;
     mSS: TBytes;
begin
  try
      mDocContents:= aBO.GetCollectionMonikerForFieldCode(aBO.GetFieldCode('Contents'));
      mBODocContent := mDocContents.AddNewObject;
      mBODocContent.SetFieldValueAsString('FileName', (aXML.GetElementAsString(aXMLPath+'.fileName')));
      mSS := DecodeBase64( aXML.GetElementAsString(aXMLPath+'.base64data'));
      if Length(mSS) = 0 then
         ErrorPost(aErrorXML,99, 'Soubor nemá obsah. Zkontrolujte zda jste vybrali správný dokument',
           'eu.abra.tour.USerWebServices.XMLDataSet.AddContentForDocument');

      mBOData := mBODocContent.GetMonikerForFieldCode(mBODocContent.GetFieldCode('Data_ID')).BusinessObject;
      mBOData.SetFieldValueAsBytes('BLOBDATA',mss);
  except
    ErrorPost(aErrorXML,99, ExceptionClassName + ' - '+ EXceptionMessage,
      'eu.abra.tour.USerWebServices.XMLDataSet.AddContentForDocument')
  end;
end;

function SetDataObjectWithID(
   aOS :TNxCustomObjectSpace;
   aXML,aErrorXML :TNxScriptingXMLWrapper;
   aXMLPath, aObject: string;):  string;
var mDataFields : TMemoryDataset;
    mBO,mModuleBO: TNxCustomBusinessObject;
    mPartXMLPath : string;
    mList :tStringList;
    mForSave : boolean;
    mSCript,mListModuleID, mID : string;
    i,j : integer;
begin
  mPartXMLPath :=aXMLPath;
  result := '';
  mID := aXML.getElementAsString(mPartXMLPath + '.' + 'ID');
  if mID <> '' then result := mID
  else
  try
  try
    mDataFields := GetDataFields(aOS, aObject, 'edit',false);
    if not mDataFields.Eof then
    begin
      mDataFields.First;


      mForSave := false;

      mListModuleID := GetFirstSQLResult(format(cSQLModuleListID,[Class_WebServiceModuleBusinessObject,aObject]),aOS,'');
      if (not NxIsEmptyOID(mListModuleID)) then
      begin
        mModuleBO := aOS.CreateObject(Class_WebServiceModuleBusinessObject);
        mModuleBO.Load(mListModuleID, nil);
        mScript := mModuleBO.GetFieldVAlueAsString('X_FieldObjectValue');
        mModuleBo.FRee;
      end;


      if mSCript = '' then
      for j := 0 to aXML.getElementsCountInArray(mPartXMLPath) - 1 do
      begin
        mBO := aOS.CreateObject(mDataFields.FieldByName('FIELDCLSID').AsString);
        if mID = '' then
        begin
          mBO.New;
          mBO.Prefill;
        end
        else
          mBO.Load(mID,nil);

        while not mDataFields.Eof do
        begin
          case GetFieldType(mDataFields.FieldByName('FIELDTYPE').AsInteger) of
            'dtString', 'dtNote','dtStringReference','dtStringUTF', 'dtNoteUTF' :
                begin
                  mBO.SetFieldValueAsString(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                          (  aXML.getElementAsString(mPartXMLPath+ '.'+mDataFields.FieldByName('FIELDNAME').AsString )));
                  mForSave := true;
                end;
            'dtFloat' :
                begin
                  mBO.SetFieldValueAsFloat(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                            aXML.getElementAsFloat(mPartXMLPath+ '.'+mDataFields.FieldByName('FIELDNAME').AsString ));
                  mForSave := true;
                end;

            'dtInteger', 'dtIntegerReference' :
                begin
                  mBO.SetFieldValueAsInteger(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                            aXML.getElementAsInteger(mPartXMLPath +'.'+mDataFields.FieldByName('FIELDNAME').AsString ));
                  mForSave := true;
                end;

            'dtBoolean' :
                begin
                  mBO.SetFieldValueAsBoolean(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                            aXML.getElementAsBoolean(mPartXMLPath + '.'+mDataFields.FieldByName('FIELDNAME').AsString ));
                  mForSave := true;
                end;

            'dtDate' :
                begin
                  mBO.SetFieldValueAsDateTime(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                              XMLDate (aXML.getElementAsString(mPartXMLPath + '.'+mDataFields.FieldByName('FIELDNAME').AsString )));
                  mForSave := true;
                end;
            'dtDateTime', 'dtTime' :
                begin
                  mBO.SetFieldValueAsDateTime(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                              XMLDateTime (aXML.getElementAsString(mPartXMLPath + '.'+mDataFields.FieldByName('FIELDNAME').AsString )));
                  mForSave := true;
                end;

            'dtList' :
                begin
                 // aXML.AddElement(mPartXMLPath + '.' +mDataFields.FieldByName('FIELDNAME').AsString);
                  {todo polozky dokladu}
                  mForSave := true;
                end;
            'dtOwnedReference' :
                begin
                   SetDataObjectOwned( aXML, aErrorXML,
                          mBO.GetMonikerForFieldCode(mBO.GetFieldCode(mDataFields.FieldByName('FIELDNAME').AsString)).BusinessObject,
                          mPartXMLPath  + '.' +mDataFields.FieldByName('FIELDNAME').AsString,
                          mDataFields.FieldByName('FIELDREFERENCE').AsString);
                  mForSave := true;
                end;
          'dtCollection',
{                begin
                  mForSave := true;

                end;}
            'dtUserCollection' :
                begin
                {  TODO if aXML.getElementsCountInArray(
                        mPartXMLPath   + '.' +mDataFields.FieldByName('FIELDNAME').AsString + '.'+
                        mDataFields.FieldByName('FIELDREFERENCE').AsString) > 0 then
                   for  i := 0 to (aXML.getElementsCountInArray(
                        mPartXMLPath + '.' +mDataFields.FieldByName('FIELDNAME').AsString + '.'+
                        mDataFields.FieldByName('FIELDREFERENCE').AsString)) - 1 do
                   begin
                     SetDataObjectSQLUpdate(aContext, aXML, aErrorXML,
                          mPartXMLPath  + '.' +mDataFields.FieldByName('FIELDNAME').AsString,
                          mDataFields.FieldByName('FIELDREFERENCE').AsString);
                   end;}
                end;

          end;

          mDataFields.Next;
          end;
          mBO.ClearValidateErrors;
          if mForSave then
          begin
            if Not mBO.Validate() then
            begin
              mList := TStringList.Create;
              try
                mBO.GetValidateErrors(mList);
                ErrorPost(AErrorXML,20,'Objekt ''' + aObject + ''' chyba validace při uložení :' + mList.Text,
                  'eu.abra.tour.USerWebServices.XMLDataSet.SetDataObjectWithID');
              finally
                mList.Free;
              end;
            end
            else
              mBO.Save;
              result := mBO.OID;
          end;
        end
        else
        Try
         RunAfterSaveScript(aOS, aErrorXML, aXML, mPartXMLPath, mScript,mDataFields.FieldByName('FIELDCLSID').AsString) ;
        except
          ErrorPost(aErrorXML,97,'SCript '+ExceptionClassName + ' - '+ EXceptionMessage,
            'eu.abra.tour.USerWebServices.XMLDataSet.SetDataObjectWithID');
        end;
      end
      else
        ErrorPost(aErrorXML,10,'Object ''' + aObject + ''' nema pro akci edit sestavenu definici v agendě Popis webových služeb.',
          'eu.abra.tour.USerWebServices.XMLDataSet.SetDataObjectWithID');

    except
      ErrorPost(aErrorXML,99,ExceptionClassName + ' - '+ EXceptionMessage,
          'eu.abra.tour.USerWebServices.XMLDataSet.SetDataObjectWithID')
    end;
  finally
    if mDataFields <> nil then mDataFields.Free;
    if mBO <> nil then mBO.Free;
  end;
end;

{
  Spustí definovaný script, který se má zavolat po ulozeni objektu
}

procedure RunAfterSaveScript(aOS : TNxCustomObjectSpace;
  aErrorXML : TNxScriptingXMLWrapper;
  aXML : TNxScriptingXMLWrapper; aXMLPath, aSCript, aCLSID  : string; );
begin
  case aXMLPath of
    'data.TNxPDMReceivedDoc' :
     begin
       if not ((GetDataFromStorage(aOS, 'USePDMAlternateScenario', 'A') = 'A')) then
         WebBaseConfirmation2(aOS,  aErrorXML, aXML, aXMLPath, aCLSID)
       else
         PDMReceivedDocWebSave(aOS,aErrorXML,aXML, aXMLPath, aCLSID);
     end;
    'data.TNxPDMReceivedDocCheck','data.TNxPDMReceivedDocConfirm' :
       PDMReceivedDocWebSave(aOS,aErrorXML,aXML, aXMLPath, aCLSID);
  else
    begin
    {    aScript := Format('NxScript(''%s'',%d, %d, %d, ''%s'', ''%s'')',
        [aScript, ObjToInt(aContext), ObjToInt(aErrorXML), ObjToInt(aXML), aXMLPath, aCLSID]);
      NxEvalObjectExprAsBoolean(aBO, aScript);}
      WebBaseConfirmation2(aOS,aErrorXML, aXML, aXMLPath, aCLSID);
    end;
  end;

end;

function GetRowID(aXML: TNxScriptingXMLWrapper; aPath:string) :string;
begin
  try
    result := aXML.GetElementAsString(aPath);
  except
    result := '';
  end;

end;

procedure SetDataObjectRowUpdate(
   aXML,aErrorXML :TNxScriptingXMLWrapper;
   aBO : TNxCustomBusinessObject;
   aXMLPath: string;
     aObject  : string);
var i,j : integer;
    mCastkaStr : string;
    mCastka : real;
    mCol : TNXCustomBusinessMonikerCollection;
    mBO : tNxCustomBusinessObject;
    mEdited : TStringList;
    mPath, mFieldCollection: string;
begin
//  try
//    mCOl := TNxHeaderBusinessObject(aBO).Rows;
//  except
    mPath:= aXMLPath;
    mFieldCollection := NxTokenR(mPath,'.');
    mCOl := aBO.GetLoadedCollectionMonikerForFieldCode(aBO.GEtfieldCode( mFieldCollection));
//  end;
  mEdited := TStringList.Create();

    // projit vsechny idcka z edited a pokud je nejake v dokladu navic, tak jej vymazat
  try
    for  i := 0 to (aXML.getElementsCountInArray(aXMLPath + '.'+ aObject) - 1) do
      if(( GetRowID(aXML,aXMLPath + '.'+ aObject+'['+intToStr(i)+'].ID') <> '') and not ( osNEw in aBO.state ))
      then
        mEdited.Add(aXML.GetElementAsString(aXMLPath + '.'+ aObject+'['+intToStr(i)+'].ID'));
    mEdited.Sort;

    if ((mEdited.Count > 0)) then
    for j := 0 to mCol.Count - 1  do
    begin
      mBO := mCOl.BusinessObject[j];
      if not mEdited.Find(mBO.OID,i) then
        mBO.MarkForDelete;
    end;
    // pridano pokud neni poslan zadny radek s idcky a uz tam radky byly
    if(( mEdited.Count = 0) and (mCol.Count > 0)) then
    for j := 0 to mCol.Count - 1  do
    begin
      mBO := mCOl.BusinessObject[j];
      mBO.MarkForDelete;
    end;
  finally
    mEdited.FRee;
  end;

  // ulozeni zmen
  for  i := 0 to (aXML.getElementsCountInArray(aXMLPath + '.'+ aObject) - 1) do
  begin
    if((  GetRowID(aXML,aXMLPath + '.'+ aObject+'['+intToStr(i)+'].ID') <> '') and not ( osNEw in aBO.state ))  then
    begin
      for j := 0 to mCol.Count - 1  do
      if not mCOl.IsNull(j)  then
      begin
        mBO := mCOl.BusinessObject[j];
        if aXML.GetElementAsString(aXMLPath + '.'+ aObject+'['+intToStr(i)+'].ID') = mBO.OID then
           SetDataObjectOwned( aXML,aErrorXML,mBO ,aXMLPath + '.'+ aObject+'['+intToStr(i)+']', aObject)
      end;
    end
    else
    begin
      mBO := mCOl.AddNewObject;
      if MBO.HasField('RowType') then
      begin
        if  aXML.GetElementsCountInArray(aXMLPath + '.'+ aObject+'['+intToStr(i)+'].RowType')  > 0 then
          mBO.SetFieldValueAsInteger('RowType', aXML.GetElementAsInteger(aXMLPath + '.'+ aObject+'['+intToStr(i)+'].RowType'))
        else
        begin
          if  aXML.GetElementsCountInArray(aXMLPath + '.'+ aObject+'['+intToStr(i)+'].Storecard_ID')  > 0 then
            mBO.SetFieldValueAsInteger('RowType',3)
          else
          begin
            mBO.SetFieldValueAsInteger('RowType',2);
            if mBO.HAsField('VATRAte_ID') then  // pridal TOUR 20151125 pro obecnost a neprepisovani obecnych prefilu
              if NxIsEmptyOID(mBO.GetFieldValueAsString('VATRate_ID')) then
                mBO.SetFieldValueAsString('VATRate_ID','00000X0000');
          end;
        end;
      end;
      mBO.Prefill;
      SetDataObjectOwned(aXML,aErrorXML,mBO ,aXMLPath + '.'+ aObject+'['+intToStr(i)+']', aObject);
    end;
  end;

end;



begin
end.
