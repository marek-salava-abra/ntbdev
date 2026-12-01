uses 'EU.Aabra.Mask.Validace.lib';
{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
mImportMan: TNxDocumentImportManager;
  mParams: TNxParameters;
  mParam: TNxParameter;
begin
  if (osNew in self.State) and (not nxisemptyoid(self.GetFieldValueAsString('DocQueue_ID.X_IssuedDInvoice_ID'))) then begin
        if (self.GetFieldValueAsString('PaymentType_ID')='1000000S01') or (self.GetFieldValueAsString('PaymentType_ID')='1100000101') or
         (self.GetFieldValueAsString('PaymentType_ID')='9000000101') or (self.GetFieldValueAsString('PaymentType_ID')='B000000101') or

         (self.GetFieldValueAsString('PaymentType_ID')='3000000101') or (self.GetFieldValueAsString('PaymentType_ID')='1000000S01') or
         (self.GetFieldValueAsString('PaymentType_ID')='7000000101') or (self.GetFieldValueAsString('PaymentType_ID')='9000000101') or

          (self.GetFieldValueAsString('PaymentType_ID')='1500000101') then begin

                           mParams := TNxParameters.Create;
                            try
                                       mImportMan := NxCreateDocumentImportManager(self.ObjectSpace,'01CPMINJW3DL342X01C0CX3FCC','WEN033MLM3DL35J301C0CX3F40') ;
                                         try
                                                        mImportMan.AddInputDocument(self.oid);


                                                        mParam := mParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                                                        mParam.AsString :=self.GetFieldValueAsString('DocQueue_ID.X_IssuedDInvoice_ID');
                                                        mParam := mParams.GetOrCreateParam(dtString, 'Firm_ID');
                                                        mParam.AsString :=self.GetFieldValueAsString('Firm_id');

                                                         mParam := mParams.GetOrCreateParam(dtString, 'Paymenttype_ID');
                                                        mParam.AsString :=self.GetFieldValueAsString('Paymenttype_ID');


                                                         mParam := mParams.GetOrCreateParam(dtString, 'Transportationtype_ID');
                                                        mParam.AsString :=self.GetFieldValueAsString('Transportationtype_ID');

                                                         mParam := mParams.GetOrCreateParam(dtString, 'Currency_ID');
                                                        mParam.AsString :=self.GetFieldValueAsString('Currency_ID');



                                                                mParam := mParams.GetOrCreateParam(dtString, 'SelectedHeader'); // musi se z nejake hlavicky prebirat hlavickova data
                                                                mParam.AsString := self.oid;


                                                    mImportMan.LoadParams(mParams);
                                                      mImportMan.Execute;
                                                              if mImportMan.InputDocuments[0].getFieldValueAsString('X_varsymbol')<>'0' then
                                                                       mImportMan.OutputDocument.SetFieldValueAsString('Varsymbol',mImportMan.InputDocuments[0].getFieldValueAsString('X_varsymbol'));
                                                              mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID',mImportMan.InputDocuments[0].GetFieldValueAsString('DocQueue_ID.X_IssuedDInvoice_ID'));
                                                              mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID',mImportMan.InputDocuments[0].GetFieldValueAsString('Firm_ID'));

                                                              mImportMan.OutputDocument.SetFieldValueAsString('Paymenttype_ID',mImportMan.InputDocuments[0].GetFieldValueAsString('Paymenttype_ID'));

                                                              mImportMan.OutputDocument.SetFieldValueAsString('Transportationtype_ID',mImportMan.InputDocuments[0].GetFieldValueAsString('Transportationtype_ID'));
                                                              mImportMan.OutputDocument.SetFieldValueAsString('Currency_ID',mImportMan.InputDocuments[0].GetFieldValueAsString('Currency_ID'));

                                                              //NxShowSimpleMessage('AAA',nil);
                                                              mImportMan.OutputDocument.Save;
                                        finally
                                                mImportMan.Free;
                                        end;


                              finally
                                 mParams.Free;
                              end;
      end;
end;

end;



begin
end.