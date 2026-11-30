uses 'eu.tomek.ComplexBusOrder.fce';

procedure FormCreate_Hook(Self: TSiteForm);

var
  mAction: TAction;
begin

    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Realizovat';
    mAction.Hint := 'Nastaví stav na realizováno';
    mAction.Category := 'tabList';
    mAction.OnExecute := @Realised;
    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Dokončit';
    mAction.Hint := 'Nastaví stav na ukončeno';
    mAction.Category := 'tabList';
    mAction.OnExecute := @Finished;
    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Nadřízená';
    mAction.Hint := 'Nastaví nadřízenou zakázku';
    mAction.Category := 'tabList';
    mAction.OnExecute := @SetParent;
  //end;
end;

Procedure Realised(Sender:Tcomponent);
var
 mSite:TsiteForm;
 mBO:TNxCustomBusinessObject;
 mDir, mDir2:String;
begin
  mSite:=TComponent(Sender).BusRollSite;
  mbo:=TBusRollSiteForm(msite).CurrentObject;
  if Assigned(mbo) then begin

  if mbo.GetFieldValueAsInteger('ProcessState')=0 then begin
   if NxMessageBox('Dotaz','Přejete si nastavit stav na realizováno?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
    mbo.SetFieldValueAsInteger('ProcessState',1);
    mBO.SetFieldValueAsDateTime('X_RealizedAtDate', trunc(Date));
    mbo.save;

    // TOUR 20191107 - abz se uplatnilo jenom na root zakazky
    if (mbo.GetFieldValueAsInteger('X_Type') > 0) then
    begin
      TBusRollSiteForm(mSite).RefreshData;
      exit;
    end;
    // TOOUR konec

    if mbo.GetFieldValueAsString('Division_ID.Code')='1' then begin
    mDir:='\\HLSERVER\disk_e\Stavby\'+IntToStr(YearOf(mbo.GetFieldValueAsDateTime('Date$Date')))+'\'+Copy(mBO.GetFieldValueAsString('Name'),9,100);
    mDir2:='\\HLSERVER\disk_e\Stavby\'+IntToStr(YearOf(mbo.GetFieldValueAsDateTime('Date$Date')))+'\ CENOVÉ NABÍDKY, POPTÁVKY\'+Copy(mBO.GetFieldValueAsString('Name'),9,100);
    if not(DirectoryExists(mDir)) then begin
       CreateDir(mDir);
       CreateDir(mDir+'\'+'0-01 Přípravná fáze');
       CreateDir(mDir+'\'+'0-02 Zadávací PD');
       CreateDir(mDir+'\'+'1-01 Smluvní dokumenty');
       CreateDir(mDir+'\'+'1-02-01 Zákazník - odeslaná korespondence');
       CreateDir(mDir+'\'+'1-02-02 Zákazník - přijatá korespondence');
       CreateDir(mDir+'\'+'1-03-01 TDI - odeslaná korespondence');
       CreateDir(mDir+'\'+'1-03-02 TDI - přijatá korespondence');
       CreateDir(mDir+'\'+'1-03-03 Projektant- odeslaná korespondence');
       CreateDir(mDir+'\'+'1-03-04 Projektant- přijatá korespondence');
       CreateDir(mDir+'\'+'1-04 Změnová řízení a nabídky');
       CreateDir(mDir+'\'+'1-04 Změnová řízení a nabídky'+'\'+'00 FORMULÁŘE');
       NxCopyFile('\\HLSERVER\disk_f\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\01. FORM - REKAPITULACE ZMĚNOVÝCH ŘÍZENÍ.odt',
                  mDir+'\'+'1-04 Změnová řízení a nabídky'+'\'+'00 FORMULÁŘE'+'\'+'01. FORM - REKAPITULACE ZMĚNOVÝCH ŘÍZENÍ.odt');
       NxCopyFile('\\HLSERVER\disk_f\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\02. FORM - Podklady ke změnovému řízení-soupis dalších víceprácí.odt',
                  mDir+'\'+'1-04 Změnová řízení a nabídky'+'\'+'00 FORMULÁŘE'+'\'+'02. FORM - Podklady ke změnovému řízení-soupis dalších víceprácí.odt');
       NxCopyFile('\\HLSERVER\disk_f\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\03. FORM - Příloha č. 1 protokolu o změnách č.1.ods',
                  mDir+'\'+'1-04 Změnová řízení a nabídky'+'\'+'00 FORMULÁŘE'+'\'+'03. FORM - Příloha č. 1 protokolu o změnách č.1.ods');
       CreateDir(mDir+'\'+'1-04 Změnová řízení a nabídky'+'\'+'Odsouhlasené změnové řízení v pdf');
       CreateDir(mDir+'\'+'2-01 Harmonogram');
       CreateDir(mDir+'\'+'2-02-01 Jakost');
       NxCopyFile('\\HLSERVER\disk_f\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\Připomínky k PD a rozpočtu.odt',
                  mDir+'\'+'2-02-01 Jakost'+'\'+'Připomínky k PD a rozpočtu.odt');
       CreateDir(mDir+'\'+'2-02-01 Jakost'+'\'+'09-1 pr 3.1 Seznam záznamů o jakosti - viz formulář ISO');
       CreateDir(mDir+'\'+'2-02-01 Jakost'+'\'+'Bezpečnost práce a Enviroment');
       CreateDir(mDir+'\'+'2-02-01 Jakost'+'\'+'Dodací listy');
       CreateDir(mDir+'\'+'2-02-01 Jakost'+'\'+'Kontroly jakosti');
       CreateDir(mDir+'\'+'2-02-01 Jakost'+'\'+'Podklady pro skutečné provedení');
       CreateDir(mDir+'\'+'2-02-01 Jakost'+'\'+'Revize staveniště, stroje  a zařízení');
       CreateDir(mDir+'\'+'2-02-01 Jakost'+'\'+'Štítky materiálů');
       CreateDir(mDir+'\'+'2-02-02 Doklady k předání zákazníkovi');
       CreateDir(mDir+'\'+'2-04 Faktury vystavené a přijaté');
       CreateDir(mDir+'\'+'2-04 Faktury vystavené a přijaté'+'\'+'0000');
       CreateDir(mDir+'\'+'2-04 Faktury vystavené a přijaté'+'\'+'Soupisy provedených prací');
       NxCopyFile('\\HLSERVER\disk_f\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\SUBKY - Rekapitulace fakturace (soupisu provedených prací).ods',
                  mDir+'\'+'2-04 Faktury vystavené a přijaté'+'\'+'SUBKY - Rekapitulace fakturace (soupisu provedených prací).ods');
       NxCopyFile('\\HLSERVER\disk_f\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\Náklady - výnosy akce+Rekapitulace fakturace.ods',
                  mDir+'\'+'2-04 Faktury vystavené a přijaté'+'\'+'0000'+'\'+'Náklady - výnosy akce+Rekapitulace fakturace.ods');
       CreateDir(mDir+'\'+'4-01 Poslední platná PD');
       CreateDir(mDir+'\'+'4-02 Změny PD');
       CreateDir(mDir+'\'+'4-04 Výpočty, zprávy, měření');
       CreateDir(mDir+'\'+'4-06 Specifikace');
       CreateDir(mDir+'\'+'4-08 Fotografie');
       CreateDir(mDir+'\'+'4-09 Leporelo');
       CreateDir(mDir+'\'+'4-10 Interní dokumenty');
       CreateDir(mDir+'\'+'4-10 Interní dokumenty'+'\'+'Obsahy složek, štítky');
       NxCopyFile('\\HLSERVER\disk_f\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\Obsah složky Subdodávky.odt',
                  mDir+'\'+'4-10 Interní dokumenty'+'\'+'Obsahy složek, štítky'+'\'+'Obsah složky Subdodávky.odt');
       NxCopyFile('\\HLSERVER\disk_f\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\Realizace díla.odt',
                  mDir+'\'+'4-10 Interní dokumenty'+'\'+'Obsahy složek, štítky'+'\'+'Realizace díla.odt');
       NxCopyFile('\\HLSERVER\disk_f\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\Štítek-deník.odt',
                  mDir+'\'+'4-10 Interní dokumenty'+'\'+'Obsahy složek, štítky'+'\'+'Štítek-deník.odt');
       NxCopyFile('\\HLSERVER\disk_f\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\Zápisy z jednání.odt',
                  mDir+'\'+'4-10 Interní dokumenty'+'\'+'Obsahy složek, štítky'+'\'+'Zápisy z jednání.odt');
       CreateDir(mDir+'\'+'4-10 Interní dokumenty'+'\'+'Pracovníci, brigádníci');
       CreateDir(mDir+'\'+'4-10 Interní dokumenty'+'\'+'Pracovníci, brigádníci'+'\'+'00 FORMULÁŘE');
       NxCopyFile('\\HLSERVER\disk_f\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\Osnova + podpis vstupního školení D kategorie.odt',
                  mDir+'\'+'4-10 Interní dokumenty'+'\'+'Pracovníci, brigádníci'+'\'+'00 FORMULÁŘE'+'\'+'Osnova + podpis vstupního školení D kategorie.odt');
       NxCopyFile('\\HLSERVER\disk_f\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\Seznámení pracovníků firmy Tomek s riziky subdodavatelů.odt',
                  mDir+'\'+'4-10 Interní dokumenty'+'\'+'Pracovníci, brigádníci'+'\'+'00 FORMULÁŘE'+'\'+'Seznámení pracovníků firmy Tomek s riziky subdodavatelů.odt');
       CreateDir(mDir+'\'+'4-10 Interní dokumenty'+'\'+'Rozpisy pracovníků do akcí');
       NxCopyFile('\\HLSERVER\disk_f\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\Denní_rozpis_pracovníků - 08 týden 2008.odt',
                  mDir+'\'+'4-10 Interní dokumenty'+'\'+'Rozpisy pracovníků do akcí'+'\'+'Denní_rozpis_pracovníků - 08 týden 2008.odt');
       CreateDir(mDir+'\'+'5-01-01 Výběr dodavatelů');
       CreateDir(mDir+'\'+'5-01-02 Subdodavatelé - smluvní dokumenty');
       CreateDir(mDir+'\'+'5-01-02 Subdodavatelé - smluvní dokumenty'+'\'+'Podklady k fakturaci více a méněprací');
       CreateDir(mDir+'\'+'5-01-03 Subdodavatelé - jakost');
       CreateDir(mDir+'\'+'5-02-01 Subdodavatelé - odeslaná korespondence');
       CreateDir(mDir+'\'+'5-02-01 Subdodavatelé - odeslaná korespondence'+'\'+'1. OBJEDNÁVKY');
       CreateDir(mDir+'\'+'5-02-02 Subdodavatelé - přijatá korespondence');
       CreateDir(mDir+'\'+'6-01 Úřady - odeslaná korespondence');
       CreateDir(mDir+'\'+'6-02 Úřady - přijatá korespondence');
       CreateDir(mDir+'\'+'8 Ostatní dotčené strany');
       CreateDir(mDir+'\'+'9-01 Zápis z jednání - investor');
       NxCopyFile('\\HLSERVER\disk_f\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\1. Příprava na KD č._.ott',
                  mDir+'\'+'9-01 Zápis z jednání - investor'+'\'+'1. Příprava na KD č._.ott');
       CreateDir(mDir+'\'+'9-04 Zápis z jednání - subdodavatel');
       //CopyFiles(mDir2,mDir+'\'+'0-01 Přípravná fáze');
       //NxShowSimpleMessage('robocopy.exe '+format('"%s" "%s"  /MOVE /e',[mDir2,mDir+'\'+'0-01 Přípravná fáze']),mSite);
       ShellAPI.Execute('','robocopy.exe',format('"%s" "%s"  /MOVE /e',[mDir2,mDir+'\'+'0-01 Přípravná fáze']),'');
       try
       // NxRemoveDir(mdir2);
       except
        //NxShowSimpleMessage(ExceptionMessage,mSite);
       end;
    end;
   end;
   if mbo.GetFieldValueAsString('Division_ID.Code')='2' then begin
    mDir:='\\HLSERVER\disk_e\Projekce\'+IntToStr(YearOf(mbo.GetFieldValueAsDateTime('Date$Date')))+'\'+Copy(mBO.GetFieldValueAsString('Name'),9,100);
    mDir2:='\\HLSERVER\disk_e\Projekce\'+IntToStr(YearOf(mbo.GetFieldValueAsDateTime('Date$Date')))+'\ CENOVÉ NABÍDKY, POPTÁVKY\'+Copy(mBO.GetFieldValueAsString('Name'),9,100);
    if not(DirectoryExists(mDir)) then begin
       CreateDir(mDir);
       CreateDir(mDir+'\'+'0 Přípravná fáze');
       CreateDir(mDir+'\'+'10-01 Autorský dozor - odpracované hodiny');
       CreateDir(mDir+'\'+'1-01 Smluvní dokumenty');
       CreateDir(mDir+'\'+'1-02-01 Zákazník - odeslaná korespondence');
       CreateDir(mDir+'\'+'1-02-02 Zákazník - přijatá korespondence');
       CreateDir(mDir+'\'+'1-03 Předané podklady');
       CreateDir(mDir+'\'+'1-04 Změnová řízení');
       CreateDir(mDir+'\'+'2-01 Harmonogram');
       CreateDir(mDir+'\'+'2-02-01 Jakost');
       CreateDir(mDir+'\'+'2-03 Seznam dokumentace');
       CreateDir(mDir+'\'+'2-04 Faktury vystavené a přijaté');
       CreateDir(mDir+'\'+'3 Kontakty a odkazy');
       CreateDir(mDir+'\'+'4-01 Poslední platná PD');
       CreateDir(mDir+'\'+'4-03 Výkresy');
       CreateDir(mDir+'\'+'4-04 Výpočty');
       CreateDir(mDir+'\'+'4-05 Zprávy');
       CreateDir(mDir+'\'+'4-06 Specifikace');
       CreateDir(mDir+'\'+'4-07 Bloky');
       CreateDir(mDir+'\'+'4-08 Fotografie');
       CreateDir(mDir+'\'+'4-10 Interní dokumenty');
       CreateDir(mDir+'\'+'5-01-01 Výběr dodavatelů');
       CreateDir(mDir+'\'+'5-01-02 Subdodavatelé - smluvní dokumenty');
       CreateDir(mDir+'\'+'5-02-01 Subdodavatelé - odeslaná korespondence');
       CreateDir(mDir+'\'+'5-02-01 Subdodavatelé - odeslaná korespondence'+'\'+'1. OBJEDNÁVKY');
       CreateDir(mDir+'\'+'5-02-02 Subdodavatelé - přijatá korespondence');
       CreateDir(mDir+'\'+'5-03 Subdodavatelé - konečná verze');
       CreateDir(mDir+'\'+'6-01 Úřady - odeslaná korespondence');
       CreateDir(mDir+'\'+'6-02 Úřady - přijatá korespondence');
       CreateDir(mDir+'\'+'6-03 Úřady - dokladová část');
       CreateDir(mDir+'\'+'6-04 Formuláře, legislativa');
       CreateDir(mDir+'\'+'7 Staveniště');
       CreateDir(mDir+'\'+'8 Ostatní dotčené strany');
       CreateDir(mDir+'\'+'9-01 Zápis z jednání - investor');
       CreateDir(mDir+'\'+'9-02 Zápis z jednání - majitel');
       CreateDir(mDir+'\'+'9-03 Zápis z jednání - stavbyvedoucí');
       CreateDir(mDir+'\'+'9-04 Zápis z jednání - subdodavatel');
       CreateDir(mDir+'\'+'9-05 Zápis z jednání - úřady');
       CreateDir(mDir+'\'+'9-06 Zápis z jednání - ostatní');
       NxCopyFile('\\HLSERVER\disk_f\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\2 Projekce\Doplňující informace k projektové dokumentaci.odt',
                  mDir+'\'+'Doplňující informace k projektové dokumentaci.odt');
       NxCopyFile('\\HLSERVER\disk_f\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\2 Projekce\Podklady pro zadání specialistům.odt',
                  mDir+'\'+'Podklady pro zadání specialistům.odt');
       //NxShowSimpleMessage(format('%s %s  /MOVE',[mDir2,mDir+'\'+'0 Přípravná fáze']),mSite);
       ShellAPI.Execute('','robocopy.exe',format('"%s" "%s"  /MOVE /e',[mDir2,mDir+'\'+'0 Přípravná fáze']),'');
       //ShellAPI.Execute('','robocopy.exe',format(' "%s" "%s"  /MOVE /e',[mDir2,mDir+'\'+'0 Přípravná fáze']),'');
       //CopyFiles(mDir2+'\',mDir+'\'+'0 Přípravná fáze');
       //CopyFiles(mDir2+'\'+'0 Přípravná fáze',mDir+'\'+'0 Přípravná fáze');
       try
       // NxRemoveDir(mdir2);
       except
        //NxShowSimpleMessage(ExceptionMessage,mSite);
       end;

    end;
   end;
   if mbo.GetFieldValueAsString('Division_ID.Code')='3' then begin
    mDir:='\\HLSERVER\kamenictvi\'+IntToStr(YearOf(mbo.GetFieldValueAsDateTime('Date$Date')))+'\'+Copy(mBO.GetFieldValueAsString('Name'),9,100);
    mDir2:='\\HLSERVER\kamenictvi\'+IntToStr(YearOf(mbo.GetFieldValueAsDateTime('Date$Date')))+'\ CENOVÉ NABÍDKY, POPTÁVKY\'+Copy(mBO.GetFieldValueAsString('Name'),9,100);
    if not(DirectoryExists(mDir)) then begin
       CreateDir(mDir);
       CreateDir(mDir+'\'+'0 Cenové nabídky a kalkulace');
       CreateDir(mDir+'\'+'1-01 Smluvní dokumenty a protokoly');
       CreateDir(mDir+'\'+'1-02-01 Zákazník - odeslaná korespondence');
       CreateDir(mDir+'\'+'1-02-02 Zákazník - přijatá korespondence');
       CreateDir(mDir+'\'+'2-04 Faktury vystavené a přijaté');
       CreateDir(mDir+'\'+'4-01 Výrobní dokumentace a podklady');
       CreateDir(mDir+'\'+'4-08 Fotografie');
       CreateDir(mDir+'\'+'4-10 Interní dokumenty');
       CreateDir(mDir+'\'+'5 Subdodavatelé');
       CreateDir(mDir+'\'+'9 Zápisy');
       CopyFiles(mDir2+'\'+'0 Cenové nabídky a kalkulace',mDir+'\'+'0 Cenové nabídky a kalkulace');
       try
       // NxRemoveDir(mdir2);
       except
        NxShowSimpleMessage(ExceptionMessage,mSite);
       end;
    end;
   end;
    TBusRollSiteForm(mSite).RefreshData;
   end;
  end;
  end;
end;

Procedure Finished(Sender:Tcomponent);
var
 mSite:TsiteForm;
 mBO:TNxCustomBusinessObject;
 m5List, m6List:TStringList;
 mGain,mCost:Extended;
begin
   mSite:=TComponent(Sender).BusRollSite;
  mbo:=TBusRollSiteForm(msite).CurrentObject;
  if Assigned(mbo) then begin
  if mbo.GetFieldValueAsInteger('ProcessState')=1 then begin
   if NxMessageBox('Dotaz','Přejete si nastavit stav na ukončeno ze stavu v realizaci?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
    //Pokud neni uživatel správný(tzn zatrženo PROJEKTANT na uživateli) tak kontrola stav na 5 a stav na 6 a vyplněne datum X_realDate_08 a vyplněna cesta k protokolu x_predavaci_protokol_soubor
   if not((NxGetActualUserID_1(mbo)='1000000101') or (NxGetActualUserID_1(mbo)='1100000101') or (NxGetActualUserID_1(mbo)='SUPER00000')) then begin
    if AnsiLeftStr(mbo.GetFieldValueAsString('Parent_ID.Code'),2)='PD' then begin
     if NxIsBlank(mBO.GetFieldValueAsString('x_predavaci_protokol_soubor')) then begin
       NxShowSimpleMessage('Není vyplněn předávací protokol. Ukončuji.',msite);
       exit;
     end;
     if not(mBO.GetFieldValueAsDateTime('X_realDate_08')>10) then begin
       NxShowSimpleMessage('Není vyplněno datum předávacího protokolu. Ukončuji.',msite);
       exit;
     end;
     m5List:=TStringList.Create;
     m6List:=TStringList.create;
     mSite.BaseObjectSpace.SQLSelect(format('SELECT sum(a.amount) FROM GeneralLedger A left join accounts ac on ac.id=a.debitaccount_id '+
                                            'WHERE  ac.Accounttype=''C'' and  ( (coalesce(A.DebitBusOrder_ID, ''0000000000'') = '+
                                            '(select Bx.ID from BusOrders Bx where Bx.ID = ''%s'' and Bx.Hidden = ''N'')) or  '+
                                            '(1 = 1 AND     (coalesce(A.DebitBusOrder_ID, ''0000000000'') in (select Bx.ID from BusOrders Bx where         Bx.ID in '+
                                            ' (select B2x.ID from SYS$BusOrders2 B2x where B2x.Superior_ID = ''%s'') and Bx.Hidden = ''N''       )     )   )  ) ',[mBO.OID,mbo.oid,mbo.oid,mbo.oid]),m5list);
     mSite.BaseObjectSpace.SQLSelect(format('SELECT sum(a.amount) FROM GeneralLedger A left join accounts ac on ac.id=a.creditaccount_id '+
                                            'WHERE  ac.Accounttype=''G'' and   ( (coalesce(A.CreditBusOrder_ID, ''0000000000'') = '+
                                            '(select Bx.ID from BusOrders Bx where Bx.ID = ''%s'' and Bx.Hidden = ''N'')) or  '+
                                            '(1 = 1 AND     (coalesce(A.CreditBusOrder_ID, ''0000000000'') in (select Bx.ID from BusOrders Bx where         Bx.ID in '+
                                            ' (select B2x.ID from SYS$BusOrders2 B2x where B2x.Superior_ID = ''%s'') and Bx.Hidden = ''N''       )     )   )  ) ',[mBO.OID,mbo.oid,mbo.oid,mbo.oid]),m6list);
     mCost:=NxIBStrToFloat(m5List.strings[0]);
     mGain:=NxIBStrToFloat(m6List.strings[0]);
     //NxShowSimpleMessage('TEEEESTTTT Náklady '+FloatToStr(mCost)+' jsou vyšší než výnosy '+FloatToStr(mGain)+'..',msite);
     if mCost>mGain then begin
       NxShowSimpleMessage('Náklady '+FloatToStr(mCost)+' jsou vyšší než výnosy '+FloatToStr(mGain)+'. Nelze ukončit.',msite);
       exit;
     end;
    end;
    end;
    mbo.SetFieldValueAsDateTime('ClosingDate$DATE',Date);
    mbo.SetFieldValueAsInteger('ProcessState',2);
    mbo.save;
    TBusRollSiteForm(mSite).RefreshData;
    TBusRollSiteForm(msite).DataSet.SeekID(mBO.OID);
   end;
   end;
   if mbo.GetFieldValueAsInteger('ProcessState')=0 then begin
   if NxMessageBox('Dotaz','Přejete si nastavit stav na ukončeno ze stavu v přípravě?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
    mbo.SetFieldValueAsInteger('ProcessState',2);
    mbo.save;
    TBusRollSiteForm(mSite).RefreshData;
    TBusRollSiteForm(msite).DataSet.SeekID(mBO.OID);
   end;
   end;
  end;
end;

Procedure SetParent(Sender:Tcomponent);
var
 mSite:TsiteForm;
 mBO:TNxCustomBusinessObject;
 mList:TStringList;
 mParent_ID:String;
 i:integer;
begin
  mSite:=TComponent(Sender).BusRollSite;
  mList:=TStringList.Create;
  TBusRollSiteForm(mSite).List.GetSelectedId(mList);

  if mlist.count>0 then begin
      if NxMessageBox('Dotaz','Přejete si nastavit nadřízenou zakázku?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
        GetParent_ID(mSite,mParent_ID, mlist.count);
        if not(NxIsEmptyOID(mParent_ID)) then begin
         for i:=0 to mlist.Count-1 do begin
          mBO:=msite.BaseObjectSpace.CreateObject(Class_BusOrder);
          mBO.Load(mlist.strings[i],nil);
          mBO.SetFieldValueAsString('Parent_ID',mParent_ID);
          mbo.save;
          mbo.free;
         end;
        end;
      end;
  end;
end;


Function GetParent_ID(var aSite:tsiteForm; var aParent_ID:string; var aCount:integer):boolean;
var mForm : TForm;
    mCb: TRollComboEdit;
    mCbCc: TLabel;
    mLabel1, mLabel2, mLabel3 : TLabel;
    mButOk, mButCancel : TButton;
    mResult : integer;
begin
  if ASite <> nil then begin
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 409;
    mForm.Height:= 148;
    mForm.Caption := 'Výběr nadřízené';

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Počet označených zakázek:';
    mLabel1.Top := 8;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 128;

    mLabel2 := TLabel.Create(mForm);
    mLabel2.Parent := mForm;
    mLabel2.Caption := IntToStr(ACount);
    mLabel2.Top := 8;
    mLabel2.Left := 150;
    mLabel2.Height := 13;
    mLabel2.Width := 20;
    mLabel2.Font.Style := [fsBold];

    mLabel3 := TLabel.Create(mForm);
    mLabel3.Parent := mForm;
    mLabel3.Caption := 'Nadřízená zakázka:';
    mLabel3.Top := 29;
    mLabel3.Left := 17;
    mLabel3.Height := 13;
    mLabel3.Width := 200;
    mLabel3.Font.Size := 10;
    mLabel3.Font.Style := [fsUnderline];

    mCbCc:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCc.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;
    mCbCc.Left:= 128;
    mCbCc.Top:= 52;
    mCbCc.Width:= 255;

    mCb:= TRollComboEdit.Create(mForm);
    mCb.Parent:= mForm;

    mCb.ClassID:= '03OXHKRF4VD13ACL03KIU0CLP4';
    mCb.Complete:= True;
    mCb.ForcedField:= True;
    mCb.Prefilling:= pmNone;
    mCb.TextField:= 'CODE';  // položka podle které se bude vyhledávat
    mCb.Top:= 52;
    mCb.Left:= 17;
    mCb.Width:= 108;
    mCb.ConnectedControl:= mCbCc;
    mCb.ConnectedControlField:= 'Name';  //položka která bude zobrazena v containeru

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'Ok';
    mButOk.Top := 79;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Cancel';
    mButCancel.Top := 79;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    Result:=False;
   // if mButCancel.OnC
    if mResult = 1 then
        aParent_ID := mCb.DataText;
        Result:=True;
    end;;
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;
  end;

begin
end.