{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
   navRows: TDBNavigator;
   navBtns: TNavigateBtns;
begin
   navRows:= TDBNavigator(Self.FindChildControl('navFirmPersons'));
   if Assigned(navRows) then
   begin
      navBtns:=  [nxnbFirst,nxnbPrior,nxnbNext,nxnbLast,nxnbUp,nxnbDown,nxnbFind,nxnbInsert,nxnbUser2,nxnbUser3];
      navRows.VisibleButtons:= navBtns;
   end;

end;

begin
end.