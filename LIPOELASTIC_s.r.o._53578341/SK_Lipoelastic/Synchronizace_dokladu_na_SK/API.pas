uses 'Synchronizace.API';







function XAPI_GetOrCreateOVDocRowBatch(mSite:TSiteForm;mApiTArget:string;mDoc_ID:string;mRowBO:TNxCustomBusinessObject;mBatch_ID:String;mquantity:double;index:integer):string;
var
mQueryID:string;
mNewQueryID :string;
mString :string;
mDisplayName:string;
mFirm_ID:string;
mRow_ID:string;
mDocRowBatch_ID:string;
mCLSIDDoc:string;
mCLSIDDocRow:string;
mCLSIDRowBatch:string;
begin
result:='';
mCLSIDDoc:='';
mCLSIDDocRow:='';
mCLSIDRowBatch:='';
mCLSIDDoc:='4K3EXM5PQBCL35CH000ILPWJF4';
mCLSIDDocRow:='CHMK5QAWZZDL342X01C0CX3FCC';
mCLSIDRowBatch:='EC2R2HSFK5UOZ5MYVJWJOHUC4S' ;

         if mBatch_ID<>'' then begin
                  mfirm_ID:='';

mDisplayName:='SK_X';
                                                                  mNewQueryID:='{'
                                                                               +'               "Code": "' + mDoc_ID + '", '
                                                                               +'               "X_Parent_ID": "' + mRowBO.OID + '", '
//                                                                               +'               "X_Firm_ID": "' + mfirm_id + '", '
                                                                               +'               "X_Parent2_ID": "' + mRowBO.GetFieldValueAsString('Storecard_ID') + '", '
                                                                               +'               "X_Storecard_ID": "' + mRowBO.GetFieldValueAsString('Storecard_ID') + '", '
                                                                               +'               "X_Batches": "' + mBatch_ID + '", '
                                                                               +'               "Name": "' + copy(mDisplayName +' - ' + mRowBO.GetFieldValueAsString('Storecard_ID.Name'),1,40) + '", '
                                                                               +'               "X_quantity": "' + NxFloatToIBStr(mquantity) + '", '
                                                                               +'}';


                                                                                   mString:= APICallRest(mRowBO,'post',mApiTArget,'PohybOV','' ,mNewQueryID,True);
                                                                                 //NxShowSimpleMessage('vytoření pohybu šarže' + mstring,nil);
                                                                                 if (copy(mString,1,3)='201') then begin   // stav založení
                                                                                              mQueryID:='{ "class": "' + mCLSIDRowBatch +'", "select": ["ID",], "where": " X_Parent_ID = ' + QuotedStr(mRow_ID) +' and X_batches=' +  QuotedStr(mBatch_ID) + '" }';

                                                                                              mString:= copy(APICallRest(mRowBO,'Post',mApiTArget,'query','',mQueryID,false),9,10);
                                                                                              if copy(mString,10,2)='ID' then result:= copy(mString,15,10);
                                                                                  end else begin
                                                                                        NxShowSimpleMessage('Chyba v přístupu k api' + mString,nil);
                                                                                        result:='';
                                                                                        exit;
                                                                                  end;

         end;


end;


function xAPI_GetOrCreateOPDocRowBatch(mSite:TSiteForm;mApiTArget:string;mDoc_ID:string;mRowBO:TNxCustomBusinessObject;mBatch_ID:String;mquantity:double;index:integer):string;
var
mQueryID:string;
mNewQueryID :string;
mString :string;
mDisplayName:string;
mFirm_ID:string;
mRow_ID:string;
mDocRowBatch_ID:string;
mCLSIDDoc:string;
mCLSIDDocRow:string;
mCLSIDRowBatch:string;
begin
result:='';
mCLSIDDoc:='';
mCLSIDDocRow:='';
mCLSIDRowBatch:='';
mCLSIDDoc:='01CPMINJW3DL342X01C0CX3FCC';
mCLSIDDocRow:='05CPMINJW3DL342X01C0CX3FCC';
mCLSIDRowBatch:='SLARSB0H4CK4T32XPZTP33J3XS' ;



         if mBatch_ID<>'' then begin
  //                mfirm_ID:='';
  //                mQueryID:='{ "class": "' + mCLSIDDoc +'", "select": ["Firm_ID",], "where": " ID = ' + QuotedStr(mDoc_ID) +'" }';
  //                 mString:=APICallRest(mRowBO,'Post',mApiTArget,'query','',mQueryID,True);
  //                 //NxShowSimpleMessage('řádek cílového dokladu' + mstring,nil);
  //                 if (copy(mString,1,3)='200')  then begin      // korektní odpověď
  //                        if copy(mString,10,2)='ID' then begin      // záznam namezen
  //                                 mFirm_ID:= copy(mString,15,10);
  //                        end;
  //                 end;

//try
//                   mDisplayName:=APICallRest(mRowBO,'GET',mApiTArget,'ReceivedOrders/' + mDoc_ID+ '?select=displayname','','',True);
//                   mDisplayName:=APICallRest(mRowBO,'GET',mTargetAPI + '/','Receivedorders/SSY8J00101/?select=displayname','','',True);
//=DocQueue_ID.Code || '-' || OrdNumber || '/' || Period_ID.Code+as+DisplayName

//                   mDisplayName:=copy(mDisplayName,23,20);
//                   mDisplayName:=copy(mDisplayName,23, AnsiPos('"', mDisplayName));




//NxShowSimpleMessage(mDisplayName,nil);
//NxShowSimpleMessage(mDisplayName,nil);
//finally

//end;

                  // řádek v cílovém dokladu
                  mQueryID:='{ "class": "' + mCLSIDDocRow +'", "select": ["ID",], "where": " posindex=' + inttostr(mRowBO.GetFieldValueAsinteger('Posindex')) +' and Storecard_ID=' +  QuotedStr(mRowBO.GetFieldValueAsString('Storecard_ID')) +' and Parent_ID=' +  QuotedStr(mDoc_ID)+'" }';
                 // mstring:= inputbox('OP - řádek v cílovém dokladu','POST',mApiTArget+'query'+'' + '       ' + mQueryID)    ;
                   mString:=APICallRest(mRowBO,'Post',mApiTArget,'query','',mQueryID,True);


                  // NxShowSimpleMessage('řádek cílového dokladu' + mstring,nil);
                  // if (copy(mString,1,3)='200')  then begin      // korektní odpověď
                  if true then begin
                          //if copy(mString,10,2)='ID' then begin      // záznam namezen
                          if true then begin
                                   mRow_ID:= copy(mString,15,10);
                                         //NxShowSimpleMessage('ID řádek cílového dokladu' + mRow_ID,nil);
                                    //     NxShowSimpleMessage('existující pohyb na řádku OP v cíli - '  +  mRow_ID,nil);
                                         mQueryID:='{ "class": "' + mCLSIDRowBatch +'", "select": ["ID",], "where": " X_Parent_ID = ' + QuotedStr(mRow_ID) +' and X_batches=' +  QuotedStr(mBatch_ID)+' and Code=' +  QuotedStr(mDoc_ID) + '" }';

                                        // mstring:= inputbox('Pohyb šarže OP existující -','POST',mApiTArget+'query'+'' + '       ' + mQueryID)    ;
                                         mString:=APICallRest(mRowBO,'Post',mApiTArget,'query','',mQueryID,True);
                                         //NxShowSimpleMessage('řádek pohybu šarže' + mstring,nil);
                                                      if (copy(mString,1,3)='200')  then begin      // korektní odpověď
                                                            if copy(mString,10,2)='ID' then begin      // záznam namezen
                                                                  mDocRowBatch_ID:= copy(mString,15,10);
                                                                  result:=mDocRowBatch_ID;
                                                                 // NxShowSimpleMessage('Pohyb dohledán',nil);
                                                            end else begin
                                                                  mNewQueryID:='{'
                                                                               +'               "Code": "' + mDoc_ID + '", '
                                                                               +'               "X_Parent_ID": "' + mRow_ID + '", '
                                                                               +'               "X_Firm_ID": "' + mfirm_id + '", '
                                                                               +'               "X_Parent2_ID": "' + mRowBO.GetFieldValueAsString('Storecard_ID') + '", '
                                                                               +'               "X_Storecard_ID": "' + mRowBO.GetFieldValueAsString('Storecard_ID') + '", '
                                                                               +'               "X_Batches": "' + mBatch_ID + '", '
                                                                               +'               "Name": "' + copy(mDisplayName +' - ' + mRowBO.GetFieldValueAsString('Storecard_ID.Name'),1,40) + '", '
                                                                               +'               "X_quantity": "' + NxFloatToIBStr(mquantity) + '", '
                                                                               +'}';


                                                                                 //   mstring:= inputbox('Založení pohybu šarže -','POST',mApiTArget+'Pohyby_sarzi_OP'+'' + '       ' + mNewQueryID)    ;
                                                                                   mString:= APICallRest(mRowBO,'post',mApiTArget,'Pohyby_sarzi_OP','' ,mNewQueryID,True);


                                                                                 //NxShowSimpleMessage('vytoření pohybu šarže' + mstring,nil);
                                                                                 if (copy(mString,1,3)='201') then begin   // stav založení
                                                                                              mQueryID:='{ "class": "' + mCLSIDRowBatch +'", "select": ["ID",], "where": " X_Parent_ID = ' + QuotedStr(mRow_ID) +' and X_batches=' +  QuotedStr(mBatch_ID) + '" }';
                                                                                            //  NxShowSimpleMessage('pohyb založen',nil);

                                                                                              mString:= copy(APICallRest(mRowBO,'Post',mApiTArget,'query','',mQueryID,false),9,10);
                                                                                              //if copy(mString,10,2)='ID' then
                                                                                              result:= copy(mString,15,10);
                                                                                           //   NxShowSimpleMessage('pohyb oběřen',nil);
                                                                                  end else begin
                                                                                        NxShowSimpleMessage('Chyba v přístupu k api' + mString,nil);
                                                                                        result:='';
                                                                                        exit;
                                                                                  end;
                                                            end;
                                                      end else begin
                                                          NxShowSimpleMessage('Chyba v přístupu k api' + mString,nil);
                                                          result:='';
                                                          exit;
                                                      end;
                          end;
                   end else begin
                        NxShowSimpleMessage('Chyba v přístupu k api' + mString,nil);
                        result:='';
                        exit;
                   end;
         end;


end;
function xGetDocQueryB(Self:TNxCustomBusinessObject;mDocType_ID,mDocqueue_ID,mFirm_ID,mFirmOffice_ID,mStore_ID,mDivision_ID:string):string;
var
i:integer;
mQuery:string;
mMonRows:TNxCustomBusinessMonikerCollection;
mprice:double;
begin

mMonRows := self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('ROWS'));
//          if true then begin // copy(self.GetFieldValueAsString('X_synchronizace_ID'),i+1,1)='1' then begin
                        mQuery:='{'  ;
                        mQuery:=mQuery +'"ID": "' +                                    Self.OID +'", '                                                            ;
                          mQuery:=mQuery +'"Docqueue_ID": "' +                         mDocqueue_ID +'", '                  ;
                          mQuery:=mQuery +'"tradetype": ' +                            IntToStr(2) +', '                  ;
                          mQuery:=mQuery +'"Currency_ID":"' +                         Self.GetFieldValueAsString('Currency_ID') +'", '                  ;
                          mQuery:=mQuery +'"Firm_ID":"'  +                             mFirm_ID +'", '                              ;
                          mQuery:=mQuery +'"Externalnumber":" ' +                      Self.GetFieldValueAsString('Externalnumber') +'", '                  ;
                          //mQuery:=mQuery +'"DocumentDiscount":" ' + NxFloatToIBStr(Self.GetFieldValueAsFloat('DocumentDiscount')) + '", '                  ;

                          mQuery:=mQuery +'"Description": "' +                         Self.GetFieldValueAsString('Description') +'", '                  ;
                          mQuery:=mQuery +'"X_poznamka": "' +                         Self.GetFieldValueAsString('X_poznamka') +'", '                  ;
//                          mQuery:=mQuery +'"Country_ID ": "' +                          Self.GetFieldValueAsString('Country_ID') +'", '                  ;

                          mQuery:=mQuery +'"Country_ID": "00000SK000", '                  ;
                          mQuery:=mQuery +'"IntrastatDeliveryTerm_ID": "1000000101", '                  ;
                          mQuery:=mQuery +'"IntrastatTransactionType_ID": "0101000000", '                  ;
                          mQuery:=mQuery +'"IntrastatTransportationType_ID": "2000000000", '                  ;

                          //NxShowSimpleMessage(copy(mTargetList.strings[i],21,1),nil);

                          mQuery:=mQuery +'"Rows": [  ';
                        for i := 0 to mMonRows.Count-1 do begin
                                        mQuery:=mQuery +'{ ' ;
//                                        mQuery:=mQuery +'"id":"' +                            		  mMonRows.BusinessObject[i].GetFieldValueAsString('ID')+'", '   ;
                                        mQuery:=mQuery +'"PosIndex": ' +                            IntToStr(mMonRows.BusinessObject[i].GetFieldValueAsInteger('Posindex')) +', '                  ;
                                        mQuery:=mQuery +'"Rowtype": ' +                             IntToStr(mMonRows.BusinessObject[i].GetFieldValueAsInteger('Rowtype')) +', '                  ;
                                        mQuery:=mQuery +'"Text":"' +                            		mMonRows.BusinessObject[i].GetFieldValueAsString('Text')+'", ' ;
                                        mQuery:=mQuery +'"Store_ID":"' +                            mStore_ID+'", '   ;
                                        mQuery:=mQuery +'"Storecard_ID":"' +                        mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID')+'", '   ;

                                        mQuery:=mQuery +'"Quantity": ' +                            NxFloatToIBStr(mMonRows.BusinessObject[i].GetFieldValueAsFloat('Quantity')) +', '                  ;

                                        mQuery:=mQuery +'"Qunit":"' +                               mMonRows.BusinessObject[i].GetFieldValueAsString('Qunit')+'", '   ;

//                                        mTargetAPI + '/qrexpr'
//                                      {
//                                            	"expr" : "NxGetStoreCardUnitPriceDef(mfirm_ID,mStore_ID,mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID'),'5100000101',mMonRows.BusinessObject[i].GetFieldValueAsString('Qunit'),False,'0000CZK000',Date)"
//                                        }
                                        // cena z dokladu
                                        mQuery:=mQuery +'"UnitPrice": ' +                           NxFloatToIBStr(mMonRows.BusinessObject[i].GetFieldValueAsFloat('UnitPrice') ) +', '                  ;
                                        mQuery:=mQuery +'"TotalPrice": ' +                          NxFloatToIBStr(mMonRows.BusinessObject[i].GetFieldValueAsFloat('TotalPrice')) +', '                  ;

                                        //mQuery:=mQuery +'"TAmount": ' +                             NxFloatToIBStr(mMonRows.BusinessObject[i].GetFieldValueAsFloat('TAmountWithoutVAT')) +', '                  ;
                                        //mQuery:=mQuery +'"TAmountWithoutVAT": ' +                   NxFloatToIBStr(mMonRows.BusinessObject[i].GetFieldValueAsFloat('TAmountWithoutVAT')) +', '    ;
                                        mQuery:=mQuery +'"Division_ID":"' +                         mDivision_ID+'", '   ;
                                        mQuery:=mQuery +'"BusOrder_ID":"' +                         mMonRows.BusinessObject[i].GetFieldValueAsString('BusOrder_ID')+'", '   ;
                                        mQuery:=mQuery +'"BusTransaction_ID":"' +                   mMonRows.BusinessObject[i].GetFieldValueAsString('BusTransaction_ID')+'", '   ;
                                        mQuery:=mQuery +'"X_ProvideRow_ID":"' +                   mMonRows.BusinessObject[i].GetFieldValueAsString('X_ProvideRow_ID')+'", '   ;
                                        //mQuery:=mQuery +'"BusProject_ID":"' +                       mMonRows.BusinessObject[i].GetFieldValueAsString('BusProject_ID')+'", '   ;


                                        mQuery:=mQuery +' }, ';

                        end;
                               mQuery:=mQuery +' ] ';

                              mQuery:=mQuery +' } ';


//                      end;


    result:=mQuery;
end;




begin
end.