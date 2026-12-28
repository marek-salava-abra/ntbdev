
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
 mVarSymbol, mperiodCode:String;
 mOrdNumber:Integer;

begin
  if osNew in self.State then begin
    mperiodCode:=self.GetFieldValueAsString('Period_ID.Code');
    mOrdNumber:=Self.GetFieldValueAsInteger('OrdNumber');
    mVarSymbol:=NxSearchReplace(mperiodCode,'0','',[srAll])+RightStr('0000'+IntToStr(mOrdNumber),4);
    self.SetFieldValueAsString('VarSymbol',mVarSymbol);
    //self.save;
  end;
end;

begin
end.