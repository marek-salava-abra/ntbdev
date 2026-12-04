procedure InitSite_Hook(Self: TSiteForm);
var
 mAlist:TActionList;
 mAction: TBasicAction;
 i:integer;
begin
  mAList := Self.GetMainActionList;

  for i := 0 to mAList.ActionCount-1 do begin
    mAction := mAList.Actions[i];
    //NxShowSimpleMessage(mAction.Name,nil);

    if mAction.Name='actSCM' then begin
      TMultiAction(mAction).Visible:=false;
    end;
    if mAction.Name='actActivity' then begin
      TMultiAction(mAction).Visible:=false;
    end;
    if mAction.Name='actWDRHelpers' then begin
      TMultiAction(mAction).Visible:=false;
    end;
    if mAction.Name='actDocumentsViewerList' then begin
      TMultiAction(mAction).Visible:=false;
    end;
    if mAction.Name='actPaymentReminder' then begin
      TMultiAction(mAction).Visible:=false;
    end;
    if mAction.Name='actPayReminderSetExclusion' then begin
      TMultiAction(mAction).Visible:=false;
    end;
    if mAction.Name='actEInvoice' then begin
      TBasicAction(mAction).Visible:=false;
    end;
  end;


end;

begin
end.