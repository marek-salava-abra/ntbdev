
const
  CLSID_SecurityUser='';


  procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
  mCode,xi: integer;
begin
  if AFieldCode = Self.GetFieldCode('DocQueue_ID') then begin

          if avalue.AsString<>AOriginalValue.AsString then begin
                 if avalue.AsString='N7N1000101' then begin
                    self.SetFieldValueAsString('TransportationType_ID','M000000101');
                end;

          End;
  end;



end;









{
Vyvolává se před fyzickým uložením vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  if self.GetFieldValueAsString('DocQueue_ID')='1L20000101' then self.SetFieldValueAsString('Firm_id','AAA1000000');
                if self.GetFieldValueAsString('DocQueue_ID')='N7N1000101' then begin
                    self.SetFieldValueAsString('TransportationType_ID','M000000101');
                end;
end;

procedure Prefill_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
mDocQueue_ID: string;


begin
  mDocQueue_ID:=(Self.GetMonikerForFieldCode(Self.GetFieldCode('CreatedBy_ID')).BusinessObject.GetFieldValueAsString('X_DL'));

if not NxIsEmptyOID(Self.GetMonikerForFieldCode(Self.GetFieldCode('CreatedBy_ID')).BusinessObject.GetFieldValueAsString('X_DL')) then Self.SetFieldValueAsString('DocQueue_ID',mDocQueue_ID);


end;




begin
end.