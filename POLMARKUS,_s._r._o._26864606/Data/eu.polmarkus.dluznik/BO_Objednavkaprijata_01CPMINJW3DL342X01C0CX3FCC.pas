{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mBO:TNxCustomBusinessObject;
begin
  if self.GetFieldValueAsBoolean('Firm_ID.U_ZrusitBlokaci') then begin
    mBO:=self.ObjectSpace.CreateObject(Class_Firm);
    mBO.Load(self.GetFieldValueAsString('Firm_ID'),nil);
    mBO.SetFieldValueAsBoolean('U_ZrusitBlokaci',false);
    mbo.save;
    mbo.free;
  end;
end;

procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
 mCastka, mCount, mDate:Extended;
 mBool: Boolean;
 mString:string;
 mUser:TNxCustomBusinessObject;
begin
 if CFxNxRuntime.NxGetEnvironmentType=reRuntimeExe then begin
  if (AFieldCode=self.GetFieldCode('Firm_ID')) and not(NxIsEmptyOID(self.GetFieldValueAsString('Docqueue_ID'))) and
      not(NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID'))) and not(avalue.AsString=AOriginalValue.AsString) then begin
      if not(self.GetFieldValueAsBoolean('Firm_ID.U_ZrusitBlokaci')) then begin
       mCount:=scrgetcastka(self.ObjectSpace,self.GetFieldValueAsString('Firm_ID'), self.GetFieldValueAsInteger('Firm_ID.AfterDueTerm'));
       mCastka:=scrGetAmount(self.ObjectSpace,self.GetFieldValueAsString('Firm_ID'), self.GetFieldValueAsInteger('Firm_ID.AfterDueTerm'));
       mDate:=scrGetDate(self.ObjectSpace,self.GetFieldValueAsString('Firm_ID'), self.GetFieldValueAsInteger('Firm_ID.AfterDueTerm'));
       if mCastka>0 then begin
          NxShowSimpleMessage('Tato firma dluží '+ NxFormatNumeric('0.00,',mcastka)+' korun na '+FloatToStr(mCount)+' faktur!'+#13#10+
                              'Nejstarší je '+IntToStr(Trunc(date-mDate))+' dní po splatnosti.'+#13#10+#13#10+
                              'Po nastavení kreditu ('+NxFormatNumeric('0.00,',self.GetFieldValueAsFloat('Firm_ID.Credit'))+') a limitu po splatnosti ('+IntToStr(self.GetFieldValueAsInteger('Firm_ID.AfterDueTerm'))+') nepůjde doklad uložit.',nil);
       end;
      end;
     end;
 end;
end;





function scrGetCastka(var AOS : TNxCustomObjectSpace;var AFieldName : string; var aDayAfter: integer) : Extended;
const
  cSQL = 'SELECT count(id) FROM IssuedInvoices  WHERE (Firm_ID=''%s'' or firm_id in (select id from firms where firm_ID=''%s'')) and (amount-paidamount-creditamount)>0 and duedate$date<%s';
var
  mList : TStringList;
  mDate : String;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    mDate:=IntToStr(Trunc(Date-aDayAfter));
    AOS.SQLSelect(Format(cSQL, [AFieldName, Afieldname, mDate]), mList);
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function scrGetAmount(var AOS : TNxCustomObjectSpace;var AFieldName : string; var aDayAfter: integer) : Extended;
const
  cSQL = 'SELECT sum(localamount-localpaidamount) FROM IssuedInvoices  WHERE (Firm_ID=''%s'' or firm_id in (select id from firms where firm_ID=''%s'')) and (amount-paidamount-creditamount)>0 and duedate$date<%s';
var
  mList : TStringList;
  mDate : string;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    mDate:=IntToStr(Trunc(Date-aDayAfter));
    AOS.SQLSelect(Format(cSQL, [AFieldName, Afieldname, mDate]), mList);
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function scrGetDate(var AOS : TNxCustomObjectSpace;var AFieldName : string; var aDayAfter: integer) : Extended;
const
  cSQL = 'SELECT min(DueDate$Date) FROM IssuedInvoices  WHERE (Firm_ID=''%s'' or firm_id in (select id from firms where firm_ID=''%s'')) and (amount-paidamount-creditamount)>0 and duedate$date<%s';
var
  mList : TStringList;
  mDate : String;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    mDate:=IntToStr(Trunc(Date-aDayAfter));
    AOS.SQLSelect(Format(cSQL, [AFieldName, Afieldname, mDate]), mList);
    if mList.Count > 0 then
      Result := StrToFloat(mlist.Strings[0]);
  finally
    mList.Free;
  end;
end;

{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mCastka, mCount, mDate, mCredit:Extended;
 mDayAfter:integer;
begin
  if CFxNxRuntime.NxGetEnvironmentType=reRuntimeExe then begin
    if not(self.GetFieldValueAsBoolean('U_Checked')) then begin
       mCount:=scrgetcastka(self.ObjectSpace,self.GetFieldValueAsString('Firm_ID'), self.GetFieldValueAsInteger('Firm_ID.AfterDueTerm'));
       mCastka:=scrGetAmount(self.ObjectSpace,self.GetFieldValueAsString('Firm_ID'), self.GetFieldValueAsInteger('Firm_ID.AfterDueTerm'));
       mDate:=scrGetDate(self.ObjectSpace,self.GetFieldValueAsString('Firm_ID'), self.GetFieldValueAsInteger('Firm_ID.AfterDueTerm'));
       self.SetFieldValueAsBoolean('U_checked',self.GetFieldValueAsBoolean('Firm_ID.U_ZrusitBlokaci'));
       if (mCastka>0) and not(self.GetFieldValueAsBoolean('Firm_ID.U_ZrusitBlokaci')) then begin
          self.AddValidateError(self.getfieldcode('Firm_ID'),'Tato firma dluží '+ NxFormatNumeric('0.00,',mcastka)+' korun na '+FloatToStr(mCount)+' faktur!'+#13#10+
                              'Nejstarší je '+IntToStr(Trunc(date-mDate))+' dní po splatnosti.'+#13#10+#13#10+
                              'Po nastavení kreditu ('+NxFormatNumeric('0.00,',self.GetFieldValueAsFloat('Firm_ID.Credit'))+')a limitu po splatnosti ('+IntToStr(self.GetFieldValueAsInteger('Firm_ID.AfterDueTerm'))+') nepůjde doklad uložit.');
          AResult:=False;

       end;
    end;
  end;
end;



begin
end.