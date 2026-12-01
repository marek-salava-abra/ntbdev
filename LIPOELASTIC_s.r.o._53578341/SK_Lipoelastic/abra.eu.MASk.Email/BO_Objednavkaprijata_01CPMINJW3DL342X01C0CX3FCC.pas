uses 'abra.eu.MASk.Email.Odeslani_emailu' ;

//const
//mSQL_dotaz='select %s from %s where clsid=%s and code=%s';

procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
    mS_to,mS_SMTP,mS_User,mS_pasword,mS_CopyEmail,ms_Email:string;
    MBO_text,mBO_Country,mBO_Universal:TNxCustomBusinessObject;
    mS_text:string;
    mS_port:Integer;
    mS_Email_from:string;
    mS_body:string;
    mS_docnumber:string;
    mR1,mr:TStringList;
    M_Context:tnxcontext;
    mS_zapati:string;
    mID_country:string;
begin
   mS_Email_from:='';
   if (Self.GetFieldValueAsBoolean('Firm_ID.X_Email_notification'))

   then begin                  //(Self.GetFieldValueAsString('DocQueue_id.code')='OPT')  and

          //mS_docnumber:=Self.GetMonikerForFieldCode(Self.GetFieldCode('DocQueue_id')).BusinessObject.GetFieldValueAsString('code') + '-' +
          //              IntToStr(self.GetFieldValueAsInteger('Ordnumber'))+ '/' +
          //              Self.GetMonikerForFieldCode(Self.GetFieldCode('Period_id')).BusinessObject.GetFieldValueAsString('code');

         mS_docnumber:=Self.GetFieldValueAsString('X_VarSymbol');
         m_Context:=NxCreateContext(self.ObjectSpace);
         mID_country:='';

         mBO_Country:=self.ObjectSpace.CreateObject('4J5FINKNYNDL3C5P00CA141B44');
         mr:=TStringList.Create;
         try
            self.ObjectSpace.SQLSelect('Select id from countries where code =' + quotedstr(self.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.CountryCode')),mr);
            if mr.count>0 then begin
                 mID_country:=mr.strings[0] ;
                 mBO_Country.load(mID_country,nil);
                 mS_Email_from:=mBO_Country.GetFieldValueAsString('X_email_od') ;
            end;
         finally
            mr.free;
         end;

         try
             mBO_Universal:=self.ObjectSpace.CreateObject('4J5FINKNYNDL3C5P00CA141B44');
             try
             mBO_Universal.load('1200000101',nil);
                        // if mS_to<>'' then mS_to:=self.GetFieldValueAsString('Person_ID.Address_ID.EMail');

                        // if mS_to<>'' then mS_to:=self.GetFieldValueAsString('FirmOffice_ID.Address_ID.EMail');

                        mS_to:=self.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.EMail') ;
                       m_Context.free;
                          try  // smtp
                            mr1:=TStringList.create;
                            self.ObjectSpace.SQLSelect(format(mSQL_dotaz,['name','defrolldata',quotedstr('CD1AQKBI01J4D0BAA13PP3QDDC'),quotedstr('SMTP')]),mr1);
                            if mr1.Count=1 then mS_SMTP:=mr1.Strings[0];
                          finally
                            mr1.free;
                          end;
                          try  // uživatel
                            mr1:=TStringList.create;
                            self.ObjectSpace.SQLSelect(format(mSQL_dotaz,['name','defrolldata',quotedstr('CD1AQKBI01J4D0BAA13PP3QDDC'),quotedstr('USER')]),mr1);
                            if mr1.Count=1 then mS_User:=mr1.Strings[0];
                          finally
                            mr1.free;
                          end;
                          try  // heslo
                            mr1:=TStringList.create;
                            self.ObjectSpace.SQLSelect(format(mSQL_dotaz,['name','defrolldata',quotedstr('CD1AQKBI01J4D0BAA13PP3QDDC'),quotedstr('Pasword')]),mr1);
                            if mr1.Count=1 then mS_pasword:=mr1.Strings[0];
                          finally
                            mr1.free;
                          end;
                          try  // port
                            mr1:=TStringList.create;
                            self.ObjectSpace.SQLSelect(format(mSQL_dotaz,['name','defrolldata',quotedstr('CD1AQKBI01J4D0BAA13PP3QDDC'),quotedstr('Port')]),mr1);
                            if mr1.Count=1 then mS_Port:=strtoint(mr1.Strings[0]);
                          finally
                            mr1.free;
                          end;
                            if mS_Email='' then begin
                                  try  // odchozi_email
                                  mr1:=TStringList.create;
                                  self.ObjectSpace.SQLSelect(format(mSQL_dotaz,['name','defrolldata',quotedstr('CD1AQKBI01J4D0BAA13PP3QDDC'),quotedstr('Email_from')]),mr1);
                                  if mr1.Count=1 then mS_Email_from:=mr1.Strings[0];
                                finally
                                  mr1.free;
                                end;
                             end;
                          try  // kopie emailu
                            mr1:=TStringList.create;
                            self.ObjectSpace.SQLSelect(format(mSQL_dotaz,['name','defrolldata',quotedstr('CD1AQKBI01J4D0BAA13PP3QDDC'),quotedstr('Copy_email')]),mr1);
                            if mr1.Count=1 then mS_CopyEmail:=mr1.Strings[0];

                          finally
                            mr1.free;
                          end;

                          if osNew in self.State then begin      // novy
                                 mS_text:='';
                                 ms_body:='';
                                 if not NxIsEmptyOID(mBO_Country.oid) then begin
                                        if mBO_Country.GetFieldValueAsString('X_Subj_New')<>'' then begin
                                              mS_text:=format(mBO_Country.GetFieldValueAsString('X_Subj_New'),[mS_docnumber]);
                                              mS_text:=mS_text;
                                        end;
                                        if mBO_Country.GetFieldValueAsString('X_Body_New')<>'' then begin
                                            mS_body:=format(mBO_Country.GetFieldValueAsString('X_Body_New'),[mS_docnumber,'www.lipoelastic.cz']) ;
                                        end;
                                  end;
                                      if mS_text='' then begin
                                         if mBO_Universal.GetFieldValueAsString('X_Subj_New')<>'' then begin
                                              mS_text:=format(mBO_Universal.GetFieldValueAsString('X_Subj_New'),[mS_docnumber]);
                                              mS_text:=mS_text;
                                          end;
                                      end;
                                      if mS_body='' then begin
                                          if mBO_Universal.GetFieldValueAsString('X_Body_New')<>'' then begin
                                              mS_body:=format(mBO_Universal.GetFieldValueAsString('X_Body_New'),[mS_docnumber,'www.lipoelastic.cz']) ;
                                          end;
                                      end;

                                     if (mBO_Country.GetFieldValueAsString('X_Subj_New')<>'') then CFxInternet.SMTPSendMailWithMoreFiles(1,mS_User,mS_pasword, mS_SMTP,mS_port, mS_Email_from,mS_to,mS_CopyEmail,'' ,mS_text, mS_body,2, '');

                               {

                                 Try
                                    MBO_text:=self.ObjectSpace.CreateObject('CD1AQKBI01J4D0BAA13PP3QDDC');
                                    MBO_text.Load('54R0000101',nil);
                                    mS_text:=format(MBO_text.GetFieldValueAsString('U_predmet'),[mS_docnumber]);
                                                        mS_text:=mS_text+'  ' +ms_to;
                                    mS_body:=format(MBO_text.GetFieldValueAsString('U_telo'),[mS_docnumber,'www.lipoelastic.cz']) ;



                                     //self.SetFieldValueAsDateTime('X_',trunc(now());
                                 finally
                                    MBO_text.free;
                                 end;   }
                          end;

                           if (self.GetFieldValueAsBoolean('X_Canceled') and (self.getFieldValueAsDateTime('X_Storno')<100)) then begin
                                                                  mS_text:='';
                                 ms_body:='';
                                 if not NxIsEmptyOID(mBO_Country.oid) then begin
                                        if mBO_Country.GetFieldValueAsString('X_Subj_strono')<>'' then begin
                                              mS_text:=format(mBO_Country.GetFieldValueAsString('X_Subj_strono'),[mS_docnumber]);
                                              mS_text:=mS_text;
                                        end;
                                        if mBO_Country.GetFieldValueAsString('X_Body_storno')<>'' then begin
                                            mS_body:=format(mBO_Country.GetFieldValueAsString('X_Body_storno'),[mS_docnumber,'www.lipoelastic.cz']) ;
                                        end;
                                  end;
                                      if mS_text='' then begin
                                         if mBO_Universal.GetFieldValueAsString('X_Subj_strono')<>'' then begin
                                              mS_text:=format(mBO_Universal.GetFieldValueAsString('X_Subj_strono'),[mS_docnumber]);
                                              mS_text:=mS_text;
                                          end;
                                      end;
                                      if mS_body='' then begin
                                          if mBO_Universal.GetFieldValueAsString('X_Body_storno')<>'' then begin
                                              mS_body:=format(mBO_Universal.GetFieldValueAsString('X_Body_storno'),[mS_docnumber,'www.lipoelastic.cz']) ;
                                          end;
                                      end;

                                     if (mBO_Country.GetFieldValueAsString('X_Subj_strono')<>'') then CFxInternet.SMTPSendMailWithMoreFiles(1,mS_User,mS_pasword, mS_SMTP,mS_port, mS_Email_from,mS_to,mS_CopyEmail,'' ,mS_text, mS_body,2, '');
                                     if self.getFieldValueAsDateTime('X_Storno')<100 then self.SetFieldValueAsDateTime('X_Storno',trunc(now()));


                                {
                                 Try
                                    MBO_text:=self.ObjectSpace.CreateObject('CD1AQKBI01J4D0BAA13PP3QDDC');
                                    MBO_text.Load('64R0000101',nil);
                                    mS_text:=format(MBO_text.GetFieldValueAsString('U_predmet'),[mS_docnumber]);
                                    mS_text:=mS_text+'  ' +ms_to;
                                    mS_body:=format(MBO_text.GetFieldValueAsString('U_telo'),[mS_docnumber,'www.lipoelastic.cz']);



                                 finally
                                    MBO_text.free;
                                 end; }
                          end;
                          if not self.GetFieldValueAsBoolean('X_Canceled') and self.GetFieldValueAsBoolean('Closed') and (self.getFieldValueAsDateTime('X_Expedice')<100) then begin

                               mS_text:='';
                                 ms_body:='';
                                 if not NxIsEmptyOID(mBO_Country.oid) then begin
                                        if mBO_Country.GetFieldValueAsString('X_Subj_change')<>'' then begin
                                              mS_text:=format(mBO_Country.GetFieldValueAsString('X_Subj_change'),[mS_docnumber]);
                                              mS_text:=mS_text;
                                        end;
                                        if mBO_Country.GetFieldValueAsString('X_Body_Change')<>'' then begin
                                            mS_body:=format(mBO_Country.GetFieldValueAsString('X_Body_Change'),[mS_docnumber,'www.lipoelastic.cz']) ;
                                        end;
                                  end;
                                      if mS_text='' then begin
                                         if mBO_Universal.GetFieldValueAsString('X_Subj_change')<>'' then begin
                                              mS_text:=format(mBO_Universal.GetFieldValueAsString('X_Subj_change'),[mS_docnumber]);
                                              mS_text:=mS_text;
                                          end;
                                      end;
                                      if mS_body='' then begin
                                          if mBO_Universal.GetFieldValueAsString('X_Body_Change')<>'' then begin
                                              mS_body:=format(mBO_Universal.GetFieldValueAsString('X_Body_Change'),[mS_docnumber,'www.lipoelastic.cz']) ;
                                          end;
                                      end;

                                     if (mBO_Country.GetFieldValueAsString('X_Subj_change')<>'') then CFxInternet.SMTPSendMailWithMoreFiles(1,mS_User,mS_pasword, mS_SMTP,mS_port, mS_Email_from,mS_to,mS_CopyEmail,'' ,mS_text, mS_body,2, '');
                                     if self.getFieldValueAsDateTime('X_Expedice')<50 then self.SetFieldValueAsDateTime('X_Expedice',now());

                                 {

                                  Try
                                    MBO_text:=self.ObjectSpace.CreateObject('CD1AQKBI01J4D0BAA13PP3QDDC');
                                    MBO_text.Load('44R0000101',nil);
                                    mS_text:=format(MBO_text.GetFieldValueAsString('U_predmet'),[mS_docnumber]);
                                    mS_text:=mS_text+'  ' +ms_to;
                                    mS_body:=format(MBO_text.GetFieldValueAsString('U_telo'),[mS_docnumber,'www.lipoelastic.cz']);



                                 finally
                                    MBO_text.free;
                                 end;  }
                          end;
                finally
                    mBO_Universal.free
                end;
          finally
              mBO_Country.Free;
          end;
    end;
end;

begin
end.