{
Vyvoláva sa pred fyzickým uložením vlastných dát objektu do databázy.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
begin
  if nxisemptyoid(Self.getfieldvalueasstring('VATRate_ID')) then begin
      Self.Setfieldvalueasfloat('VATRate',23);
      Self.SetfieldvalueAsString('VATRate_ID','02300X0000');
  end;

end;

{
Vyvoláva sa bezprostredne pred uskutočnením softvalidácie objektu.
}
procedure BeforeSoftValidate_Hook(Self: TNxCustomBusinessObject);
begin
    if nxisemptyoid(Self.getfieldvalueasstring('VATRate_ID')) then begin
      Self.Setfieldvalueasfloat('VATRate',23);
      Self.SetfieldvalueAsString('VATRate_ID','02300X0000');
  end;
end;

begin
end.