uses 'abra.cz.servis.pepr.VYP.CreateKoop.Lib_common';

procedure mCreateKOOB(var AOS: TNxCustomObjectSpace; var ADts: TMemoryDataset; var aKOOP_IDs: TStringList);
const
  cKOOB_DocQueue_ID = '3X10000101';  // KOOB
var
  mPLMJobOrdersRoutine, mPLMJobOrdersSN, mPLMJOOutputItem, mPLMCooperation, mRow, mPLMCoopRoutine, mPLMCoopSN: TNxCustomBusinessObject;
  mPLMJobOrdersSN_Rows: TNxCustomBusinessMonikerCollection;
  i: Integer;
begin
  if ADts.Active then begin
    ADts.First;
    while not ADts.Eof do begin
      mPLMJOOutputItem:= AOS.CreateObject(Class_PLMJOOutputItem);
      mPLMJobOrdersRoutine:= AOS.CreateObject(Class_PLMJobOrdersRoutine);
      mPLMCooperation:= AOS.CreateObject(Class_PLMCooperation);
      try
        mPLMJobOrdersRoutine.Load(ADts.FieldByName('JOR_ID').AsString, nil);
        mPLMCooperation.New;
        mPLMCooperation.Prefill;
        mPLMCooperation.SetFieldValueAsString('DocQueue_ID', cKOOB_DocQueue_ID);
        mPLMCooperation.SetFieldValueAsString('Period_ID',  GetPeriodID(AOS, Date()));
        mPLMCooperation.SetFieldValueAsDateTime('AccDate$DATE', Date());
        mPLMCooperation.SetFieldValueAsDateTime('DocDate$DATE', Date());
        mPLMCooperation.SetFieldValueAsString('JobOrder_ID', mPLMJobOrdersRoutine.GetFieldValueAsString('Parent_ID.Owner_ID.Parent_ID'));
        mPLMCooperation.SetFieldValueAsString('Division_ID', mPLMJobOrdersRoutine.GetFieldValueAsString('Parent_ID.Owner_ID.Parent_ID.Division_ID'));
        mPLMCooperation.SetFieldValueAsString('BusOrder_ID', mPLMJobOrdersRoutine.GetFieldValueAsString('Parent_ID.Owner_ID.Parent_ID.BusOrder_ID'));
        mPLMCooperation.SetFieldValueAsString('BusTransaction_ID', mPLMJobOrdersRoutine.GetFieldValueAsString('Parent_ID.Owner_ID.Parent_ID.BusTransaction_ID'));
        mPLMCooperation.SetFieldValueAsString('BusProject_ID', mPLMJobOrdersRoutine.GetFieldValueAsString('Parent_ID.Owner_ID.Parent_ID.BusProject_ID'));
        if CFxOID.IsEmptyOrFull(mPLMJobOrdersRoutine.GetFieldValueAsString('WorkPlace_ID.X_Firm_ID.Firm_ID'))    // aktuální firma z pracoviště
          then mPLMCooperation.SetFieldValueAsString('Firm_ID', mPLMJobOrdersRoutine.GetFieldValueAsString('WorkPlace_ID.X_Firm_ID'))
          else mPLMCooperation.SetFieldValueAsString('Firm_ID', mPLMJobOrdersRoutine.GetFieldValueAsString('WorkPlace_ID.X_Firm_ID.Firm_ID'));
        mPLMCooperation.SetFieldValueAsDateTime('PlanedTakenOffAt$DATE', date());
        mPLMCooperation.SetFieldValueAsDateTime('PlanedReturnedAt$DATE', mPLMCooperation.GetFieldValueAsDateTime('PlanedTakenOffAt$DATE') + mPLMJobOrdersRoutine.GetFieldValueAsFloat('WorkPlace_ID.X_PlaneWorkDay') );
        mPLMCooperation.SetFieldValueAsBoolean('CompletePrices', False);

        // mRows := TNxHeaderBusinessObject(mPLMCooperation).Rows; // mPLMCooperation.GetLoadedCollectionMonikerForFieldCode(mPLMCooperation.GetFieldCode('Rows'));
        mRow := TNxHeaderBusinessObject(mPLMCooperation).Rows.AddNewObject;
        mRow.Prefill;
        mRow.SetFieldValueAsString('JOOutputItem_ID', mPLMJobOrdersRoutine.GetFieldValueAsString('Parent_ID'));
        mRow.SetFieldValueAsFloat('Quantity', mPLMJobOrdersRoutine.GetFieldValueAsFloat('Parent_ID.Quantity'));
        mRow.SetFieldValueAsString('QUnit', mPLMJobOrdersRoutine.GetFieldValueAsString('Parent_ID.QUnit'));

        mPLMCoopRoutine:= mRow.GetLoadedCollectionMonikerForFieldCode(mRow.GetFieldCode('PLMCoopRoutines')).AddNewObject;
        mPLMCoopRoutine.Prefill;
        mPLMCoopRoutine.SetFieldValueAsString('JobOrdersRoutine_ID', mPLMJobOrdersRoutine.OID);

        //mPLMJOOutputItem:= TNxRowBusinessObject(mPLMJobOrdersRoutine).Header.BusinessObject;  // mPLMJOOutputItem:= TNxHeaderBusinessObject(TNxRowBusinessObject(mPLMJobOrdersRoutine).Header.BusinessObject);
        mPLMJOOutputItem.Load(mPLMJobOrdersRoutine.GetFieldValueAsString('Parent_ID'), nil);
        mPLMJobOrdersSN_Rows:= mPLMJOOutputItem.GetLoadedCollectionMonikerForFieldCode(mPLMJOOutputItem.GetFieldCode('PLMJobOrdersSN'));
        for i := 0 to mPLMJobOrdersSN_Rows.Count - 1 do begin
          mPLMJobOrdersSN:= mPLMJobOrdersSN_Rows.BusinessObject[i];
          mPLMCoopSN:= mRow.GetLoadedCollectionMonikerForFieldCode(mRow.GetFieldCode('PLMCoopSN')).AddNewObject;
          mPLMCoopSN.Prefill;
          mPLMCoopSN.SetFieldValueAsString('SN_ID', mPLMJobOrdersSN.OID);
          mPLMCoopSN.SetFieldValueAsFloat('Quantity', mPLMJobOrdersSN.GetFieldValueAsFloat('Quantity'));
          mPLMCoopSN.SetFieldValueAsString('QUnit', mPLMJobOrdersSN.GetFieldValueAsString('QUnit'));
        end;

        mPLMCooperation.Save;
        aKOOP_IDs.Add(mPLMCooperation.OID);
        ADts.Next;
      finally
        mPLMCooperation.Free;
        mPLMJobOrdersRoutine.Free;
        mPLMJOOutputItem.Free;
      end;
    end;
  end;
end;

procedure mGenerujKOOP(Sender: TButton);
var
  mSite: TSiteForm;
  mParentForm: TForm;
  mContext: TNxContext;
  OS: TNxCustomObjectSpace;
  mSQL: string;
  mListStrings: TStrings;
  mSiteList: TNxSiteList;
  mDataset: TMemoryDataset;
  mKOOP_IDs: TStringList;

begin
  if NxMessageBox('Generování kooperací','Chcete vygenerovat kooperace pro označené výrobní příkazy ?',mdConfirm, mdbYesNo, 2, [mdpSystemModal], False, nil) = mrNo then exit;
  if Sender is TComponent then begin
    mSite := TComponent(Sender).Site;
    if Assigned(mSite) then begin
      mParentForm := mSite.GetParentForm;
      mContext := mSite.SiteContext;
      OS := TNxCustomObjectSpace(TDynSiteForm(mSite).BaseObjectSpace);
      mListStrings := TStringList.Create;
      mDataset:= TMemoryDataset.Create(nil);
      mKOOP_IDs:= TStringList.Create;
      OS.StartTransaction(taReadCommited);  // ? bude v jedné transakci ?
      try
        mSiteList:= mSite.List;
        mSiteList.GetSelectedId(mListStrings);
        if (mListStrings.Count > 0) then begin
          try
            // ASI multifunkní tlačítko na dvě kooperace -> obrábění (KOOB) a hromadná (KOO)
            //if koob then begin
              // KOOB - // Vyhledám všechny kooperace z označených vypů, které mají příznak koop and Left(Pracoviště, 1)='4' - a současně již k této operaci neexistuje Kooperace
              mSQL :=
                'Select A.ID AS JOR_ID' + NxCrLf +
                'FROM PLMJobOrdersRoutines A ' + NxCrLf +
                 'JOIN PLMJOOutputItems MI ON MI.ID=A.Parent_ID ' + NxCrLf +
                 'JOIN PLMJONodes N ON N.ID=MI.Owner_ID ' + NxCrLf +
                 'JOIN PLMJobOrders JO ON JO.ID=N.Parent_ID ' + NxCrLf +
                 'JOIN PLMWorkPlaces WP ON WP.ID=A.WorkPlace_ID AND (WP.Code LIKE ' + QuotedStr('4'+'%') + ') ' + NxCrLf +  // nebo  LEFT(WP.Code,1)='+QuotedStr('4')  ? nevím co je rychlejší
                 'JOIN DocQueues DQ ON DQ.ID=JO.DocQueue_ID ' + NxCrLf +
                 'JOIN Periods P ON P.ID=JO.Period_ID ' + NxCrLf +
                 'JOIN SELDAT SD ON JO.ID = SD.OBJ_ID AND SD.SEL_ID = :ASEL_ID ' + NxCrLf +
                 'LEFT JOIN PLMCoopRoutines COOR ON COOR.JobOrdersRoutine_ID = A.ID ' + NxCrLf +
                'WHERE COOR.ID is null AND A.Cooperation = '+QuotedStr('A')+' AND JO.FinishedAt$Date = 0 ' + NxCrLf +
                'order by DQ.Code||cast(JO.OrdNumber as varchar(10))||P.Code';
              CreateGroupedMemoryDataset(OS, mListStrings, mDataset, mSQL);
              mCreateKOOB(OS, mDataset, mKOOP_IDs);
            // else KOO
            //  mSQL:= 'SELECT ' + nxCrLf ;  // selectem vyberu a seřadím označené VYPy do mé SQL tabulky (Dataset) -> asi místo funkce CreateGroupedMemoryDataset - musím upravit svou na Select do vizual tabulky a z této funkce tam doplnit výběry dle id v TStrings
            //  CreateGroupedMemoryDataset(OS, mListStrings, mDataset, mSQL);
            //  mCreateKOO(OS, mDataset, mKOOP_IDs);
            //end;

            // if OS.InTransaction then OS.RollBack; ShowMessage('Test OK');  // PRO TESTOVÁNÍ
            if OS.InTransaction then OS.Commit;
            // TDynSiteForm(mSite).RefresData; nech označené, aby se dalo zkontrolovat vytvoření KOOP nebo jestli zůstane označené RefreshSelectedItemsWith ...
            if (mKOOP_IDs.Count > 0) then ShowFormWithSelected(mSite, Site_PLMCooperations, mKOOP_IDs, 'Vytvořené kooperace k vybraným výrobním příkazům')
                                     else NxShowMessage('Tvorba kooperací', 'U vybraných výrobních příkazů nelze vystavit kooperace. Důvod může být ukončený příkaz nebo již existující kooperace.', mdInformation, false, mParentForm);
          except
            NxShowMessage('Chyba při tvorbě Kooperací', ExceptionMessage, mdError, false, mParentForm);
          end;
        end;
      finally
        if OS.InTransaction then OS.RollBack;
        mListStrings.Free;
        mDataset.Free;
      end;
    end;
  end;
end;


begin
end.