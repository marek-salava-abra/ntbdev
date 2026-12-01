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

begin
end.