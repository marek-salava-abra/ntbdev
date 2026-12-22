uses 'eu.abra.masa.zjp.UNL.fce';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAct, mAct2: TBasicAction;
  mAlist:TActionList;
  i:Integer;
begin
  mAlist:=self.GetMainActionList;
  mAct := Self.GetNewAction;
  mAct.Caption := 'Import UNL v2';
  mAct.Category := 'tabDetail';
  mAct.OnExecute := @ImportUNL;
end;

Procedure ImportUNL(Sender:TComponent);
var
 mSite:TSiteForm;
 mCurrBO, mRowBO, mPriceBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 i, j, k:integer;
 mList:TStringList;
 mopenDLG:TOpenDialog;
 mParams, mParRow, mParTempRow : TNxParameters;
 mGRows:TMultiGrid;
 mOS:TNxCustomObjectSpace;
 mRozmerA, mSrot, mPrice, mHeadWVAT, mHead:extended;
 mJmenoPLA, mDatum, mStroj,mMaterial, mTloustka, mSirkaPl, mDelkaPl, mHmotnost, mJmeno, mQuantity:string;
 mPlocha, mHmotnostPlechu, mCenaMat, mDelkaRezu, mCasRezu, mPocetStartu, mCasStartu, mCasCelkem:string;
 mCenaRezu, mCenaRezCas,mCenaCelkem,mCasPresunu,mSirkaMezeryMax,mVyska, mSirka:string;
 mPripravaOhyb, mDelkaVm,mCasOhyb, mPocetOhyb, mSlevaOhyb, mZavitPocet, mVelikostZavit,mNakladZavit, mOdjehlovani, mTempStr,mStoreCard_ID, mZavitTyp:string;
 mControl: TControl;
 mDataset: TNxRowsObjectDataSet;
 mPriceList, mTempList:TStringList;
 mOhybStr, mZavitStr, mDelkaOhybStr:string;
 mKoefKG, mSazbaOhyb, mSazbaOhybFinal, mKoefDelka, mPlynSazba, mPlynSpotreba,mPlynMarze, mTotalCista, mTabule, mOhybMarze, mOhybTBC, mZavitMarze, mZavitTBC, mSazbaVRT:Extended;
 mPlynBO:TNxCustomBusinessObject;
 mPlyn_ID, mSuplText,mName, mTypOdjehleni:string;
 mPlasma:boolean;
begin
  mSite:=TComponent(Sender).DynSite;
  if Assigned(msite) then begin
     mCurrBO:=TDynSiteForm(mSite).CurrentObject;
     //mHead:=mCurrBO.GetFieldValueAsFloat('Amount');
     //mHeadWVAT:=mCurrBO.GetFieldValueAsFloat('AmountWithoutVAT');
     if Assigned(mCurrBO) then begin
       if not(TDynSiteForm(mSite).Edit) then begin
        NxShowSimpleMessage('Nejste ve stavu editace, řádky nepůjde vložit.',mSite);
        exit;
       end;
       mOS:=mCurrBO.ObjectSpace;
       if (TDynSiteForm(mSite).Edit) then begin
         mRows:=TNxHeaderBusinessObject(mCurrBO).Rows;
         mOpenDlg := TOpenDialog.Create(Sender);
         mOpenDlg.Filter := 'Soubor s daty (*.unl)|*.unl';
          try
            if mOpenDlg.Execute then begin
              try
                mList := TStringList.Create;
                mList.LoadFromFile(mOpenDlg.FileName);
                mPriceList:=tstringlist.create;
                mOS.SQLSelect(format('Select id from defrolldata where hidden=''N'' and clsid=''WBTN3JFOQZSO54F4YH4NLR5B3G'' and code=''%s'' ',[FormatDateTime('YYYYMM',date)]),mPriceList);
                if mPriceList.Count>0 then begin
                  mPriceBO:=mOS.CreateObject('WBTN3JFOQZSO54F4YH4NLR5B3G');
                  mPriceBO.load(mPriceList.Strings[0],nil);
                end;
                k:=mList.Count;
                mControl:= mSite.FindChildControl('tabRows.grdRows');
                mDataset := TNxRowsObjectDataSet(TMultiGrid(mControl).DataSource.DataSet);
                mDataSet.DisableControls;
                // začátek
                mTotalCista:=0;
                WaitWin.StartProgress('Čekejte, prosím ...', '', k);
                for i:=0 to mlist.count-1 do begin
                   mJmeno:='';
                   mTempStr:=mList.Strings[i];
                   mJmenoPLA:= NxTrapStr(mTempStr, '|');
                   mDatum:= NxTrapStr(mTempStr, '|');
                   mStroj:= NxTrapStr(mTempStr, '|');
                   mMaterial:= NxTrapStr(mTempStr, '|');
                   mTloustka:= NxTrapStr(mTempStr, '|');
                   mSirkaPl:= NxTrapStr(mTempStr, '|');
                   mDelkaPl:= NxTrapStr(mTempStr, '|');
                   mHmotnost:= NxTrapStr(mTempStr, '|');
                   mJmeno:= NxTrapStr(mTempStr, '|');
                   mQuantity:= NxTrapStr(mTempStr, '|');
                   mPlocha:= NxTrapStr(mTempStr, '|');
                   mHmotnostPlechu:= NxTrapStr(mTempStr, '|');
                   mCenaMat:= NxTrapStr(mTempStr, '|');
                   mDelkaRezu:= NxTrapStr(mTempStr, '|');
                   mCasRezu:= NxTrapStr(mTempStr, '|');
                   mPocetStartu:= NxTrapStr(mTempStr, '|');
                   mCasStartu:= NxTrapStr(mTempStr, '|');
                   mCasCelkem:= NxTrapStr(mTempStr, '|');
                   mCenaRezu:= NxTrapStr(mTempStr, '|');
                   mCenaRezCas:= NxTrapStr(mTempStr, '|');
                   mCenaCelkem:= NxTrapStr(mTempStr, '|');
                   mCasPresunu:= NxTrapStr(mTempStr, '|');
                   mSirkaMezeryMax:= NxTrapStr(mTempStr, '|');
                   mVyska:= NxTrapStr(mTempStr, '|');
                   mSirka:= NxTrapStr(mTempStr, '|');
                   mPripravaOhyb:= NxTrapStr(mTempStr, '|');
                   mDelkaVm:= NxTrapStr(mTempStr, '|');
                   mCasOhyb:= NxTrapStr(mTempStr, '|');
                   mPocetOhyb:= NxTrapStr(mTempStr, '|');
                   mSlevaOhyb:= NxTrapStr(mTempStr, '|');
                   mZavitPocet:= NxTrapStr(mTempStr, '|');
                   mVelikostZavit:= NxTrapStr(mTempStr, '|');
                   mNakladZavit:= NxTrapStr(mTempStr, '|');
                   mOdjehlovani:= NxTrapStr(mTempStr, '|');
                   mTotalCista:=mtotalcista+(NxIBStrToFloat(mHmotnostPlechu)*NxIBStrToFloat(mQuantity));
                   if not(NxIsBlank(mJmeno)) then begin
                     if NxSearch(mJmeno,'+',[srAll],0)>0 then begin
                          if UpperCase(Copy(mJmeno,NxSearch(mJmeno,'+',[srAll],0)+1,1))='O' then begin
                            mOhybStr:=Copy(mJmeno,NxSearch(mJmeno,'+',[srAll],0)+1,4);
                            mPocetOhyb:=AnsiRightStr(mOhybStr,3);
                            //mDelkaOhybStr:=AnsiLeftStr(AnsiRightStr(mOhybStr,6),2);
                            mDelkaOhybStr:='1';
                          end;
                        end;
                        if NxSearch(mJmeno,')',[srAll],0)>0 then begin
                           if UpperCase(Copy(mJmeno,NxSearch(mJmeno,')',[srAll],0)+1,1))='Z' then begin
                            mZavitStr:=Copy(mJmeno,NxSearch(mJmeno,')',[srAll],0)+1,4);
                            mZavitTyp:=copy(mZavitStr,2,1);
                            mZavitPocet:=AnsiRightStr(mZavitStr,2);
                           end;
                        end;
                        if NxSearch(mJmeno,'§',[srAll],0)>0 then begin
                          mTypOdjehleni:=Copy(mJmeno,NxSearch(mJmeno,'§',[srAll],0)+1,1);
                        end;
                     if UpperCase(Copy(mJmeno,NxSearch(mJmeno,'+',[srAll],0)+1,1))='O' then mJmeno:=NxTrapStr(mJmeno,'+');
                     if UpperCase(Copy(mJmeno,NxSearch(mJmeno,')',[srAll],0)+1,1))='Z' then mJmeno:=NxTrapStr(mJmeno,')');
                     if NxSearch(mJmeno,'§',[srAll],0)>0 then mJmeno:=NxTrapStr(mJmeno,'§');
                     mStoreCard_ID:=GetOrCreateStoreCard_ID(mOS,mJmeno,mMaterial,mHmotnostPlechu,mTloustka,mVyska,mSirka, mPocetOhyb);
                     end;
                    //NxShowSimpleMessage('v loopu '+FloatToStr(mTotalCista),mSite);
                 WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(k));
                 WaitWin.StepIt;
                end;
                WaitWin.Stop;
                //konec
                WaitWin.StartProgress('Čekejte, prosím ...', '', k);
                        mName:=copy(mOpenDlg.FileName,Nxcharposr('\',mOpenDlg.FileName)+1,100);
                        mName:=Copy(mName,1,Length(mName)-4);
                        mRowBO := mDataSet.CreateBusinessObject;
                        mRowBO.Prefill;
                        mRowBO.SetFieldValueAsInteger('RowType', 0);
                        mRowBO.SetFieldValueAsString('Text', mName);
                        mRowBO.SetFieldValueAsString('Division_ID','1000000101');
                for i:=0 to mlist.count-1 do begin
                   mJmeno:='';
                   mPlasma:=false;
                   mTempStr:=mList.Strings[i];
                   mJmenoPLA:= NxTrapStr(mTempStr, '|');
                   mDatum:= NxTrapStr(mTempStr, '|');
                   mStroj:= NxTrapStr(mTempStr, '|');
                   mMaterial:= NxTrapStr(mTempStr, '|');
                   mTloustka:= NxTrapStr(mTempStr, '|');
                   mSirkaPl:= NxTrapStr(mTempStr, '|');
                   mDelkaPl:= NxTrapStr(mTempStr, '|');
                   mHmotnost:= NxTrapStr(mTempStr, '|');
                   mJmeno:= NxTrapStr(mTempStr, '|');
                   mQuantity:= NxTrapStr(mTempStr, '|');
                   mPlocha:= NxTrapStr(mTempStr, '|');
                   mHmotnostPlechu:= NxTrapStr(mTempStr, '|');
                   mCenaMat:= NxTrapStr(mTempStr, '|');
                   mDelkaRezu:= NxTrapStr(mTempStr, '|');
                   mCasRezu:= NxTrapStr(mTempStr, '|');
                   mPocetStartu:= NxTrapStr(mTempStr, '|');
                   mCasStartu:= NxTrapStr(mTempStr, '|');
                   mCasCelkem:= NxTrapStr(mTempStr, '|');
                   mCenaRezu:= NxTrapStr(mTempStr, '|');
                   mCenaRezCas:= NxTrapStr(mTempStr, '|');
                   mCenaCelkem:= NxTrapStr(mTempStr, '|');
                   mCasPresunu:= NxTrapStr(mTempStr, '|');
                   mSirkaMezeryMax:= NxTrapStr(mTempStr, '|');
                   mVyska:= NxTrapStr(mTempStr, '|');
                   mSirka:= NxTrapStr(mTempStr, '|');
                   mPripravaOhyb:= NxTrapStr(mTempStr, '|');
                   mDelkaVm:= NxTrapStr(mTempStr, '|');
                   mCasOhyb:= NxTrapStr(mTempStr, '|');
                   mPocetOhyb:= NxTrapStr(mTempStr, '|');
                   mSlevaOhyb:= NxTrapStr(mTempStr, '|');
                   mZavitPocet:= NxTrapStr(mTempStr, '|');
                   mVelikostZavit:= NxTrapStr(mTempStr, '|');
                   mNakladZavit:= NxTrapStr(mTempStr, '|');
                   mOdjehlovani:= NxTrapStr(mTempStr, '|');
                   if not(NxIsBlank(mJmeno)) then begin
                       if NxSearch(mJmeno,'+',[srAll],0)>0 then begin
                          if UpperCase(Copy(mJmeno,NxSearch(mJmeno,'+',[srAll],0)+1,1))='O' then begin
                              mOhybStr:=Copy(mJmeno,NxSearch(mJmeno,'+',[srAll],0)+1,4);
                              mPocetOhyb:=AnsiRightStr(mOhybStr,3);
                              //mDelkaOhybStr:=AnsiLeftStr(AnsiRightStr(mOhybStr,6),2);
                              mDelkaOhybStr:='1';
                          end;
                        end;
                        if NxSearch(mJmeno,')',[srAll],0)>0 then begin
                           if UpperCase(Copy(mJmeno,NxSearch(mJmeno,')',[srAll],0)+1,1))='Z' then begin
                            mZavitStr:=Copy(mJmeno,NxSearch(mJmeno,')',[srAll],0)+1,4);
                            mZavitTyp:=copy(mZavitStr,2,1);
                            mZavitPocet:=AnsiRightStr(mZavitStr,2);
                           end;
                        end;
                        if NxSearch(mJmeno,'§',[srAll],0)>0 then begin
                          mTypOdjehleni:=Copy(mJmeno,NxSearch(mJmeno,'§',[srAll],0)+1,1);
                        end;
                     if UpperCase(Copy(mJmeno,NxSearch(mJmeno,'+',[srAll],0)+1,1))='O' then mJmeno:=NxTrapStr(mJmeno,'+');
                     if UpperCase(Copy(mJmeno,NxSearch(mJmeno,')',[srAll],0)+1,1))='Z' then mJmeno:=NxTrapStr(mJmeno,')');
                     if NxSearch(mJmeno,'§',[srAll],0)>0 then mJmeno:=NxTrapStr(mJmeno,'§');
                     mStoreCard_ID:=GetOrCreateStoreCard_ID(mOS,mJmeno,mMaterial,mHmotnostPlechu,mTloustka,mVyska,mSirka, mPocetOhyb);
                     if not(NxIsEmptyOID(mStoreCard_ID)) then begin
                        mPlynSazba:=0;
                        mPlynSpotreba:=0;
                        mPlynMarze:=0;
                        mPlyn_ID:=mos.SQLSelectFirstAsString(format('select id from defrolldata where clsid=''EHWXWJ5N00LO3HR2PKO4JRIDSS'' and X_Jakost=''%s'' and X_tloustka=%s and hidden=''N'' ',[mMaterial,mTloustka]));
                        if not(NxIsEmptyOID(mPlyn_ID)) then begin
                         mPlynBO:=mOS.CreateObject('EHWXWJ5N00LO3HR2PKO4JRIDSS');
                         mPlynBO.Load(mPlyn_ID);
                         mPlynSpotreba:=mPlynBO.GetFieldValueAsFloat('X_consumption');
                         mPlynSazba:=mPlynBO.GetFieldValueAsFloat('X_Price');
                         mPlynMarze:=mPlynBO.GetFieldValueAsFloat('X_Margin');
                         mPlasma:=mPlynBO.GetFieldValueAsBoolean('X_plasma_plyn');
                         mplynbo.free;
                        end;
                        mRowBO := mDataSet.CreateBusinessObject;
                        mRowBO.Prefill;
                        mRowBO.SetFieldValueAsInteger('RowType', 3);
                        mRowBO.SetFieldValueAsString('Store_ID', '2A00000101');
                        mRowBO.SetFieldValueAsString('Division_ID','1000000101');
                        mRowBO.SetFieldValueAsString('StoreCard_ID', mStoreCard_ID);
                        mRowBo.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mQuantity));
                        mRowBo.SetFieldValueAsFloat('U_hmotnost',NxIBStrToFloat(mHmotnostPlechu));
                        mRowBo.SetFieldValueAsString('U_Material',mMaterial);
                        mRowBO.SetFieldValueAsFloat('U_Tloustka',NxIBStrToFloat(mTloustka));
                        //mRowBO.SetFieldValueAsInteger('CostPriceSourceType',1);
                        if Assigned(mPriceBO) then begin
                         mprice:=mpricebo.GetFieldValueAsFloat('U_jine');
                         if (mMaterial='S235JR') then mprice:=mpricebo.GetFieldValueAsFloat('U_S235');
                         if (mMaterial='S355J2') then mprice:=mpricebo.GetFieldValueAsFloat('U_S355');
                         if (mMaterial='HB450') then mprice:=mpricebo.GetFieldValueAsFloat('U_HB450');
                         if (mMaterial='16MnCr5+A') then mprice:=mpricebo.GetFieldValueAsFloat('U_P16MnCr5');
                         if (mMaterial='DX51D') then mprice:=mpricebo.GetFieldValueAsFloat('U_DX51D');
                         if (mMaterial='1.4301 BRUS K320+F') then mprice:=mpricebo.GetFieldValueAsFloat('U_P1_4301BrusK320');
                         if (mMaterial='1.4301 BRUS K240+F') then mprice:=mpricebo.GetFieldValueAsFloat('U_P1_4301BrusK240');
                         if (mMaterial='C45') then mprice:=mpricebo.GetFieldValueAsFloat('U_C45');
                         if (mMaterial='DC01') then mprice:=mpricebo.GetFieldValueAsFloat('U_DC01');
                         if (mMaterial='1.4404') then mprice:=mpricebo.GetFieldValueAsFloat('U_P1_4404');
                         if (mMaterial='1.4016') then mprice:=mpricebo.GetFieldValueAsFloat('U_P1_4016');
                         if (mMaterial='S355MC') then mprice:=mpricebo.GetFieldValueAsFloat('U_S355MC');
                         if (mMaterial='S235JR LISTKOVY') then mprice:=mpricebo.GetFieldValueAsFloat('U_S235l');
                         if (mMaterial='S355J2 Q') then mprice:=mpricebo.GetFieldValueAsFloat('U_S355J2_KVARTO');
                         if (mMaterial='1.4571') then mprice:=mpricebo.GetFieldValueAsFloat('U_P1_4571');
                         if (mMaterial='1.4401') then mprice:=mpricebo.GetFieldValueAsFloat('U_P1_4401');
                         if (mMaterial='P265GH') then mprice:=mpricebo.GetFieldValueAsFloat('U_P265GH');
                         if (mMaterial='1.4310') then mprice:=mpricebo.GetFieldValueAsFloat('U_P1_4310');
                         if (mMaterial='1.4541') then mprice:=mpricebo.GetFieldValueAsFloat('U_P1_4541');
                         if (mMaterial='1.4301 2R+F') then mprice:=mpricebo.GetFieldValueAsFloat('U_P1_4301_2R_F');
                         if (mMaterial='1.4301 1D') then mprice:=mpricebo.GetFieldValueAsFloat('U_P1_4301_1D');
                         if (mMaterial='1.4301 2B+F') then mprice:=mpricebo.GetFieldValueAsFloat('U_P1_4301_2B_F');
                         if (mMaterial='1.4301 2B') then mprice:=mpricebo.GetFieldValueAsFloat('U_P1_4301_2B');
                         if (mMaterial='S355J2 QP') then mprice:=mpricebo.GetFieldValueAsFloat('U_S355J2');
                         if (mMaterial='1.4301 KARTAC+F') then mprice:=mpricebo.GetFieldValueAsFloat('U_P14301_kartac');
                        end;
                        if mTotalCista>0 then begin
                         mTabule:=NxIBStrToFloat(mHmotnost);
                         mSrot:=((mTabule-mTotalCista)/mTotalCista)*NxIBStrToFloat(mHmotnostPlechu);
                          mSrot:=NxRoundByValue(mSrot,ctUp,0.01);
                        end;
                        if mSrot>0 then begin
                          mRowBo.SetFieldValueAsFloat('U_hmotnost_srot', NxRoundByValue(mSrot,ctUp,0.001));
                          mRowBo.SetFieldValueAsFloat('U_hmotnost',mRowBo.GetFieldValueAsFloat('U_hmotnost')+mSrot);
                          mRowBo.SetFieldValueAsFloat('U_hmotnost_vyrobek',NxRoundByValue(mRowBo.GetFieldValueAsFloat('U_hmotnost'),ctUp,0.001));
                        end;
                        mCurrBO.SetFieldValueAsFloat('U_TotalWeight',mCurrBO.GetFieldValueAsFloat('U_TotalWeight')+(mRowBo.GetFieldValueAsFloat('U_hmotnost')*mrowbo.GetFieldValueAsFloat('Quantity')));
                        mRowBO.SetFieldValueAsFloat('U_Sazba_kg',mPrice);
                        mRowBO.SetFieldValueAsFloat('U_marze_kg',130);
                        mRowBO.SetFieldValueAsFloat('U_Delka_rezu',NxIBStrToFloat(mCasCelkem));
                        mRowBO.SetFieldValueAsFloat('U_odjehleni_delka',NxIBStrToFloat(mDelkaRezu));
                        if mTypOdjehleni='1' then begin
                          mRowBO.SetFieldValueAsFloat('U_odjehleni_Sazba',GetSazba(mOS,'5'));
                          mRowBO.SetFieldValueAsFloat('U_odjehleni_Marze',100+GetMarze(mOS,'5'));
                        end;
                        if mTypOdjehleni='2' then begin
                          mRowBO.SetFieldValueAsFloat('U_odjehleni_Sazba',GetSazba(mOS,'6'));
                          mRowBO.SetFieldValueAsFloat('U_odjehleni_Marze',100+GetMarze(mOS,'6'));
                        end;
                        if mPlasma then begin
                          mRowBO.SetFieldValueAsFloat('U_Sazba_rez',GetSazba(mOS,'4'));
                          mRowBO.SetFieldValueAsFloat('U_Marze_rez',100+GetMarze(mOS,'4'));
                        end else begin
                          mRowBO.SetFieldValueAsFloat('U_Sazba_rez',GetSazba(mOS,'0'));
                          mRowBO.SetFieldValueAsFloat('U_Marze_rez',100+GetMarze(mOS,'0'));
                        end;
                        mRowBO.SetFieldValueAsFloat('U_Spotreba_plyn',mPlynSpotreba);
                        mrowbo.SetFieldValueAsFloat('U_Sazba_plyn',mPlynSazba);
                        mrowbo.SetFieldValueAsFloat('U_marze_plyn',100+mPlynMarze);
                        mSuplText:='';
                        if NxIBStrToFloat(mPocetOhyb)>0 then begin
                          mRowBO.SetFieldValueAsFloat('U_pocet_ohyb',NxIBStrToFloat(mPocetOhyb));
                          mTempList:=Tstringlist.Create;
                          mOS.SQLSelect(format('Select X_Margin from defrolldata where clsid=''JSWAFS4C0L54B4R554IJDARA54'' and id=''%s'' and hidden=''N'' ',['IZQ5000101']),mTempList);
                          mOhybMarze:=StrToFloat(mTempList.strings[0]);
                          mTempList.Clear;
                          mOS.SQLSelect(format('Select X_Price from defrolldata where clsid=''JSWAFS4C0L54B4R554IJDARA54'' and id=''%s'' and hidden=''N'' ',['IZQ5000101']),mTempList);
                          mOhybTBC:=StrToFloat(mTempList.strings[0]);
                          mTempList.Clear;
                          mOS.SQLSelect(format('Select X_Price from defrolldata where clsid=''HK3IFEKL3WKO52CI3XGBO3XK14'' and code=''%s'' and hidden=''N'' ',['XX']),mTempList);
                          mSazbaOhyb:=StrToFloat(mTempList.strings[0]);
                          mTempList.Free;
                          mSazbaOhybFinal:=mSazbaOhyb*NxIBStrToFloat(mPocetOhyb)+(mOhybTBC/NxIBStrToFloat(mQuantity));
                          mRowBO.SetFieldValueAsFloat('U_Sazba_ohyb',mSazbaOhybFinal/NxIBStrToFloat(mPocetOhyb));
                          mRowbo.SetFieldValueAsFloat('U_Marze_Ohyb',100+mOhybMarze);
                          mSuplText:=mSuplText+'+ohyby';
                        end;
                        if NxIBStrToFloat(mZavitPocet)>0 then begin
                          mTempList:=Tstringlist.Create;
                          mOS.SQLSelect(format('Select X_Margin from defrolldata where clsid=''JSWAFS4C0L54B4R554IJDARA54'' and id=''%s'' and hidden=''N'' ',['2D05000101']),mTempList);
                          mZavitMarze:=StrToFloat(mTempList.strings[0]);
                          mTempList.Clear;
                          mTempList:=Tstringlist.Create;
                          mOS.SQLSelect(format('Select X_Price from defrolldata where clsid=''JSWAFS4C0L54B4R554IJDARA54'' and id=''%s'' and hidden=''N'' ',['2D05000101']),mTempList);
                          mZavitTBC:=StrToFloat(mTempList.strings[0]);
                          mTempList.Clear;
                          mRowBO.SetFieldValueAsFloat('U_pocet_vrt',NxIBStrToFloat(mZavitPocet));
                          mRowBO.SetFieldValueAsFloat('U_Marze_vrt',100+mZavitMarze);
                          mTempList:=Tstringlist.Create;
                          mOS.SQLSelect(format('Select X_Price from defrolldata where clsid=''4ZQSQP2TXC24DIRU4QFIU3MM2K'' and code=''%s'' and hidden=''N'' ',['XX']),mTempList);
                          if mTempList.count>0 then begin
                           mSazbaVRT:=((NxIBStrToFloat(mZavitPocet)*(StrToFloat(mTempList.strings[0])))+NxIBStrToFloat(mZavitTyp)*mZavitTBC)/NxIBStrToFloat(mZavitPocet);
                           mRowBO.SetFieldValueAsFloat('U_Sazba_vrt',mSazbaVrt);
                          end;
                          mSuplText:=mSuplText+' +závity';
                        end;
                        mRowBO.SetFieldValueAsString('U_PRIREZY_RADEK',mSuplText);
                     end;
                   end;
                 WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(k));
                 WaitWin.StepIt;
                end;
              WaitWin.Stop;
              TDynSiteForm(mSite).ActiveDataSet.UpdateFields; //Aby se o změně dozvěděl hlavičkový dataset
              mDataset.RefreshAndRestoreLastSelectedItem;
              mDataSet.EnableControls;
              except
               NxShowSimpleMessage(ExceptionMessage,mSite);
              end;
            end;
          finally
          end;
       end;
     end;
  end;
end;





begin
end.