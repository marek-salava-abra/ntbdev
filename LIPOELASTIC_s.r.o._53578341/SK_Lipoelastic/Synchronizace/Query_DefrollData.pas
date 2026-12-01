uses  '_Knihovny_ALL.Progress',
      '_Knihovny_ALL.Parse',
      'Synchronizace.API';

function GetQueryDefroll(self:TNxCustomBusinessObject;Itarget:integer;mquery:string): string;
var
I:integer;
mQueryID,mString,mid:string;
begin

                  mquery:='{'   ;
                  //mquery:=mquery + '"id": "' +  Self.OID +'"'  ;
                  mquery:=mquery + ' "Code":"' +  Self.GetFieldValueAsString('Code') +'" ';
                  mQuery:=mquery + ', "Name":"' +                                   copy(Self.GetFieldValueAsString('Name'),1,80) +'" '                             ;
                  mquery:=mquery + ', "Hidden": '  +  BoolToStr(Self.GetFieldValueAsBoolean('Hidden')) +' ' ;

                  mquery:=mquery + ', "X_Storecard_ID":"'  +  Self.GetFieldValueAsString('X_Storecard_ID') +'" ' ;
                  mQueryID:='{'
                              + ' "class": "' + 'StoreBatches' +'",'
                              +' "select": ["ID",],'
                              + ' "where": " Name = ' + QuotedStr(self.GetFieldValueAsString('X_Batches.Name'))
                              +' " '
                              +'}';
                              mString:= APICallRest(self,'Post',mTargetAPI,'/query','',mQueryID,true);


                             if (copy(mString,1,3)='200') or (copy(mString,1,3)='201') then begin

                                             mID:= copy(mString,15,10);
                                             // mID:= mString;
                                                   mquery:=mquery + ', "X_Batches":"'  +  mID +'" ' ;

                              end ;







                  mquery:=mquery + ', "X_Quantity":"'  +  NxFloatToIBStr(Self.GetFieldValueAsFloat('X_quantity')) +'" ' ;
                  mquery:=mquery + ', "X_CLSID":"'  +  Self.GetFieldValueAsString('X_CLSID') +'" ' ;
                  mquery:=mquery + ', "X_Store_ID":"'  +  '1030000101' +'" ' ;
                  mquery:=mquery + ', "X_CreatedBy_ID":"'  +  '2PK0000101' +'" ' ;


         result:=mQuery;

end;


function GetNewQuery(self:TNxCustomBusinessObject;iTarget:integer;mTable:string;): string;
var
I:integer;
mMon:TNxCustomBusinessMonikerCollection;
mNewQueryID:string;
mID,mstring:string;
mQueryID:string;
begin
   mid:='';
   if self.GetFieldValueAsString('X_Batches.Name')<>'' then begin
         mQueryID:='{'
                              + ' "class": "' + 'StoreBatches' +'",'
                              +' "select": ["ID",],'
                              + ' "where": " Name = ' + QuotedStr(self.GetFieldValueAsString('X_Batches.Name'))
                              +' " '
                              +'}';
                              mString:= APICallRest(self,'Post',mTargetAPI,'/query','',mQueryID,true);


                             if (copy(mString,1,3)='200') or (copy(mString,1,3)='201') then begin

                                             mID:= copy(mString,15,10);
                                             // mID:= mString;
                                             //      mquery:=mquery + ', "X_Batches":"'  +  mID +'" ' ;
                             end else begin
                                       mID:='';
                              end ;
    end;





    mNewQueryID:='{"info_type": "New_value" '
                                     +','+' "mSQL": "INSERT INTO ' + mtable + ' (Code,Name,ID,Hidden,CLSID,X_storecard_ID,X_Firm_ID,X_Store_ID,X_Quantity,X_ABRADate,X_CreatedBy_ID,X_batches) VALUES (' +
                                            quotedstr(Self.GetFieldValueAsString('Code'))
                                            + ','+ quotedstr(Self.GetFieldValueAsString('Name'))
                                            + ','+ quotedstr(Self.OID)
                                            + ','+ quotedstr('N')
                                            + ','+ quotedstr(Self.GetFieldValueAsString('CLSID'))
                                            + ','+ quotedstr(Self.GetFieldValueAsString('X_storecard_ID'))
                                            + ','+ quotedstr('JJHF800101')
                                            + ','+ quotedstr('1030000101')
                                            + ','+ quotedstr(NxFloatToIBStr(Self.GetFieldValueAsFloat('X_Quantity')))
                                            + ','+ quotedstr(NxFloatToIBStr(Self.GetFieldValueAsDateTime('X_ABRADate')))
                                            + ','+ quotedstr('2PK0000101')
                                            + ','+ quotedstr(mid)
                                            + ')"}';
   result:=mNewQueryID;
end;


begin
end.