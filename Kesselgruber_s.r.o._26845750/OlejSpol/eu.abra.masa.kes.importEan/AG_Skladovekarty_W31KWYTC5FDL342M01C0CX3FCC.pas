{procedure InitSite_Hook(Self: TSiteForm);
var
  mAct, mAct2: TBasicAction;
  mAlist:TActionList;
  i:Integer;
begin
  mAlist:=self.GetMainActionList;
  mAct := Self.GetNewAction;
  mAct.Caption := 'Import EAN';
  mAct.Category := 'tabList';
  mAct.OnExecute := @ImportEAN;
end; }

Procedure ImportEAN(sender:TComponent);
var
 mSite:TSiteForm;
 i,j:integer;
 mList, mNotFoundList:TStringList;
 mOpenDlg:TOpenDialog;
 mOS:TNxCustomObjectSpace;
 mTempStr, mStoreCard_ID, mUnit_ID:String;
 mSCBO, mUnitBO:TNxCustomBusinessObject;
 mUnits:TNxCustomBusinessMonikerCollection;
 mProduct_Code, mKod_abra, mtyp_baleni, mPocet_ks_baleni, mbalast, msirka, mhloubka, mvyska, mGeneral_Material_Status, mPlant_Material_Status_Code, mProduct_upper_case, mAlternative_UoM_for_stockkeeping, mInternational_Article_Number:string;
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:=mSite.BaseObjectSpace;
 mList:=tstringlist.create;
 mNotFoundList:=TStringList.create;
 mOpenDlg := TOpenDialog.Create(Sender);
  if mOpenDlg.Execute then begin
    mList.LoadFromFile(mOpenDlg.FileName);
    if mList.Count>0 then begin
       WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
            for i:=1 to mlist.count-1 do begin
             mTempStr:=mlist.Strings[i];
             mProduct_Code:=NxTrim(NxTrapStr(mTempStr,';'),'"');
             mKod_abra:=NxTrim(NxTrapStr(mTempStr,';'),'"');
             mtyp_baleni:=NxTrim(NxTrapStr(mTempStr,';'),'"');
             mPocet_ks_baleni:=NxTrim(NxTrapStr(mTempStr,';'),'"');
             mbalast:=NxTrim(NxTrapStr(mTempStr,';'),'"');
             msirka:=NxTrim(NxTrapStr(mTempStr,';'),'"');
             mhloubka:=NxTrim(NxTrapStr(mTempStr,';'),'"');
             mvyska:=NxTrim(NxTrapStr(mTempStr,';'),'"');
             mGeneral_Material_Status:=NxTrim(NxTrapStr(mTempStr,';'),'"');
             mPlant_Material_Status_Code:=NxTrim(NxTrapStr(mTempStr,';'),'"');
             mProduct_upper_case:=NxTrim(NxTrapStr(mTempStr,';'),'"');
             mAlternative_UoM_for_stockkeeping:=NxTrim(NxTrapStr(mTempStr,';'),'"');
             mInternational_Article_Number:=NxTrim(NxTrapStr(mTempStr,';'),'"');
             mStoreCard_ID:=mOS.SQLSelectFirstAsString('Select id from storecards where hidden='+QuotedStr('N')+' and code='+QuotedStr(mKod_abra),'');
             if NxIsEmptyOID(mStoreCard_ID) then mNotFoundList.Add(mKod_abra);
             if not(NxIsEmptyOID(mStoreCard_ID)) and (NxIBStrToFloat(mPocet_ks_baleni)>0) then begin
               mSCBO:=mOS.CreateObject(Class_StoreCard);
               mSCBO.load(mStoreCard_ID,nil);
               mUnits:=mSCBO.GetLoadedCollectionMonikerForFieldCode(mSCBO.GetFieldCode('StoreUnits'));
               if mtyp_baleni='Paleta' then begin
                 mUnit_ID:=mOS.SQLSelectFirstAsString('Select id from storeunits where code='+QuotedStr('pal')+' and parent_id='+QuotedStr(mscbo.OID),'');
               end;
               if mtyp_baleni='Ks' then begin
                 mUnit_ID:=mOS.SQLSelectFirstAsString('Select id from storeunits where code='+QuotedStr('ks')+' and parent_id='+QuotedStr(mscbo.OID),'');
               end;
               if mtyp_baleni='Karton' then begin
                 mUnit_ID:=mOS.SQLSelectFirstAsString('Select id from storeunits where code='+QuotedStr('kar')+' and parent_id='+QuotedStr(mscbo.OID),'');
               end;
               if not(NxIsEmptyOID(mUnit_ID)) then begin
                 for j:=0 to mUnits.count-1 do begin
                   if mUnits.BusinessObject[j].oid=mUnit_ID then begin
                     mUnitBO:=mUnits.BusinessObject[j];
                     mUnitBO.SetFieldValueAsString('EAN',mInternational_Article_Number);
                     mUnitBO.SetFieldValueAsFloat('Width',NxIBStrToFloat(msirka));
                     mUnitBO.SetFieldValueAsFloat('Depth',NxIBStrToFloat(mhloubka));
                     mUnitBO.SetFieldValueAsFloat('Height',NxIBStrToFloat(mvyska));
                   end;
                 end;
               end else begin
                  mUnitBO:=mUnits.AddNewObject;
                  if mtyp_baleni='Ks' then mUnitBO.SetFieldValueAsString('Code','ks');
                  if mtyp_baleni='Paleta' then mUnitBO.SetFieldValueAsString('Code','pal');
                  if mtyp_baleni='Karton' then mUnitBO.SetFieldValueAsString('Code','kar');
                  mUnitBO.SetFieldValueAsFloat('UnitRate',NxIBStrToFloat(mPocet_ks_baleni));
                  mUnitBO.SetFieldValueAsString('EAN',mInternational_Article_Number);
                  mUnitBO.SetFieldValueAsFloat('Width',NxIBStrToFloat(msirka));
                  mUnitBO.SetFieldValueAsFloat('Depth',NxIBStrToFloat(mhloubka));
                  mUnitBO.SetFieldValueAsFloat('Height',NxIBStrToFloat(mvyska));
               end;
               mscbo.save;
               mscbo.free;
             end;
            WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(mList.Count));
            WaitWin.StepIt;
        end;
           WaitWin.Stop;
           NxShowSimpleMessage(mNotFoundList.DelimitedText,mSite);
    end;
  end;
end;

begin
end.