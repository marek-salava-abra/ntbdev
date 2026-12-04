uses '.const';

var
  mAllowedServiceCategory: TStringList;
  mForm: TForm;
  mSCRoll, mRolesRoll, mWorkCategories, mDocQueueRoll, mServiceTypeRoll: TRollComboEdit;
  mDate: TDateTimeEdit;
  mEstimatePrice, mKilometers: TNumEdit;
  mOKBut: TButton;
  mFormResult: integer;

procedure BTKFormDialog(Sender: TComponent; ABO: TNxCustomBusinessObject;);
var
  mSite: TSiteForm;
  mOS: TNxCustomObjectSpace;
  //mForm: TForm;

  mSOBO, mSDBO, mSAFBO, mSAFRow: TNxCustomBusinessObject;
  mSAFRows: TNxCustomBusinessMonikerCollection;

  mAllowedSC, mAllowedRoles: TStringList;
  mTOpenDyn: TOpenDynSite;
  mRequest: TNxCustomSiteRequest;
  mSD_ID: string;
  mToInvoiceType: integer;
  mIsElectricalWorkCard: boolean;
begin
  mSite:= Sender.Site;
  mOS:= mSite.BaseObjectSpace;
  mFormResult:= 0;
  mIsElectricalWorkCard:= false;

  mAllowedSC:= TStringList.Create;
  mAllowedRoles:= TStringList.Create;
  mAllowedServiceCategory:= TStringList.Create;
  mSOBO:= ABO;

  try
    //mAllowedSC.CommaText:= 'ATT3000101,MX34000101,NX34000101,YB15000101,ZB15000101,H7N4100101';
    mAllowedSC.CommaText:='GIW4100101,HIW4100101,EIW4100101,FIW4100101,IIW4100101';
    mOS.SQLSelect('SELECT SecurityRole_ID FROM ServiceWorkSpaces2 WHERE Parent_ID = ''1000000101'' ', mAllowedRoles);

    try
      mForm:= TForm.Create(mSite);
      mForm.Name:= 'NewBTKForm';
      mForm.Caption:= 'Nové BTK';
      mForm.Position := poScreenCenter;
      mForm.Width:= 350;
      mForm.Height:= 450;

      CreateLabel(mForm, 'Typ serv. případu:',  10, 1);
      CreateLabel(mForm, 'Řada dokladů:',       10, 2);
      CreateLabel(mForm, 'Datum serv. listu:',  10, 3);
      CreateLabel(mForm, 'Odhad ceny:',         10, 4);
      CreateLabel(mForm, 'Technik:',            10, 5);
      CreateLabel(mForm, 'Odbornost:',          10, 6);
      CreateLabel(mForm, 'Servisní výjezd:',    10, 7);
      CreateLabel(mForm, 'Počet km:',           10, 8);

      mServiceTypeRoll:= CreateComboRoll(mForm, 110, 1, 0, Roll_ServiceTypes, 'Code', '');
      mDocQueueRoll:= CreateComboRoll(mForm,    110, 2, 1, Roll_DocQueues, 'Code', 'A510000101,CFQ0000101');
      mDate:=       CreateDateTimeEdit(mForm,   110, 3, 2);
      mEstimatePrice:=  CreateTNumEdit(mForm,   110, 4, 3);
      mRolesRoll:=  CreateComboRoll(mForm,      110, 5, 4, Roll_SecurityRoles, 'Name', mAllowedRoles.Text);
      mWorkCategories:= CreateComboRoll(mForm,  110, 6, 5, Roll_ServiceWorkCategories, 'Name', mAllowedServiceCategory.Text);
      mSCRoll:=     CreateComboRoll(mForm,      110, 7, 6, Roll_StoreCards, 'Name', mAllowedSC.Text);
      mKilometers:=  CreateTNumEdit(mForm,      110, 8, 7);


      mOKBut:= CreateButton(mForm, 'OK',         20, 10, 0);
      CreateButton(mForm, 'Cancel',             200, 10, mrCancel);

      mRolesRoll.OnChange:= @changeAllowedCategory;
      mOKBut.OnClick:= @mOKButtonOnClick;
      mOKBut.Default:= true;
      mDate.DateTime:= Now;

      mForm.ShowModal(mSite);
      //mFormResult := mForm.ShowModal(mSite);

      if mForm.ModalResult = mrOk then begin

        if mDocQueueRoll.DataText = 'CFQ0000101' then
          mToInvoiceType:= 1
        else
          mToInvoiceType:= 0;

        mSDBO:= mOS.CreateObject(Class_ServiceDocument);
        try
          mSDBO.New;
          mSDBO.Prefill;
          mSDBO.SetFieldValueAsString('ServiceType_ID', mServiceTypeRoll.DataText);
          mSDBO.SetFieldValueAsString('DocQueue_ID', mDocQueueRoll.DataText);
          mSDBO.SetFieldValueAsString('Division_ID', '3300000101'); //servisní středisko
          mSDBO.SetFieldValueAsString('ServicedObject_ID', mSOBO.OID);
          mSDBO.SetFieldValueAsDateTime('PromisedDeadLine$DATE' , mDate.DateTime);
          mSDBO.SetFieldValueAsFloat('EstimatedPrice', mEstimatePrice.Value);
          mSDBO.SetFieldValueAsString('ServiceDocState_ID', 'B102000000'); //Potvrzen/ v procesu
          mSDBO.SetFieldValueAsInteger('GuarantyRepair', 1); //NE
          mSDBO.Save;
          mSD_ID:= mSDBO.OID;
        finally
          mSDBO.Free;
        end;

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
      end;
    finally
      mForm.Free;
    end;
  finally
    mAllowedSC.Free;
    mAllowedRoles.Free;
    mSOBO.Free;
  end;
end;


procedure changeAllowedCategory(Sender: TComponent);
var
  mSite: TSiteForm;
begin
  mSite:= Sender.Site;
  mAllowedServiceCategory.Clear;
  mSite.BaseObjectSpace.SQLSelect('SELECT Parent_ID FROM ServiceWorkCategories2 WHERE Role_ID = '+QuotedStr(mRolesRoll.DataText), mAllowedServiceCategory);
  //NxShowSimpleMessage(mAllowedServiceCategory.text, mSite);
  mWorkCategories.Parameters.Clear;
  mWorkCategories.DataText:= '';
  mWorkCategories.Parameters.Add('_Allowed=' + mAllowedServiceCategory.text);
end;

procedure mOKButtonOnClick(Sender:TForm);
begin
  if (mDate.DateTime = 0)
    or (mEstimatePrice.Value = 0)
    or (NxIsEmptyOID(mRolesRoll.DataText))
    or (NxIsEmptyOID(mWorkCategories.DataText))
    or (not(NxIsEmptyOID(mSCRoll.DataText)) and (mKilometers.Value = 0)) then
  begin
    NxShowSimpleMessage('Nelze pokračovat, nejsou vyplněny veškeré položky', Sender.Site);
  end else begin
    mForm.ModalResult:= mrOk;
  end;
end;



function CreateUserXLink(AOS: TNxCustomObjectSpace; ASourceCLSID, ASource_ID, ADestinationCLSID, ADestination_ID: string; ADisplayAsSystem: boolean):boolean;
var
  mUserXLink: TNxCustomBusinessObject;
begin
  Result:= False;
  mUserXLink := AOS.CreateObject(Class_UserXLink);
  try
    mUserXLink.New;
    mUserXLink.Prefill;
    mUserXLink.SetFieldValueAsString('SourceCLSID', ASourceCLSID);
    mUserXLink.SetFieldValueAsString('Source_ID', ASource_ID);
    mUserXLink.SetFieldValueAsString('DestinationCLSID', ADestinationCLSID);
    mUserXLink.SetFieldValueAsString('Destination_ID', ADestination_ID);
    mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', ADisplayAsSystem);
    mUserXLink.Save;
    Result:= true;
  finally
    mUserXLink.Free;
  end;
end;



function GetAssortmentDiscount(AOS: TNxCustomObjectSpace; AID, AFirmID: string;): Extended;
var
  mDiscountID, mParentID : string;
  mCounter: integer;
begin
  mCounter:= 0;
  mParentID:= '';
  repeat
    mDiscountID:= AOS.SQLSelectFirstAsString(
      ' SELECT FAD.ID FROM FirmAssortmentDiscounts FAD '+
      ' JOIN StoreAssortmentGroups SAG ON SAG.ID = FAD.StoreAssortmentGroup_ID '+
      //' JOIN BusProjects BP ON BP.Firm_ID = FAD.Parent_ID '+
      ' WHERE FAD.Parent_ID = '+QuotedStr(AFirmID)+
      ' AND SAG.ID = '+QuotedStr(AID)+
      ' AND FAD.Discount > 0 ');
    if not(NxIsEmptyOID(mDiscountID)) then begin
      Result:= AOS.SQLSelectFirstAsExtended(' SELECT Discount FROM FirmAssortmentDiscounts WHERE ID = '+QuotedStr(mDiscountID));
      exit;
    end;
    mParentID:= AOS.SQLSelectFirstAsString('SELECT Parent_ID FROM StoreAssortmentGroups WHERE Hidden = ''N'' AND ID = '+QuotedStr(AID));
    AID:= mParentID;
    mCounter:= mCounter + 1;
  until not(NxIsEmptyOID(mParentID)) or not(NxIsEmptyOID(mDiscountID)) or (NxIsEmptyOID(mDiscountID) and NxIsEmptyOID(mParentID)) or (mCounter = 10);
end;


function GetStoreCard_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM StoreCards WHERE Code like ''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:='';
  finally
    mList.Free;
  end;
end;

function GetDiscount(AOS : TNxCustomObjectSpace; aCode, bCode : string) : Extended;
const
  cSQL = 'SELECT Discount FROM DEALERDISCOUNTS2 WHERE Parent_ID=''%s'' and DealerCategory_ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode, bCode]), mList);
    if mList.Count > 0 then
      Result := NxIBStrToFloat(mList.Strings[0])
      else Result:=0;
  finally
    mList.Free;
  end;
end;


procedure CreateTransferToTech(Sender: TComponent; Index: integer);
var
  mSAFBO, mINBO, mOUTBO, mOUTRow, mSAFRow: TNxCustomBusinessObject;
  mSAFRows, mINRows, mOUTRows: TNxCustomBusinessMonikerCollection;
  mOS: TNxCustomObjectSpace;
  mSite: TSiteForm;
  mOutParams: TNxParameters;
  mParam: TNxParameter;
  mImportManager: TNxDocumentImportManager;
  mOut_ID, mSAF_ID, mBusTransaction_ID, mTechStore_ID, mOUTStore_ID, mINStore_ID, mIN_ID, mStoreCard_ID, mOUTDocQueue_ID, mStoreList: string;
  mList, mSAFIDs: TStringList;
  i, j, k: integer;
  mForm: TForm;
  mLabelStore, mLabelDestination: TLabel;
  mStoreComboRoll: TRollComboEdit;
  mButOK, mButCancel: TButton;
begin
  mSite:= Sender.Site;
  mOS:= TDynSiteForm(mSite).BaseObjectSpace;

  mStoreList:= '';
  mSAFBO:= mOS.CreateObject(Class_ServiceAssemblyForm);
  mOUTBO:= mOS.CreateObject(Class_OutgoingTransfer);
  mSAFIDs:= TStringList.Create;
  try
    if TDynSiteForm(mSite).CurrentObject.CLSID = Class_ServiceDocument then begin
      mOS.SQLSelect(' SELECT ID FROM ServiceAssemblyForms WHERE ServiceDocument_ID = '+QuotedStr(TDynSiteForm(mSite).CurrentObject.OID), mSAFIDs);
    end else begin
      mSAFIDs.Add(TDynSiteForm(mSite).CurrentObject.OID);
    end;

    for j:= 0 to mSAFIDs.Count -1 do begin
      mSAFBO.Load(mSAFIDs[j], nil);
      mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));
      for i:= 0 to mSAFRows.Count -1 do begin
        if not(NxIsEmptyOID(mSAFRows.BusinessObject[i].GetFieldValueAsString('Store_ID'))) and (mSAFRows.BusinessObject[i].GetFieldValueAsInteger('ItemType') = 1) then begin
          mStoreList:= mStoreList + mSAFRows.BusinessObject[i].GetFieldValueAsString('Store_ID.Code') + ', ';
        end;
      end;
    end;

    mForm:= TForm.Create(mSite);
    mForm.Caption := 'Vyberte cílový sklad';
    mForm.Width := 400;
    mForm.Height := 200;
    mForm.Position := poScreenCenter;

    mLabelDestination:= CreateLabel(mForm, 'Cílový sklad:', 10, 1);
    mStoreComboRoll := CreateComboRoll(mForm, 110, 1, 0, Roll_Stores, 'Code', '');

    mLabelStore := TLabel.Create(mForm);
    with mLabelStore do begin
      Parent := mForm;
      Caption := 'Současné sklady: '+mStoreList;
      Left := 10;
      Top := 2 * 30 + 3;
      Width := 300;
      Height := 13;
    end;

    //mLabelStore:= CreateLabel(mForm, 'Současné sklady: '+mStoreList, 10, 2);

    // OK Button
    mButOK := TButton.Create(mForm);
    mButOK.Parent := mForm;
    mButOK.Caption := 'OK';
    mButOK.Left := mForm.ClientWidth div 2 - 80;
    mButOK.Top := 100;
    mButOK.Width := 75;
    mButOK.ModalResult := mrOk;

    // Cancel Button
    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Cancel';
    mButCancel.Left := mForm.ClientWidth div 2 + 5;
    mButCancel.Top := 100;
    mButCancel.Width := 75;
    mButCancel.ModalResult := mrCancel;

    if mForm.ShowModal(mSite) = mrOk then begin
      for i:= 0 to mSAFIDs.Count -1 do begin
        mSAFBO.Load(mSAFIDs[i], nil);
        mOUTBO.New;
        mOUTBO.Prefill;

        mOUTBO.SetFieldValueAsString('DocQueue_ID', 'BD10000101');
        mOUTBO.SetFieldValueAsDateTime('DocDate$DATE', Date);
        mOUTBO.SetFieldValueAsString('Firm_ID', 'ET10000102'); //Schafferova spol.

        mOUTRows:= mOUTBO.GetLoadedCollectionMonikerForFieldCode(mOUTBO.GetFieldCode('Rows'));
        mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));

        for j:= 0 to mSAFRows.Count -1 do begin
          mSAFRow:= mSAFRows.BusinessObject[j];
          if mSAFRow.GetFieldValueAsString('Store_ID') = mStoreComboRoll.DataText then continue;

          if (mSAFRow.GetFieldValueAsInteger('ItemType') = 1) then begin
            mOUTRow:= mOUTRows.AddNewObject;
            mOUTRow.SetFieldValueAsInteger('RowType', 3);
            mOUTRow.SetFieldValueAsString('Store_ID', mSAFRow.GetFieldValueAsString('Store_ID')); //aktuální sklad ML
            mOUTRow.SetFieldValueAsString('StoreCard_ID', mSAFRow.GetFieldValueAsString('StoreCard_ID'));
            mOUTRow.SetFieldValueAsFloat('UnitQuantity', mSAFRow.GetFieldValueAsFloat('UnitQuantity'));
            mOUTRow.SetFieldValueAsString('Division_ID', '3300000101');
            mBusTransaction_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM BusTransactions WHERE Hidden = ''N'' AND X_WorkerRole_ID = '+QuotedStr(mSAFBO.GetFieldValueAsString('ResponsibleRole_ID')));
            mOUTRow.SetFieldValueAsString('BusTransaction_ID', mBusTransaction_ID);
          end;
        end;
        if mOUTRows.Count = 0 then Continue;

        mOUTBO.Save;
        CreateUserXLink(mOS, Class_ServiceAssemblyForm, mSAFBO.OID, Class_OutgoingTransfer, mOUTBO.OID, true);
        mSAF_ID:= mSAFBO.OID;
        mOut_ID:= mOUTBO.OID;
      end;

      mOutParams:= TNxParameters.Create;
      try
        mParam := mOutParams.GetOrCreateParam(dtString, 'DocQueue_ID');
        mParam.AsString := 'AD10000101';  //PPTech
        mParam := mOutParams.GetOrCreateParam(dtString, 'Store_ID');
        mParam.AsString := mStoreComboRoll.DataText;
        mParam := mOutParams.GetOrCreateParam(dtString, 'SelectedHeader');
        mParam.AsString := mOut_ID;
        mImportManager:= NxCreateDocumentImportManager(mOS, Class_OutgoingTransfer, Class_IncomingTransfer);
        try
          mImportManager.AddInputDocument(mOut_ID);
          mImportManager.LoadParams(mOutParams);
          mImportManager.Execute;
          mImportManager.OutputDocument.Save;
          mIN_ID:= mImportManager.OutputDocument.OID;
          CreateUserXLink(mOS, Class_ServiceAssemblyForm, mSAF_ID, Class_IncomingTransfer, mImportManager.OutputDocument.OID, true);
        finally
          mImportManager.Free;
        end;
      finally
        mOutParams.Free;
      end;

      try
        mSAFBO.Load(mSAF_ID, nil);

        mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));
        for j:=0 to mSAFRows.Count -1 do begin
          if (mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ItemType') = 1) {and (mSAFRows.BusinessObject[j].GetFieldValueAsString('Store_ID') = '5500000101')} then begin
            mStoreCard_ID:= mOS.SQLSelectFirstAsString(
              ' SELECT SD2.StoreCard_ID FROM StoreDocuments2 SD2 '+
              ' WHERE SD2.Parent_ID ='+QuotedStr(mIN_ID)+
              ' AND SD2.StoreCard_ID = '+QuotedStr(mSAFRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID')));
            if not(NxIsEmptyOID(mStoreCard_ID)) then begin
              mSAFRows.BusinessObject[j].SetFieldValueAsString('Store_ID', mStoreComboRoll.DataText);  //TODO nastavit logiku propojení technik - sklad
            end;
          end;
        end;
        mSAFBO.Save;
      except
        NxShowSimpleMessage('nepodařilo se změnit sklady na montážním listě.', mSite);
        exit;
      end;

      if not(NxIsEmptyOID(mIN_ID)) then NxShowSimpleMessage('Materiál přeskladněn.', mSite);
    end;
  finally
    mSAFBO.Free;
    mOUTBO.Free;
  end;

  {
  if (Index = 0) and (NxMessageBox('Dotaz', 'Přejete si u vybraných dokladů přeskladnit materiál ze servisního skladu na sklady techniků?', mdConfirm, mdbYesNo, mrNo, nil, False, nil) = mrYes) then begin
    mList:= TStringList.Create;
    mSAFIDs:= TStringList.Create;
    TDynSiteForm(mSite).FillListWithSelectedRows(mList);
    try
      for i:=0 to mList.Count -1 do begin
        if TDynSiteForm(mSite).CurrentObject.CLSID = Class_ServiceDocument then begin
          mOS.SQLSelect(' SELECT ID FROM ServiceAssemblyForms WHERE ServiceDocument_ID = '+QuotedStr(mList[i]), mSAFIDs);
        end else begin
          mSAFIDs.AddStrings(mList);
        end;
        for k:= 0 to mSAFIDs.Count -1 do begin
          //vytvoření převodky výdej
          mOUTBO:= mOS.CreateObject(Class_OutgoingTransfer);
          mSAFBO:= mOS.CreateObject(Class_ServiceAssemblyForm);
          try



            mOUTBO.SetFieldValueAsString('DocQueue_ID', mOUTDocQueue_ID);
            mTechStore_ID:= mSAFBO.GetFieldValueAsString('ResponsibleRole_ID.X_Store_ID');




    finally
      mIN_ID:= '';
      mSAFIDs.Free;
      mList.Free;
    end;
  end;
  if (index = 1) and (NxMessageBox('Dotaz',
      'Přejete si u dokladu '+TDynSiteForm(mSite).CurrentObject.GetFieldValueAsString('DisplayName')+
      ' přeskladnit materiál zpět na centrální sklad?', mdConfirm, mdbYesNo, mrNo, nil, False, nil) = mrYes) then
  begin
    mSAFIDs:= TStringList.Create;
    try
      if TDynSiteForm(mSite).CurrentObject.CLSID = Class_ServiceDocument then begin
        mOS.SQLSelect(' SELECT ID FROM ServiceAssemblyForms WHERE ServiceDocument_ID = '+QuotedStr(TDynSiteForm(mSite).CurrentObject.OID), mSAFIDs);
      end else begin
        mSAFIDs.Add(TDynSiteForm(mSite).CurrentObject.OID);
      end;
      for k:= 0 to mSAFIDs.Count -1 do begin
        //vytvoření převodky výdej
        mOUTBO:= mOS.CreateObject(Class_OutgoingTransfer);
        mSAFBO:= mOS.CreateObject(Class_ServiceAssemblyForm);
        try
          mOUTBO.New;
          mOUTBO.Prefill;

          mOUTBO.SetFieldValueAsDateTime('DocDate$DATE', Date);
          mOUTBO.SetFieldValueAsString('Firm_ID', 'ET10000102'); //Schafferova spol.
          mOUTRows:= mOUTBO.GetLoadedCollectionMonikerForFieldCode(mOUTBO.GetFieldCode('Rows'));

          mSAFBO.Load(mSAFIDs[k], nil);
          mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));

          for j:= 0 to mSAFRows.Count -1 do begin
            if mSAFRows.BusinessObject[j].GetFieldValueAsString('Store_ID') = '5500000101' then continue;  //centrální sklad
            if (mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ItemType') = 1) then begin
              mOUTRow:= mOUTRows.AddNewObject;
              mOUTRow.SetFieldValueAsInteger('RowType', 3);
              mOUTRow.SetFieldValueAsString('Store_ID', mSAFRows.BusinessObject[j].GetFieldValueAsString('Store_ID')); //aktuální sklad ML
              mOUTRow.SetFieldValueAsString('StoreCard_ID', mSAFRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID'));
              mOUTRow.SetFieldValueAsFloat('UnitQuantity', mSAFRows.BusinessObject[j].GetFieldValueAsFloat('UnitQuantity'));
              mOUTRow.SetFieldValueAsString('Division_ID', '3300000101');
              mBusTransaction_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM BusTransactions WHERE Hidden = ''N'' AND X_WorkerRole_ID = '+QuotedStr(mSAFBO.GetFieldValueAsString('ResponsibleRole_ID')));
              mOUTRow.SetFieldValueAsString('BusTransaction_ID', mBusTransaction_ID);
            end;
          end;
          mOUTBO.SetFieldValueAsString('DocQueue_ID', 'BFJ0000101'); //PRV-TECH

          if mOUTRows.Count = 0 then begin
            NxShowSimpleMessage('Nejsou žádné položky k přeskladnění, ukončuji.', mSite);
            exit;
          end;

          mOUTBO.Save;
          CreateUserXLink(mOS, Class_ServiceAssemblyForm, mSAFBO.OID, Class_OutgoingTransfer, mOUTBO.OID, true);
          mSAF_ID:= mSAFBO.OID;
          mOut_ID:= mOUTBO.OID;
        finally
          mOUTBO.Free;
          mSAFBO.Free;
        end;

        mOutParams:= TNxParameters.Create;
        try
          mParam := mOutParams.GetOrCreateParam(dtString, 'DocQueue_ID');
          mParam.AsString := 'AD10000101';  //Převodka příjem Servis
          mParam := mOutParams.GetOrCreateParam(dtString, 'Store_ID');
          mParam.AsString := '5500000101';       //centrální sklad
          mParam := mOutParams.GetOrCreateParam(dtString, 'SelectedHeader');
          mParam.AsString := mOut_ID;
          mImportManager:= NxCreateDocumentImportManager(mOS, Class_OutgoingTransfer, Class_IncomingTransfer);
          try
            mImportManager.AddInputDocument(mOut_ID);
            mImportManager.LoadParams(mOutParams);
            mImportManager.Execute;
            mImportManager.OutputDocument.Save;
            mIN_ID:= mImportManager.OutputDocument.OID;
            CreateUserXLink(mOS, Class_ServiceAssemblyForm, mSAF_ID, Class_IncomingTransfer, mImportManager.OutputDocument.OID, true);
          finally
            mImportManager.Free;
          end;
        finally
          mOutParams.Free;
        end;

        mSAFBO:= mOS.CreateObject(Class_ServiceAssemblyForm);
        try
          mSAFBO.Load(mSAF_ID, nil);
          mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));
          for j:=0 to mSAFRows.Count -1 do begin
            if (mSAFRows.BusinessObject[j].GetFieldValueAsInteger('ItemType') = 1) and (mSAFRows.BusinessObject[j].GetFieldValueAsString('Store_ID') <> '5500000101') then begin
              mStoreCard_ID:= mOS.SQLSelectFirstAsString(
                  ' SELECT SD2.StoreCard_ID FROM StoreDocuments2 SD2 '+
                  ' WHERE SD2.Parent_ID ='+QuotedStr(mIN_ID)+
                  ' AND SD2.StoreCard_ID = '+QuotedStr(mSAFRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID')));
              if not(NxIsEmptyOID(mStoreCard_ID)) then begin
                mSAFRows.BusinessObject[j].SetFieldValueAsString('Store_ID', '5500000101');
              end;
            end;
          end;
          mSAFBO.Save;
        finally
          mSAFBO.free;
        end;
      end;
      if not(NxIsEmptyOID(mIN_ID)) then NxShowSimpleMessage('Materiál přeskladněn.', mSite);
    finally
      mSAFIDs.Free;
      mIN_ID:= '';
    end;
  end;    }
end;


procedure exeCreateMaterialOutput(Sender: TComponent);
var
  mOS: TNxCustomObjectSpace;
  mSite: TDynSiteForm;
  mSLBO, mSAFBO: TNxCustomBusinessObject;
  mList: TStringList;
  mErrorLog, mErr:string;
  i: integer;
begin
  mSite:= Sender.DynSite;
  mOS:= mSite.BaseObjectSpace;
  mSLBO:= mSite.CurrentObject;
  mList:= TStringList.Create;
  try
    if TDynSiteForm(mSite).CurrentObject.CLSID = Class_ServiceDocument then begin
      mOS.SQLSelect(' SELECT ID FROM ServiceAssemblyForms WHERE AssemblyState <> 3 AND ServiceDocument_ID = '+QuotedStr(mSLBO.OID), mList);
    end;
    if TDynSiteForm(mSite).CurrentObject.CLSID = Class_ServiceAssemblyForm then begin
      mList.Add(mSLBO.OID);
    end;
    if NxMessageBox('Dotaz', 'Přejete si vydat materiál pro '+mSLBO.DisplayName+'?', mdConfirm, mdbYesNo, mrYes, nil, false, mSite) = mrYes then begin
      for i:= 0 to mList.Count -1 do begin
        mSAFBO:= mOS.CreateObject(Class_ServiceAssemblyForm);
        try
          mSAFBO.Load(mList[0], nil);
          if NxIsEmptyOID(createStoreOutput(mSAFBO, mErr)) then begin
            NxShowSimpleMessage('Nepodařilo se vydat materiál. Ukončuji' + mErr, mSite);
            exit;
          end else begin
            //mSAFBO.SetFieldValueAsString('CommonState', 'Vydán OK');
            mSAFBO.SetFieldValueAsInteger('AssemblyState', 3);
            mSAFBO.Save;
            NxShowSimpleMessage('Dodací list vytvořen.', mSite);
          end;
        finally
          mSAFBO.Free;
        end;
      end;
    end;
  finally
    mList.Free;
  end;
end;



function createStoreOutput(var ABO: TNxCustomBusinessObject; var mErrorLog:String): string;
var
  mBODL, mBODLRow, mBOSDDoc, mBatchBO, mDocRowBatch: TNxCustomBusinessObject;
  mBODLRows, mABORows, mDocRowBatches: TNxCustomBusinessMonikerCollection;
  mBusTransaction_ID, mBOD_ID, mStoreBatch_ID: String;
  i, j: integer;
begin
  try
  Result:= '';
  mBusTransaction_ID:= ABO.ObjectSpace.SQLSelectFirstAsString('SELECT ID FROM BusTransactions WHERE Hidden = ''N'' AND X_WorkerRole_ID = '+QuotedStr(ABO.GetFieldValueAsString('ResponsibleRole_ID')));
  mBODL:= ABO.ObjectSpace.CreateObject(Class_BillOfDelivery);
  try
    mBODL.New;
    mBODL.Prefill;
    mBODL.SetFieldValueAsString('DocQueue_ID', 'BB10000101');
    mBODL.SetFieldValueAsString('Firm_ID', ABO.GetFieldValueAsString('ServiceDocument_ID.Firm_ID'));
    mBODL.SetFieldValueAsDateTime('DocDate$DATE', Date);
    mBODL.SetFieldValueAsString('TransportationType_ID', '3000000102');

    mBODLRows:= mBODL.GetLoadedCollectionMonikerForFieldCode(mBODL.GetFieldCode('Rows'));
    mBODLRow:= mBODLRows.AddNewObject;
    mBODLRow.SetFieldValueAsInteger('RowType', 0);
    mBODLRow.SetFieldValueAsString('Text', 'Položky pro montážní list '+ABO.GetFieldValueAsString('DisplayName')+':');
    mBODLRow.SetFieldValueAsString('Division_ID', '3300000101');
    mBODLRow.SetFieldValueAsString('BusTransaction_ID', mBusTransaction_ID);

    mABORows:= ABO.GetLoadedCollectionMonikerForFieldCode(ABO.GetFieldCode('Rows'));
    for i:= 0 to mABORows.Count -1 do begin
      if not(osMarkForDelete in mABORows.BusinessObject[i].State)
        and (mABORows.BusinessObject[i].GetFieldValueAsInteger('ItemType') = 1)
        and (mABORows.BusinessObject[i].getFieldValueAsFloat('QuantityDelivered') < mABORows.BusinessObject[i].GetFieldValueAsFloat('Quantity')) then
      begin
        mABORows.BusinessObject[i].SetFieldValueAsFloat('QuantityDelivered', mABORows.BusinessObject[i].GetFieldValueAsFloat('Quantity'));
        mABORows.BusinessObject[i].SetFieldValueAsString('CommonState', 'Vydán OK');
        mBODLRow:= mBODLRows.AddNewObject;
        mBODLRow.SetFieldValueAsInteger('RowType', 3);
        mBODLRow.SetFieldValueAsString('Store_ID', mABORows.BusinessObject[i].GetFieldValueAsString('Store_ID'));
        mBODLRow.SetFieldValueAsString('StoreCard_ID', mABORows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID'));
        mBODLRow.SetFieldValueAsString('QUnit', mABORows.BusinessObject[i].GetFieldValueAsString('QUnit'));
        mBODLRow.SetFieldValueAsFloat('UnitQuantity',  mABORows.BusinessObject[i].GetFieldValueAsFloat('Quantity'));
        mBODLRow.SetFieldValueAsString('Division_ID', '3300000101');
        mBODLRow.SetFieldValueAsString('BusTransaction_ID', mBusTransaction_ID);
        mBODLRow.SetFieldValueAsString('Text', ABO.GetFieldValueAsString('ServiceDocument_ID')+';'+ABO.OID+';'+mABORows.BusinessObject[i].OID);

        if not(NxIsEmptyOID(mABORows.BusinessObject[i].GetFieldValueAsString('StoreBatch_ID'))) then begin
          mDocRowBatches:= mBODLRow.GetLoadedCollectionMonikerForFieldCode(mBODLRow.GetFieldCode('DocRowBatches'));
          mDocRowBatch:= mDocRowBatches.AddNewObject;
          mDocRowBatch.SetFieldValueAsBoolean('NewBatch', false);
          mDocRowBatch.SetFieldValueAsString('StoreBatch_ID', mABORows.BusinessObject[i].GetFieldValueAsString('StoreBatch_ID'));
          mDocRowBatch.SetFieldValueAsFloat('UnitQuantity', mABORows.BusinessObject[i].GetFieldValueAsFloat('UnitQuantity'));
        end;
      end;
    end;
    if mBODLRows.Count = 1 then begin
      //NxShowSimpleMessage('Only one row', nil);
      exit;
    end;

    mBODL.Save;
    mBOD_ID:= mBODL.OID;
  finally
    mBODL.Free;
  end;

  mBODL:= ABO.ObjectSpace.CreateObject(Class_BillOfDelivery);
  try
    mBODL.Load(mBOD_ID, nil);
    mBODL.SetFieldValueAsString('MasterDocCLSID', 'BCHF52UGXCO4H5MIAQVY5P3ZOC');
    mBODL.SetFieldValueAsString('MasterDocument_ID', ABO.GetFieldValueAsString('ServiceDocument_ID'));
    mBODL.Save;
  finally
    mBODL.Free;
  end;

  mBOSDDoc:= ABO.ObjectSpace.CreateObject(Class_ServiceDocumentDoc);
  try
    mBOSDDoc.New;
    mBOSDDoc.Prefill;
    mBOSDDoc.SetFieldValueAsString('DocType', '21');
    mBOSDDoc.SetFieldValueAsString('StoreDoc_ID', mBOD_ID);
    mBOSDDoc.SetFieldValueAsString('Parent_ID', ABO.GetFieldValueAsString('ServiceDocument_ID'));
    mBOSDDoc.Save;
  finally
    mBOSDDoc.Free;
    Result:= mBOD_ID;
  end;
  except
    NxShowSimpleMessage(ExceptionMessage, nil);
  end;
end;

function GetBusOrderID(AOS: TNxCustomObjectSpace; AResponsibleRole_ID, AStore_ID, AMainRole_ID: string;):string;
var
  mBusOrder_ID: string;
begin
  mBusOrder_ID:= '';
  if not(NxIsEmptyOID(AStore_ID)) then begin
    mBusOrder_ID:= AOS.SQLSelectFirstAsString(
      ' SELECT BO.ID FROM BusTransactions BO '+
      ' JOIN SecurityRoles SR ON SR.ID = BO.X_WorkerRole_ID '+
      ' JOIN Stores ST ON ST.ID = SR.X_Store_ID '+
      ' WHERE ST.ID = '+QuotedStr(AStore_ID));
  end;
  if not(NxIsEmptyOID(AResponsibleRole_ID)) and (NxIsEmptyOID(mBusOrder_ID))then begin
    mBusOrder_ID:= AOS.SQLSelectFirstAsString('SELECT BO.ID FROM BusTransactions BO WHERE BO.X_WorkerRole_ID='+QuotedStr(AResponsibleRole_ID));
  end;
  if not(NxIsEmptyOID(AMainRole_ID)) and NxIsEmptyOID(mBusOrder_ID) then begin
    mBusOrder_ID:= AOS.SQLSelectFirstAsString('SELECT BO.ID FROM BusTransactions BO WHERE BO.X_WorkerRole_ID='+QuotedStr(AMainRole_ID));
  end;
  Result:= mBusOrder_ID;
end;

procedure correctServiceDocument(Sender: TComponent);
var
  mSite: TDynSiteForm;
  mOS: TNxCustomObjectSpace;
  mSLBO: TNxCustomBusinessObject;
begin
  mSite:= Sender.DynSite;
  mOS:= mSite.BaseObjectSpace;
  mSLBO:= mSite.CurrentObject;
  try
    mSLBO.SetFieldValueAsString('ServiceDocState_ID', 'D102000000');
    mSLBO.Save;
  finally
    mSLBO.Free;
  end;
end;

function GetFilePathToSL(AOS: TNxCustomObjectSpace; AServiceAssemblyForm_ID: string;): string;
var
  mSAFBO: TNxCustomBusinessObject;
  mFileName, mFullPath: string;
begin
  mSAFBO:= AOS.CreateObject(Class_ServiceAssemblyForm);
  try
    mSAFBO.Load(AServiceAssemblyForm_ID, nil);
    mFileName:= mSAFBO.GetFieldValueAsString('ServiceDocument_ID.DisplayName');
    mFileName:= NxSearchReplace(mFileName, '/', '-', [srAll]);
    mFileName:= mFileName + '.pdf';
    mFullPath:= GetServiceDocFolderPath + mFileName;
    Result:= mFullPath;
  finally
    mSAFBO.Free;
  end;
end;

function GetServiceDocFolderPath():String;
var
  mPath1, mPath2, mPath3: string;
begin
  mPath1:= '\\ts2\datastor\mont_listy';
  mPath2:= 'E:\dokumenty\mont_listy';
  mPath3:= 'E:\SCHAFFEROVA\DOKUMENTY\mont_listy';
  if DirectoryExists(mPath1) then Result:= mPath1;
  if DirectoryExists(mPath2) then Result:= mPath2;
  if DirectoryExists(mPath3) then Result:= mPath3;
end;

function GetEmailAddress(ABO: TNxCustomBusinessObject): string;
var
  mList: TStringList;
begin
  Result:= '';
  mList:= TStringList.Create;
  try
    if (NxIsValidEMail(ABO.GetFieldValueAsString('FirmOffice_ID.ElectronicAddress_ID.Email'), false)) then
      mList.Add(ABO.GetFieldValueAsString('FirmOffice_ID.ElectronicAddress_ID.Email'));
    if (mList.Count = 0) and (NxIsValidEMail(ABO.GetFieldValueAsString('Firm_ID.ElectronicAddress_ID.Email'), false)) then
      mList.Add(ABO.GetFieldValueAsString('Firm_ID.ElectronicAddress_ID.Email'));
    if (mList.Count = 0) and (NxIsValidEMail(ABO.GetFieldValueAsString('Firm_ID.Address_ID.Email'), false)) then
      mList.Add(ABO.GetFieldValueAsString('Firm_ID.Address_ID.Email'));
    if mList.Count > 0 then Result:= mList[0];
  finally
    mList.Free;
  end;
end;


function GetEmailTextID(AOS: TNxCustomObjectSpace; AType: integer): string;
begin
  Result:= AOS.SQLSelectFirstAsString('SELECT ID FROM DefRollData WHERE CLSID ='+QuotedStr(Class_BO_MailText)+' AND X_Typ='+IntToStr(AType));
end;


function ReplaceEmailPlaceholders(ABO: TNxCustomBusinessObject; ABody, ADocNames, AServicedObjects, mSAFNames: string;): string;
var
  mTempText: string;
begin
  Result:= '';
  mTempText:= ABody;
  mTempText:= NxSearchReplace(mTempText, '#CISLOFAKTURY#',          ABO.DisplayName, [srAll]);
  if NxIsBlank(ADocNames) or (NxIsBlank(mSAFNames)) then
    mTempText:= NxSearchReplace(mTempText, '#KSERVISNIMLISTUM#',     '', [srAll])
  else
    mTempText:= NxSearchReplace(mTempText, '#KSERVISNIMLISTUM#',    'k montážním listům: ', [srAll]);            // nahrazeno montážními listy
  mTempText:= NxSearchReplace(mTempText, '#CISLOSERVISNIHOLISTU#',  mSAFNames, [srAll]);                         // nahrazeno montážními listy
  mTempText:= NxSearchReplace(mTempText, '#BANKACCOUNT#',           ABO.GetFieldValueAsString('BankAccount_ID.BankAccount'), [srAll]);
  mTempText:= NxSearchReplace(mTempText, '#VARSYMBOL#',             ABO.GetFieldValueAsString('VARSYMBOL'), [srAll]);
  mTempText:= NxSearchReplace(mTempText, '#DOC_AMOUNT#',            FormatFloat('0.00,', ABO.GetFieldValueAsFloat('Amount')), [srAll]);
  mTempText:= NxSearchReplace(mTempText, '#CURRENCY#',              ABO.GetFieldValueAsString('Currency_ID.Code'), [srAll]);
  if NxCharCount(',', AServicedObjects) > 0 then
    mTempText:= NxSearchReplace(mTempText, '#SERVISOVANYPREDMET#', '<p>Servisovaný předmět: <strong><span style="font-size:16px; color:#f04a6a;">'+AServicedObjects+'</span></strong></p>', [srAll])
  else
    mTempText:= NxSearchReplace(mTempText, '#SERVISOVANYPREDMET#', '', [srAll]);
  Result:= mTempText;
end;


function CreateComboRoll(AForm: TForm; ALeft, ATop, ATabOrder: Integer; ACLSID, ATextField, AAllowedIDs: string;): TRollComboEdit;
var
  mVerticalSpacing, mControlWidth, mControlHeight: integer;
begin
  mVerticalSpacing:= 30;
  mControlWidth:= 200;
  mControlHeight:= 21;
  Result:= nil;

  Result:= TRollComboEdit.Create(AForm);
  Result.Parent:= AForm;
  Result.Left:= ALeft;
  Result.Top:= ATop * mVerticalSpacing;
  Result.Width:= mControlWidth;
  Result.Height:= mControlHeight;
  Result.Text:= '';
  Result.ClassID:= ACLSID;
  Result.Complete:= True;
  Result.ForcedField:= True;
  Result.Prefilling:= pmOnlyIfOne;
  Result.TextField := ATextField;
  if not(NxIsBlank(AAllowedIDs)) then Result.Parameters.Add('_Allowed=' + AAllowedIDs);
  Result.TabOrder := ATabOrder;
  Result.DataText := ''; // predvyplneni
end;

function CreateLabel(AForm: TForm; AName: string; ALeft, AOrder: integer): TLabel;
var
  mLabel: TLabel;
  LabelWidth, LabelHeight, VerticalSpacing: integer;
begin
  LabelWidth := 100;
  LabelHeight := 13;
  VerticalSpacing:= 30;
  mLabel := TLabel.Create(AForm);
  with mLabel do begin
    Parent := AForm;
    Caption := AName;
    Left := ALeft;
    Top := Aorder * VerticalSpacing + 3;
    Width := LabelWidth;
    Height := LabelHeight;
  end;
  Result:= mLabel;
end;



function CreateButton(AForm: TForm; AName: string; ALeft, AOrder, AResult: Integer;): TButton;
var
  mBtn: TButton;
  VerticalSpacing: Integer;
begin
  VerticalSpacing:= 30;
  mBtn:= TButton.Create(AForm);
  with mBtn do begin
    Parent:= AForm;
    Caption:= AName;
    Left:= ALeft;
    Top:= Aorder * VerticalSpacing + 3;
    Width:= 100;
    Height:= 25;
    ModalResult:= AResult;
  end;
  Result:= mBtn;
end;

function CreateDateTimeEdit(AForm: TForm; ALeft, AOrder, ATabOrder: Integer): TDateTimeEdit;
var
  mVerticalSpacing, mControlWidth, mControlHeight: integer;
begin
  mVerticalSpacing:= 30;
  mControlWidth:= 200;
  mControlHeight:= 21;

  Result := TDateTimeEdit.Create(AForm);
  With Result do begin
    Parent := AForm;
    Left := ALeft;
    Top := Aorder * mVerticalSpacing + 3;
    Width := mControlWidth - 100;
    Height := mControlHeight;
    TabOrder := ATabOrder;
  end;
end;

function CreateTNumEdit(AForm: TForm; ALeft, AOrder, ATabOrder: Integer): TNumEdit;
var
  mVerticalSpacing, mControlWidth, mControlHeight: integer;
begin
  mVerticalSpacing:= 30;
  mControlWidth:= 200;
  mControlHeight:= 21;

  Result := TNumEdit.Create(AForm);
  With Result do begin
    Parent := AForm;
    Left := ALeft;
    Top := Aorder * mVerticalSpacing + 3;
    Width := mControlWidth - 100;
    Height := mControlHeight;
    TabOrder := ATabOrder;
  end;
end;


{POST_CreateNewGeneralSmallBTK}

procedure POST_CreateNewGeneralSmallBTK(AContext:TNxContext; ARequest: TAPIRequest; AResponse: TAPIResponse);
var
  mHeaders: TStringList;
  i: Integer;
  mSDBO, mSAFBO, mSAFRow: TNxCustomBusinessObject;
  mSAFRows: TNxCustomBusinessMonikerCollection;
  mJSON, mResultJSON: TJSONSuperObject;
  mResponsibleRole_ID, mUser_ID, mSD_ID, mSAFBO_ID, mFirm_ID: string;
  mDateTime: TDateTime;
begin
  mDateTime:= Now;
  mSD_ID:= '';
  mSAFBO_ID:= '';
  mFirm_ID:= '';

  mJSON:= TJSONSuperObject.Create;
  mResultJSON:= TJSONSuperObject.Create;
  try
    mJSON:= mJSON.ParseString(ARequest.Body, false);
    mUser_ID:= mJSON.S['user_id'];
    case mUser_ID of
      'SUPER00000': mResponsibleRole_ID:= '5G20000101';  //RD
      '8J20000101': mResponsibleRole_ID:= '5G20000101';  //RD
      'AJA0000101': mResponsibleRole_ID:= '6GE0000101';  //MK
      '5M00000101': mResponsibleRole_ID:= '2O00000101';  //MB
      '8JT0000101': mResponsibleRole_ID:= '7GY0000101';  //LH
      '9JP0000101': mResponsibleRole_ID:= '7GT0000101';  //MS
      'FJY0000101': mResponsibleRole_ID:= 'BG41000101';  //MŠ
    end;

    mFirm_ID:= mJSON.S['firm_id'];
    if NxIsEmptyOID(mFirm_ID) then
      mFirm_ID:= 'F011000000';

    mSDBO:= AContext.GetObjectSpace.CreateObject(Class_ServiceDocument);
    try
      mSDBO.New;
      mSDBO.Prefill;
      mSDBO.SetFieldValueAsString('ServiceType_ID', '6C20000101');
      mSDBO.SetFieldValueAsString('Firm_ID', mFirm_ID);       //bez příslušnosti
      mSDBO.SetFieldValueAsString('PayerFirm_ID', mFirm_ID);
      mSDBO.SetFieldValueAsString('Division_ID', '3300000101'); //servisní středisko
      mSDBO.SetFieldValueAsDateTime('PromisedDeadLine$DATE' , mDateTime);
      mSDBO.SetFieldValueAsString('ServiceDocState_ID', 'A102000000'); //Rozpracován aby šlo změnit sériová čísla
      mSDBO.SetFieldValueAsInteger('GuarantyRepair', 1); //NE
      mSDBO.SetFieldValueAsString('BusTransaction_ID', '9000000102');
      mSDBO.Save;
      mSD_ID:= mSDBO.OID;
      mResultJSON.S['serviceDocument_id']:= mSD_ID;
      mResultJSON.S['serviceDocumentName']:= mSDBO.DisplayName;
    finally
      mSDBO.Free;
    end;

    mSAFBO:= AContext.GetObjectSpace.CreateObject(Class_ServiceAssemblyForm);
    try
      mSAFBO.New;
      mSAFBO.Prefill;
      mSAFBO.SetFieldValueAsString('ServiceDocument_ID', mSD_ID);
      mSAFBO.SetFieldValueAsString('ServiceWorkSpace_ID', cServiceWorkSpace_ID);
      mSAFBO.SetFieldValueAsString('ResponsibleRole_ID', mResponsibleRole_ID);
      mSAFBO.SetFieldValueAsDateTime('StartDate$DATE', mDateTime);
      mSAFBO.SetFieldValueAsDateTime('EndDate$DATE', mDateTime +1);
      mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));
      //Práce - kontrola
      mSAFRow:= mSAFRows.AddNewObject;
      mSAFRow.SetFieldValueAsInteger('ItemType', 0);
      mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', '1000000101');
      mSAFRow.SetFieldValueAsString('WorkerRole_ID', mResponsibleRole_ID);
      mSAFRow.SetFieldValueAsString('StoreCard_ID', '8ZT3000101');
      mSAFRow.SetFieldValueAsString('Store_ID', '5500000101');
      mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', 1);
      //Elektrická zkouška
      mSAFRow:= mSAFRows.AddNewObject;
      mSAFRow.SetFieldValueAsInteger('ItemType', 0);
      mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', '1000000101');
      mSAFRow.SetFieldValueAsString('WorkerRole_ID', mResponsibleRole_ID);
      mSAFRow.SetFieldValueAsString('StoreCard_ID', 'XB15000101');  //EL. zkouška
      mSAFRow.SetFieldValueAsString('Store_ID', '5500000101');
      mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', 1);
      mSAFBO.Save;
      mSAFBO_ID:= mSAFBO.OID;
      mResultJSON.S['serviceAssemblyForm_id']:= mSAFBO_ID;
      mResultJSON.S['serviceAssemblyFormName']:= mSAFBO.DisplayName;
    finally
      mSAFBO.Free;
    end;

    if (NxIsEmptyOID(mSD_ID)) or (NxIsEmptyOID(mSAFBO_ID)) then begin
      mResultJSON.S['error']:= 'Doklad malého BTK se nepodařilo vytvořit';
    end;

    mHeaders := TStringList.Create;
    try
      ARequest.GetHeaders(mHeaders);
      {
      for i := 0 to mHeaders.Count - 1 do
        AResponse.Body := AResponse.Body + ' ' + mHeaders[i];
        }
        AResponse.Body:= mResultJSON.AsJson;
      //AResponse.Body := AResponse.Body + ' ' + ARequest.Path;
      AResponse.SetHeader('Content-Type','application/json');
      AResponse.Status := 200;
    finally
      mHeaders.Free;
    end;
  finally
    mJSON.Free;
    mResultJSON.Free;
  end;
end;

{CreateNewSmallBTKServiceDoc}
function CreateNewSmallBTKServiceDoc(AReportHelper:TNxQRScriptHelper; AResponsibleRole_ID, AFirm_ID: string;):String;
var
  mSDBO, mSAFBO, mSAFRow: TNxCustomBusinessObject;
  mSAFRows: TNxCustomBusinessMonikerCollection;
  mRolesList: TStringList;
  mResponsibleRole_ID, mSD_ID: string;
  mDateTime: TDateTime;
begin
  Result:= '';
  mDateTime:= now;
  mRolesList:= TStringList.Create;
  mSDBO:= AReportHelper.ObjectSpace.CreateObject(Class_ServiceDocument);
  try
    {mResponsibleRole_ID:= AReportHelper.ObjectSpace.SQLSelectFirstAsString(
      ' SELECT SW2.SecurityRole_ID FROM ServiceWorkSpaces2 SW2'+
      ' JOIN SecurityUserRoleLinks SURL ON SURL.Role_ID = SW2.SecurityRole_ID '+
      ' WHERE SW2.Parent_ID = ''1000000101'' '+
      ' AND SURL.User_ID = '+QuotedStr(AUserID));     }

    mSDBO.New;
    mSDBO.Prefill;
    mSDBO.SetFieldValueAsString('ServiceType_ID', '6C20000101');
    mSDBO.SetFieldValueAsString('Firm_ID', AFirm_ID);
    mSDBO.SetFieldValueAsString('PayerFirm_ID', AFirm_ID);
    mSDBO.SetFieldValueAsString('Division_ID', '3300000101'); //servisní středisko
    mSDBO.SetFieldValueAsDateTime('PromisedDeadLine$DATE' , mDateTime);
    mSDBO.SetFieldValueAsString('ServiceDocState_ID', 'A102000000'); //Rozpracován aby šlo změnit sériová čísla
    mSDBO.SetFieldValueAsInteger('GuarantyRepair', 1); //NE
    mSDBO.SetFieldValueAsString('BusTransaction_ID', '9000000102');
    mSDBO.Save;
    mSD_ID:= mSDBO.OID;
  finally
    mSDBO.Free;
  end;

  mSAFBO:= AReportHelper.ObjectSpace.CreateObject(Class_ServiceAssemblyForm);
  try
    mSAFBO.New;
    mSAFBO.Prefill;
    mSAFBO.SetFieldValueAsString('ServiceDocument_ID', mSD_ID);
    mSAFBO.SetFieldValueAsString('ServiceWorkSpace_ID', cServiceWorkSpace_ID);
    mSAFBO.SetFieldValueAsString('ResponsibleRole_ID', AResponsibleRole_ID);
    mSAFBO.SetFieldValueAsDateTime('StartDate$DATE', mDateTime);
    mSAFBO.SetFieldValueAsDateTime('EndDate$DATE', mDateTime +1);
    mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));
    //Práce - kontrola
    mSAFRow:= mSAFRows.AddNewObject;
    mSAFRow.SetFieldValueAsInteger('ItemType', 0);
    mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', '1000000101');
    mSAFRow.SetFieldValueAsString('WorkerRole_ID', AResponsibleRole_ID);
    mSAFRow.SetFieldValueAsString('StoreCard_ID', '8ZT3000101');
    mSAFRow.SetFieldValueAsString('Store_ID', '5500000101');
    mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', 1);
    //Elektrická zkouška
    mSAFRow:= mSAFRows.AddNewObject;
    mSAFRow.SetFieldValueAsInteger('ItemType', 0);
    mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', '1000000101');
    mSAFRow.SetFieldValueAsString('WorkerRole_ID', AResponsibleRole_ID);
    mSAFRow.SetFieldValueAsString('StoreCard_ID', 'XB15000101');  //EL. zkouška
    mSAFRow.SetFieldValueAsString('Store_ID', '5500000101');
    mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', 1);
    mSAFBO.Save;
    Result:= mSAFBO.OID;
  finally
    mSAFBO.Free;
  end;
end;

{CreateNewServiceDocElectricalRevision}
function CreateNewServiceDocElectricalRevision(AReportHelper:TNxQRScriptHelper; AResponsibleRole_ID, AFirm_ID: string;):String;
var
  mSDBO, mSAFBO, mSAFRow: TNxCustomBusinessObject;
  mSAFRows: TNxCustomBusinessMonikerCollection;
  mRolesList: TStringList;
  mResponsibleRole_ID, mSD_ID: string;
  mDateTime: TDateTime;
begin
  Result:= '';
  mDateTime:= now;
  mRolesList:= TStringList.Create;
  mSDBO:= AReportHelper.ObjectSpace.CreateObject(Class_ServiceDocument);
  try
    mSDBO.New;
    mSDBO.Prefill;
    mSDBO.SetFieldValueAsString('ServiceType_ID', cSMALL_BTK_TYPE_ID);
    mSDBO.SetFieldValueAsString('DocQueue_ID', cSELE_DOCQUEUE_ID);
    mSDBO.SetFieldValueAsString('Firm_ID', AFirm_ID);
    mSDBO.SetFieldValueAsString('PayerFirm_ID', AFirm_ID);
    mSDBO.SetFieldValueAsString('Division_ID', cSERVICE_DIVISION_ID); //servisní středisko
    mSDBO.SetFieldValueAsDateTime('PromisedDeadLine$DATE' , mDateTime);
    mSDBO.SetFieldValueAsString('ServiceDocState_ID', cSERVICE_DOCUMENT_STATE_ID); //Rozpracován aby šlo změnit sériová čísla
    mSDBO.SetFieldValueAsInteger('GuarantyRepair', 1); //NE
    mSDBO.SetFieldValueAsString('BusTransaction_ID', '9000000102');
    mSDBO.SetFieldValueAsFloat('EstimatedPrice', 5000);
    mSDBO.Save;
    mSD_ID:= mSDBO.OID;
  finally
    mSDBO.Free;
  end;

  mSAFBO:= AReportHelper.ObjectSpace.CreateObject(Class_ServiceAssemblyForm);
  try
    mSAFBO.New;
    mSAFBO.Prefill;
    mSAFBO.SetFieldValueAsString('ServiceDocument_ID', mSD_ID);
    mSAFBO.SetFieldValueAsString('ServiceWorkSpace_ID', cSERVICE_WORKSPACE_ID);
    mSAFBO.SetFieldValueAsString('ResponsibleRole_ID', AResponsibleRole_ID);
    mSAFBO.SetFieldValueAsDateTime('StartDate$DATE', mDateTime);
    mSAFBO.SetFieldValueAsDateTime('EndDate$DATE', mDateTime +1);
    //mSAFBO.SetFieldValueAsInteger('AssemblyState', 0);

    mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));

    mSAFRow:= mSAFRows.AddNewObject;
    mSAFRow.SetFieldValueAsInteger('ItemType', 0);
    mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', cSERVICE_WORK_CATEGORY_ID);
    mSAFRow.SetFieldValueAsString('WorkerRole_ID', AResponsibleRole_ID);
    mSAFRow.SetFieldValueAsString('StoreCard_ID', 'L4L4100101');   //Elektrická revize spotřebiče
    mSAFRow.SetFieldValueAsString('Store_ID', cSERVICE_STORE_ID);
    mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', 1);
    mSAFRow.SetFieldValueAsInteger('ToInvoiceType', 0);

    mSAFBO.Save;
    Result:= mSAFBO.OID;
  finally
    mSAFBO.Free;
  end;
end;

procedure POST_CreateNewServiceDocElectricalRevision(AContext:TNxContext; ARequest: TAPIRequest; AResponse: TAPIResponse);
var
  mHeaders: TStringList;
  i: Integer;
  mSDBO, mSAFBO, mSAFRow: TNxCustomBusinessObject;
  mSAFRows: TNxCustomBusinessMonikerCollection;
  mJSON, mResultJSON: TJSONSuperObject;
  mResponsibleRole_ID, mUser_ID, mSD_ID, mSAFBO_ID, mFirm_ID: string;
  mDateTime: TDateTime;
begin
  mDateTime:= Now;
  mSD_ID:= '';
  mSAFBO_ID:= '';
  mFirm_ID:= '';

  mJSON:= TJSONSuperObject.Create;
  mResultJSON:= TJSONSuperObject.Create;
  try
    mJSON:= mJSON.ParseString(ARequest.Body, false);
    mUser_ID:= mJSON.S['user_id'];
    case mUser_ID of
      'SUPER00000': mResponsibleRole_ID:= '5G20000101';  //RD
      '8J20000101': mResponsibleRole_ID:= '5G20000101';  //RD
      'AJA0000101': mResponsibleRole_ID:= '6GE0000101';  //MK
      '5M00000101': mResponsibleRole_ID:= '2O00000101';  //MB
      '8JT0000101': mResponsibleRole_ID:= '7GY0000101';  //LH
      '9JP0000101': mResponsibleRole_ID:= '7GT0000101';  //MS
    end;

    mFirm_ID:= mJSON.S['firm_id'];
    if NxIsEmptyOID(mFirm_ID) then
      mFirm_ID:= 'F011000000';

    mSDBO:= AContext.GetObjectSpace.CreateObject(Class_ServiceDocument);
    try
      mSDBO.New;
      mSDBO.Prefill;
      mSDBO.SetFieldValueAsString('ServiceType_ID', cSMALL_BTK_TYPE_ID);
      mSDBO.SetFieldValueAsString('DocQueue_ID', cSELE_DOCQUEUE_ID);
      mSDBO.SetFieldValueAsString('Firm_ID', mFirm_ID);       //bez příslušnosti
      mSDBO.SetFieldValueAsString('PayerFirm_ID', mFirm_ID);
      mSDBO.SetFieldValueAsString('Division_ID', cSERVICE_DIVISION_ID); //servisní středisko
      mSDBO.SetFieldValueAsDateTime('PromisedDeadLine$DATE' , mDateTime);
      mSDBO.SetFieldValueAsString('ServiceDocState_ID', cSERVICE_DOCUMENT_STATE_ID); //Rozpracován aby šlo změnit sériová čísla
      mSDBO.SetFieldValueAsInteger('GuarantyRepair', 1); //NE
      mSDBO.SetFieldValueAsFloat('EstimatedPrice', 5000);
      mSDBO.SetFieldValueAsString('BusTransaction_ID', '9000000102');
      mSDBO.Save;
      mSD_ID:= mSDBO.OID;

      mResultJSON.S['serviceDocument_id']:= mSD_ID;
      mResultJSON.S['serviceDocumentName']:= mSDBO.DisplayName;
    finally
      mSDBO.Free;
    end;

    mSAFBO:= AContext.GetObjectSpace.CreateObject(Class_ServiceAssemblyForm);
    try
      mSAFBO.New;
      mSAFBO.Prefill;
      mSAFBO.SetFieldValueAsString('ServiceDocument_ID', mSD_ID);
      mSAFBO.SetFieldValueAsString('ServiceWorkSpace_ID', cServiceWorkSpace_ID);
      mSAFBO.SetFieldValueAsString('ResponsibleRole_ID', mResponsibleRole_ID);
      mSAFBO.SetFieldValueAsDateTime('StartDate$DATE', mDateTime);
      mSAFBO.SetFieldValueAsDateTime('EndDate$DATE', mDateTime +1);

      mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));

      mSAFRow:= mSAFRows.AddNewObject;
      mSAFRow.SetFieldValueAsInteger('ItemType', 0);
      mSAFRow.SetFieldValueAsString('ServiceWorkCategory_ID', '1000000101');
      mSAFRow.SetFieldValueAsString('WorkerRole_ID', mResponsibleRole_ID);
      mSAFRow.SetFieldValueAsString('StoreCard_ID', 'L4L4100101');   //Elektrická revize spotřebiče
      mSAFRow.SetFieldValueAsString('Store_ID', cSERVICE_STORE_ID);
      mSAFRow.SetFieldValueAsFloat('WorkHoursPlanned', 1);
      mSAFRow.SetFieldValueAsInteger('ToInvoiceType', 0);

      mSAFBO.Save;
      mSAFBO_ID:= mSAFBO.OID;

      mResultJSON.S['serviceAssemblyForm_id']:= mSAFBO_ID;
      mResultJSON.S['serviceAssemblyFormName']:= mSAFBO.DisplayName;
    finally
      mSAFBO.Free;
    end;

    if (NxIsEmptyOID(mSD_ID)) or (NxIsEmptyOID(mSAFBO_ID)) then begin
      mResultJSON.S['error']:= 'Doklad malého BTK se nepodařilo vytvořit';
    end;

    mHeaders := TStringList.Create;
    try
      ARequest.GetHeaders(mHeaders);
      {
      for i := 0 to mHeaders.Count - 1 do
        AResponse.Body := AResponse.Body + ' ' + mHeaders[i];
        }
        AResponse.Body:= mResultJSON.AsJson;
      //AResponse.Body := AResponse.Body + ' ' + ARequest.Path;
      AResponse.SetHeader('Content-Type','application/json');
      AResponse.Status := 200;
    finally
      mHeaders.Free;
    end;
  finally
    mJSON.Free;
    mResultJSON.Free;
  end;
end;




begin
end.