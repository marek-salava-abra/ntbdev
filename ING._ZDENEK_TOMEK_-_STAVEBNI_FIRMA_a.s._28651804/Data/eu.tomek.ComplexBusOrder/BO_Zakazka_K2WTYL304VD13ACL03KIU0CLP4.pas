




procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mDir:string;
begin
  // TOUR 20191107 - abz se uplatnilo jenom na root zakazky
  // TOUR - nechápu, proč nebyl použit doplněk folder.
  if  (Self.GetFieldValueAsInteger('X_Type') > 0) then exit;
  // TOUR konec
  if osNew in self.state then begin
   if ((self.GetFieldValueAsString('Division_ID.Code')='1' )  ) then begin
    mDir:='i:\Stavby\'+IntToStr(YearOf(date))+'\ CENOVÉ NABÍDKY, POPTÁVKY\'+Copy(self.GetFieldValueAsString('Name'),9,100);
    if not(DirectoryExists(mDir)) then begin
       if not(DirectoryExists('i:\Stavby\'+IntToStr(YearOf(date)))) then CreateDir('i:\Stavby\'+IntToStr(YearOf(date)));
       if not(DirectoryExists('i:\Stavby\'+IntToStr(YearOf(date))+'\ CENOVÉ NABÍDKY, POPTÁVKY\')) then CreateDir('i:\Stavby\'+IntToStr(YearOf(date))+'\ CENOVÉ NABÍDKY, POPTÁVKY\');
       CreateDir(mDir);
       CreateDir(mDir+'\'+'0-02 Zadávací PD');
       CreateDir(mDir+'\'+'1-02-01 Zákazník - odeslaná korespondence');
       CreateDir(mDir+'\'+'1-02-02 Zákazník - přijatá korespondence');
       CreateDir(mDir+'\'+'4-06 Specifikace');
       CreateDir(mDir+'\'+'4-08 Fotografie');
       CreateDir(mDir+'\'+'4-10 Interní dokumenty');
       CreateDir(mDir+'\'+'4-10 Interní dokumenty'+'\'+'Obsahy složek, štítky');
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v přípravě\1 Realizace\Obsah složky Subdodávky.odt',
                  mDir+'\'+'4-10 Interní dokumenty'+'\'+'Obsahy složek, štítky'+'\'+'Obsah složky Subdodávky.odt');
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v přípravě\1 Realizace\Realizace díla.odt',
                  mDir+'\'+'4-10 Interní dokumenty'+'\'+'Obsahy složek, štítky'+'\'+'Realizace díla.odt');
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v přípravě\1 Realizace\Štítek-deník.odt',
                  mDir+'\'+'4-10 Interní dokumenty'+'\'+'Obsahy složek, štítky'+'\'+'Štítek-deník.odt');
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v přípravě\1 Realizace\Zápisy z jednání.odt',
                  mDir+'\'+'4-10 Interní dokumenty'+'\'+'Obsahy složek, štítky'+'\'+'Zápisy z jednání.odt');
       CreateDir(mDir+'\'+'4-10 Interní dokumenty'+'\'+'Pracovníci, brigádníci');
       CreateDir(mDir+'\'+'4-10 Interní dokumenty'+'\'+'Pracovníci, brigádníci'+'\'+'00 FORMULÁŘE');
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v přípravě\1 Realizace\Formulář na proškolení BOZP a PO na stavbě-zaměstnanci.odt',
                  mDir+'\'+'4-10 Interní dokumenty'+'\'+'Pracovníci, brigádníci'+'\'+'00 FORMULÁŘE'+'\'+'Formulář na proškolení BOZP a PO na stavbě-zaměstnanci.odt');
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v přípravě\1 Realizace\Seznámení pracovníků firmy Tomek s riziky subdodavatelů.odt',
                  mDir+'\'+'4-10 Interní dokumenty'+'\'+'Pracovníci, brigádníci'+'\'+'00 FORMULÁŘE'+'\'+'Seznámení pracovníků firmy Tomek s riziky subdodavatelů.odt');
       CreateDir(mDir+'\'+'4-10 Interní dokumenty'+'\'+'Rozpisy pracovníků do akcí');
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v přípravě\1 Realizace\Denní_rozpis_pracovníků - 08 týden 2008.odt',
                  mDir+'\'+'4-10 Interní dokumenty'+'\'+'Rozpisy pracovníků do akcí'+'\'+'Denní_rozpis_pracovníků - 08 týden 2008.odt');
       CreateDir(mDir+'\'+'5-01-01 Výběr dodavatelů');
       CreateDir(mDir+'\'+'9-01 Zápis z jednání - investor');
       NxCopyFile('j:\Zdroje\Nový Intranet\NEMAZAT_soubory\Stav v přípravě\1 Realizace\1. Příprava na KD č._.ott',
                  mDir+'\'+'9-01 Zápis z jednání - investor'+'\'+'1. Příprava na KD č._.ott');
       CreateDir(mDir+'\'+'9-04 Zápis z jednání - subdodavatel');
       CreateDir(mDir+'\'+'Cenová nabídka');
       CreateDir(mDir+'\'+'Doklady');
       CreateDir(mDir+'\'+'Maruška-pracovní rozpočty');
    end;
   end;
   if self.GetFieldValueAsString('Division_ID.Code')='2' then begin
    mDir:='i:\Projekce\'+IntToStr(YearOf(date))+'\ CENOVÉ NABÍDKY, POPTÁVKY\'+Copy(self.GetFieldValueAsString('Name'),9,100);
    if not(DirectoryExists(mDir)) then begin
       CreateDir(mDir);
      // CreateDir(mDir+'\'+'0 Přípravná fáze');
    end;
   end;
   if self.GetFieldValueAsString('Division_ID.Code')='3' then begin
    mDir:='K:\'+IntToStr(YearOf(date))+'\ CENOVÉ NABÍDKY, POPTÁVKY\'+Copy(self.GetFieldValueAsString('Name'),9,100);
    if not(DirectoryExists(mDir)) then begin
       CreateDir(mDir);
       CreateDir(mDir+'\'+'0 Cenové nabídky a kalkulace');
    end;
   end;
  end;
end;

procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
 mCode:string;
begin
  // TOUR 20191107 - abz se uplatnilo jenom na root zakazky
  if (Self.GetFieldValueAsInteger('X_Type') > 0) then exit;
  // TOOUR konec

  if (afieldcode=self.getfieldcode('Division_ID')) and not(AValue.AsString=AOriginalValue.AsString) then
   begin
     mCode:=GetMaxCode(self.ObjectSpace,self.GetFieldValueAsString('Division_ID.Code'));
     self.SetFieldValueAsString('Code',mCode);
     if self.GetFieldValueAsString('Division_ID.Code')='1' then Self.SetFieldValueAsString('Name',IntToStr(YearOf(date))+'/RE/');
     if self.GetFieldValueAsString('Division_ID.Code')='1' then self.SetFieldValueAsString('Parent_ID','3L00000101');
     if self.GetFieldValueAsString('Division_ID.Code')='2' then Self.SetFieldValueAsString('Name',IntToStr(YearOf(date))+'/PD/');
     if self.GetFieldValueAsString('Division_ID.Code')='2' then self.SetFieldValueAsString('Parent_ID','4L00000101');
     if self.GetFieldValueAsString('Division_ID.Code')='3' then Self.SetFieldValueAsString('Name',IntToStr(YearOf(date))+'/KV/');
     if self.GetFieldValueAsString('Division_ID.Code')='3' then self.SetFieldValueAsString('Parent_ID','5L00000101');

  end;
  if (AFieldCode=self.GetFieldCode('Firm_ID')) and not(avalue.AsString=AOriginalValue.AsString) and not(NxIsEmptyOID(self.GetFieldValueAsString('Division_ID'))) then begin
   if not(NxIsBlank(self.GetFieldValueAsString('Firm_ID.X_Zkraceny_nazev_zakaznika'))) then begin
     if self.GetFieldValueAsString('Division_ID.Code')='1' then Self.SetFieldValueAsString('Name',IntToStr(YearOf(date))+'/RE/'+self.GetFieldValueAsString('Firm_ID.X_Zkraceny_nazev_zakaznika')+' - ');
     if self.GetFieldValueAsString('Division_ID.Code')='2' then Self.SetFieldValueAsString('Name',IntToStr(YearOf(date))+'/PD/'+self.GetFieldValueAsString('Firm_ID.X_Zkraceny_nazev_zakaznika')+' - ');
     if self.GetFieldValueAsString('Division_ID.Code')='3' then Self.SetFieldValueAsString('Name',IntToStr(YearOf(date))+'/KV/'+self.GetFieldValueAsString('Firm_ID.X_Zkraceny_nazev_zakaznika')+' - ');

   end
   else begin
    Self.SetFieldValueAsString('Name','');
   end;

  end;
end;

function GetMaxCode(var aOS:TNxCustomObjectSpace; var mPrefix:string):String;
var
 mList:tStringList;

begin
  Result:='';
  mlist:=TStringList.Create;
  if mPrefix='1' then aOS.SQLSelect('Select max(code) from busorders where code like ''1_____'' and hidden=''N'' ',mlist);
  if mPrefix='2' then aOS.SQLSelect('Select max(code) from busorders where code like ''2_____'' and hidden=''N'' ',mlist);
  if mPrefix='3' then aOS.SQLSelect('Select max(code) from busorders where code like ''3_____'' and hidden=''N'' ',mlist);
  if mlist.count>0 then Result:=IntToStr(1+StrToInt(mlist.strings[0]));
  mlist.free;
end;



{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if NxIsBlank(self.GetFieldValueAsString('Name')) then begin

    self.AddValidateError(self.GetFieldCode('Name'),'Název musí být vyplněn');
    aResult:=False;
  end;
end;

begin
end.