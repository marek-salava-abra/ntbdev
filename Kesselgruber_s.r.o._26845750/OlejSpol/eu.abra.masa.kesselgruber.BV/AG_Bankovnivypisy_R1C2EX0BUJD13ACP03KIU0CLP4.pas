procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImportComGate';
  mAction.Caption := 'Import ComGate';
  mAction.Hint := 'Naimportuje data z CSV';
  mAction.Category := 'tabDetail';
  mAction.OnUpdate := @OnUpdate;
  mAction.OnExecute := @ImportComGate;
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImportZasilkovna';
  mAction.Caption := 'Import Zásilkovna';
  mAction.Hint := 'Naimportuje data z CSV';
  mAction.Category := 'tabDetail';
  mAction.OnUpdate := @OnUpdate;
  mAction.OnExecute := @ImportZasilkovna;
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImportPPL';
  mAction.Caption := 'Import PPL';
  mAction.Hint := 'Naimportuje data z TXT';
  mAction.Category := 'tabDetail';
  mAction.OnUpdate := @OnUpdate;
  mAction.OnExecute := @ImportPPL;
end;

procedure OnUpdate(Sender: TObject);
var
  mSite: TDynSiteForm;
begin
  mSite := TDynSiteForm(TComponent(Sender).Site);
  TBasicAction(Sender).Enabled := mSite.Edit;
end;


Procedure ImportComGate(Sender:TComponent);
Var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mList:TStringList;
 i:integer;
 mOpenDlg:TOpenDialog;
 mControl: TControl;
 mDataset: TNxRowsObjectDataSet;
 mRow:TNxCustomBusinessObject;
 mTempStr:string;
 Merchant,Datum_zalozeni,Datum_zaplaceni,Datum_prevodu,Mesic_fakturace,ID_ComGate,Metoda,Produkt,Popis,E_mail_platce,Variabilni_symbol_platby,Variabilni_symbol_prevodu:string;
 ID_od_klienta,Mena,Potvrzena_castka,Prevedena_castka,Poplatek_celkem,Poplatek_mezibankovni,Poplatek_asociace,Poplatek_zpracovatel,Typ_karty, mVarSymbol:string;
begin
  mSite:=TComponent(sender).DynSite;
  mOS:=mSite.BaseObjectSpace;
  mList:=tstringlist.create;
  mOpenDlg := TOpenDialog.Create(Sender);
  mOpenDlg.Title := 'Import ComGate';
 mOpenDlg.Filter := 'Soubory CSV (*.csv)| *.csv';
  if mOpenDlg.Execute then begin
    mList.LoadFromFile(mOpenDlg.FileName);
    if mList.Count>0 then begin
     mControl:= mSite.FindChildControl('tabRows.grdRows');
     mDataset := TNxRowsObjectDataSet(TMultiGrid(mControl).DataSource.DataSet);
     if Assigned(mDataset) then begin
      mDataSet.DisableControls;
       WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
        for i:=1 to mlist.count-1 do begin
           mTempStr:=mlist.Strings[i];
           Merchant:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Datum_zalozeni:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Datum_zaplaceni:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Datum_prevodu:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Mesic_fakturace:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           ID_ComGate:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Metoda:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Produkt:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Popis:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           E_mail_platce:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Variabilni_symbol_platby:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Variabilni_symbol_prevodu:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           ID_od_klienta:=AnsiRightStr('2024'+NxTrim(NxTrapStr(mTempStr,';'),'"'),9);
           Mena:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Potvrzena_castka:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Prevedena_castka:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Poplatek_celkem:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Poplatek_mezibankovni:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Poplatek_asociace:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Poplatek_zpracovatel:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Typ_karty:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           if not(NxIsBlank(Metoda)) then begin
             if NxIBStrToFloat(Potvrzena_castka)>0 then begin
               mVarSymbol:=NxSearchReplace(Popis,'#','',[srall]);
               if not(NxIsNumeric(mVarSymbol)) then mVarSymbol:=ID_od_klienta;
               mRow := mDataSet.CreateBusinessObject;
               mRow.Prefill;
               mRow.SetFieldValueAsBoolean('Credit',true);
               mRow.SetFieldValueAsFloat('Amount',NxIBStrToFloat(Potvrzena_castka));
               mRow.SetFieldValueAsString('VarSymbol',mVarSymbol);
               mRow.SetFieldValueAsString('Division_ID','1000000101');
               mrow.SetFieldValueAsDateTime('DocDate$DATE',iiCompileDate(Datum_prevodu));
               if NxIsEmptyOID(mrow.GetFieldValueAsString('Firm_ID')) then mrow.SetFieldValueAsString('Firm_ID','AAA1000000');
               mRow.SetFieldValueAsString('Text',ID_ComGate+' '+E_mail_platce);
             end;
             if NxIBStrToFloat(Potvrzena_castka)<0 then begin
               mRow := mDataSet.CreateBusinessObject;
               mRow.Prefill;
               mRow.SetFieldValueAsBoolean('Credit',true);
               mRow.SetFieldValueAsFloat('Amount',NxIBStrToFloat(Potvrzena_castka));
               mRow.SetFieldValueAsString('VarSymbol',ID_od_klienta);
               mRow.SetFieldValueAsString('Division_ID','1000000101');
               mrow.SetFieldValueAsDateTime('DocDate$DATE',iiCompileDate(Datum_prevodu));
               if NxIsEmptyOID(mrow.GetFieldValueAsString('Firm_ID')) then mrow.SetFieldValueAsString('Firm_ID','AAA1000000');
               mRow.SetFieldValueAsString('Text',ID_ComGate+' '+E_mail_platce);
             end;

             if NxIBStrToFloat(Poplatek_celkem)>0 then begin
               mRow := mDataSet.CreateBusinessObject;
               mRow.Prefill;
               mRow.SetFieldValueAsBoolean('Credit',false);
               mRow.SetFieldValueAsFloat('Amount',NxIBStrToFloat(Poplatek_celkem));
               mRow.SetFieldValueAsString('Division_ID','1000000101');
               mrow.SetFieldValueAsDateTime('DocDate$DATE',iiCompileDate(Datum_prevodu));
               mRow.SetFieldValueAsString('AccPresetDef_ID','W101000000');
               if NxIsEmptyOID(mrow.GetFieldValueAsString('Firm_ID')) then mrow.SetFieldValueAsString('Firm_ID','AAA1000000');
             end;
            end;
           WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(mList.Count));
           WaitWin.StepIt;
        end;
       WaitWin.Stop;
       TDynSiteForm(mSite).ActiveDataSet.UpdateFields; //Aby se o změně dozvěděl hlavičkový dataset
       mDataset.RefreshAndRestoreLastSelectedItem;
       mDataSet.EnableControls;
      end;
       NxShowSimpleMessage('Nahráno '+IntToStr(mlist.count-1)+' řádků.',mSite);
      end;
   end;
end;

Procedure ImportZasilkovna(Sender:TComponent);
Var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mList:TStringList;
 i:integer;
 mOpenDlg:TOpenDialog;
 mControl: TControl;
 mDataset: TNxRowsObjectDataSet;
 mRow:TNxCustomBusinessObject;
 mTempStr:string;
 Vas_eshop,Datum_vlozeni,Datum_podani,Vyzvednuti_ci_vraceni,Vase_obj_c,Jmeno,Prijmeni,Carovy_kod,Uctovane_sluzby,DPH,Sluzby_s_DPH,Mena_uctovanych_sluzeb,Vybrana_dobirka,Mena_dobirky,SS,Poznamka,Stav,Hmotnost,Zakladni_cena,Dobirka,Pojisteni,Podmimo_depo,Priplatek_za_vratku,Ostatni:string;
 Dopravne_celkem_bez_DPH,Palivovy_priplatek,Mytny_priplatek,Platba_kartou,Hodnota_vybrane_dobirky_v_mistni_mene,Mena_vybrane_dobirky,Cilova_zeme,Dopravce,User_note,External_tracking_code:string;
begin
  mSite:=TComponent(sender).DynSite;
  mOS:=mSite.BaseObjectSpace;
  mList:=tstringlist.create;
  mOpenDlg := TOpenDialog.Create(Sender);
  mOpenDlg.Title := 'Import Zásilkovna';
 mOpenDlg.Filter := 'Soubory CSV (*.csv)| *.csv';
  if mOpenDlg.Execute then begin
    mList.LoadFromFile(mOpenDlg.FileName);
    if mList.Count>0 then begin
     mControl:= mSite.FindChildControl('tabRows.grdRows');
     mDataset := TNxRowsObjectDataSet(TMultiGrid(mControl).DataSource.DataSet);
     if Assigned(mDataset) then begin
      mDataSet.DisableControls;
       WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
        for i:=1 to mlist.count-1 do begin
           mTempStr:=mlist.Strings[i];
           mTempStr:=NxSearchReplace(mTempStr,'"','',[srAll]);
           Vas_eshop:= NxTrapStr(mTempStr, ';');
           Datum_vlozeni:= NxTrapStr(mTempStr, ';');
           Datum_podani:= NxTrapStr(mTempStr, ';');
           Vyzvednuti_ci_vraceni:= NxTrapStr(mTempStr, ';');
           Vase_obj_c:= NxTrapStr(mTempStr, ';');
           Jmeno:= NxTrapStr(mTempStr, ';');
           Prijmeni:= NxTrapStr(mTempStr, ';');
           Carovy_kod:= NxTrapStr(mTempStr, ';');
           Uctovane_sluzby:= NxTrapStr(mTempStr, ';');
           DPH:= NxTrapStr(mTempStr, ';');
           Sluzby_s_DPH:= NxTrapStr(mTempStr, ';');
           Mena_uctovanych_sluzeb:= NxTrapStr(mTempStr, ';');
           Vybrana_dobirka:= NxTrapStr(mTempStr, ';');
           Mena_dobirky:= NxTrapStr(mTempStr, ';');
           SS:= NxTrapStr(mTempStr, ';');
           Poznamka:= NxTrapStr(mTempStr, ';');
           Stav:= NxTrapStr(mTempStr, ';');
           Hmotnost:= NxTrapStr(mTempStr, ';');
           Zakladni_cena:= NxTrapStr(mTempStr, ';');
           Dobirka:= NxTrapStr(mTempStr, ';');
           Pojisteni:= NxTrapStr(mTempStr, ';');
           Podmimo_depo:= NxTrapStr(mTempStr, ';');
           Priplatek_za_vratku:= NxTrapStr(mTempStr, ';');
           Ostatni:= NxTrapStr(mTempStr, ';');
           Dopravne_celkem_bez_DPH:= NxTrapStr(mTempStr, ';');
           Palivovy_priplatek:= NxTrapStr(mTempStr, ';');
           Mytny_priplatek:= NxTrapStr(mTempStr, ';');
           Platba_kartou:= NxTrapStr(mTempStr, ';');
           Hodnota_vybrane_dobirky_v_mistni_mene:= NxTrapStr(mTempStr, ';');
           Mena_vybrane_dobirky:= NxTrapStr(mTempStr, ';');
           Cilova_zeme:= NxTrapStr(mTempStr, ';');
           Dopravce:= NxTrapStr(mTempStr, ';');
           User_note:= NxTrapStr(mTempStr, ';');
           External_tracking_code:= NxTrapStr(mTempStr, ';');
            if Stav='doručena' then begin
             if NxIBStrToFloat(Hodnota_vybrane_dobirky_v_mistni_mene)>0 then begin
               mRow := mDataSet.CreateBusinessObject;
               mRow.Prefill;
               mRow.SetFieldValueAsBoolean('Credit',true);
               mRow.SetFieldValueAsFloat('Amount',NxIBStrToFloat(Hodnota_vybrane_dobirky_v_mistni_mene));
               mRow.SetFieldValueAsString('VarSymbol',Vase_obj_c);
               mRow.SetFieldValueAsString('Division_ID','1000000101');
               mrow.SetFieldValueAsDateTime('DocDate$DATE',iiCompileDate(Datum_vlozeni));
               if NxIsEmptyOID(mrow.GetFieldValueAsString('Firm_ID')) then mrow.SetFieldValueAsString('Firm_ID','AAA1000000');
               mRow.SetFieldValueAsString('Text',Jmeno+' '+Prijmeni);
             end;
            end;
            if Stav='vratka' then begin
             if NxIBStrToFloat(Hodnota_vybrane_dobirky_v_mistni_mene)>0 then begin
               mRow := mDataSet.CreateBusinessObject;
               mRow.Prefill;
               mRow.SetFieldValueAsBoolean('Credit',false);
               mRow.SetFieldValueAsFloat('Amount',NxIBStrToFloat(Hodnota_vybrane_dobirky_v_mistni_mene));
               mRow.SetFieldValueAsString('VarSymbol',Vase_obj_c);
               mRow.SetFieldValueAsString('Division_ID','1000000101');
               mrow.SetFieldValueAsDateTime('DocDate$DATE',iiCompileDate(Datum_vlozeni));
               if NxIsEmptyOID(mrow.GetFieldValueAsString('Firm_ID')) then mrow.SetFieldValueAsString('Firm_ID','AAA1000000');
               mRow.SetFieldValueAsString('Text',Jmeno+' '+Prijmeni);
             end;
            end;
             {if NxIBStrToFloat(Potvrzena_castka)<0 then begin
               mRow := mDataSet.CreateBusinessObject;
               mRow.Prefill;
               mRow.SetFieldValueAsBoolean('Credit',true);
               mRow.SetFieldValueAsFloat('Amount',NxIBStrToFloat(Potvrzena_castka));
               mRow.SetFieldValueAsString('VarSymbol',ID_od_klienta);
               mRow.SetFieldValueAsString('Division_ID','1000000101');
               mrow.SetFieldValueAsDateTime('DocDate$DATE',iiCompileDate(Datum_prevodu));
               if NxIsEmptyOID(mrow.GetFieldValueAsString('Firm_ID')) then mrow.SetFieldValueAsString('Firm_ID','AAA1000000');
               mRow.SetFieldValueAsString('Text',ID_ComGate+' '+E_mail_platce);
             end;

             if NxIBStrToFloat(Poplatek_celkem)>0 then begin
               mRow := mDataSet.CreateBusinessObject;
               mRow.Prefill;
               mRow.SetFieldValueAsBoolean('Credit',false);
               mRow.SetFieldValueAsFloat('Amount',NxIBStrToFloat(Poplatek_celkem));
               mRow.SetFieldValueAsString('Division_ID','1000000101');
               mrow.SetFieldValueAsDateTime('DocDate$DATE',iiCompileDate(Datum_prevodu));
               mRow.SetFieldValueAsString('AccPresetDef_ID','W101000000');
               if NxIsEmptyOID(mrow.GetFieldValueAsString('Firm_ID')) then mrow.SetFieldValueAsString('Firm_ID','AAA1000000');
             end;  }

           WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(mList.Count));
           WaitWin.StepIt;
        end;
       WaitWin.Stop;
       TDynSiteForm(mSite).ActiveDataSet.UpdateFields; //Aby se o změně dozvěděl hlavičkový dataset
       mDataset.RefreshAndRestoreLastSelectedItem;
       mDataSet.EnableControls;
      end;
       NxShowSimpleMessage('Nahráno '+IntToStr(mlist.count-1)+' řádků.',mSite);
      end;
   end;
end;

Procedure ImportPPL(Sender:TComponent);
Var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mList:TStringList;
 i:integer;
 mOpenDlg:TOpenDialog;
 mControl: TControl;
 mDataset: TNxRowsObjectDataSet;
 mRow:TNxCustomBusinessObject;
 mTempStr:string;
 mColA, mColB,mColC, mColD, mColE, mColF, mColG, mColH, mColI, mColJ:string;
begin
  mSite:=TComponent(sender).DynSite;
  mOS:=mSite.BaseObjectSpace;
  mList:=tstringlist.create;
  mOpenDlg := TOpenDialog.Create(Sender);
  mOpenDlg.Title := 'Import PPL';
 mOpenDlg.Filter := 'Soubory TXT (*.txt)| *.txt';
  if mOpenDlg.Execute then begin
    mList.LoadFromFile(mOpenDlg.FileName);
    if mList.Count>0 then begin
     mControl:= mSite.FindChildControl('tabRows.grdRows');
     mDataset := TNxRowsObjectDataSet(TMultiGrid(mControl).DataSource.DataSet);
     if Assigned(mDataset) then begin
      mDataSet.DisableControls;
       WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
        for i:=1 to mlist.count-1 do begin
           mTempStr:=mlist.Strings[i];
           mColA:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           mColB:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           mColC:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           mColD:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           mColE:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           mColF:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           mColG:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           mColH:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           mColI:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           mColJ:=NxTrim(NxTrapStr(mTempStr,';'),'"');
             if NxIBStrToFloat(mColB)>0 then begin
               mRow := mDataSet.CreateBusinessObject;
               mRow.Prefill;
               mRow.SetFieldValueAsBoolean('Credit',true);
               mRow.SetFieldValueAsFloat('Amount',NxIBStrToFloat(mColB));
               mRow.SetFieldValueAsString('VarSymbol',mColD);
               mRow.SetFieldValueAsString('Division_ID','1000000101');
               mrow.SetFieldValueAsDateTime('DocDate$DATE',StrToDate(AnsiLeftStr(mColE,10)));
               if NxIsEmptyOID(mrow.GetFieldValueAsString('Firm_ID')) then mrow.SetFieldValueAsString('Firm_ID','AAA1000000');
               mRow.SetFieldValueAsString('Text','');
             end;
           WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(mList.Count));
           WaitWin.StepIt;
        end;
       WaitWin.Stop;
       TDynSiteForm(mSite).ActiveDataSet.UpdateFields; //Aby se o změně dozvěděl hlavičkový dataset
       mDataset.RefreshAndRestoreLastSelectedItem;
       mDataSet.EnableControls;
      end;
       NxShowSimpleMessage('Nahráno '+IntToStr(mlist.count-1)+' řádků.',mSite);
      end;
   end;
end;

function iiCompileDate(const AText : string) : TDate;
var
  mYear, mMonth, mDay, a : string;
begin
  a := AText;
  mYear := NxToken(a, '-');
  mMonth  := NxToken(a, '-');
  mDay  := NxToken(a, 'T');
  a := Format('%s.%s.%s', [mDay, mMonth, mYear]);
  Result := StrToDate(a);
end;

begin
end.