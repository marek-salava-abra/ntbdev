procedure onBOMABusOrderExecute(Sender: TBasicAction);
var
  mSite: TSiteForm;
  mNewRoll: TOpenRolSite;
  mSelOIDs: TStringList;
  i: Integer;
begin
  mSite := Sender.Site;
  mSelOIDs := TStringList.Create;
  try
    TNxSiteList(mSite.List).GetSelectedId(mSelOIDs);
    for i:=0 to mSelOIDs.Count -1 do mSelOIDs[i]:=QuotedStr(mSelOIDs[i]);
    //ShowMessage(mSelOIDs.CommaText, mSite);
    mNewRoll := TOpenRolSite.Create(mSite.SiteContext,Roll_BusOrders);
    mNewRoll.InOtherSlot := False;
    mNewRoll.WithoutDecision := True;
    mNewRoll.Detailed := True;
    mNewRoll.SiteCommand := 'FilterByUserDynSQLCondition;A.ID in (' + mSelOIDs.CommaText +') or a.id in (select id from sys$busorders2 where superior_id in (' + mSelOIDs.CommaText + '))';
    mNewRoll.Open;
  finally
    mSelOIDs.Free;
  end;
end;
{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
begin
  with Self.GetNewAction do
  begin
    Name := 'ActBOMABusOrders';
    Caption := '+ Podřízené';
    Hint := 'Zobrazí podřízené zakázky';
    Category := 'tabList';
    ShowControl := True;
    ShowMenuItem := True;
    OnExecute := @onBOMABusOrderExecute;
  end;
end;

begin
end.