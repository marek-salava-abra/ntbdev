uses
  'eu.abra.toda.skladovaKarta.updateSalesStatistics.common';

{procedure FormCreate_Hook(Self: TSiteForm);
var
  mActionFr,mActionBe : TBasicAction;
begin
  mActionFr := Self.GetNewAction;
  mActionFr.ShowControl  := True;
  mActionFr.ShowMenuItem := True;
  mActionFr.Category     := 'tabList';
  mActionFr.Caption      := 'TEST Import prodejů za 90 dní';
  mActionFr.Name         := '_' + CFxGuid.CreateNew;
  mActionFr.OnExecute    := @buttonSales;
end;}


procedure buttonSales(Sender: TBasicAction);
var
  LogInfoStr: string;
  Success: boolean;
begin
  UpdateSalesStatistics(Sender.Site.BaseObjectSpace, Success, LogInfoStr);
  if Success then
    ShowMessage('OK'+#13#10+LogInfoStr)
  else
    ShowMessage('ERROR'+#13#10+LogInfoStr);
end;

begin
end.