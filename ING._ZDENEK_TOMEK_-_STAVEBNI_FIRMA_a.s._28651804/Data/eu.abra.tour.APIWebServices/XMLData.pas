uses 'eu.abra.tour.APIWebServices.Const',
     'eu.abra.tour.APIWebServices.Lib',
     'eu.abra.tour.APIWebServices.XMLLogon';


procedure GetDataList(
   aOS :TNxCustomObjectSpace;
   aXML,aErrorXML , aRequestXML:TNxScriptingXMLWrapper;
   aXMLPath, aObject, aAction, aParentID : string);
var mDataFields : TMemoryDataset;
    mBO: TNxCustomBusinessObject;
    mHaveAcces : boolean;
    mOLE, mQuery, mCond, mDataSet : Variant;
    mFields :TStringList;
    mFieldCount,i,j, mLimit : integer;
    mListModuleID,mPartXMLPath : string;
    mFieldsList,mFilterList, mFieldNameList, mFieldTypeList : TStringList;
    mValueString : string;
    mValueFloat : extended;
    mValueInteger, mFrom, mCount : integer;
    mValueBoolean : boolean;
    mValueDateTime : TDateTime;
    mXMLSQLFilter, mSQLFilter : string;
    mIsBlank : boolean;
begin
  mIsBlank := false;
  mListModuleID := GetFirstSQLResult(format(cSQLModuleListID,[Class_WebServiceModuleBusinessObject,aObject]), aOS,'');
  if (not NxIsEmptyOID(mListModuleID)) then
  begin
    mBO := aOS.CreateObject(Class_WebServiceModuleBusinessObject);
    try
      mBO.Load(mListModuleID, nil);
      try
        try

          if aRequestXML.GetElementsCountInArray('limit') > 0 then
              mLimit := aRequestXML.GetElementAsInteger('limit')
          else mLimit := cRowCount;

          if(( aRequestXML.GetElementsCountInArray('from') > 0) and (aParentID = '')) then
              mFrom := aRequestXML.GetElementAsInteger('from')
          else mFrom := 0;

          mFieldsList := TStringList.Create();
          mFieldNameList := TStringList.Create();
          mFieldTypeList  := TStringList.Create();
          mFilterList := TStringList.Create;
          try


            mFieldCount :=  GetDataFieldsAsList(aOS, mFieldsList, mFieldNameList, mFieldTypeList, aObject, aAction, '','',0, false);

            if mBO.GetFieldValueAsString('X_FieldCLSID') <> '' then
            begin
              mOLE :=  NxCreateContext(aOS).GetAbraOLEApplication();
              mQuery := mOLE.CreateCustomCommand(mBO.GetFieldValueAsString('X_FieldCLSID'));
              // pridano 20131219 na odstraneni podminky hidden a vyhlaseni exception pokud podminka neexistuje
              if mBO.GetFieldValueAsBoolean('X_FieldForList') then
              begin
                mCond := mQuery.FindConstraint('Hidden');
                if not VarIsNull(mCond) then
                try
                  mCond.UsedKind := 1;
                  mCond.Value := QuotedStr('N');
                except
                  mCond := null;
                end;
              end;

              if (aParentID <> '') then
              begin
                mCond := mQuery.ConstraintByID('Parent');
                mCond.USedKind := 1;
                mCond.Value := QuotedStr( aParentID);
              End
              else
              begin
                mSQLFilter := mBO.GetFieldValueAsString('X_FieldSQLCondition');

                if aRequestXML.GetElementsCountInArray('filters') > 0 then
                  if aRequestXML.GetElementsCountInArray('filters.filter-and') > 0 then
                  for i := 0 to aRequestXML.GetElementsCountInArray('filters.filter-and') - 1 do
                    if aRequestXML.GetElementsCountInArray('filters.filter-and.filter') > 0 then
                    for j := 0 to aRequestXML.GetElementsCountInArray('filters.filter-and.filter') - 1 do
                    begin
                      mPartXMLPath := 'filters.filter-and.filter['+inttostr(j)+']';
                      if aRequestXML.GetElementAsString(mPartXMLPath + '.value') <> '' then
                      begin
                        mCond := mQuery.FindConstraint(aRequestXML.GetElementAsString(mPartXMLPath + '.name'));
                        if not VarIsNull(mCond) then
                        try
                          if aRequestXML.GetElementAsString(mPartXMLPath + '.name') = 'ConfirmationState' then
                          begin
                            mCond.UsedKind := 5;
                            mCond.Value := (aRequestXML.GetElementAsString(mPartXMLPath + '.value'));
                          end
                          else
                          if uppercase(aRequestXML.GetElementAsString(mPartXMLPath + '.name')) = 'DUEDATE' then
                          begin
                            mCond.UsedKind := 1;
                            mCond.Value := Round( CfxDate.StrToDateEx(aRequestXML.GetElementAsString(mPartXMLPath + '.value'),'YYYY-MM-DD','-') );
                          end
                          else
                          begin
                            mCond.UsedKind := 1;
                            mCond.Value := QuotedStr(aRequestXML.GetElementAsString(mPartXMLPath + '.value'));
                          end;
                        except
                          mCond := null;
                        end;
                      end;
                    end;


                if mFilterList.Count > 0 then
                  for i := 0 to mFilterList.Count  - 1 do
                  begin
                    if mSQLFilter <> '' then mSQLFilter :=  mSQLFilter + ' and (' + mFilterList[i] + ')'
                    else mSQLFilter := '(' + mFilterList[i] + ')';
                  end;
                if (mSQLFilter <> '') then
                begin
                  mCond := mQuery.ConstraintByID('UserDynSQLCondition');
                  mCond.USedKind := 1;
                  mCond.ValueBag := 'DYNUSERSQL = ('+mSQLFilter+')'  ;
                end;
                if aRequestXML.getElementsCountInArray('search')  <> 0 then
                begin

                  if uppercase(aRequestXML.GetElementAsString('search')) <> 'NULL'  then
                  begin
                    if (aRequestXML.GetElementAsString('search') <> '')  then
                    begin
                      mCond := mQuery.ConstraintByID('Search');
                      if not VarIsNull(mCond) then
                      try
                        mCond.UsedKind := 1;
                        mSQLFilter := aRequestXML.GetElementAsString('search');
                        if NxLeft(mSQLFilter,1)  <> '*' then mSQLFilter := '*'+ mSQLFilter;
                        if NxRight(mSQLFilter,1) <> '*' then mSQLFilter := mSQLFilter + '*';
                        mCond.Value := QuotedStr( mSQLFilter);
                      except
                        mCond := null;
                      end;
                    end;
                  end
                  else
                    mIsBlank := true;
                end;
              end;

              mDataSet := mQuery.RowSetByName('MAIN');
              mDataSet.Used := true;

              mDataSet.USedFields := mFieldsList.Text;
              // ORDER BY
              if aRequestXML.GetElementsCountInArray('orderby') > 0 then
                if aRequestXML.GetElementsCountInArray('orderby.order') > 0 then
                for i := 0 to aRequestXML.GetElementsCountInArray('orderby.order') - 1 do
                begin
                  mCond := mQuery.FindOrder(aRequestXML.GetElementAsString('orderby.order['+inttostr(i)+'].col'));
                  try

                    if (aRequestXML.GetElementAsString('orderby.order['+inttostr(i)+'].dir') = 'desc') then
                      mCond.USedKind := 2
                    else
                      mCond.USedKind := 1;
                  except
                    mCond := null;
                  //  ErrorPost(aErrorXML,99,'Chyba řazení výpisu '+aObject+ ' pro sloupec'+ mRequestXML.GetElementAsString('orderby.order['+inttostr(i)+'].col'), 'eu.abra.tour.UserWebServices.XMLData.GetDataList.OrderBy');
                  end;

                end
              else
              begin
                if mBO.GEtFieldValueAsString('X_FieldSQLJoin') <> '' then
                begin
                  mCond := mQuery.FindOrder(mBO.GEtFieldValueAsString('X_FieldSQLJoin'));
                  try
                    mCond.UsedKind := NxIif( mBO.GetFieldValueAsBoolean('X_FieldForAddOnly'),1,2);
                  Except
                    mCond := null;
                  end;
                end;
              end;


              i := 0;
              mCount := 0 ;
              if not mIsBlank then
              begin
                mQuery.Execute;
                while (not mDataset.Eof)   do
                begin
                  if ((mCount >= mFrom) and (mCount < mLimit + mFrom)) then
                  begin

                    mPartXMLPath := aXMLPath + '.' +  aObject;
                    aXML.AddElement(mPArtXMLPath);
                    mPartXMLPath := mPartXMLPath + '['+ inttostr(i) + ']';

                    for j := 0 to mFieldCount - 1 do
                    begin
                      case mFieldTypeList[j] of
                      'dtXMLElement' :
                        begin
                          if  (VarToStr( mDataSet.Data.ValueByName(mFieldsList[j]))  = '') then
                            aXML.addElement(mPArtXMLPath + '.' + mFieldNameList[j])
                          else
                            aXML.AddXMLEncodedElement( mPArtXMLPAth + '.' +mFieldNameList[j],
                              Tencoding.Unicode.GetBytes(VarToStr( mDataSet.Data.ValueByName(mFieldsList[j]))));

                        end;
                      'dtString', 'dtNote','dtStringUTF', 'dtNoteUTF','dtStringHidden':
                        begin
                          mValueString := VarToStr(mDataSet.Data.ValueByName(mFieldsList[j]));
                          if Length(mValueString) > 0 then
                            aXML.SetElementAsString( mPArtXMLPAth + '.' + mFieldNameList[j], mValueString );
                        end;
                      'dtFloat' :
                        begin
                          mValueFloat := StrToFloat( VarToStr(  mDataSet.Data.ValueByName(mFieldsList[j])));
                          aXML.SetElementAsFloat( mPArtXMLPAth + '.' + mFieldNameList[j], mValueFloat );
                        end;
                      'dtInteger', 'dtIntegerReference' :
                       begin
                           mValueInteger := StrToInt( VarToStr( mDataSet.Data.ValueByName(mFieldsList[j])));
                         aXML.SetElementAsInteger( mPArtXMLPAth + '.' + mFieldNameList[j], mValueInteger );
                        end;
                       'dtBoolean','dtBooleanHidden' :
                        begin
                          mValueBoolean := ((VarToStr( mDataSet.Data.ValueByName(mFieldsList[j]))) = 'A') ;
                          aXML.SetElementAsBoolean( mPArtXMLPAth + '.' +mFieldNameList[j], mValueBoolean );
                        end;
                      'dtDateTime', 'dtTime','dtDate' :
                       begin
                          mValueDateTime :=  (VarToDateTime( mDataSet.Data.ValueByName(mFieldsList[j])));
                           if mValueDateTime >  EncodeDate(1905,1,1) then
                            aXML.SetElementAsDateTime( mPArtXMLPAth + '.' +mFieldNameList[j], mValueDateTime );
                        end;
                      end;
                    end;
                    i := i + 1 ;
                  end;
                  mCount := mCount + 1;
                  mDataSet.Next;
                end;
              end;
            end
            else
            begin
              mDataSet :=  mOLE.SQLSelectAsRowset(Format(mBO.GetFieldValueAsString('X_FieldFormSpec'),[aParentID]));
               // TODO - dodelat tvorbu SQL pres ole idealne, aby to melo stejnou strukturu
            end;
            if aParentID = '' then
            begin
              aXML.SetElementAsInteger('header.from',mFrom);
              aXML.SetElementAsInteger('header.to', mFrom + i -1);
              aXML.SetElementAsInteger('header.total',mCount);
            end;
          except
            ErrorPost(aErrorXML,99,ExceptionClassName + ' - '+ EXceptionMessage, 'eu.abra.tour.UserWebServices.XMLData.GetDataList');
          end;
        finally
          if (mDataFields <> nil) then mDataFields.Free;
          if (mFieldsList <> nil) then mFieldsList.Free;
          if (mFieldNameList <> nil) then mFieldNameList.Free;
          if (mFieldTypeList <> nil) then mFieldTypeList.Free;
          if (mFilterList <> nil) then mFilterList.Free;
        end;


      finally

      end;
    finally
      if (mBO<> nil) then mBO.Free;
    end;
  end
  else
    ErrorPost(aErrorXML,10,'Object ''' + aObject + ''' nema pro akci '+aAction+' sestavenu definici v agendě Popis webových služeb.', 'eu.abra.tour.UserWebServices.XMLData.GetDataList');
end;

procedure  SetDataObjectPrefill(
    aRequest, aErrorXML :TNxScriptingXMLWrapper;
    aBO:TNxCustomBusinessObject;
    aXMLPath, aObject : string);
var mXML : TNxScriptingXMLWrapper;
    mDataFields : TMemoryDataset;
begin
    if aRequest.getElementsCountInArray('data') = 1 then
    if aRequest.getElementsCountInArray(aXMLPath) = 1 then
    begin
      if ((aRequest.getElementsCountInArray(aXMLPath+'.SourceObject' ) = 1)  and (aBO.HasField('X_SourceObject'))) then
        aBO.SetFieldValueAsString('X_SourceObject', aRequest.getElementAsString(aXMLPath+'.SourceObject'));
      if ((aRequest.getElementsCountInArray(aXMLPath+'.Source' ) = 1)  and (aBO.HasField('X_Source'))) then
        aBO.SetFieldValueAsString('X_Source', aRequest.getElementAsString(aXMLPath+'.Source'));
    end;
end;




procedure GetDataObject(
   aOS :TNxCustomObjectSpace;
   aXML,aErrorXML,aRequestXML:TNxScriptingXMLWrapper;
   aXMLPath, aObject, aAction, aID : string;
   i : integer;
   aISReference,aHaveAcces :boolean;
   aBO: TNxCustomBusinessObject;
   );

var mDataFields : TMemoryDataset;
    mBO,mBORow: TNxCustomBusinessObject;
    mColl : TNxCustomBusinessMonikerCollection;
    mValueString : string;
    mValueFloat : extended;
    mValueInteger : integer;
    mValueBoolean : boolean;
    mValueDateTime : TDateTime;
    mPartXMLPath, mAppendedXMLPath : string;

    j,k,l : integer;
begin

  try
    try
      mDataFields := GetDataFields(aOS, aObject, aAction,aISReference);
      if not mDataFields.Eof then
      begin
        mDataFields.First;
        if (aBO <> nil) then
        begin
          mBO := aBO;
           if aID = '0000000000' then mBO.Prefill;
        end
        else
        begin
          mBO := aOS.CreateObject(mDataFields.FieldByName('FIELDCLSID').AsString);
          if aID = '0000000000' then
          begin
            mBO.New;
            mBO.Prefill;
          end
          else
          try
            mBO.Load(aID,nil);
          except
            mBO.New;
            mBO.PRefill;
            aID := '0000000000';
          end;
          // 20150727 predvyplneni objektu podle predanych hodnot source a sourceobjekt pro predani informaci z nadrizeneho zaznamu
          if aID = '0000000000' then
            SetDataObjectPrefill(aRequestXML, aErrorXML, mBO, 'data.'+aObject, aObject );

        end;
        if (not aISReference ) then
        begin
          mPartXMLPath := aXMLPath + '.' +  mDataFields.FieldByName('FIELDCLASS').AsString;
          aXML.AddElement(mPArtXMLPath);
          mPartXMLPath := mPartXMLPath + '['+ inttostr(i) + ']';
        end
        else
          mPartXMLPath := aXMLPath;

        while not mDataFields.Eof do
        begin
          case GetFieldType(mDataFields.FieldByName('FIELDTYPE').AsInteger) of
            'dtXMLElement' :
                begin
                  mValueString :=  NxEvalObjectExprAsStringDef(mBO,mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,'');
                  if Length(mValueString) > 0 then
                  aXML.AddXMLEncodedElement( mPArtXMLPAth + '.' +mDataFields.FieldByName('FIELDNAME').AsString, TEncoding.Unicode.GetBytes( mValueString ));
                end;
            'dtString', 'dtNote','dtStringUTF', 'dtNoteUTF', 'dtStringHidden' :
                begin
                  if (( mDataFields.FieldByName('FIELDNAME').AsString = 'ID') and( aID = '0000000000')) then
                  begin
                    aXML.SetElementAsString( mPArtXMLPAth + '.' +mDataFields.FieldByName('FIELDNAME').AsString, '');
                  end
                  else
                  begin
                    mValueString := ( NxEvalObjectExprAsStringDef(mBO,mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,cErrorField));

                    if (( aID = '0000000000') and (mDataFields.FieldByName('FIELDCONDITION').AsString <> '')) then
                      mValueString := ( NxEvalObjectExprAsStringDef(mBO,mDataFields.FieldByName('FIELDCONDITION').AsString,cErrorField));

                    if Length(mValueString) > 0 then
                      aXML.SetElementAsString( mPArtXMLPAth + '.' +mDataFields.FieldByName('FIELDNAME').AsString, mValueString )
                  end;
                end;
            'dtFloat' :
                begin
                  mValueFloat := NxEvalObjectExprAsFloat(mBO,mDataFields.FieldByName('FIELDOBJECTVALUE').AsString);

                  if (( aID = '0000000000') and (mDataFields.FieldByName('FIELDCONDITION').AsString <> '')) then
                    mValueFloat := NxEvalObjectExprAsFloat(mBO,mDataFields.FieldByName('FIELDCONDITION').AsString);

                  aXML.SetElementAsFloat( mPArtXMLPAth + '.' +mDataFields.FieldByName('FIELDNAME').AsString, mValueFloat );

                end;
            'dtInteger', 'dtIntegerReference' :
                begin
                  mValueInteger := NxEvalObjectExprAsInteger(mBO,mDataFields.FieldByName('FIELDOBJECTVALUE').AsString);

                  if (( aID = '0000000000') and (mDataFields.FieldByName('FIELDCONDITION').AsString <> '')) then
                    mValueInteger := NxEvalObjectExprAsInteger(mBO,mDataFields.FieldByName('FIELDCONDITION').AsString);

                  aXML.SetElementAsInteger( mPArtXMLPAth + '.' +mDataFields.FieldByName('FIELDNAME').AsString, mValueInteger );
                end;
            'dtBoolean','dtBooleanHidden' :
                begin
                  mValueBoolean := NxEvalObjectExprAsBoolean(mBO,mDataFields.FieldByName('FIELDOBJECTVALUE').AsString);

                  if (( aID = '0000000000') and (mDataFields.FieldByName('FIELDCONDITION').AsString <> '')) then
                    mValueBoolean := NxEvalObjectExprAsBoolean(mBO,mDataFields.FieldByName('FIELDCONDITION').AsString);

                  aXML.SetElementAsBoolean( mPArtXMLPAth + '.' +mDataFields.FieldByName('FIELDNAME').AsString, mValueBoolean );
                end;
            'dtDateTime', 'dtTime','dtDate' :
                begin
                  mValueDateTime := NxEvalObjectExprAsDateTime(mBO,mDataFields.FieldByName('FIELDOBJECTVALUE').AsString);

                  if (( aID = '0000000000') and (mDataFields.FieldByName('FIELDCONDITION').AsString <> '')) then
                    mValueDateTime := NxEvalObjectExprAsDateTime(mBO,mDataFields.FieldByName('FIELDCONDITION').AsString);

                  if mValueDateTime >  EncodeDate(1905,1,1) then
                    aXML.SetElementAsDateTime( mPArtXMLPAth + '.' +mDataFields.FieldByName('FIELDNAME').AsString, mValueDateTime );
                end;
            'dtList' :
                begin
                  aXML.AddElement(mPartXMLPath + '.' +mDataFields.FieldByName('FIELDNAME').AsString);
                  {todo polozky dokladu}
                end;
            'dtStringReference' :
                begin

                    begin
                      aXML.AddElement(mPartXMLPath + '.' +mDataFields.FieldByName('FIELDNAME').AsString);
                      mValueString := NxEvalObjectExprAsStringDef(mBO,mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,'');
                      if (( aID = '0000000000') and (mDataFields.FieldByName('FIELDCONDITION').AsString <> '')) then
                        mValueString := ( NxEvalObjectExprAsStringDef(mBO,mDataFields.FieldByName('FIELDCONDITION').AsString,cErrorField));


                      if (
                          ( mDataFields.FieldByName('FIELDREFERENCE').AsString <> '' ) and
                          ( not NxIsEmptyOID(mValueString))
                         )
                      then
                      begin
                         if (( aID = '0000000000') and (mDataFields.FieldByName('FIELDCONDITION').AsString <> '')) then
                            mBO.SetFieldValueAsString(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,  mValueString);

                         { 20150727 pokus kvuli provozovnam, kde DisplayName neni zrovna idealni. }
                         if mDataFields.FieldByName('FIELDREFERENCE').AsString = 'TNxFirmOffice' then
                           GetDataObject(aOS, aXML, aErrorXML, aRequestXML,
                             mPartXMLPath + '.' +mDataFields.FieldByName('FIELDNAME').AsString,
                             mDataFields.FieldByName('FIELDREFERENCE').AsString, aAction,
                             NXEvalObjectExprAsString(mBO,mDataFields.FieldByName('FIELDOBJECTVALUE').AsString),0,true,true, nil)
                         else
                         begin
                           aXML.SetElementAsString(mPartXMLPath + '.' +mDataFields.FieldByName('FIELDNAME').AsString+'.ID',
                                                   NxEvalObjectExprAsStringDef(mBO,mDataFields.FieldByName('FIELDOBJECTVALUE').AsString+'.ID',''));
                           aXML.SetElementAsString(mPartXMLPath + '.' +mDataFields.FieldByName('FIELDNAME').AsString+'.DisplayName',
                                                   NxEvalObjectExprAsStringDef(mBO,mDataFields.FieldByName('FIELDOBJECTVALUE').AsString+'.DisplayName',''));
                         end;


                      end;
                    end;

                end;
            'dtOwnedReference','dtSearchReference', 'dtUserReference' :
                begin
                  aXML.AddElement(mPartXMLPath + '.' +mDataFields.FieldByName('FIELDNAME').AsString);


                  if (mDataFields.FieldByName('FIELDREFERENCE').AsString <> '' )  then
                  begin
                    if (( aID = '0000000000') and (mDataFields.FieldByName('FIELDCONDITION').AsString <> '')) then
                       mBO.SetFieldValueAsString(mDataFields.FieldByName('FIELDOBJECTVALUE').AsString,
                                                 NXEvalObjectExprAsString(mBO,mDataFields.FieldByName('FIELDCONDITION').AsString));


                    GetDataObject(aOS, aXML, aErrorXML, aRequestXML,
                          mPartXMLPath + '.' +mDataFields.FieldByName('FIELDNAME').AsString,
                          mDataFields.FieldByName('FIELDREFERENCE').AsString, aAction,
                          NXEvalObjectExprAsString(mBO,mDataFields.FieldByName('FIELDOBJECTVALUE').AsString),0,true,true, nil);
                  end;
                end;
            'dtOwnedCollection' :
                begin
                  aXML.AddElement(mPartXMLPath + '.' +mDataFields.FieldByName('FIELDNAME').AsString);
                  mColl := mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode(mDataFields.FieldByName('FIELDNAME').AsString));
                  j := 0;
                  if mColl.Count > 0 then
                  begin

                    for j := 0 to mColl.Count - 1 do
                    begin
                      GetDataObject(aOS, aXML, aErrorXML, aRequestXML,
                      mPartXMLPath + '.' +mDataFields.FieldByName('FIELDNAME').AsString,
                      mDataFields.FieldByName('FIELDREFERENCE').AsString,'list',
                      mColl.BusinessObject[j].OID,j, false, true,mColl.BusinessObject[j] );
                    end;
                  end
                  else
                  begin
                    GetDataObject(aOS, aXML, aErrorXML, aRequestXML,
                    mPartXMLPath + '.' +mDataFields.FieldByName('FIELDNAME').AsString,
                    mDataFields.FieldByName('FIELDREFERENCE').AsString,'list',
                   '0000000000',j, false, true , mColl.AddNewObject);
                  end;
                end;
            'dtFileBlob' :
               begin
                  aXML.AddElement(mPartXMLPath + '.' +mDataFields.FieldByName('FIELDNAME').AsString);
               end;
            'dtCollection', 'dtUserCollection' :
             begin
                  aXML.AddElement(mPartXMLPath + '.' +mDataFields.FieldByName('FIELDNAME').AsString);
                  if (mDataFields.FieldByName('FieldListCollection').AsString <> '' )  then
                  begin
                     GetDataList(aOS,aXML,aErrorXML,ARequestXML,
                                 mPartXMLPath + '.' +mDataFields.FieldByName('FIELDNAME').AsString,
                                 mDataFields.FieldByName('FieldListCollection').AsString,
                                 'list',mBO.OID);

                     mAppendedXMLPath := mPArtXMLPath + '.'+
                                           mDataFields.FieldByName('FIELDNAME').AsString + '.' +
                                           mDataFields.FieldByName('FieldListCollection').AsString;

                     k := aXML.getElementsCountInArray(mAppendedXMLPath);
                     {pridani noveho radku}
                     if ((mDataFields.FieldByName('FieldListCollection').AsString = 'TNxPDMReceivedRow') and
                         (mDataFields.FieldByName('FieldDisplay').AsString = 'editable') and
                         ( k = 0 )
                        )
                     then
                     begin
                       aXML.AddElement(mAppendedXMLPath);
                       aXML.setElementAsInteger(mAppendedXMLPath +'['+IntToStr( k + l)+'].ID',-9990  );
                       aXML.setElementAsFloat(mAppendedXMLPath +'['+IntToStr( k + l)+'].Amount',0 );
                     end;

                  end;
                end;
          end;
          mDataFields.Next;
        end;
      end
      else
        ErrorPost(aErrorXML,10,'Object ''' + aObject + ''' nema pro akci read sestavenu definici v agendě Popis webových služeb.', 'eu.abra.tour.UserWebServices.XMLData.GetDataObject');
    except
      ErrorPost(aErrorXML,99,ExceptionClassName + ' - '+ EXceptionMessage, 'eu.abra.tour.UserWebServices.XMLData.GetDataObject');
    end;
  finally
    if (mDataFields <> nil) then mDataFields.Free;
    if (mBO <> nil) then mBO.Free;
  end;
end;


function GetDataFields (aOS:TNxCustomObjectSpace; aObject, aAction : string;aReference : boolean) :TMemoryDataset;
var mFields :TMemoryDataset;
    mSQL : string;
 {  FieldName, FieldType, FieldValue, FieldIsID, FieldSize, FieldClass }
begin
  mSQL :=getSQLForFields ( aObject, aAction,false, aReference);
  mFields := TMemoryDataset.Create(nil);
  try
    aOS.SQLSelect2(mSQL,mFields);
  finally
    result := mFields;
  end;
end;

function GetDataFieldsAsList(aOS:TNxCustomObjectSpace;
      aFieldList, aNameList, aTypeList : TStringList;

      aObject, aAction, aTable, aReference, : string;
      i: integer;
     aISReference : Boolean;
      )  : integer;
var mDataFields : TMemoryDataset;
begin
  try
    mDataFields := GetDataFields(aOS, aObject, aAction,aISReference);
    if not mDataFields.Eof then
    begin
      mDataFields.First;
      while not mDataFields.Eof do
      begin
        case GetFieldType(mDataFields.FieldByName('FIELDTYPE').AsInteger) of
             'dtStringReference' ,
             'dtOwnedReference', 'dtSearchReference' :
                 i :=  GetDataFieldsAsList(aOS, aFieldList,aNameList, aTypeList,
                          mDataFields.FieldByName('FIELDREFERENCE').AsString,
                          aAction,
                          mDataFields.FieldByName('FIELDSQLTABLE').AsString,
                          mDataFields.FieldByName('FIELDNAME').AsString+'.',
                          i,
                          true)
        else
        begin
          aFieldList.Add (NxSearchReplace( mDataFields.FieldByName('FIELDSQLVALUE').AsString, '{alias}.',aTable+ NxIifStr(aTable<> '','_',''), [srAll]));
          aNameList.Add( aReference + mDataFields.FieldByName('FIELDNAME').AsString);
          aTypeList.Add( GetFieldType(mDataFields.FieldByName('FIELDTYPE').AsInteger));

          i := i + 1 ;
        end;
        end;
        mDataFields.Next;
      end;
    end;
  finally
    mDataFields.FRee;
    result := i;
  end;
end;




begin
end.
