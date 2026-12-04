{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mBO:TNxCustomBusinessObject;
 mList:TStringList;
 mInvoiceName, mTempstring:string;
 mDQCode, mPcode, mOrdnumber:string;
begin
  if self.GetFieldValueAsInteger('SentState')=2 then begin
    if NxSearch(self.GetFieldValueAsString('Subject'), 'Faktura vydaná',[srAll],0)>0 then begin

      mInvoiceName:=Copy(self.GetFieldValueAsString('Subject'),38,20);
      mDQCode:=NxTrapStr(mInvoiceName,'-');
      mOrdnumber:=NxTrapstr(mInvoiceName,'/');
      mPcode:=NxTrapstr(mInvoiceName,'/');
      //NxShowSimpleMessage(mDQCode+#13+#10+mOrdnumber+#13#10+mPcode,nil);
      mList:=TStringList.create;
      Self.ObjectSpace.SQLSelect(format('Select ii.id from issuedinvoices ii left join docqueues dq on dq.id=ii.docqueue_id left join periods p on p.id=ii.period_id where dq.code=''%s'' and ii.ordnumber=%s and p.code=''%s'' ',[mDQCode, mOrdnumber,mPcode]),mList);
      if mlist.count>0 then begin
       Try
        mBO:=self.ObjectSpace.CreateObject(Class_IssuedInvoice);
        mBO.Load(mlist.strings[0],nil);
        mBO.SetFieldValueAsDateTime('X_Datum_odeslani',self.GetFieldValueAsDateTime('SentDate$DATE'));
        mbo.save;
        mBO.free;
       except

       end;
      end;
    end;
  end;
end;

begin
end.