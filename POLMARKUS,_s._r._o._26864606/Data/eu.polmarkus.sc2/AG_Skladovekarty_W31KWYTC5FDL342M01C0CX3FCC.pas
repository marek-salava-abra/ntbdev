uses 'eu.polmarkus.sc2.ParseData', 'eu.polmarkus.sc2.Progress';

{procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import KN';
  mAction.Items.Add('Nový import');
  //mAction.Items.Add('Revize');
  mAction.Hint := 'Provede import z csv';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @ImportData;

end;  }

procedure ImportData(sender:Tcomponent; index:integer);
var
 mSite:TsiteForm;
 mOS:TNxCustomObjectSpace;
 mSMBO, mMenuLinkBO, mFirmBO:TNxCustomBusinessObject;
 mUnits:TNxCustomBusinessMonikerCollection;
 mUnit:TNxCustomBusinessObject;
 mList, mSToreCardList:TStringList;
 mopenDLG:TOpenDialog;
 mParams, mParRow : TNxParameters;
 i, j, k:integer;
 mFirm_ID:String;
 mNew:Boolean;
 mGRows : TMultiGrid;
 mNazev,mNIP,mValuta,mPSC,mObec,mUlica,mCislo_domu,mSupplier_ID,mStoreCard_ID, mSMIL_ID:string;
 mIndex, mLevel4, mLevel3, mLevel1, mLevel2:string;
 mMenuItem_ID4, mMenuItem_ID3, mMenuItem_ID2, mMenuItem_ID1, mIndexPl, mPLName, mPLhurt, mEAN:string;
 mCount:extended;
 mTempStr, mKN_ID:string;
 mINDEKS,mNAZWA,mSTATUS,mOPAKOWANIE,mMnoznik,mJM,mWaga,mWaga_OP_Zbiorczego,mILOSC_NA_PALECIE,mWAGA_NA_PALECIE,mKod_celny:string;
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:=msite.BaseObjectSpace;
  if index=0 then begin
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      try
        mList := TStringList.Create;
        mList.LoadFromFile(mOpenDlg.FileName);
        //mParams := ParseData(mlist);
        j:=mList.count;
        try
           ProgressInit(mSite, 'Import karet...', j);
           for i := 1 to j - 1 do begin
            mTempStr:=mList.Strings[i];
            mINDEKS:=NxTrapStr(mTempStr,';');
            mNAZWA:=NxTrapStr(mTempStr,';');
            mSTATUS:=NxTrapStr(mTempStr,';');
            mOPAKOWANIE:=NxTrapStr(mTempStr,';');
            mMnoznik:=NxTrapStr(mTempStr,';');
            mJM:=NxTrapStr(mTempStr,';');
            mWaga:=NxTrapStr(mTempStr,';');
            mWaga_OP_Zbiorczego:=NxTrapStr(mTempStr,';');
            mILOSC_NA_PALECIE:=NxTrapStr(mTempStr,';');
            mWAGA_NA_PALECIE:=NxTrapStr(mTempStr,';');
            mKod_celny:=NxTrapStr(mTempStr,';');
            if not(NxIsBlank(mKod_celny)) then begin
               mKN_ID:=GetKN_ID(mOS,mKod_celny+'00');
               if not(NxIsEmptyOID(mKN_ID)) then begin
                  mStoreCard_ID:=GetStoreCard_ID(mOS,mINDEKS);
                  if not(NxIsEmptyOID(mStoreCard_ID)) then begin
                    mSMBO:=mOS.CreateObject(Class_StoreCard);
                    mSMBO.Load(mStoreCard_ID,nil);
                    msmbo.SetFieldValueAsString('IntrastatCommodity_ID',mKN_ID);
                    msmbo.SetFieldValueAsString('IntrastatExtraType_ID','A000000000');
                    if NxIBStrToFloat(mWaga)>0.001 then mSMBO.SetFieldValueAsFloat('IntrastatWeight',NxIBStrToFloat(mWaga)) else mSMBO.SetFieldValueAsFloat('IntrastatWeight',1);
                    mSMBO.save;
                    mSMBO.free;
                  end;
               end;
            end;
          ProgressSetPos(i+1);
          end;
          ProgressDispose();
        finally


        end;
      finally
      end;
    end;
  finally
  end;
  end;

end;
begin
end.