uses '.fce';


{
procedure GeneratePlannedServiceDocuments_ContactDate_1(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mSDBO, mSAFBO, mSAFRow, mSOBO: TNxCustomBusinessObject;
  mSAFRows: TNxCustomBusinessMonikerCollection;
  mServicedObjectsList: TStringList;
  mIsElectricalWorkCard: Boolean;
  i: integer;
  mDateBegin, mDateEnd: TDateTime;
  mSQL: string;
begin
  Success := True;
  mIsElectricalWorkCard:= false;

  LogInfoStr := '';

  mDateBegin:= NxIncMonth(StartOfAMonth(NxExtractYear(Date), NxExtractMonth(Date)), 2);
  mDateEnd:= Trunc(EndOfTheMonth(NxIncMonth(Date, 2)));

  mSQL:= Format(
    ' SELECT ID FROM ServicedObjects '+
    ' WHERE Hidden = ''N'' '+
    ' AND NextContactDate1$DATE >= %s '+
    ' AND NextContactDate1$DATE <= %s '+
    ' AND X_OutOfOrder = ''N'' '+
    ' ORDER BY NextContactDate1$DATE ASC', [NxFloatToIBStr(mDateBegin), NxFloatToIBStr(mDateEnd)]);

  //LogInfoStr:= LogInfoStr + nxCrLf + 'SQL Dotaz: '+ mSQL + nxCrLf;
  mServicedObjectsList:= TStringList.Create;
  try
    OS.SQLSelect(mSQL, mServicedObjectsList);
    LogInfoStr:= LogInfoStr + nxCrLf + 'Počet záznamů ke zpracování: '+IntToStr(mServicedObjectsList.Count);
    for i:=0 to mServicedObjectsList.count -1 do begin
      //LogInfoStr:= LogInfoStr + nxCrLf + mServicedObjectsList[i];
      mSDBO:= OS.CreateObject(Class_ServiceDocument);
      try
        mSDBO.New;
        mSDBO.Prefill;
        mSDBO.SetFieldValueAsString('ServiceType_ID', cSERVIS_U_ZAKAZNIKA_TYPE_ID);      //Servis u zákazníka
        mSDBO.SetFieldValueAsString('DocQueue_ID', cSBTKp_DOCQUEUE_ID);         //SBTKp
        mSDBO.SetFieldValueAsString('Division_ID', cSERVICE_DIVISION_ID);         //005 servis
        mSDBO.SetFieldValueAsString('ServiceDocState_ID', cSERVICE_DOCUMENT_STATE_ID);  //Rozpracován
        mSDBO.SetFieldValueAsDateTime('DocDate$DATE', mDateBegin);
        mSDBO.SetFieldValueAsString('ServicedObject_ID', mServicedObjectsList[i]);
        mSDBO.SetFieldValueAsString('Firm_ID', mSDBO.GetFieldValueAsString('ServicedObject_ID.Firm_ID'));
        mSDBO.SetFieldValueAsString('PayerFirm_ID', mSDBO.GetFieldValueAsString('ServicedObject_ID.Firm_ID'));
        mSDBO.SetFieldValueAsDateTime('PromisedDeadLine$DATE', mDateEnd);
        mSDBO.SetFieldValueAsFloat('EstimatedPrice', 5000);

        LogInfoStr:= LogInfoStr + nxCrLf + mSDBO.GetFieldValueAsString('DocQueue_ID.Code') + ';'+
          mSDBO.GetFieldValueAsString('Firm_ID.Name') + ';' + mSDBO.GetFieldValueAsString('ServicedObject_ID.Name') + ';' +
          FormatDateTime('DD/MM/YYYY', mSDBO.GetFieldValueAsDateTime('ServicedObject_ID.NextContactDate1$DATE')) ;

        mSDBO.Save;

        mSAFBO:= OS.CreateObject(Class_ServiceAssemblyForm);
        try
          mSAFBO.New;
          mSAFBO.Prefill;
          mSAFBO.SetFieldValueAsString('ServiceDocument_ID', mSDBO.OID);
          mSAFBO.SetFieldValueAsString('ServiceWorkSpace_ID', cSERVICE_WORKSPACE_ID);
          mSAFBO.SetFieldValueAsString('ResponsibleRole_ID', cSERVICE_TECH_ROLE_ID);
          mSAFBO.SetFieldValueAsDateTime('StartDate$DATE', mDateBegin);
          mSAFBO.SetFieldValueAsDateTime('EndDate$DATE', mDateBegin +1);
          mSAFBO.SetFieldValueAsInteger('AssemblyState', 0);
          mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));

          //Práce - kontrola
          if not(NxIsEmptyOID(mSDBO.GetFieldValueAsString('ServicedObject_ID.X_WorkStoreCard_ID'))) then begin
            mSAFRow:= mSAFRows.AddNewObject;
            mSAFRow.SetFieldValueAsInteger('ItemType', 0);
            mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', cSERVICE_WORK_CATEGORY_ID);
            mSAFRow.SetFieldValueAsString('WorkerRole_ID', cSERVICE_TECH_ROLE_ID);
            mSAFRow.SetFieldValueAsString('StoreCard_ID', mSDBO.GetFieldValueAsString('ServicedObject_ID.X_WorkStoreCard_ID'));
            mSAFRow.SetFieldValueAsString('Store_ID', cSERVICE_STORE_ID);
            mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', 1);
            mSAFRow.SetFieldValueAsInteger('ToInvoiceType', 0);
            if (mSAFRow.GetFieldValueAsString('StoreCard_ID') = 'XB15000101') then      //pokud je to el. zkouška, tak už další nebudu přidávat
              mIsElectricalWorkCard:= true;
          end;
          //Elektrická zkouška
          if mIsElectricalWorkCard = false then begin
            mSAFRow:= mSAFRows.AddNewObject;
            mSAFRow.SetFieldValueAsInteger('ItemType', 0);
            mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', cSERVICE_WORK_CATEGORY_ID);
            mSAFRow.SetFieldValueAsString('WorkerRole_ID', cSERVICE_TECH_ROLE_ID);
            mSAFRow.SetFieldValueAsString('StoreCard_ID', 'XB15000101');  //EL. zkouška
            mSAFRow.SetFieldValueAsString('Store_ID', cSERVICE_STORE_ID);
            mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', 1);
            mSAFRow.SetFieldValueAsInteger('ToInvoiceType', 0);
          end;
          //Cestovné
          //if (not(NxIsEmptyOID(mSCRoll.DataText))) and (mKilometers.Value > 0) then begin
          //  mSAFRow:= mSAFRows.AddNewObject;
          //  mSAFRow.SetFieldValueAsInteger('ItemType', 0);
          //  mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', mWorkCategories.DataText);
          //  mSAFRow.SetFieldValueAsString('WorkerRole_ID', mRolesRoll.DataText);
          //  mSAFRow.SetFieldValueAsString('StoreCard_ID', mSCRoll.DataText);  //EL. zkouška
          //  mSAFRow.SetFieldValueAsString('Store_ID', '5500000101');
          //  mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', mKilometers.Value);
          //  mSAFRow.SetFieldValueAsInteger('ToInvoiceType', 0);
          //end;

          mSAFBO.Save;
        finally
          mSAFBO.Free;
        end;
      finally
        mSDBO.Free;
      end;
    end;
  finally
    mServicedObjectsList.Free;
  end;
end;
}

//upravená procedura ze dne 2.11.2026, nevygenerovaly se záznamy protože záznam provozovny byl skrytý. úloha upravena tak, aby šla pouštět opakovaně
procedure GeneratePlannedServiceDocuments_ContactDate_1(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mSDBO, mSAFBO, mSAFRow, mSOBO: TNxCustomBusinessObject;
  mSAFRows: TNxCustomBusinessMonikerCollection;
  mServicedObjectsList, mExistingDocuments: TStringList;
  mIsElectricalWorkCard: Boolean;
  i: integer;
  mDateBegin, mDateEnd: TDateTime;
  mSQL, mExistingServiceDocumentID: string;
begin
  Success := True;

  LogInfoStr := '';

  mDateBegin:= NxIncMonth(StartOfAMonth(NxExtractYear(Date), NxExtractMonth(Date)), 2);
  mDateEnd:= Trunc(EndOfTheMonth(NxIncMonth(Date, 2)));

  mSQL:= Format(
    ' SELECT ID FROM ServicedObjects '+
    ' WHERE Hidden = ''N'' '+
    ' AND NextContactDate1$DATE >= %s '+
    ' AND NextContactDate1$DATE <= %s '+
    ' AND X_OutOfOrder = ''N'' '+
    ' ORDER BY NextContactDate1$DATE ASC', [NxFloatToIBStr(mDateBegin), NxFloatToIBStr(mDateEnd)]);

  //LogInfoStr:= LogInfoStr + nxCrLf + 'SQL Dotaz: '+ mSQL + nxCrLf;
  mServicedObjectsList:= TStringList.Create;
  try
    mExistingDocuments:= TStringList.Create;
    try
      OS.SQLSelect(mSQL, mServicedObjectsList);
      LogInfoStr:= LogInfoStr + nxCrLf + 'Počet záznamů ke zpracování: '+IntToStr(mServicedObjectsList.Count);
      for i:=0 to mServicedObjectsList.count -1 do begin
        // Každý předmět zpracovat samostatně; chyba nesmí ukončit celou dávku.
        try
          mIsElectricalWorkCard:= false;
          mExistingServiceDocumentID:= '';
          mExistingDocuments.Clear;
          OS.SQLSelect(Format(
            'SELECT ID FROM ServiceDocuments '+
            'WHERE ServicedObject_ID = %s AND DocQueue_ID = %s '+
            'AND ServiceType_ID = %s '+
            'AND DocDate$DATE >= %s AND DocDate$DATE < %s',
            [QuotedStr(mServicedObjectsList[i]), QuotedStr(cSBTKp_DOCQUEUE_ID),
             QuotedStr(cSERVIS_U_ZAKAZNIKA_TYPE_ID), NxFloatToIBStr(mDateBegin),
             NxFloatToIBStr(mDateEnd + 1)]), mExistingDocuments);
          if mExistingDocuments.Count > 1 then begin
            Success:= False;
            LogInfoStr:= LogInfoStr + nxCrLf + 'PŘESKOČENO: předmět ID=' +
              mServicedObjectsList[i] + ': nalezeno více servisních listů pro stejný plán.';
            Continue;
          end;
          if mExistingDocuments.Count = 1 then begin
            mExistingServiceDocumentID:= mExistingDocuments[0];
            mExistingDocuments.Clear;
            OS.SQLSelect('SELECT ID FROM ServiceAssemblyForms WHERE ServiceDocument_ID = ' +
              QuotedStr(mExistingServiceDocumentID), mExistingDocuments);
            if mExistingDocuments.Count > 0 then begin
              LogInfoStr:= LogInfoStr + nxCrLf + 'PŘESKOČENO: předmět ID=' +
                mServicedObjectsList[i] + ': servisní i montážní list již existují (SL ID=' +
                mExistingServiceDocumentID + ').';
              Continue;
            end;
          end;
          mSDBO:= OS.CreateObject(Class_ServiceDocument);
          try
            if mExistingServiceDocumentID <> '' then begin
              // Předchozí běh uložil SL, ale nedokončil ML. Doplnit pouze ML.
              mSDBO.Load(mExistingServiceDocumentID, nil);
            end else begin
              mSDBO.New;
              mSDBO.Prefill;
              mSDBO.SetFieldValueAsString('ServiceType_ID', cSERVIS_U_ZAKAZNIKA_TYPE_ID);      //Servis u zákazníka
              mSDBO.SetFieldValueAsString('DocQueue_ID', cSBTKp_DOCQUEUE_ID);         //SBTKp
              mSDBO.SetFieldValueAsString('Division_ID', cSERVICE_DIVISION_ID);         //005 servis
              mSDBO.SetFieldValueAsString('ServiceDocState_ID', cSERVICE_DOCUMENT_STATE_ID);  //Rozpracován
              mSDBO.SetFieldValueAsDateTime('DocDate$DATE', mDateBegin);
              mSDBO.SetFieldValueAsString('ServicedObject_ID', mServicedObjectsList[i]);
              mSDBO.SetFieldValueAsString('Firm_ID', mSDBO.GetFieldValueAsString('ServicedObject_ID.Firm_ID'));
              mSDBO.SetFieldValueAsString('PayerFirm_ID', mSDBO.GetFieldValueAsString('ServicedObject_ID.Firm_ID'));
              mSDBO.SetFieldValueAsDateTime('PromisedDeadLine$DATE', mDateEnd);
              mSDBO.SetFieldValueAsFloat('EstimatedPrice', 5000);

              mSDBO.Save;
            end;

            mSAFBO:= OS.CreateObject(Class_ServiceAssemblyForm);
            try
              mSAFBO.New;
              mSAFBO.Prefill;
              mSAFBO.SetFieldValueAsString('ServiceDocument_ID', mSDBO.OID);
              mSAFBO.SetFieldValueAsString('ServiceWorkSpace_ID', cSERVICE_WORKSPACE_ID);
              mSAFBO.SetFieldValueAsString('ResponsibleRole_ID', cSERVICE_TECH_ROLE_ID);
              mSAFBO.SetFieldValueAsDateTime('StartDate$DATE', mDateBegin);
              mSAFBO.SetFieldValueAsDateTime('EndDate$DATE', mDateBegin +1);
              mSAFBO.SetFieldValueAsInteger('AssemblyState', 0);
              mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));

              //Práce - kontrola
              if not(NxIsEmptyOID(mSDBO.GetFieldValueAsString('ServicedObject_ID.X_WorkStoreCard_ID'))) then begin
                mSAFRow:= mSAFRows.AddNewObject;
                mSAFRow.SetFieldValueAsInteger('ItemType', 0);
                mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', cSERVICE_WORK_CATEGORY_ID);
                mSAFRow.SetFieldValueAsString('WorkerRole_ID', cSERVICE_TECH_ROLE_ID);
                mSAFRow.SetFieldValueAsString('StoreCard_ID', mSDBO.GetFieldValueAsString('ServicedObject_ID.X_WorkStoreCard_ID'));
                mSAFRow.SetFieldValueAsString('Store_ID', cSERVICE_STORE_ID);
                mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', 1);
                mSAFRow.SetFieldValueAsInteger('ToInvoiceType', 0);
                if (mSAFRow.GetFieldValueAsString('StoreCard_ID') = 'XB15000101') then      //pokud je to el. zkouška, tak už další nebudu přidávat
                  mIsElectricalWorkCard:= true;
              end;
              //Elektrická zkouška
              if mIsElectricalWorkCard = false then begin
                mSAFRow:= mSAFRows.AddNewObject;
                mSAFRow.SetFieldValueAsInteger('ItemType', 0);
                mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', cSERVICE_WORK_CATEGORY_ID);
                mSAFRow.SetFieldValueAsString('WorkerRole_ID', cSERVICE_TECH_ROLE_ID);
                mSAFRow.SetFieldValueAsString('StoreCard_ID', 'XB15000101');  //EL. zkouška
                mSAFRow.SetFieldValueAsString('Store_ID', cSERVICE_STORE_ID);
                mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', 1);
                mSAFRow.SetFieldValueAsInteger('ToInvoiceType', 0);
              end;
              //Cestovné
              {
              if (not(NxIsEmptyOID(mSCRoll.DataText))) and (mKilometers.Value > 0) then begin
                mSAFRow:= mSAFRows.AddNewObject;
                mSAFRow.SetFieldValueAsInteger('ItemType', 0);
                mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', mWorkCategories.DataText);
                mSAFRow.SetFieldValueAsString('WorkerRole_ID', mRolesRoll.DataText);
                mSAFRow.SetFieldValueAsString('StoreCard_ID', mSCRoll.DataText);  //EL. zkouška
                mSAFRow.SetFieldValueAsString('Store_ID', '5500000101');
                mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', mKilometers.Value);
                mSAFRow.SetFieldValueAsInteger('ToInvoiceType', 0);
              end;
              }
              mSAFBO.Save;
              LogInfoStr:= LogInfoStr + nxCrLf + mSDBO.GetFieldValueAsString('DocQueue_ID.Code') + ';'+
                mSDBO.GetFieldValueAsString('Firm_ID.Name') + ';' + mSDBO.GetFieldValueAsString('ServicedObject_ID.Name') + ';' +
                FormatDateTime('DD/MM/YYYY', mSDBO.GetFieldValueAsDateTime('ServicedObject_ID.NextContactDate1$DATE')) ;

            finally
              mSAFBO.Free;
            end;
          finally
            mSDBO.Free;
          end;
        except
          // ExceptionMessage je standardní funkce ABRA/FastScript.
          Success:= False;
          LogInfoStr:= LogInfoStr + nxCrLf + 'CHYBA: předmět ID=' +
            mServicedObjectsList[i] + ': ' + ExceptionMessage;
        end;
      end;
    finally
      mExistingDocuments.Free;
    end;
  finally
    mServicedObjectsList.Free;
  end;
end;


procedure GeneratePlannedServiceDocuments_ContactDate_2(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
const
  cSTORECARD_PR2 = 'EQA4100101';
  cSTORECARD_PR4 = 'FQA4100101';
  cSTORECARD_PR6 = 'GQA4100101';
  cSTORECARD_PR7 = 'HQA4100101';
  cSTORECARD_PR8 = 'IQA4100101';
  cSTORECARD_PR74 = 'IB15000101';
var
  mSDBO, mSAFBO, mSAFRow, mSOBO: TNxCustomBusinessObject;
  mSAFRows: TNxCustomBusinessMonikerCollection;
  mServicedObjectsList: TStringList;
  mIsElectricalWorkCard, mIsCBCTType: boolean;
  i: integer;
  mDateBegin, mDateEnd: TDateTime;
  mSQL, mStoreCard_ID: string;
begin
  Success := True;
  LogInfoStr := '';

  mIsElectricalWorkCard:= false;
  mIsCBCTType:= false;

  mDateBegin:= NxIncMonth(StartOfAMonth(NxExtractYear(Date), NxExtractMonth(Date)), 2);
  mDateEnd:= Trunc(EndOfTheMonth(NxIncMonth(Date, 2)));

  mSQL:= Format(
    ' SELECT ID FROM ServicedObjects '+
    ' WHERE Hidden = ''N'' '+
    ' AND NextContactDate2$DATE >= %s '+
    ' AND NextContactDate2$DATE <= %s '+
    ' AND X_OutOfOrder = ''N'' '+
    ' ORDER BY NextContactDate2$DATE ASC', [NxFloatToIBStr(mDateBegin), NxFloatToIBStr(mDateEnd)]);

  //LogInfoStr:= LogInfoStr + nxCrLf + 'SQL Dotaz: '+ mSQL + nxCrLf;
  mServicedObjectsList:= TStringList.Create;
  try
    OS.SQLSelect(mSQL, mServicedObjectsList);
    LogInfoStr:= LogInfoStr + nxCrLf + 'Počet záznamů ke zpracování: '+IntToStr(mServicedObjectsList.Count);
    for i:=0 to mServicedObjectsList.count -1 do begin
      //LogInfoStr:= LogInfoStr + nxCrLf + mServicedObjectsList[i];
      mSDBO:= OS.CreateObject(Class_ServiceDocument);
      try
        mSDBO.New;
        mSDBO.Prefill;
        mSDBO.SetFieldValueAsString('ServiceType_ID', cSERVIS_U_ZAKAZNIKA_TYPE_ID);      //Servis u zákazníka
        mSDBO.SetFieldValueAsString('ServicedObject_ID', mServicedObjectsList[i]);
        mSDBO.SetFieldValueAsString('DocQueue_ID', cSPSU_DOCQUEUE_ID);

        case mSDBO.GetFieldValueAsInteger('ServicedObject_ID.X_BTKType') of
          1:  mStoreCard_ID:= cSTORECARD_PR6;
          2:  mStoreCard_ID:= cSTORECARD_PR4;
          9:  mStoreCard_ID:= cSTORECARD_PR7;
          13: mStoreCard_ID:= cSTORECARD_PR2;
          14: mStoreCard_ID:= cSTORECARD_PR8;
          6:  begin                                                             //CBCT rentgen
                mSDBO.SetFieldValueAsString('DocQueue_ID', cSKAL_DOCQUEUE_ID);
                mStoreCard_ID:= cSTORECARD_PR74;
              end;
          else
            mStoreCard_ID:= mSDBO.GetFieldValueAsString('ServicedObject_ID.X_WorkStoreCard_ID');
        end;

        {
        if mSDBO.GetFieldValueAsInteger('ServicedObject_ID.X_BTKType') = 6 then      //CBCT rentgen
        begin
          mIsCBCTType:= true;
          mSDBO.SetFieldValueAsString('DocQueue_ID', cSKAL_DOCQUEUE_ID);
        end else
          mSDBO.SetFieldValueAsString('DocQueue_ID', cSPSU_DOCQUEUE_ID);
        }

        mSDBO.SetFieldValueAsString('Division_ID', cSERVICE_DIVISION_ID);         //005 servis
        mSDBO.SetFieldValueAsString('ServiceDocState_ID', cSERVICE_DOCUMENT_STATE_ID);  //Rozpracován
        mSDBO.SetFieldValueAsDateTime('DocDate$DATE', mDateBegin);
        mSDBO.SetFieldValueAsString('Firm_ID', mSDBO.GetFieldValueAsString('ServicedObject_ID.Firm_ID'));
        mSDBO.SetFieldValueAsString('PayerFirm_ID', mSDBO.GetFieldValueAsString('ServicedObject_ID.Firm_ID'));
        mSDBO.SetFieldValueAsDateTime('PromisedDeadLine$DATE', mDateEnd);
        mSDBO.SetFieldValueAsFloat('EstimatedPrice', 5000);

        LogInfoStr:= LogInfoStr + nxCrLf + mSDBO.GetFieldValueAsString('DocQueue_ID.Code') +';'+ mSDBO.GetFieldValueAsString('Firm_ID.Name') + ';' +
          mSDBO.GetFieldValueAsString('ServicedObject_ID.Name') + ';' +
          FormatDateTime('DD/MM/YYYY', mSDBO.GetFieldValueAsDateTime('ServicedObject_ID.NextContactDate2$DATE')) ;

        mSDBO.Save;

        mSAFBO:= OS.CreateObject(Class_ServiceAssemblyForm);
        try
          mSAFBO.New;
          mSAFBO.Prefill;
          mSAFBO.SetFieldValueAsString('ServiceDocument_ID', mSDBO.OID);
          mSAFBO.SetFieldValueAsString('ServiceWorkSpace_ID', cSERVICE_WORKSPACE_ID);
          mSAFBO.SetFieldValueAsString('ResponsibleRole_ID', cSERVICE_TECH_ROLE_ID);
          mSAFBO.SetFieldValueAsDateTime('StartDate$DATE', mDateBegin);
          mSAFBO.SetFieldValueAsDateTime('EndDate$DATE', mDateBegin +1);
          mSAFBO.SetFieldValueAsInteger('AssemblyState', 0);
          mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));

          //if not mIsCBCTType then begin
            //Práce - kontrola
            //if not(NxIsEmptyOID(mSDBO.GetFieldValueAsString('ServicedObject_ID.X_WorkStoreCard_ID'))) then begin
              mSAFRow:= mSAFRows.AddNewObject;
              mSAFRow.SetFieldValueAsInteger('ItemType', 0);
              mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', cSERVICE_WORK_CATEGORY_ID);
              mSAFRow.SetFieldValueAsString('WorkerRole_ID', cSERVICE_TECH_ROLE_ID);
              mSAFRow.SetFieldValueAsString('StoreCard_ID', mStoreCard_ID);
              mSAFRow.SetFieldValueAsString('Store_ID', cSERVICE_STORE_ID);
              mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', 1);
              mSAFRow.SetFieldValueAsInteger('ToInvoiceType', 0);
             // if (mSAFRow.GetFieldValueAsString('StoreCard_ID') = 'XB15000101') then      //pokud je to el. zkouška, tak už další nebudu přidávat
             //   mIsElectricalWorkCard:= true;
           // end;
            //Elektrická zkouška
            {
            if mIsElectricalWorkCard = false then begin
              mSAFRow:= mSAFRows.AddNewObject;
              mSAFRow.SetFieldValueAsInteger('ItemType', 0);
              mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', cSERVICE_WORK_CATEGORY_ID);
              mSAFRow.SetFieldValueAsString('WorkerRole_ID', cSERVICE_TECH_ROLE_ID);
              mSAFRow.SetFieldValueAsString('StoreCard_ID', 'XB15000101');  //EL. zkouška
              mSAFRow.SetFieldValueAsString('Store_ID', cSERVICE_STORE_ID);
              mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', 1);
              mSAFRow.SetFieldValueAsInteger('ToInvoiceType', 0);
            end;
            }
            //Cestovné
            {
            if (not(NxIsEmptyOID(mSCRoll.DataText))) and (mKilometers.Value > 0) then begin
              mSAFRow:= mSAFRows.AddNewObject;
              mSAFRow.SetFieldValueAsInteger('ItemType', 0);
              mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', mWorkCategories.DataText);
              mSAFRow.SetFieldValueAsString('WorkerRole_ID', mRolesRoll.DataText);
              mSAFRow.SetFieldValueAsString('StoreCard_ID', mSCRoll.DataText);  //EL. zkouška
              mSAFRow.SetFieldValueAsString('Store_ID', '5500000101');
              mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', mKilometers.Value);
              mSAFRow.SetFieldValueAsInteger('ToInvoiceType', 0);
            end;
            }
          {
          end else
          begin
            mSAFRow:= mSAFRows.AddNewObject;
            mSAFRow.SetFieldValueAsInteger('ItemType', 0);
            mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', cSERVICE_WORK_CATEGORY_ID);
            mSAFRow.SetFieldValueAsString('WorkerRole_ID', cSERVICE_TECH_ROLE_ID);
            mSAFRow.SetFieldValueAsString('StoreCard_ID', 'IB15000101');  //PR74 - oprava CBCT
            mSAFRow.SetFieldValueAsString('Store_ID', cSERVICE_STORE_ID);
            mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', 1);
            mSAFRow.SetFieldValueAsInteger('ToInvoiceType', 0);
          end;
          }

          mSAFBO.Save;
        finally
          mSAFBO.Free;
        end;
      finally
        mSDBO.Free;
      end;
    end;
  finally
    mServicedObjectsList.Free;
  end;
end;


procedure GeneratePlannedServiceDocuments_ContactDate_3(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
const
  cSTORECARD_PR108 = 'L4L4100101';
var
  mSDBO, mSAFBO, mSAFRow, mSOBO: TNxCustomBusinessObject;
  mSAFRows: TNxCustomBusinessMonikerCollection;
  mServicedObjectsList: TStringList;
  i: integer;
  mDateBegin, mDateEnd: TDateTime;
  mSQL: string;
begin
  Success := True;
  LogInfoStr := '';

  mDateBegin:= NxIncMonth(StartOfAMonth(NxExtractYear(Date), NxExtractMonth(Date)), 2);
  mDateEnd:= Trunc(EndOfTheMonth(NxIncMonth(Date, 2)));

  mSQL:= Format(
    ' SELECT ID FROM ServicedObjects '+
    ' WHERE Hidden = ''N'' '+
    ' AND X_NextContactDate3$DATE >= %s '+
    ' AND X_NextContactDate3$DATE <= %s '+
    ' AND X_OutOfOrder = ''N'' '+
    ' ORDER BY X_NextContactDate3$DATE ASC', [NxFloatToIBStr(mDateBegin), NxFloatToIBStr(mDateEnd)]);

  //LogInfoStr:= LogInfoStr + nxCrLf + 'SQL Dotaz: '+ mSQL + nxCrLf;
  mServicedObjectsList:= TStringList.Create;
  try
    OS.SQLSelect(mSQL, mServicedObjectsList);
    LogInfoStr:= LogInfoStr + nxCrLf + 'Počet záznamů ke zpracování: '+IntToStr(mServicedObjectsList.Count);
    for i:=0 to mServicedObjectsList.count -1 do begin
      //LogInfoStr:= LogInfoStr + nxCrLf + mServicedObjectsList[i];
      mSDBO:= OS.CreateObject(Class_ServiceDocument);
      try
        mSDBO.New;
        mSDBO.Prefill;
        mSDBO.SetFieldValueAsString('ServiceType_ID', cSERVIS_U_ZAKAZNIKA_TYPE_ID);       //Servis u zákazníka
        mSDBO.SetFieldValueAsString('ServicedObject_ID', mServicedObjectsList[i]);
        mSDBO.SetFieldValueAsString('DocQueue_ID', cSELE_DOCQUEUE_ID);
        mSDBO.SetFieldValueAsString('Division_ID', cSERVICE_DIVISION_ID);                 //005 servis
        mSDBO.SetFieldValueAsString('ServiceDocState_ID', cSERVICE_DOCUMENT_STATE_ID);    //Rozpracován
        mSDBO.SetFieldValueAsDateTime('DocDate$DATE', mDateBegin);
        mSDBO.SetFieldValueAsString('Firm_ID', mSDBO.GetFieldValueAsString('ServicedObject_ID.Firm_ID'));
        mSDBO.SetFieldValueAsString('PayerFirm_ID', mSDBO.GetFieldValueAsString('ServicedObject_ID.Firm_ID'));
        mSDBO.SetFieldValueAsDateTime('PromisedDeadLine$DATE', mDateEnd);
        mSDBO.SetFieldValueAsFloat('EstimatedPrice', 5000);

        LogInfoStr:= LogInfoStr + nxCrLf + mSDBO.GetFieldValueAsString('DocQueue_ID.Code') +';'+ mSDBO.GetFieldValueAsString('Firm_ID.Name') + ';' +
          mSDBO.GetFieldValueAsString('ServicedObject_ID.Name') + ';' +
          FormatDateTime('DD/MM/YYYY', mSDBO.GetFieldValueAsDateTime('ServicedObject_ID.X_NextContactDate3$DATE')) ;

        mSDBO.Save;

        mSAFBO:= OS.CreateObject(Class_ServiceAssemblyForm);
        try
          mSAFBO.New;
          mSAFBO.Prefill;
          mSAFBO.SetFieldValueAsString('ServiceDocument_ID', mSDBO.OID);
          mSAFBO.SetFieldValueAsString('ServiceWorkSpace_ID', cSERVICE_WORKSPACE_ID);
          mSAFBO.SetFieldValueAsString('ResponsibleRole_ID', cSERVICE_TECH_ROLE_ID);
          mSAFBO.SetFieldValueAsDateTime('StartDate$DATE', mDateBegin);
          mSAFBO.SetFieldValueAsDateTime('EndDate$DATE', mDateBegin +1);
          mSAFBO.SetFieldValueAsInteger('AssemblyState', 0);
          mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));

          //Práce - kontrola
          if not(NxIsEmptyOID(mSDBO.GetFieldValueAsString('ServicedObject_ID.X_WorkStoreCard_ID'))) then begin
            mSAFRow:= mSAFRows.AddNewObject;
            mSAFRow.SetFieldValueAsInteger('ItemType', 0);
            mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', cSERVICE_WORK_CATEGORY_ID);
            mSAFRow.SetFieldValueAsString('WorkerRole_ID', cSERVICE_TECH_ROLE_ID);
            mSAFRow.SetFieldValueAsString('StoreCard_ID', cSTORECARD_PR108);
            mSAFRow.SetFieldValueAsString('Store_ID', cSERVICE_STORE_ID);
            mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', 1);
            mSAFRow.SetFieldValueAsInteger('ToInvoiceType', 0);
            //if (mSAFRow.GetFieldValueAsString('StoreCard_ID') = 'XB15000101') then      //pokud je to el. zkouška, tak už další nebudu přidávat
            //  mIsElectricalWorkCard:= true;
          end;
          {
          //Elektrická zkouška
          if mIsElectricalWorkCard = false then begin
            mSAFRow:= mSAFRows.AddNewObject;
            mSAFRow.SetFieldValueAsInteger('ItemType', 0);
            mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', cSERVICE_WORK_CATEGORY_ID);
            mSAFRow.SetFieldValueAsString('WorkerRole_ID', cEXTERNAL_TECH_ROLE_ID);
            mSAFRow.SetFieldValueAsString('StoreCard_ID', 'XB15000101');  //EL. zkouška
            mSAFRow.SetFieldValueAsString('Store_ID', cSERVICE_STORE_ID);
            mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', 1);
            mSAFRow.SetFieldValueAsInteger('ToInvoiceType', 0);
          end;
          }
          //Cestovné
          {
          if (not(NxIsEmptyOID(mSCRoll.DataText))) and (mKilometers.Value > 0) then begin
            mSAFRow:= mSAFRows.AddNewObject;
            mSAFRow.SetFieldValueAsInteger('ItemType', 0);
            mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', mWorkCategories.DataText);
            mSAFRow.SetFieldValueAsString('WorkerRole_ID', mRolesRoll.DataText);
            mSAFRow.SetFieldValueAsString('StoreCard_ID', mSCRoll.DataText);  //EL. zkouška
            mSAFRow.SetFieldValueAsString('Store_ID', '5500000101');
            mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', mKilometers.Value);
            mSAFRow.SetFieldValueAsInteger('ToInvoiceType', 0);
          end;
          }
          mSAFBO.Save;
        finally
          mSAFBO.Free;
        end;
      finally
        mSDBO.Free;
      end;
    end;
  finally
    mServicedObjectsList.Free;
  end;
end;




{
mSAFBO:= mOS.CreateObject(Class_ServiceAssemblyForm);
        try
          mSAFBO.New;
          mSAFBO.Prefill;
          mSAFBO.SetFieldValueAsString('ServiceDocument_ID', mSD_ID);
          mSAFBO.SetFieldValueAsString('ServiceWorkSpace_ID', cServiceWorkSpace_ID);
          mSAFBO.SetFieldValueAsString('ResponsibleRole_ID', mRolesRoll.DataText);
          mSAFBO.SetFieldValueAsDateTime('StartDate$DATE', mDate.DateTime);
          mSAFBO.SetFieldValueAsDateTime('EndDate$DATE', mDate.DateTime +1);
          mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));
          //Práce - kontrola
          if not(NxIsEmptyOID(mSOBO.GetFieldValueAsString('X_WorkStoreCard_ID'))) then begin
            mSAFRow:= mSAFRows.AddNewObject;
            mSAFRow.SetFieldValueAsInteger('ItemType', 0);
            mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', mWorkCategories.DataText);
            mSAFRow.SetFieldValueAsString('WorkerRole_ID', mRolesRoll.DataText);
            mSAFRow.SetFieldValueAsString('StoreCard_ID', mSOBO.GetFieldValueAsString('X_WorkStoreCard_ID'));
            mSAFRow.SetFieldValueAsString('Store_ID', '5500000101');
            mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', 1);
            mSAFRow.SetFieldValueAsInteger('ToInvoiceType', mToInvoiceType);
            if (mSAFRow.GetFieldValueAsString('StoreCard_ID') = 'XB15000101') then      //pokud je to el. zkouška, tak už další nebudu přidávat
              mIsElectricalWorkCard:= true;
          end;
          //Elektrická zkouška
          if mIsElectricalWorkCard = false then begin
            mSAFRow:= mSAFRows.AddNewObject;
            mSAFRow.SetFieldValueAsInteger('ItemType', 0);
            mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', mWorkCategories.DataText);
            mSAFRow.SetFieldValueAsString('WorkerRole_ID', mRolesRoll.DataText);
            mSAFRow.SetFieldValueAsString('StoreCard_ID', 'XB15000101');  //EL. zkouška
            mSAFRow.SetFieldValueAsString('Store_ID', '5500000101');
            mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', 1);
            mSAFRow.SetFieldValueAsInteger('ToInvoiceType', mToInvoiceType);
          end;
          //Cestovné
          if (not(NxIsEmptyOID(mSCRoll.DataText))) and (mKilometers.Value > 0) then begin
            mSAFRow:= mSAFRows.AddNewObject;
            mSAFRow.SetFieldValueAsInteger('ItemType', 0);
            mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', mWorkCategories.DataText);
            mSAFRow.SetFieldValueAsString('WorkerRole_ID', mRolesRoll.DataText);
            mSAFRow.SetFieldValueAsString('StoreCard_ID', mSCRoll.DataText);  //EL. zkouška
            mSAFRow.SetFieldValueAsString('Store_ID', '5500000101');
            mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', mKilometers.Value);
            mSAFRow.SetFieldValueAsInteger('ToInvoiceType', mToInvoiceType);
          end;
          TDynSiteForm.ShowDynFormWithNewDocument(Site_ServiceAssemblyForms, mSite.SiteContext, mSAFBO, mSite);
          //mSAFBO.Save;
        finally
          mSAFBO.Free;
        end;
}


procedure ChangeSAFDocumentsToExternalPath(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mOldBO, mNewBO, mDataBO: TNxCustomBusinessObject;
  mNewRows, mOldRows: TNxCustomBusinessMonikerCollection;
  mList: TStringList;
  mFileName, mFullPath, mAssemblyForm_ID: string;
  i, j: integer;
begin
  Success := True;

  try
    mList:= TStringList.Create;
    try
      OS.SQLSelect(
        ' SELECT DC.ID FROM DocumentContents DC'+
        ' JOIN Documents D ON D.ID = DC.Parent_ID '+
        ' WHERE D.DocQueue_ID = ''BFM0000101'' '+
        ' AND DC.ExternalFile = ''N'' ', mList);
      for i:= 0 to mList.count -1 do begin
        mOldBO:= OS.CreateObject(Class_Document);
        mOldBO.Load(mList[i], nil);
        mOldRows:= mOldBO.GetLoadedCollectionMonikerForFieldCode(mOldBO.GetFieldCode('Contents'));
        for j:= 0 to mOldRows.Count -1 do begin
          mDataBO:= OS.CreateObject(Class_DocumentData);
          try
            mDataBO.Load(mOldRows.BusinessObject[j].GetFieldValueAsString('Data_ID'), nil);
            mAssemblyForm_ID:= OS.SQLSelectFirstAsString('SELECT LeftSide_ID FROM Relations WHERE RightSide_ID = '+QuotedStr(mOldBO.OID)+' AND Rel_Def = 685');
            mFullPath:= GetFilePathToSL(OS, mAssemblyForm_ID);
            TNxDocumentData(mDataBO).SaveToFile(mFullPath);
            if not(FileExists(mFullPath)) then begin
              LogInfoStr:= LogInfoStr + #10 + 'Soubor k dokumentu '+mOldBO.DisplayName+' se nepodařilo uložit (ML ID: '+mAssemblyForm_ID+')';
              Success:= false;
            end;
          finally
            mDataBO.Free;
          end;
        end;
        mNewBO:= mOldBO.Clone;
        mNewRows:= mNewBO.GetLoadedCollectionMonikerForFieldCode(mNewBO.GetFieldCode('Contents'));
        for j:= 0 to mNewRows.Count -1 do begin
          mNewRows.BusinessObject[j].SetFieldValueAsBoolean('ExternalFile', true);
          mNewRows.BusinessObject[j].SetFieldValueAsString('PathAndFileName', mFullPath);
        end;
      end;

    finally
      mList.Free;
    end;
  except
    Success:= false;
  end;
  LogInfoStr := '';
end;

begin
end.