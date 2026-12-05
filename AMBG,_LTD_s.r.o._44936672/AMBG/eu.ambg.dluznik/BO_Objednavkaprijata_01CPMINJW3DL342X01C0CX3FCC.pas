{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
 mCastka:Extended;
 mBool: Boolean;
 mUser:TNxCustomBusinessObject;
 mNote:string;
begin
 if CFxNxRuntime.NxGetEnvironmentType=reRuntimeExe then begin
  if not(NxGetActualUserID_1(self)='1X00000101') then begin
   if not(Self.GetFieldValueAsString('DocQueue_ID')='1R00000101') then try
      if (AFieldCode=self.GetFieldCode('Firm_ID')) and not(NxIsEmptyOID(self.GetFieldValueAsString('Docqueue_ID'))) and
          not(NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID'))) and not(avalue.AsVariant=AOriginalValue.AsString) then begin
           mCastka:=scrgetcastka(self.ObjectSpace,self.GetFieldValueAsString('Firm_ID'));
           mUser:=self.ObjectSpace.CreateObject(Class_SecurityUser);
           mUser.load(NxGetActualUserID_1(self),nil);
           if muser.GetFieldValueAsBoolean('U_obchodnik') then mNote:=self.GetFieldValueAsString('Firm_ID.X_DealerNote') else mNote:=self.GetFieldValueAsString('Firm_ID.note');
           if mCastka>1 then begin
              NxShowSimpleMessage('Tato firma dluží '+ FloatToStr(mcastka)+' faktur!'+#13#10+#13#10+mNote,nil);
              mbool:=True;
           end;
           if (mCastka<1) and not(NxIsBlank(mNote)) then begin
              NxShowSimpleMessage(mNote,nil);
           end;

          end;
      finally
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