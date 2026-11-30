uses 'eu.tomek.kamenik.fce', 'eu.tomek.kamenik.const';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAct, mAct2: TBasicAction;
  mAlist:TActionList;
  i:Integer;
begin
  mAlist:=self.GetMainActionList;
  mAct := Self.GetNewAction;
  mAct.Caption := 'Přiřadí materiál';
  mAct.Category := 'tabList';
  mAct.OnExecute := @SetMaterial;
  mAct2 := Self.GetNewAction;
  mAct2.Caption := 'Vyrobí';
  mAct2.Category := 'tabList';
  mAct2.OnExecute := @GeneratePLM;
end;

Procedure SetMaterial(sender:TComponent);
var
 mSite:TSiteForm;
 mCurrBO:TNxCustomBusinessObject;
 mMaterial_ID, mtloustka, mRozmerA, mRozmerB:string;
 mResult:integer;
begin
 mSite:=TComponent(sender).DynSite;
 if Assigned(mSite) then begin
  mCurrBO:=TDynSiteForm(msite).CurrentObject;
  if Assigned(mCurrBO) then begin
   mtloustka:='';
   mMaterial_ID:='';
   if (mCurrBO.GetFieldValueAsFloat('Quantity')-GetProducedquantity(msite.BaseObjectSpace, mCurrBO.GetFieldValueAsString('StoreCard_ID')))<=0 then begin
       NxShowSimpleMessage('Výrobek je již kompletně vyroben, nelze měnit materiál. Ukončuji.',msite);
       exit;
    end;
   if mCurrBO.GetFieldValueAsInteger('U_tloustka')>0 then mtloustka:=IntToStr(mCurrBO.GetFieldValueAsInteger('U_tloustka'));
   if mCurrBO.GetFieldValueAsInteger('U_rozmer_A')>0 then mRozmerA:=IntToStr(mCurrBO.GetFieldValueAsInteger('U_rozmer_A'));
   if mCurrBO.GetFieldValueAsInteger('U_Rozmer_B')>0 then mRozmerB:=IntToStr(mCurrBO.GetFieldValueAsInteger('U_rozmer_B'));
   GetMaterial_ID(msite, mMaterial_ID,mtloustka, mrozmerA, mRozmerB, mCurrBO.GetFieldValueAsString('X_kamen_ID'),mCurrBO.GetFieldValueAsString('X_Povrch_ID'), mResult);
   if mResult=1 then begin
      if NxIsEmptyOID(mMaterial_ID) then begin
       NxShowSimpleMessage('Není vybrán materiál, ukončuji.',mSite);
       exit;
      end;
      if not(NxIsEmptyOID(mMaterial_ID)) then begin
         mCurrBO.SetFieldValueAsString('X_Material_ID',mMaterial_ID);
         mCurrBO.Save;
         TDynSiteForm(mSite).CurrentObject.Refresh;
         NxShowSimpleMessage('Materiál byl přiřazen.',mSite);

      end;
   end;
  end;
 end;
end;


Procedure GeneratePLM(sender:TComponent);
var
 mSite:TSiteForm;
 mCurrBO, mRestStoreCardBO:TNxCustomBusinessObject;
 mRozmerA, mRozmerB, mQuantity:Extended;
 mRozmerA2, mRozmerB2, mRestQuantity2:Extended;
 mRozmerA3, mRozmerB3, mRestQuantity3:Extended;
 mRozmerA4, mRozmerB4, mRestQuantity4:Extended;
 mRozmerA5, mRozmerB5, mRestQuantity5:Extended;
 mProcento2, mProcento3, mProcento4, mProcento5:Extended;
 mResult, mZeroResult:integer;
 mPlochaKamen, mPlochaVyrobek, mPlochaVyrobekSodpadem :Extended;
 mVyrobekName, mPlochaKamenS, mPlochaVyrobekS, mPlochaVyrobekSodpademS, mMatName:string;
 mRestStoreCard_ID, mRestStoreCard2_ID, mRestStoreCard3_ID, mRestStoreCard4_ID, mRestStoreCard5_ID:string;
 mOTBO, mITBO:TNxHeaderBusinessObject;
 mITRowBO, mOTRowBO:TNxCustomBusinessObject;
 mOTRows, mITRows, mUnits:TNxCustomBusinessMonikerCollection;
 mProcento, mRestQuantity, mAvailableQuantity:Extended;
 mImportMan: TNxDocumentImportManager;
 mInputParams: TNxParameters;
 mParam: TNxParameter;
 mMaterialStoreCardBO:TNxCustomBusinessObject;
begin
 mSite:=TComponent(sender).DynSite;
 mProcento:=0;
 mProcento2:=0;
 mProcento3:=0;
 mProcento4:=0;
 mProcento5:=0;
 mRestQuantity:=0;
 mRestQuantity2:=0;
 mRestQuantity3:=0;
 mRestQuantity4:=0;
 mRestQuantity5:=0;
 if Assigned(mSite) then begin
  mCurrBO:=TDynSiteForm(msite).CurrentObject;
  if Assigned(mCurrBO) then begin
    mZeroResult:=0;
    mRestStoreCard_ID:='';
    mRestStoreCard2_ID:='';
    mRestStoreCard3_ID:='';
    mRestStoreCard4_ID:='';
    mRestStoreCard5_ID:='';
    mVyrobekName:=mCurrBO.GetFieldValueAsString('StoreCard_ID.Name');
    mPlochaVyrobek:=NxRoundByValue((mCurrBO.GetFieldValueAsInteger('U_rozmer_A')/1000)*(mCurrBO.GetFieldValueAsInteger('U_rozmer_b')/1000),ctArithmetic,0.0001);
    mPlochaVyrobekSodpadem:= ((100+mCurrBO.GetFieldValueAsInteger('U_procento'))/100)*mPlochaVyrobek;
    mPlochaVyrobekS:=NxFormatNumeric('0.0000,', mPlochaVyrobek);
    mPlochaVyrobekSodpademS:=NxFormatNumeric('0.0000,', mPlochaVyrobekSodpadem);
    if (mCurrBO.GetFieldValueAsFloat('Quantity')-GetProducedquantity(msite.BaseObjectSpace, mCurrBO.GetFieldValueAsString('StoreCard_ID')))<=0 then begin
       NxShowSimpleMessage('Výrobek je již kompletně vyroben. Ukončuji.',msite);
       exit;
    end;
    if NxMessageBox('Dotaz', 'Přejete si vyrobit '+mVyrobekName+'?', mdConfirm, mdbYesNo, 1, nil, False, mSite.GetSiteAppForm) = mrYes then begin
       if NxIsEmptyOID(mCurrBO.GetFieldValueAsString('X_Material_ID')) then begin
          NxShowSimpleMessage('Výrobek nemá přiřazený materiál. Ukončuji.',msite);
          exit;
       end;
       if not(NxIsEmptyOID(mCurrBO.GetFieldValueAsString('X_Material_ID'))) then begin
          mAvailableQuantity:=GetQuantity(msite.BaseObjectSpace,mCurrBO.GetFieldValueAsString('X_Material_ID'));
          if (mAvailableQuantity+0.0001)<mPlochaVyrobekSodpadem then begin
            NxShowSimpleMessage('Materiál '+mCurrBO.GetFieldValueAsString('X_Material_ID.name')+' není skladem v dostatečném množství (Skladem '+NxFormatNumeric('0.0000',mAvailableQuantity)+' potřeba '+NxFormatNumeric('0.0000',mPlochaVyrobekSodpadem)+') . Ukončuji.', mSite);
            exit;
          end;
          if mCurrBO.GetFieldValueAsInteger('U_rozmer_A')>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_A') then begin
            NxShowSimpleMessage('Výrobek má větší rozměr A než materiál. Ukončuji.', mSite);
            exit;
          end;
          if mCurrBO.GetFieldValueAsInteger('U_rozmer_B')>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_B') then begin
            NxShowSimpleMessage('Výrobek má větší rozměr A než materiál. Ukončuji.', mSite);
            exit;
          end;
       end;
       mMatName:=mCurrBO.GetFieldValueAsString('X_Material_ID.Code');
       mPlochaKamen:=NxRoundByValue((mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_A')/1000)*(mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_B')/1000), ctArithmetic,0.0001);
       mPlochaKamenS:= NxFormatNumeric('0.0000,',mPlochaKamen);
       mQuantity:=mCurrBO.GetFieldValueAsFloat('Quantity');
       mRozmerA:=0;
       mRozmerB:=0;
       mRozmerA2:=0;
       mRozmerB2:=0;
       mRozmerA3:=0;
       mRozmerB3:=0;
       mRozmerA4:=0;
       mRozmerB4:=0;
       mRozmerA5:=0;
       mRozmerB5:=0;
       GetPLMData(mSite,mVyrobekName,mPlochaVyrobekS,mPlochaVyrobekSodpademS,mPlochaKamenS, mMatName, mQuantity, mRozmerA, mRozmerB, mRozmerA2, mRozmerB2,
                  mRozmerA3, mRozmerB3, mRozmerA4, mRozmerB4, mRozmerA5, mRozmerB5, mResult);
       if mResult=1 then begin

         if mQuantity=0 then begin
           NxShowSimpleMessage('Vyráběné množství musí být větší jak 0. Ukončuji.',mSite);
           Exit;
         end;
         if (mRozmerA>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_A')) or (mRozmerA2>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_A'))
            or (mRozmerA3>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_A')) or (mRozmerA4>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_A'))
            or (mRozmerA5>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_A')) then begin
            NxShowSimpleMessage('Jeden ze zbytků v rozměru A přesahuje rozměr A zdrojového materiálu. Ukončuji.',mSite);
            exit;
         end;
         if (mRozmerB>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_B')) or (mRozmerB2>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_B'))
            or (mRozmerB3>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_B')) or (mRozmerB4>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_B'))
            or (mRozmerB5>mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_rozmer_B')) then begin
            NxShowSimpleMessage('Jeden ze zbytků v rozměru B přesahuje rozměr B zdrojového materiálu. Ukončuji.',mSite);
            exit;
         end;
         if (mRozmerA*mRozmerB)+(mRozmerA2*mRozmerB2)+(mRozmerA3*mRozmerB3)+(mRozmerA4*mRozmerB4)+(mRozmerA5*mRozmerB5)=0 then begin
           GetZeroRest(mSite,mZeroResult);
           if not(mZeroResult=1) then exit;
         end;
         if (((mRozmerA/1000)*(mRozmerB/1000))+((mRozmerA2/1000)*(mRozmerB2/1000))+((mRozmerA3/1000)*(mRozmerB3/1000))+((mRozmerA4/1000)*(mRozmerB4/1000))+((mRozmerA5/1000)*(mRozmerB5/1000)))>mPlochaKamen then begin
            NxShowSimpleMessage('Plocha zbytků je větší než plocha kamene',mSite);
            exit;
         end;
         if mRozmerA*mRozmerB>0 then begin

            mRestStoreCardBO:=mSite.BaseObjectSpace.CreateObject(Class_StoreCard);
            mRestStoreCardBO.New;
            mRestStoreCardBO.Prefill;
            mRestStoreCardBO.SetFieldValueAsString('X_Povrch_ID',mCurrBO.GetFieldValueAsString('X_Material_ID.X_Povrch_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Kamen_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Kamen_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Tloustka_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Tloustka_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Nazev_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Nazev_ID'));
            mRestStoreCardBO.SetFieldValueAsInteger('X_Jakost', mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_Jakost'));
            mRestStoreCardBO.SetFieldValueAsInteger('X_rozmer_A',trunc(mRozmerA));
            mRestStoreCardBO.SetFieldValueAsInteger('X_rozmer_B',trunc(mRozmerB));
            mRestStoreCardBO.SetFieldValueAsString('StoreMenuItem_ID','1000000101');
            mRestStoreCardBO.SetFieldValueAsString('X_sarze',mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze'));
            mRestStoreCardBO.SetFieldValueAsString('Code',
             AnsiLeftStr(
             Format('%s-%s-%s-%s-%s-%s-%s-%s',
              [mRestStoreCardBO.GetFieldValueAsString('X_Kamen_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_nazev_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_povrch_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_tloustka_ID.code'),
               IntToStr(mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_Jakost')),
               AnsiRightStr('000'+IntToStr(trunc(mRozmerA)),4),
               AnsiRightStr('000'+IntToStr(trunc(mRozmerB)),4),
               mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze')]),40));
             mRestStoreCardBO.SetFieldValueAsString('Name',
             Format('%s %s %s šarže: %s ',
              [mRestStoreCardBO.GetFieldValueAsString('X_nazev_ID.name'),
               mRestStoreCardBO.GetFieldValueAsString('X_povrch_ID.name'),
               mRestStoreCardBO.GetFieldValueAsString('X_tloustka_ID.name'),
               mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze')]));
             mRestStoreCardBO.SetFieldValueAsString('StoreCardCategory_ID','2000000101');
             mRestStoreCardBO.SetFieldValueAsString('VatRate_ID','02100X0000');
            mUnits:=mRestStoreCardBO.GetLoadedCollectionMonikerForFieldCode(mRestStoreCardBO.GetFieldCode('StoreUnits'));
            mUnits.BusinessObject[0].SetFieldValueAsString('Code','m2');
           mRestStoreCardBO.SetFieldValueAsString('MainUnitCode','m2');
           mRestStoreCardBO.SetFieldValueAsString('X_OrderRow_ID',mCurrBO.OID);
           mRestStoreCardBO.save;
           mRestStoreCard_ID:=mRestStoreCardBO.OID;
           mRestStoreCardBO.Free;
           mRestQuantity:=NxRoundByValue((mRozmerA/1000)*(mRozmerB/1000), ctArithmetic,0.0001);
           mProcento:= NxRoundByValue(100*((mRestQuantity/mPlochaKamen)),ctArithmetic,0.01);
         end;
         if mRozmerA2*mRozmerB2>0 then begin

            mRestStoreCardBO:=mSite.BaseObjectSpace.CreateObject(Class_StoreCard);
            mRestStoreCardBO.New;
            mRestStoreCardBO.Prefill;
            mRestStoreCardBO.SetFieldValueAsString('X_Povrch_ID',mCurrBO.GetFieldValueAsString('X_Material_ID.X_Povrch_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Kamen_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Kamen_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Tloustka_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Tloustka_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Nazev_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Nazev_ID'));
            mRestStoreCardBO.SetFieldValueAsInteger('X_Jakost', mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_Jakost'));
            mRestStoreCardBO.SetFieldValueAsInteger('X_rozmer_A',trunc(mRozmerA2));
            mRestStoreCardBO.SetFieldValueAsInteger('X_rozmer_B',trunc(mRozmerB2));
            mRestStoreCardBO.SetFieldValueAsString('StoreMenuItem_ID','1000000101');
            mRestStoreCardBO.SetFieldValueAsString('X_sarze',mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze'));
            mRestStoreCardBO.SetFieldValueAsString('Code',
             AnsiLeftStr(
             Format('%s-%s-%s-%s-%s-%s-%s-%s',
              [mRestStoreCardBO.GetFieldValueAsString('X_Kamen_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_nazev_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_povrch_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_tloustka_ID.code'),
               IntToStr(mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_Jakost')),
               AnsiRightStr('000'+IntToStr(trunc(mRozmerA2)),4),
               AnsiRightStr('000'+IntToStr(trunc(mRozmerB2)),4),
               mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze')]),40));
             mRestStoreCardBO.SetFieldValueAsString('Name',
             Format('%s %s %s šarže: %s ',
              [mRestStoreCardBO.GetFieldValueAsString('X_nazev_ID.name'),
               mRestStoreCardBO.GetFieldValueAsString('X_povrch_ID.name'),
               mRestStoreCardBO.GetFieldValueAsString('X_tloustka_ID.name'),
               mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze')]));
             mRestStoreCardBO.SetFieldValueAsString('StoreCardCategory_ID','2000000101');
             mRestStoreCardBO.SetFieldValueAsString('VatRate_ID','02100X0000');
            mUnits:=mRestStoreCardBO.GetLoadedCollectionMonikerForFieldCode(mRestStoreCardBO.GetFieldCode('StoreUnits'));
            mUnits.BusinessObject[0].SetFieldValueAsString('Code','m2');
            mUnits.BusinessObject[0].SetFieldValueAsFloat('Weight',mRestStoreCardBO.GetFieldValueAsFloat('X_tloustka_ID.X_FieldSize'));
           mRestStoreCardBO.SetFieldValueAsString('MainUnitCode','m2');
           mRestStoreCardBO.SetFieldValueAsString('X_OrderRow_ID',mCurrBO.OID);
           mRestStoreCardBO.save;
           mRestStoreCard2_ID:=mRestStoreCardBO.OID;
           mRestStoreCardBO.Free;
           mRestQuantity2:=NxRoundByValue((mRozmerA2/1000)*(mRozmerB2/1000), ctArithmetic,0.0001);
           mProcento2:= NxRoundByValue(100*((mRestQuantity2/mPlochaKamen)),ctArithmetic,0.01);
         end;
         if mRozmerA3*mRozmerB3>0 then begin

            mRestStoreCardBO:=mSite.BaseObjectSpace.CreateObject(Class_StoreCard);
            mRestStoreCardBO.New;
            mRestStoreCardBO.Prefill;
            mRestStoreCardBO.SetFieldValueAsString('X_Povrch_ID',mCurrBO.GetFieldValueAsString('X_Material_ID.X_Povrch_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Kamen_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Kamen_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Tloustka_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Tloustka_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Nazev_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Nazev_ID'));
            mRestStoreCardBO.SetFieldValueAsInteger('X_Jakost', mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_Jakost'));
            mRestStoreCardBO.SetFieldValueAsInteger('X_rozmer_A',trunc(mRozmerA3));
            mRestStoreCardBO.SetFieldValueAsInteger('X_rozmer_B',trunc(mRozmerB3));
            mRestStoreCardBO.SetFieldValueAsString('StoreMenuItem_ID','1000000101');
            mRestStoreCardBO.SetFieldValueAsString('X_sarze',mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze'));
            mRestStoreCardBO.SetFieldValueAsString('Code',
             AnsiLeftStr(
             Format('%s-%s-%s-%s-%s-%s-%s-%s',
              [mRestStoreCardBO.GetFieldValueAsString('X_Kamen_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_nazev_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_povrch_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_tloustka_ID.code'),
               IntToStr(mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_Jakost')),
               AnsiRightStr('000'+IntToStr(trunc(mRozmerA3)),4),
               AnsiRightStr('000'+IntToStr(trunc(mRozmerB3)),4),
               mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze')]),40));
             mRestStoreCardBO.SetFieldValueAsString('Name',
             Format('%s %s %s šarže: %s ',
              [mRestStoreCardBO.GetFieldValueAsString('X_nazev_ID.name'),
               mRestStoreCardBO.GetFieldValueAsString('X_povrch_ID.name'),
               mRestStoreCardBO.GetFieldValueAsString('X_tloustka_ID.name'),
               mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze')]));
             mRestStoreCardBO.SetFieldValueAsString('StoreCardCategory_ID','2000000101');
             mRestStoreCardBO.SetFieldValueAsString('VatRate_ID','02100X0000');
            mUnits:=mRestStoreCardBO.GetLoadedCollectionMonikerForFieldCode(mRestStoreCardBO.GetFieldCode('StoreUnits'));
            mUnits.BusinessObject[0].SetFieldValueAsString('Code','m2');
            mUnits.BusinessObject[0].SetFieldValueAsFloat('Weight',mRestStoreCardBO.GetFieldValueAsFloat('X_tloustka_ID.X_FieldSize'));
           mRestStoreCardBO.SetFieldValueAsString('MainUnitCode','m2');
           mRestStoreCardBO.SetFieldValueAsString('X_OrderRow_ID',mCurrBO.OID);
           mRestStoreCardBO.save;
           mRestStoreCard3_ID:=mRestStoreCardBO.OID;
           mRestStoreCardBO.Free;
           mRestQuantity3:=NxRoundByValue((mRozmerA3/1000)*(mRozmerB3/1000), ctArithmetic,0.0001);
           mProcento3:= NxRoundByValue(100*((mRestQuantity3/mPlochaKamen)),ctArithmetic,0.01);
         end;
         if mRozmerA4*mRozmerB4>0 then begin

            mRestStoreCardBO:=mSite.BaseObjectSpace.CreateObject(Class_StoreCard);
            mRestStoreCardBO.New;
            mRestStoreCardBO.Prefill;
            mRestStoreCardBO.SetFieldValueAsString('X_Povrch_ID',mCurrBO.GetFieldValueAsString('X_Material_ID.X_Povrch_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Kamen_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Kamen_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Tloustka_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Tloustka_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Nazev_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Nazev_ID'));
            mRestStoreCardBO.SetFieldValueAsInteger('X_Jakost', mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_Jakost'));
            mRestStoreCardBO.SetFieldValueAsInteger('X_rozmer_A',trunc(mRozmerA4));
            mRestStoreCardBO.SetFieldValueAsInteger('X_rozmer_B',trunc(mRozmerB4));
            mRestStoreCardBO.SetFieldValueAsString('StoreMenuItem_ID','1000000101');
            mRestStoreCardBO.SetFieldValueAsString('X_sarze',mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze'));
            mRestStoreCardBO.SetFieldValueAsString('Code',
             AnsiLeftStr(
             Format('%s-%s-%s-%s-%s-%s-%s-%s',
              [mRestStoreCardBO.GetFieldValueAsString('X_Kamen_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_nazev_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_povrch_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_tloustka_ID.code'),
               IntToStr(mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_Jakost')),
               AnsiRightStr('000'+IntToStr(trunc(mRozmerA4)),4),
               AnsiRightStr('000'+IntToStr(trunc(mRozmerB4)),4),
               mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze')]),40));
             mRestStoreCardBO.SetFieldValueAsString('Name',
             Format('%s %s %s šarže: %s ',
              [mRestStoreCardBO.GetFieldValueAsString('X_nazev_ID.name'),
               mRestStoreCardBO.GetFieldValueAsString('X_povrch_ID.name'),
               mRestStoreCardBO.GetFieldValueAsString('X_tloustka_ID.name'),
               mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze')]));
             mRestStoreCardBO.SetFieldValueAsString('StoreCardCategory_ID','2000000101');
             mRestStoreCardBO.SetFieldValueAsString('VatRate_ID','02100X0000');
            mUnits:=mRestStoreCardBO.GetLoadedCollectionMonikerForFieldCode(mRestStoreCardBO.GetFieldCode('StoreUnits'));
            mUnits.BusinessObject[0].SetFieldValueAsFloat('Weight',mRestStoreCardBO.GetFieldValueAsFloat('X_tloustka_ID.X_FieldSize'));
            mUnits.BusinessObject[0].SetFieldValueAsString('Code','m2');
           mRestStoreCardBO.SetFieldValueAsString('MainUnitCode','m2');
           mRestStoreCardBO.SetFieldValueAsString('X_OrderRow_ID',mCurrBO.OID);
           mRestStoreCardBO.save;
           mRestStoreCard4_ID:=mRestStoreCardBO.OID;
           mRestStoreCardBO.Free;
           mRestQuantity4:=NxRoundByValue((mRozmerA4/1000)*(mRozmerB4/1000), ctArithmetic,0.0001);
           mProcento4:= NxRoundByValue(100*((mRestQuantity4/mPlochaKamen)),ctArithmetic,0.01);
         end;
         if mRozmerA5*mRozmerB5>0 then begin

            mRestStoreCardBO:=mSite.BaseObjectSpace.CreateObject(Class_StoreCard);
            mRestStoreCardBO.New;
            mRestStoreCardBO.Prefill;
            mRestStoreCardBO.SetFieldValueAsString('X_Povrch_ID',mCurrBO.GetFieldValueAsString('X_Material_ID.X_Povrch_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Kamen_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Kamen_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Tloustka_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Tloustka_ID'));
            mRestStoreCardBO.SetFieldValueAsString('X_Nazev_ID', mCurrBO.GetFieldValueAsString('X_Material_ID.X_Nazev_ID'));
            mRestStoreCardBO.SetFieldValueAsInteger('X_Jakost', mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_Jakost'));
            mRestStoreCardBO.SetFieldValueAsInteger('X_rozmer_A',trunc(mRozmerA5));
            mRestStoreCardBO.SetFieldValueAsInteger('X_rozmer_B',trunc(mRozmerB5));
            mRestStoreCardBO.SetFieldValueAsString('StoreMenuItem_ID','1000000101');
            mRestStoreCardBO.SetFieldValueAsString('X_sarze',mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze'));
            mRestStoreCardBO.SetFieldValueAsString('Code',
             AnsiLeftStr(
             Format('%s-%s-%s-%s-%s-%s-%s-%s',
              [mRestStoreCardBO.GetFieldValueAsString('X_Kamen_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_nazev_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_povrch_ID.code'),
               mRestStoreCardBO.GetFieldValueAsString('X_tloustka_ID.code'),
               IntToStr(mCurrBO.GetFieldValueAsInteger('X_Material_ID.X_Jakost')),
               AnsiRightStr('000'+IntToStr(trunc(mRozmerA5)),4),
               AnsiRightStr('000'+IntToStr(trunc(mRozmerB5)),4),
               mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze')]),40));
             mRestStoreCardBO.SetFieldValueAsString('Name',
             Format('%s %s %s šarže: %s ',
              [mRestStoreCardBO.GetFieldValueAsString('X_nazev_ID.name'),
               mRestStoreCardBO.GetFieldValueAsString('X_povrch_ID.name'),
               mRestStoreCardBO.GetFieldValueAsString('X_tloustka_ID.name'),
               mCurrBO.GetFieldValueAsString('X_Material_ID.X_sarze')]));
             mRestStoreCardBO.SetFieldValueAsString('StoreCardCategory_ID','2000000101');
             mRestStoreCardBO.SetFieldValueAsString('VatRate_ID','02100X0000');
            mUnits:=mRestStoreCardBO.GetLoadedCollectionMonikerForFieldCode(mRestStoreCardBO.GetFieldCode('StoreUnits'));
            mUnits.BusinessObject[0].SetFieldValueAsString('Code','m2');
            mUnits.BusinessObject[0].SetFieldValueAsFloat('Weight',mRestStoreCardBO.GetFieldValueAsFloat('X_tloustka_ID.X_FieldSize'));
           mRestStoreCardBO.SetFieldValueAsString('MainUnitCode','m2');
           mRestStoreCardBO.SetFieldValueAsString('X_OrderRow_ID',mCurrBO.OID);
           mRestStoreCardBO.save;
           mRestStoreCard5_ID:=mRestStoreCardBO.OID;
           mRestStoreCardBO.Free;
           mRestQuantity5:=NxRoundByValue((mRozmerA5/1000)*(mRozmerB5/1000), ctArithmetic,0.0001);
           mProcento5:= NxRoundByValue(100*((mRestQuantity5/mPlochaKamen)),ctArithmetic,0.01);
         end;
         //tvorba OutgoingTransformation
         mOTBO:=TNxHeaderBusinessObject(msite.BaseObjectSpace.CreateObject(Class_OutgoingTransformation));
         mOTBO.New;
         mOTBO.Prefill;
         motbo.SetFieldValueAsString('DocQueue_ID','T200000101');
         mOTBO.SetFieldValueAsString('Firm_ID',mCurrBO.GetFieldValueAsString('Parent_ID.Firm_ID'));
         mOTBO.SetFieldValueAsString('X_OrderRow_ID',mCurrBO.OID);
         mOTRows:=motbo.Rows;
         mOTRowBO:=mOTRows.AddNewObject;
         mOTRowBO.Prefill;
         mOTRowBO.SetFieldValueAsString('Store_ID',cStore_ID);
         mOTRowBo.SetFieldValueAsString('StoreCard_ID',mCurrBO.GetFieldValueAsString('X_Material_ID'));
         mOTRowBO.SetFieldValueAsFloat('Quantity',mPlochaKamen);
         mOTRowBO.SetFieldValueAsString('Division_ID',cDivision_ID);
         mOtRowbo.SetFieldValueAsString('BusOrder_ID',mCurrBO.GetFieldValueAsString('BusOrder_ID'));
         mOTBO.save;

         mInputParams := TNxParameters.Create;
         mParam :=  mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
         mParam.AsString := 'S200000101';
         mImportMan := NxCreateDocumentImportManager(msite.BaseObjectSpace, Class_OutgoingTransformation, Class_IncomingTransformation);
         try
            mImportMan.AddInputDocument(mOTBO.OID);
            mImportMan.LoadParams(mInputParams);
            mImportMan.Execute;
            mImportMan.CheckOutputDocument;
            if Assigned(mImportMan.OutputDocument) then begin
              mITBO:=TNxHeaderBusinessObject(mImportMan.OutputDocument);
              mITBO.SetFieldValueAsString('DocQueue_ID', 'S200000101'); // musi byt...
              mITBO.SetFieldValueAsString('Firm_ID', mCurrBO.GetFieldValueAsString('Parent_ID.Firm_ID'));
              mITBO.SetFieldValueAsString('X_OrderRow_ID',mCurrBO.OID);
              mITBO.SetFieldValueAsInteger('AutoFillRowsPriceTransCoef',0);
              mITRows:=mitbo.rows;
              mITRows.DeleteAll;
              mITRowBO:=mITRows.AddNewObject;
              mITRowBO.Prefill;
              mITRowBO.SetFieldValueAsString('Store_ID', cstore_ID);
              mITRowBO.SetFieldValueAsString('StoreCard_ID',mCurrBO.getFieldValueAsString('StoreCard_ID'));
              mitrowbo.SetFieldValueAsFloat('Quantity',mQuantity);
              mITRowBO.SetFieldValueAsFloat('PercentPriceTransformationCoef',100-(mProcento+mProcento2+mProcento3+mProcento4+mProcento5));
              mITRowBO.SetFieldValueAsString('Division_ID',cdivision_ID);
              mITrowbo.SetFieldValueAsString('BusOrder_ID',mCurrBO.GetFieldValueAsString('BusOrder_ID'));
              if (mPlochaKamen-((mQuantity*mPlochaVyrobekSodpadem)+mRestQuantity))>0 then begin
                mITRowBO:=mITRows.AddNewObject;
                mITRowBO.Prefill;
                mITRowBO.SetFieldValueAsString('Store_ID', cstore_ID);
                mITRowBO.SetFieldValueAsString('StoreCard_ID',cOdpadKarta_ID);
                mitrowbo.SetFieldValueAsFloat('Quantity',(mPlochaKamen-((mQuantity*mPlochaVyrobekSodpadem)+mRestQuantity+mRestQuantity2+mRestQuantity3+mRestQuantity4+mRestQuantity5)));
                mITRowBO.SetFieldValueAsFloat('PercentPriceTransformationCoef',0);
                mITRowBO.SetFieldValueAsString('Division_ID',cdivision_ID);
                mITrowbo.SetFieldValueAsString('BusOrder_ID',mCurrBO.GetFieldValueAsString('BusOrder_ID'));
              end;
              if (mRestQuantity>0) and not(NxIsEmptyOID(mRestStoreCard_ID)) then begin
                mITRowBO:=mITRows.AddNewObject;
                mITRowBO.Prefill;
                mITRowBO.SetFieldValueAsString('Store_ID', cstore_ID);
                mITRowBO.SetFieldValueAsString('StoreCard_ID',mRestStoreCard_ID);
                mitrowbo.SetFieldValueAsFloat('Quantity',mRestQuantity);
                mITRowBO.SetFieldValueAsFloat('PercentPriceTransformationCoef',mProcento);
                mITRowBO.SetFieldValueAsString('Division_ID',cdivision_ID);
                mITrowbo.SetFieldValueAsString('BusOrder_ID',mCurrBO.GetFieldValueAsString('BusOrder_ID'));
              end;
              if (mRestQuantity2>0) and not(NxIsEmptyOID(mRestStoreCard2_ID)) then begin
                mITRowBO:=mITRows.AddNewObject;
                mITRowBO.Prefill;
                mITRowBO.SetFieldValueAsString('Store_ID', cstore_ID);
                mITRowBO.SetFieldValueAsString('StoreCard_ID',mRestStoreCard2_ID);
                mitrowbo.SetFieldValueAsFloat('Quantity',mRestQuantity2);
                mITRowBO.SetFieldValueAsFloat('PercentPriceTransformationCoef',mProcento2);
                mITRowBO.SetFieldValueAsString('Division_ID',cdivision_ID);
                mITrowbo.SetFieldValueAsString('BusOrder_ID',mCurrBO.GetFieldValueAsString('BusOrder_ID'));
              end;
              if (mRestQuantity3>0) and not(NxIsEmptyOID(mRestStoreCard3_ID)) then begin
                mITRowBO:=mITRows.AddNewObject;
                mITRowBO.Prefill;
                mITRowBO.SetFieldValueAsString('Store_ID', cstore_ID);
                mITRowBO.SetFieldValueAsString('StoreCard_ID',mRestStoreCard3_ID);
                mitrowbo.SetFieldValueAsFloat('Quantity',mRestQuantity3);
                mITRowBO.SetFieldValueAsFloat('PercentPriceTransformationCoef',mProcento3);
                mITRowBO.SetFieldValueAsString('Division_ID',cdivision_ID);
                mITrowbo.SetFieldValueAsString('BusOrder_ID',mCurrBO.GetFieldValueAsString('BusOrder_ID'));
              end;
              if (mRestQuantity4>0) and not(NxIsEmptyOID(mRestStoreCard4_ID)) then begin
                mITRowBO:=mITRows.AddNewObject;
                mITRowBO.Prefill;
                mITRowBO.SetFieldValueAsString('Store_ID', cstore_ID);
                mITRowBO.SetFieldValueAsString('StoreCard_ID',mRestStoreCard4_ID);
                mitrowbo.SetFieldValueAsFloat('Quantity',mRestQuantity4);
                mITRowBO.SetFieldValueAsFloat('PercentPriceTransformationCoef',mProcento4);
                mITRowBO.SetFieldValueAsString('Division_ID',cdivision_ID);
                mITrowbo.SetFieldValueAsString('BusOrder_ID',mCurrBO.GetFieldValueAsString('BusOrder_ID'));
              end;
              if (mRestQuantity5>0) and not(NxIsEmptyOID(mRestStoreCard5_ID)) then begin
                mITRowBO:=mITRows.AddNewObject;
                mITRowBO.Prefill;
                mITRowBO.SetFieldValueAsString('Store_ID', cstore_ID);
                mITRowBO.SetFieldValueAsString('StoreCard_ID',mRestStoreCard5_ID);
                mitrowbo.SetFieldValueAsFloat('Quantity',mRestQuantity5);
                mITRowBO.SetFieldValueAsFloat('PercentPriceTransformationCoef',mProcento5);
                mITRowBO.SetFieldValueAsString('Division_ID',cdivision_ID);
                mITrowbo.SetFieldValueAsString('BusOrder_ID',mCurrBO.GetFieldValueAsString('BusOrder_ID'));
              end;
              mITBO.save;

            end;
         Except
          NxShowSimpleMessage('Něco se nepovedlo. '+ExceptionMessage,mSite);
         end;
           mMaterialStoreCardBO:=msite.BaseObjectSpace.CreateObject(Class_StoreCard);
           mMaterialStoreCardBO.Load(mCurrBO.GetFieldValueAsString('X_Material_ID'),nil);
           mMaterialStoreCardBO.SetFieldValueAsString('StoreMenuItem_ID','3000000101');
           mMaterialStoreCardBO.save;
           mMaterialStoreCardBO.free;
         NxShowSimpleMessage('Vyrobil jsem '+FloatToStr(mQuantity)+ ' výrobků s názvem '+mVyrobekName+'.', mSite);
       end;
    end;
  end;
 end;
end;

function GetZeroRest(var bSite:TSiteForm;var ZeroResult:integer):boolean;
var
 mForm: TForm;
 mButOk, mButCancel : TButton;
 mResult:integer;
 mLabel:TLabel;
begin
 Result:=False;
  if bSite <> nil then begin
    mForm:= TForm.Create(BSite);
    mForm.Left:= 300;
    mForm.Top:= 100;
    mForm.Width:= 400;
    mForm.Height:= 130;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Nulový zbytek';

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Zadali jste nulový zbytek, potvrďte výrobu z celého materiálu.';
    mLabel.Top := 10;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 300;

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'Beze zbytku';
    mButOk.Top := 50;
    mButOk.Left := 212;
    mButOk.Height := 24;
    mButOk.Width := 100;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 50;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(BSite);
    ZeroResult:=mResult;
    if mResult = 1 then begin

        Result:=true;
    end;
  end;
end;

function GetPLMData(var bSite:TSiteForm; var aVyrobekName, aPlochaVyrobekS, aPlochaVyrobeksOdpademS, aPlochaKamenS, aMatName:string;
                    var aQuantity, aRozmerA, aRozmerB, aRozmerA2, aRozmerB2, aRozmerA3, aRozmerB3, aRozmerA4, aRozmerB4, aRozmerA5, aRozmerB5:Extended; var aResult:Integer):Boolean;
var
 mForm: TForm;
 mButOk, mButCancel : TButton;
 mResult:integer;
 mLabel:TLabel;
 mEd:TEdit;
 mNumEd1, mNumEd2, mNumEd3:TNumEdit;
 mNumEd4, mNumEd5, mNumEd6, mNumEd7:TNumEdit;
 mNumEd8, mNumEd9, mNumEd10, mNumEd11:TNumEdit;
begin
 Result:=False;
  if bSite <> nil then begin
    mForm:= TForm.Create(BSite);
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 600;
    mForm.Height:= 315;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Zadejte údaje pro výrobu:';

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Výrobek '+aVyrobekName+' čistá plocha ' +aPlochaVyrobekS+'  s odpadem '+aPlochaVyrobeksOdpademS;
    mLabel.Top := 10;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 200;
    mLabel.Font.Size := 12;
    mlabel.Font.Style := [fsBold];

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Materiál '+aMatName+' plocha ' +aPlochaKamenS;
    mLabel.Top := 30;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 200;
    mLabel.Font.Size := 11;
    //mlabel.Font.Style := [fsBold];


    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Počet kusů:';
    mLabel.Top := 70;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mNumEd1 := TNumEdit.Create(mForm);
    mNumEd1.Left := 125;
    mNumEd1.Top := 70;
    mNumEd1.Width := 80;
    mNumed1.DecimalPlaces:=0;
    mNumEd1.Value := aQuantity;
    mNumEd1.Parent := mForm;




    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Údaje pro zbytek';
    mLabel.Top := 100;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 12;
    mlabel.Font.Style := [fsBold];

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Zbytek 1';
    mLabel.Top := 120;
    mLabel.Left := 135;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Zbytek 2';
    mLabel.Top := 120;
    mLabel.Left := 215;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Zbytek 3';
    mLabel.Top := 120;
    mLabel.Left := 295;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Zbytek 4';
    mLabel.Top := 120;
    mLabel.Left := 375;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Zbytek 5';
    mLabel.Top := 120;
    mLabel.Left := 455;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Rozměr A v mm:';
    mLabel.Top := 146;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mNumEd2 := TNumEdit.Create(mForm);
    mNumEd2.Left := 125;
    mNumEd2.Top := 146;
    mNumEd2.Width := 60;
    mNumed2.DecimalPlaces:=0;
    mNumEd2.Value := aRozmerA;
    mNumEd2.Parent := mForm;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Rozměr B v mm:';
    mLabel.Top := 171;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mNumEd3 := TNumEdit.Create(mForm);
    mNumEd3.Left := 125;
    mNumEd3.Top := 171;
    mNumEd3.Width := 60;
    mNumed3.DecimalPlaces:=0;
    mNumEd3.Value := aRozmerB;
    mNumEd3.Parent := mForm;

    mNumEd4 := TNumEdit.Create(mForm);
    mNumEd4.Left := 205;
    mNumEd4.Top := 146;
    mNumEd4.Width := 60;
    mNumed4.DecimalPlaces:=0;
    mNumEd4.Value := aRozmerA2;
    mNumEd4.Parent := mForm;

    mNumEd5 := TNumEdit.Create(mForm);
    mNumEd5.Left := 205;
    mNumEd5.Top := 171;
    mNumEd5.Width := 60;
    mNumed5.DecimalPlaces:=0;
    mNumEd5.Value := aRozmerB2;
    mNumEd5.Parent := mForm;

    mNumEd6 := TNumEdit.Create(mForm);
    mNumEd6.Left := 285;
    mNumEd6.Top := 146;
    mNumEd6.Width := 60;
    mNumed6.DecimalPlaces:=0;
    mNumEd6.Value := aRozmerA3;
    mNumEd6.Parent := mForm;

    mNumEd7 := TNumEdit.Create(mForm);
    mNumEd7.Left := 285;
    mNumEd7.Top := 171;
    mNumEd7.Width := 60;
    mNumed7.DecimalPlaces:=0;
    mNumEd7.Value := aRozmerB3;
    mNumEd7.Parent := mForm;

    mNumEd8 := TNumEdit.Create(mForm);
    mNumEd8.Left := 365;
    mNumEd8.Top := 146;
    mNumEd8.Width := 60;
    mNumed8.DecimalPlaces:=0;
    mNumEd8.Value := aRozmerA4;
    mNumEd8.Parent := mForm;

    mNumEd9 := TNumEdit.Create(mForm);
    mNumEd9.Left := 365;
    mNumEd9.Top := 171;
    mNumEd9.Width := 60;
    mNumed9.DecimalPlaces:=0;
    mNumEd9.Value := aRozmerB4;
    mNumEd9.Parent := mForm;

    mNumEd10 := TNumEdit.Create(mForm);
    mNumEd10.Left := 445;
    mNumEd10.Top := 146;
    mNumEd10.Width := 60;
    mNumed10.DecimalPlaces:=0;
    mNumEd10.Value := aRozmerA5;
    mNumEd10.Parent := mForm;

    mNumEd11 := TNumEdit.Create(mForm);
    mNumEd11.Left := 445;
    mNumEd11.Top := 171;
    mNumEd11.Width := 60;
    mNumed11.DecimalPlaces:=0;
    mNumEd11.Value := aRozmerB5;
    mNumEd11.Parent := mForm;


    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 230;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 230;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(BSite);
    aResult:=mResult;
    if mResult = 1 then begin
        aQuantity:=mNumEd1.value;
        aRozmerA:=mNumEd2.Value;
        aRozmerB:=mnumed3.value;
        aRozmerA2:=mNumEd4.Value;
        aRozmerB2:=mnumed5.value;
        aRozmerA3:=mNumEd6.Value;
        aRozmerB3:=mnumed7.value;
        aRozmerA4:=mNumEd8.Value;
        aRozmerB4:=mnumed9.value;
        aRozmerA5:=mNumEd10.Value;
        aRozmerB5:=mnumed11.value;
        Result:=true;
    end;
  end;
end;

begin
end.