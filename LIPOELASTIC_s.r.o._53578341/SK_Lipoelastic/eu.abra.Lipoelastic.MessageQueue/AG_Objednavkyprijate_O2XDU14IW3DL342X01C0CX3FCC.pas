uses '.IssuedOrders', '.const';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actCreateDropshippingIssuedOrders';
  mAction.Caption := '## Dropshipping ##';
  mAction.Hint := 'Vytvoří samostatnou objednávku vydanou pro každý vybraný doklad';
  mAction.Category := 'tabList';
  mAction.OnExecute := @CreateDropshippingIssuedOrders;
end;

procedure _CanEdit_Hook(Self: TDynSiteForm; var ACanEdit: Boolean);
var
 mIO_ID:string;
begin
  if TDynSiteForm(Self).CurrentObject.GetFieldValueAsString('DocQueue_ID') = cMQ_RO_DocQueue_ID_OPDS then begin
    mIO_ID:=TDynSiteForm(Self).CurrentObject.ObjectSpace.SQLSelectFirstAsString('select TargetHeader_ID from ReceivedOrdersToIssuedOrders where SourceHeader_ID='+QuotedStr(TDynSiteForm(Self).CurrentObject.OID),'');
    if not(NxIsEmptyOID(mIO_ID)) then begin
     NxShowSimpleMessage('Doklad nelze opravovat, již má existující objednávku vydanou', self);
     ACanEdit:=False;
    end;
  end;
end;

procedure CreateDropshippingIssuedOrders(Sender: TComponent);
var
  mSite: TSiteForm;
  mReceivedOrderIDs: TStringList;
  mSuccess: Boolean;
  mLogInfoStr: String;
  mOS: tnxcustomobjectspace;
begin
  mSite := TComponent(Sender).DynSite;
  mOS := TDynSiteForm(mSite).BaseObjectSpace;
  mReceivedOrderIDs := TStringList.Create;
  try
    TDynSiteForm(mSite).List.GetSelectedId(mReceivedOrderIDs);
    if mReceivedOrderIDs.Count = 0 then begin
      NxShowSimpleMessage('Vyberte alespoň jednu objednávku přijatou.', mSite);
      Exit;
    end;

    mSuccess := True;
    mLogInfoStr := '';
    Process_ReceivedOrdersToIssuedOrders_DropShipping(mOS, mReceivedOrderIDs, mSuccess, mLogInfoStr);

    if mSuccess then
      NxShowSimpleMessage('Bylo vytvořeno objednávek vydaných: ' + IntToStr(mReceivedOrderIDs.Count), mSite)
    else
      NxShowSimpleMessage('Zpracování bylo dokončeno s chybami:' + NxCrLf + mLogInfoStr, mSite);
  finally
    mReceivedOrderIDs.Free;
  end;
end;

begin
end.
