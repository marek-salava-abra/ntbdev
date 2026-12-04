procedure OnClickJIFR_StoreCard_Filter(Sender: TCheckBox);
begin
   GlobParams.GetOrCreateParam(dtBoolean, 'JIFR_StoreCard_Filter').AsBoolean := Sender.Checked;
   TButton(Sender.Site.FindChildControl('cactRefresh')).Click;
end;

{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
   pnList: TPanel;
   pnInfoTop: TWinControl;
begin
   pnList:= TPanel(Self.FindChildControl('pnList'));
   pnInfoTop:= TWinControl(pnList.FindChildControl('pnInfoTop'));

   if Assigned(pnInfoTop) then
   begin
    //  NxShowSimpleMessage('A',nil);
      With TCheckBox.Create(Self) do
      begin
         Name:= 'JIFR_CheckBox_StoreCard_Filter';
         Caption:= 'Zobrazuj neaktivní skladové karty';
         Parent:= pnInfoTop;
         Top:= 10;
         Left:= 450;
         Width:= 250;
         Checked:= False;
         OnClick:= @OnClickJIFR_StoreCard_Filter;
      end;
   end;

   GlobParams.GetOrCreateParam(dtBoolean, 'JIFR_StoreCard_Filter').AsBoolean:= False;
end;

begin
end.