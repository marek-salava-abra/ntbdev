procedure SetNonPayer(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mFirmList, mLogs:TStringList;
 i:integer;
 mBO:TNxCustomBusinessObject;
begin
  mLogs:=TStringList.Create;
  mFirmList:=TStringList.Create;
  mLogs.Add(' ');
  mLogs.Add('____________________________________________');
  mLogs.Add(DateTimeToStr(Now)+' začátek neplatiči');
  OS.SQLSelect('Select id from firms where ((X_Non_Payer=''A'') or (X_LongTerm_Non_Payer=''A''))  and hidden=''N'' ',mFirmList);
  if mFirmList.count>0 then begin
    mLogs.Add('____________________________________________');
    mLogs.Add(DateTimeToStr(Now)+' vyčistím '+IntToStr(mFirmList.count)+' neplatičů');
    for i:=0 to mFirmList.count-1 do begin
      mBO:=OS.CreateObject(Class_Firm);
      mBO.load(mFirmList.strings[i],nil);
      mBO.SetFieldValueAsBoolean('X_Non_Payer',false);
      mBO.SetFieldValueAsBoolean('X_LongTerm_Non_Payer',false);
      mBO.save;
      mBO.Free;
    end;
    mLogs.Add(DateTimeToStr(Now)+' vyčištěno');
    mLogs.Add('____________________________________________');
    mFirmList.clear;
  end;
  OS.SQLSelect('SELECT distinct(a.firm_ID) FROM IssuedInvoices A join firms f on f.id=a.firm_id WHERE (A.DOCQUEUE_ID IN (''G400000102'',''H400000102'',''BF90000101'')) '+
               'AND ((A.DueDate$DATE < current_date - cast(''31.12.1899'' as date) + 1 - 30) and (A.DueDate$DATE >= current_date - cast(''31.12.1899'' as date) + 1 - 730)) AND '+
               '(((((A.Amount>=0) and ((A.PaidAmount<=0) and ((A.Amount + A.PaidCreditAmount - A.PaidAmount - A.CreditAmount) > 0))) '+
               'or ((A.Amount <0) and ((A.PaidAmount>=0) and ((A.Amount + A.PaidCreditAmount - A.PaidAmount - A.CreditAmount) < 0)))) '+
               'OR  ( ((A.Amount>=0) and ((A.PaidAmount >0) and ((A.Amount + A.PaidCreditAmount - A.PaidAmount - A.CreditAmount) > 0))) '+
               'or ((A.Amount <0) and ((A.PaidAmount <0) and ((A.Amount + A.PaidCreditAmount - A.PaidAmount - A.CreditAmount) < 0)))))) order by f.name', mFirmList);
  if mFirmList.count>0 then begin
    mLogs.Add(DateTimeToStr(Now)+' Nastavím '+IntToStr(mFirmList.count)+' krátkodobých neplatičů');
    mLogs.Add('____________________________________________');
    for i:=0 to mFirmList.count-1 do begin
      mBO:=OS.CreateObject(Class_Firm);
      mBO.load(mFirmList.strings[i],nil);
      mBO.SetFieldValueAsBoolean('X_Non_Payer',True);
      mBO.save;
      mLogs.Add(DateTimeToStr(Now)+' '+mBo.GetFieldValueAsString('Name'));
      mBO.Free;
    end;
    mLogs.Add('____________________________________________');
    mLogs.Add(DateTimeToStr(Now)+' Nastaveno');
    mFirmList.clear;
  end;
  OS.SQLSelect('SELECT distinct(a.firm_ID) FROM IssuedInvoices A join firms f on f.id=a.firm_id WHERE (A.DOCQUEUE_ID IN (''G400000102'',''H400000102'',''BF90000101'')) '+
               'AND ((A.DueDate$DATE < current_date - cast(''31.12.1899'' as date) + 1 - 730)) AND '+
               '(((((A.Amount>=0) and ((A.PaidAmount<=0) and ((A.Amount + A.PaidCreditAmount - A.PaidAmount - A.CreditAmount) > 0))) '+
               'or ((A.Amount <0) and ((A.PaidAmount>=0) and ((A.Amount + A.PaidCreditAmount - A.PaidAmount - A.CreditAmount) < 0)))) '+
               'OR  ( ((A.Amount>=0) and ((A.PaidAmount >0) and ((A.Amount + A.PaidCreditAmount - A.PaidAmount - A.CreditAmount) > 0))) '+
               'or ((A.Amount <0) and ((A.PaidAmount <0) and ((A.Amount + A.PaidCreditAmount - A.PaidAmount - A.CreditAmount) < 0)))))) order by f.name', mFirmList);
  if mFirmList.count>0 then begin
    mLogs.Add(DateTimeToStr(Now)+' Nastavím '+IntToStr(mFirmList.count)+' dlouhodobých neplatičů');
    mLogs.Add('____________________________________________');
    for i:=0 to mFirmList.count-1 do begin
      mBO:=OS.CreateObject(Class_Firm);
      mBO.load(mFirmList.strings[i],nil);
      mBO.SetFieldValueAsBoolean('X_LongTerm_Non_Payer',True);
      mBO.save;
      mLogs.Add(DateTimeToStr(Now)+' '+mBo.GetFieldValueAsString('Name'));
      mBO.Free;
    end;
    mLogs.Add('____________________________________________');
    mLogs.Add(DateTimeToStr(Now)+' Nastaveno');
    mFirmList.clear;
  end;
  Success := True;
  LogInfoStr := ''+mLogs.text;
end;

begin
end.