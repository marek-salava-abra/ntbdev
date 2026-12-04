{
Vyvolává se po změně každé položky. A to vždy.
}
procedure _AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (AFieldCode=self.GetFieldCode('RowType')) and not(avalue.AsInteger=AOriginalValue.AsInteger) and (osNew in self.State) then begin
     if not(NxIsEmptyOID(Self.GetFieldValueAsString('PArent_ID'))) then begin


     if (self.GetFieldValueAsString('Parent_ID.DocQueue_ID.Code')='OPS') or (self.GetFieldValueAsString('Parent_ID.DocQueue_ID.Code')='OPST') then
     self.SetFieldValueAsString('Division_ID','3000000102')
      else
     self.SetFieldValueAsString('Division_ID','1000000102');
    end;
  end;
end;

begin
end.