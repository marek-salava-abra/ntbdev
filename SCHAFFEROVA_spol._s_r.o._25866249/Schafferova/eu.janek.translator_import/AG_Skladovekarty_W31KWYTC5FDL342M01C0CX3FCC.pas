uses 'eu.janek.translator_import.progress', 'eu.janek.translator_import.fce', 'eu.abra.mavy.libs.common';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
  mUser:TNxCustomBusinessObject;
begin
  mUser:=self.BaseObjectSpace.CreateObject(Class_SecurityUser);
  mUser.load(NxGetActualUserID(self.BaseObjectSpace),nil);
  if (mUser.OID='4W00000101') or (mUser.OID='4Q00000101') or (mUser.OID='SUPER00000') then begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import  z CSV';
  mAction.Items.Add('bez volby');
  mAction.Items.Add('Import z CSV jednotky');
  mAction.Items.Add('Import z CSV neděl množství');
  mAction.Items.Add('Import z CSV třídy ZP');
  mAction.Items.Add('Import z CSV katalog pozice I.');
  mAction.Items.Add('Import z CSV katalog pozice II.');
  mAction.Items.Add('Import z CSV EAN');
  mAction.Items.Add('Import z CSV Sync. poznámka');
  mAction.Items.Add('Import z CSV nový kód');
  mAction.Items.Add('Import z CSV šaržovat');
  mAction.Items.Add('Import z CSV jednoduchá');
  mAction.Items.Add('Import z CSV EAN Prefix');
  mAction.Items.Add('Import z CSV sér. čísla');
  mAction.Items.Add('Import z CSV název');
  mAction.Items.Add('Import z CSV Meta KeyWords');
  mAction.Items.Add('Import z CSV Specifikace 2');
  mAction.Items.Add('Import z CSV cesta k dokumentům');
  mAction.Hint := 'Import z textového souboru';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @ImportTXT_OnExecute;
  end;
//  mAction.OnUpdate := @ImportTXT_OnUpdate;
end;


procedure ImportTXT_OnExecute(Sender : TComponent; Index : integer);
var
  mSite : TSiteForm;
  mOpenDlg : TOpenDialog;
  mList, mEANs : TStringList;
  mBO, mBO2,mUnitBO,mEANBO : TNxCustomBusinessObject;
  mEANMoniker: TNxCustomBusinessMonikerCollection;
  mOS : TNxCustomObjectSpace;
  o, i, a, mNenalezeno,mPridano: integer;
  mCode,mCode2,mEANPrefix,mEAN, mStoreCard_ID, mUnit,mRowTxt : string;
begin
 if index=1 then begin
  mSite := TComponent(Sender).BusRollSite;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
     if NxMessageBox('Dotaz', 'Přejete si provést import jednotek ze souboru '+mOpenDlg.FileName+'?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
      mList := TStringLIst.Create;
      try
        mList.LoadFromFile(mOpenDlg.FileName);

        //Import_AddRows(ARows : TNxCustomBusinessMonikerCollection; AList : TStringList; ADivision_ID : string; AStore_ID : string)
        mBO := TBusRollSiteForm(mSite).CurrentObject;
        mOS:= mBO.ObjectSpace;
          ProgressInit(mSite, 'Import jednotek...', mList.count);
          for i := 0 to mList.Count - 1 do begin
           ImportTranslator(mos,mList.Strings[i]);
          ProgressSetPos(i+1);
          end;
          ProgressDispose();
      finally
        mList.Free;
      end;
      NxShowSimpleMessage('Import dokončen.',mSite);
    end else
      NxShowSimpleMessage('Import přerušen.',mSite);
    end;
  finally
    mOpenDlg.Free;
  end;
 end;
  if index=2 then begin
  mSite := TComponent(Sender).BusRollSite;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
     if NxMessageBox('Dotaz', 'Přejete si provést import nedělitelného množství ze souboru '+mOpenDlg.FileName+'?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
      mList := TStringLIst.Create;
      try
        mList.LoadFromFile(mOpenDlg.FileName);
        //Import_AddRows(ARows : TNxCustomBusinessMonikerCollection; AList : TStringList; ADivision_ID : string; AStore_ID : string)
        mBO := TBusRollSiteForm(mSite).CurrentObject;
        mOS:= mBO.ObjectSpace;

         ProgressInit(mSite, 'Import neděl. množství...', mList.count);
          for i := 0 to mList.Count - 1 do begin
           ImportTranslator2(mos,mList.Strings[i]);
          ProgressSetPos(i+1);
          end;
          ProgressDispose();
      finally
        mList.Free;
      end;
      NxShowSimpleMessage('Import dokončen.',mSite);
    end else
      NxShowSimpleMessage('Import přerušen.',mSite);
    end;
  finally
    mOpenDlg.Free;
  end;
 end;
  if index=3 then begin
  mSite := TComponent(Sender).BusRollSite;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      if NxMessageBox('Dotaz', 'Přejete si provést import třídy ZP ze souboru '+mOpenDlg.FileName+'?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
      mList := TStringLIst.Create;
      try
        mList.LoadFromFile(mOpenDlg.FileName);
        //Import_AddRows(ARows : TNxCustomBusinessMonikerCollection; AList : TStringList; ADivision_ID : string; AStore_ID : string)
        mBO := TBusRollSiteForm(mSite).CurrentObject;
        mOS:= mBO.ObjectSpace;

          ProgressInit(mSite, 'Import třídy ZP...', mList.count);
          for i := 0 to mList.Count - 1 do begin
           //NxShowSimpleMessage(mlist.Strings[i],msite);
           ImportTranslator3(mos,mList.Strings[i]);
          ProgressSetPos(i+1);
          end;
          ProgressDispose();
      finally
        mList.Free;
      end;
      NxShowSimpleMessage('Import dokončen.',mSite);
    end else
      NxShowSimpleMessage('Import přerušen.',mSite);
    end;
  finally
    mOpenDlg.Free;
  end;
 end;
 if index=4 then begin
  mSite := TComponent(Sender).BusRollSite;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      if NxMessageBox('Dotaz', 'Přejete si provést import katalog pozice I ze souboru '+mOpenDlg.FileName+'?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
      mList := TStringLIst.Create;
      try
        mList.LoadFromFile(mOpenDlg.FileName);
        //Import_AddRows(ARows : TNxCustomBusinessMonikerCollection; AList : TStringList; ADivision_ID : string; AStore_ID : string)
        mBO := TBusRollSiteForm(mSite).CurrentObject;
        mOS:= mBO.ObjectSpace;

          ProgressInit(mSite, 'Import katalog pozice I...', mList.count);
          for i := 0 to mList.Count - 1 do begin
           //NxShowSimpleMessage(mlist.Strings[i],msite);
           ImportTranslator4(mos,mList.Strings[i]);
          ProgressSetPos(i+1);
          end;
          ProgressDispose();
      finally
        mList.Free;
      end;
      NxShowSimpleMessage('Import dokončen.',mSite);
    end else
      NxShowSimpleMessage('Import přerušen.',mSite);
    end;
  finally
    mOpenDlg.Free;
  end;
 end;
 if index=5 then begin
  mSite := TComponent(Sender).BusRollSite;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      if NxMessageBox('Dotaz', 'Přejete si provést import katalog pozice II ze souboru '+mOpenDlg.FileName+'?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
      mList := TStringLIst.Create;
      try
        mList.LoadFromFile(mOpenDlg.FileName);
        //Import_AddRows(ARows : TNxCustomBusinessMonikerCollection; AList : TStringList; ADivision_ID : string; AStore_ID : string)
        mBO := TBusRollSiteForm(mSite).CurrentObject;
        mOS:= mBO.ObjectSpace;

          ProgressInit(mSite, 'Import katalog pozice II...', mList.count);
          for i := 0 to mList.Count - 1 do begin
           //NxShowSimpleMessage(mlist.Strings[i],msite);
           ImportTranslator5(mos,mList.Strings[i]);
          ProgressSetPos(i+1);
          end;
          ProgressDispose();
      finally
        mList.Free;
      end;
      NxShowSimpleMessage('Import dokončen.',mSite);
    end else
      NxShowSimpleMessage('Import přerušen.',mSite);
    end;
  finally
    mOpenDlg.Free;
  end;
 end;
 if index=7 then begin
  mSite := TComponent(Sender).BusRollSite;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      if NxMessageBox('Dotaz', 'Přejete si provést import sync poznámek ze souboru '+mOpenDlg.FileName+'?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
      mList := TStringLIst.Create;
      try
        mList.LoadFromFile(mOpenDlg.FileName);
        //Import_AddRows(ARows : TNxCustomBusinessMonikerCollection; AList : TStringList; ADivision_ID : string; AStore_ID : string)
        mBO := TBusRollSiteForm(mSite).CurrentObject;
        mOS:= mBO.ObjectSpace;

          ProgressInit(mSite, 'Import sync poznámek...', mList.count);
          for i := 0 to mList.Count - 1 do begin
           //NxShowSimpleMessage(mlist.Strings[i],msite);
           ImportTranslator6(mos,mList.Strings[i]);
          ProgressSetPos(i+1);
          end;
          ProgressDispose();
      finally
        mList.Free;
      end;
      NxShowSimpleMessage('Import dokončen.',mSite);
    end else
      NxShowSimpleMessage('Import přerušen.',mSite);
    end;
  finally
    mOpenDlg.Free;
  end;
 end;
 if index=8 then begin
  mSite := TComponent(Sender).BusRollSite;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      if NxMessageBox('Dotaz', 'Přejete si provést import kódů ze souboru '+mOpenDlg.FileName+'?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
      mList := TStringLIst.Create;
      try
        mList.LoadFromFile(mOpenDlg.FileName);
        //Import_AddRows(ARows : TNxCustomBusinessMonikerCollection; AList : TStringList; ADivision_ID : string; AStore_ID : string)
        mBO := TBusRollSiteForm(mSite).CurrentObject;
        mOS:= mBO.ObjectSpace;

          ProgressInit(mSite, 'Import kódů...', mList.count);
          for i := 0 to mList.Count - 1 do begin
           //NxShowSimpleMessage(mlist.Strings[i],msite);
           ImportTranslator7(mos,mList.Strings[i]);
          ProgressSetPos(i+1);
          end;
          ProgressDispose();
      finally
        mList.Free;
      end;
      NxShowSimpleMessage('Import dokončen.',mSite);
    end else
      NxShowSimpleMessage('Import přerušen.',mSite);
    end;
  finally
    mOpenDlg.Free;
  end;
 end;
 if index=9 then begin
  mSite := TComponent(Sender).BusRollSite;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      if NxMessageBox('Dotaz', 'Přejete si provést import karet na šarže ze souboru '+mOpenDlg.FileName+'?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
      mList := TStringLIst.Create;
      try
        mList.LoadFromFile(mOpenDlg.FileName);
        //Import_AddRows(ARows : TNxCustomBusinessMonikerCollection; AList : TStringList; ADivision_ID : string; AStore_ID : string)
        mBO := TBusRollSiteForm(mSite).CurrentObject;
        mOS:= mBO.ObjectSpace;

          ProgressInit(mSite, 'Import karet na šarže...', mList.count);
          for i := 0 to mList.Count - 1 do begin
           //NxShowSimpleMessage(mlist.Strings[i],msite);
           ImportTranslator8(mos,mList.Strings[i]);
          ProgressSetPos(i+1);
          end;
          ProgressDispose();
      finally
        mList.Free;
      end;
      NxShowSimpleMessage('Import dokončen.',mSite);
    end else
      NxShowSimpleMessage('Import přerušen.',mSite);
    end;
  finally
    mOpenDlg.Free;
  end;
 end;
 if index=10 then begin
  mSite := TComponent(Sender).BusRollSite;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      if NxMessageBox('Dotaz', 'Přejete si provést import karet na jednoduchá ze souboru '+mOpenDlg.FileName+'?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
      mList := TStringLIst.Create;
      try
        mList.LoadFromFile(mOpenDlg.FileName);
        //Import_AddRows(ARows : TNxCustomBusinessMonikerCollection; AList : TStringList; ADivision_ID : string; AStore_ID : string)
        mBO := TBusRollSiteForm(mSite).CurrentObject;
        mOS:= mBO.ObjectSpace;

          ProgressInit(mSite, 'Import karet na jednoduchá...', mList.count);
          for i := 0 to mList.Count - 1 do begin
           //NxShowSimpleMessage(mlist.Strings[i],msite);
           ImportTranslator9(mos,mList.Strings[i]);
          ProgressSetPos(i+1);
          end;
          ProgressDispose();
      finally
        mList.Free;
      end;
      NxShowSimpleMessage('Import dokončen.',mSite);
    end else
      NxShowSimpleMessage('Import přerušen.',mSite);
    end;
  finally
    mOpenDlg.Free;
  end;
 end;
 if index=11 then begin
  mSite := TComponent(Sender).BusRollSite;
  mOpenDlg := TOpenDialog.Create(Sender);
  mNenalezeno:= 0;
  mPridano:= 0;
  try
    if mOpenDlg.Execute then begin
      if NxMessageBox('Dotaz', 'Přejete si provést import EANu ze souboru '+mOpenDlg.FileName+'?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
      mList := TStringLIst.Create;
      try
        mList.LoadFromFile(mOpenDlg.FileName);
        mBO := TBusRollSiteForm(mSite).CurrentObject;
        mOS:= mBO.ObjectSpace;

          ProgressInit(mSite, 'Import EAN...', mList.count);
          for i := 0 to mList.Count - 1 do begin
            mRowTxt:= mList.Strings[i];
            mCode:=NxToken(mRowTxt,';');
            mEANPrefix:=NxToken(mRowTxt,';');
            mEAN:= NxToken(mRowTxt,';');
            if Assigned(mOS) then begin
              mStoreCard_ID:=GetStoreCard_ID(mOS, mCode);
              if not(NxIsEmptyOID(mStoreCard_ID)) then begin
                if not NxIsBLank(mEAN) then begin
                  try
                    mBO2:=mOS.CreateObject(Class_StoreCard);
                    mbo2.Load(mStoreCard_ID,nil);
                    mUnit:=mbo2.GetFieldValueAsString('MainUnitCode');
                    for a:=0 to mbo2.GetLoadedCollectionMonikerForFieldCode(mbo2.GetFieldCode('StoreUnits')).count-1 do begin
                      mUnitBO:=mbo2.GetLoadedCollectionMonikerForFieldCode(mbo2.GetFieldCode('StoreUnits')).BusinessObject[a];
                      if mUnitBO.GetFieldValueAsString('Code')=mBO2.GetFieldValueAsString('MainUnitCode') then begin
                        mUnitBO.SetFieldValueAsString('EAN',mEAN);
                        OutputDebugString('Vložen EAN: ' + mEAN);
                        mEANMoniker := mUnitBO.GetLoadedCollectionMonikerForFieldCode(mUnitBO.GetFieldCode('StoreEANs'));

                        for o := 0 to mEANMoniker.Count - 1 do begin
                          if mEANMoniker.BusinessObject[o].GetFieldValueAsString('EAN') = mEAN then begin
                            mEANMoniker.BusinessObject[o].SetFieldValueAsString('X_HIBC_FirmPrefix', mEANPrefix);
                            OutputDebugString('EANBO - EAN: ' +mEANMoniker.BusinessObject[o].GetFieldValueAsString('EAN'));
                            OutputDebugString('EANBO - EANPrefix: ' +mEANMoniker.BusinessObject[o].GetFieldValueAsString('X_HIBC_FirmPrefix'));
                          end;
                        end;

                        mPridano:= mPridano + 1;
                      end;
                    end;
                    if mbo2.needsave then mbo2.save;
                    mbo2.free;
                  finally
                  end;
                end;
              end
              else begin
                mNenalezeno:= mNenalezeno + 1;
              end;
            end;

            ProgressSetPos(i+1);
          end;
          ProgressDispose();
      finally

      end;
      NxShowSimpleMessage('Import dokončen. Bylo přidáno '+inttostr(mPridano)+' EANů. Z celkového počtu '+inttostr(mList.Count)+' nenalezeno '+inttostr(mNenalezeno)+' karet.',mSite);
    end else
      NxShowSimpleMessage('Import přerušen.',mSite);
    end;
  finally
    mOpenDlg.Free;
    mList.Free;
  end;
 end;
 if index=12 then begin
  mSite := TComponent(Sender).BusRollSite;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      if NxMessageBox('Dotaz', 'Přejete si provést import karet na sériová čísla ze souboru '+mOpenDlg.FileName+'?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
      mList := TStringLIst.Create;
      try
        mList.LoadFromFile(mOpenDlg.FileName);
        //Import_AddRows(ARows : TNxCustomBusinessMonikerCollection; AList : TStringList; ADivision_ID : string; AStore_ID : string)
        mBO := TBusRollSiteForm(mSite).CurrentObject;
        mOS:= mBO.ObjectSpace;

          ProgressInit(mSite, 'Import karet na sériová čísla...', mList.count);
          for i := 0 to mList.Count - 1 do begin
           //NxShowSimpleMessage(mlist.Strings[i],msite);
           ImportTranslator11(mos,mList.Strings[i]);
          ProgressSetPos(i+1);
          end;
          ProgressDispose();
      finally
        mList.Free;
      end;
      NxShowSimpleMessage('Import dokončen.',mSite);
    end else
      NxShowSimpleMessage('Import přerušen.',mSite);
    end;
  finally
    mOpenDlg.Free;
  end;
 end;
 if index=13 then begin
  mSite := TComponent(Sender).BusRollSite;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      if NxMessageBox('Dotaz', 'Přejete si provést import názvů ze souboru '+mOpenDlg.FileName+'?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
      mList := TStringLIst.Create;
      try
        mList.LoadFromFile(mOpenDlg.FileName);
        //Import_AddRows(ARows : TNxCustomBusinessMonikerCollection; AList : TStringList; ADivision_ID : string; AStore_ID : string)
        mBO := TBusRollSiteForm(mSite).CurrentObject;
        mOS:= mBO.ObjectSpace;

          ProgressInit(mSite, 'Import názvů...', mList.count);
          for i := 0 to mList.Count - 1 do begin
           //NxShowSimpleMessage(mlist.Strings[i],msite);
           ImportTranslator13(mos,mList.Strings[i]);
          ProgressSetPos(i+1);
          end;
          ProgressDispose();
      finally
        mList.Free;
      end;
      NxShowSimpleMessage('Import dokončen.',mSite);
    end else
      NxShowSimpleMessage('Import přerušen.',mSite);
    end;
  finally
    mOpenDlg.Free;
  end;
 end;

 if index=14 then begin
  mSite := TComponent(Sender).BusRollSite;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      if NxMessageBox('Dotaz', 'Přejete si provést import Meta Keywords ze souboru '+mOpenDlg.FileName+'?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
      mList := TStringLIst.Create;
      try
        mList.LoadFromFile(mOpenDlg.FileName);
        //Import_AddRows(ARows : TNxCustomBusinessMonikerCollection; AList : TStringList; ADivision_ID : string; AStore_ID : string)
        mBO := TBusRollSiteForm(mSite).CurrentObject;
        mOS:= mBO.ObjectSpace;

          ProgressInit(mSite, 'Import Meta Keywords...', mList.count);
          for i := 0 to mList.Count - 1 do begin
           //NxShowSimpleMessage(mlist.Strings[i],msite);
           ImportTranslator14(mos,mList.Strings[i]);
          ProgressSetPos(i+1);
          end;
          ProgressDispose();
      finally
        mList.Free;
      end;
      NxShowSimpleMessage('Import dokončen.',mSite);
    end else
      NxShowSimpleMessage('Import přerušen.',mSite);
    end;
  finally
    mOpenDlg.Free;
  end;
 end;

 if index=15 then begin
  mSite := TComponent(Sender).BusRollSite;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
     if NxMessageBox('Dotaz', 'Přejete si provést import specifikace ze souboru '+mOpenDlg.FileName+'?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
      mList := TStringLIst.Create;
      try
        mList.LoadFromFile(mOpenDlg.FileName);
        //Import_AddRows(ARows : TNxCustomBusinessMonikerCollection; AList : TStringList; ADivision_ID : string; AStore_ID : string)
        mBO := TBusRollSiteForm(mSite).CurrentObject;
        mOS:= mBO.ObjectSpace;

          ProgressInit(mSite, 'Import specifikace2...', mList.count);
          for i := 0 to mList.Count - 1 do begin
           //NxShowSimpleMessage(mlist.Strings[i],msite);
           ImportTranslator15(mos,mList.Strings[i]);
          ProgressSetPos(i+1);
          end;
          ProgressDispose();
      finally
        mList.Free;
      end;
      NxShowSimpleMessage('Import dokončen.',mSite);
    end else
      NxShowSimpleMessage('Import přerušen.',mSite);
    end;
  finally
    mOpenDlg.Free;
  end;
 end;
  if index=16 then begin
  mSite := TComponent(Sender).BusRollSite;
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      if NxMessageBox('Dotaz', 'Přejete si provést import cesty ze souboru '+mOpenDlg.FileName+'?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
      mList := TStringLIst.Create;
      try
        mList.LoadFromFile(mOpenDlg.FileName);
        //Import_AddRows(ARows : TNxCustomBusinessMonikerCollection; AList : TStringList; ADivision_ID : string; AStore_ID : string)
        mBO := TBusRollSiteForm(mSite).CurrentObject;
        mOS:= mBO.ObjectSpace;

          ProgressInit(mSite, 'Import cesty...', mList.count);
          for i := 0 to mList.Count - 1 do begin
           //NxShowSimpleMessage(mlist.Strings[i],msite);
           ImportTranslator16(mos,mList.Strings[i]);
          ProgressSetPos(i+1);
          end;
          ProgressDispose();
      finally
        mList.Free;
      end;
      NxShowSimpleMessage('Import dokončen.',mSite);
    end else
      NxShowSimpleMessage('Import přerušen.',mSite);
    end;
  finally
    mOpenDlg.Free;
  end;
 end;

 if index=6 then begin
  mSite := TComponent(Sender).BusRollSite;
  mOpenDlg := TOpenDialog.Create(Sender);
  mNenalezeno:= 0;
  mPridano:= 0;
  try
    if mOpenDlg.Execute then begin
    if NxMessageBox('Dotaz', 'Přejete si provést EANů ze souboru '+mOpenDlg.FileName+'?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
      mList := TStringLIst.Create;
      try
        mList.LoadFromFile(mOpenDlg.FileName);
        //Import_AddRows(ARows : TNxCustomBusinessMonikerCollection; AList : TStringList; ADivision_ID : string; AStore_ID : string)
        mBO := TBusRollSiteForm(mSite).CurrentObject;
        mOS:= mBO.ObjectSpace;

          ProgressInit(mSite, 'Import EAN...', mList.count);
          for i := 0 to mList.Count - 1 do begin
            mRowTxt:= mList.Strings[i];
            mCode:=NxToken(mRowTxt,';');
            mCode2:=mRowTxt;
            if Assigned(mOS) then begin
              mStoreCard_ID:=GetStoreCard_ID(mOS, mCode);
              if not(NxIsEmptyOID(mStoreCard_ID)) then begin
                if not NxIsBLank(mCode2) then begin
                  try
                    mBO2:=mOS.CreateObject(Class_StoreCard);
                    mbo2.Load(mStoreCard_ID,nil);
                    mUnit:=mbo2.GetFieldValueAsString('MainUnitCode');
                    for a:=0 to mbo2.GetLoadedCollectionMonikerForFieldCode(mbo2.GetFieldCode('StoreUnits')).count-1 do begin
                      mUnitBO:=mbo2.GetLoadedCollectionMonikerForFieldCode(mbo2.GetFieldCode('StoreUnits')).BusinessObject[a];
                      if mUnitBO.GetFieldValueAsString('Code')=mBO2.GetFieldValueAsString('MainUnitCode') then begin
                        mUnitBO.SetFieldValueAsString('EAN',mCode2);
                        mPridano:= mPridano + 1;
                      end;
                    end;
                    if mbo2.needsave then mbo2.save;
                    mbo2.free;
                  finally
                  end;
                end;
              end
              else begin
                mNenalezeno:= mNenalezeno + 1;
              end;
            end;

            ProgressSetPos(i+1);
          end;
          ProgressDispose();
      finally

      end;
      NxShowSimpleMessage('Import dokončen. Bylo přidáno '+inttostr(mPridano)+' EANů. Z celkového počtu '+inttostr(mList.Count)+' nenalezeno '+inttostr(mNenalezeno)+' karet.',mSite);
    end else
      NxShowSimpleMessage('Import přerušen.',mSite);
    end;
  finally
    mOpenDlg.Free;
    mList.Free;
  end;
 end;

{ if index=12 then begin
  mSite := TComponent(Sender).BusRollSite;
  mOpenDlg := TOpenDialog.Create(Sender);
  mNenalezeno:= 0;
  mPridano:= 0;
  try
    //if mOpenDlg.Execute then begin
      mList := TStringLIst.Create;
      try
        mBO := TBusRollSiteForm(mSite).CurrentObject;
        mOS:= mBO.ObjectSpace;
          SQLMultiSelect(mOS,'SELECT Parent_ID FROM StoreUnits WHERE EAN=''x'' or EAN=''.'' or EAN=''..'' or EAN=''X''  ', mList);
          ProgressInit(mSite, 'Mažu EAN...', mList.count);
          for i := 0 to mList.Count - 1 do begin
            if Assigned(mOS) then begin
              mStoreCard_ID:=mList.Strings[i];
              if not(NxIsEmptyOID(mStoreCard_ID)) then begin
                  try
                    mBO2:=mOS.CreateObject(Class_StoreCard);
                    mbo2.Load(mStoreCard_ID,nil);
                    for a:=0 to mbo2.GetLoadedCollectionMonikerForFieldCode(mbo2.GetFieldCode('StoreUnits')).count-1 do begin
                      mUnitBO:=mbo2.GetLoadedCollectionMonikerForFieldCode(mbo2.GetFieldCode('StoreUnits')).BusinessObject[a];
                      if (mUnitBO.GetFieldValueAsString('EAN') = 'X')  or (mUnitBO.GetFieldValueAsString('EAN') = 'x') or (mUnitBO.GetFieldValueAsString('EAN') = '.') or (mUnitBO.GetFieldValueAsString('EAN') = '..') then
                        mUnitBO.SetFieldValueAsString('EAN','');
                      mPridano:= mPridano + 1;
                    end;
                    if mbo2.needsave then mbo2.save;
                    mbo2.free;
                  finally
                  end;
              end
              else begin
                mNenalezeno:= mNenalezeno + 1;
              end;
            end;

            ProgressSetPos(i+1);
          end;
          ProgressDispose();
      finally

      end;
      NxShowSimpleMessage('Mazání dokončeno. Bylo smazáno '+inttostr(mPridano)+' EANů. Z celkového počtu '+inttostr(mList.Count)+' nenalezeno '+inttostr(mNenalezeno)+' karet.',mSite);
  finally
    mList.Free;
  end;
 end; }

end;


begin
end.