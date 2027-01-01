uses
  'Admis.JIRO.VirtuosCashDrawer.Common';

procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
begin

  OpenDrawer(Self.ObjectSpace);
end;

begin
end.