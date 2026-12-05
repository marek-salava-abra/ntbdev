uses
  'Admis.JIRO.eShop.ChangeOrderRowStore.Constants';

procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if AFieldCode = Self.GetFieldCode(UDF_Store_ID) then begin
    if OKID(AValue.AsString) then begin
      Self.SetFieldValueAsString('Store_ID', AValue.AsString);
      Self.SetFieldValueAsString(UDF_Store_ID, '$' + AValue.AsString);
    end;
  end;
end;

function OKID(ID: string): boolean;
begin
  if (Length(ID) = 10) and (ID <> '0000000000') and (ID <> '__________')
    then result := true
    else result := false;
end;

begin
end.