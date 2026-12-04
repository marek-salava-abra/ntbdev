uses '.const', '.fce';

procedure CheckPayment (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mList:TStringList;
 mBool, mNotOnStore,mZapornaMarze:Boolean;
 mOrderBO, mRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 i,j:integer;
 mAvailableQuantity, mOrderedQuantity:Extended;
 mMessage:String;
begin
  mList:=TStringList.Create;
  os.SQLSelect(format('SELECT a.receivedorder_id FROM IssuedDInvoices A '+
                      'left join receivedorders ro on ro.id=a.receivedorder_id '+
                      'WHERE (A.Amount  <= A.PaidAmount) '+
                      'AND (EXISTS (SELECT 1 FROM PaymentsForDocument_VIEW PFD   WHERE (PFD.DocDate$DATE >= %s) and (PFD.DocDate$DATE < %s) '+
                      'and PFD.PDocumentType = '+QuotedStr('10')+' and PFD.PDocument_ID = A.ID)) and ((ro.pmstate_id='+QuotedStr(cControlPMState_ID)+') or (ro.pmstate_id='+QuotedStr(cControlPMState2_ID)+'))'+
                      ' and ro.docqueue_id='+Quotedstr(cDocQueue_ID),[IntToStr(Trunc(date-7)), IntToStr(trunc(date+1))]),mList);
  if mList.count>0 then begin
   mMessage:='';
   for i:=0 to mlist.count-1 do begin
    mOrderBO:=OS.CreateObject(Class_ReceivedOrder);
    mOrderBO.Load(mlist.Strings[i],nil);
    mNotOnStore:=False;
    mRows:=mOrderBO.GetLoadedCollectionMonikerForFieldCode(mOrderBO.GetFieldCode('Rows'));
        for j:=0 to mrows.Count-1 do begin
          mRowBO:=mRows.BusinessObject[j];
          if mRowBO.GetFieldValueAsInteger('RowType')=3 then begin
           if not(mNotOnStore) then begin
            mAvailableQuantity:=GetAvailableQuantity(OS,mRowBO.GetFieldValueAsString('Store_ID'), mRowBO.GetFieldValueAsString('StoreCard_ID'));
            mOrderedQuantity:=GetOrderedQuantity(OS,mRowBO.GetFieldValueAsString('StoreCard_ID'), mRowBO.OID,mRowBO.GetFieldValueAsString('Store_ID'), mOrderBO.GetFieldValueAsDateTime('CreatedAt$DATE'));
            if (mAvailableQuantity-mOrderedQuantity-mRowBO.GetFieldValueAsFloat('Quantity'))<0 then mNotOnStore:=True;
           end;
          end;
        end;
    if mNotOnStore then mOrderBO.SetFieldValueAsString('PMState_ID','1020000101') else
     mOrderBO.SetFieldValueAsString('PMState_ID','2000000101');
    mOrderBO.Save;
    mMessage:=mMessage+#13#10+mOrderBO.DisplayName+'   cílový stav: '+mOrderBO.GetFieldValueAsString('PMState_ID.Code')+' ('+mOrderBO.GetFieldValueAsString('PMState_ID')+')';
  end;
 end;
 Success := True;
 LogInfoStr := ''+mMessage;
end;

begin
end.