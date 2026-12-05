{
Vyvolává se při předvyplňování hodnot daného objektu.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
      if (NxCheckBit(Self.State, osNew)) then begin
        if (Self.GetFieldValueAsString('X_ESHOP_ID') = '') then begin
          Self.SetFieldValueAsInteger('X_ESHOP_ID2', 0);
        end
        else
        if (Self.GetFieldValueAsString('X_ESHOP_ID') = 'AMBG-CS') then begin
          Self.SetFieldValueAsInteger('X_ESHOP_ID2', 1);
        end
        else
        if (Self.GetFieldValueAsString('X_ESHOP_ID') = 'AMBG-SK') then begin
          Self.SetFieldValueAsInteger('X_ESHOP_ID2', 2);
        end
        else
        if (Self.GetFieldValueAsString('X_ESHOP_ID') = 'AMBG-EN') then begin
          Self.SetFieldValueAsInteger('X_ESHOP_ID2', 3);
        end;
      end;
end;

begin
end.