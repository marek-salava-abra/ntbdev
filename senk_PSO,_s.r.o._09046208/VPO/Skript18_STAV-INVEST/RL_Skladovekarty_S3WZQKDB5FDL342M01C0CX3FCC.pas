
{
Pomocí tohoto háčku je možné filtrovat data číselníku - vyvolá se před načtením stránky a umožňuje přidat podmínky do SQL použitého pro načtení dat.
Parametr AParams zpřístupňuje parametry číselníku. AParams je jen pro čtení, případné změny se v kódu nijak nepoužijí.
Parametr ADSQL umožňuje deklarovat podmínky, které se přidají do SQL.
}
procedure OnSelectSQL_Hook(Self: TNxBusinessRoll; AParams: TNxParameters; ADSQL: TRollDynamicSQL; AKind: TRollOnSelectSQLKind);
begin
   if GlobParams.ParamExist('JIFR_StoreCard_Filter') then
   begin
      if GlobParams.GetOrCreateParam(dtBoolean, 'JIFR_StoreCard_Filter').AsBoolean then
      begin
         // Nic
      end
      else
      begin
         ADSQL.Where.Add('(X_Active = ''A'')');
      end;
   end
   else
   begin
      ADSQL.Where.Add('(X_Active = ''A'')');
   end;
end;

begin
end.