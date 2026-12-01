{
Vyvoláva sa po uložení vlastných dát objektu do databázy.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
  mBO_PohybSarze:TNxCustomBusinessObject;
begin
    if osNew in self.State then begin
         if self.GetFieldValueAsString('Parent_ID.Parent_id.DocumentType')='21' then begin
             if not NxIsEmptyOID(self.GetFieldValueAsstring('Parent_ID.ProvideRow_ID')) then begin
                mBO_PohybSarze:=self.ObjectSpace.CreateObject('SLARSB0H4CK4T32XPZTP33J3XS');
                                 try
                                        mBO_PohybSarze.new;
                                        mBO_PohybSarze.Prefill;
                                        mBO_PohybSarze.SetFieldValueAsFloat('X_quantity',self.GetFieldValueAsFloat('Quantity'));
                                        mBO_PohybSarze.SetFieldValueAsstring('Code',self.GetFieldValueAsstring('Parent_ID.Provide_ID'));
                                        mBO_PohybSarze.SetFieldValueAsstring('X_Parent_ID',self.GetFieldValueAsstring('Parent_ID.ProvideRow_ID'));
                                        mBO_PohybSarze.SetFieldValueAsstring('X_Firm_ID',self.GetFieldValueAsstring('Parent_ID.Parent_ID.Firm_ID'));
                                        mBO_PohybSarze.SetFieldValueAsstring('X_Parent2_ID',self.GetFieldValueAsstring('Parent_ID.Storecard_ID'));
                                        mBO_PohybSarze.SetFieldValueAsstring('X_Storecard_ID',self.GetFieldValueAsstring('Parent_ID.Storecard_ID'));
                                        mBO_PohybSarze.SetFieldValueAsstring('X_Batches',self.GetFieldValueAsstring('StoreBatch_ID'));
                                        mBO_PohybSarze.SetFieldValueAsstring('Name',
                                        copy(self.GetFieldValueAsstring('Parent_ID.Parent_ID.Docqueue_ID.code') + '-' + inttostr(self.GetFieldValueAsinteger('Parent_ID.Parent_ID.Ordnumber')) + '/' + self.GetFieldValueAsString('Parent_ID.Parent_ID.Period_ID.code') +
                                         ' - ' + self.GetFieldValueAsString('Parent_ID.Storecard_ID.name'),1,40));

                                        if mBO_PohybSarze.getFieldValueAsFloat('X_quantity')>0 then mBO_PohybSarze.save;
                                        //NxShowSimpleMessage('pohyb šarže',nil);
                                 finally
                                     mBO_PohybSarze.free;
                                 end;
             end;
         end;
    end;
end;

begin
end.