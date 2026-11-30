uses 'eu.abra.tour.APIWebServices.Const',
     'eu.abra.tour.APIWebServices.Lib' ;




procedure XMLHeaderDescription (aOS:TNxCustomObjectSpace; aXML, aErrorXML :TNxScriptingXMLWrapper;  aXMLPath, aObject, aAction : string);
begin
{zalozeni rootu - maji pokazde jinak }
  case aAction of
    'filter' :
       begin
         aXMLPath := aXMLPath +'data.form';
         aXML.AddElement(aXMLPath);
         XMLDescription (aOS, aXML,aErrorXML, aXMLPath, aObject,aAction,'','',0, true);
       end;
    'form', 'massform','add' :
       begin
         aXMLPath := aXMLPath +'data.form';
         aXML.AddElement(aXMLPath);
         XMLDescription (aOS, aXML,aErrorXML, aXMLPath, aObject, aAction,'','',0,true);
       end;

    'list' :
       begin
         aXMLPath := aXMLPath +'data.fields';
         aXML.AddElement(aXMLPath);
         XMLDescription (aOS, aXML,aErrorXML, aXMLPath, aObject, aAction,'','',0,true);
       end;

    'object' :
       begin
         aXMLPath := aXMLPath +'data.object';
         aXML.SetElementAsString(aXMLPath+'.name',aObject);
         aXMLPath := aXMLPath +'.fields';
         aXML.AddElement(aXMLPath);
         XMLDescription (aOS, aXML,aErrorXML, aXMLPath, aObject, aAction,'','',0,true);
       end;
  end;


end;

function GetPositionPath(aRow, aCol, aSect : integer):string;
begin
  result := '.rows.row['+inttostr(aRow)+'].columns.column['+inttostr(aCol)+'].sections.section['+inttostr(aSect)+']';
end;

function XMLDescription (aOS :TNxCustomObjectSpace;
  aXML, aErrorXML :TNxScriptingXMLWrapper;
  aXMLPath, aObject, aAction, aReference, aReferenceDisplay : string;
  i: integer;
  aLocation :boolean):integer;

var mData :TMemoryDataset;
    j,k: integer;
    mSQL, mpartXMLPath, mPositionPath : string;
    mReference, mList, mValue : string;
    mRow,mRowI, mOldRow, mCol,mColI, mOldCol, mSect,mSectI, mOldSect : integer;
    mLister : TStringList;
    mObject, mFieldDisplay : string;
begin
   mObject := NxRight(aObject, NxAtR('.',aObject)-1);
   mReference := '';
   if mObject = '' then mObject := aObject;
   mSQL :=getSQLForFields ( mObject, aAction,true, (aReference <> ''));
   mData := TMemoryDataset.Create(nil);
   try
     Try
        aOS.SQLSelect2(mSQL,mData);
        If not mData.Eof then
        begin
          mData.First;
          mOldRow := -99;
          mRow := -1;
          if ( aReference = '') then i:= 0;

          mPositionPath := '';
          while not mData.Eof do
          begin
            mFieldDisplay :=  mData.FieldByName('FIELDDISPLAY').AsString;
            if (( aAction = 'add')  and (mFieldDisplay = 'readonly') )then mFieldDisplay := 'editable';
            if ((
                 (aAction = 'form' ) or
                 (aAction = 'massform' ) or
                 (aAction = 'add' ) or
                 (aAction = 'filter' )
                ) and
                ( aReference = '') and
                (aLocation = true)
               )
            then
            begin
              if (mData.FieldByName('RowPosition').AsInteger <> mOldRow) then
              begin
                mRow := mRow + 1;
                mOldRow := mData.FieldByName('RowPosition').AsInteger ;
                mOldCol := -99;
                mCol := -1;
                mSect := -1;
                aXML.AddElement(aXMLPath+'.rows.row')
              end;
              if (mData.FieldByName('ColPosition').AsInteger <> mOldCol) then
              begin
                mCol := mCol + 1;
                mOldCol := mData.FieldByName('ColPosition').AsInteger;
                mSect := -1;
                mOldSect := -99;
                aXML.AddElement(aXMLPath+'.rows.row['+inttostr(mRow)+'].columns.column');
              end;
              if (mData.FieldByName('SectPosition').AsInteger <> mOldSect) then
              begin
                mSect := mSect + 1;
                i:= 0;
                mOldSect := mData.FieldByName('SectPosition').AsInteger;
                aXML.AddElement(aXMLPath+'.rows.row['+inttostr(mRow)+'].columns.column['+inttostr(mCol)+'].sections.section');
                mPositionPath := GetPositionPath(mRow, mCol, mSect);
                SetElementAsString(aXML,mData, aXMLPath + mPositionPath + '.caption','SECTIONCAPTION');
              end;
              mPositionPath := GetPositionPath(mRow, mCol, mSect)+'.fields';
            end;

            j:=0;
            if (( mData.FindField('FIELDREFERENCE')<>nil ) and (aAction <> 'object')  and (aAction <> 'filter') ) then
            begin

              if ( mData.FieldByName('FIELDREFERENCE').AsString <> '')  then
                mReference := mData.FieldByName('FIELDREFERENCE').AsString  ;
            end
            else mReference := '';

            if (( mReference <> '') and
                ( mReference <> aObject) and
                (
                 ( mData.FieldByName('FIELDTYPE').AsInteger  = 14) or
                 ( mData.FieldByName('FIELDTYPE').AsInteger  = 17) or
                 (
                  ( aAction = 'list') and
                  (
                   ( mData.FieldByName('FIELDTYPE').AsInteger  <> 13) or
                   ( mData.FieldByName('FIELDTYPE').AsInteger  <> 15) or
                   ( mData.FieldByName('FIELDTYPE').AsInteger  <> 16)
                  )
                 )
                )

               )
            then
            begin
              if  (aReference <> '' )  then
                i:= XMLDescription (aOS,aXML,aErrorXML,aXMLPath + mPositionPath , mReference,
                    aAction,  aReference + '.'+mData.FieldByname('FIELDNAME').AsString,
                    mFieldDisplay,
                    i,true)
              else
                i:= XMLDescription (aOS,aXML,aErrorXML,aXMLPath + mPositionPath , mReference,
                    aAction,mData.FieldByname('FIELDNAME').AsString,
                    mFieldDisplay,
                    i,true) ;

            end
            else
            begin
              if  not((aAction = 'list' ) and (mData.FieldByName('ListNoShow').AsString = 'A')) then
              begin
                aXML.AddElement(aXMLPath+mPositionPath+'.field');
                mPartXMLPath := aXMLPath +mPositionPath + '.field['+IntToStr(i)+']';
                aXML.setElementAsString(mPartXMLPath+ '.name',
                          NxIifStr(NxAt('.',aObject)  <> 0, NxLeft(aObject, NxAt('.',aObject)),'')+
                          NxIIFstr(aReference<>'',aReference+'.','')+
                          mData.FieldByname('FIELDNAME').AsString );

                case aAction of
                 'form', 'filter', 'massform','add' :
                     begin
                      case mData.FieldByName('FIELDTYPE').AsInteger of
                        17: aXML.SetElementAsString(mPartXMLPath+ '.type',getFieldType(14));
                        19,20: aXML.SetElementAsString(mPartXMLPath+ '.type','dtActionButton');
                        21: aXML.SetElementAsString(mPartXMLPath+ '.type','dtBoolean');
                        22: begin
                              aXML.SetElementAsString(mPartXMLPath+ '.type',getFieldType(0));
                              aXML.SetElementAsString(mPartXMLPath+ '.encoding','utf-8');
                            end;

                        23:begin
                              aXML.SetElementAsString(mPartXMLPath+ '.type',getFieldType(4));
                              aXML.SetElementAsString(mPartXMLPath+ '.encoding','utf-8');
                           end;
                        24: aXML.SetElementAsString(mPartXMLPath+ '.type','dtString');
                      else
                        aXML.SetElementAsString(mPartXMLPath+ '.type',
                          getFieldType(mData.FieldByName('FIELDTYPE').AsInteger));
                      end;


                      SetElementAsString(aXML,mData, mPartXMLPath+ '.caption','FIELDCAPTION');
                      if  (( aReferenceDisplay <> 'editable') and ( aReferenceDisplay <> '')) then
                        aXML.SetElementAsString(mPartXMLPath+ '.display',aReferenceDisplay)
                      else
                        aXML.SetElementAsString(mPartXMLPath+ '.display',mFieldDisplay);

                      if mData.FieldByName('FIELDSPEC').AsString<> '' then
                        aXML.SetElementAsString( mPartXMLPath+ '.control',mData.FieldByName('FIELDSPEC').AsString);

                      if mData.FieldByName('FIELDFORMWIDTH').AsInteger > 0 then
                        aXML.setElementAsString(mPartXMLPath+ '.style.width',mData.FieldByName('FIELDFORMWIDTH').AsString + '%')
                      else
                        if ( mData.FieldByName('FIELDLISTWIDTH').AsInteger > 0) then
                          aXML.setElementAsString(mPartXMLPath+ '.style.width', mData.FieldByName('FIELDLISTWIDTH').AsString + '%');

                      if ((mData.FieldByName('FIELDSIZE').AsInteger > 0) and ( mData.FieldByName('FIELDTYPE').AsInteger  = 4)) then
                        aXML.setElementAsString(mPartXMLPath+ '.style.height',mData.FieldByName('FIELDSIZE').AsString + 'px');
                      if ( mData.FieldByName('FIELDTYPE').AsInteger  =19) then
                        aXML.setElementAsString(mPartXMLPath+ '.style.alignment','right');
                      if ( mData.FieldByName('FIELDTYPE').AsInteger  =20) then
                        aXML.setElementAsString(mPartXMLPath+ '.style.alignment','left');

                      if ((aReference <> '') and  ( mData.FieldByName('FIELDTYPE').AsInteger  =1)) then
                        aXML.setElementAsString(mPartXMLPath+ '.style.alignment','right');

                      if ((mData.FieldByName('FIELDTYPE').AsInteger = 21) or (mData.FieldByName('FIELDTYPE').AsInteger = 24)) then
                        aXML.setElementAsboolean(mPartXMLPath+ '.style.visible',False);

                      if (((aAction = 'form' )or ( aAction = 'add')) and (trim(mData.FieldByName('FIELDFORMCOLOR').AsString) <> '')) then
                      begin
                      //  aXML.setElementAsString(mPartXMLPath+ '.style.background-color',trim(mData.FieldByName('FIELDFORMCOLOR').AsString));
                        aXML.setElementAsString(mPartXMLPath+ '.style.border-color',trim(mData.FieldByName('FIELDFORMCOLOR').AsString));
                   end;


                      if (
                          (( mData.FieldByName('FIELDTYPE').AsInteger  = 13) or
                           ( mData.FieldByName('FIELDTYPE').AsInteger  = 15) or
                           ( mData.FieldByName('FIELDTYPE').AsInteger  = 16)
                          ) and
                         ( mReference <> '') )
                      then
                      begin
                        aXML.AddElement(mPartXMLPath+'.fields');
                        XMLDescription (aOS,aXML,aErrorXML, mPartXMLPath+ '.fields',
                          mReference,
                          aAction,'',
                          mFieldDisplay,
                          j, false);
                      end;
                      if aAction = 'filter' then
                        SetElementAsString(aXML,mData, mPartXMLPath+ '.SQLField','FieldSQLVAlue');

                    end;
                 'list' :
                    begin
                      case mData.FieldByName('FIELDTYPE').AsInteger of
                        17: aXML.SetElementAsString(mPartXMLPath+ '.type',getFieldType(14));
                        19,20: aXML.SetElementAsString(mPartXMLPath+ '.type','dtActionButton');
                        21: aXML.SetElementAsString(mPartXMLPath+ '.type','dtBoolean');
                        22: begin
                              aXML.SetElementAsString(mPartXMLPath+ '.type',getFieldType(0));
                              aXML.SetElementAsString(mPartXMLPath+ '.encoding','utf-8');
                            end;

                        23:begin
                              aXML.SetElementAsString(mPartXMLPath+ '.type',getFieldType(4));
                              aXML.SetElementAsString(mPartXMLPath+ '.encoding','utf-8');
                           end;
                        24: aXML.SetElementAsString(mPartXMLPath+ '.type','dtString');
                      else
                        aXML.SetElementAsString(mPartXMLPath+ '.type',
                          getFieldType(mData.FieldByName('FIELDTYPE').AsInteger));
                      end;

                      SetElementAsString(aXML,mData, mPartXMLPath+ '.caption','FIELDCAPTION');

                      if Trim(mData.FieldByName('FieldCondition').AsString) <> '' then
                        aXML.SetElementAsString( mPartXMLPath+ '.filter','A');

                      if mData.FieldByName('FIELDLISTWIDTH').AsInteger > 0 then
                        aXML.setElementAsString(mPartXMLPath+ '.style.width', mData.FieldByName('FIELDLISTWIDTH').AsString + '%');

                      if ((mData.FieldByName('FIELDTYPE').AsInteger = 21) or (mData.FieldByName('FIELDTYPE').AsInteger = 24)) then
                        aXML.setElementAsboolean(mPartXMLPath+ '.style.visible',False);

                      if ((aReference <> '') and (trim(mData.FieldByName('FIELDFORMCOLOR').AsString) <> '') )  then
                      begin
                        aXML.setElementAsString(mPartXMLPath+ '.style.border-color',trim(mData.FieldByName('FIELDFORMCOLOR').AsString));
                      end;

                      if Trim(mData.FieldByName('SORTFIELD').AsString) <> '' then
                        SetElementAsString(aXML,mData, mPartXMLPath+ '.sortfield','SORTFIELD');

                      if mData.FieldByName('FIELDSPEC').AsString<> '' then
                        aXML.SetElementAsString( mPartXMLPath+ '.control',mData.FieldByName('FIELDSPEC').AsString);
                    end;
                 'object':
                    begin
                      case mData.FieldByName('FIELDTYPE').AsInteger of
                        17: aXML.SetElementAsString(mPartXMLPath+ '.type',getFieldType(14));
                        19,20: aXML.SetElementAsString(mPartXMLPath+ '.type','dtActionButton');
                        21: aXML.SetElementAsString(mPartXMLPath+ '.type','dtBoolean');
                        22: begin
                              aXML.SetElementAsString(mPartXMLPath+ '.type',getFieldType(0));
                              aXML.SetElementAsString(mPartXMLPath+ '.encoding','utf-8');
                            end;

                        23:begin
                              aXML.SetElementAsString(mPartXMLPath+ '.type',getFieldType(4));
                              aXML.SetElementAsString(mPartXMLPath+ '.encoding','utf-8');
                           end;
                        24: aXML.SetElementAsString(mPartXMLPath+ '.type','dtString');
                      else
                        aXML.SetElementAsString(mPartXMLPath+ '.type',
                          getFieldType(mData.FieldByName('FIELDTYPE').AsInteger));
                      end;

                      if mData.FieldByName('FIELDISID').AsString = 'A' then
                           aXML.SetElementAsString( mPartXMLPath+ '.id','A');
                      SetElementAsFloat(aXML,mData, mPartXMLPath+ '.size','FIELDSIZE');
                      if mData.FieldByName('FIELDLISTCOLLECTION').AsString <> '' then
                        SetElementAsString(aXML,mData, mPartXMLPath+ '.list','FIELDREFERENCE')
                      else
                        if mData.FieldByName('FIELDREFERENCE').AsString <> '' then
                          SetElementAsString(aXML,mData, mPartXMLPath+ '.ref','FIELDREFERENCE');
                    end;
                end;
                i:= i + 1;
              end;
            end;
            mData.Next;
          end;
        End
        else
        begin
          if ((aAction <> 'filter') and (aAction <> 'order')) then
            ErrorPost(aErrorXML,11,'Object ''' + aObject + ''' nema pro akci '+aAction+' sestavenu definici v agendě Popis webových služeb.',
             'eu.abra.tour.UserWebServices.XMLDescription.XMLDescription');
        end
     except
        ErrorPost(aErrorXML,99,ExceptionClassName + ' - '+ EXceptionMessage,'eu.abra.tour.UserWebServices.XMLDescription.XMLDescription')
     end;
   finally
     mData.Free;
     mData := nil;
   end;
  result := i;
end;



begin
end.