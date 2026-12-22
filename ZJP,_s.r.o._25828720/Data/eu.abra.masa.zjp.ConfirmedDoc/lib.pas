procedure SendEmailForDoc(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mList, mLogs, mMailList, mUserList: TStringList;
  i, j, k: integer;
  mHorizontalSplitter, mSQL, mSubject, mBody, mPath, mDisplayPath, mMailName: string;
  mBO, mSecurityUserBO, mTextBO: TNxCustomBusinessObject;
  mDocumentParticipants, mContents: TNxCustomBusinessMonikerCollection;
begin
  mList := TStringList.Create;
  mLogs := TStringList.Create;
  mHorizontalSplitter := GetHorizontalSplitter(50);
 mSQL := 'SELECT A.ID FROM Documents A LEFT JOIN DocConfirmations DC ON DC.DOCUMENT_ID=A.ID AND DC.DocType=''DO'''#13#10 +
          'WHERE'#13#10 +
          '(not exists (select 1 from DocumentParticipants where Parent_ID=A.ID) or'#13#10 +
          '(A.ID IN (SELECT Y.Parent_ID FROM DocumentParticipants Y WHERE Y.Parent_ID=A.ID and (''A'' = ''A''))))'#13#10 +
          'AND ((((A.CATEGORY_ID IN (''4110000101'')) )) AND ( ( DC.ConfirmationState = 2 and DC.ID is not null ) '#13#10 +
          ') AND ( ( DC.IsConfirmationRequired = ''A'' and DC.ID is not null ) '#13#10 +
          ') AND ((''N'' = ''A'') OR ((''N'' = ''N'') AND (A.Revided_ID IS NULL))))'#13#10 +
          'AND NOT EXISTS (SELECT 1 FROM UserXLinks UX WHERE UX.Destination_ID = A.ID and ux.DestinationCLSID='+QuotedStr(Class_Document)+
          ' and ux.SourceCLSID='+QuotedStr(Class_EmailSent)+')';
  OS.SQLSelect(mSQL, mList);
  mLogs.Add(mHorizontalSplitter);
  mLogs.Add(DateTimeToStr(Now) + ' Začátek');
  mLogs.Add(mHorizontalSplitter);
  mLogs.Add(DateTimeToStr(Now) + ' Dokumentů ke kontrole: ' + IntToStr(mlist.count));
  if mList.count > 0 then begin
    mMailList := TStringList.Create;
    mMailList.Sorted := True;
    mMailList.Duplicates := dupIgnore;
    mBO := OS.CreateObject(Class_Document);
    for i := 0 to mList.count - 1 do begin
      mMailList.Clear;
      mBO.Load(mList.Strings[i], nil);
      mDocumentParticipants := mBO.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Participants'));
      mContents:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Contents'));
      mPath:=mContents.BusinessObject[0].GetFieldValueAsString('PathAndFileName');
      mDisplayPath:=mPath;
      mPath:=NxSearchReplace(mPath,'\','/',[srall]);
      for j := 0 to mDocumentParticipants.count - 1 do begin
        if not(NxIsEmptyOID(mDocumentParticipants.BusinessObject[j].GetFieldValueAsString('SecurityRole_ID'))) then begin
          mUserList := TStringList.Create;
          OS.SQLSelect('Select user_id from SecurityUserRoleLinks where role_id=' + QuotedStr(mDocumentParticipants.BusinessObject[j].GetFieldValueAsString('SecurityRole_ID')), mUserList);
          if mUserList.count > 0 then begin
            mSecurityUserBO := Os.CreateObject(Class_SecurityUser);
            for k := 0 to mUserList.count - 1 do begin
              mSecurityUserBO.Load(mUserList.Strings[k], nil);
              mMailList.Add(mSecurityUserBO.GetFieldValueAsString('Address_ID.Email'));
            end;
            mSecurityUserBO.Free;
          end;
          mUserList.Free;
        end;
      end;
      mLogs.Add(DateTimeToStr(Now) + ' ' + mbo.DisplayName);
      if mMailList.count > 0 then begin
        mTextBO:=OS.CreateObject(Class_URBOTexts);
        mTextBO.Load('2DF6000101',nil);
        mSubject:=mTextBO.GetFieldValueAsString('X_Subject')+' '+mbo.DisplayName;
        mBody:=mTextBO.GetFieldValueAsString('X_Note');
        mBody:=NxSearchReplace(mBody,'#externalpathdocument#',mPath,[srAll]);
        mBody:=NxSearchReplace(mBody,'#displaypathdocument#',mDisplayPath,[srAll]);
        mTextBO.free;
        mMailName:=SendInternalMail(OS,'','','',mSubject,mBody,'',mBO.GetFieldValueAsString('Firm_ID'),
                            mBO.GetFieldValueAsString('Division_ID'),mBO.GetFieldValueAsString('BusTransaction_ID'),'2020000101',mBO.OID, mMailList);
        mLogs.add(DateTimeToStr(now)+' '+mMailName);
      end;
    end;
    mBO.Free;
    mMailList.Free;
  end;
  mLogs.Add(mHorizontalSplitter);
  mLogs.Add(DateTimeToStr(Now) + ' Konec');
  mLogs.Add(mHorizontalSplitter);
  Success := True;
  LogInfoStr := '' + nxCrLf + mLogs.Text;
  mList.Free;
  mLogs.Free;
end;

function SendInternalMail(AOS:TNxCustomObjectSpace; ATo, ACC, ABCC, ASubject, ABody, AAtachement,
                          AFirm_ID, ADivision_ID, ABusTransaction_ID, aAccount_ID, ADocument_ID:string; aRecipients:TStringList):String;
Var
  mMailBO, mUserXLink:TNxCustomBusinessObject;
  mMRecipients:TNxCustomBusinessMonikerCollection;
  mMailRecipient:TNxCustomBusinessObject;
  i:integer;
begin
  Result:='';
  if not(ato='') or (aRecipients.count>0) then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('EmailAccount_ID',aAccount_ID);
     mMailBO.SetFieldValueAsString('Subject',ASubject);
     mMailBO.SetFieldValueAsString('BodySavedAs','1');
     mMailbo.SetFieldValueAsInteger('SentState',1);
     mMailBO.SetFieldValueAsString('Body',ABody);
     mMailBO.SetFieldValueAsString('Firm_ID',AFirm_ID);
     mMailBO.SetFieldValueAsString('Division_ID',ADivision_ID);
     mMailBO.SetFieldValueAsString('BusTransaction_ID',ABusTransaction_ID);
     mMRecipients:=mMailBO.GetCollectionMonikerForFieldCode(mMailBO.GetFieldCode('Recipients'));
     if aRecipients.count>0 then begin
      for i:=0 to aRecipients.count-1 do begin
        mMailRecipient:=mMRecipients.AddNewObject;
        mMailRecipient.SetFieldValueAsString('Email',aRecipients.Strings[i]);
        mMailRecipient.SetFieldValueAsInteger('EmailType',0);
      end;
     end;
     if not(ato='') then begin
      mMailRecipient:=mMRecipients.AddNewObject;
      mMailRecipient.SetFieldValueAsString('Email',ATo);
      mMailRecipient.SetFieldValueAsInteger('EmailType',0);
     end;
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

     mMailBO.Save;
     Result:=mMailBO.DisplayName;
     if not(NxIsEmptyOID(ADocument_ID)) then begin
      try
        mUserXLink := aOS.CreateObject(Class_UserXLink);
        mUserXLink.New;
        mUserXLink.Prefill;
        mUserXLink.SetFieldValueAsString('SourceCLSID', Class_EmailSent);
        mUserXLink.SetFieldValueAsString('Source_ID', mMailBO.OID);
        mUserXLink.SetFieldValueAsString('DestinationCLSID', Class_Document);
        mUserXLink.SetFieldValueAsString('Destination_ID', ADocument_ID);
        mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
        mUserXLink.SetFieldValueAsString('Description', ASubject);
        mUserXLink.Save;
        mUserXLink.free;
      except
        CFxLog.SaveLog(NxCreateContext(aOS),'LA','Chyba XLINK',ExceptionMessage,2,Now);
      end;
     end;

     mMailBO.free;

  end;
end;

function GetHorizontalSplitter(aLength: Integer): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to aLength do
    Result := Result + '─';
end;

begin
end.