{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
 mCastka:Extended;
 mBool: Boolean;
 mString:string;
 mUser:TNxCustomBusinessObject;
begin
 if CFxNxRuntime.NxGetEnvironmentType=reRuntimeExe then begin
  if (AFieldCode=self.GetFieldCode('Firm_ID')) and not(NxIsEmptyOID(self.GetFieldValueAsString('Docqueue_ID'))) and
      not(NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID'))) and not(avalue.AsVariant=AOriginalValue.AsString) then begin
       mCastka:=scrgetcastka(self.ObjectSpace,self.GetFieldValueAsString('Firm_ID'));
       mString:=self.GetFieldValueAsString('Firm_ID.note');
       mUser:=self.ObjectSpace.CreateObject(Class_SecurityUser);
       muser.load(NxGetActualUserID_1(self),nil);
       if mUser.GetFieldValueAsBoolean('U_obchodnik') then mString:='';
       if not(muser.OID in ['SUPER00000','1X00000101']) then begin
       if mCastka>1 then begin
          NxShowSimpleMessage('Tato firma dluží '+ FloatToStr(mcastka)+' faktur!'+#13#10+#13#10+
          mString,nil);
          mbool:=True;
       end;
       end;
      end;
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