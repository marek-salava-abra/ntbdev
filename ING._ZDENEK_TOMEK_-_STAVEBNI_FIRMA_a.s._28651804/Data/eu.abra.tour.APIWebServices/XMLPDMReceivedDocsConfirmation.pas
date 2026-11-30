uses 'eu.abra.tour.APIWebServices.Lib',
     'eu.abra.tour.APIWebServices.XMLData' ;



function PDMReceivedDocWebSave(
                              aOS : TNxCustomObjectSpace;
                              aErrorXML,aXML : TNxScriptingXMLWrapper;
                              aXMLPath, aCLSID : String):boolean;
var mCastkaStr, mOID : string;
    mCastka : double;
    i,j : integer;
    mBO : TNxcustomBusinessObject;
    mOLE , mOBJ : variant;
    mConfirmState : integer;
    mConfirmNotes : string;
    mEdited : TStringList;
    mSQL : string;
    mItemsNode : string;

begin
  aCLSID := Class_PDMReceivedDoc;
  mOID := aXML.GetElementAsString(aXMLPath+'.ID');
  case aXMLPath of
    'data.TNxPDMReceivedDoc'        : mItemsNode := 'TNxPDMReceivedRow';
    'data.TNxPDMReceivedDocConfirm' : mItemsNode := 'TNxPDMReceivedRow';
    'data.TNxPDMReceivedDocCheck'   : mItemsNode := 'TNxPDMReceivedCheckRow';
  else
    mItemsNode := 'TNxPDMReceivedRow';
  end;

  if WebPostRowControl(aOS, aErrorXML, aXML, aXMLPath,
                       aCLSID, mOID, NxGetActualUserID(aOS),mItemsNode)
  then
  begin

    mEdited := TStringList.Create();
    // projit vsechny idcka z edited a pokud je nejake v dokladu navic, tak jej vymazat
    try

      for  i := 0 to (aXML.getElementsCountInArray(aXMLPath + '.Items.'+mItemsNode) - 1) do
        if aXML.getElementsCountInArray(aXMLPath + '.Items.'+mItemsNode+'['+intToStr(i)+'].ID') > 0 then
          if(( aXML.GetElementAsString(aXMLPath + '.Items.'+mItemsNode+'['+intToStr(i)+'].ID') <> '')) then
            mEdited.Add( 'ID = '+ aXML.GetElementAsString(aXMLPath +'.Items.'+mItemsNode+'['+intToStr(i)+'].ID'));
      mSQL := '';
      if mEdited.Count > 0 then
      begin
        for i := 0 to mEdited.Count - 1 do
        begin
          If i <> 0 then mSQL := msql +  ' or ';
          mSQL := mSQL + mEdited[i];
        end;
        mSQL := 'delete from usr$PDMREceivedDocs2 where parent_id = '+ QuotedStr(mOID) + ' and not ('+mSQL+')';
        aOS.SQLExecute (msql)
      end;
    finally
      mEdited.FRee;
    end;

    if aXML.getElementsCountInArray( aXMLPath + '.Items.'+mItemsNode) > 0 then
    begin
     // kontrola validacnich podminek pred zahajenim ukladani
      for  i := 0 to (aXML.getElementsCountInArray(aXMLPath + '.Items.'+mItemsNode) - 1) do
      begin
        if aXML.getElementsCountInArray(aXMLPath + '.Items.'+mItemsNode+'['+intToStr(i)+'].ID') > 0 then
        begin
          if  (aXML.GetElementAsString(aXMLPath + '.Items.'+mItemsNode+'['+intToStr(i)+'].ID') <> '') then
            SetDataObjectSQLUpdate(aOS, aXML, aErrorXML,
                 aXMLPath + '.Items.'+mItemsNode+'['+intToStr(i)+']' ,
                mItemsNode)
          else
            SetDataObjectSQLInsert(aOS, aXML, aErrorXML,
                  aXMLPath + '.Items.'+mItemsNode+'['+intToStr(i)+']' ,
                 mItemsNode,mOID);
        end
        else
          SetDataObjectSQLInsert(aOS, aXML, aErrorXML,
                  aXMLPath + '.Items.'+mItemsNode+'['+intToStr(i)+']' ,
                 mItemsNode,mOID);
      end;


      // schvaleni pod aktualnim uzivatelem
      try
        mOLE := NxCreateContext(aOS).GetAbraOLEApplication();
        mConfirmState := aXML.GetElementAsInteger(aXMLPath+'.X_ApproveType');
        mConfirmNotes := aXML.GetElementAsString(aXMLPath+'.X_ApproveDescription');
        mOBJ := mOLE.CreateObject(aCLSID) ;
        case mConfirmState of
          1: mOBJ.Confirm(mOID,mConfirmNotes);// Odsouhlaseno
          2: mOBJ.Reject (mOID,mConfirmNotes);// Zamitnuto
          3: mOBJ.Return (mOID,mConfirmNotes);// Vraceno
        end;
      except
        ErrorPost(aErrorXML,260, ExceptionClassName + ' - '+ EXceptionMessage,
          'eu.abra.tour.UserWebServices.XMLPDMReceivedDocsConfirmation.PDMReceivedDocWebSave');
      end;
    end;
  end;
end;



function WebPostRowControl ( aOS : TNxCustomObjectSpace;
                              aErrorXML,aXML : TNxScriptingXMLWrapper;
                              aXMLPath, aCLSID, aOID, aUserID, aItemsNode : String):boolean;
var i : integer;
        mPartCastka,mActualUserSumAMount,mCastka : real;
        mDivisions, mPDMUserID,  mDivisionID, mDivisionCode, mSecurityUserID : string;
        mBOPDMUser, mBODivision : TNxCustomBusinessObject;
        mPartXMLPath: string;
        mActualUserSumAMountStr: string;
        mContext : TNxContext;
begin
  result := true;
  mcastka := 0;
  mBOPDMUSer := aOS.CreateObject(Class_PDMUser);
  mBODivision := aOS.CreateObject(Class_Division);
  try
    for  i := 0 to (aXML.getElementsCountInArray(aXMLPath + '.Items.'+aItemsNode) - 1) do
    try
      mPartXMLPath := aXMLPath+'.Items.'+aItemsNode+'['+inttostr(i)+']';
      mPartCastka := CFxFloat.StrToFloat(aXML.GetElementAsString(mPartXMLPath + '.Amount'),'.');
      mCastka := mCastka + mPartCastka;
      if mPartCastka <> 0 then
      begin
       if aXML.getElementsCountInArray(mPartXMLPath+'.Division_ID') > 0 then
       begin
         if NxIsEmptyOID( aXML.GetelementAsString(mPartXMLPath +'.Division_ID')) then
         begin
           ErrorPost(aErrorXML,80,'Řádek ' +inttostr(i+1)+', nemá přiřazeno středisko',
             'eu.abra.tour.UserWebServices.XMLPDMReceivedDocsConfirmation.WebPostRowControl');
           result :=false;
         end;
       end ;

       try
         mContext := NxCreateContext(aOS);
         if mContext.GetCompanyCache.OrgIdentNumber = '45247650' then
         begin
          // LHMP START
           if aXML.getElementsCountInArray(mPartXMLPath+'.ExpenseType_ID') > 0 then
           begin
             if NxIsEmptyOID( aXML.GetelementAsString(mPartXMLPath +'.ExpenseType_ID')) then
             begin
               ErrorPost(aErrorXML,80,'Řádek ' +inttostr(i+1)+', nemá přiřazenu komoditu',
                  'eu.abra.tour.UserWebServices.XMLPDMReceivedDocsConfirmation.WebPostRowControl');
               result :=false;
             end;
           end
           else
           begin
             ErrorPost(aErrorXML,80,'Řádek ' +inttostr(i+1)+', nemá přiřazenu komoditu',
               'eu.abra.tour.UserWebServices.XMLPDMReceivedDocsConfirmation.WebPostRowControl');
             result :=false;
           end;

           if aXML.getElementsCountInArray(mPartXMLPath+'.VerejnaZakazka_ID') > 0 then
           begin
             if NxIsEmptyOID( aXML.GetelementAsString(mPartXMLPath +'.VerejnaZakazka_ID')) then
             begin
               ErrorPost(aErrorXML,80,'Řádek ' +inttostr(i+1)+', nemá přiřazenu veřejnou zakázku, nebo objednávku v poli CESD / OP',
                 'eu.abra.tour.UserWebServices.XMLPDMReceivedDocsConfirmation.WebPostRowControl');
               result :=false;
             end;
           end
           else
           begin
             ErrorPost(aErrorXML,80,'Řádek ' +inttostr(i+1)+', nemá přiřazenu veřejnou zakázku, nebo objednávku v poli CESD / OP',
               'eu.abra.tour.UserWebServices.XMLPDMReceivedDocsConfirmation.WebPostRowControl');
             result :=false;
           end;

           if aXML.getElementsCountInArray(mPartXMLPath+'.Typ') > 0 then
           begin
             if ( aXML.GetelementAsInteger(mPartXMLPath +'.Typ') = 0) then
             begin
               ErrorPost(aErrorXML,80,'Řádek ' +inttostr(i+1)+', nemá přiřazenu typ činnosti',
                 'eu.abra.tour.UserWebServices.XMLPDMReceivedDocsConfirmation.WebPostRowControl');
               result :=false;
             end;
           end ;
         end;
       finally
         mContext.Free;
       end;
       // LHMP END

       if aXML.getElementsCountInArray(mPartXMLPath+'.Description') > 0 then
       begin
         if aXML.GetelementAsString(mPartXMLPath +'.Description') = '' then
         begin
           ErrorPost(aErrorXML,80,'Řádek ' +inttostr(i+1)+' nemá vyplněný popis obsahu',
             'eu.abra.tour.UserWebServices.XMLPDMReceivedDocsConfirmation.WebPostRowControl');
           result :=false;
         end;
       end
       else
       begin
         ErrorPost(aErrorXML,80,'Řádek ' +inttostr(i+1)+' nemá vyplněný popis obsahu',
           'eu.abra.tour.UserWebServices.XMLPDMReceivedDocsConfirmation.WebPostRowControl');
         result :=false;
       end;
     end;
   except
     ErrorPost(aErrorXML,99,'Řádek ' +inttostr(i+1)+ ' - '+ExceptionClassName + ' - '+ EXceptionMessage,
        'eu.abra.tour.UserWebServices.XMLPDMReceivedDocsConfirmation.WebPostRowControl');
      result :=false;
   end;
   mActualUserSumAMountStr := NxSearchReplace(GetFirstSQLResult(Format(cSQLSumAmountForUser,[aOID]), aOS),',','.',[srAll]);
   mActualUserSumAmount := NxIBStrToFloat(mActualUserSumAMountStr);

   if (abs(mActualUserSumAMount - mCastka) > 0.009) then
   begin
      ErrorPost(aErrorXML,99,'Položky dokladu musí mít celkovou částku '+FloatToStr(mActualUserSumAMount)+', nyní je '+ floatToStr(mCastka) ,
        'eu.abra.tour.UserWebServices.XMLPDMReceivedDocsConfirmation.WebPostRowControl');
      result :=false;

   end
  finally
    mBOPDMUser.Free;
    mBODivision.Free;
  end;
end;

procedure SetDataObjectSQLUpdate(
  aOS :TNxCustomObjectSpace;
   aXML,aErrorXML :TNxScriptingXMLWrapper;
   aXMLPath: string;

   aObject : string);
var mDataFields : TMemoryDataset;
    mSQL, mCastkaStr : string;
    mCastka : double;
begin
  try
    try

      mDataFields := GetDataFields(aOS, aObject, 'edit',false);
      if not mDataFields.Eof then
      begin
        mSQL := 'update USR$PDMRECEIVEDDOCS2 set LASTCHANGEUSER_ID =' + QuotedStr(NxGetActualUserID(aOS))+',';
        mDataFields.First;
        while not mDataFields.Eof do
        begin
        if aXML.getElementsCountInArray(aXMLPath + '.'+mDataFields.FieldByName('FIELDNAME').AsString ) > 0 then
        begin
           case GetFieldType(mDataFields.FieldByName('FIELDTYPE').AsInteger) of
            'dtString', 'dtNote','dtStringReference' :
                begin

                       mSQL := mSQL + copy(mDataFields.FieldByName('FieldSQLValue').AsString,9,100) +
                              ' = nullif(( NULLIF(' +
                               QuotedStr( aXML.getElementAsString(aXMLPath + '.' +
                               mDataFields.FieldByName('FIELDNAME').AsString )) +
                               ', '+ QuotedStr('0000000000')+')),'+QuotedStr('')+'), ';
                 end;
            'dtFloat' :
                begin
                         mCastkaStr:= aXML.GetElementAsString(aXMLPath+ '.'+ mDataFields.FieldByName('FIELDNAME').AsString );
                         mCastkaStr := NxiifStr((mCastkaStr = '') or (mCastkaStr = '0') , '0.00', StringReplace(mCastkaStr,',','.',[rfReplaceAll]));
                         mCastka := NxIBStrToFloat(mCastkaStr);

                         mSQL := mSQL + copy(mDataFields.FieldByName('FieldSQLValue').AsString,9,100) +' = ' +
                               NxIBFormatFloat('0.00',mCastka) + ', ';
                end;
           else
                       mSQL := mSQL + copy(mDataFields.FieldByName('FieldSQLValue').AsString,9,100) +' = ' +
                               ( aXML.getElementAsString(aXMLPath + '.' +
                               mDataFields.FieldByName('FIELDNAME').AsString )) + ', ';

           end;
           end;
          mDataFields.Next;
        end;
        if mSQL <> '' then
        begin
          mSQL := Copy(mSQL,1 , Length(mSQL)-2) + ' where ID = '+
                  aXML.getElementAsString(aXMLPath+'.ID' ) +';';

          // TODO ORACLE run
          if NxIsOracle then
            mSQL :='begin '+ mSQL +' end;';
         aOS.SQLExecute(mSQL);
        end;
      end
      else
        ErrorPost(aErrorXML,10,'Object ''' + aObject + ''' nema pro akci edit sestavenu definici v agendě Popis webových služeb.',
        'eu.abra.tour.UserWebServices.XMLPDMReceivedDocsConfirmation.SetDataObjectSQLUpdate');

    except
      ErrorPost(aErrorXML,99,ExceptionClassName + ' - '+ EXceptionMessage + '"'+mSQL+'"',
        'eu.abra.tour.UserWebServices.XMLPDMReceivedDocsConfirmation.SetDataObjectSQLUpdate');
    end;
  finally
    if (mDataFields <> nil) then mDataFields.Free;
  end;
end;

procedure SetDataObjectSQLInsert(
  aOS :TNxCustomObjectSpace;
   aXML,aErrorXML :TNxScriptingXMLWrapper;
   aXMLPath,aObject, aParentID: string);


var mDataFields : TMemoryDataset;
    mSQL, mValues : string;
    mFirst : boolean;
    mCastkaStr : string;
    mCastka : double;
begin
  try
    try
      mDataFields := GetDataFields(aOS, aObject, 'edit',false);
      if not mDataFields.Eof then
      begin
        mSQL := 'insert into USR$PDMRECEIVEDDOCS2 (parent_id,lastchangeuser_id ';
        mValues := ') values ('+QuotedStr(aParentID)+','+QuotedStr(NxGetActualUserID(aOS));
        mDataFields.First;

        while not mDataFields.Eof do
        begin
        if ((aXML.getElementsCountInArray(aXMLPath + '.'+mDataFields.FieldByName('FIELDNAME').AsString ) > 0 ) and
            (mDataFields.FieldByName('FIELDNAME').AsString  <>'ID'))
        then
        begin
          mSQL:= mSQL + ',';
          mValues := mValues + ',';
           case GetFieldType(mDataFields.FieldByName('FIELDTYPE').AsInteger) of
            'dtString', 'dtNote','dtStringReference' :
              begin
                 mSQL := mSQL +copy(mDataFields.FieldByName('FieldSQLValue').AsString,9,100);
                 mValues := mValues +
                              '  nullif(( NULLIF(' +
                               QuotedStr( aXML.getElementAsString(aXMLPath + '.' +
                               mDataFields.FieldByName('FIELDNAME').AsString )) +
                               ', '+ QuotedStr('0000000000')+')),'+QuotedStr('')+') ';
              end;
            'dtFloat' :
              begin
                 mCastkaStr:= aXML.GetElementAsString(aXMLPath+ '.'+ mDataFields.FieldByName('FIELDNAME').AsString );
                 mCastkaStr := NxiifStr((mCastkaStr = '') or (mCastkaStr = '0') , '0.00', StringReplace(mCastkaStr,',','.',[rfReplaceAll]));
                 mCastka := NxIBStrToFloat(mCastkaStr);



                 mSQL := mSQL +copy(mDataFields.FieldByName('FieldSQLValue').AsString,9,100);
                 mValues := mValues +
                               NxIBFormatFloat('0.00',mCastka);

              end;
           else
             begin
                 mSQL := mSQL + copy(mDataFields.FieldByName('FieldSQLValue').AsString,9,100);
                 mValues := mValues +
                               ( aXML.getElementAsString(aXMLPath + '.' +
                               mDataFields.FieldByName('FIELDNAME').AsString ));
             end;
           end;
          end;
          mDataFields.Next;
         end;
        if mSQL <> '' then
        begin
          mSQL := mSQL + mValues + ')';
          aOS.SQLExecute(mSQL);
        end;
      end
      else
        ErrorPost(aErrorXML,10,'Object ''' + aObject + ''' nema pro akci insert sestavenu definici v agendě Popis webových služeb.',
          'eu.abra.tour.UserWebServices.XMLPDMReceivedDocsConfirmation.SetDataObjectSQLInsert');

    except
      ErrorPost(aErrorXML,99,ExceptionClassName + ' - '+ EXceptionMessage,
        'eu.abra.tour.UserWebServices.XMLPDMReceivedDocsConfirmation.SetDataObjectSQLInsert')
    end;
  finally
    if (mDataFields <> nil) then mDataFields.Free;
  end;
end;


procedure SetDataObjectSQLDelete(
  aOS :TNxCustomObjectSpace;
   aXML,aErrorXML :TNxScriptingXMLWrapper;
   aXMLPath: string);


var mSQL : string;
begin
  try
    mSQL := 'delete from USR$PDMRECEIVEDDOCS2 where id = ' +aXML.getElementAsString(aXMLPath+'.ID' )+';';
    aOS.SQLExecute(mSQL);
  except
    ErrorPost(aErrorXML,99,ExceptionClassName + ' - '+ EXceptionMessage,
      'eu.abra.tour.UserWebServices.XMLPDMReceivedDocsConfirmation.SetDataObjectSQLDelete')
  end;
end;


{ReturnToSubOrdinate}
{Vraceni podrizenemu
1.) nalezeni zaznamu a oznaceny za vraceny -
2.) pro podrizene zahajit schvalovani na stejne urovni
}
function ReturnToSubOrdinate (AReportHelper:TNxQRScriptHelper;
  AContextInt, aErrorXMLInt:Integer;
  aOID, aConfirmNotes : string;):Boolean;
begin
end;


// zahaji schvalovani podle polozek , jejich prijemcu uzivatelu a vedoucich

begin
end.

