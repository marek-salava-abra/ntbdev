{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
  pnBomaColor,pnJIFRDATE: TPanel;
  pnSlots, pnDesk: TPanel;
  c,o: TComponent;
begin
  c := Application.FindComponent('SiteDeskForm');
  if Assigned(c) then
  begin
    o := c.FindComponent('pnDesk');
    if Assigned(o) then
    begin
      pnDesk := TPanel(o);
      pnSlots := TPanel(pnDesk.FindChildControl('pnSlots'));
      if Assigned(pnSlots) then
      begin
        try
          pnBomaColor := TPanel(pnSlots.FindChildControl('pnJIFRColor2'));
          if not Assigned(pnBomaColor) then
          begin
            pnBomaColor := TPanel.Create(pnSlots);
            pnBomaColor.Name := 'pnJIFRColor2';
            pnBomaColor.Parent := pnSlots;

            pnBomaColor.Caption := '';
            pnBomaColor.Align:= alTop;  //Nahoře
            //pnBomaColor.Alignment:= taCenter;
            pnBomaColor.ClientHeight:=60;
            pnBomaColor.Color:=clWhite;
            pnBomaColor.ParentBackground:=False;  //Vypnutí přebírání od předka
            pnBomaColor.PanelColor:=pcCustom;

            With TImage.create(Self) do
            begin
               Parent:= pnBomaColor;
               Align:= alClient;
               Picture.LoadFromFile('\\sql02\AbraGen\logo\vpo_small.png');
            end;
          end;
          pnJIFRDATE := TPanel(pnSlots.FindChildControl('pnJIFRDate'));
          if not Assigned(pnJIFRDATE) then
          begin
            pnJIFRDATE := TPanel.Create(pnSlots);
            pnJIFRDATE.Name := 'pnJIFRDATE';
            pnJIFRDATE.Parent := pnSlots;

            pnJIFRDATE.Caption := '';
            pnJIFRDATE.Align:= alTop;  //Nahoře
            pnJIFRDATE.ClientHeight:=20;
            pnJIFRDATE.Color:=clWhite;
            pnJIFRDATE.ParentBackground:=False;  //Vypnutí přebírání od předka
            pnJIFRDATE.PanelColor:=pcCustom;

            With TEdit.create(Self) do
            begin
               Parent:= pnJIFRDATE;
               Align:= alClient;
               Text:= 'DNES: '+FloatToStr(Date)+' ('+DateToStr(Date)+')';
               Enabled:= False;
            end;
          end;
        except
        end;
      end;
    end;
  end;
end;

begin
end.