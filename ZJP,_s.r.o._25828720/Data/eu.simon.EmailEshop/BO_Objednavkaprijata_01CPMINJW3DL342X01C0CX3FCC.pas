uses 'eu.simon.EmailEshop.mail';

{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mRows:TNxCustomBusinessMonikerCollection;
 mZLBO, mIIBO:TNxCustomBusinessObject;
 mAccount_id, mDivision_ID:String;
 mBody, mFileName:String;
 mList:TStringList;
 mInputParams:TNxParameters;
 mParam:TNxParameter;
 mImportMan:TNxDocumentImportManager;
 mZL_ID:string;
begin
 if self.GetFieldValueAsString('DocQueue_ID')='1W10000101' then begin
  if not(self.GetFieldValueAsBoolean('U_email1')) then begin
    if (self.GetFieldValueAsString('U_OrderState_ID.code')='STOBJ01') then begin
        mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
        mDivision_ID:=mRows.BusinessObject[0].GetFieldValueAsString('Division_ID');
        mAccount_id:='1300000101';
        if not(NxIsEmptyOID(mAccount_id)) then begin
        //mBody:=NxSearchReplace(cCZBody,'#ExtNumber#',self.GetFieldValueAsString('ExternalNumber'),[srAll]);
        SendInternalMail(self.ObjectSpace,self.GetFieldValueAsString('Firm_id.ResidenceAddress_id.Email'),
                           '','',
                           self.GetFieldValueAsString('ExternalNumber')+' '+self.GetFieldValueAsString('U_OrderState_ID.Name') ,self.GetFieldValueAsString('U_OrderState_ID.X_ISIRDATA'),'', self.GetFieldValueAsString('Firm_ID'),
                           mDivision_ID,'',mAccount_id);


        //DeleteFile(NxGetTempDir+'\'+mFileName);


        end;
      self.SetFieldValueAsBoolean('U_email1',True);
    end;
  end;
  if not(self.GetFieldValueAsBoolean('U_email2')) then begin
    if (self.GetFieldValueAsString('U_OrderState_ID.code')='STOBJ02') and not(self.GetFieldValueAsString('PAYMENTTYPE_ID')='1000000101') then begin
        mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
        mDivision_ID:=mRows.BusinessObject[0].GetFieldValueAsString('Division_ID');
        mAccount_id:='1300000101';
        if not(NxIsEmptyOID(mAccount_id)) then begin
        SendInternalMail(self.ObjectSpace,self.GetFieldValueAsString('Firm_id.ResidenceAddress_id.Email'),
                           '','',
                           self.GetFieldValueAsString('ExternalNumber')+' '+self.GetFieldValueAsString('U_OrderState_ID.Name') ,self.GetFieldValueAsString('U_OrderState_ID.X_ISIRDATA'),'', self.GetFieldValueAsString('Firm_ID'),
                           mDivision_ID,'',mAccount_id);


        //DeleteFile(NxGetTempDir+'\'+mFileName);


        end;
      self.SetFieldValueAsBoolean('U_email2',True);
    end;
  end;
  if not(self.GetFieldValueAsBoolean('U_email3')) then begin
     if (self.GetFieldValueAsString('U_OrderState_ID.code')='STOBJ03') and (self.GetFieldValueAsString('PAYMENTTYPE_ID')='1000000101') then begin
        mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
        mDivision_ID:=mRows.BusinessObject[0].GetFieldValueAsString('Division_ID');
        mInputParams := TNxParameters.Create;
            try
              mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
              mParam.AsString := '2920000101';
              mImportMan := NxCreateDocumentImportManager(self.ObjectSpace, Class_ReceivedOrder, Class_IssuedDepositInvoice);
              try
                mImportMan.AddInputDocument(self.OID);
                mImportMan.LoadParams(mInputParams);
                mImportMan.Execute;
                mImportMan.CheckOutputDocument;
                if Assigned(mImportMan.OutputDocument) then begin
                  mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', '2920000101');
                  mImportMan.OutputDocument.SetFieldValueAsString('ReceivedOrder_ID',self.OID);
                  mImportMan.OutputDocument.SetFieldValueAsString('PaymentType_ID', self.GetFieldValueAsString('PaymentType_ID'));
                  mImportMan.OutputDocument.SetFieldValueAsString('TransportationType_ID', self.GetFieldValueAsString('TransportationType_ID'));
                  mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID',self.GetFieldValueAsString('Firm_ID'));
                  mImportMan.OutputDocument.SetFieldValueAsString('VarSymbol',self.GetFieldValueAsString('ExternalNumber'));
                  mImportMan.OutputDocument.Save;
                  mFilename:=NxSearchReplace(mImportMan.OutputDocument.DisplayName,'/','-',[srAll])+'.pdf';
                  mZL_ID:=mImportMan.OutputDocument.OID;
                end;
              finally
                mImportMan.Free;
              end;
           finally
             mList:=TStringList.Create;

             mlist.add(mZL_ID);
             CFxReportManager.PrintByIDs(NxCreateContext_1(self),mlist,'S4STXJVRM3DL35J301C0CX3F40', '3O70000101', rtoFile, pekpdf, NxGetTempDir, mfilename);
             mList.free;
           end;
        mAccount_id:='1300000101';
        if not(NxIsEmptyOID(mAccount_id)) then begin
        SendInternalMail(self.ObjectSpace,self.GetFieldValueAsString('Firm_id.ResidenceAddress_id.Email'),
                           '','',
                           self.GetFieldValueAsString('ExternalNumber')+' '+self.GetFieldValueAsString('U_OrderState_ID.Name') ,self.GetFieldValueAsString('U_OrderState_ID.X_ISIRDATA'),NxGetTempDir+'\'+mFileName, self.GetFieldValueAsString('Firm_ID'),
                           mDivision_ID,'',mAccount_id);


        DeleteFile(NxGetTempDir+'\'+mFileName);


        end;
      self.SetFieldValueAsBoolean('U_email3',True);
    end;
  end;
  if not(self.GetFieldValueAsBoolean('U_email4')) then begin
    if (self.GetFieldValueAsString('U_OrderState_ID.code')='STOBJ04') then begin
        mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
        mDivision_ID:=mRows.BusinessObject[0].GetFieldValueAsString('Division_ID');
        mAccount_id:='1300000101';
        if not(NxIsEmptyOID(mAccount_id)) then begin

             mList:=TStringList.Create;
             self.ObjectSpace.SQLSelect(format('select max(ii2.parent_id) from StoreDocuments2 sd2 left join issuedinvoices2 ii2 on sd2.id=ii2.providerow_id where sd2.provide_id=''%s'' ',[self.OID]),mList);
             if mList.count>0 then begin
             if not(NxIsEmptyOID(mlist.strings[0])) then begin
             mIIBO:=self.ObjectSpace.CreateObject(Class_IssuedInvoice);
             mIIBO.Load(mlist.strings[0],nil);
             mFilename:=NxSearchReplace(mIIBO.DisplayName,'/','-',[srAll])+'.pdf';
             CFxReportManager.PrintByIDs(NxCreateContext_1(self),mlist,'40SBPEINEFD13ACM03KIU0CLP4', '2550000101', rtoFile, pekpdf, NxGetTempDir, mfilename);

             //NxShowSimpleMessage(mFileName,nil);
             mIIBO.free;
             mList.free;

        SendInternalMail(self.ObjectSpace,self.GetFieldValueAsString('Firm_id.ResidenceAddress_id.Email'),
                           '','',
                           self.GetFieldValueAsString('ExternalNumber')+' '+self.GetFieldValueAsString('U_OrderState_ID.Name') ,self.GetFieldValueAsString('U_OrderState_ID.X_ISIRDATA'),NxGetTempDir+'\'+mFileName, self.GetFieldValueAsString('Firm_ID'),
                           mDivision_ID,'',mAccount_id);

            DeleteFile(NxGetTempDir+'\'+mFileName);
            self.SetFieldValueAsBoolean('U_email4',True);
            end;
            end;
        end;

    end;
  end;
  if not(self.GetFieldValueAsBoolean('U_email5')) then begin
    if (self.GetFieldValueAsString('U_OrderState_ID.code')='STOBJ05') then begin
        mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
        mDivision_ID:=mRows.BusinessObject[0].GetFieldValueAsString('Division_ID');
        mAccount_id:='1300000101';
        if not(NxIsEmptyOID(mAccount_id)) then begin
        SendInternalMail(self.ObjectSpace,self.GetFieldValueAsString('Firm_id.ResidenceAddress_id.Email'),
                           '','',
                           self.GetFieldValueAsString('ExternalNumber')+' '+self.GetFieldValueAsString('U_OrderState_ID.Name') ,self.GetFieldValueAsString('U_OrderState_ID.X_ISIRDATA'),'', self.GetFieldValueAsString('Firm_ID'),
                           mDivision_ID,'',mAccount_id);

        end;
      self.SetFieldValueAsBoolean('U_email5',True);
    end;
  end;
  if not(self.GetFieldValueAsBoolean('U_email6')) then begin
    if (self.GetFieldValueAsString('U_OrderState_ID.code')='STOBJ06') then begin
        mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
        mDivision_ID:=mRows.BusinessObject[0].GetFieldValueAsString('Division_ID');
        mAccount_id:='1300000101';
        if not(NxIsEmptyOID(mAccount_id)) then begin
        SendInternalMail(self.ObjectSpace,self.GetFieldValueAsString('Firm_id.ResidenceAddress_id.Email'),
                           '','',
                           self.GetFieldValueAsString('ExternalNumber')+' '+self.GetFieldValueAsString('U_OrderState_ID.Name') ,self.GetFieldValueAsString('U_OrderState_ID.X_ISIRDATA'),'', self.GetFieldValueAsString('Firm_ID'),
                           mDivision_ID,'',mAccount_id);


        end;
      self.SetFieldValueAsBoolean('U_email6',True);
    end;
  end;
 end;
end;


{ mInputParams := TNxParameters.Create;
            try
              mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
              mParam.AsString := 'B000000101';
              mImportMan := NxCreateDocumentImportManager(mOS, Class_ReceivedOrder, Class_IssuedDepositInvoice);
              try
                mImportMan.AddInputDocument(mReceivedOrderBO.OID);
                mImportMan.LoadParams(mInputParams);
                mImportMan.Execute;
                mImportMan.CheckOutputDocument;
                if Assigned(mImportMan.OutputDocument) then begin
                  mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', 'B000000101');
                  mImportMan.OutputDocument.SetFieldValueAsString('ReceivedOrder_ID',mReceivedOrderBO.OID);
                  mImportMan.OutputDocument.SetFieldValueAsString('PaymentType_ID', mReceivedOrderBO.GetFieldValueAsString('PaymentType_ID'));
                  mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID',mReceivedOrderBO.GetFieldValueAsString('Firm_ID'));
                  mImportMan.OutputDocument.SetFieldValueAsString('VarSymbol',mReceivedOrderBO.GetFieldValueAsString('ExternalNumber'));
                  mImportMan.OutputDocument.Save;
                  mZL_ID:=mImportMan.OutputDocument.OID;
                end;
              finally
                mImportMan.Free;
              end;
      }

{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if (AFieldCode=self.GetFieldCode('Confirmed')) and not(AValue.AsBoolean=AOriginalValue.AsBoolean) then begin
     if self.GetFieldValueAsString('Paymenttype_ID')='1000000101' then self.SetFieldValueAsString('U_OrderState_ID','7C92000101') else self.SetFieldValueAsString('U_OrderState_ID','6C92000101');


  end;
end;

begin
end.