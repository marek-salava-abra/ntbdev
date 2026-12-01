
uses '.ReceiptCard';


procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'ProcessRecord';
  mAction.Caption := '## Zpracovat záznam ##';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ProcessRecord;
end;


procedure ProcessRecord(Sender: TComponent);
var
  mSite: TSiteForm;
  mOS: TNxCustomObjectSpace;
  mMessageQueueBO: TNxCustomBusinessObject;
  mResult: String;
begin
  mSite := Sender.Site;
  mOS := mSite.BaseObjectSpace;
  mMessageQueueBO := nil;
  mResult := '';
  try
    mMessageQueueBO := TBusRollSiteForm(mSite).CurrentObject;
    if not Assigned(mMessageQueueBO) then exit;

    case mMessageQueueBO.GetFieldValueAsString('X_MQ_DocumentType') of    
      cMQ_RC_DocumentType: Process_ReceiptCard_Message(mOS, mMessageQueueBO);
      else
        RaiseException('Nepodporovany typ dokumentu: ' + mMessageQueueBO.GetFieldValueAsString('X_MQ_DocumentType'));
    end;

    
    mResult :=
      'code=' + mMessageQueueBO.GetFieldValueAsString('Code') + NxCrLf +
      'document_type=' + mMessageQueueBO.GetFieldValueAsString('X_MQ_DocumentType') + NxCrLf +
      'state=' + IntToStr(mMessageQueueBO.GetFieldValueAsInteger('X_MQ_State')) + NxCrLf +
      'result=' + mMessageQueueBO.GetFieldValueAsString('X_MQ_ResultMessage');
  finally
    mMessageQueueBO.Free;
  end;

  TBusRollSiteForm(mSite).RefreshData;
  NxShowEditorSite(mSite.SiteContext, mResult, False);
end;


begin
end.
