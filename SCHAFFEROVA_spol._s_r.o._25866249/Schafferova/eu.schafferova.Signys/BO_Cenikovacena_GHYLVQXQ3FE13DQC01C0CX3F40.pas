{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mBO:TNxCustomBusinessObject;
begin
  //NxShowSimpleMessage(self.GetFieldValueAsString('Parent_ID.StoreCard_ID'),nil);
  mbo:=self.ObjectSpace.CreateObject(class_storecard);
  mbo.load(self.GetFieldValueAsString('Parent_ID.StoreCard_ID'),nil);
  mbo.save;
end;

begin
end.