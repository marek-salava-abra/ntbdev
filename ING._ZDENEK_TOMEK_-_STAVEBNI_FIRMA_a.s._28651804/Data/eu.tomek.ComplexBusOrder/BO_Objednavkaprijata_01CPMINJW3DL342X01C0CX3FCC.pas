{
Umožňuje ovlivnit validaci.

procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mRows:TNxCustomBusinessMonikerCollection;
 mBO:TNxCustomBusinessObject;
 mDir, mDir2:string;
begin
  mrows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
  if not(NxIsEmptyOID(mrows.BusinessObject[0].GetFieldValueAsString('BusOrder_ID'))) then begin
      mBO:=self.ObjectSpace.CreateObject(Class_BusOrder);
      mbo.Load(mrows.BusinessObject[0].GetFieldValueAsString('BusOrder_ID'),nil);
      if mbo.GetFieldValueAsInteger('ProcessState')=0 then begin
         mbo.SetFieldValueAsInteger('ProcessState',1);
         if mbo.GetFieldValueAsString('Division_ID.Code')='1' then begin
    mDir:='i:\Stavby\'+IntToStr(YearOf(mbo.GetFieldValueAsDateTime('Date$Date')))+'\'+Copy(mBO.GetFieldValueAsString('Name'),9,100);
    mDir2:='i:\Stavby\'+IntToStr(YearOf(mbo.GetFieldValueAsDateTime('Date$Date')))+'\ CENOVÉ NABÍDKY, POPTÁVKY\'+Copy(mBO.GetFieldValueAsString('Name'),9,100);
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
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\01. FORM - REKAPITULACE ZMĚNOVÝCH ŘÍZENÍ.odt',
                  mDir+'\'+'1-04 Změnová řízení a nabídky'+'\'+'00 FORMULÁŘE'+'\'+'01. FORM - REKAPITULACE ZMĚNOVÝCH ŘÍZENÍ.odt');
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\02. FORM - Podklady ke změnovému řízení-soupis dalších víceprácí.odt',
                  mDir+'\'+'1-04 Změnová řízení a nabídky'+'\'+'00 FORMULÁŘE'+'\'+'02. FORM - Podklady ke změnovému řízení-soupis dalších víceprácí.odt');
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\03. FORM - Příloha č. 1 protokolu o změnách č.1.ods',
                  mDir+'\'+'1-04 Změnová řízení a nabídky'+'\'+'00 FORMULÁŘE'+'\'+'03. FORM - Příloha č. 1 protokolu o změnách č.1.ods');
       CreateDir(mDir+'\'+'1-04 Změnová řízení a nabídky'+'\'+'Odsouhlasené změnové řízení v pdf');
       CreateDir(mDir+'\'+'2-01 Harmonogram');
       CreateDir(mDir+'\'+'2-02-01 Jakost');
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\Připomínky k PD a rozpočtu.odt',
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
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\SUBKY - Rekapitulace fakturace (soupisu provedených prací).ods',
                  mDir+'\'+'2-04 Faktury vystavené a přijaté'+'\'+'SUBKY - Rekapitulace fakturace (soupisu provedených prací).ods');
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\Náklady - výnosy akce+Rekapitulace fakturace.ods',
                  mDir+'\'+'2-04 Faktury vystavené a přijaté'+'\'+'0000'+'\'+'Náklady - výnosy akce+Rekapitulace fakturace.ods');
       CreateDir(mDir+'\'+'4-01 Poslední platná PD');
       CreateDir(mDir+'\'+'4-02 Změny PD');
       CreateDir(mDir+'\'+'4-04 Výpočty, zprávy, měření');
       CreateDir(mDir+'\'+'4-06 Specifikace');
       CreateDir(mDir+'\'+'4-08 Fotografie');
       CreateDir(mDir+'\'+'4-09 Leporelo');
       CreateDir(mDir+'\'+'4-10 Interní dokumenty');
       CreateDir(mDir+'\'+'4-10 Interní dokumenty'+'\'+'Obsahy složek, štítky');
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\Obsah složky Subdodávky.odt',
                  mDir+'\'+'4-10 Interní dokumenty'+'\'+'Obsahy složek, štítky'+'\'+'Obsah složky Subdodávky.odt');
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\Realizace díla.odt',
                  mDir+'\'+'4-10 Interní dokumenty'+'\'+'Obsahy složek, štítky'+'\'+'Realizace díla.odt');
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\Štítek-deník.odt',
                  mDir+'\'+'4-10 Interní dokumenty'+'\'+'Obsahy složek, štítky'+'\'+'Štítek-deník.odt');
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\Zápisy z jednání.odt',
                  mDir+'\'+'4-10 Interní dokumenty'+'\'+'Obsahy složek, štítky'+'\'+'Zápisy z jednání.odt');
       CreateDir(mDir+'\'+'4-10 Interní dokumenty'+'\'+'Pracovníci, brigádníci');
       CreateDir(mDir+'\'+'4-10 Interní dokumenty'+'\'+'Pracovníci, brigádníci'+'\'+'00 FORMULÁŘE');
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\Osnova + podpis vstupního školení D kategorie.odt',
                  mDir+'\'+'4-10 Interní dokumenty'+'\'+'Pracovníci, brigádníci'+'\'+'00 FORMULÁŘE'+'\'+'Osnova + podpis vstupního školení D kategorie.odt');
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\Seznámení pracovníků firmy Tomek s riziky subdodavatelů.odt',
                  mDir+'\'+'4-10 Interní dokumenty'+'\'+'Pracovníci, brigádníci'+'\'+'00 FORMULÁŘE'+'\'+'Seznámení pracovníků firmy Tomek s riziky subdodavatelů.odt');
       CreateDir(mDir+'\'+'4-10 Interní dokumenty'+'\'+'Rozpisy pracovníků do akcí');
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\Denní_rozpis_pracovníků - 08 týden 2008.odt',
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
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\1 Realizace\1. Příprava na KD č._.ott',
                  mDir+'\'+'9-01 Zápis z jednání - investor'+'\'+'1. Příprava na KD č._.ott');
       CreateDir(mDir+'\'+'9-04 Zápis z jednání - subdodavatel');
       //CopyFiles(mDir2,mDir+'\'+'0-01 Přípravná fáze');
       ShellAPI.Execute('','robocopy.exe',format('%s %s  /MOVE /e',[mDir2+'\',mDir+'\'+'0-01 Přípravná fáze']),'');
       try
        //NxRemoveDir(mdir2);
       except
        //NxShowSimpleMessage(ExceptionMessage,mSite);
       end;
    end;
   end;
   if mbo.GetFieldValueAsString('Division_ID.Code')='2' then begin
    mDir:='i:\Projekce\'+IntToStr(YearOf(mbo.GetFieldValueAsDateTime('Date$Date')))+'\'+Copy(mBO.GetFieldValueAsString('Name'),9,100);
    mDir2:='i:\Projekce\'+IntToStr(YearOf(mbo.GetFieldValueAsDateTime('Date$Date')))+'\ CENOVÉ NABÍDKY, POPTÁVKY\'+Copy(mBO.GetFieldValueAsString('Name'),9,100);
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
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\2 Projekce\Doplňující informace k projektové dokumentaci.odt',
                  mDir+'\'+'Doplňující informace k projektové dokumentaci.odt');
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v realizaci\2 Projekce\Podklady pro zadání specialistům.odt',
                  mDir+'\'+'Podklady pro zadání specialistům.odt');
       //NxShowSimpleMessage(format('%s %s  /MOVE',[mDir2,mDir+'\'+'0 Přípravná fáze']),mSite);
       ShellAPI.Execute('','robocopy.exe',format(' %s %s  /MOVE /e',[mDir2,mDir+'\'+'0 Přípravná fáze']),'');
       //CopyFiles(mDir2+'\',mDir+'\'+'0 Přípravná fáze');
       //CopyFiles(mDir2+'\'+'0 Přípravná fáze',mDir+'\'+'0 Přípravná fáze');
       try
        //NxRemoveDir(mdir2);
       except
        //NxShowSimpleMessage(ExceptionMessage,mSite);
       end;

    end;
   end;
   if mbo.GetFieldValueAsString('Division_ID.Code')='3' then begin
    mDir:='k:\'+IntToStr(YearOf(mbo.GetFieldValueAsDateTime('Date$Date')))+'\'+Copy(mBO.GetFieldValueAsString('Name'),9,100);
    mDir2:='k:\'+IntToStr(YearOf(mbo.GetFieldValueAsDateTime('Date$Date')))+'\ CENOVÉ NABÍDKY, POPTÁVKY\'+Copy(mBO.GetFieldValueAsString('Name'),9,100);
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
       //CopyFiles(mDir2+'\'+'0 Cenové nabídky a kalkulace',mDir+'\'+'0 Cenové nabídky a kalkulace');
       try
        NxRemoveDir(mdir2);
       except
        NxShowSimpleMessage(ExceptionMessage,nil);
       end;
    end;
    end;
      end;
      if mbo.NeedSave then mbo.save;


  end;
end;  }

begin
end.