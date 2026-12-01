uses '_Knihovny_ALL.Parse',
'_Knihovny_ALL.Komunikace','_GlobalSettings.Konstanty';

Const
mManual=true;
mdebug=true;
msource=mSourceAPI + '/';
mTargetDocumentAPI=mTargetAPI + '/';
mTArgetFirm_ID='7F26300101';

mSourceCountry='SK';
mTargetCountry='CZ';
mStoreCalc_ID='51A1000101';
mBsentemail=false;
mSTargetemail='mromankova@lipoelastic.com;mbumbalova@lipoelastic.com';
//mSTargetemail='kondrickova@lipoelastic.sk;zorlikova@lipoelastic.sk';

mShowError=false;
mToMSG='SUPER00000';


var
mINovych:integer;
mIUpravenych:integer;
mIKuprave:integer;
mPrintList:tstringlist;
mTargetList:TStringList;
mSDocError:string;

function API_CZ_Check_string(os:TNxCustomObjectSpace;mfields:string;mtable:string;mwhere:string):string;
var
mquery:string;
begin

 mQuery:='{';
                                     mQuery:=mQuery +'"Typ": "SELECT",';
                                      mQuery:=mQuery +'"Fields": "'+ mfields + '", ';
                                       mQuery:=mQuery +'"Dotaz": "' + ' from ' + mtable + ' where ' + mwhere + '" } ' ;

          //NxShowSimpleMessage(POST_APISQL_String(NxCreateContext(os),mQuery,''),nil);



    result:=APICallString(os,'POST',mTargetDocumentAPI +'script/Synchronizace/API/APISQL_string',mQuery, true);
end;



 function APICallString(os: TNxCustomObjectSpace; mTyp: string;mUrl: string;mstring:string;mStatus:Boolean):string;
var
  mWinHTTP: Variant;
begin
  try
         if GetHTTP(mWinHTTP) then begin
              mWinHTTP.Open(mTyp, mUrl );
             // NxShowSimpleMessage(mUrl + ' - ' + mJSON, nil);
              mWinHTTP.SetRequestHeader('Authorization', 'Basic QVBJX1N5bmNocm9uaXphY2U6YzNsdVkyaHliMjVwZW1GalpRPT0=');  //    mWinHTTP.SetRequestHeader('Content-Type', 'application/json; charset=CP1250'); //'); //mWinHTTP.SetRequestHeader('Accept', 'application/json; charset=UTF-8');
              mWinHTTP.Send(mstring);
              if mStatus then begin
                    if copy(FloatToStr(mWinHTTP.Status),1,1)='2' then begin
                         result:= mWinHTTP.ResponseText
                    end else begin
                        result:= mWinHTTP.ResponseText ;
                    end;
              end else begin
                    result:= mWinHTTP.ResponseText;
              end;
        end;
      finally
      end;

end;

 function APICallJSON(mSO: TNxCustomBusinessObject; mTyp: string;mUrl: string;mJSON:TJSONSuperObject;mStatus:Boolean):TJSONSuperObject;
var
  mWinHTTP: Variant;
  AOS: TNxCustomObjectSpace;
begin
  AOS := mSO.ObjectSpace;
  try
         if GetHTTP(mWinHTTP) then begin
              mWinHTTP.Open(mTyp, mUrl );
             // NxShowSimpleMessage(mUrl + ' - ' + mJSON, nil);
              mWinHTTP.SetRequestHeader('Authorization', 'Basic QVBJX1N5bmNocm9uaXphY2U6YzNsdVkyaHliMjVwZW1GalpRPT0=');  //    mWinHTTP.SetRequestHeader('Content-Type', 'application/json; charset=CP1250'); //'); //mWinHTTP.SetRequestHeader('Accept', 'application/json; charset=UTF-8');
              mWinHTTP.Send(mJson);
              if mStatus then begin
                    //result:= FloatToStr(mWinHTTP.Status) + ' - '+mWinHTTP.ResponseText + ' - ' + mWinHTTP.StatusText ;
              end else begin
                    //result:= mWinHTTP.ResponseText;
              end;
        end;
      finally
      end;

end;



function POST_APISQL_String(AContext: TNxContext; Astring: string; APath: String): string;
var
  mWinHTTP: Variant;
  AOS: TNxCustomObjectSpace;
  mstring:string;
  mr:tstringlist;
  i: integer;
  mQuery:string;
  mTyp,mFields,mDotaz,mSeparator:string;
  AInput:TJSONSuperObject;
begin
  try
      AInput:=TJSONSuperObject.create;
      AInput:= TJSONSuperObject.ParseString(astring,true);
       mTyp := AInput.S['Typ'];
       mFields := AInput.S['Fields'];
       mDotaz := AInput.S['Dotaz'];

   if true then begin
       mr:=tstringlist.create;
       try
          AContext.SQLSelect(mtyp + ' ' + mFields + ' ' + mDotaz,mr);
          if mr.Count>0 then begin
             result:= mr.Strings[0] ;
          end;
       finally
           mr.free;
       end;
    end;
  finally

  end;
end;








function POST_APISQL_Strings(AContext: TNxContext; Astring: string; APath: String): string;
var
  mWinHTTP: Variant;
  AOS: TNxCustomObjectSpace;
  mstring:string;
  mr:tstringlist;
  i: integer;
  mQuery:string;
  mTyp,mFields,mDotaz,mSeparator:string;
  AInput:TJSONSuperObject;
  mParseFields,mParseValues:tstringlist;
begin
  try
      AInput:=TJSONSuperObject.create;
      AInput:= TJSONSuperObject.ParseString(astring,true);
       mTyp := AInput.S['Typ'];
       mFields := AInput.S['Fields'];
       mDotaz := AInput.S['Dotaz'];
       mParseFields:=TStringList.Create;
       try

           if true then begin
               mr:=tstringlist.create;
               try
                  AContext.SQLSelect(mtyp + ' ' + mFields + ' ' + mDotaz,mr);
                  if mr.Count>0 then begin
                     for i:=0 to mr.count-1 do begin
                         result:= result + NxSearchReplace(mr.Strings[i],'"','',[srAll]) ;
                         if i<>mr.count-1 then result:= result +chr(13)+chr(10)
                     end;
                  end;
               finally
                   mr.free;
               end;
            end;

    finally
       //mParseFields.free;
    end;


  finally

  end;
end;


function POST_APISQL_Json(AContext: TNxContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
  mWinHTTP: Variant;
  AOS: TNxCustomObjectSpace;
  mstring:string;
  mr:tstringlist;
  i,x: integer;
  mQuery:string;
  mTyp,mField,mDotaz,mSeparator:string;
  mFields, mValues: Tstringlist;
begin
        result:=TJSONSuperObject.create;
  try

       mTyp := AInput.S['Typ'];
       mField := AInput.S['Fields'];
       mDotaz := AInput.S['Dotaz'];
        mSeparator := AInput.S['Separator'];

       mFields:=tstringlist.create;
       try
         mFields:=Parsevaluelight(mField,',');

      //  NxShowSimpleMessage(inttostr(mFields.count),nil);


          mQuery:= '[';
       // mQuery:=mQuery + '{';
      //  mQuery:=mQuery + '[';

   if true then begin
       mr:=tstringlist.create;
       try
          AContext.SQLSelect(mtyp + ' ' + mField + ' ' + mDotaz,mr);
          if mr.Count>0 then begin
              for i:=0 to mr.count-1 do begin
                    mValues:=tstringlist.create;
                         try
                           mValues:=ParsevalueLight(mr.Strings[i],';');


                            mQuery:=mQuery + '{';

                                         for x:=0 to mFields.Count-1 do begin
                                            mQuery:=mQuery + '"' + mFields.Strings[x] +'":"' + mValues.Strings[x] +'"' ;
                                            if x<>(mFields.count-1) then mQuery:=mQuery + ',';
                                         end;
                            mQuery:=mQuery + '}';
                            if i<>(mr.count-1) then mQuery:=mQuery + ',';
                        finally
                           mValues.free;
                        end;
              end;
          end;
       finally
           mr.free;
       end;
    end;
      //  mQuery:=mQuery + '"xxx":"' + 'AAAA' +'"' ;
     //   mQuery:=mQuery + '}';
            mQuery:=mQuery + ']';

      finally
          mFields.free;
      end;

        result:= TJSONSuperObject.ParseString(mQuery,true);

  finally

  end;
end;




 function POST_API_JSON(mSO: TNxCustomBusinessObject; mTyp: string;mUrl: string;mJSON:TJSONSuperObject;mStatus:Boolean):TJSONSuperObject;
var
  mWinHTTP: Variant;
  AOS: TNxCustomObjectSpace;
  mstring:string;
begin
  AOS := mSO.ObjectSpace;
  try
        result:=TJSONSuperObject.create;
         if GetHTTP(mWinHTTP) then begin
              mWinHTTP.Open(mTyp, mUrl );
             // NxShowSimpleMessage(mUrl + ' - ' + mJSON, nil);
              mWinHTTP.SetRequestHeader('Authorization', 'Basic QVBJX1N5bmNocm9uaXphY2U6YzNsdVkyaHliMjVwZW1GalpRPT0=');  //    mWinHTTP.SetRequestHeader('Content-Type', 'application/json; charset=CP1250'); //'); //mWinHTTP.SetRequestHeader('Accept', 'application/json; charset=UTF-8');
              mWinHTTP.Send(mJson);
               if mStatus then begin
                       if copy(inttostr(mWinHTTP.Status),1,1) ='2'  then begin
                                  result.S['Status']:=  FloatToStr(mWinHTTP.Status)   ;
                                  result.S['ResponseText']:=mWinHTTP.ResponseText;

                       end else begin
                            result.S['Status']:=  FloatToStr(mWinHTTP.Status)   ;
                                  result.S['StatusText']:=  mWinHTTP.StatusText     ;

                       end;
                end else begin
                                  result.S['Status']:=  FloatToStr(mWinHTTP.Status)   ;
                                  result.S['ResponseText']:=mWinHTTP.ResponseText;
               end;
           end;
      finally
      end;

end;




function POST_APINXSQLSELECT(AContext: TNxContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
	mParams: TNxParameters;
	mApplication: Variant;
	mCond: TNxDynSQLConditionKind;
	mDynSQL, mDataset: Variant;
	mResult: Double;
	mInfoType: String;
  mType,mField,mTable,mWhere,mGroupBy,mOrderBy:string;
  mSMSQL:string;
  mr,mFields,mValues:TStringList;
  msBody:string;
  xxx:string;
  i, iField,iValue,ax:integer;
  a:string;
  mSeparator:string;
  mString:string;
begin
	mType := AInput.S['Type'];
  mSMSQL := AInput.S['Dotaz'];
  mField := AInput.S['Separator'];


  result:=TJSONSuperObject.create;
  mSMSQL:='';
  mSBody:='';


  xxx:=ReplaceText(mField,',','+' + quotedstr(mSeparator) + '+');

  if not NxIsBlank(mType) then begin
      if mType='SELECT' then begin

          mr:=TStringList.create;
          try

                AContext.sqlselect(mSMSQL,mr);

              msbody:='[' ;
                msbody:=msbody + '{';
                                       mFields:=TStringList.create;
                                       try
                                       mFields:=Parsevalue1(mField,',');
                                             msbody:=msbody + '"Data" : [   ' ;
                                               for i:=0 to mr.count-1 do begin


                                                 msbody:=msbody + ' { ' ;
                                                      //msbody:=msbody + '"' + 'Value' + '" : "' + mr.strings[0] + '",' ;
                                                           mValues:=TStringList.create;
                                                              try
                                                                  mValues:=Parsevalue1(mr.strings[i],mSeparator);

                                                                 for ifield:=0 to mFields.count-1 do begin



                                                                      msbody:=msbody + '"' + mFields.strings[ifield] + '" : "' + mValues.strings[ifield] + '"' ;

                                                                        if ifield<mFields.count-1  then msbody:=msbody + ',';
                                                                  end;
                                                               finally
                                                                    mValues.free;
                                                               end;

                                                 msbody:=msbody + ' } ' ;
                                                 if i<mr.count-1 then msbody:=msbody + ',';


                                               end;

                                             msbody:=msbody + '  ] ' ;
                                       finally
                                          mFields.free;
                                       end;

                msbody:=msbody + '}';
               msbody:=msbody + ']' ;

      result := TJSONSuperObject.ParseString(msbody, True);

          finally
              mr.free;
          end;

      end;

	end else begin
		RaiseException('Missing param info_type.');
	end;


end;



 function xiSendMailx(AOS : TNxCustomObjectSpace; const ASubject : string; const ABody : string; ATo : string;mS_CopyEmail:string;mS_BccEmail:string; AFrom : string = '';afilename:string;mDivision_ID:string;mBO_source:TNxCustomBusinessObject):string;
var
  mbo,mRecipient : TNxCustomBusinessObject;
  mAttachmentColl: TNxCustomBusinessMonikerCollection ;
  mSL : TStringList;
  i : integer;
  mAttachments: TNxCustomBusinessMonikerCollection;
begin
  result:='';
  mBO := AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
  try
    mBO.New;
    mBO.Prefill;
    if not NxIsBlank(AFrom) then
      mBO.SetFieldValueAsString('EmailAccount_ID',AFrom);
        mBO.SetFieldValueAsString('Firm_ID',mbo_source.GetFieldValueAsString('Firm_ID'));
        mBO.SetFieldValueAsString('FirmOffice_ID',mbo_source.GetFieldValueAsString('FirmOffice_ID'));
        mBO.SetFieldValueAsString('Person_ID',mbo_source.GetFieldValueAsString('Person_ID'));
    mBO.SetFieldValueAsString('Subject', ASubject);
    mBO.SetFieldValueAsInteger('BodySavedAs', 1);
    mBO.SetFieldValueAsString('Body', ABody);

    mBO.SetFieldValueAsInteger('SentState', 1);
    mBO.SetFieldValueAsString('Division_ID', mDivision_ID);
    mSL := TStringList.Create;
    try
      NxTokenToStrings(ATO, ';', mSL);
      for i := 0 to mSL.Count - 1 do begin
        mRecipient := mBO.GetCollectionMonikerForFieldCode(mBO.GetFieldCode('Recipients')).AddNewObject;
        mRecipient.SetFieldValueAsInteger('EmailType', 0);
        mRecipient.SetFieldValueAsString('email', mSL.Strings[i]);
      end;
    finally
      mSL.Free;
    end;

    //mSL := TStringList.Create;
    //try
      //NxTokenToStrings(mS_CopyEmail, ';', mSL);
      //for i := 0 to mSL.Count - 1 do begin
    //    mRecipient := mBO.GetCollectionMonikerForFieldCode(mBO.GetFieldCode('Recipients')).AddNewObject;
    //    mRecipient.SetFieldValueAsInteger('EmailType', 1);
    //    mRecipient.SetFieldValueAsString('email', 'archiv@lipoelastic.com');
        //mRecipient.SetFieldValueAsString('email', mSL.Strings[i]);
      //end;
    //finally
    //  mSL.Free;
    //end;

  // mSL := TStringList.Create;
  //  try
  //    NxTokenToStrings(mS_BccEmail, ';', mSL);
  //    for i := 0 to mSL.Count - 1 do begin
        mRecipient := mBO.GetCollectionMonikerForFieldCode(mBO.GetFieldCode('Recipients')).AddNewObject;
        mRecipient.SetFieldValueAsInteger('EmailType', 2);
        mRecipient.SetFieldValueAsString('email', 'mskacel@lipoelastic.com');
//        mRecipient.SetFieldValueAsString('email', mSL.Strings[i]);
  //    end;
  //  finally
  //    mSL.Free;
  //  end;

    if (afilename <> '') then begin
          mAttachments := mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Attachments'));
          TNxEmailSent(mbo).AttachFile(afilename);

    end;



    mbo.save;
   // NxShowSimpleMessage('Vytvořen email: ' + mbo.oid,nil);
    result:=mbo.oid;
 //   mSite.ShowDynForm('KJAGOM3EAOI45GTB45MXJQTD0S', Nil, Nil, False, 'DoEdit;'+mbo.oid);

       // NxShowSimpleMessage('Saved',nil)
    finally
       mbo.free;
    end;
end;



function APICallNewValue(mSO: TNxCustomBusinessObject; mTyp: string;mUrl: string;mJSON:string;mStatus:Boolean):string;
var
  mWinHTTP: Variant;
  AOS: TNxCustomObjectSpace;
begin
  AOS := mSO.ObjectSpace;
  try
         if GetHTTP(mWinHTTP) then begin
              mWinHTTP.Open(mTyp, mUrl );
             // NxShowSimpleMessage(mUrl + ' - ' + mJSON, nil);
              mWinHTTP.SetRequestHeader('Authorization', 'Basic QVBJX1N5bmNocm9uaXphY2U6YzNsdVkyaHliMjVwZW1GalpRPT0=');  //    mWinHTTP.SetRequestHeader('Content-Type', 'application/json; charset=CP1250'); //'); //mWinHTTP.SetRequestHeader('Accept', 'application/json; charset=UTF-8');
              mWinHTTP.Send(mJson);
              if mStatus then begin
                    result:= FloatToStr(mWinHTTP.Status) + ' - '+mWinHTTP.ResponseText + ' - ' + mWinHTTP.StatusText ;
              end else begin
                    result:= mWinHTTP.ResponseText;
              end;
        end;
      finally
      end;

end;


function APICallRest(mSO: TNxCustomBusinessObject; mTyp: string;mUrl: string;mHead: string;mID: string;mRequest:string;mStatus:Boolean):string;
var
  mWinHTTP: Variant;
  AOS: TNxCustomObjectSpace;
begin
  AOS := mSO.ObjectSpace;
    try
         if GetHTTP(mWinHTTP) then begin
              mWinHTTP.Open(mTyp, mUrl +mHead +mid);      //   NxShowSimpleMessage(mTyp + ' - ' +mUrl +mHead +mid + mRequest, nil);
              mWinHTTP.SetRequestHeader('Authorization', 'Basic QVBJX1N5bmNocm9uaXphY2U6YzNsdVkyaHliMjVwZW1GalpRPT0=');
              //    mWinHTTP.SetRequestHeader('Content-Type', 'application/json; charset=CP1250'); //');
              mWinHTTP.SetRequestHeader('Accept', '*/*');
              mWinHTTP.SetRequestHeader('Accept-Encoding', 'gzip, deflate, br');
              mWinHTTP.SetRequestHeader('Connection', 'keep-alive');

              mWinHTTP.Send(mRequest);
              if mStatus then begin
                    result:= FloatToStr(mWinHTTP.Status) + ' - '+mWinHTTP.ResponseText + ' - ' + mWinHTTP.StatusText ;
              end else begin
                    result:= mWinHTTP.ResponseText;
              end;
         end;
    finally
    end;
end;


function Validate_API(os:TNxCustomObjectSpace;mstring: string): String;
var
  i: integer;
  mr:tstringlist;
  mCheckDate:double;
  mrozdil:integer;
  mcislo:integer;
  mnasobek:integer;
  mAPIState:integer;
begin
            result:=mstring;
end;


    procedure xiSendmsg(AOS : TNxCustomObjectSpace;const ASubject : string; const ABody : string; ATo : string; AFrom : string = '');
 var
 mBO,aBO, mRecipient : TNxCustomBusinessObject;
  mSL : TStringList;
  i : integer;
 begin
// aBO:= aos.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
// try
//    abo.load(moid,nil);
        mBO := AOS.CreateObject('33XZARXR1BM4L55MOX54NTRBWG');
            try
                mBO.New;
                mBO.Prefill;
                    mBO.SetFieldValueAsString('SenderUser_ID',AFrom);
                    mBO.SetFieldValueAsString('MsgSubject', ASubject);
                    mBO.SetFieldValueAsString('MsgBody', ABody);
                    mBO.SetFieldValueAsDateTime('validtodate$date',now()+14);
                    mBO.SetFieldValueAsBoolean('DeleteAfterDeletingByAll',True);
                    mBO.SetFieldValueAsBoolean('ConfirmReading',False);
                    mSL := TStringList.Create;
                    try
                        NxTokenToStrings(ATO, ';', mSL);
                        for i := 0 to mSL.Count - 1 do begin
                            mRecipient := mBO.GetCollectionMonikerForFieldCode(mBO.GetFieldCode('Recipients')).AddNewObject;
                            mRecipient.SetFieldValueAsInteger('RecipientType', 0);
                            mRecipient.SetFieldValueAsString('SecurityUser_ID', Ato);
                        end;
                    finally
                        mSL.Free;
                    end;
                mBO.Save;
            finally
                mBO.Free;
            end;
//finally
//        abo.free;
//end;
end;




function GetDocQueryBatch(Self:TNxCustomBusinessObject;mDocType_ID,mDocqueue_ID,mFirm_ID,mFirmOffice_ID,mStore_ID,mDivision_ID:string):string;
var
i,ii:integer;
mQuery,mQueryID:string;
mMonRows,mMonBatch:TNxCustomBusinessMonikerCollection;
mid:string;
mPrice:double;
mxg:tstringlist;
mxa,mxb,mxc:tstringlist;
mcurrency_ID,mCountry_ID:string;
mtradetype:integer;
APath:string;
mStringReturn:string;
begin

 mtradetype:=self.GetFieldValueAsInteger('tradetype');
 mCurrency_ID:=self.GetFieldValueAsString('Currency_ID');
 mCountry_ID:=self.GetFieldValueAsString('Country_ID');


mMonRows := self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('ROWS'));
//          if true then begin // copy(self.GetFieldValueAsString('X_synchronizace_ID'),i+1,1)='1' then begin
                        mQuery:='{'  ;
                        mQuery:=mQuery +'"ID": "' +                                    Self.OID +'", '                                                            ;
//                          mQuery:=mQuery +'"DocumentType": "' +                         '20' +'", '                  ;
                          mQuery:=mQuery +'"Docqueue_ID": "' +                         mDocqueue_ID +'", '                  ;


                          mQuery:=mQuery +'"Firm_ID":"'  +                             mFirm_ID +'", '                              ;
                          //mQuery:=mQuery +'"Externalnumber":" ' +                      Self.GetFieldValueAsString('DisplayName') +'", '                  ;
                          mQuery:=mQuery +'"Description": "' +                         Self.GetFieldValueAsString('Description') +'", '                  ;


                           try

                                        if mMonRows.BusinessObject[0].GetFieldValueAsInteger('RowType')=3 then begin

                                               mxa:=tstringlist.create;
                                               try
                                                   self.ObjectSpace.SQLSelect('select ii.Currency_ID,ii.tradetype,ii.vatcountry_ID,(ii2.TAmount/ii2.quantity) COLLATE Czech_CS_AS from issuedinvoices2 ii2 join issuedinvoices ii on ii.id=ii2.parent_ID  where ProvideRow_ID =' + QuotedStr(mMonRows.BusinessObject[0].oid),mxa);
                                                   if mxa.count>0 then begin
                                                                     mCountry_ID:=copy(mxa.Strings[0],14,10);
                                                                    mcurrency_ID:=copy(mxa.Strings[0],1,10);
                                                                    mtradetype:=StrToInt(copy(mxa.Strings[0],12,1));
                                                   end else begin
                                                        mxb:=tstringlist.create;
                                                        try
                                                            self.ObjectSpace.SQLSelect('select ro.Currency_ID,ro.tradetype,ro.vatcountry_ID,(ro2.TAmount/ro2.quantity) COLLATE Czech_CS_AS from Receivedorders2 RO2 join Receivedorders RO on RO.id=RO2.parent_ID where ro2.ID =' + QuotedStr(mMonRows.BusinessObject[0].GetFieldValueAsString('ProvideRow_ID')),mxb);
                                                            if mxb.count>0 then begin

                                                                    mCountry_ID:=copy(mxb.Strings[0],14,10);
                                                                    mcurrency_ID:=copy(mxb.Strings[0],1,10);
                                                                    mtradetype:=StrToInt(copy(mxb.Strings[0],12,1));
                                                            end;
                                                        finally

                                                        end;

                                                   end;
                                               finally
                                                   mxa.free;
                                               end;
                                        end;


                                         finally

                                         end;

                          mQuery:=mQuery +'"tradetype": ' +                            IntToStr(mtradetype) +', '                  ;
                          mQuery:=mQuery +'"Currency_ID":"' +                         mCurrency_ID +'", '                  ;
                          mQuery:=mQuery +'"Country_ID": "' +                        mCountry_ID +'", '                  ;
















                          mQuery:=mQuery +'"Rows": [  ';
                        for i := 0 to mMonRows.Count-1 do begin
                                        mQuery:=mQuery +'{ ' ;
//                                        mQuery:=mQuery +'"id":"' +                            		  mMonRows.BusinessObject[i].GetFieldValueAsString('ID')+'", '   ;
                                        mQuery:=mQuery +'"PosIndex": ' +                            IntToStr(mMonRows.BusinessObject[i].GetFieldValueAsInteger('Posindex')) +', '                  ;
                                        mQuery:=mQuery +'"Rowtype": ' +                             IntToStr(mMonRows.BusinessObject[i].GetFieldValueAsInteger('Rowtype')) +', '                  ;
                                        mQuery:=mQuery +'"Text":"' +                            		mMonRows.BusinessObject[i].GetFieldValueAsString('Text')+'", ' ;
                                        mQuery:=mQuery +'"Store_ID":"' +                            mStore_ID+'", '   ;


                                          APath:='http://api.abra-cz.prod.ad.lipoelastic.com:82/Lipoelastic';
                                           mStringReturn:='';

                                                    mStringReturn:=APICallRest(Self,'POST',APath,'/Script/','NxApiLib/Lib/APIStorecard_ID',	mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID.code'),True);
                                                        if copy(mStringReturn,1,3)='200' then begin
                                                                mStringReturn:=copy(mStringReturn,7,10);
                                                            if trim(mStringReturn)<>'' then begin
                                                                    if mStringReturn<>mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID') then begin
                                                                            mQuery:=mQuery +'"Storecard_ID":"' +                        mStringReturn+'", '   ;
                                                                    end else begin
                                                                            mQuery:=mQuery +'"Storecard_ID":"' +                        mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID')+'", '   ;
                                                                    end;
                                                            end else begin
                                                               mQuery:=mQuery +'"Storecard_ID":"' +                        mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID')+'", '   ;
                                                            end;
                                                        end else begin
                                                            mQuery:=mQuery +'"Storecard_ID":"' +                        mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID')+'", '   ;
                                                        end;








                                        //if mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID')='~S00000C02' then begin
                                        //     mQuery:=mQuery +'"Storecard_ID":"' +                        '~000000G01' +'", '   ;
                                        //end else begin
                                        //     mQuery:=mQuery +'"Storecard_ID":"' +                        mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID')+'", '   ;
                                        //end;

                                        mQuery:=mQuery +'"X_StoreDocuments2_ID":"' +                  mMonRows.BusinessObject[i].oid+'", '   ;
                                        mQuery:=mQuery +'"X_ProvideRow_ID":"' +                  mMonRows.BusinessObject[i].GetFieldValueAsString('X_ProvideRow_ID')+'", '   ;



                                        mQuery:=mQuery +'"Quantity": ' +                            NxFloatToIBStr(mMonRows.BusinessObject[i].GetFieldValueAsFloat('Quantity')) +', '                  ;

                                        mQuery:=mQuery +'"Qunit":"' +                               mMonRows.BusinessObject[i].GetFieldValueAsString('Qunit')+'", '   ;




                                        mprice:=0;
                                        mprice:=mMonRows.BusinessObject[i].GetFieldValueAsFloat('Storecard_ID.X_Cena_skladova_SK')  ;



                                      try

                                        if mMonRows.BusinessObject[i].GetFieldValueAsInteger('RowType')=3 then begin

                                               mxa:=tstringlist.create;
                                               try
                                                   self.ObjectSpace.SQLSelect('select ii2.TAmount/ii2.quantity from issuedinvoices2 ii2 join issuedinvoices ii on ii.id=ii2.parent_ID  where ProvideRow_ID =' + QuotedStr(mMonRows.BusinessObject[i].oid),mxa);
                                                   if mxa.count>0 then begin
                                                        mprice:=NxIBStrToFloat(mxa.Strings[0]);

                                                   end else begin
                                                        mxb:=tstringlist.create;
                                                        try
                                                            self.ObjectSpace.SQLSelect('select ro2.TAmount/ro2.quantity from Receivedorders2 RO2 join Receivedorders RO on RO.id=RO2.parent_ID where ro2.ID =' + QuotedStr(mMonRows.BusinessObject[i].GetFieldValueAsString('ProvideRow_ID')),mxb);
                                                            if mxb.count>0 then begin
                                                                    mprice:=NxIBStrToFloat(mxb.Strings[0]);

                                                            end;
                                                        finally

                                                        end;

                                                   end;
                                               finally
                                                   mxa.free;
                                               end;
                                        end;


                                         finally

                                         end;

                                        mQuery:=mQuery +'"UnitPrice": ' +                           NxFloatToIBStr(mprice) +', '                  ;




//                                        mQuery:=mQuery +'"TotalPrice": ' +                          NxFloatToIBStr(mMonRows.BusinessObject[i].GetFieldValueAsFloat('TotalPrice')) +', '                  ;

//                                        mQuery:=mQuery +'"TAmount": ' +                             NxFloatToIBStr(mMonRows.BusinessObject[i].GetFieldValueAsFloat('TAmount')) +', '                  ;
//                                        mQuery:=mQuery +'"TAmountWithoutVAT": ' +                   NxFloatToIBStr(mMonRows.BusinessObject[i].GetFieldValueAsFloat('TAmountWithoutVAT')) +', '    ;
                                        mQuery:=mQuery +'"Division_ID":"' +                         mDivision_ID+'", '   ;
                                        mQuery:=mQuery +'"BusOrder_ID":"' +                         mMonRows.BusinessObject[i].GetFieldValueAsString('BusOrder_ID')+'", '   ;
                                        mQuery:=mQuery +'"BusProject_ID":"' +                       mMonRows.BusinessObject[i].GetFieldValueAsString('BusProject_ID')+'", '   ;
                                        mQuery:=mQuery +'"BusTransaction_ID":"' +                   mMonRows.BusinessObject[i].GetFieldValueAsString('BusTransaction_ID')+'", '   ;






                                        mQuery:=mQuery +  ' "docrowbatches": [ ' ;
                                        mMonBatch := mMonRows.BusinessObject[i].GetLoadedCollectionMonikerForFieldCode(mMonRows.BusinessObject[i].GetFieldCode('DocRowBatches'));
                                                  for ii := 0 to mMonBatch.Count-1 do begin
                                                       mQuery:=mQuery +'{ ' ;
                                                           mQuery:=mQuery +'"PosIndex": ' +                               IntToStr(mMonBatch.BusinessObject[ii].GetFieldValueAsInteger('Posindex')) +', '                  ;


                                                           mQueryID:='{'
                                                              + ' "class": "' + 'StoreBatches' +'",'
                                                                  +' "select": ["ID",],'
                                                                  + ' "where": " Name = ' + QuotedStr(mMonBatch.BusinessObject[ii].GetFieldValueAsString('storebatch_id.name'))
                                                                  +' " '
                                                                  +'}';
              //                NxShowSimpleMessage(mQueryID,nil);
                                                          mid:='';
                                                            mID:= copy(CallRestApi(Self,'Post',mTargetAPI + '/','query','',mQueryID),9,10);







                                                          IF mid='' THEN BEGIN
                                                                     mQuery:=mQuery +'"newbatch": ' +                      BoolToStr(True) +', '                  ;
                                                                     mQuery:=mQuery +'"newbatchname":"' +                 mMonBatch.BusinessObject[ii].GetFieldValueAsString('storebatch_id.name')+'", '   ;
                                                                     mQuery:=mQuery +'"newbatchspecification":"' +        mMonBatch.BusinessObject[ii].GetFieldValueAsString('storebatch_id.specification')+'", '   ;
                                                                     mQuery:=mQuery +'"newbatchcomment":"' +              mMonBatch.BusinessObject[ii].GetFieldValueAsString('storebatch_id.comment')+'", '   ;
                                                  //                   mQuery:=mQuery +'"newbatchexpirationdate$date":"' +  mMonBatch.BusinessObject[ii].GetFieldValueAsString('storebatch_id.expirationdate$date')+'", '   ;
                                                           end else begin
                                                                     mQuery:=mQuery +'"storebatch_id":"' +                mid+'", '   ;
                                                                     //mQuery:=mQuery +'"storesubbatch_id":"' +             mMonBatch.BusinessObject[ii].GetFieldValueAsString('storesubbatch_id')+'", '   ;
                                                           end;

                                                           mQuery:=mQuery +'"quantity": ' +                                NxFloatToIBStr(mMonBatch.BusinessObject[ii].GetFieldValueAsFloat('quantity')) +', '                  ;
                                                           mQuery:=mQuery +'"qunit":"' +                                  mMonBatch.BusinessObject[ii].GetFieldValueAsString('qunit')+'", '   ;
                                                           mQuery:=mQuery +' }, ';

                                                  end;
                                                  mQuery:=mQuery +' ], ';





                                        mQuery:=mQuery +' }, ';

                        end;
                               mQuery:=mQuery +' ] ';



                              mQuery:=mQuery +' } ';


//                      end;


    result:=mQuery;
end;



function CreateStorebatch(Self:TNxCustomBusinessObject;mtarget:string):string;
var
i:integer;
mQuery:string;

begin


//          if true then begin // copy(self.GetFieldValueAsString('X_synchronizace_ID'),i+1,1)='1' then begin
                        mQuery:='{'  ;
                        mQuery:=mQuery +'"ID": "' +                                    Self.OID +'", '                                                            ;


                       //mQuery:=mQuery +'"expirationdate$date": "' +                   Self.GetFieldValueAsDateTime('expirationdate$date') +'", '  ;
                        mQuery:=mQuery +'"hidden": ' +                                 BoolToStr(Self.GetFieldValueAsBoolean('hidden')) +', '       ;
                        mQuery:=mQuery +'"name": "' +                                  Self.GetFieldValueAsString('Name') +'", '                    ;
                        mQuery:=mQuery +'"note": "' +                                  Self.GetFieldValueAsString('note') +'", '                     ;
                        //mQuery:=mQuery +'"productiondate$date": "' +                   Self.GetFieldValueAsDateTime('productiondate$date') +'", '      ;
                        mQuery:=mQuery +'"serialnumber": ' +                           BoolToStr(Self.GetFieldValueAsBoolean('serialnumber')) +', '     ;
                        mQuery:=mQuery +'"specification": "' +                         Self.GetFieldValueAsString('specification') +'", '                ;
                        mQuery:=mQuery +'"storecard_id": "' +                          Self.GetFieldValueAsString('storecard_id') +'", '                  ;
                        mQuery:=mQuery +'"u_batch1_id": "' +                           Self.GetFieldValueAsString('u_batch1_id') +'", '                    ;
                        mQuery:=mQuery +'"u_batch2_id": "' +                           Self.GetFieldValueAsString('u_batch2_id') +'", '                     ;
                        mQuery:=mQuery +'"u_batch3_id": "' +                           Self.GetFieldValueAsString('u_batch3_id') +'", '                      ;
                        mQuery:=mQuery +'"x_mat1": "' +                                Self.GetFieldValueAsString('x_mat1') +'", '                            ;
                        mQuery:=mQuery +'"x_mat1_proc": ' +                            NxFloatToIBStr(Self.GetFieldValueAsFloat('x_mat1_proc')) +', '          ;
                        mQuery:=mQuery +'"x_mat2": "' +                                Self.GetFieldValueAsString('x_mat2') +'", '                              ;
                        mQuery:=mQuery +'"x_mat2_proc": "' +                           NxFloatToIBStr(Self.GetFieldValueAsFloat('x_mat2_proc')) +', '  ;
                        mQuery:=mQuery +'"x_mat3": "' +                                Self.GetFieldValueAsString('x_mat3') +'", '                      ;
                        mQuery:=mQuery +'"x_mat3_proc": "' +                           NxFloatToIBStr(Self.GetFieldValueAsFloat('x_mat3_proc')) +', '    ;
                        mQuery:=mQuery +'"x_mat4": "' +                                Self.GetFieldValueAsString('x_mat4') +'", '                        ;
                        mQuery:=mQuery +'"x_mat4_proc": "' +                           NxFloatToIBStr(Self.GetFieldValueAsFloat('x_mat4_proc')) +', '      ;
                        mQuery:=mQuery +'"x_mat5": "' +                                Self.GetFieldValueAsString('x_mat5') +'", '                          ;
                        mQuery:=mQuery +'"x_mat5_proc": "' +                           NxFloatToIBStr(Self.GetFieldValueAsFloat('x_mat5_proc')) +', '        ;
                        mQuery:=mQuery +'"x_mat6": "' +                                Self.GetFieldValueAsString('x_mat6') +'", '                            ;
                        mQuery:=mQuery +'"x_mat6_proc": "' +                           NxFloatToIBStr(Self.GetFieldValueAsFloat('x_mat6_proc')) +', '          ;
                        mQuery:=mQuery +'"x_quantity": "' +                            NxFloatToIBStr(Self.GetFieldValueAsFloat('x_quantity')) +', '            ;
                        mQuery:=mQuery +'"x_specifikace_order": "' +                   Self.GetFieldValueAsString('x_specifikace_order') +'", '                  ;
                        mQuery:=mQuery +'"x_pristup": "' +                             Self.GetFieldValueAsString('x_pristup') +'", ' +'", '            ;
                        mQuery:=mQuery +'"x_parent_id": "' +                           Self.GetFieldValueAsString('x_parent_id') +'", ' +'", '  ;

                              mQuery:=mQuery +' } ';



//                      end;


    result:=mQuery;
end;



function GetDocQuery_Path(Self:TNxCustomBusinessObject;mDocqueue_ID,mFirm_ID,mFirmOffice_ID,mStore_ID,mDivision_ID,mDocumentType:string;Apath:string):string;
var
i:integer;
mQuery:string;
mMonRows:TNxCustomBusinessMonikerCollection;
mprice:double;
mStoreCard_ID:string;
mStringReturn:String ;
begin

mMonRows := self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('ROWS'));
//          if true then begin // copy(self.GetFieldValueAsString('X_synchronizace_ID'),i+1,1)='1' then begin
                        mQuery:='{'  ;
                        mQuery:=mQuery +'"ID": "' +                                    Self.OID +'", '                                                            ;
                          mQuery:=mQuery +'"Docqueue_ID": "' +                         mDocqueue_ID +'", '                  ;


                          if mDocumentType='RO' then begin
                                mQuery:=mQuery +'"X_Termin_dodani":"' +                       FormatDateTime('YYYY-MM-DD',Self.GetFieldValueAsDateTime('X_datum_dodani')) +'", '                  ;
                          end;
                          if mDocumentType='OV' then begin
                                mQuery:=mQuery +'"X_datum_dodani":"' +                       FormatDateTime('YYYY-MM-DD',Self.GetFieldValueAsDateTime('X_datum_dodani')) +'", '                  ;
                          end;

                          mQuery:=mQuery +'"X_Poznam_exp": "' +                         Self.GetFieldValueAsString('X_Poznam_exp_ext') +'", '                  ;
                          mQuery:=mQuery +'"X_Poznam_exp_ext": "' +                         Self.GetFieldValueAsString('X_Poznam_exp') +'", '                  ;

                          mQuery:=mQuery +'"Firm_ID":"'  +                             mFirm_ID +'", '                              ;
                              mQuery:=mQuery +'"tradetype": ' +                            IntToStr(Self.GetFieldValueAsInteger('tradetype')) +', '                  ;
                              mQuery:=mQuery +'"Country_ID": "' +                          '00000SK000' +'", '                  ;
                              mQuery:=mQuery +'"IntrastatDeliveryTerm_ID":"' +                        '3001000000' +'", '                  ;
                              mQuery:=mQuery +'"IntrastatTransactionType_ID":"' +                        '0101000000' +'", '                  ;
                              mQuery:=mQuery +'"IntrastatTransportationType_ID":"' +                         '2000000000' +'", '                  ;



                         if NxIsBlank(Self.GetFieldValueAsString('X_ExternalDocument')) or (trim(Self.GetFieldValueAsString('X_ExternalDocument'))='0') then begin
                              mQuery:=mQuery +'"X_ExternalDocument": "' +                         Self.DisplayName +'", ';
                          end else begin
                              mQuery:=mQuery +'"X_ExternalDocument": "' +                         Self.GetFieldValueAsString('X_ExternalDocument') +'", ';
                          end;




                          if ((mDocumentType='IO') or  (mDocumentType='RO')) then begin
                               mQuery:=mQuery +'"Confirmed":"' +                         BoolToStr(True)+'", '    ;
                               mQuery:=mQuery +'"Currency_ID":"' +                         Self.GetFieldValueAsString('Currency_ID') +'", '                  ;
                               try
                                       if NxIsBlank(Self.GetFieldValueAsString('X_Identifikace'))  then begin
                                          mQuery:=mQuery +'"X_Identifikace": "' +                         Self.GetFieldValueAsString('Firm_ID.Name') +'", ';
                                       end else begin
                                           mQuery:=mQuery +'"X_Identifikace": "' +                         Self.GetFieldValueAsString('X_Identifikace') +'", ';
                                       end;

                                       if NxIsBlank(Self.GetFieldValueAsString('ExternalNumber'))  then begin
                                          mQuery:=mQuery +'"ExternalNumber": "' +                         Self.DisplayName +'", ';
                                       end else begin
                                          mQuery:=mQuery +'"ExternalNumber": "' +                         Self.GetFieldValueAsString('ExternalNumber') +'", ';
                                       end;

                               finally

                               end;

                          end;
                          //mQuery:=mQuery +'"DocumentDiscount":" ' + NxFloatToIBStr(Self.GetFieldValueAsFloat('DocumentDiscount')) + '", '                  ;
                          try
                          mQuery:=mQuery +'"Description": "' +                         Self.GetFieldValueAsString('Description') +'", '                  ;
                          finally end;


                          try
                              mQuery:=mQuery +'"X_poznamka": "' +                         Self.GetFieldValueAsString('X_poznamka') +'", '                  ;
                          finally end;


                      //    mQuery:=mQuery +'"Country_ID":" ' +                      Self.GetFieldValueAsString('Country_ID') +'", '                  ;

                    //      if (mDocumentType<>'RO') and (mDocumentType<>'IO') then begin

                    //          mQuery:=mQuery +'"tradetype": ' +                            IntToStr(Self.GetFieldValueAsInteger('tradetype')) +', '                  ;
                    //          mQuery:=mQuery +'"IntrastatDeliveryTerm_ID":"' +                         Self.GetFieldValueAsString('IntrastatDeliveryTerm_ID') +'", '                  ;
                    //          mQuery:=mQuery +'"IntrastatTransactionType_ID":"' +                         Self.GetFieldValueAsString('IntrastatTransactionType_ID') +'", '                  ;
                    //          mQuery:=mQuery +'"IntrastatTransportationType_ID":"' +                         Self.GetFieldValueAsString('IntrastatTransportationType_ID') +'", '                  ;
                    //      end else begin
                    //          mQuery:=mQuery +'"tradetype": 0, '
                    //
                    //      end;
                          if (mDocumentType='IO') then begin

                          //     mQuery:=mQuery +'"WithPrices":"' +                         BoolToStr(Self.GetFieldValueAsBoolean('WithPrices'))+'", '    ;                 // ": false,
                          end;
                          //mQuery:=mQuery +'"IntrastatDeliveryTerm_ID": "1000000101", '                  ;
                          //mQuery:=mQuery +'"IntrastatTransactionType_ID": "1001000000", '                  ;
                          //mQuery:=mQuery +'"IntrastatTransportationType_ID": "2000000000", '                  ;

                          //NxShowSimpleMessage(copy(mTargetList.strings[i],21,1),nil);

                          mQuery:=mQuery +'"Rows": [  ';
                        for i := 0 to mMonRows.Count-1 do begin
                                        mQuery:=mQuery +'{ ' ;
//                                        mQuery:=mQuery +'"id":"' +                            		  mMonRows.BusinessObject[i].GetFieldValueAsString('ID')+'", '   ;
                                        mQuery:=mQuery +'"PosIndex": ' +                            IntToStr(mMonRows.BusinessObject[i].GetFieldValueAsInteger('Posindex')) +', '                  ;
                                        mQuery:=mQuery +'"Rowtype": ' +                             IntToStr(mMonRows.BusinessObject[i].GetFieldValueAsInteger('Rowtype')) +', '                  ;
                                        mQuery:=mQuery +'"Text":"' +                            		mMonRows.BusinessObject[i].GetFieldValueAsString('Text')+'", ' ;
                                        mQuery:=mQuery +'"Store_ID":"' +                            mStore_ID+'", '   ;


                                           mStringReturn:='';

                                                    mStringReturn:=APICallRest(Self,'POST',APath,'Script/','NxApiLib/Lib/APIStorecard_ID',	mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID.code'),True);
                                                        if copy(mStringReturn,1,3)='200' then begin
                                                                mStringReturn:=copy(mStringReturn,7,10);
                                                            if NxCharPos(' ',mStringReturn)>0 then begin
                                                                 mQuery:=mQuery +'"Storecard_ID":"' +                        mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID')+'", '   ;
                                                            end else begin
                                                                    if mStringReturn<>mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID') then begin
                                                                            mQuery:=mQuery +'"Storecard_ID":"' +                        mStringReturn+'", '   ;
                                                                    end else begin
                                                                            mQuery:=mQuery +'"Storecard_ID":"' +                        mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID')+'", '   ;
                                                                    end;
                                                            end;
                                                        end else begin
                                                            mQuery:=mQuery +'"Storecard_ID":"' +                        mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID')+'", '   ;
                                                        end;









                                       // if mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID')='~S00000C02' then begin
                                       //      mQuery:=mQuery +'"Storecard_ID":"' +                        '~000000G01' +'", '   ;
                                       // end else begin
                                       //      mQuery:=mQuery +'"Storecard_ID":"' +                        mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID')+'", '   ;
                                       // end;

                                        mQuery:=mQuery +'"Quantity": ' +                            NxFloatToIBStr(mMonRows.BusinessObject[i].GetFieldValueAsFloat('Quantity')) +', '                  ;

                                        mQuery:=mQuery +'"Qunit":"' +                               mMonRows.BusinessObject[i].GetFieldValueAsString('Qunit')+'", '   ;
                                        mQuery:=mQuery +'"DeliveryDate$DATE":"' +FormatDateTime('YYYY-MM-DD',mMonRows.BusinessObject[i].GetFieldValueAsDateTime('DeliveryDate$DATE'))+'", '                  ;
//                                        mTargetAPI + '/qrexpr'
//                                      {
//                                            	"expr" : "NxGetStoreCardUnitPriceDef(mfirm_ID,mStore_ID,mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID'),'5100000101',mMonRows.BusinessObject[i].GetFieldValueAsString('Qunit'),False,'0000CZK000',Date)"
//                                        }
                                        // cena z dokladu
                                       // mQuery:=mQuery +'"UnitPrice": ' +                           NxFloatToIBStr(mMonRows.BusinessObject[i].GetFieldValueAsFloat('UnitPrice') ) +', '                  ;
                                       // mQuery:=mQuery +'"TotalPrice": ' +                          NxFloatToIBStr(mMonRows.BusinessObject[i].GetFieldValueAsFloat('TotalPrice')) +', '                  ;

                                        //mQuery:=mQuery +'"TAmount": ' +                             NxFloatToIBStr(mMonRows.BusinessObject[i].GetFieldValueAsFloat('TAmountWithoutVAT')) +', '                  ;
                                        //mQuery:=mQuery +'"TAmountWithoutVAT": ' +                   NxFloatToIBStr(mMonRows.BusinessObject[i].GetFieldValueAsFloat('TAmountWithoutVAT')) +', '    ;
                                        mQuery:=mQuery +'"Division_ID":"' +                         mDivision_ID+'", '   ;
                                        mQuery:=mQuery +'"BusOrder_ID":"' +                         mMonRows.BusinessObject[i].GetFieldValueAsString('BusOrder_ID')+'", '   ;
                                       // mquery:=mquery +'"DeliveryDate$DATE":' +NxFloatToIBStr(Self.GetFieldValueAsDateTime('DeliveryDate$DATE')) +', ';
                                        mQuery:=mQuery +'"BusTransaction_ID":"' +                   mMonRows.BusinessObject[i].GetFieldValueAsString('BusTransaction_ID')+'", '   ;
                                        mQuery:=mQuery +'"BusProject_ID":"' +                       mMonRows.BusinessObject[i].GetFieldValueAsString('BusProject_ID')+'", '   ;
                                        mQuery:=mQuery +'"X_ProvideRow_ID":"' +                   mMonRows.BusinessObject[i].GetFieldValueAsString('X_ProvideRow_ID')+'", '   ;

                                        //if (mDocumentType='RO') or (mDocumentType<>'IO') then begin
                                             mQuery:=mQuery +'"X_specifikace_id":"' +                   mMonRows.BusinessObject[i].GetFieldValueAsString('X_specifikace_id')+'", '   ;
                                             mQuery:=mQuery +'"X_ExternalSpecification":"' +                   mMonRows.BusinessObject[i].GetFieldValueAsString('X_ExternalSpecification')+'", '   ;
                                        //end;


                                        mQuery:=mQuery +' }, ';

                        end;
                               mQuery:=mQuery +' ] ';

                              mQuery:=mQuery +' } ';


//                      end;


    result:=mQuery;
end;





function GetDocQuery(Self:TNxCustomBusinessObject;mDocqueue_ID,mFirm_ID,mFirmOffice_ID,mStore_ID,mDivision_ID,mDocumentType:string):string;
var
i:integer;
mQuery:string;
mMonRows:TNxCustomBusinessMonikerCollection;
mprice:double;
mStoreCard_ID:string;
begin

mMonRows := self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('ROWS'));
//          if true then begin // copy(self.GetFieldValueAsString('X_synchronizace_ID'),i+1,1)='1' then begin
                        mQuery:='{'  ;
                        mQuery:=mQuery +'"ID": "' +                                    Self.OID +'", '                                                            ;
                          mQuery:=mQuery +'"Docqueue_ID": "' +                         mDocqueue_ID +'", '                  ;


                          if mDocumentType='RO' then begin
                                mQuery:=mQuery +'"X_Termin_dodani":"' +                       FormatDateTime('YYYY-MM-DD',Self.GetFieldValueAsDateTime('X_datum_dodani')) +'", '                  ;
                          end;
                          if mDocumentType='OV' then begin
                                mQuery:=mQuery +'"X_datum_dodani":"' +                       FormatDateTime('YYYY-MM-DD',Self.GetFieldValueAsDateTime('X_datum_dodani')) +'", '                  ;
                          end;

                          mQuery:=mQuery +'"X_Poznam_exp": "' +                         Self.GetFieldValueAsString('X_Poznam_exp_ext') +'", '                  ;
                          mQuery:=mQuery +'"X_Poznam_exp_ext": "' +                         Self.GetFieldValueAsString('X_Poznam_exp') +'", '                  ;

                          mQuery:=mQuery +'"Firm_ID":"'  +                             mFirm_ID +'", '                              ;
                              mQuery:=mQuery +'"tradetype": ' +                            IntToStr(Self.GetFieldValueAsInteger('tradetype')) +', '                  ;
                              mQuery:=mQuery +'"Country_ID": "' +                          '00000SK000' +'", '                  ;
                              mQuery:=mQuery +'"IntrastatDeliveryTerm_ID":"' +                        '3001000000' +'", '                  ;
                              mQuery:=mQuery +'"IntrastatTransactionType_ID":"' +                        '0101000000' +'", '                  ;
                              mQuery:=mQuery +'"IntrastatTransportationType_ID":"' +                         '2000000000' +'", '                  ;



                         if NxIsBlank(Self.GetFieldValueAsString('X_ExternalDocument')) or (trim(Self.GetFieldValueAsString('X_ExternalDocument'))='0') then begin
                              mQuery:=mQuery +'"X_ExternalDocument": "' +                         Self.DisplayName +'", ';
                          end else begin
                              mQuery:=mQuery +'"X_ExternalDocument": "' +                         Self.GetFieldValueAsString('X_ExternalDocument') +'", ';
                          end;




                          if ((mDocumentType='IO') or  (mDocumentType='RO')) then begin
                               mQuery:=mQuery +'"Confirmed":"' +                         BoolToStr(True)+'", '    ;
                               mQuery:=mQuery +'"Currency_ID":"' +                         Self.GetFieldValueAsString('Currency_ID') +'", '                  ;
                               try
                                       if NxIsBlank(Self.GetFieldValueAsString('X_Identifikace'))  then begin
                                          mQuery:=mQuery +'"X_Identifikace": "' +                         Self.GetFieldValueAsString('Firm_ID.Name') +'", ';
                                       end else begin
                                           mQuery:=mQuery +'"X_Identifikace": "' +                         Self.GetFieldValueAsString('X_Identifikace') +'", ';
                                       end;

                                       if NxIsBlank(Self.GetFieldValueAsString('ExternalNumber'))  then begin
                                          mQuery:=mQuery +'"ExternalNumber": "' +                         Self.DisplayName +'", ';
                                       end else begin
                                          mQuery:=mQuery +'"ExternalNumber": "' +                         Self.GetFieldValueAsString('ExternalNumber') +'", ';
                                       end;

                               finally

                               end;

                          end;
                          //mQuery:=mQuery +'"DocumentDiscount":" ' + NxFloatToIBStr(Self.GetFieldValueAsFloat('DocumentDiscount')) + '", '                  ;
                          try
                          mQuery:=mQuery +'"Description": "' +                         Self.GetFieldValueAsString('Description') +'", '                  ;
                          finally end;


                          try
                              mQuery:=mQuery +'"X_poznamka": "' +                         Self.GetFieldValueAsString('X_poznamka') +'", '                  ;
                          finally end;


                      //    mQuery:=mQuery +'"Country_ID":" ' +                      Self.GetFieldValueAsString('Country_ID') +'", '                  ;

                    //      if (mDocumentType<>'RO') and (mDocumentType<>'IO') then begin

                    //          mQuery:=mQuery +'"tradetype": ' +                            IntToStr(Self.GetFieldValueAsInteger('tradetype')) +', '                  ;
                    //          mQuery:=mQuery +'"IntrastatDeliveryTerm_ID":"' +                         Self.GetFieldValueAsString('IntrastatDeliveryTerm_ID') +'", '                  ;
                    //          mQuery:=mQuery +'"IntrastatTransactionType_ID":"' +                         Self.GetFieldValueAsString('IntrastatTransactionType_ID') +'", '                  ;
                    //          mQuery:=mQuery +'"IntrastatTransportationType_ID":"' +                         Self.GetFieldValueAsString('IntrastatTransportationType_ID') +'", '                  ;
                    //      end else begin
                    //          mQuery:=mQuery +'"tradetype": 0, '
                    //
                    //      end;
                          if (mDocumentType='IO') then begin

                          //     mQuery:=mQuery +'"WithPrices":"' +                         BoolToStr(Self.GetFieldValueAsBoolean('WithPrices'))+'", '    ;                 // ": false,
                          end;
                          //mQuery:=mQuery +'"IntrastatDeliveryTerm_ID": "1000000101", '                  ;
                          //mQuery:=mQuery +'"IntrastatTransactionType_ID": "1001000000", '                  ;
                          //mQuery:=mQuery +'"IntrastatTransportationType_ID": "2000000000", '                  ;

                          //NxShowSimpleMessage(copy(mTargetList.strings[i],21,1),nil);

                          mQuery:=mQuery +'"Rows": [  ';
                        for i := 0 to mMonRows.Count-1 do begin
                                        mQuery:=mQuery +'{ ' ;
//                                        mQuery:=mQuery +'"id":"' +                            		  mMonRows.BusinessObject[i].GetFieldValueAsString('ID')+'", '   ;
                                        mQuery:=mQuery +'"PosIndex": ' +                            IntToStr(mMonRows.BusinessObject[i].GetFieldValueAsInteger('Posindex')) +', '                  ;
                                        mQuery:=mQuery +'"Rowtype": ' +                             IntToStr(mMonRows.BusinessObject[i].GetFieldValueAsInteger('Rowtype')) +', '                  ;
                                        mQuery:=mQuery +'"Text":"' +                            		mMonRows.BusinessObject[i].GetFieldValueAsString('Text')+'", ' ;
                                        mQuery:=mQuery +'"Store_ID":"' +                            mStore_ID+'", '   ;


                                        if mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID')='~S00000C02' then begin
                                             mQuery:=mQuery +'"Storecard_ID":"' +                        '~000000G01' +'", '   ;
                                        end else begin
                                             mQuery:=mQuery +'"Storecard_ID":"' +                        mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID')+'", '   ;
                                        end;

                                        mQuery:=mQuery +'"Quantity": ' +                            NxFloatToIBStr(mMonRows.BusinessObject[i].GetFieldValueAsFloat('Quantity')) +', '                  ;

                                        mQuery:=mQuery +'"Qunit":"' +                               mMonRows.BusinessObject[i].GetFieldValueAsString('Qunit')+'", '   ;
                                        mQuery:=mQuery +'"DeliveryDate$DATE":"' +FormatDateTime('YYYY-MM-DD',mMonRows.BusinessObject[i].GetFieldValueAsDateTime('DeliveryDate$DATE'))+'", '                  ;
//                                        mTargetAPI + '/qrexpr'
//                                      {
//                                            	"expr" : "NxGetStoreCardUnitPriceDef(mfirm_ID,mStore_ID,mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID'),'5100000101',mMonRows.BusinessObject[i].GetFieldValueAsString('Qunit'),False,'0000CZK000',Date)"
//                                        }
                                        // cena z dokladu
                                       // mQuery:=mQuery +'"UnitPrice": ' +                           NxFloatToIBStr(mMonRows.BusinessObject[i].GetFieldValueAsFloat('UnitPrice') ) +', '                  ;
                                       // mQuery:=mQuery +'"TotalPrice": ' +                          NxFloatToIBStr(mMonRows.BusinessObject[i].GetFieldValueAsFloat('TotalPrice')) +', '                  ;

                                        //mQuery:=mQuery +'"TAmount": ' +                             NxFloatToIBStr(mMonRows.BusinessObject[i].GetFieldValueAsFloat('TAmountWithoutVAT')) +', '                  ;
                                        //mQuery:=mQuery +'"TAmountWithoutVAT": ' +                   NxFloatToIBStr(mMonRows.BusinessObject[i].GetFieldValueAsFloat('TAmountWithoutVAT')) +', '    ;
                                        mQuery:=mQuery +'"Division_ID":"' +                         mDivision_ID+'", '   ;
                                        mQuery:=mQuery +'"BusOrder_ID":"' +                         mMonRows.BusinessObject[i].GetFieldValueAsString('BusOrder_ID')+'", '   ;
                                       // mquery:=mquery +'"DeliveryDate$DATE":' +NxFloatToIBStr(Self.GetFieldValueAsDateTime('DeliveryDate$DATE')) +', ';
                                        mQuery:=mQuery +'"BusTransaction_ID":"' +                   mMonRows.BusinessObject[i].GetFieldValueAsString('BusTransaction_ID')+'", '   ;
                                        mQuery:=mQuery +'"BusProject_ID":"' +                       mMonRows.BusinessObject[i].GetFieldValueAsString('BusProject_ID')+'", '   ;
                                        mQuery:=mQuery +'"X_ProvideRow_ID":"' +                   mMonRows.BusinessObject[i].GetFieldValueAsString('X_ProvideRow_ID')+'", '   ;

                                        //if (mDocumentType='RO') or (mDocumentType<>'IO') then begin
                                             mQuery:=mQuery +'"X_specifikace_id":"' +                   mMonRows.BusinessObject[i].GetFieldValueAsString('X_specifikace_id')+'", '   ;
                                             mQuery:=mQuery +'"X_ExternalSpecification":"' +                   mMonRows.BusinessObject[i].GetFieldValueAsString('X_ExternalSpecification')+'", '   ;
                                        //end;


                                        mQuery:=mQuery +' }, ';

                        end;
                               mQuery:=mQuery +' ] ';

                              mQuery:=mQuery +' } ';


//                      end;


    result:=mQuery;
end;


function Parsevalue1( AData : string; ASeparator: string): tstringlist;
// rozdělení hodnot pro import
var
    mStr, mToken : string;
    mPos, i : integer;
    mList:tstringlist;
begin
    mList:=tstringlist.create;
    mStr := AData;
    try
        for i := 0 to NxCharCount(ASeparator,mStr)  do begin
            mPos := AnsiPos(ASeparator, mStr);
            if mPos = 0 then mPos := Length(mStr) + 1;
                mList.Add(NxLeft(mStr, mPos - 1));
                mStr := copy(mStr, mPos +Length(ASeparator), Length(mStr) - mPos);
         end;
           result:=mlist;
     finally
        mList.free;
     end;
end;


function POST_APISQL_ID(AContext: TNxContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
	mParams: TNxParameters;
	mApplication: Variant;
	mCond: TNxDynSQLConditionKind;
	mDynSQL, mDataset: Variant;
	mResult: Double;
	mInfoType: String;
  mType,mField,mTable,mWhere,mGroupBy,mOrderBy:string;
  mSMSQL:string;
  mr,mFields,mValues:TStringList;
  msBody:string;
  xxx:string;
  i, iField,iValue,ax:integer;
  a:string;
  mSeparator:string;
  mString:string;
  mSQL:string;
begin
  mSQL:='';
  mSQL := AInput.S['MSQL'];


//  mSeparator:='|';
//  xxx:=ReplaceText(mField,',','+' + quotedstr(mSeparator) + '+');

  if not NxIsBlank(mSQL) then begin

          mr:=TStringList.create;
          try

                AContext.sqlselect(mSQL,mr);

              msbody:='[' ;

                //msbody:=msbody + '[';

                                               for i:=0 to mr.count-1 do begin
                                                  msbody:=msbody + ' { ' ;

                                                              msbody:=msbody + '"ID" : "' + mr.strings[i] + '"' ;


                                                 msbody:=msbody + ' } ' ;
                                                 if i<mr.count-1 then msbody:=msbody + ',';
                                               end;

              //   msbody:=msbody + ']' ;

               msbody:=msbody + ']' ;

      result := TJSONSuperObject.ParseString(msbody, True);

          finally
              mr.free;
          end;

      end;



end;








function POST_APISQL(AContext: TNxContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
	mParams: TNxParameters;
	mApplication: Variant;
	mCond: TNxDynSQLConditionKind;
	mDynSQL, mDataset: Variant;
	mResult: Double;
	mInfoType: String;
  mType,mField,mTable,mWhere,mGroupBy,mOrderBy:string;
  mSMSQL:string;
  mr,mFields,mValues:TStringList;
  msBody:string;
  xxx:string;
  i, iField,iValue,ax:integer;
  a:string;
  mSeparator:string;
  mString:string;
begin
	mType := AInput.S['Type'];
  mField := AInput.S['Field'];
  mTable := AInput.S['Table'];
  mWhere := AInput.S['Where'];
  mGroupBy := AInput.S['Group by'];
  mOrderBy := AInput.S['Order by'];

  result:=TJSONSuperObject.create;
  mSMSQL:='';
  mSBody:='';

  mSeparator:='|';
  xxx:=ReplaceText(mField,',','+' + quotedstr(mSeparator) + '+');

  if not NxIsBlank(mType) then begin
      if mType='SELECT' then begin

          mSMSQL:=mType + ' ' + xxx + ' FROM '  + mTable ;
                if trim(mWhere)<>'' then mSMSQL:=mSMSQL + ' WHERE ' + mWhere;
                if trim(mGroupBy)<>'' then mSMSQL:=mSMSQL + ' GroupBy ' + mGroupBy;
                if trim(mOrderBy)<>'' then mSMSQL:=mSMSQL + ' Order BY ' + mOrderBy;

          mr:=TStringList.create;
          try

                AContext.sqlselect(mSMSQL,mr);

              msbody:='[' ;
                msbody:=msbody + '{';
                MSMSQL:=mType + ' ' + mField + ' FROM '  + mTable ;
                if trim(mWhere)<>'' then mSMSQL:=mSMSQL + ' WHERE ' + mWhere;
                if trim(mGroupBy)<>'' then mSMSQL:=mSMSQL + ' GroupBy ' + mGroupBy;
                if trim(mOrderBy)<>'' then mSMSQL:=mSMSQL + ' Order BY ' + mOrderBy;

                                 msbody:=msbody + '"Pocet" : "' + inttostr(mr.count) + '",' ;
                                 msbody:=msbody + '"Dotaz SQL" : "' + mSMSQL + '", ' ;
                                       mFields:=TStringList.create;
                                       try
                                       mFields:=Parsevalue1(mField,',');
                                             msbody:=msbody + '"Data" : [   ' ;
                                               for i:=0 to mr.count-1 do begin


                                                 msbody:=msbody + ' { ' ;
                                                      msbody:=msbody + '"' + 'Value' + '" : "' + mr.strings[0] + '",' ;
                                                           for ifield:=0 to mFields.count-1 do begin
                                                              if (trim(mFields.strings[ifield])<>'name')  then msbody:=msbody + '"' + mFields.strings[ifield] + '" : "' + mFields.strings[ifield] + '"' ;
                                                              if ifield<mFields.count-1  then msbody:=msbody + ',';
                                                           end;

                                                 msbody:=msbody + ' } ' ;
                                                 if i<mr.count-1 then msbody:=msbody + ',';


                                               end;

                                             msbody:=msbody + '  ] ' ;
                                       finally
                                          mFields.free;
                                       end;

                msbody:=msbody + '}';
               msbody:=msbody + ']' ;

      result := TJSONSuperObject.ParseString(msbody, True);

          finally
              mr.free;
          end;

      end;

	end else begin
		RaiseException('Missing param info_type.');
	end;


end;






function POST_APIDecodeDatamatrix(AContext: TNxContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
  msBody:string;
  mDatamatrix:string;
  mStorecard_ID , mStorebatch_ID,mStore_id,mStore:string;
  mQuantity,mQuantityCard,mQuantityBatch:string;
  mvalue:tstringlist;
  mstring:string;
  mBO:TNxCustomBusinessObject;
  mr:tstringlist;
  xxx_help:string;
  mDoc_ID,mRow_ID:string;
begin

  mDatamatrix := '';
	mStore := '';
  mStore_id:='';
  try
      mDatamatrix := AInput.S['Datamatrix'];
  finally
  end;

  try
     mStore := AInput.S['Store'];
  finally
  end;

  if mstore<>'' then begin
      mr:=tstringlist.create;
      try
           AContext.GetObjectSpace.SQLSelect('select ID COLLATE Czech_CS_AS from Stores where code= ' + quotedstr(mStore),mr);
           if mr.count>0 then begin
               mStore_id:=mr.Strings[0];
           end;
      finally
          mr.free;
      end;
  end;



  result:=TJSONSuperObject.create;

  xxx_help:= mstring;
  mStorecard_ID:='';
  mStorebatch_ID:='';
  mQuantity:='';
  mQuantityCard:='';
  mQuantityBatch:='';
  mStore_ID:='';

  mStore_ID:=mstore ;
  mDoc_ID:='';
  mRow_ID:='';






  if (mDatamatrix<>'') and (copy(trim(mDatamatrix),1,1)<>'{') then begin

         mstring:= DatamatrixDecodeBatches(AContext.GetObjectSpace,mDatamatrix);
         mvalue:=tstringlist.create;
              try

                    mvalue:=fnParsevalue(mstring,';');

                     if trim(mvalue.Strings[2])<>'' then begin
                                     mStore:=mstore_id;
                                     mStoreBatch_ID:=trim(mvalue.Strings[2]);
                                     mStoreCard_ID:=trim(mvalue.Strings[1]);
                                     mQuantity:= trim(mvalue.Strings[3]);
                              try
                                    if mvalue.count>=7 then begin

                                           mDoc_ID:=mvalue.Strings[4];
                                           mRow_ID:=mvalue.Strings[5];
                                           mStore_ID:=mvalue.Strings[6];
                                    end;
                              finally

                              end;
                     end;
               finally
                   mvalue.free;
               end;

               if copy(mDatamatrix,1,3)='MAT' then mStorebatch_ID:= AContext.GetObjectSpace.SQLSelectFirstAsString('Select id from Storebatches where name=' + quotedstr(mDatamatrix))    ;
       end;


  if mDatamatrix='' then begin
          try
                if uppercase(trim(AInput.S['type']))='VP' then begin
                    mStore:=mstore_id;
                    mStorecard_ID:= AContext.SQLSelectFirstAsString('Select id from Storecards where EAN=' + quotedstr(AInput.S['ean']))    ;
                    mStorebatch_ID:= AContext.SQLSelectFirstAsString('Select SB.id from Storebatches SB where SB.name=' + quotedstr(AInput.S['batch']) + ' AND SB.StoreCard_ID=' + quotedstr(mStorecard_ID))    ;

                    mQuantity:=NxFloatToIBStr(AInput.D['quantity']);
                    //Result.S['Storebatches']:=mStorebatch_ID;
                    //Result.S['Storecards']:=mStorebatch_ID;

                    //Result.S['SQL_Storebatches']:='Select id from Storebatches where name=' + quotedstr(AInput.S['batch']);
                    //Result.S['SQL_Storecards']:='Select id from Storecards where EAN=' + quotedstr(AInput.S['ean']);
                    //Result.S['mBatchquantity']:=NxFloatToIBStr(AInput.D['quantity']);
                end;
                if uppercase(trim(AInput.S['type']))='MT' then begin
                    mStore:=mstore_id;
                    mStorecard_ID:= AContext.SQLSelectFirstAsString('Select id from Storecards where EAN=' + quotedstr(AInput.S['ean']))    ;
                    mStorebatch_ID:= AContext.SQLSelectFirstAsString('Select SB.id from Storebatches SB where SB.name=' + quotedstr(AInput.S['batch']) + ' AND SB.StoreCard_ID=' + quotedstr(mStorecard_ID))    ;

                    mQuantity:=NxFloatToIBStr(AInput.D['quantity']);
                    //Result.S['Storebatches']:=mStorebatch_ID;
                    //Result.S['Storecards']:=mStorebatch_ID;

                    //Result.S['SQL_Storebatches']:='Select id from Storebatches where name=' + quotedstr(AInput.S['batch']);
                    //Result.S['SQL_Storecards']:='Select id from Storecards where EAN=' + quotedstr(AInput.S['ean']);
                    //Result.S['mBatchquantity']:=NxFloatToIBStr(AInput.D['quantity']);
                end;
          finally

          end;
   end;











  mbo:=AContext.GetObjectSpace.CreateObject('C32QXZWCTVDL342W01C0CX3FCC');

  try


            if trim(mStorebatch_ID)<>'' then begin
               mbo.load(mStorebatch_ID,nil);
                        msbody:='[' ;
                          msbody:=msbody + '{';

                                           msbody:=msbody + '"Datamatrix" : "' + mDatamatrix + '",' ;

                                                                                msbody:=msbody + '"StoreBatch_ID" : "' + mStorebatch_ID + '",' ;
                                                                                    msbody:=msbody + '"StoreBatchData" : [   ' ;
                                                                                           msbody:=msbody + ' { ' ;
                                                                                           msbody:=msbody + '"Name" : "' + mbo.GetFieldValueAsString('Name') + '",' ;
                                                                                           msbody:=msbody + '"Specification" : "' + mbo.GetFieldValueAsString('Specification') + '",' ;
                                                                                                     if mStore_ID<>'' then begin
                                                                                                            mr:=TStringList.create;
                                                                                                            try
                                                                                                                   AContext.GetObjectSpace.SQLSelect('select sum(quantity) from StoreSubBatches where StoreBatch_ID= ' + quotedstr(mStorebatch_ID) + ' and Store_ID=' + quotedstr(mStore_ID),mr);
                                                                                                                    if mr.count>0 then begin
                                                                                                                         msbody:=msbody + '"StoreBatch_Quantity" : "' + mr.Strings[0] + '",' ;
                                                                                                                     end;

                                                                                                            finally
                                                                                                                mr.free;
                                                                                                            end;
                                                                                                     end;
                                                                                             msbody:=msbody + ' } ' ;
                                                                                            msbody:=msbody + '  ], ' ;


                                                                                msbody:=msbody + '"Storecard_ID" : "' + mStorecard_ID + '",' ;

                                                                                if trim(mDoc_ID)<>'' then msbody:=msbody + '"Doc_ID" : "' + mDoc_ID + '",' ;
                                                                                if trim(mRow_ID)<>'' then msbody:=msbody + '"Row_ID" : "' + mRow_ID + '",' ;

                                                                                msbody:=msbody + '"quantity" : "' + mQuantity + '",' ;
                                                                                      msbody:=msbody + '"StorecardData" : [   ' ;
                                                                                           msbody:=msbody + ' { ' ;
                                                                                                msbody:=msbody + '"Code" : "' + mbo.GetFieldValueAsString('Storecard_ID.Code') + '",' ;
                                                                                                msbody:=msbody + '"Name" : "' + mbo.GetFieldValueAsString('Storecard_ID.Name') + '",' ;
                                                                                                msbody:=msbody + '"Ean" : "' + mbo.GetFieldValueAsString('Storecard_ID.Ean') + '",' ;
                                                                                                msbody:=msbody + '"Unit" : "' + mbo.GetFieldValueAsString('Storecard_ID.MainUnitCode') + '",' ;


                                                                                                    if mStore_ID<>'' then begin
                                                                                                            mr:=TStringList.create;
                                                                                                            try
                                                                                                                   AContext.GetObjectSpace.SQLSelect('select sum(quantity) from StoreSubCards where StoreCard_ID= ' + quotedstr(mStorecard_ID) + ' and Store_ID=' + quotedstr(mStore_ID),mr);
                                                                                                                    if mr.count>0 then begin
                                                                                                                         msbody:=msbody + '"Storecard_Quantity" : "' + mr.Strings[0] + '",' ;
                                                                                                                     end;

                                                                                                            finally
                                                                                                                mr.free;
                                                                                                            end;
                                                                                                     end;







                                                                                            msbody:=msbody + ' } ' ;
                                                                                       msbody:=msbody + '  ], ' ;
                                                    //
                                                           msbody:=msbody + ' } ' ;
                                                       msbody:=msbody + '  ] ' ;

                          msbody:=msbody + '}';
                        msbody:=msbody + ']' ;

                result := TJSONSuperObject.ParseString(msbody, True);

          	end else begin
                  msbody:='[' ;
                          msbody:=msbody + '{';

                                           msbody:=msbody + '"Datamatrix" : "' + mDatamatrix + '",' ;

                                                                                msbody:=msbody + '"StoreBatch_ID" : "' + mStorebatch_ID + '",' ;
                                                                                    msbody:=msbody + '"StoreBatchData" : [   ' ;
                                                                                           msbody:=msbody + ' { ' ;
                                                                                           msbody:=msbody + '"Name" : "' + '' + '",' ;
                                                                                           msbody:=msbody + '"Specification" : "' + '' + '",' ;
                                                                                                     if mStore_ID<>'' then begin
                                                                                                            mr:=TStringList.create;
                                                                                                            try
                                                                                                                   AContext.GetObjectSpace.SQLSelect('select sum(quantity) from StoreSubBatches where StoreBatch_ID= ' + quotedstr(mStorebatch_ID) + ' and Store_ID=' + quotedstr(mStore_ID),mr);
                                                                                                                    if mr.count>0 then begin
                                                                                                                         msbody:=msbody + '"StoreBatch_Quantity" : "' + '' + '",' ;
                                                                                                                     end;

                                                                                                            finally
                                                                                                                mr.free;
                                                                                                            end;
                                                                                                     end;
                                                                                             msbody:=msbody + ' } ' ;
                                                                                            msbody:=msbody + '  ], ' ;


                                                                                msbody:=msbody + '"Storecard_ID" : "' + mStorecard_ID + '",' ;

                                                                                if trim(mDoc_ID)<>'' then msbody:=msbody + '"Doc_ID" : "' + '' + '",' ;
                                                                                if trim(mRow_ID)<>'' then msbody:=msbody + '"Row_ID" : "' + '' + '",' ;

                                                                                msbody:=msbody + '"quantity" : "' + mQuantity + '",' ;
                                                                                      msbody:=msbody + '"StorecardData" : [   ' ;
                                                                                           msbody:=msbody + ' { ' ;
                                                                                                msbody:=msbody + '"Code" : "' + '' + '",' ;
                                                                                                msbody:=msbody + '"Name" : "' + '' + '",' ;
                                                                                                msbody:=msbody + '"Ean" : "' + '' + '",' ;
                                                                                                msbody:=msbody + '"Unit" : "' + '' + '",' ;


                                                                                                    if mStore_ID<>'' then begin
                                                                                                            mr:=TStringList.create;
                                                                                                            try
                                                                                                                   AContext.GetObjectSpace.SQLSelect('select sum(quantity) from StoreSubCards where StoreCard_ID= ' + quotedstr(mStorecard_ID) + ' and Store_ID=' + quotedstr(mStore_ID),mr);
                                                                                                                    if mr.count>0 then begin
                                                                                                                         msbody:=msbody + '"Storecard_Quantity" : "' + '' + '",' ;
                                                                                                                     end;

                                                                                                            finally
                                                                                                                mr.free;
                                                                                                            end;
                                                                                                     end;







                                                                                            msbody:=msbody + ' } ' ;
                                                                                       msbody:=msbody + '  ], ' ;
                                                    //
                                                           msbody:=msbody + ' } ' ;
                                                       msbody:=msbody + '  ] ' ;

                          msbody:=msbody + '}';
                        msbody:=msbody + ']' ;

                result := TJSONSuperObject.ParseString(msbody, True);





          	end;
   finally
       mbo.free;
   end;
end;








function POST_API_GS_DecodeDatamatrix(AContext: TNxContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
  msBody:string;
  mDatamatrix:string;
  mStorecard_ID , mStorebatch_ID,mStore_id,mStore:string;
  mBatchquantity, mQuantityCard:string;
  mvalue:tstringlist;
  mstring:string;
  mBO:TNxCustomBusinessObject;
  mr:tstringlist;
  gs01,gs10,gs17:string;
  mquantity:double;
begin

  mDatamatrix := '';
	mStore := '';
  mStore_id:='';
  mDatamatrix := AInput.S['Datamatrix'];
	mStore := AInput.S['Store'];

  try
  if mstore<>'' then begin
      mr:=tstringlist.create;
      try
           AContext.GetObjectSpace.SQLSelect('select ID COLLATE Czech_CS_AS from Stores where code= ' + quotedstr(mStore),mr);
           if mr.count>0 then begin
               mStore_id:=mr.Strings[0];
           end;
      finally
          mr.free;
      end;
  end;
  finally

  end;


 mvalue:=tstringlist;
 try
    mvalue:= fnParsevalue(GS_DecodeDatamatrix(AContext.GetObjectSpace,mDatamatrix),';');
    if mvalue.count>1 then begin
        gs01:=mvalue.Strings[1];
        gs10:=mvalue.Strings[0];
        gs17:=mvalue.Strings[2];
        //mquantity:=NxIBStrToFloat(mvalue.Strings[3]);
    end;
 finally
    mvalue.free;
 end;

 mvalue:=tstringlist;
 try
 mvalue:= fnParsevalue(ID_from_GS_DecodeDatamatrix(AContext.GetObjectSpace,gs01,gs10,mquantity),';') ;
 if mvalue.count>1 then begin
      if mvalue.Strings[0]='0000000000' then mStoreBatch_ID:='' else mStoreBatch_ID:=mvalue.Strings[0];
      if mvalue.Strings[1]='0000000000' then mStoreCard_ID:='' else mStoreCard_ID:=mvalue.Strings[1];
      if NxIBStrToFloat(mvalue.Strings[2])=0 then mquantity:=1 else mquantity:=NxIBStrToFloat(mvalue.Strings[2]);
    end;

 finally
     mvalue.free;
 end;



    if mStorecard_ID='' then begin
        msbody:='[' ;
           msbody:=msbody + '{';
                   msbody:=msbody + '"Datamatrix" : "' + mDatamatrix + '",' ;
                   msbody:=msbody + '"Stav" : "' + 'Nedohledano' + '",' ;

                                  msbody:=msbody + '"GS1Data" : [   ' ;
                                       msbody:=msbody + ' { ' ;
                                            msbody:=msbody + '"(01)0" : "' + gs01 + '",' ;
                                            msbody:=msbody + '"(10)" : "' + gs10 + '",' ;
                                            msbody:=msbody + '"(17)" : "' + gs17 + '",' ;
                                        msbody:=msbody + ' } ' ;
                                   msbody:=msbody + '  ], ' ;

                                  msbody:=msbody + '"IDData" : [   ' ;
                                       msbody:=msbody + ' { ' ;
                                            msbody:=msbody + '"Storecard_ID" : "' + mStorecard_ID + '",' ;
                                            msbody:=msbody + '"Storebatch_ID" : "' + mStoreBatch_ID + '",' ;
                                            msbody:=msbody + '"Quantity" : "' +NxFloatToIBStr(mQuantity) + '",' ;
                                        msbody:=msbody + ' } ' ;
                                   msbody:=msbody + '  ], ' ;

                           msbody:=msbody + '}';
                        msbody:=msbody + ']' ;

                result := TJSONSuperObject.ParseString(msbody, True);
         //result:=msbody;

    end else begin
       if not NxIsEmptyOID(mStoreBatch_ID) then begin
               mbo:=AContext.GetObjectSpace.CreateObject('C32QXZWCTVDL342W01C0CX3FCC');
               mbo.load(mStoreBatch_ID,nil);
                          // *** JSON
                          msbody:='[' ;
                             msbody:=msbody + '{';
                                     msbody:=msbody + '"Datamatrix" : "' + mDatamatrix + '",' ;
                                     msbody:=msbody + '"Stav" : "' + 'OK_SB' + '",' ;

                                                    // *** GS1
                                                    msbody:=msbody + '"GS1Data" : [   ' ;
                                                         msbody:=msbody + ' { ' ;
                                                              msbody:=msbody + '"(01)0" : "' + gs01 + '",' ;
                                                              msbody:=msbody + '"(10)" : "' + gs10 + '",' ;
                                                              msbody:=msbody + '"(17)" : "' + gs17 + '",' ;
                                                          msbody:=msbody + ' } ' ;
                                                     msbody:=msbody + '  ], ' ;

                                                    // *** StoreBatch  - šarže
                                                    msbody:=msbody + '"StoreBatch_ID" : "' + mStorebatch_ID + '",' ;
                                                        msbody:=msbody + '"StoreBatch_ID_Data" : [   ' ;
                                                               msbody:=msbody + ' { ' ;
                                                                      msbody:=msbody + '"Name" : "' + mbo.GetFieldValueAsString('Name') + '",' ;
                                                                      if mStore_id<>'' then begin
                                                                         mr:=tstringlist.create;
                                                                         try
                                                                            AContext.GetObjectSpace.SQLSelect('Select sum(quantity) from StoreSubBatches where StoreBatch_ID=' + quotedstr(mStorebatch_ID) + ' and Store_ID=' + quotedstr(mStore_id),mr) ;
                                                                              if mr.count>0 then begin
                                                                                  msbody:=msbody + '"Quantity" : "' + mr.Strings[0] + '",' ;
                                                                              end;
                                                                         finally

                                                                         end;
                                                                      end;
                                                                      msbody:=msbody + '"Specification" : "' + mbo.GetFieldValueAsString('Specification') + '",' ;
                                                               msbody:=msbody + ' } ' ;
                                                           msbody:=msbody + '  ], ' ;
                                                    // *** StoreCard - skladová karta
                                                    msbody:=msbody + '"Storecard_ID" : "' + mStorecard_ID + '",' ;
                                                          msbody:=msbody + '"StoreCard_ID_Data" : [   ' ;
                                                               msbody:=msbody + ' { ' ;
                                                                    msbody:=msbody + '"Code" : "' + mbo.GetFieldValueAsString('Storecard_ID.Code') + '",' ;
                                                                    msbody:=msbody + '"Name" : "' + mbo.GetFieldValueAsString('Storecard_ID.Name') + '",' ;
                                                                    msbody:=msbody + '"Ean" : "' + mbo.GetFieldValueAsString('Storecard_ID.Ean') + '",' ;
                                                                    msbody:=msbody + '"Unit" : "' + mbo.GetFieldValueAsString('Storecard_ID.MainUnitCode') + '",' ;
                                                                    if mStore_id<>'' then begin
                                                                         mr:=tstringlist.create;
                                                                         try
                                                                            AContext.GetObjectSpace.SQLSelect('Select sum(quantity) from StoreSubCards where StoreCard_ID=' + quotedstr(mStoreCard_ID) + ' and Store_ID=' + quotedstr(mStore_id),mr) ;
                                                                              if mr.count>0 then begin
                                                                                  msbody:=msbody + '"Quantity" : "' + mr.Strings[0] + '",' ;
                                                                              end;
                                                                         finally

                                                                         end;
                                                                      end;
                                                                msbody:=msbody + ' } ' ;
                                                           msbody:=msbody + '  ], ' ;

                                             msbody:=msbody + '}';
                                          msbody:=msbody + ']' ;

                result := TJSONSuperObject.ParseString(msbody, True);
           //result:=msbody;
       end else begin
           if not NxIsEmptyOID(mStoreCard_ID) then begin
               mbo:=AContext.GetObjectSpace.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
               mbo.load(mStoreCard_ID,nil);
                          // *** JSON
                          msbody:='[' ;
                             msbody:=msbody + '{';
                                     msbody:=msbody + '"Datamatrix" : "' + mDatamatrix + '",' ;
                                     msbody:=msbody + '"Stav" : "' + 'OK_SC' + '",' ;

                                                    // *** GS1
                                                    msbody:=msbody + '"GS1Data" : [   ' ;
                                                         msbody:=msbody + ' { ' ;
                                                              msbody:=msbody + '"(01)0" : "' + gs01 + '",' ;
                                                              msbody:=msbody + '"(10)" : "' + gs10 + '",' ;
                                                              msbody:=msbody + '"(17)" : "' + gs17 + '",' ;
                                                          msbody:=msbody + ' } ' ;
                                                     msbody:=msbody + '  ], ' ;

                                                    // *** StoreBatch  - šarže
                                                    msbody:=msbody + '"StoreBatch_ID" : "' + mStorebatch_ID + '",' ;
                                                        msbody:=msbody + '"StoreBatch_ID_Data" : [   ' ;
                                                               msbody:=msbody + ' { ' ;
                                                                      msbody:=msbody + '"Name" : "' + '' + '",' ;
                                                                      msbody:=msbody + '"Specification" : "' + '' + '",' ;
                                                               msbody:=msbody + ' } ' ;
                                                           msbody:=msbody + '  ], ' ;
                                                    // *** StoreCard - skladová karta
                                                    msbody:=msbody + '"Storecard_ID" : "' + mStorecard_ID + '",' ;
                                                          msbody:=msbody + '"StoreCard_ID_Data" : [   ' ;
                                                               msbody:=msbody + ' { ' ;
                                                                    msbody:=msbody + '"Code" : "' + mbo.GetFieldValueAsString('Code') + '",' ;
                                                                    msbody:=msbody + '"Name" : "' + mbo.GetFieldValueAsString('Name') + '",' ;
                                                                    msbody:=msbody + '"Ean" : "' + mbo.GetFieldValueAsString('Ean') + '",' ;
                                                                    msbody:=msbody + '"Unit" : "' + mbo.GetFieldValueAsString('MainUnitCode') + '",' ;


                                                                msbody:=msbody + ' } ' ;
                                                           msbody:=msbody + '  ], ' ;

                                             msbody:=msbody + '}';
                                          msbody:=msbody + ']' ;

                result := TJSONSuperObject.ParseString(msbody, True);
           //result:=msbody;
           end;
       end;
  end;





 // result := TJSONSuperObject.ParseString(mstring, True);

end;








function POST_APIDecodeDatamatrix_XXX(AContext: TNxContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
  msBody:string;
  mDatamatrix:string;
  mStorecard_ID , mStorebatch_ID,mStore_id,mStore:string;
  mBatchquantity, mQuantityCard:string;
  mvalue:tstringlist;
  mstring:string;
  mBO:TNxCustomBusinessObject;
  mr:tstringlist;
begin

  mDatamatrix := '';
	mStore := '';
  mStore_id:='';
  mDatamatrix := AInput.S['Datamatrix'];
	mStore := AInput.S['Store'];


  if mstore<>'' then begin
      mr:=tstringlist.create;
      try
           AContext.GetObjectSpace.SQLSelect('select ID COLLATE Czech_CS_AS from Stores where code= ' + quotedstr(mStore),mr);
           if mr.count>0 then begin
               mStore_id:=mr.Strings[0];
           end;
      finally
          mr.free;
      end;
  end;



  mstring:= DatamatrixDecodeBatches(AContext.GetObjectSpace,mDatamatrix);
  mStorecard_ID:='';
  mStorebatch_ID:='';
  mBatchquantity:='';
  mQuantityCard:='';
  mStore_ID:='';

  mStore_ID:=mstore ;

   mvalue:=tstringlist.create;
        try

              Parsevalue(mstring,';',mstring,mvalue,4);
                     mStore:=mstore_id;
                     mStorebatch_ID:=mvalue.Strings[2];
                     mStorecard_ID:=mvalue.Strings[1];
                     mBatchquantity:= mvalue.Strings[3];

         finally
             mvalue.free;
         end;

  result:=TJSONSuperObject.create;
  mbo:=AContext.GetObjectSpace.CreateObject('C32QXZWCTVDL342W01C0CX3FCC');
  try
           if copy(mDatamatrix,1,3)='MAT' then mStorebatch_ID:= AContext.GetObjectSpace.SQLSelectFirstAsString('Select id from Storebatches where name=' + quotedstr(mDatamatrix))    ;
            if (not NxIsBlank(mDatamatrix)) and (not nxisemptyoid(mStorebatch_ID)) then begin
               mbo.load(mStorebatch_ID,nil);
                        msbody:='[' ;
                          msbody:=msbody + '{';

                                           msbody:=msbody + '"Datamatrix" : "' + mDatamatrix + '",' ;

                                                                                msbody:=msbody + '"StoreBatch_ID" : "' + mStorebatch_ID + '",' ;
                                                                                    msbody:=msbody + '"StoreBatchData" : [   ' ;
                                                                                           msbody:=msbody + ' { ' ;
                                                                                           msbody:=msbody + '"Name" : "' + mbo.GetFieldValueAsString('Name') + '",' ;
                                                                                           msbody:=msbody + '"Specification" : "' + mbo.GetFieldValueAsString('Specification') + '",' ;
                                                                                                     if mStore_ID<>'' then begin
                                                                                                            mr:=TStringList.create;
                                                                                                            try
                                                                                                                   AContext.GetObjectSpace.SQLSelect('select sum(quantity) from StoreSubBatches where StoreBatch_ID= ' + quotedstr(mStorebatch_ID) + ' and Store_ID=' + quotedstr(mStore_ID),mr);
                                                                                                                    if mr.count>0 then begin
                                                                                                                         msbody:=msbody + '"StoreBatch_Quantity" : "' + mr.Strings[0] + '",' ;
                                                                                                                     end;

                                                                                                            finally
                                                                                                                mr.free;
                                                                                                            end;
                                                                                                     end;
                                                                                             msbody:=msbody + ' } ' ;
                                                                                            msbody:=msbody + '  ], ' ;


                                                                                msbody:=msbody + '"Storecard_ID" : "' + mStorecard_ID + '",' ;
                                                                                      msbody:=msbody + '"StorecardData" : [   ' ;
                                                                                           msbody:=msbody + ' { ' ;
                                                                                                msbody:=msbody + '"Code" : "' + mbo.GetFieldValueAsString('Storecard_ID.Code') + '",' ;
                                                                                                msbody:=msbody + '"Name" : "' + mbo.GetFieldValueAsString('Storecard_ID.Name') + '",' ;
                                                                                                msbody:=msbody + '"Ean" : "' + mbo.GetFieldValueAsString('Storecard_ID.Ean') + '",' ;
                                                                                                msbody:=msbody + '"Unit" : "' + mbo.GetFieldValueAsString('Storecard_ID.MainUnitCode') + '",' ;


                                                                                                    if mStore_ID<>'' then begin
                                                                                                            mr:=TStringList.create;
                                                                                                            try
                                                                                                                   AContext.GetObjectSpace.SQLSelect('select sum(quantity) from StoreSubCards where StoreCard_ID= ' + quotedstr(mStorecard_ID) + ' and Store_ID=' + quotedstr(mStore_ID),mr);
                                                                                                                    if mr.count>0 then begin
                                                                                                                         msbody:=msbody + '"Storecard_Quantity" : "' + mr.Strings[0] + '",' ;
                                                                                                                     end;

                                                                                                            finally
                                                                                                                mr.free;
                                                                                                            end;
                                                                                                     end;







                                                                                            msbody:=msbody + ' } ' ;
                                                                                       msbody:=msbody + '  ], ' ;
                                                    //
                                                           msbody:=msbody + ' } ' ;
                                                       msbody:=msbody + '  ] ' ;

                          msbody:=msbody + '}';
                        msbody:=msbody + ']' ;

                result := TJSONSuperObject.ParseString(msbody, True);

          	end else begin

          	end;
   finally
       mbo.free;
   end;
end;






function mIportmanager(mSite:tdynsiteform;mCLSIDSource:string;mCLSIDTarget:string;mCLSIDAgenda:string;SelfSource: TNxCustomBusinessObject;mDocQueue_ID:string;mFirm_ID:string;mExternalNumber:string;mStoreDocQueue_ID:string;mStore_ID:String):string;
Var
mresult:Boolean;
mOP_ID: string;
  mParams, mP : TNxParameters;
  mPar : TNxParameter;
  mManager : TNxDocumentImportManager ;
  mRow,mbo, mRow_OP, mOP : TNxCustomBusinessObject;
  mRows, mRows_OP : TNxCustomBusinessMonikerCollection;
  ii,iii:integer;
  mmesage:string;
  mValidateList:tstringlist;
  mText:string;
begin
                result:='';
                mManager := NxCreateDocumentImportManager(msite.baseobjectspace,mCLSIDSource,mCLSIDTarget);   // op to ov


                mParams := TNxParameters.Create();
                try
                  mManager.AddInputDocument(SelfSource.OID);
                  mParams.GetOrCreateParam(dtString, 'DocQueue_ID').AsString := mDocQueue_ID;


                  mManager.LoadParams(mParams);
                  mManager.Execute;

                  if mManager.OutputDocument.getFieldValueAsString('DocQueue_ID')='D7N1000101' then
                        mManager.OutputDocument.SetFieldValueAsFloat('DocumentDiscount',20);


                  mManager.OutputDocument.SetFieldValueAsString('ExternalNumber',mExternalNumber);
                  mManager.OutputDocument.SetFieldValueAsString('Description',mManager.InputDocument.GetFieldValueAsString('Description'));
                  mManager.OutputDocument.SetFieldValueAsString('X_poznamka',mManager.InputDocument.GetFieldValueAsString('X_poznamka'));
                  mManager.OutputDocument.SetFieldValueAsinteger('Tradetype',2);

                  mManager.OutputDocument.SetFieldValueAsString('Country_ID','00000CZ000');
                  mManager.OutputDocument.SetFieldValueAsString('IntrastatDeliveryTerm_ID','1000000000');
                  mManager.OutputDocument.SetFieldValueAsString('IntrastatTransactionType_ID','1000000000');
                  mManager.OutputDocument.SetFieldValueAsString('IntrastatTransportationType_ID','2000000000');



                   if mFirm_ID<>'' then mManager.OutputDocument.SetFieldValueAsString('Firm_ID',mFirm_ID);
                   if mStoreDocQueue_ID<>'' then mManager.OutputDocument.SetFieldValueAsString('StoreDocQueue_ID',mStoreDocQueue_ID);



                      mRows := mManager.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mManager.OutputDocument.GetFieldCode('Rows'));
                      mRows_OP:=mManager.InputDocument.GetLoadedCollectionMonikerForFieldCode(mManager.InputDocument.GetFieldCode('Rows'));
                      for ii:=0 to mRows.Count-1 do begin
                             for iii:=0 to mRows_OP.Count-1 do begin
                                  if  mRows.BusinessObject[ii].getFieldValueAsstring('StoreCard_ID') = mRows_OP.BusinessObject[iii].getFieldValueAsstring('StoreCard_ID') then begin
                                      mRows.BusinessObject[ii].setFieldValueAsFloat('Unitprice', mRows_OP.BusinessObject[iii].GetFieldValueAsFloat('Unitprice')) ;
                                      mRows.BusinessObject[ii].setFieldValueAsFloat('Totalprice', mRows_OP.BusinessObject[iii].GetFieldValueAsFloat('Totalprice')) ;
                                  end;
                                  if mStore_ID<>'' then mRows.BusinessObject[ii].SetFieldValueAsstring('Store_ID',mStore_ID);
                             end;
                             if Copy(mRows.BusinessObject[ii].getFieldValueAsstring('StoreCard_ID.Storecardcategory_ID.code'),1,2)='Px' then begin
                                 mRows.BusinessObject[ii].MarkForDelete;
                             end;

                      end;




                            mManager.OutputDocument.ClearValidateErrors;
                                      if Not mManager.OutputDocument.Validate() then begin
                                            mValidateList := TStringList.Create;
                                            try
                                               mManager.OutputDocument.GetValidateErrors(mValidateList);
                                               mText := mValidateList.Text;
                                               NxToken(mText, '=');
                                               MessageDlg('Automaticky vytvořený doklad nelze uložit z těchto důvodů:' + #13#10 + mText,

                                               mtWarning, [mbOK], 0);
                                             finally
                                               mValidateList.Free;
                                             end;
                                             //NxShowSimpleMessage('Chyba',nil);

                                            TDynSiteForm(mSite).ShowDynFormWithNewDocument(mCLSIDAgenda, TDynSiteForm(mSite).SiteContext, mManager.OutputDocument);   // zl

                                             result:='Chyba';
                                      end else begin
                                          mManager.OutputDocument.Save;
                                           //NxShowSimpleMessage('Doklad uložen',nil);
                                      end;


                  result:= mManager.OutputDocument.oid;



                 finally
                  mManager.Free;
                  mParams.free;
                 end;


end;





function GetQuery(Self:TNxCustomBusinessObject):string;
 begin
result:='{'
             +'"id": "' +  Self.OID +'", '
             +'"code":"'  +  Self.GetFieldValueAsString('Code') +'", '
             +'"name":"' +  Self.GetFieldValueAsString('Name') +'", '
             +'"X_synchronizace_ID":"' +  Self.GetFieldValueAsString('X_synchronizace_ID') +'", '
             +'"X_EN_NAZEV":"' +  Self.GetFieldValueAsString('X_EN_NAZEV') +'", '
             +'"X_DE_NAZEV":"' +  Self.GetFieldValueAsString('X_DE_NAZEV') +'", '
             +'"X_MX_NAZEV":"' +  Self.GetFieldValueAsString('X_MX_NAZEV') +'", '
             +'"X_ES_NAZEV":"' +  Self.GetFieldValueAsString('X_ES_NAZEV') +'", '
             +'"X_IT_Nazev":"' +  Self.GetFieldValueAsString('X_IT_Nazev') +'", '
             +'"X_FR_Nazev":"' +  Self.GetFieldValueAsString('X_FR_Nazev') +'", '
             +'"X_NL_Nazev":"' +  Self.GetFieldValueAsString('X_NL_Nazev') +'", '
             +'"X_US_Nazev":"' +  Self.GetFieldValueAsString('X_US_Nazev') +'", '
             +'"X_UK_NAZEV":"' +  Self.GetFieldValueAsString('X_UK_NAZEV') +'", '
             +'"X_amoena":"' +  Self.GetFieldValueAsString('X_amoena') +'", '
             +'"X_MEX_Nazev":"' +  Self.GetFieldValueAsString('X_MEX_Nazev') +'", '
             //+'"X_CZ_Nazev":"' +  Self.GetFieldValueAsString('X_CZ_Nazev') +'", '
//             +'"X_SK_Nazev":"' +  Self.GetFieldValueAsString('X_SK_Nazev') +'"'
             +'}';
end;



function CreateTargetList():tstringlist;
var
    mStringlist:tstringlist;
begin
   mStringlist:=tstringlist.create;
   try
         //mStringlist.Add('http://10.5.5.41:82/Lipoelastic/');
         //mStringlist.Add('http://10.5.5.41:82/LipoStocking/');
         mStringlist.Add('http://10.5.5.41:83/LipoSK/');
         result:=mStringlist;
   finally
       mStringlist.free;
   end;
end;


function POST_CallNewValueWithIDNoERR(mSO: TNxCustomBusinessObject; mTyp: string;mUrl: string;mJSON:string):string;
var
  mWinHTTP: Variant;
  AOS: TNxCustomObjectSpace;
begin
  AOS := mSO.ObjectSpace;
  try
         if GetHTTP(mWinHTTP) then begin
              mWinHTTP.Open(mTyp, mUrl );
             // NxShowSimpleMessage(mUrl + ' - ' + mJSON, nil);
              mWinHTTP.SetRequestHeader('Authorization', 'Basic QVBJX1N5bmNocm9uaXphY2U6YzNsdVkyaHliMjVwZW1GalpRPT0=');  //    mWinHTTP.SetRequestHeader('Content-Type', 'application/json; charset=CP1250'); //'); //mWinHTTP.SetRequestHeader('Accept', 'application/json; charset=UTF-8');
              mWinHTTP.Send(mJson);
          if (mWinHTTP.Status <> 204) and (mWinHTTP.Status <> 200) and (mWinHTTP.Status <> 201) then begin     //              NxShowMessage('Response - SC', mWinHTTP.ResponseText, mdInformation, false, nil);
            //if NxGetActualUserID(AOS) <> 'AUTO000000' then begin
             // NxShowMessage('API status ', FloatToStr(mWinHTTP.Status) + ' - ' + mWinHTTP.StatusText, mdInformation, false, nil);
            //end;
          end else begin
            // result:= TEncoding.Convert(mWinHTTP.ResponseText, Encoding_cp1250, Encoding_cpUTF_8);
                 ;
               Result := FloatToStr(mWinHTTP.Status) + ' - ' + mWinHTTP.StatusText + '  ' + mWinHTTP.ResponseText;

          end;
        end;
      finally
      end;

end;


function POST_CallNewValueWithID(mSO: TNxCustomBusinessObject; mTyp: string;mUrl: string;mJSON:string):string;
var
  mWinHTTP: Variant;
  AOS: TNxCustomObjectSpace;
begin
  AOS := mSO.ObjectSpace;
  try
         if GetHTTP(mWinHTTP) then begin
              mWinHTTP.Open(mTyp, mUrl );
             // NxShowSimpleMessage(mUrl + ' - ' + mJSON, nil);
              mWinHTTP.SetRequestHeader('Authorization', 'Basic QVBJX1N5bmNocm9uaXphY2U6YzNsdVkyaHliMjVwZW1GalpRPT0=');  //    mWinHTTP.SetRequestHeader('Content-Type', 'application/json; charset=CP1250'); //'); //mWinHTTP.SetRequestHeader('Accept', 'application/json; charset=UTF-8');
              mWinHTTP.Send(mJson);
          if (mWinHTTP.Status <> 204) and (mWinHTTP.Status <> 200) and (mWinHTTP.Status <> 201) then begin     //              NxShowMessage('Response - SC', mWinHTTP.ResponseText, mdInformation, false, nil);
            //if NxGetActualUserID(AOS) <> 'AUTO000000' then begin
             // NxShowMessage('API status ', FloatToStr(mWinHTTP.Status) + ' - ' + mWinHTTP.StatusText, mdInformation, false, nil);
            //end;
          end else begin
            // result:= TEncoding.Convert(mWinHTTP.ResponseText, Encoding_cp1250, Encoding_cpUTF_8);
                 ;
               Result := FloatToStr(mWinHTTP.Status) + ' - ' + mWinHTTP.StatusText + '  ' + mWinHTTP.ResponseText;
               //Result := FloatToStr(mWinHTTP.Status) + ' - ' + mWinHTTP.StatusText;
          end;
        end;
      finally
      end;

end;


function CorrectQuery(mQuery:string; mValue:string):string;
begin
    IF (NxSearch(mQuery,mValue,[srAll],0))<>0 THEN BEGIN
         result:=ReplaceText(mQuery,copy(mQuery,
                                  (NxSearch(mQuery,mValue,[srAll],0)),
                                  (NxSearch(mQuery,'","',[srAll],(NxSearch(mQuery,mValue,[srAll],0))))+1),'');
    END ELSE BEGIN
         result:=mQuery;
    end;
end;


function POST_NewValueWithID(AContext: TNxContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
	mParams: TNxParameters;
	mApplication: Variant;
	mCond: TNxDynSQLConditionKind;
	mDynSQL, mDataset: Variant;
	mResult: Double;
	mInfoType: String;
  mSQL:string;
  i:integer;
begin
	Result := TJSONSuperObject.Create;
	mInfoType := AInput.S['info_type'];
  mSQL:= AInput.S['mSQL'];
	if not NxIsBlank(mInfoType) then begin
    try
       i:= acontext.SQLExecute(msql);
       Result.I['Value'] := i;
       //Result.S['mInfoType'] := FloatToStr(mResult);
       Result.S['MSQL'] := mSQL;
    finally

    end;
	end else begin
		RaiseException('Missing param info_type.');
	end;


end;

function POST_NewValueWithIDS(AContext: TNxContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
	mParams: TNxParameters;
	mApplication: Variant;
	mCond: TNxDynSQLConditionKind;
	mDynSQL, mDataset: Variant;
	mResult: Double;
	mInfoType: String;
  mSQL:string;
  i:integer;
begin
 Result := TJSONSuperObject.Create;
	mInfoType := AInput.S['info_type'];
  mSQL:= AInput.S['mSQL'];
	if not NxIsBlank(mInfoType) then begin
    try
       i:= acontext.SQLExecute(msql);
       //Result := inttostr(i) ;
       //Result.S['mInfoType'] := FloatToStr(mResult);
       //Result :=Result + '   ' + mSQL;
    finally

    end;
	end else begin
		//RaiseException('Missing param info_type.');
	end;


end;


 // post dotaz API pmocí JSON



 // post dotaz API pmocí JSON
function CallRestApiNoerr(mSO: TNxCustomBusinessObject; mTyp: string;mUrl: string;mHead: string;mID: string;mRequest:string):string;
var
  mWinHTTP: Variant;
  AOS: TNxCustomObjectSpace;
begin
  AOS := mSO.ObjectSpace;
  try
         if GetHTTP(mWinHTTP) then begin
              mWinHTTP.Open(mTyp, mUrl +mHead +mid);      //   NxShowSimpleMessage(mTyp + ' - ' +mUrl +mHead +mid + mRequest, nil);
              mWinHTTP.SetRequestHeader('Authorization', 'Basic QVBJX1N5bmNocm9uaXphY2U6YzNsdVkyaHliMjVwZW1GalpRPT0=');
              //    mWinHTTP.SetRequestHeader('Content-Type', 'application/json; charset=CP1250'); //');
              mWinHTTP.SetRequestHeader('Accept', '*/*');
              mWinHTTP.SetRequestHeader('Accept-Encoding', 'gzip, deflate, br');
              mWinHTTP.SetRequestHeader('Connection', 'keep-alive');

              mWinHTTP.Send(mRequest);
          if  (mWinHTTP.Status <> 204) and (mWinHTTP.Status <> 200) and (mWinHTTP.Status <> 201) then begin     //              NxShowMessage('Response - SC', mWinHTTP.ResponseText, mdInformation, false, nil);
            //if NxGetActualUserID(AOS) <> 'AUTO000000' then begin
            //  NxShowMessage('API Status ', FloatToStr(mWinHTTP.Status) + ' - ' + mWinHTTP.StatusText, mdInformation, false, nil);
            //end;
          end else begin
             result:= mWinHTTP.ResponseText;
          end;
        end;
      finally
      end;
end;




// post dotaz API pmocí JSON
function CallRestApi(mSO: TNxCustomBusinessObject; mTyp: string;mUrl: string;mHead: string;mID: string;mRequest:string):string;
var
  mWinHTTP: Variant;
  AOS: TNxCustomObjectSpace;
begin
  AOS := mSO.ObjectSpace;
  try
         if GetHTTP(mWinHTTP) then begin
              mWinHTTP.Open(mTyp, mUrl +mHead +mid);      //   NxShowSimpleMessage(mTyp + ' - ' +mUrl +mHead +mid + mRequest, nil);
              mWinHTTP.SetRequestHeader('Authorization', 'Basic QVBJX1N5bmNocm9uaXphY2U6YzNsdVkyaHliMjVwZW1GalpRPT0=');
              //    mWinHTTP.SetRequestHeader('Content-Type', 'application/json; charset=CP1250'); //');
              mWinHTTP.SetRequestHeader('Accept', '*/*');
              mWinHTTP.SetRequestHeader('Accept-Encoding', 'gzip, deflate, br');
              mWinHTTP.SetRequestHeader('Connection', 'keep-alive');

              mWinHTTP.Send(mRequest);
          if  (mWinHTTP.Status <> 204) and (mWinHTTP.Status <> 200) and (mWinHTTP.Status <> 201) then begin     //              NxShowMessage('Response - SC', mWinHTTP.ResponseText, mdInformation, false, nil);
            //if NxGetActualUserID(AOS) <> 'AUTO000000' then begin
              NxShowMessage('API Status ', FloatToStr(mWinHTTP.Status) + ' - ' + mWinHTTP.StatusText, mdInformation, false, nil);
            //end;
          end else begin
             result:= mWinHTTP.ResponseText;
          end;
        end;
      finally
      end;
end;

// otevření API
function GetHTTP(var WinHttpRequest: Variant): Boolean;
begin
  try
    if not VarIsType(WinHttpRequest, varDispatch) then begin
      WinHttpRequest := CreateOleObject('WinHttp.WinHttpRequest.5.1');
    end;
    Result:=True;
  except
    Result := False;
    OutputDebugString(ExceptionMessage);
    WinHttpRequest := nil;
  end;
end;


function xAPI_GetOrCreateBatch1(os:TNxCustomObjectSpace;mApiTArget:string;mBatch_ID:String):string;
var
mQueryID:string;
mNewQueryID :string;
mString :string;
mBatchBO:TNxCustomBusinessObject;

begin
result:='';
mBatchBO:=os.CreateObject('C32QXZWCTVDL342W01C0CX3FCC')   ;
      try
         if mBatch_ID<>'' then begin
             mBatchBo.load(mBatch_ID,nil);
                  mQueryID:='{ "class": "' + 'StoreBatches' +'", "select": ["ID",], "where": " Name = ' + QuotedStr(mBatchBo.GetFieldValueAsString('name')) +' and Storecard_ID=' +  QuotedStr(mBatchBo.GetFieldValueAsString('Storecard_ID')) + '" }';
                   mString:=APICallRest(mBatchBO,'Post',mApiTArget,'query','',mQueryID,True);
                   //NxShowSimpleMessage('AAA .' +copy(mString,10,2) +'.'+  copy(mString,15,10),nil);
                   if (copy(mString,1,3)='200')  then begin      // korektní odpověď
                          if copy(mString,10,2)='ID' then begin      // záznam namezen
                                   result:= copy(mString,15,10);


                           end else begin
            //                      NxShowSimpleMessage('Šarže v cíli nenalezena - zakládám' ,nil);
                                  // ********    založení šarže
                                       mNewQueryID:='{'
                                            +' "serialnumber": false, '
                                            +'               "storecard_id": "' + mBatchBo.GetFieldValueAsString('storecard_id') + '", '
                                            +'               "name": "' + mBatchBo.GetFieldValueAsString('name') + '", '
                                            +'               "specification": "' + mBatchBo.GetFieldValueAsString('specification') + '", '
                                            +'               "x_verze": "' + mBatchBo.GetFieldValueAsString('x_verze') + '", '
                                            +'               "ExpirationDate$DATE":"' +FormatDateTime('YYYY-MM-DD',mBatchBo.GetFieldValueAsDateTime('ExpirationDate$DATE')) +'", '
                                            +'               "productiondate$date":"' +FormatDateTime('YYYY-MM-DD',mBatchBo.GetFieldValueAsDateTime('productiondate$date')) +'", '

                                            +'               "X_parent_ID": "' + mBatchBo.GetFieldValueAsString('X_parent_ID') + '", '
                                            +'               "X_Specifikace_order": "' + mBatchBo.GetFieldValueAsString('X_Specifikace_order') + '", '
                                            +'               "X_MAT1": "' + mBatchBo.GetFieldValueAsString('X_MAT1') + '", '
                                            +'               "X_MAT2": "' + mBatchBo.GetFieldValueAsString('X_MAT2') + '", '
                                            +'               "X_MAT3": "' + mBatchBo.GetFieldValueAsString('X_MAT3') + '", '
                                            +'               "X_MAT4": "' + mBatchBo.GetFieldValueAsString('X_MAT4') + '", '
                                            +'               "X_MAT5": "' + mBatchBo.GetFieldValueAsString('X_MAT5') + '", '
                                            +'               "X_MAT1_PROC": "' + inttostr(mBatchBo.GetFieldValueAsInteger('X_MAT1_PROC')) + '", '
                                            +'               "X_MAT2_PROC": "' + inttostr(mBatchBo.GetFieldValueAsInteger('X_MAT2_PROC')) + '", '
                                            +'               "X_MAT3_PROC": "' + inttostr(mBatchBo.GetFieldValueAsInteger('X_MAT3_PROC')) + '", '
                                            +'               "X_MAT4_PROC": "' + inttostr(mBatchBo.GetFieldValueAsInteger('X_MAT4_PROC')) + '", '
                                            +'               "X_MAT5_PROC": "' + inttostr(mBatchBo.GetFieldValueAsInteger('X_MAT5_PROC')) + '", '
                                             +'}';
                                        // *** kontrola json
                                        //mstring:=                      inputbox('Šarže','POST' + '   ' +, mApiTArget+'StoreBatches'+ '        ' + mNewQueryID)    ;
                                        mString:= APICallRest(mBatchBO,'post',mApiTArget,'StoreBatches','' ,mNewQueryID,True);
                                        //NxShowSimpleMessage('Kontrola stavu založení šarže' + copy(mstring,1,3) , nil);
                                        if (copy(mString,1,3)='201') or (copy(mString,1,3)='200') then begin   // stav založení
                                                    mQueryID:='{ "class": "' + 'StoreBatches' +'", "select": ["ID",], "where": " Name = ' + QuotedStr(mBatchBo.GetFieldValueAsString('name')) +' and Storecard_ID=' +  QuotedStr(mBatchBo.GetFieldValueAsString('Storecard_ID')) + '" }';
                                                           mString:=APICallRest(mBatchBO,'Post',mApiTArget,'query','',mQueryID,True);
                                                           if (copy(mString,1,3)='200')  then begin      // korektní odpověď
                                                                  if copy(mString,10,2)='ID' then begin      // záznam namezen
                                                                           result:= copy(mString,15,10);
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
      finally
      //   mBatchBO.free;
      end;
       // NxShowSimpleMessage('Šarže v cíli '  +  result,nil);
end;




function xAPI_GetOrCreateBatch(mSite:TSiteForm;mApiTArget:string;mBatch_ID:String):string;
var
mQueryID:string;
mNewQueryID :string;
mString :string;
mBatchBO:TNxCustomBusinessObject;

begin
result:='';
mBatchBO:=mSite.BaseObjectSpace.CreateObject('C32QXZWCTVDL342W01C0CX3FCC')   ;
      try
         if mBatch_ID<>'' then begin
             mBatchBo.load(mBatch_ID,nil);
                  mQueryID:='{ "class": "' + 'StoreBatches' +'", "select": ["ID",], "where": " Name = ' + QuotedStr(mBatchBo.GetFieldValueAsString('name')) +' and Storecard_ID=' +  QuotedStr(mBatchBo.GetFieldValueAsString('Storecard_ID')) + '" }';
                   mString:=APICallRest(mBatchBO,'Post',mApiTArget,'query','',mQueryID,True);
                   //NxShowSimpleMessage('AAA .' +copy(mString,10,2) +'.'+  copy(mString,15,10),nil);
                   if (copy(mString,1,3)='200')  then begin      // korektní odpověď
                          if copy(mString,10,2)='ID' then begin      // záznam namezen
                                   result:= copy(mString,15,10);


                           end else begin
            //                      NxShowSimpleMessage('Šarže v cíli nenalezena - zakládám' ,nil);
                                  // ********    založení šarže
                                       mNewQueryID:='{'
                                            +' "serialnumber": false, '
                                            +'               "storecard_id": "' + mBatchBo.GetFieldValueAsString('storecard_id') + '", '
                                            +'               "name": "' + mBatchBo.GetFieldValueAsString('name') + '", '
                                            +'               "specification": "' + mBatchBo.GetFieldValueAsString('specification') + '", '
                                            +'               "x_verze": "' + mBatchBo.GetFieldValueAsString('x_verze') + '", '
                                            +'               "ExpirationDate$DATE":"' +FormatDateTime('YYYY-MM-DD',mBatchBo.GetFieldValueAsDateTime('ExpirationDate$DATE')) +'", '
                                            +'               "productiondate$date":"' +FormatDateTime('YYYY-MM-DD',mBatchBo.GetFieldValueAsDateTime('productiondate$date')) +'", '

                                            +'               "X_parent_ID": "' + mBatchBo.GetFieldValueAsString('X_parent_ID') + '", '
                                            +'               "X_Specifikace_order": "' + mBatchBo.GetFieldValueAsString('X_Specifikace_order') + '", '
                                            +'               "X_MAT1": "' + mBatchBo.GetFieldValueAsString('X_MAT1') + '", '
                                            +'               "X_MAT2": "' + mBatchBo.GetFieldValueAsString('X_MAT2') + '", '
                                            +'               "X_MAT3": "' + mBatchBo.GetFieldValueAsString('X_MAT3') + '", '
                                            +'               "X_MAT4": "' + mBatchBo.GetFieldValueAsString('X_MAT4') + '", '
                                            +'               "X_MAT5": "' + mBatchBo.GetFieldValueAsString('X_MAT5') + '", '
                                            +'               "X_MAT1_PROC": "' + inttostr(mBatchBo.GetFieldValueAsInteger('X_MAT1_PROC')) + '", '
                                            +'               "X_MAT2_PROC": "' + inttostr(mBatchBo.GetFieldValueAsInteger('X_MAT2_PROC')) + '", '
                                            +'               "X_MAT3_PROC": "' + inttostr(mBatchBo.GetFieldValueAsInteger('X_MAT3_PROC')) + '", '
                                            +'               "X_MAT4_PROC": "' + inttostr(mBatchBo.GetFieldValueAsInteger('X_MAT4_PROC')) + '", '
                                            +'               "X_MAT5_PROC": "' + inttostr(mBatchBo.GetFieldValueAsInteger('X_MAT5_PROC')) + '", '
                                             +'}';
                                        // *** kontrola json
                                        //mstring:=                      inputbox('Šarže','POST' + '   ' +, mApiTArget+'StoreBatches'+ '        ' + mNewQueryID)    ;
                                        mString:= APICallRest(mBatchBO,'post',mApiTArget,'StoreBatches','' ,mNewQueryID,True);
                                        //NxShowSimpleMessage('Kontrola stavu založení šarže' + copy(mstring,1,3) , nil);
                                        if (copy(mString,1,3)='201') or (copy(mString,1,3)='200') then begin   // stav založení
                                                    mQueryID:='{ "class": "' + 'StoreBatches' +'", "select": ["ID",], "where": " Name = ' + QuotedStr(mBatchBo.GetFieldValueAsString('name')) +' and Storecard_ID=' +  QuotedStr(mBatchBo.GetFieldValueAsString('Storecard_ID')) + '" }';
                                                           mString:=APICallRest(mBatchBO,'Post',mApiTArget,'query','',mQueryID,True);
                                                           if (copy(mString,1,3)='200')  then begin      // korektní odpověď
                                                                  if copy(mString,10,2)='ID' then begin      // záznam namezen
                                                                           result:= copy(mString,15,10);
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
      finally
      //   mBatchBO.free;
      end;
       // NxShowSimpleMessage('Šarže v cíli '  +  result,nil);
end;


function API_GetOrCreateOPDocRowBatch(mSite:TSiteForm;mApiTArget:string;mDoc_ID:string;mRowBO:TNxCustomBusinessObject;mBatch_ID:String;mquantity:double;index:integer):string;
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



function API_GetOrCreateOVDocRowBatch(mSite:TSiteForm;mApiTArget:string;mDoc_ID:string;mRowBO:TNxCustomBusinessObject;mBatch_ID:String;mquantity:double;index:integer):string;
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
 //                 mQueryID:='{ "class": "' + mCLSIDDoc +'", "select": ["Firm_ID",], "where": " ID = ' + QuotedStr(mDoc_ID) +'" }';
 //                  mString:=APICallRest(mRowBO,'Post',mApiTArget,'query','',mQueryID,True);
 //                  //NxShowSimpleMessage('řádek cílového dokladu' + mstring,nil);
 //                  if (copy(mString,1,3)='200')  then begin      // korektní odpověď
 //                         if copy(mString,10,2)='ID' then begin      // záznam namezen
 //                                  mFirm_ID:= copy(mString,15,10);
 //                         end;
 //                  end;

                   mDisplayName:=APICallRest(mRowBO,'GET',mApiTArget,'issuedorders/' + mDoc_ID + '?select=displayname','','',True);
//                   mDisplayName:=APICallRest(mRowBO,'GET',mTargetAPI + '/','Receivedorders/SSY8J00101/?select=displayname','','',True);
//NxShowSimpleMessage(mDisplayName,nil);
                   mDisplayName:=copy(mDisplayName,19,20);
//NxShowSimpleMessage(mDisplayName,nil);


                  // řádek v cílovém dokladu
                  mQueryID:='{ "class": "' + mCLSIDDocRow +'", "select": ["ID",], "where": " X_ProvideRow_ID = ' + QuotedStr(mRowBO.GetFieldValueAsString('X_ProvideRow_ID')) +' and Storecard_ID=' +  QuotedStr(mRowBO.GetFieldValueAsString('Storecard_ID')) +' and Parent_ID=' +  QuotedStr(mDoc_ID)+'" }';
                   mString:=APICallRest(mRowBO,'Post',mApiTArget,'query','',mQueryID,True);
                   //NxShowSimpleMessage('řádek cílového dokladu' + mstring,nil);
                   if (copy(mString,1,3)='200')  then begin      // korektní odpověď
                          if copy(mString,10,2)='ID' then begin      // záznam namezen
                                   mRow_ID:= copy(mString,15,10);
                                         //NxShowSimpleMessage('ID řádek cílového dokladu' + mRow_ID,nil);
                                         //NxShowSimpleMessage('existující pohyb šarže v cíli'  +  mid,nil);
                                         mQueryID:='{ "class": "' + 'mCLSIDRowBatch' +'", "select": ["ID",], "where": " X_Parent_ID = ' + QuotedStr(mRow_ID) +' and X_batches=' +  QuotedStr(mBatch_ID)+' and Code=' +  QuotedStr(mDoc_ID) + '" }';
                                         mString:=APICallRest(mRowBO,'Post',mApiTArget,'query','',mQueryID,True);
                                         //NxShowSimpleMessage('řádek pohybu šarže' + mstring,nil);
                                                      if (copy(mString,1,3)='200')  then begin      // korektní odpověď
                                                            if copy(mString,10,2)='ID' then begin      // záznam namezen
                                                                  mDocRowBatch_ID:= copy(mString,15,10);
                                                                  result:=mDocRowBatch_ID;
                                                            end else begin
                                                                  mNewQueryID:='{'
                                                                               +'               "Code": "' + mDoc_ID + '", '
                                                                               +'               "X_Parent_ID": "' + mRow_ID + '", '
//                                                                               +'               "X_Firm_ID": "' + mfirm_id + '", '
                                                                               +'               "X_Parent2_ID": "' + mRowBO.GetFieldValueAsString('Storecard_ID') + '", '
                                                                               +'               "X_Storecard_ID": "' + mRowBO.GetFieldValueAsString('Storecard_ID') + '", '
                                                                               +'               "X_Batches": "' + mBatch_ID + '", '
//                                                                               +'               "Name": "' + copy(mDisplayName +' - ' + mRowBO.GetFieldValueAsString('Storecard_ID.Name'),1,40) + '", '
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





function POST_APISQLxxx(AContext: TNxContext; AInput: TJSONSuperObject; APath: String): TJSONSuperObject;
var
	mParams: TNxParameters;
	mApplication: Variant;
	mCond: TNxDynSQLConditionKind;
	mDynSQL, mDataset: Variant;
	mResult: Double;
	mInfoType: String;
  mType,mField,mTable,mWhere,mGroupBy,mOrderBy:string;
  mSMSQL:string;
  mr,mFields,mValues:TStringList;
  msBody:string;
  xxx:string;
  i, iField,iValue,ax:integer;
  a:string;
  mSeparator:string;
  mString:string;
  mSQL:string;
begin


          mSMSQL:=AInput.S['mSQL'];

          try

               i:= AContext.SQLExecute(mSMSQL);





          finally

          end;





end;





Function CheckDocumentStorecard(mBO:TNxCustomBusinessObject; mtarget:string) :string;
var
mMonRows:TNxCustomBusinessMonikerCollection;
mString:string;
mhead:TNxHeaderBusinessObject;
i:integer;
begin
    mSDocError:='';
    mHead:= TnxHeaderBusinessObject(mbo);    // načtení objektu
                          mMonRows := mHead.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('Rows'));

                          for i := 0 to mMonRows.count - 1 do begin
                                mString:=API_SK_Check_string(mbo.ObjectSpace,'ID','Storecards','code=' + quotedstr(mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID.code')));
                                if Length(mString)=10 then begin
                                    //NxShowSimpleMessage('  dohledáno ' + mstring,nil);
                                end else begin
                                    mSDocError:=mSDocError + mMonRows.BusinessObject[i].GetFieldValueAsString('Storecard_ID.Displayname') +', ' + chr(10) + chr(13) ;
//                                    NxShowSimpleMessage('Nedohledáno' +  ,nil);
                                end;
                          end;
     result:=mSDocError;
end;



function API_SK_Check_string(os:TNxCustomObjectSpace;mfields:string;mtable:string;mwhere:string):string;
var
mquery:string;
begin

 mQuery:='{';
                                     mQuery:=mQuery +'"Typ": "SELECT",';
                                      mQuery:=mQuery +'"Fields": "'+ mfields + '", ';
                                       mQuery:=mQuery +'"Dotaz": "' + ' from ' + mtable + ' where ' + mwhere + '" } ' ;

          //NxShowSimpleMessage(POST_APISQL_String(NxCreateContext(os),mQuery,''),nil);



    result:=APICallString(os,'POST',mTargetDocumentAPI +'script/Synchronizace/API/APISQL_string',mQuery, true);
end;







begin
end.