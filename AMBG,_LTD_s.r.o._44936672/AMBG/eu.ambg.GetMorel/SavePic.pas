procedure SavePicture(AOS: TNxCustomObjectSpace; AStoreCardOID, AFileName, AName:String);
var
  mSC_Obj, mAttach, mContent: TNxCustomBusinessObject;
  mMon: TNxBusinessMoniker;
  mAttachmentColl: TNxCustomBusinessMonikerCollection;
  mOLE, mPictureObject, mStoreCardPictureObject, mPictureData: Variant;
  mStoreCardObject, mStoreCardData, mStoreCardPicturesCol, mStoreCardPictureData: Variant;
  mSQLCountry, mSQL, mCountryOID: string;
  i, x: integer;
  mCreatedTime: TDateTime;
  mConnectionList: TStringList;
begin
  if FileExists(AFileName) then begin;
    mConnectionList := TStringList.Create;
    try

      //AOS.SQLSelect(mSQL, mConnectionList);
      mCreatedTime := 0;
      AOS.StartTransaction(taReadCommited);
      try

        // tvorbu obrazku je nutne obejit pres fce AbraOLE, bezne nacteni ze streamu se mi nepodarilo rozchodit
        mOLE := GetAbraOLEApplication;
        mStoreCardObject := mOLE.CreateObject('@StoreCard');
        mStoreCardData := mStoreCardObject.GetValues(AStoreCardOID);
        //Získání kolekce obrázků
        mStoreCardPicturesCol := mStoreCardData.ValueByName('Pictures');
        //Naplnění řádku kolekce obrázků skladové karty
        mStoreCardPictureObject := mOLE.CreateObject('@StoreCardPicture');
        mStoreCardPictureData := mOLE.CreateValues('@StoreCardPicture');
        mStoreCardPictureObject.PrefillValues(mStoreCardPictureData);
        //Načtení obrázku ze souboru
        mPictureData := mStoreCardPictureData.ValueByName('Picture_ID');
        mPictureObject := mOLE.CreateObject('@Picture');
        mPictureObject.LoadFromFile(mPictureData, AFileName);

        mPictureData.ValueByName('PictureTitle') := AName;

        mStoreCardPicturesCol.Add(mStoreCardPictureData);
        //Uložení existujici skladové karty
        mStoreCardObject.UpdateValues(AStoreCardOID, mStoreCardData);
        AOS.Commit;
      except
        AOS.RollBack;
        RaiseException(ExceptionMessage);
      end;
    finally
      mConnectionList.Free;
    end;
  end
  else
    RaiseException(Format('Import obrázku - chyba, soubor %s neexistuje', [AFileName]));
end;

begin
end.