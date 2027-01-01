uses
  'REST_SkladTerm.U_File',
  'REST_SkladTerm.U_Firm',
  'REST_SkladTerm.U_Func',
  'REST_SkladTerm.U_Inventorization',
  'REST_SkladTerm.U_PackageShipping',
  'REST_SkladTerm.U_Print',
  'REST_SkladTerm.U_Queue',
  'REST_SkladTerm.U_Rolls',
  'REST_SkladTerm.U_Store',
  'REST_SkladTerm.U_StoreCard',
  'REST_SkladTerm.U_StoreBatch',
  'REST_SkladTerm.U_StorePosition',
  'REST_SkladTerm.U_TemporaryStorage',
  'REST_SkladTerm.U_Test',
  'REST_SkladTerm.U_TransferWholePosition',
  'REST_SkladTerm.U_WithoutDoc',
  'REST_SkladTerm_Customer.U_Requests';
  
procedure get(AContext: TNxContext; AHeaders, APath, AArguments: TStringList; ABody: String; AResponse: TStringList);
var
  mOS: TNxCustomObjectSpace;
begin
  mOS := AContext.GetObjectSpace;

  if not processSpecialGetRequests(AContext, AHeaders, APath, ABody, AResponse) then
  begin
    case APath.Strings[0] of
      'storeCardInfo': get_StoreCardInfo(mOS, APath, AResponse);
      'storeCardInfoSpecial': get_StoreCardInfo(mOS, APath, AResponse);
      'storeCardPicture': get_StoreCardPicture(mOS, APath, AResponse);
      'storeCardInfoPositions': get_StoreCardInfoPositions(mOS, APath, AResponse);
      'storePositionInfo': get_StorePositionInfo(mOS, APath, AResponse);
      'storePositionInfo2': get_StorePositionInfo2(mOS, APath, AResponse);
      'storeInfo': get_StoreInfo(mOS, APath, AResponse);
      'storeBatchInfo': get_StoreBatchInfo(mOS, APath, AResponse);
      'firmInfo': get_FirmInfo(mOS, APath, AResponse);
      'availableQuantity': get_AvailableQuantity(mOS, APath, AResponse);
      'temporaryStorage': get_TemporaryStorage(mOS, APath, AResponse);
      'listStores': listStores(mOS, APath, AResponse);
      'listStoreCards': listStoreCards(mOS, APath, AResponse);
      'listStorePositions': listStorePositions(mOS, APath, AResponse);
      'listStoreBatches': get_ListStoreBatches(mOS, APath, AResponse);
      'listFirms': listFirms(mOS, APath, AResponse);
      'listDocQueue': listDocQueue(mOS, APath, AResponse);
      'listWithoutDocQueue': listWithoutDocQueue(mOS, APath, AResponse);
      'listPartialInvProtocols': listPartialInvProtocols(mOS, APath, AResponse);
      'listMainInvProtocols': listMainInvProtocols(mOS, APath, AResponse);
      'listStoreCardsForInv': listStoreCardsForInv(mOS, APath, AResponse);
      'listStorePositionsInv': listStorePositionsForInv(mOS, APath, AResponse);
      'postProviderInfo': get_PostProviderInfo(mOS, APath, AResponse);
      'packageInfo': get_PackageInfo(mOS, APath, AResponse);
      'listPostProviders': listPostProviders(mOS, APath, AResponse);
      'getSumQuantityForStoreCardAndStoreDocument': get_SumQuantityForStoreCardAndStoreDocument(mOS, APath, AResponse);
      'getTransferWholePositionContentsAllowed': getTransferWholePositionContentsAllowed(mOS, APath, AResponse);
      'auxStorePositionInfo': get_AuxStorePositionInfo(mOS, APath, AResponse);
      'defaultSearchString': defaultSearchString(mOS, APath, AResponse);
      'getStoreDocumentRow': getStoreDocumentRow(mOS, APath, AResponse);
      'transportationTypeInfo': get_TransportationTypeInfo(mOS, APath, AResponse);
      'listTransportationTypes': get_ListTransportationTypes(mOS, APath, AResponse);
      'personInfo': get_PersonInfo(mOS, APath, AResponse);
      'listPersons': get_ListPersons(mOS, APath, AResponse);
      'listWorkplaces': get_ListWorkplaces(mOS, APath, AResponse);
      'workplaceInfo': get_WorkplaceInfo(mOS, APath, AResponse);
      'listDocQueues': get_ListDocQueues(mOS, APath, AResponse);
      'docQueueInfo': get_DocQueueInfo(mOS, APath, AResponse);
      'storeCardInfoBatchesOnPositions': get_StoreCardInfoBatchesOnPosition(mOS, APath, AResponse);
      'listStoreUnits': listStoreUnits(mOS, APath, AResponse);
      'storeUnitInfo': get_StoreUnitInfo(mOS, APath, AResponse);
      'get_AssetLocationInfo': get_AssetLocationInfo(mOS, APath, AResponse);
      'get_AssetResponsibleInfo': get_AssetResponsibleInfo(mOS, APath, AResponse);
      'get_SmallAssetCardInfo': get_SmallAssetCardInfo(mOS, APath, AResponse);
      'GetMainMenuButtons': GetMainMenuButtons(mOS, APath, AResponse);
      'get_CheckEanExistence': Get_CheckEanExistence(mOS, APath, AResponse);
      'get_FirmOfficeInfo': get_FirmOfficeInfo(mOS, APath, AResponse);
      'get_BusOrderInfo': get_BusOrderInfo(mOS, APath, AResponse);
      'get_DivisionInfo': get_DivisionInfo(mOS, APath, AResponse);
      'get_ListFirmOffices': get_ListFirmOffices(mOS, APath, AResponse);
      'get_ListBusOrders': get_ListBusOrders(mOS, APath, AResponse);
      'get_ListDivisions': get_ListDivisions(mOS, APath, AResponse);
      'get_ListAssetLocations': get_ListAssetLocations(mOS, APath, AResponse);
      'get_ListAssetResponsibles': get_ListAssetResponsibles(mOS, APath, AResponse);
      'get_ListSmallAssetCards': get_ListSmallAssetCards(mOS, APath, AResponse);
      'get_ListDocuments': get_ListDocuments(mOS, APath, AResponse, AArguments);
      'get_ShowDocumentPhoto': get_ShowDocumentPhoto(mOS, APath, AResponse);
      'get_NewVersionFile': Get_NewVersionFile(mOS, AResponse);
      else SetPlainResponse(AResponse, Format(getString('error_path_not_found'), [APath.Text]), HTTP_SC_BadRequest);
    end;
  end;
end;

begin
end.