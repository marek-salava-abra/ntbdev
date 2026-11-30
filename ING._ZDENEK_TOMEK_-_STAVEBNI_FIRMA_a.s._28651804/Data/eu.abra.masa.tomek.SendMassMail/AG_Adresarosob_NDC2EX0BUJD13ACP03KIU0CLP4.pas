uses '.dlg';

procedure InitSite_Hook(Self: TSiteForm);

var
  mAct: TBasicAction;
  mAlist:TActionList;
  i:Integer;
begin
  mAlist:=self.GetMainActionList;
  mAct := Self.GetNewAction;
  mAct.Caption := 'Odešli hromadný mail';
  mAct.Category := 'tabList';
  mAct.OnExecute := @SendMassMail;
end;

Procedure SendMassMail(Sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mList, mSentMails:TStringList;
 mAccount_ID, mText_ID, mAttachmentFile, mMail_ID:string;
 mOpenDlg:TOpenDialog;
 i:integer;
 mSubject, mBody, mTO:string;
 mPersonBO, mTextBO:TNxCustomBusinessObject;
begin
 mSite:=TComponent(Sender).BusRollSite;
 mList:=TStringList.Create;
 TBusRollSiteForm(mSite).List.GetSelectedId(mList);
 mOS:=TBusRollSiteForm(mSite).BaseObjectSpace;
 mAccount_ID:='';
 mText_ID:='';
 mAttachmentFile:='';
 if mList.Count>0 then begin
   if NxMessageBox('Dotaz', 'Přejete si odeslat hromadný mail '+IntToStr(mlist.count)+' příjemcům?', mdConfirm, mdbYesNo, 1, nil, False, mSite) = mrYes then begin

       if GetDataForEmail(mSite,mAccount_ID, mText_ID) then begin
          if NxIsEmptyOID(mAccount_ID) or NxIsEmptyOID(mText_ID) then begin
            NxShowSimpleMessage('Nejsou vyplněny obě hodnoty, ukončuji.', mSite);
            exit;
          end else begin
            if NxMessageBox('Dotaz', 'Přejete si připojit přílohu k emailu?', mdConfirm, mdbYesNo, 1, nil, False, mSite) = mrYes then begin
                mOpenDlg:=TOpenDialog.Create(sender);
                mOpenDlg.Title := 'Příloha k emailu';
                //mOpenDlg.Filter := 'Soubory PDF (*.pdf)| *.pdf';
                if mOpenDlg.Execute then mAttachmentFile:=mOpenDlg.FileName;
                mOpenDlg.free;
            end;
             try
               mSentMails:=TStringList.Create;
               WaitWin.StartProgress('Čekejte, prosím ...', '', mList.count);
                 mTextBO:=mOS.CreateObject(Class_BO_MailTexts);
                 mTextBO.Load(mText_ID,nil);
                 for i:=0 to mlist.count-1 do begin
                   mPersonBO:=mOS.CreateObject(Class_Person);
                   mPersonBO.Load(mlist.Strings[i],nil);
                   mTO:=mPersonBO.GetFieldValueAsString('Address_ID.Email');
                   mSubject:=mTextBO.GetFieldValueAsString('X_Subject');
                   mBody:=mTextBO.GetFieldValueAsString('X_Note');
                   mBody:=NxSearchReplace(mBody,'#NAME#',mPersonBO.GetFieldValueAsString('SalutationName'),[srAll]);
                   if NxIsValidEMail(mTO,false) then
                    mMail_ID:=SendInternalMail(mOS,mTO,'','', mSubject, mBody,mAttachmentFile,'','4000000101','',mAccount_ID,1);
                   if not(NxIsEmptyOID(mMail_ID)) then mSentMails.Add(QuotedStr(mMail_ID));
                   mPersonBO.free;
                   WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(mList.count));
                   WaitWin.StepIt;
                 end;
               WaitWin.Stop;
             except
              NxShowSimpleMessage(ExceptionMessage,mSite);
              WaitWin.Stop;
             end;
             NxShowSimpleMessage('Odeslal jsem '+IntToStr(mSentMails.Count)+' emailů.',mSite);
             TBusRollSiteForm(mSite).ShowSite(Site_EmailsSent,true,'QueryByUserDynSQLCondition;A.ID in ('+mSentMails.DelimitedText+')');
          end;
       end;
   end;
 end;
end;

function SendInternalMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ABCC:String;
                           ASubject, ABody, AAtachement, AFirm_ID, ADivision_ID, ABusOrder_ID, aEmailAccount_ID:String; aBodySavedAs:Integer):string;
Var
  mMailBO:TNxCustomBusinessObject;
  mMRecipients:TNxCustomBusinessMonikerCollection;
  mMailRecipient:TNxCustomBusinessObject;
begin
  Result:='';
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('EmailAccount_ID',aEmailAccount_ID);
     mMailBO.SetFieldValueAsString('Subject',ASubject);
     mMailBO.SetFieldValueAsString('BodySavedAs',IntToStr(aBodySavedAs));
     mMailbo.SetFieldValueAsInteger('SentState',1);
     mMailBO.SetFieldValueAsString('Body',ABody);
     mMailBO.SetFieldValueAsString('Firm_ID',AFirm_ID);
     mMailBO.SetFieldValueAsString('Division_ID',ADivision_ID);
     mMailBO.SetFieldValueAsString('BusOrder_ID',ABusOrder_ID);
     mMRecipients:=mMailBO.GetCollectionMonikerForFieldCode(mMailBO.GetFieldCode('Recipients'));

     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ATo);
     mMailRecipient.SetFieldValueAsInteger('EmailType',0);
     if not(acc='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ACC);
     mMailRecipient.SetFieldValueAsInteger('EmailType',1);
     end;
     if not(ABCC='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ABCC);
     mMailRecipient.SetFieldValueAsInteger('EmailType',2);
     end;

     if not(AAtachement='') then begin
      TNxEmailSent(mMailBO).AttachFile(AAtachement);
     end;



     mMailBO.Save;
     Result:=mMailBO.OID;
     mMailBO.free;

  end;
end;

begin
end.