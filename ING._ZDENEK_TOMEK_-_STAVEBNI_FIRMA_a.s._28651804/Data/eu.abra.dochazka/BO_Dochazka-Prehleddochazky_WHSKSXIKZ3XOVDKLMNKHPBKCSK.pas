{
Umožňuje ovlivnit validaci.
}
{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.

procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
 mWorker_ID, mBusOrder_ID, mDivision_ID:string;
begin
  if not(osNew in self.state) then begin
    self.GetOriginalValue('Worker_ID',mworker_ID);
    self.GetOriginalValue('BusOrder_ID', mBusOrder_ID);
    self.GetOriginalValue('Division_ID', mdivision_ID);
    if not(mWorker_ID=self.GetFieldValueAsString('Worker_ID')) then self.SetFieldValueAsString('Worker_ID',mworker_ID);
    if not(mDivision_ID=self.GetFieldValueAsString('Division_ID')) then self.SetFieldValueAsString('Division_ID',mDivision_ID);
    if not(mBusOrder_ID=self.GetFieldValueAsString('BusOrder_ID')) then self.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);

  end;
end;

procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mWorker_ID, mBusOrder_ID, mDivision_ID:string;
begin
  if not(osNew in self.state) then begin
    self.GetOriginalValue('Worker_ID',mworker_ID);
    self.GetOriginalValue('BusOrder_ID', mBusOrder_ID);
    self.GetOriginalValue('Division_ID', mdivision_ID);
    if not(mWorker_ID=self.GetFieldValueAsString('Worker_ID')) then self.SetFieldValueAsString('Worker_ID',mworker_ID);
    if not(mDivision_ID=self.GetFieldValueAsString('Division_ID')) then self.SetFieldValueAsString('Division_ID',mDivision_ID);
    if not(mBusOrder_ID=self.GetFieldValueAsString('BusOrder_ID')) then self.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);

  end;
end;}


begin
end.