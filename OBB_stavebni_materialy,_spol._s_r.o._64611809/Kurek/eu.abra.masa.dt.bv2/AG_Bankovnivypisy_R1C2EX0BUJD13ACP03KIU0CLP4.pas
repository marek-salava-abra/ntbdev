procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImportComGate2';
  mAction.Caption := 'Import ComGate v2';
  mAction.Hint := 'Naimportuje data z CSV';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @ImportComGate;
  {mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImportDPD';
  mAction.Caption := 'Import DPD';
  mAction.Hint := 'Naimportuje data z CSV';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @ImportDPD;
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImportPPL';
  mAction.Caption := 'Import PPL';
  mAction.Hint := 'Naimportuje data z TXT';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @ImportPPL; }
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
 ID_od_klienta,Mena,Potvrzena_castka,Prevedena_castka,Poplatek_celkem,Poplatek_mezibankovni,Poplatek_asociace,Poplatek_zpracovatel,Typ_karty:string;
 mPotvrzenaCastka, mPoplatekCelkem, mDate:Extended;
 mZLVDisplayName, mOtherIncome_ID:string;
begin
  mSite:=TComponent(sender).DynSite;
  mOS:=mSite.BaseObjectSpace;
  mList:=tstringlist.create;
  mOpenDlg := TOpenDialog.Create(Sender);
  mOpenDlg.Title := 'Import ComGate v2';
  mopendlg.InitialDir:='\\tsclient\C\Banka_Deus\Comgate\';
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
           ID_od_klienta:=AnsiLeftStr(NxTrim(NxTrapStr(mTempStr,';'),'"'),10);
           Mena:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Potvrzena_castka:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Prevedena_castka:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Poplatek_celkem:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Poplatek_mezibankovni:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Poplatek_asociace:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Poplatek_zpracovatel:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           Typ_karty:=NxTrim(NxTrapStr(mTempStr,';'),'"');
           try
           if not(NxIsBlank(Metoda)) then begin
            mZLVDisplayName:=GetZLV(mOS, ID_od_klienta);
            if NxSearch(Datum_prevodu,'-',[srAll],0)>0 then mDate:=CFxDate.StrToDateEx(Datum_prevodu,'YYYY-MM-DD','-') else
            mDate:=CFxDate.StrToDateEx(Datum_prevodu,'DD.MM.YYYY','.');
            mOtherIncome_ID:=mOS.SQLSelectFirstAsString('Select id from OtherIncomes where varsymbol='+QuotedStr(Variabilni_symbol_platby)+' and paidamount=0 and docqueue_id=''~000000001'' ','');
            mPotvrzenaCastka:=NxIBStrToFloat(NxSearchReplace(Potvrzena_castka,',','.',[srall]));
            mPoplatekCelkem:=NxIBStrToFloat(NxSearchReplace(Poplatek_celkem,',','.',[srall]));
             if (mPotvrzenaCastka>0) and not(NxIsEmptyOID(mOtherIncome_ID)) then begin
               mRow := mDataSet.CreateBusinessObject;
               mRow.Prefill;
               mRow.SetFieldValueAsBoolean('Credit',true);
               mRow.SetFieldValueAsFloat('Amount',mPotvrzenaCastka);
               mRow.SetFieldValueAsString('VarSymbol',Variabilni_symbol_platby);
               //mRow.SetFieldValueAsString('PDocumentType','01');
               mRow.SetFieldValueAsString('Division_ID','#000000001');
               mrow.SetFieldValueAsDateTime('DocDate$DATE',mDate);
               if NxIsEmptyOID(mrow.GetFieldValueAsString('Firm_ID')) then mrow.SetFieldValueAsString('Firm_ID','AAA1000000');
               mRow.SetFieldValueAsString('Text',ID_ComGate+' '+E_mail_platce);
             end;
             if (mPotvrzenaCastka>0) and (NxIsEmptyOID(mOtherIncome_ID)) then begin
               mRow := mDataSet.CreateBusinessObject;
               mRow.Prefill;
               mRow.SetFieldValueAsBoolean('Credit',true);
               mRow.SetFieldValueAsFloat('Amount',mPotvrzenaCastka);
               mRow.SetFieldValueAsString('VarSymbol',ID_od_klienta);
               mRow.SetFieldValueAsString('Division_ID','#000000001');
               mrow.SetFieldValueAsDateTime('DocDate$DATE',mDate);
               if NxIsEmptyOID(mrow.GetFieldValueAsString('Firm_ID')) then mrow.SetFieldValueAsString('Firm_ID','AAA1000000');
               mRow.SetFieldValueAsString('Text',ID_ComGate+' '+E_mail_platce+' '+mZLVDisplayName);
             end;
             if mPotvrzenaCastka<0 then begin
               mRow := mDataSet.CreateBusinessObject;
               mRow.Prefill;
               mRow.SetFieldValueAsBoolean('Credit',true);
               mRow.SetFieldValueAsFloat('Amount',mPotvrzenaCastka);
               mRow.SetFieldValueAsString('VarSymbol',ID_od_klienta);
               mRow.SetFieldValueAsString('Division_ID','#000000001');
               mrow.SetFieldValueAsDateTime('DocDate$DATE',mDate);
               if NxIsEmptyOID(mrow.GetFieldValueAsString('Firm_ID')) then mrow.SetFieldValueAsString('Firm_ID','AAA1000000');
               mRow.SetFieldValueAsString('Text',ID_ComGate+' '+E_mail_platce);
             end;

             if mPoplatekCelkem>0 then begin
               mRow := mDataSet.CreateBusinessObject;
               mRow.Prefill;
               mRow.SetFieldValueAsBoolean('Credit',false);
               mRow.SetFieldValueAsFloat('Amount',mPoplatekCelkem);
               mRow.SetFieldValueAsString('Division_ID','#000000001');
               mrow.SetFieldValueAsDateTime('DocDate$DATE',mDate);
               mRow.SetFieldValueAsString('AccPresetDef_ID','W101000000');
               if NxIsEmptyOID(mrow.GetFieldValueAsString('Firm_ID')) then mrow.SetFieldValueAsString('Firm_ID','AAA1000000');
             end;
            end;
           WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(mList.Count));
           WaitWin.StepIt;
           except
            NxShowSimpleMessage(ExceptionMessage,msite);
            WaitWin.Stop;
           end;
        end;
       WaitWin.Stop;
       TDynSiteForm(mSite).ActiveDataSet.UpdateFields; //Aby se o změně dozvěděl hlavičkový dataset
       mDataset.RefreshAndRestoreLastSelectedItem;
       mDataSet.EnableControls;
      end;
       NxShowSimpleMessage('Nahráno '+IntToStr(mlist.count-2)+' operací.',mSite);
      end;
   end;
end;

function GetZLV(var aOS:TNxCustomObjectSpace; var AVarSymbol:string;):string;
var
 mBO:TNxCustomBusinessObject;
 mID:string;
begin
  Result:='';
  mID:=aOS.SQLSelectFirstAsString('Select id from issueddinvoices where varsymbol='+QuotedStr(AVarSymbol),'');
  if not(NxIsEmptyOID(mID)) then begin
    mBO:=aos.CreateObject(Class_IssuedDepositInvoice);
    mBO.Load(mid,nil);
    Result:=mbo.DisplayName;
    mbo.free;
  end;
end;

Procedure ImportDPD(Sender:TComponent);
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
 mCollA,mCollB,mCollC,mCollD,mCollE,mCollF,mCollG,mCollH,mCollI,mCollJ,mCollK,mCollL,mCollM,mCollN,mCollO,mCollP,mCollQ,mCollR,mCollS,mCollT:string;
begin
  mSite:=TComponent(sender).DynSite;
  mOS:=mSite.BaseObjectSpace;
  mList:=tstringlist.create;
  mOpenDlg := TOpenDialog.Create(Sender);
  mOpenDlg.Title := 'Import DPD';
  mopendlg.InitialDir:='\\tsclient\C\Banka_Deus\DPD\';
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
           mCollA:=NxTrapStr(mTempStr,';');
           mCollB:=NxTrapStr(mTempStr,';');
           mCollC:=NxTrapStr(mTempStr,';');
           mCollD:=NxTrapStr(mTempStr,';');
           mCollE:=NxTrapStr(mTempStr,';');
           mCollF:=NxTrapStr(mTempStr,';');
           mCollG:=NxTrapStr(mTempStr,';');
           mCollH:=NxTrapStr(mTempStr,';');
           mCollI:=NxTrapStr(mTempStr,';');
           mCollJ:=NxTrapStr(mTempStr,';');
           mCollK:=NxTrapStr(mTempStr,';');
           mCollL:=NxTrapStr(mTempStr,';');
           mCollM:=NxTrapStr(mTempStr,';');
           mCollN:=NxTrapStr(mTempStr,';');
           mCollO:=NxTrapStr(mTempStr,';');
           mCollP:=NxTrapStr(mTempStr,';');
           mCollQ:=NxTrapStr(mTempStr,';');
           mCollR:=NxTrapStr(mTempStr,';');
           mCollS:=NxTrapStr(mTempStr,';');
           mCollT:=NxTrapStr(mTempStr,';');

             if NxIBStrToFloat(mCollT)>0 then begin
               mRow := mDataSet.CreateBusinessObject;
               mRow.Prefill;
               mRow.SetFieldValueAsBoolean('Credit',true);
               mRow.SetFieldValueAsFloat('Amount',NxIBStrToFloat(mCollT));
               mRow.SetFieldValueAsString('VarSymbol',mCollJ);
               mRow.SetFieldValueAsString('Division_ID','1000000101');
               mrow.SetFieldValueAsDateTime('DocDate$DATE',strtodate(mCollN));
               if NxIsEmptyOID(mrow.GetFieldValueAsString('Firm_ID')) then mrow.SetFieldValueAsString('Firm_ID','AAA1000000');
               //mRow.SetFieldValueAsString('Text',Jmeno+' '+Prijmeni);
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