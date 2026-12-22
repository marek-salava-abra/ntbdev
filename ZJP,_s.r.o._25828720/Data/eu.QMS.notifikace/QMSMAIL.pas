procedure QMSNOTIFY (OS: TNxCustomObjectSpace;
  var Success: Boolean; var LogInfoStr: String);
var
  mCount: Integer;
begin
  mCount := OS.SQLSelectFirstAsInteger(
    'SELECT COUNT(*) ' +
    'FROM DOCCONFIRMATIONS2 R ' +
    'INNER JOIN DOCCONFIRMATIONS H ON H.ID = R.PARENT_ID ' +
    'INNER JOIN DOCUMENTS D ON D.ID = H.DOCUMENT_ID ' +
    'INNER JOIN DOCQUEUES Q ON Q.ID = D.DOCQUEUE_ID ' +
    'WHERE Q.CODE = ''DO-QMS'' ' +
    'AND H.CONFIRMATIONSTATE = 0 ' +
    'AND R.CONFIRMATIONSTATE = 0 ' +
    'AND R.CONFIRMATIONROUND = H.ACTUALCONFIRMATIONROUND'
  );

  Success := True;

  if mCount > 0 then
    LogInfoStr := 'QMS: Ke schvaleni ceka dokumentu: ' + IntToStr(mCount)
  else
    LogInfoStr := 'QMS: Zadny dokument neceka na schvaleni.';
end;

begin
end.