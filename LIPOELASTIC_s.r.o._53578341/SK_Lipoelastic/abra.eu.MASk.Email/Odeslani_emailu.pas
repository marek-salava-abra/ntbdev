Const
mSelectFV='SELECT A.ID FROM ' +
                'IssuedInvoices A ' +
                'LEFT JOIN Firms F ON F.ID=A.Firm_ID ' +
                'WHERE (A.docdate$date>%S) and (A.docdate$date<=%S)' +
                              ' order by F.ElectronicAddress_ID desc ' ;
mSQL_dotaz='select %s from %s where clsid=%s and code=%s';

procedure SendEmailFV (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
 var
  mBO_FV:TNxCustomBusinessObject;
  i:Integer;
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
    mPrintList:tstringlist;
    mSestava:string;
    aname:string;
    blat_file:string;
    blat_to:string;
begin
  Success := True;
  LogInfoStr := '';
  m_Context:=NxCreateContext(os);
         mID_country:='';


             mBO_Universal:=os.CreateObject('4J5FINKNYNDL3C5P00CA141B44');
             try
             mBO_Universal.load('1200000101',nil);

                       m_Context.free;
                          try  // smtp
                            mr1:=TStringList.create;
                            os.SQLSelect(format(mSQL_dotaz,['name','defrolldata',quotedstr('CD1AQKBI01J4D0BAA13PP3QDDC'),quotedstr('SMTP')]),mr1);
                            if mr1.Count=1 then mS_SMTP:=mr1.Strings[0];
                          finally
                            mr1.free;
                          end;
                          try  // uživatel
                            mr1:=TStringList.create;
                            os.SQLSelect(format(mSQL_dotaz,['name','defrolldata',quotedstr('CD1AQKBI01J4D0BAA13PP3QDDC'),quotedstr('USER')]),mr1);
                            if mr1.Count=1 then mS_User:=mr1.Strings[0];
                          finally
                            mr1.free;
                          end;
                          try  // heslo
                            mr1:=TStringList.create;
                            os.SQLSelect(format(mSQL_dotaz,['name','defrolldata',quotedstr('CD1AQKBI01J4D0BAA13PP3QDDC'),quotedstr('Pasword')]),mr1);
                            if mr1.Count=1 then mS_pasword:=mr1.Strings[0];
                          finally
                            mr1.free;
                          end;
                          try  // port
                            mr1:=TStringList.create;
                            os.SQLSelect(format(mSQL_dotaz,['name','defrolldata',quotedstr('CD1AQKBI01J4D0BAA13PP3QDDC'),quotedstr('Port')]),mr1);
                            if mr1.Count=1 then mS_Port:=strtoint(mr1.Strings[0]);
                          finally
                            mr1.free;
                          end;
                            if mS_Email='' then begin
                                  try  // odchozi_email
                                  mr1:=TStringList.create;
                                  os.SQLSelect(format(mSQL_dotaz,['name','defrolldata',quotedstr('CD1AQKBI01J4D0BAA13PP3QDDC'),quotedstr('Email_from')]),mr1);
                                  if mr1.Count=1 then mS_Email_from:=mr1.Strings[0];
                                finally
                                  mr1.free;
                                end;
                             end;
                          try  // kopie emailu
                            mr1:=TStringList.create;
                            os.SQLSelect(format(mSQL_dotaz,['name','defrolldata',quotedstr('CD1AQKBI01J4D0BAA13PP3QDDC'),quotedstr('Copy_email')]),mr1);
                            if mr1.Count=1 then mS_CopyEmail:=mr1.Strings[0];

                          finally
                            mr1.free;
                          end;

                  finally
                      mBO_Universal

                  end;










  mr:=TStringList.create;
  try
     os.SQLSelect(format(mSelectFV,['A']),mr);
     if mr.Count>0 then begin
         mBO_FV:=os.CreateObject('O3BDOKTWEFD13ACM03KIU0CLP4');
         try


              for i:=0 to mr.count-1 do begin
                 mBO_FV.load(mr.Strings[i],nil);
                         mS_to:=mBO_FV.GetFieldValueAsString('Firm_ID.ElectronicAddress_ID.EMail') ;

                         mPrintList := TStringList.Create;
                          try
                                  mPrintList.Add(mBO_FV.OID);
                                  mSestava:='17J0000101';
                                  NxScriptingLog.WriteEvent(logDebug, 'Bude se tisknout ...');
                                  AName := mBO_FV.GetFieldValueAsString('Varsymbol')+'.pdf' ;
                                  CFxReportManager.PrintByIDs(NxCreateContext(os),mPrintList,'TAQ22POZTCZOHDJV5R2343WLOO', mSestava, rtofile, pekPDF,NxGetTempDir,aname);
                                  Blat_File:=NxGetTempDir+'\'+aname;
                          finally
                            mPrintList.free;
                          end;

                    mS_to:='martin.skacel@abra.eu';
                    mS_CopyEmail:='martin.skacel@abra.eu';

                    CFxInternet.SMTPSendMailWithMoreFiles(1,mS_User,mS_pasword, mS_SMTP,mS_port, mS_Email_from,mS_to,mS_CopyEmail,'' ,mS_text, mS_body,2, Blat_File);

                   NxShowSimpleMessage(mS_User + '  -  ' + mS_pasword + '  -  ' + mS_SMTP + '  -  ' + inttostr(mS_Port) + '  -  ' +mS_Email_from + '  -  ' +blat_to + '  -  ' +mS_CopyEmail ,nil);





              end;

         finally
            mBO_FV.free;
         end;
     end;
  finally
      mr.free;
  end;





end;

function Lib_send_email(mS_SMTP:string;mS_User:string;mS_pasword:string;mS_email:string;mS_text:string;mS_body:string):Boolean;
begin
end;




begin
end.