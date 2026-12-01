uses 'NxApiLib.lib';

{
Vyvoláva sa po fyzickom vymazaní vlastného objektu z databázy.
}
procedure xAfterDelete_Hook(Self: TNxCustomBusinessObject);
var
mQuery:string;
mResult:string;
begin
      try
            mQuery:='{';
                                     mQuery:=mQuery +'"Typ": "UPDATE",';

                                      if NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID.X_API_Conect_ID')) then begin
                                         mQuery:=mQuery +'"Target": "'+ '' + '", ';
                                      end else begin
                                         mQuery:=mQuery +'"Target": "'+ self.GetFieldValueAsString('Firm_ID.X_API_Conect_ID.X_CLSID') + '", ';
                                      end;

                                      mQuery:=mQuery +'"Table": "'+ 'ReceivedOrders' + '", ';
                                      mQuery:=mQuery +'"Fields": "'+'X_ExternalDocument=' + QuotedStr('') +', X_Synchronizace$Date=0' +'", ';
                                       mQuery:=mQuery +'"Podminka": "' + ' X_ExternalDocument = ' + QuotedStr(self.DisplayName) + '" } ' ;
            mResult:=APICallString(self.ObjectSpace,'POST',self.GetFieldValueAsString('Firm_ID.X_API_Conect_ID.X_CLSID') +'/script/NxApiLib/lib/APINxSQL_String',mQuery, false);
      finally

      end;



      try
            mQuery:='{';
                                     mQuery:=mQuery +'"Typ": "UPDATE",';
                                       if NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID.X_API_Conect_ID')) then begin
                                          mQuery:=mQuery +'"Target": "'+ '' + '", ';
                                      end else begin
                                         mQuery:=mQuery +'"Target": "'+ self.GetFieldValueAsString('Firm_ID.X_API_Conect_ID.X_CLSID') + '", ';
                                      end;
                                      mQuery:=mQuery +'"Table": "'+ 'IssuedOrders' + '", ';
                                      mQuery:=mQuery +'"Fields": "'+'X_ExternalDocument=' + QuotedStr('') +', X_Synchronizace$Date=0' +'", ';
                                       mQuery:=mQuery +'"Podminka": "' + ' X_ExternalDocument = ' + QuotedStr(self.DisplayName) + '" } ' ;
            mResult:=APICallString(self.ObjectSpace,'POST',self.GetFieldValueAsString('Firm_ID.X_API_Conect_ID.X_CLSID') +'/script/NxApiLib/lib/APINxSQL_String',mQuery, false);
      finally

      end;


      try
            mQuery:='{';
                                     mQuery:=mQuery +'"Typ": "UPDATE",';
                                      if NxIsEmptyOID(self.GetFieldValueAsString('Firm_ID.X_API_Conect_ID')) then begin
                                         mQuery:=mQuery +'"Target": "'+ '' + '", ';
                                      end else begin
                                         mQuery:=mQuery +'"Target": "'+ self.GetFieldValueAsString('Firm_ID.X_API_Conect_ID.X_CLSID') + '", ';
                                      end;

                                      mQuery:=mQuery +'"Table": "'+ 'Storedocuments' + '", ';
                                      mQuery:=mQuery +'"Fields": "'+'X_ExternalDocument=' + QuotedStr('') +', X_Synchronizace$Date=0' +'", ';
                                       mQuery:=mQuery +'"Podminka": "' + ' X_ExternalDocument = ' + QuotedStr(self.DisplayName) + '" } ' ;
            mResult:=APICallString(self.ObjectSpace,'POST',self.GetFieldValueAsString('Firm_ID.X_API_Conect_ID.X_CLSID') +'/script/NxApiLib/lib/APINxSQL_String',mQuery, false);
      finally

      end;

end;


procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
   mstring:string;
   mAdresatEmail:string;
    aname,blat_File,mxid:string;
  mDynCLSID:string;
  mStringParameter:string;
  mPrintList,mr:TStringList;
  mfile,mReport_ID,mDivision_ID:string;
begin
  if (osNew in self.State) then begin
        if  self.GetFieldValueAsString('CreatedBy_ID')='2000000101' then begin

                mReport_ID:='~S00000D04';
                mDivision_ID:='';
                mPrintList := TStringList.Create;

                                                    try
                                                       mPrintList.Add(Self.OID);
                                                       AName := Self.GetFieldValueAsString('Docqueue_ID.CODE') +'-' + inttostr(Self.GetFieldValueAsInteger('Ordnumber'))  +'-' + Self.GetFieldValueAsString('Period_id.CODE')+'.pdf' ;

                                                           mr:=tstringlist.create;
                                                           try
                                                               Self.ObjectSpace.SQLSelect('select DataSource from Reports where ID=' + QuotedStr(mReport_ID),mr);
                                                               if mr.count>0 then begin
                                                                  mDynCLSID:=mr.strings[0];
                                                               end else begin
                                                                  mDynCLSID := Self.DefaultDynSourceID;
                                                               end;
                                                           finally
                                                               mr.free;
                                                           end;

                                                       try
                                                          CFxReportManager.PrintByIDs(NxCreateContext(Self.ObjectSpace),mPrintList,mDynCLSID, mReport_ID, rtofile, pekPDF,NxGetTempDir,aname);
                                                          mFile:=NxGetTempDir+'\'+aname;
                                                          try

                                                                  mFile:=NxGetTempDir+aname;
                                                          except
                                                          end;
                                                        except
                                                        end;
                                                    finally
                                                        mPrintList.free;
                                                    end;



                   //mAdresatEmail:='kondrickova@lipoelastic.sk;zorlikova@lipoelastic.sk;kdivinska@lipoelastic.sk;mskacel@lipoelastic.com';
                   mAdresatEmail:='mskacel@lipoelastic.com;vkocmanek@lipoelastic.com';
                   mstring:=SendMail_BO(self.ObjectSpace, 'Doklad: ' + self.DisplayName , 'Právě byl uložen doklad s číslem: ' +  self.DisplayName , mAdresatEmail, '','','#300000001', mFile,'5O10000101',Self);


                 //
                 //  if self.GetFieldValueAsString('DocQueue_ID.Code')='SOPMP' then begin
                 //     mstring:=SendMail_BO(TNxCustomBusinessObject.ObjectSpace, 'Doklad: ' + Self.DisplayName , 'Právě byl uložen doklad s číslem: ' +  Self.DisplayName , mAdresatEmail, '','','1100000101', '','5O10000101',self);
                 //  end;
            end;
      end;
end;

begin
end.


begin
end.