uses '.const', '.API';

{
Vyvoláva sa po uložení vlastných dát objektu do databázy.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
  mReceivedOrder_IDs: TStringList;
  mReceivedOrder: TNxCustomBusinessObject;
  mDocPost, mDocResult: TJSONSuperObject;
  mState: String;
  i: Integer;
begin
  if not (osNew in Self.State) then
    Exit;
  if Self.GetFieldValueAsString('DocQueue_ID') <> cMQ_II_DocQueue_ID_SFDS then
    Exit;

  mReceivedOrder_IDs := TStringList.Create;
  mReceivedOrder := nil;
  try
    Self.ObjectSpace.SQLSelect(
      'SELECT DISTINCT RO.ID FROM IssuedInvoices2 II2' +
      ' JOIN StoreDocuments2 SD2 ON SD2.ID = II2.ProvideRow_ID' +
      ' JOIN ReceivedOrders RO ON RO.ID = SD2.Provide_ID' +
      ' WHERE II2.Parent_ID = ' + QuotedStr(Self.OID) +
      ' AND RO.DocQueue_ID = ' + QuotedStr(cMQ_RO_DocQueue_ID_OPDS),
      mReceivedOrder_IDs);

    mReceivedOrder := Self.ObjectSpace.CreateObject(Class_ReceivedOrder);
    for i := 0 to mReceivedOrder_IDs.Count - 1 do begin
      mReceivedOrder.Load(mReceivedOrder_IDs.Strings[i], nil);
      mState := mReceivedOrder.GetFieldValueAsString('PMState_ID');
      if (mState <> cMQ_RO_PMState_ID_STORNOVANA) and
         (mState <> cMQ_RO_PMState_ID_VYFAKTUROVANA) then
        mReceivedOrder.PMChangeState(cMQ_RO_PMState_ID_VYFAKTUROVANA);

      mDocPost := TJSONSuperObject.Create;
      mDocResult := nil;
      try
        mDocPost.S['event_type'] := 'issued_invoice.created';
        mDocPost.S['source_instance'] := AnsiLeftStr(NxCreateContext_1(Self).GetCompanyCache.VATIdentNumber, 2);
        mDocPost.S['doc_id'] := Self.OID;
        mDocPost.S['order_doc_id'] := mReceivedOrder.OID;
        mDocResult := HUB_API_POST(Self.ObjectSpace, mDocPost);
        CFxLog.SaveLog(NxCreateContext(Self.ObjectSpace), 'LA', 'Save ' + Self.DisplayName,
          mDocPost.AsString + NxCrLf + NxCrLf + mDocResult.AsString, ltScripting, Now);
      finally
        mDocResult.Free;
        mDocPost.Free;
      end;
    end;
  finally
    mReceivedOrder.Free;
    mReceivedOrder_IDs.Free;
  end;
end;

begin
end.
