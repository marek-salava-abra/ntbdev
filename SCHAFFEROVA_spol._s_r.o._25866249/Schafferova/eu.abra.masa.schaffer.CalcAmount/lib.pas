//hodnota z FV mínus DV    firma libento pro ibexpert a rychlost nápočtu Obchodní případ vidět částku za celou firmu pouze pro svůj op sebe

procedure CountAmount(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mFirmList,mLogs:tstringlist;
 i:integer;
 mAmountOP, mAmountOPLastYear, mAmount, mAmountLastYear:Extended;
 mActualPeriod_ID, mLastPeriod_ID, mActualFirm_ID:string;
 mBO:TNxCustomBusinessObject;
begin
  mActualPeriod_ID:=OS.SQLSelectFirstAsString('Select id from periods where code='+QuotedStr(IntToStr(trunc(NxExtractYear(date)))),'');
  mLastPeriod_ID:=OS.SQLSelectFirstAsString('Select id from periods where code='+QuotedStr(IntToStr(trunc(NxExtractYear(NxIncYear(date,-1))))),'');
  mFirmList:=TStringList.Create;
  mLogs:=TStringList.Create;
  {OS.SQLSelect('select distinct firm_id from issuedinvoices where period_id in ('+QuotedStr(mActualPeriod_ID)+','+QuotedStr(mLastPeriod_ID)+') '+
               'union all '+
               'select distinct firm_id from issuedCreditNotes where period_id in ('+QuotedStr(mActualPeriod_ID)+','+QuotedStr(mLastPeriod_ID)+') ',mFirmList); }
  OS.SQLSelect('select distinct firm_id from issuedinvoices '+
               'union all '+
               'select distinct firm_id from issuedCreditNotes ',mFirmList);
  for i:=0 to mFirmList.count-1 do begin
    mActualFirm_ID:=OS.SQLSelectFirstAsString('select f.id from firms f WHERE F.ID='+QuotedStr(mFirmList.strings[i])+' and F.Firm_ID is null','');
    if NxIsEmptyOID(mActualFirm_ID) then mActualFirm_ID:=OS.SQLSelectFirstAsString('select f.Firm_id from firms f WHERE F.ID='+QuotedStr(mFirmList.strings[i]),'');

    mBO:=OS.CreateObject(Class_Firm);
    mBO.load(mActualFirm_ID,nil);
    if not(mActualFirm_ID=mFirmList.Strings[i]) then mLogs.add('actual '+mActualFirm_ID+' list '+mFirmList.strings[i]+'   '+mbo.DisplayName);
      mAmountOP:=0;
      mAmountOPLastYear:=0;
      mAmount:=OS.SQLSelectFirstAsExtended('SELECT sum(A.localamountwithoutvat) FROM IssuedInvoices A '+
                                           ' JOIN Firms F ON F.ID=A.Firm_ID '+
                                           ' WHERE (F.ID='+QuotedStr(mActualFirm_ID)+' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+
                                           QuotedStr(mActualFirm_ID)+'))) and a.period_id='+QuotedStr(mActualPeriod_ID),0) -
               OS.SQLSelectFirstAsExtended('SELECT sum(A.localamountwithoutvat) FROM IssuedCreditNotes A '+
                                           ' JOIN Firms F ON F.ID=A.Firm_ID '+
                                           ' WHERE (F.ID='+QuotedStr(mActualFirm_ID)+' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+
                                           QuotedStr(mActualFirm_ID)+'))) and a.period_id='+QuotedStr(mActualPeriod_ID),0);
      mAmountLastYear:=OS.SQLSelectFirstAsExtended('SELECT sum(A.localamountwithoutvat) FROM IssuedInvoices A '+
                                           ' JOIN Firms F ON F.ID=A.Firm_ID '+
                                           ' WHERE (F.ID='+QuotedStr(mActualFirm_ID)+' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+
                                           QuotedStr(mActualFirm_ID)+'))) and a.period_id='+QuotedStr(mLastPeriod_ID),0) -
               OS.SQLSelectFirstAsExtended('SELECT sum(A.localamountwithoutvat) FROM IssuedCreditNotes A '+
                                           ' JOIN Firms F ON F.ID=A.Firm_ID '+
                                           ' WHERE (F.ID='+QuotedStr(mActualFirm_ID)+' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+
                                           QuotedStr(mActualFirm_ID)+'))) and a.period_id='+QuotedStr(mLastPeriod_ID),0);
      if not(NxIsEmptyOID(mBO.GetFieldValueAsString('X_BusTransaction_ID'))) then begin
          mAmountOP:=OS.SQLSelectFirstAsExtended('SELECT sum(A2.localtamountwithoutvat) FROM IssuedInvoices A join issuedinvoices2 A2 on A2.parent_id=A.ID'+
                                               ' JOIN Firms F ON F.ID=A.Firm_ID '+
                                               ' WHERE (F.ID='+QuotedStr(mActualFirm_ID)+' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+
                                               QuotedStr(mActualFirm_ID)+'))) and a.period_id='+QuotedStr(mActualPeriod_ID)+
                                               ' and A2.BusTransaction_ID='+QuotedStr(mBO.GetFieldValueAsString('X_BusTransaction_ID')),0) -
                   OS.SQLSelectFirstAsExtended('SELECT sum(A2.localtamountwithoutvat) FROM IssuedCreditNotes A join IssuedCreditNotes2 A2 on A2.parent_id=A.ID'+
                                               ' JOIN Firms F ON F.ID=A.Firm_ID '+
                                               ' WHERE (F.ID='+QuotedStr(mActualFirm_ID)+' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+
                                               QuotedStr(mActualFirm_ID)+'))) and a.period_id='+QuotedStr(mActualPeriod_ID)+
                                               ' and A2.BusTransaction_ID='+QuotedStr(mBO.GetFieldValueAsString('X_BusTransaction_ID')),0);
          mAmountOPLastYear:=OS.SQLSelectFirstAsExtended('SELECT sum(A2.localtamountwithoutvat) FROM IssuedInvoices A join issuedinvoices2 A2 on A2.parent_id=A.ID'+
                                               ' JOIN Firms F ON F.ID=A.Firm_ID '+
                                               ' WHERE (F.ID='+QuotedStr(mActualFirm_ID)+' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+
                                               QuotedStr(mActualFirm_ID)+'))) and a.period_id='+QuotedStr(mLastPeriod_ID)+
                                               ' and A2.BusTransaction_ID='+QuotedStr(mBO.GetFieldValueAsString('X_BusTransaction_ID')),0) -
                   OS.SQLSelectFirstAsExtended('SELECT sum(A2.localtamountwithoutvat) FROM IssuedCreditNotes A join IssuedCreditNotes2 A2 on A2.parent_id=A.ID'+
                                               ' JOIN Firms F ON F.ID=A.Firm_ID '+
                                               ' WHERE (F.ID='+QuotedStr(mActualFirm_ID)+' OR ((F.Firm_ID IS NOT NULL) AND (F.Firm_ID='+
                                               QuotedStr(mActualFirm_ID)+'))) and a.period_id='+QuotedStr(mLastPeriod_ID)+
                                               ' and A2.BusTransaction_ID='+QuotedStr(mBO.GetFieldValueAsString('X_BusTransaction_ID')),0);
      end;
    mBO.SetFieldValueAsFloat('X_TurnOverActualYear',mAmount);
    mBO.SetFieldValueAsFloat('X_TurnOverActualYearForBusTran',mAmountOP);
    mBO.SetFieldValueAsFloat('X_TurnOverPastYearForBusTran',mAmountOPLastYear);
    mBO.SetFieldValueAsFloat('X_TurnOverPastYear',mAmountLastYear);
    try
     mbo.save;
    except
     mLogs.add(mbo.DisplayName+#13#10+ExceptionMessage);
    end;
    mBO.free;
  end;
  Success := True;
  LogInfoStr :='Aktuální období: '+mActualPeriod_ID+#13#10+
               'Minulé období: '+mLastPeriod_ID+#13#10+
               'Počet firem '+IntToStr(mFirmList.Count)+#13#10+
               'rozdilné firmy '+#13#10+
               mLogs.text;
end;

begin
end.