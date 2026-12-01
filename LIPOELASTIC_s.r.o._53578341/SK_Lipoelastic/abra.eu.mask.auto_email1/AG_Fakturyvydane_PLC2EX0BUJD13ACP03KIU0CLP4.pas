uses 'abra.eu.mask.auto_email1.auto_email', 'EU.Aabra.Mask.Validace.lib';

const
  dates_packedGUID = 'AVV1JYV5AVNOZHQCK0D4CJFUCS'; //Aktivita BO
  dates_siteGUID = 'OYC0P3TDDY1ORIJO2SKTP2KZKG';  //Faktury Vydane SITE
var
mSite: TSiteForm;
mHead : TNxHeaderBusinessObject;
mBO_source:TNxCustomBusinessObject     ;



procedure xxOdeslani_dokladu_auto(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  cSQLCmd : string;
  mIssuedInvoice : TNxCustomBusinessObject;
  mIIs : TStringList;
  mPrintList:TStringList;
  i : integer;
  emailTo : string;
  asubject,ABody,ATo,AFrom:string;
  mBO_Vzor: TNxCustomBusinessObject;
  zkratka:string;
  blat_from,blat_to, Blat_subject,Blat_body, Blat_File:string;
  aname:string;
  msestava:string;
  cDocId:string;
  mpocet:integer;
    mS_to,mS_SMTP,mS_User,mS_pasword,mS_CopyEmail,mS_BccEmail,ms_Email:string;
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
    mB_result:boolean;
    mi:integer;
    mBoolean:Boolean;
    mZaznamu,mEmailu:integer ;
    mNameFile:string;
begin
//  NxScriptingLog.EnterSection('abra.eu.mask.nazaplaceno1/Nezaplaceno1.Odeslani_dokladu_auto()', logNotice);
  try
      LogInfoStr := '';
      mpocet:=0;
      mEmailu:=0;
      mIIs := TStringList.Create;
      cDocId := '';
      try


            if true then begin
                mIssuedInvoice := OS.CreateObject(Class_IssuedInvoice);
                try

                            mIssuedInvoice.load('DIW7900101', nil) ;
                            //mIssuedInvoice:= TDynSiteForm(msite).CurrentObject;
                            mS_Email_from:='';
                            mS_docnumber:=mIssuedInvoice.GetFieldValueAsString('VarSymbol');
                            m_Context:=NxCreateContext(mIssuedInvoice.ObjectSpace);
                            mID_country:='';
                            mBO_Country:=OS.CreateObject('4J5FINKNYNDL3C5P00CA141B44');
                            try
                              mr:=TStringList.Create;

                              try
                                OS.SQLSelect('Select id from countries where code =' + quotedstr(uppercase(mIssuedInvoice.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.CountryCode'))),mr);
                                if mr.count>0 then begin
                                  mID_country:=mr.strings[0] ;
                                  mBO_Country.load(mID_country,nil);
                                end;
                              finally
                                mr.free;
                              end;

                              mBO_Universal:=OS.CreateObject('4J5FINKNYNDL3C5P00CA141B44');
                              try
                                mBO_Universal.load('1200000101',nil);

                                mS_to:=mIssuedInvoice.GetFieldValueAsString('Firm_ID.ElectronicAddress_ID.EMail') ;
                                m_Context.free;

                                try  // smtp
                                  mr1:=TStringList.create;
                                  mIssuedInvoice.ObjectSpace.SQLSelect(format(mSQL_dotaz,['name','defrolldata',quotedstr('CD1AQKBI01J4D0BAA13PP3QDDC'),quotedstr('SMTP')]),mr1);
                                  if mr1.Count=1 then mS_SMTP:=mr1.Strings[0];
                                finally
                                  mr1.free;
                                end;

                                try  // uživatel
                                  mr1:=TStringList.create;
                                  mIssuedInvoice.ObjectSpace.SQLSelect(format(mSQL_dotaz,['name','defrolldata',quotedstr('CD1AQKBI01J4D0BAA13PP3QDDC'),quotedstr('USER')]),mr1);
                                  if mr1.Count=1 then mS_User:=mr1.Strings[0];
                                finally
                                  mr1.free;
                                end;

                                try  // heslo
                                  mr1:=TStringList.create;
                                  mIssuedInvoice.ObjectSpace.SQLSelect(format(mSQL_dotaz,['name','defrolldata',quotedstr('CD1AQKBI01J4D0BAA13PP3QDDC'),quotedstr('Pasword')]),mr1);
                                  if mr1.Count=1 then mS_pasword:=mr1.Strings[0];
                                finally
                                  mr1.free;
                                end;

                                try  // port
                                  mr1:=TStringList.create;
                                  mIssuedInvoice.ObjectSpace.SQLSelect(format(mSQL_dotaz,['name','defrolldata',quotedstr('CD1AQKBI01J4D0BAA13PP3QDDC'),quotedstr('Port')]),mr1);
                                  if mr1.Count=1 then mS_Port:=strtoint(mr1.Strings[0]);
                                finally
                                  mr1.free;
                                end;

                                if mS_Email='' then begin
                                    try  // odchozi_email
                                        mr1:=TStringList.create;
                                        mIssuedInvoice.ObjectSpace.SQLSelect(format(mSQL_dotaz,['name','defrolldata',quotedstr('CD1AQKBI01J4D0BAA13PP3QDDC'),quotedstr('Email_II')]),mr1);
                                        if mr1.Count=1 then mS_Email_from:=mr1.Strings[0];
                                    finally
                                      mr1.free;
                                    end;
                                end;

                                try  // kopie emailu
                                   mr1:=TStringList.create;
                                   mIssuedInvoice.ObjectSpace.SQLSelect(format(mSQL_dotaz,['name','defrolldata',quotedstr('CD1AQKBI01J4D0BAA13PP3QDDC'),quotedstr('Copy_email')]),mr1);
                                   if mr1.Count=1 then mS_CopyEmail:=mr1.Strings[0];
                                finally
                                   mr1.free;
                                end;

                                mS_BccEmail:='';
                                try  // Blank kopie emailu
                                   mr1:=TStringList.create;
                                   mIssuedInvoice.ObjectSpace.SQLSelect(format(mSQL_dotaz,['name','defrolldata',quotedstr('CD1AQKBI01J4D0BAA13PP3QDDC'),quotedstr('BCC_email')]),mr1);
                                   if mr1.Count=1 then mS_BccEmail:=mr1.Strings[0];
                                finally
                                   mr1.free;
                                end;

                                mS_text:='';
                                ms_body:='';

                                if mID_country<>'' then begin
                                    if mBO_Country.GetFieldValueAsString('X_Subj_END')<>'' then begin
                                          mS_text:=format(mBO_Country.GetFieldValueAsString('X_Subj_END'),[mIssuedInvoice.GetFieldValueAsString('Varsymbol')]);
                                    end;
                                    if mBO_Country.GetFieldValueAsString('X_Body_END')<>'' then begin
                                         mS_body:=format(mBO_Country.GetFieldValueAsString('X_Body_END'),[mIssuedInvoice.GetFieldValueAsString('Varsymbol'),'www.lipoelastic.cz']) ;
                                    end;
                                end;

                                if mS_text='' then begin
                                   if mBO_Universal.GetFieldValueAsString('X_Subj_END')<>'' then begin
                                       mS_text:=format(mBO_Universal.GetFieldValueAsString('X_Subj_END'),[mIssuedInvoice.GetFieldValueAsString('Varsymbol')]);
                                   end;
                                end;

                                if mS_body='' then begin
                                    if mBO_Universal.GetFieldValueAsString('X_Body_END')<>'' then begin
                                        mS_body:=format(mBO_Universal.GetFieldValueAsString('X_Body_END'),[mIssuedInvoice.GetFieldValueAsString('Varsymbol'),'www.lipoelastic.cz']) ;
                                    end;
                                end;
                              finally
                                   mBO_Universal.free;
                              end;

                              mS_CopyEmail:=mS_CopyEmail;

                              Blat_subject:= mS_text;
                              Blat_body:= mS_body;

                              Blat_to := '';

                              if Blat_to= '' then Blat_to := mIssuedInvoice.GetFieldValueAsString('FirmOffice_ID.ElectronicAddress_ID.EMail');
                              if Blat_to= '' then Blat_to := mIssuedInvoice.GetFieldValueAsString('Firm_id.ElectronicAddress_ID.EMail');

                              if Blat_to<>'' then begin
                                  mPrintList := TStringList.Create;
                                  try
                                     mPrintList.Add(mIssuedInvoice.OID);
                                     AName := mIssuedInvoice.GetFieldValueAsString('Varsymbol')+'.pdf' ;
                                     mSestava:='17J0000101';

                                     // test jiné sestavy - nechodící autoemail
                                     // mSestava:='11J0000101';
                                     NxScriptingLog.WriteEvent(logDebug, 'Bude se tisknout ...');

                                     //blat_file := iPrintDocument(mIssuedInvoice,'',msestava,NxCreateContext_1(mIssuedInvoice),mPrintList, AName);
                                     //NxShowSimpleMessage(NxGetTempDir+' pocet'+inttostr(mprintlist.Count)+' id sest:'+ msestava,nil);

                                     AName := mIssuedInvoice.GetFieldValueAsString('Varsymbol')+'.pdf' ;
                                     try
                                        CFxReportManager.PrintByIDs(NxCreateContext(OS),mPrintList,'4BPBVBHBDXY4HEZ0YEG5E1UVQ4', mSestava, rtofile, pekPDF,NxGetTempDir,aname);
                                        Blat_File:=NxGetTempDir+aname;
                                        //NxShowSimpleMessage(Blat_File,nil);


                                        // NxScriptingLog.WriteEventFmt(logDebug, 'byl vytisten PDF dokument ''%s''', [blat_File]);
                                        try
                                            //CFxInternet.SMTPSendMailWithMoreFiles(1,mS_User,mS_pasword, mS_SMTP,mS_Port,mS_Email_from,blat_to,mS_CopyEmail,mS_BccEmail ,Blat_subject, Blat_body,2, Blat_File);
                                            iSendMailxx(os, Blat_subject, Blat_body, blat_to, mS_CopyEmail,mS_BccEmail ,'#300000001', Blat_File,mIssuedInvoice);
                                            //NxShowSimpleMessage(mS_User + '  -  ' + mS_pasword + '  -  ' + mS_SMTP + '  -  ' + inttostr(mS_Port) + '  -  ' +mS_Email_from + '  -  ' +blat_to + '  -  ' +mS_CopyEmail ,nil);




                                          // NxShowSimpleMessage('Zápis do emailu',nil);







                                            mEmailu:=mEmailu+1;
                                        except
                                            LogInfoStr:= LogInfoStr + chr(13) + ExceptionMessage + ' Chyba - Neodeslání emailu,  ';
                                        end;
                                      except
                                            LogInfoStr:= LogInfoStr + chr(13) + mS_docnumber +' - Chyba na dokladu , v cyklu na počtu ' + inttostr(mpocet) + ' na dokladu ' + mIIs.Strings[i] + ' Firma ' + mIssuedInvoice.GetFieldValueAsString('Firm_id.Name') +  ' nevytvořil soubor';
                                      end;
                                  finally
                                      mPrintList.free;
                                  end;
                              end else begin
                                LogInfoStr:= LogInfoStr + chr(13) + mS_docnumber +' - Nemá email, neposílám';
                              end;
                              mpocet:=mpocet+1;
                            finally
                                 mBO_Country.free;
                            end;


                    finally
                          LogInfoStr:= LogInfoStr + chr(13) + mS_docnumber +' - Ukončení zpracování , v cyklu na počtu ' + inttostr(mpocet) + ' na dokladu ' +mIIs.Strings[i];
                    end;
            end;
        //  end;
      finally
         mIIs.Free;
      end;


      Success := True;
      LogInfoStr:= LogInfoStr + chr(13) + 'Odesláno ' + IntToStr(mEmailu)+ ' emailů z '+IntToStr(mZaznamu)+' vystavených';

  except
     Success := False;
     LogInfoStr:= 'Odesláno ' + IntToStr(mEmailu)+ ' emailů z '+IntToStr(mZaznamu)+' vystavených' + chr(13)+ 'Problematický záznam ID "' + cDocId + '"' + chr(13) + ExceptionMessage;
//      LogInfoStr := format('Odesláno %i emailů z vystavených %j', [IntToStr(mEmailu), IntToStr(mZaznamu)]) + ExceptionMessage;
     NxScriptingLog.WriteEventFmt(logError, 'abra.eu.mask.nazaplaceno1/Nezaplaceno1.Odeslani_dokladu_auto(), Chyba:: %s', [ExceptionMessage]);
  end;
  mpocet:=0;

end;


 procedure iSendMailxx(AOS : TNxCustomObjectSpace; const ASubject : string; const ABody : string; ATo : string;mS_CopyEmail:string;mS_BccEmail:string;  AFrom : string = '';afilename:string;mBO_source:TNxCustomBusinessObject);
var
  mbo,mRecipient : TNxCustomBusinessObject;
  mAttachmentColl: TNxCustomBusinessMonikerCollection ;
  mSL : TStringList;
  i : integer;
  mAttachments: TNxCustomBusinessMonikerCollection;
begin
  mBO := AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
  try
    mBO.New;
    mBO.Prefill;
    if not NxIsBlank(AFrom) then
      mBO.SetFieldValueAsString('EmailAccount_ID','2140000101');
        mBO.SetFieldValueAsString('Firm_ID',mbo_source.GetFieldValueAsString('Firm_ID'));
        mBO.SetFieldValueAsString('FirmOffice_ID',mbo_source.GetFieldValueAsString('FirmOffice_ID'));
        mBO.SetFieldValueAsString('Person_ID',mbo_source.GetFieldValueAsString('Person_ID'));
    mBO.SetFieldValueAsString('Subject', ASubject);
    mBO.SetFieldValueAsInteger('BodySavedAs', 1);
    mBO.SetFieldValueAsString('Body', ABody);

    mBO.SetFieldValueAsInteger('SentState', 0);
    mBO.SetFieldValueAsString('Division_ID', '1000000101');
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

    mSL := TStringList.Create;
    try
      NxTokenToStrings(mS_CopyEmail, ';', mSL);
      for i := 0 to mSL.Count - 1 do begin
        mRecipient := mBO.GetCollectionMonikerForFieldCode(mBO.GetFieldCode('Recipients')).AddNewObject;
        mRecipient.SetFieldValueAsInteger('EmailType', 1);
        mRecipient.SetFieldValueAsString('email', mSL.Strings[i]);
      end;
    finally
      mSL.Free;
    end;

   mSL := TStringList.Create;
    try
      NxTokenToStrings(mS_BccEmail, ';', mSL);
      for i := 0 to mSL.Count - 1 do begin
        mRecipient := mBO.GetCollectionMonikerForFieldCode(mBO.GetFieldCode('Recipients')).AddNewObject;
        mRecipient.SetFieldValueAsInteger('EmailType', 2);
        mRecipient.SetFieldValueAsString('email', mSL.Strings[i]);
      end;
    finally
      mSL.Free;
    end;

    if (afilename <> '') then begin
          mAttachments := mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Attachments'));
          TNxEmailSent(mbo).AttachFile(afilename);

    end;



    mbo.save;
 //   mSite.ShowDynForm('KJAGOM3EAOI45GTB45MXJQTD0S', Nil, Nil, False, 'DoEdit;'+mbo.oid);

        NxShowSimpleMessage('Saved',nil)
    finally
       mbo.free;
    end;
end;

{
Vyvolává se po vytvoření instance formuláře.
}
{
Vyvoláva sa po vykonaní metódy CloseQuery. Pomocou tohto háčika je možné ovplyvniť, či je možné agendu/formulár zatvoriť.
}
procedure FormCloseQuery_Hook(Self: TSiteForm; var CanClose: Boolean);
begin

end;


procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Category := 'tabList';
  mAction.Caption := 'Oprava odesílání odeslání faktur';
  mAction.OnExecute := @NewValidateClick;

   mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Category := 'tabList';
  mAction.Caption := 'Koncept';
  mAction.OnExecute := @NewkonceptClick;
end;



{
Vyvolává se po načtení vlastností formuláře.
}
procedure LoadingProperties_Hook(Self: TSiteForm; AParams: TNxParameters);
begin

end;

  procedure NewkonceptClick(Sender: TComponent);
var
  mSite: TSiteForm;
  mDBGrid : TDBGrid;
  mTabList: TTabSheet;
begin
  mSite := TComponent(sender).DynSite;

  try
 xxOdeslani_dokladu_auto(msite.BaseObjectSpace,true,'OK');
 finally
 end;
end;



procedure NewValidateClick(Sender: TComponent);
var
  mSite: TSiteForm;
  mDBGrid : TDBGrid;
  mTabList: TTabSheet;
begin
  mSite := TComponent(sender).DynSite;
  {mTabList := TTabSheet(NxFindChildControl(mSite.MainPanel, 'tabList'));
  if mTabList = nil then
    RaiseException('tabList nenalezen');
  mDBGrid := TDBGrid(NxFindChildControl(mTabList, 'grdList'));
  if mDBGrid = nil then
    RaiseException('DBGrid nenalezen');     }
   //NxShowSimpleMessage('jdu odesílat',mSite);
  Odeslani_dokladu_auto(msite.BaseObjectSpace,true,'OK');
end;






begin
end.