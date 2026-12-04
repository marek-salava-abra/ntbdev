uses
 'eu.abra.masa.receivedorderfromcrmactivityReklamace.fce';


{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
{
Původní systém notifikací na aktivitách:

procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mTo, mStav, mCC: String;
 mDivisionBO: TNxCustomBusinessObject;
 OS: TNxCustomObjectSpace;
begin
  if self.GetFieldValueAsString('ActivityArea_ID')='1400000101' then begin
      if self.GetFieldValueAsBoolean('U_sendEmail') then begin
        OS:=self.ObjectSpace;
        mDivisionBO:=OS.CreateObject('O1X54EUXPZCL35CH000ILPWJF4');
        mDivisionBO.Load(self.GetFieldValueAsString('Division_ID'),nil);
        if Self.GetFieldValueAsinteger('Status')=0 then mStav:='Zaevidováno';
        if Self.GetFieldValueAsinteger('Status')=1 then mStav:='V procesu';
        if Self.GetFieldValueAsinteger('Status')=2 then mStav:='Dokončeno';
        if not(NxIsBlank(mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak'))) then mTo:=mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak') else
        mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');
        mCC:=scrEmailMontaze(OS);
        if (Self.GetFieldValueAsinteger('Status')=0) or (Self.GetFieldValueAsinteger('Status')=1) or (Self.GetFieldValueAsinteger('Status')=2) then
        SendInternalMail(OS, mto,'',scrEmailBusOrder(OS),
                         'Neshoda '+self.DisplayName+' k zakázce '+self.GetFieldValueAsString('BusOrder_ID.Code')+ ' ' +self.GetFieldValueAsString('BusOrder_ID.name'),
                         'Předmět neshody: '+Self.GetFieldValueAsString('Subject')+Chr(10)+Chr(13)+Chr(10)+Chr(13)+
                         'Stav: '+mStav+Chr(10)+Chr(13)+Chr(10)+Chr(13)+
                         'Plánované datum vyřešení: '+FormatDateTime('d.m.yyyy',self.GetFieldValueAsDateTime('SheduledEnd$DATE'))+Chr(10)+Chr(13)+
                         //'Skutečné datum vyřešení: '+FormatDateTime('d.m.yyyy',self.GetFieldValueAsDateTime('RealStart$DATE'))+Chr(10)+Chr(13)+
                         'Popis neshody: '+Chr(10)+Chr(13)+self.GetFieldValueAsString('Description')+Chr(10)+Chr(13)+Chr(10)+Chr(13)+Chr(10)+Chr(13)+'Vyjádření: '+Chr(10)+Chr(13)+self.GetFieldValueAsString('Answer'),
                         'Přílohy',self.GetFieldValueAsString('Firm_ID'),self.GetFieldValueAsString('Division_ID'),self.GetFieldValueAsString('BusOrder_ID') );

  end;
  end;
  if (self.GetFieldValueAsString('ActQueue_ID')='1900000101') and not(self.GetFieldValueAsString('Division_ID')='V000000101') then begin
      if self.GetFieldValueAsBoolean('U_sendEmail') then begin
        OS:=self.ObjectSpace;
        mDivisionBO:=OS.CreateObject('O1X54EUXPZCL35CH000ILPWJF4');
        mDivisionBO.Load(self.GetFieldValueAsString('Division_ID'),nil);
        if Self.GetFieldValueAsinteger('Status')=0 then mStav:='Zaevidováno';
        if Self.GetFieldValueAsinteger('Status')=1 then mStav:='V procesu';
        if Self.GetFieldValueAsinteger('Status')=2 then mStav:='Dokončeno';
        if not(NxIsBlank(mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak'))) then mTo:=mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak') else
        mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');
        if (Self.GetFieldValueAsinteger('Status')=0) or (Self.GetFieldValueAsinteger('Status')=1) or (Self.GetFieldValueAsinteger('Status')=2) then
        SendInternalMail(OS, mto,'',scrEmailBusOrder(OS),
                         'Reklamace k dodavateli '+self.DisplayName+' k zakázce '+self.GetFieldValueAsString('BusOrder_ID.Code')+ ' ' +self.GetFieldValueAsString('BusOrder_ID.name'),
                         'Předmět : '+Self.GetFieldValueAsString('Subject')+Chr(10)+Chr(13)+Chr(10)+Chr(13)+
                         'Stav: '+mStav+Chr(10)+Chr(13)+Chr(10)+Chr(13)+
                         'Plánované datum vyřešení: '+FormatDateTime('d.m.yyyy',self.GetFieldValueAsDateTime('SheduledEnd$DATE'))+Chr(10)+Chr(13)+
                         //'Skutečné datum vyřešení: '+FormatDateTime('d.m.yyyy',self.GetFieldValueAsDateTime('RealStart$DATE'))+Chr(10)+Chr(13)+
                         'Popis reklamace: '+Chr(10)+Chr(13)+self.GetFieldValueAsString('Description')+Chr(10)+Chr(13)+Chr(10)+Chr(13)+Chr(10)+Chr(13)+'Vyjádření: '+Chr(10)+Chr(13)+self.GetFieldValueAsString('Answer'),
                         'Přílohy',self.GetFieldValueAsString('Firm_ID'),self.GetFieldValueAsString('Division_ID'),self.GetFieldValueAsString('BusOrder_ID') );

  end;
  end;
end;
}

{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
OS: TNxCustomObjectSpace;
begin
  if AFieldCode=self.getfieldcode('ActivityType_id') then begin
     if self.GetFieldValueAsString('ActivityType_id')='1100000101' then begin
         OS:=self.ObjectSpace;
         if (self.GetFieldValueAsString('X_reklamaciprijal')='') then self.SetFieldValueAsString('X_reklamaciprijal', NxTrim(scrUserName(OS,'ID',NxGetActualUserID(OS)),'"'));

     end;

  end;
end;

function scrUserNAme(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT Name FROM SecurityUsers WHERE %s like ''%s'' and locked=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

begin
end.