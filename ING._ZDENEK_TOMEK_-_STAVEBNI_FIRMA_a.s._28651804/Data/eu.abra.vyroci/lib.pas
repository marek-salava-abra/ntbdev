uses 'eu.tomek.commons.mail';

procedure CheckWorkingRelation (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 i:integer;
 mWLBO:TNxCustomBusinessObject;
 mMessage:String;
begin
  mMessage:='';
  mList:=TStringList.Create;
  os.SQLSelect('Select e.id from Employees e left join workingrelations w on w.employee_id=e.id where w.dateofend$date=0', mList);
  for i:=0 to mlist.Count-1 do begin
    mWLBO:=OS.CreateObject(Class_Employee);
    mWLBO.Load(mList.strings[i],nil);
    if SameDay(mWLBO.GetFieldValueAsDateTime('FirstAccessToCompany'),Date+5) then mMessage:=mMessage+mWLBO.GetFieldValueAsString('Person_ID.FullName')+' '+IntToStr(NxGetYear(date+5)-NxGetYear(mWLBO.GetFieldValueAsDateTime('FirstAccessToCompany'))) +' let <br>';
    mWLBO.free;
  end;
  Success := True;
  if not(NxIsBlank(mMessage)) then begin
   mMessage:= 'Dne '+FormatDateTime('d.m.yyyy',date+5)+' oslaví pracovní výročí tito lidé: <br>'+mMessage;
   SendInternalMail(OS,'lreich@zdenektomek.cz','','',
                        'Pracovní výročí pro den '+FormatDateTime('d.m.yyyy',date+5),mMessage,'',
                        '','4000000101','',1);
   SendInternalMail(OS,'jtomek@zdenektomek.cz','','',
                        'Pracovní výročí pro den '+FormatDateTime('d.m.yyyy',date+5),mMessage,'',
                        '','4000000101','',1);
   SendInternalMail(OS,'ztomek@zdenektomek.cz','','',
                        'Pracovní výročí pro den '+FormatDateTime('d.m.yyyy',date+5),mMessage,'',
                        '','4000000101','',1);
   SendInternalMail(OS,'kamenictvi@zdenektomek.cz','','',
                        'Pracovní výročí pro den '+FormatDateTime('d.m.yyyy',date+5),mMessage,'',
                        '','4000000101','',1);
   SendInternalMail(OS,'vprazak@zdenektomek.cz','','',
                        'Pracovní výročí pro den '+FormatDateTime('d.m.yyyy',date+5),mMessage,'',
                        '','4000000101','',1);
   SendInternalMail(OS,'vpetr@zdenektomek.cz','','',
                        'Pracovní výročí pro den '+FormatDateTime('d.m.yyyy',date+5),mMessage,'',
                        '','4000000101','',1);
   SendInternalMail(OS,'firma@zdenektomek.cz','','',
                        'Pracovní výročí pro den '+FormatDateTime('d.m.yyyy',date+5),mMessage,'',
                        '','4000000101','',1);
   SendInternalMail(OS,'jkolda@zdenektomek.cz','','',
                        'Pracovní výročí pro den '+FormatDateTime('d.m.yyyy',date+5),mMessage,'',
                        '','4000000101','',1);
   SendInternalMail(OS,'zprazakova@zdenektomek.cz','','',
                        'Pracovní výročí pro den '+FormatDateTime('d.m.yyyy',date+5),mMessage,'',
                        '','4000000101','',1);
  end;
  LogInfoStr := mMessage;
end;


{GetYears}

function GetYears(AReportHelper:TNxQRScriptHelper;DateFrom:Extended;DateTo:Extended):Integer;
begin
 Result:=0;
 if DateFrom>0 then Result:=NxGetYear(DateTo+5)-NxGetYear(DateFrom);
end;

procedure CheckPersonBirthday (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 i:integer;
 mPersonBO:TNxCustomBusinessObject;
 mMessage:String;
begin
  mMessage:='';
  mList:=TStringList.Create;
  os.SQLSelect('Select e.Person_ID from Employees e left join workingrelations w on w.employee_id=e.id where w.dateofend$date=0', mList);
  for i:=0 to mlist.Count-1 do begin
    mPersonBO:=OS.CreateObject(Class_Person);
    mPersonBO.Load(mList.strings[i],nil);
    if SameDay(mPersonBO.GetFieldValueAsDateTime('DateOfBirth$DATE'),Date+5) then mMessage:=mMessage+mPersonBO.DisplayName+' '+IntToStr(NxGetYear(date+5)-NxGetYear(mPersonBO.GetFieldValueAsDateTime('DateOfBirth$DATE'))) +' let <br>';
    mPersonBO.free;
  end;
  Success := True;
  if not(NxIsBlank(mMessage)) then begin
   mMessage:= 'Dne '+FormatDateTime('d.m.yyyy',date+5)+' oslaví narozeniny tito lidé: <br>'+mMessage;
   SendInternalMail(OS,'lreich@zdenektomek.cz','','',
                        'Narozeniny pro den '+FormatDateTime('d.m.yyyy',date+5),mMessage,'',
                        '','4000000101','',1);
   SendInternalMail(OS,'jtomek@zdenektomek.cz','','',
                        'Narozeniny pro den '+FormatDateTime('d.m.yyyy',date+5),mMessage,'',
                        '','4000000101','',1);
   SendInternalMail(OS,'ztomek@zdenektomek.cz','','',
                        'Narozeniny pro den '+FormatDateTime('d.m.yyyy',date+5),mMessage,'',
                        '','4000000101','',1);
   SendInternalMail(OS,'vprazak@zdenektomek.cz','','',
                        'Narozeniny pro den '+FormatDateTime('d.m.yyyy',date+5),mMessage,'',
                        '','4000000101','',1);
   SendInternalMail(OS,'ifilipova@zdenektomek.cz','','',
                        'Narozeniny pro den '+FormatDateTime('d.m.yyyy',date+5),mMessage,'',
                        '','4000000101','',1);
   SendInternalMail(OS,'zprazakova@zdenektomek.cz','','',
                        'Narozeniny pro den '+FormatDateTime('d.m.yyyy',date+5),mMessage,'',
                        '','4000000101','',1);
   SendInternalMail(OS,'jadamec@zdenektomek.cz','','',
                        'Narozeniny pro den '+FormatDateTime('d.m.yyyy',date+5),mMessage,'',
                        '','4000000101','',1);
   SendInternalMail(OS,'vpetr@zdenektomek.cz','','',
                        'Narozeniny pro den '+FormatDateTime('d.m.yyyy',date+5),mMessage,'',
                        '','4000000101','',1);
   SendInternalMail(OS,'firma@zdenektomek.cz','','',
                        'Narozeniny pro den '+FormatDateTime('d.m.yyyy',date+5),mMessage,'',
                        '','4000000101','',1);
   SendInternalMail(OS,'jkolda@zdenektomek.cz','','',
                        'Narozeniny pro den '+FormatDateTime('d.m.yyyy',date+5),mMessage,'',
                        '','4000000101','',1);
  end;
  LogInfoStr := mMessage;
end;


function SameDay(Date1, Date2 : TDateTime) : Boolean;
var
  Y1, M1, D1, Y2, M2, D2 : Word;
begin
  DecodeDate(Date1, Y1, M1, D1);
  DecodeDate(Date2, Y2, M2, D2);
  Result := (M1=M2) and (D1=D2);
end;

begin
end.