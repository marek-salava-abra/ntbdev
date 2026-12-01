uses  '_Knihovny_ALL.Progress',
      '_Knihovny_ALL.Parse',
      'Synchronizace.API';




procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
mr:tstringlist;
mstring,mRow_ID:string;
mQueryID:string;
mCLSIDDocRow:string;
mApiTArget:string;
mboolean:Boolean;
mDoc_ID:string;
mBatch_ID:string;
mNewQueryID:string;
mCLSIDRowBatch:string;
begin
mApiTArget:=mTargetAPI+ '/'  ;
mCLSIDDocRow:='CHMK5QAWZZDL342X01C0CX3FCC';
mCLSIDRowBatch:='EC2R2HSFK5UOZ5MYVJWJOHUC4S' ;
        mBatch_ID:=xAPI_GetOrCreateBatch1(self.ObjectSpace,mApiTArget,self.GetFieldValueAsString('X_Batches'));

      mr:=tstringlist.create;
      try
           self.ObjectSpace.SQLSelect('Select X_ProvideRow_ID from issuedorders2 where id=' + quotedstr(self.GetFieldValueAsString('X_Parent_ID') ),mr);
           if mr.count>0 then begin
                     // NxShowSimpleMessage('X_provideRow_ID' + mr.Strings[0],nil);
                       mQueryID:='{ "class": "' + mCLSIDDocRow +'", "select": ["ID","parent_ID"], "where": " X_ProvideRow_ID = ' + QuotedStr(mr.Strings[0]) +' and Storecard_ID=' +  QuotedStr(self.GetFieldValueAsString('X_Parent2_ID')) +'" }';
                      //    mboolean:=InputQuery('AA','AA', 'Post'+mApiTArget+'query'+''+mQueryID);
                               mString:=APICallRest(self,'Post',mApiTArget,'query','',mQueryID,True);

                               mString:=APICallRest(self,'Post',mApiTArget,'query','',mQueryID,True);
                             //  NxShowSimpleMessage('řádek cílového dokladu návrat api ' + mstring,nil);
                               if (copy(mString,1,3)='200')  then begin      // korektní odpověď
                                      if copy(mString,10,2)='ID' then begin      // záznam namezen

                                               mRow_ID:= copy(mString,15,10);
                                               mDoc_ID:= copy(mString,40,10);
                                            //   NxShowSimpleMessage('Dokument cílového z api dokladu' +mdoc_ID + ' - ' +  mRow_ID,nil);

                                            mBatch_ID:='';



                                            mBatch_ID:=xAPI_GetOrCreateBatch1(self.ObjectSpace,mApiTArget,self.GetFieldValueAsString('X_Batches'));

                                            //NxShowSimpleMessage('šarže ' + mBatch_ID,nil);




                                                      // Dohledání záznamu
                                                       mQueryID:='{ "class": "' + mCLSIDRowBatch +'", "select": ["ID",], "where": " X_Parent_ID = ' + QuotedStr(mRow_ID) +' and X_batches=' +  QuotedStr(mBatch_ID) + '" }';

                                                       mString:= copy(APICallRest(self,'Post',mApiTArget,'query','',mQueryID,false),9,10);

                                                       if Length(mstring)<>10 then begin
                                                             mNewQueryID:='{'
                                                                                               +'               "Code": "' + mDoc_ID + '", '
                                                                                               +'               "X_Parent_ID": "' + mRow_ID + '", '
                //                                                                               +'               "X_Firm_ID": "' + mfirm_id + '", '
                                                                                               +'               "X_Parent2_ID": "' + self.GetFieldValueAsString('X_Storecard_ID') + '", '
                                                                                               +'               "X_Storecard_ID": "' + self.GetFieldValueAsString('X_Storecard_ID') + '", '
                                                                                               +'               "X_Batches": "' + mBatch_ID + '", '
                                                                                               +'               "Name": "' + self.GetFieldValueAsString('Name')  + '", '
                                                                                               +'               "X_quantity": "' + NxFloatToIBStr(self.GetFieldValueAsFloat('X_quantity')) + '", '
                                                                                               +'}';


                                                                                                   mString:= APICallRest(self,'post',mApiTArget,'PohybOV','' ,mNewQueryID,True);
                                                                                                // NxShowSimpleMessage('vytoření pohybu šarže' + mstring,nil);
                                                                                                 if (copy(mString,1,3)='201') then begin   // stav založení
                                                                                                              mQueryID:='{ "class": "' + mCLSIDRowBatch +'", "select": ["ID",], "where": " X_Parent_ID = ' + QuotedStr(mRow_ID) +' and X_batches=' +  QuotedStr(mBatch_ID) + '" }';

                                                                                                              mString:= copy(APICallRest(self,'Post',mApiTArget,'query','',mQueryID,false),9,10);
                                                                                                             // if copy(mString,10,2)='ID' then result:= copy(mString,15,10);
                                                                                                             // NxShowSimpleMessage('Záznam založen' + result, nil);
                                                                                                  end else begin
                                                                                                        NxShowSimpleMessage('Chyba v přístupu k api' + mString,nil);
                                                                                                        //result:='';
                                                                                                        exit;
                                                                                                  end;


                                       end;
                                      end;
                                end;

           end;
      finally
         mr.free;
      end;
end;

begin
end.