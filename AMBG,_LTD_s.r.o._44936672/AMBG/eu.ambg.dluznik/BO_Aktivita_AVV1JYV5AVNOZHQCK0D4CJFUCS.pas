{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
 mCastka:Extended;
 mBool: Boolean;
begin
  if (AFieldCode=self.GetFieldCode('Firm_ID')) and not(NxIsEmptyOID(self.GetFieldValueAsString('Actqueue_ID'))) and
      not(NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID'))) and not(avalue.AsString=AOriginalValue.AsString) then begin
       mCastka:=scrgetcastka(self.ObjectSpace,self.GetFieldValueAsString('Firm_ID'));
       //if not(NxGetActualUserID_1(Self)='SUPER00000') then begin
       if mCastka>1 then begin
          if CFxNxRuntime.NxGetEnvironmentType = reRuntimeExe then
            begin
              NxShowSimpleMessage('Tato firma dluží '+ FloatToStr(mcastka)+' faktur!'+#13#10+#13#10+self.GetFieldValueAsString('Firm_ID.note'),nil);
            end;
          mbool:=True;
       end;
       //end;
      end;

end;



function scrGetCastka(AOS : TNxCustomObjectSpace; AFieldName : string) : Extended;
const
  cSQL = 'SELECT count(id) FROM IssuedInvoices  WHERE (Firm_ID=''%s'' or firm_id in (select id from firms where firm_ID=''%s'')) and (amount-paidamount)>0 and duedate$date<'+NxSearchReplace(FloatToStr(Now),',','.',[srAll]);
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [AFieldName, Afieldname]), mList);
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

begin
end.