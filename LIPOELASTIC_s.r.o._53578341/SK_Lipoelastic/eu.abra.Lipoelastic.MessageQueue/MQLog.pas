const
  cMQ_LOG_FIELD = 'X_MQ_Log';
  cMQ_LOG_LEVEL_INFO = 'INFO';
  cMQ_LOG_LEVEL_WARNING = 'WARNING';
  cMQ_LOG_LEVEL_ERROR = 'ERROR';


function MQ_LogValueToSingleLine(AValue: String): String;
begin
  Result := Trim(AValue);
  Result := StringReplace(Result, #13#10, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #13, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #10, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, '|', '/', [rfReplaceAll]);
end;


function MQ_CreateLogEntry(ALevel: String; AProcess: String; AStep: String;
  AMessage: String; ADetail: String; AHTTPStatus: String = ''): String;
begin
  Result :=
    FormatDateTime('yyyy-mm-dd hh:nn:ss', Now) + ' | ' +
    UpperCase(MQ_LogValueToSingleLine(ALevel)) + ' | ' +
    UpperCase(MQ_LogValueToSingleLine(AProcess)) + ' | ' +
    UpperCase(MQ_LogValueToSingleLine(AStep));

  if not NxIsBlank(ADetail) then
    Result := Result + ' | ' + MQ_LogValueToSingleLine(AMessage);
  if not NxIsBlank(AHTTPStatus) then
    Result := Result + ' | ' + MQ_LogValueToSingleLine(AHTTPStatus);
  if NxIsBlank(ADetail) then
    Result := Result + ' | ' + MQ_LogValueToSingleLine(AMessage)
  else
    Result := Result + ' | ' + MQ_LogValueToSingleLine(ADetail);
end;


function MQ_AppendLog(AObject: TNxCustomBusinessObject; ALevel: String; AProcess: String; AStep: String;
  AMessage: String; ADetail: String; AHTTPStatus: String = ''): Boolean;
var
  mEntry: String;
  mLog: String;
begin
  Result := False;
  if not Assigned(AObject) then
    Exit;

  try
    mEntry := MQ_CreateLogEntry(ALevel, AProcess, AStep, AMessage, ADetail, AHTTPStatus);
    mLog := AObject.GetFieldValueAsString(cMQ_LOG_FIELD);

    if not NxIsBlank(mLog) then
      mLog := mLog + NxCrLf;

    AObject.SetFieldValueAsString(cMQ_LOG_FIELD, mLog + mEntry);
    Result := True;
  except
    Result := False;
  end;
end;


function MQ_SaveTechnicalLog(AContext: TNxContext; AStep: String; ADocType: String; ADocumentID: String; AEndpoint: String;
  ARequest: String; AResult: String; AError: String; ADateTime: TDateTime): Boolean;
var
  mLogJSON: TJSONSuperObject;
begin
  Result := False;
  mLogJSON := nil;

  try
    mLogJSON := TJSONSuperObject.Create;
    mLogJSON.S['step'] := AStep;
    mLogJSON.S['documentId'] := ADocumentID;
    mLogJSON.S['docType'] := ADocType;
    mLogJSON.S['endpoint'] := AEndpoint;
    mLogJSON.DT8601['timeStamp'] := ADateTime;
    mLogJSON.S['request'] := ARequest;
    mLogJSON.S['result'] := AResult;
    mLogJSON.S['error'] := AError;

    CFxLog.SaveLog(AContext, 'MQ_Log', AStep, mLogJSON.AsString, ltScripting, ADateTime);
    Result := True;
  except
    Result := False;
  end;

  mLogJSON.Free;
end;


begin
end.
