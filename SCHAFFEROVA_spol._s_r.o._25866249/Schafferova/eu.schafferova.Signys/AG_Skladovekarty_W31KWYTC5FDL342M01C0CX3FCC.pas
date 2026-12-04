uses 'eu.schafferova.signys.fce';

{procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TBasicAction;

begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;

  mBut:= Self.GetNewAction;
  mBut.ShowControl := True;
  mBut.ShowMenuItem := True;
  mBut.Caption := 'Import Signys';
  mBut.Category := 'tabList';
  mBut.OnExecute := @ImportSignys;
end;
                }
Procedure ImportSignys(sender:tcomponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 i,j:integer;
 mOpenDlg:TOpenDialog;
 mXMLHead:TNxScriptingXMLWrapper;
 mBO, mSMBO, mStorePrice:TNxCustomBusinessObject;
 mStoreCard_ID:string;
 mUnits, mEans, mStorePrices:TNxCustomBusinessMonikerCollection;
 mCena:Extended;
 mCountry_ID:string;
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:=mSite.BaseObjectSpace;
 mOpenDlg := TOpenDialog.Create(Sender);
  if mOpenDlg.Execute then begin
       mXMLHead:=TNxScriptingXMLWrapper.create;
       mXMLHead.loadFromFile(mOpenDlg.FileName);
       if mXMLHead.getElementsCountInArray('cenik')>0 then begin
         j:=mXMLHead.getElementsCountInArray('cenik');
         WaitWin.StartProgress('Čekejte, prosím ...', '', mXMLHead.getElementsCountInArray('cenik'));
          for i:=0 to mXMLHead.getElementsCountInArray('cenik')-1 do begin
            mStoreCard_Id:='';
            if not(NxIsBlank(mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].OID_ABRA'))) then mStoreCard_ID:=GetStoreCardIDforID(mOS,mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].OID_ABRA'));
            if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetStoreCardIDForIDS(mOS,mXMLHead.getElementAsString('cenik_inter['+IntToStr(i)+'].OID_SIGNYS'));
            if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetStoreCard_ID(mOS,mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].KTGREF'));
            if not(NxIsEmptyOID(mStoreCard_ID)) then begin
              mBO:=mOS.CreateObject(Class_StoreCard);
              mBO.Load(mStoreCard_ID,nil);
              if NxIsBlank(mBO.GetFieldValueAsString('X_OID_SIGNYS')) then mBO.SetFieldValueAsString('X_OID_SIGNYS',mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].OID_SIGNYS'));
              if mBO.NeedSave then mBo.Save;
              mbo.free;
            end;
            if NxIsEmptyOID(mStoreCard_ID) then begin
              mBO:=mOS.CreateObject(Class_StoreCard);
              mBO.New;
              mBO.Prefill;
              mBO.SetFieldValueAsString('Code',mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].KTGREF'));
              mBO.SetFieldValueAsString('X_OID_SIGNYS',mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].OID_SIGNYS'));
              mBO.SetFieldValueAsString('Name',mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].NAZEV'));
              mBO.SetFieldValueAsString('Note',mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].POZNAMKA'));
              if NxIBStrToFloat(mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].VYRCISLA'))>0 then mbo.SetFieldValueAsInteger('Category',1);
              if NxIBStrToFloat(mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].SARZE'))>0 then mbo.SetFieldValueAsInteger('Category',2);
              mBO.SetFieldValueAsBoolean('X_Active',false);
              mBO.SetFieldValueAsString('StoreCardCategory_ID','1000000102');
              mBO.SetFieldValueAsString('VatRate_ID',GetVatRate_ID(mOS,IntToStr(trunc(NxIBStrToFloat((mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].SAZBADPH')))))));
              if not(NxIsBlank(mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].CAROVYKOD'))) and (Length(mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].CAROVYKOD'))<15) then begin
                mUnits:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('StoreUnits'));
                mUnits.BusinessObject[0].SetFieldValueAsString('EAN',mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].CAROVYKOD'));
                mEans:=mUnits.BusinessObject[0].GetLoadedCollectionMonikerForFieldCode(mUnits.BusinessObject[0].GetFieldCode('StoreEans'));
                mEans.BusinessObject[0].SetFieldValueAsString('X_HIBC_FirmPrefix',mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].KODVYR'));
              end;
              if (NxIsBlank(mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].CAROVYKOD'))) and  not(NxIsBlank(mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].GTIN'))) and (Length(mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].GTIN'))<15) then begin
                mUnits:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('StoreUnits'));
                mUnits.BusinessObject[0].SetFieldValueAsString('EAN',mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].GTIN'));
              end;
              mBO.SetFieldValueAsString('X_SCState_ID','43C1000101');
              mCountry_ID:=GetCountry_ID(mOS,mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].KODZEMEPUVODU'));
              if not(NxIsEmptyOID(mCountry_ID)) then mBO.SetFieldValueAsString('Country_ID',mCountry_ID);
              mBO.SetFieldValueAsInteger('X_Owner',2);
              mBO.Save;
              mStoreCard_ID:=mBO.OID;
              mbo.free;
              mCena:=0;
              mCena:=NxIBStrToFloat(mXMLHead.getElementAsString('cenik['+IntToStr(i)+'].PRODEJ'));
             if mcena>0 then begin
              mSMBO:=mOS.CreateObject(Class_StorePrice);
              mSMBO.New;
              mSMBO.SetFieldValueAsString('StoreCard_id',mStoreCard_ID);
              msmbo.SetFieldValueAsString('PriceList_ID','2100000101');
              mStorePrices:=mSMBO.GetCollectionMonikerForFieldCode(mSMBO.GetFieldCode('PriceRows'));
               mStorePrice:=mStorePrices.AddNewObject;
               mStorePrice.SetFieldValueAsString('Price_ID','1000000102');
               mStorePrice.SetFieldValueAsString('Qunit', mSMBO.GetFieldValueAsString('StoreCard_id.MainUnitCode'));
               mStorePrice.SetFieldValueAsFloat('UnitRate',1);
               mStorePrice.SetFieldValueAsFloat('Amount',(mCena));
              mSMBO.Save;
              mSMBO.Free;
              end;
            end;
            WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(j));
            WaitWin.StepIt;
          end;

         WaitWin.Stop;
       end;
  end;

end;

begin
end.