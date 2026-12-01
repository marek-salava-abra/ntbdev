uses '.const', '.API';

{
Vyvoláva sa po uložení vlastných dát objektu do databázy.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mReceivedOrder_ID:string;
 mDocPost, mDocResult:TJSONSuperObject;
begin
  if (osNew in self.state) and (self.GetFieldValueAsString('DocQueue_ID')=cMQ_BOD_DocQueue_ID_SDDS) then begin
    mReceivedOrder_ID:=self.ObjectSpace.SQLSelectFirstAsString('select max(sd2.provide_id) from storedocuments2 sd2 where sd2.parent_id='+QuotedStr(self.OID),'');
    if not(NxIsEmptyOID(mReceivedOrder_ID)) then begin
     mDocPost:=TJSONSuperObject.Create;
     mDocPost.S['event_type']:='delivery_note.created';
     mDocPost.S['source_instance']:=AnsiLeftStr(NxCreateContext_1(Self).GetCompanyCache.VATIdentNumber,2);
     mDocPost.S['doc_id']:=self.OID;
     mDocPost.S['order_doc_id']:=mReceivedOrder_ID;
     mDocResult:=HUB_API_POST(self.ObjectSpace, mDocPost);
     CFxLog.SaveLog(NxCreateContext(self.ObjectSpace),'LA','Save '+self.DisplayName,mDocPost.AsString+NxCrlf+Nxcrlf+mDocResult.AsString,ltScripting,Now);
    end;
  end;
end;
begin
end.