uses '.const', '.fce';
var
  mBOD_ID :string;

procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
  mBOMail, mOUTBO, mOUTRow, mBORec, mBODL, mBODLRow, mBOSL, mBOSDDoc: TNxCustomBusinessObject;
  mRows, mOUTRows, mBOMailRows, mBODLRows: TNxCustomBusinessMonikerCollection;
  mImportManager: TNxDocumentImportManager;
  i: integer;
  mComplete, mDeleted: boolean;
  mList: TStringList;
  mOut_ID, mBusTransaction_ID, mBody, mOutputDisplayName, mErrString: string;
  mOutParams: TNxParameters;
  mParam: TNxParameter;
begin
  mBOD_ID:= '';
  mComplete:= true; //má být true
  mDeleted:= false;


  if Self.DifferentFromOriginal_1('X_SignedAt$DATE') then
  begin
    Self.SetFieldValueAsDateTime('StartDate$DATE', Date);
    Self.SetFieldValueAsDateTime('EndDate$DATE', Date);
  end;


  mRows:= Self.GetLoadedCollectionMonikerForFieldCode(Self.GetFieldCode('Rows'));
  mList:= TStringList.Create;
  try
    for i:= 0 to mRows.Count -1 do begin
      // scénář kdy jsou vydodané všechny řádky a uzavíráme celý ML
      if not(mRows.BusinessObject[i].GetFieldValueAsString('CommonState') in ['Hotovo OK', 'Vydán OK']) and not(Self.GetFieldValueAsInteger('AssemblyState') = 3) then begin
        mComplete:= false;
      end;

      // scénář kdy dáváme vědět dispečerce, že došlo ke smazání řádku z ML a generujeme přeskladnění zpět na hlavní sklad.
      {
      if (mRows.BusinessObject[i].GetFieldValueAsInteger('ItemType') = 1) and (osMarkForDelete in mRows.BusinessObject[i].State) and (not(mRows.BusinessObject[i].GetFieldValueAsString('Store_ID')='5500000101')) then begin
        mDeleted:= true;
        mList.Add(mRows.BusinessObject[i].GetFieldValueAsString('Parent_ID.DisplayName')+' - "'+
            mRows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID.Code')+' - '+
            mRows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID.Name')+'". Karta vymazána a vygenerována převodka zpátky na sklad servisu.');
      end;
      }
    end;

    //vytvoření převodky výdej
    {
    if mDeleted = True then begin
      mOUTBO:= Self.ObjectSpace.CreateObject(Class_OutgoingTransfer);
      try
        mOUTBO.New;
        mOUTBO.Prefill;
        mOUTBO.SetFieldValueAsString('DocQueue_ID', 'BFJ0000101'); //PRV-TECH
        mOUTBO.SetFieldValueAsDateTime('DocDate$DATE', Date);
        mOUTBO.SetFieldValueAsString('Firm_ID', 'ET10000102'); //Schafferova spol.
        mOUTRows:= mOUTBO.GetLoadedCollectionMonikerForFieldCode(mOUTBO.GetFieldCode('Rows'));

        for i:= 0 to mRows.Count -1 do begin
          if (mRows.BusinessObject[i].GetFieldValueAsInteger('ItemType') = 1)
              and (osMarkForDelete in mRows.BusinessObject[i].State)
              and (not(mRows.BusinessObject[i].GetFieldValueAsString('Store_ID')='5500000101')) then   //jen na řádky, které nejsou na servisním skladě
          begin
            mOUTRow:= mOUTRows.AddNewObject;
            mOUTRow.SetFieldValueAsInteger('RowType', 3);
            mOUTRow.SetFieldValueAsString('Store_ID', mRows.BusinessObject[i].GetFieldValueAsString('Store_ID')); //Sklad technika
            mOUTRow.SetFieldValueAsString('StoreCard_ID', mRows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID'));
            mOUTRow.SetFieldValueAsFloat('UnitQuantity', mRows.BusinessObject[i].GetFieldValueAsFloat('UnitQuantity'));
            mOUTRow.SetFieldValueAsString('Division_ID', '3300000101');
            mBusTransaction_ID:= Self.ObjectSpace.SQLSelectFirstAsString('SELECT ID FROM BusTransactions WHERE Hidden = ''N'' AND X_WorkerRole_ID = '+QuotedStr(mRows.BusinessObject[i].GetFieldValueAsString('Parent_ID.ResponsibleRole_ID')));
            mOUTRow.SetFieldValueAsString('BusTransaction_ID', mBusTransaction_ID);
          end;
        end;
        mOUTBO.Save;
        CreateUserXLink(Self.ObjectSpace, Class_ServiceAssemblyForm, Self.OID, Class_OutgoingTransfer, mOUTBO.OID, true);
        mOut_ID:= mOUTBO.OID;
      finally
        mOUTBO.Free;
      end;
      //Vytvoření převodky příjem
      mOutParams:= TNxParameters.Create;
      try
        mParam := mOutParams.GetOrCreateParam(dtString, 'DocQueue_ID');
        mParam.AsString := 'CFJ0000101';
        mParam := mOutParams.GetOrCreateParam(dtString, 'Store_ID');
        mParam.AsString := '5500000101';                                        // sklad servis
        mParam := mOutParams.GetOrCreateParam(dtString, 'SelectedHeader');
        mParam.AsString := mOut_ID;
        mImportManager:= NxCreateDocumentImportManager(Self.ObjectSpace, Class_OutgoingTransfer, Class_IncomingTransfer);
        try
          mImportManager.AddInputDocument(mOut_ID);
          mImportManager.LoadParams(mOutParams);
          mImportManager.Execute;
          mImportManager.OutputDocument.Save;
          mOutputDisplayName:= mImportManager.OutputDocuments[0].GetFieldValueAsString('DisplayName');
          CreateUserXLink(Self.ObjectSpace, Class_ServiceAssemblyForm, Self.OID, Class_IncomingTransfer, mImportManager.OutputDocument.OID, true);
        finally
          mImportManager.Free;
        end;
      finally
        mOutParams.Free;
      end;

      //odeslání notifikačního emailu dispečinku
      mBOMail:= Self.ObjectSpace.CreateObject(Class_EmailSent);
      try
        mBOMail.New;
        mBOMail.Prefill;
        mBOMail.SetFieldValueAsString('EmailAccount_ID', cEmailAccount);
        mBOMail.SetFieldValueAsString('Firm_ID', 'ET10000102');
        mBOMail.SetFieldValueAsInteger('BodySavedAs', 1); //1 - html
        mBOMail.SetFieldValueAsInteger('SentState',cEmailSentState);    //0 - draft
        mBOMailRows:= mBOMail.GetLoadedCollectionMonikerForFieldCode(mBOMail.GetFieldCode('Recipients'));
        mBORec:= mBOMailRows.AddNewObject;
        mBORec.SetFieldValueAsString('Email','servis@odonto.cz');
        mBody:= 'Materiál vrácený dokladem '+ mOutputDisplayName + '<br>';
        for i:= 0 to mList.Count -1 do begin
          mBody:= mBody + mList[i] + '<br>';
        end;
        mBody:= mBody + '<br>' + 'Email vygenerován automatem' + '<br>' + 'ABRA';
        mBOMail.SetFieldValueAsString('Body', mBody);
        mBOMail.SetFieldValueAsString('Subject', 'Smazaný materiál z ML');
        mBOMail.Save;
      finally
        mBOMail.Free;
      end;
    end;
    }
    //ukončení ML
    {
    if mComplete = true then begin

      mBusTransaction_ID:= Self.ObjectSpace.SQLSelectFirstAsString('SELECT ID FROM BusTransactions WHERE Hidden = ''N'' AND X_WorkerRole_ID = '+QuotedStr(Self.GetFieldValueAsString('ResponsibleRole_ID')));
      mBODL:= Self.ObjectSpace.CreateObject(Class_BillOfDelivery);
      try
        mBODL.New;
        mBODL.Prefill;
        mBODL.SetFieldValueAsString('DocQueue_ID', 'BB10000101');
        mBODL.SetFieldValueAsString('Firm_ID', Self.GetFieldValueAsString('ServiceDocument_ID.Firm_ID'));
        mBODL.SetFieldValueAsDateTime('DocDate$DATE', Date);
        mBODL.SetFieldValueAsString('TransportationType_ID', '3000000102');

        mBODLRows:= mBODL.GetLoadedCollectionMonikerForFieldCode(mBODL.GetFieldCode('Rows'));
        mBODLRow:= mBODLRows.AddNewObject;
        mBODLRow.SetFieldValueAsInteger('RowType', 0);
        mBODLRow.SetFieldValueAsString('Text', 'Položky pro montážní list '+Self.GetFieldValueAsString('DisplayName'));
        mBODLRow.SetFieldValueAsString('Division_ID', '3300000101');
        mBODLRow.SetFieldValueAsString('BusTransaction_ID', mBusTransaction_ID);

        for i:= 0 to mRows.Count -1 do begin
          if not(osMarkForDelete in mRows.BusinessObject[i].State) and (mRows.BusinessObject[i].GetFieldValueAsInteger('ItemType') = 1) then begin
            mRows.BusinessObject[i].SetFieldValueAsFloat('QuantityDelivered', mRows.BusinessObject[i].GetFieldValueAsFloat('UnitQuantity'));
            //mRows.BusinessObject[i].SetFieldValueAsString('CommonState', 'Vydán OK');
            mBODLRow:= mBODLRows.AddNewObject;
            mBODLRow.SetFieldValueAsInteger('RowType', 3);
            mBODLRow.SetFieldValueAsString('Store_ID', mRows.BusinessObject[i].GetFieldValueAsString('Store_ID'));
            mBODLRow.SetFieldValueAsString('StoreCard_ID', mRows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID'));
            mBODLRow.SetFieldValueAsFloat('UnitQuantity',  mRows.BusinessObject[i].GetFieldValueAsFloat('UnitQuantity'));
            mBODLRow.SetFieldValueAsString('Division_ID', '3300000101');
            mBODLRow.SetFieldValueAsString('BusTransaction_ID', mBusTransaction_ID);
            mBODLRow.SetFieldValueAsString('Text', Self.GetFieldValueAsString('ServiceDocument_ID')+';'+Self.OID+';'+mRows.BusinessObject[i].OID);
          end;
        end;
        if mBODLRows.Count = 1 then exit;
        mBODL.Save;
        mBOD_ID:= mBODL.OID;
        //NxShowSimpleMessage(BoolToStr(TNxServiceAssemblyForm(Self).ImportExistingBillOfDelivery(mBOD_ID, True, mErrString),true),nil);
        //NxShowSimpleMessage(mErrString, nil);

      finally
        mBODL.Free;
      end;

      mBOSDDoc:= Self.ObjectSpace.CreateObject(Class_ServiceDocumentDoc);
      try
        mBOSDDoc.New;
        mBOSDDoc.Prefill;
        mBOSDDoc.SetFieldValueAsString('DocType', '21');
        mBOSDDoc.SetFieldValueAsString('StoreDoc_ID', mBOD_ID);
        mBOSDDoc.SetFieldValueAsString('Parent_ID', Self.GetFieldValueAsString('ServiceDocument_ID'));
        mBOSDDoc.Save;
      finally
        mBOSDDoc.Free;
      end;
      //Self.SetFieldValueAsInteger('AssemblyState', 3);
    end;
    }
  finally
    mList.Free;
  end;
end;


{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
{procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (AFieldCode = Self.GetFieldCode('AssemblyState')) and (AValue.AsInteger <> AOriginalValue.AsInteger) then begin
    if (Self.GetFieldValueAsDateTime('StartDate$DATE') <= Date) then begin
      Self.SetFieldValueAsDateTime('EndDate$DATE', Date);
    end;
  end;
end;}


{
Vyvolává se po uložení vlastních dat objektu do databáze.
}

procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
  mSDBO: TNxCustomBusinessObject;
begin
  if (Self.DifferentFromOriginal_1('EndDate$DATE')) and (Self.GetFieldValueAsDateTime('EndDate$DATE') >= (Self.GetFieldValueAsDateTime('StartDate$DATE'))) then begin
    mSDBO:= Self.ObjectSpace.CreateObject(Class_ServiceDocument);
    try
      mSDBO.Load(Self.GetFieldValueAsString('ServiceDocument_ID'), nil);
      if not(mSDBO.GetFieldValueAsString('ServiceDocState_ID') = 'C102000000') then    //ukončen
      begin
        mSDBO.SetFieldValueAsDateTime('PromisedDeadLine$DATE', Self.GetFieldValueAsDateTime('EndDate$DATE'));
        mSDBO.Save;
      end;
    finally
      mSDBO.Free;
    end;
  end;
end;

{
Vyvolává se po změně každé položky. A to vždy.
}
procedure _AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
  mRows: TNxCustomBusinessMonikerCollection;
  i: integer;
begin
  if (AFieldCode = Self.GetFieldCode('ResponsibleRole_ID')) and (AValue.AsString <> AOriginalValue.AsString) then
  begin
    mRows:= Self.GetLoadedCollectionMonikerForFieldCode(Self.GetFieldCode('Rows'));
    for i:=0 to mRows.Count -1 do begin
      if mRows.BusinessObject[i].GetFieldValueAsInteger('ItemType') = 0 then begin
        mRows.BusinessObject[i].SetFieldValueAsString('WorkerRole_ID', Self.GetFieldValueAsString('ResponsibleRole_ID'));
      end;
    end;
  end;
end;


{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if osNew in Self.State then
    Self.SetFieldValueAsDateTime('X_CreatedAt$DATE', now);
end;

begin
end.