uses 'eu.vpo.constants.const';

procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TBasicAction;
  mUser:TNxCustomBusinessObject;
begin
mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := '+ Odeslat dodavateli';
mBut.Hint := 'Založí e-mail pro zaslání reklamace dodavateli';
mBut.Category := 'tabDetail';
mBut.OnExecute := @SendRD;

end;

Procedure SendRD(Sender:TComponent);
var
 mSite:TSiteForm;
 mBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mFileList:TStringList;
 i:integer;
 mRecipient, mCMDString:string;
 mEmailSubject,mMailPath:string;
 mDir:string;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 mBO:=TDynSiteForm(msite).CurrentObject;
 mFileList:=TStringList.create;
 mRecipient:='';
 mCMDString:='';
 if assigned(mbo) then begin
 if mbo.GetFieldValueAsString('ActQueue_ID.Code')='RD' then begin
  mEmailSubject:='Reklamace '+mbo.DisplayName;
  if not(NxIsValidEMail(mRecipient,false)) and NxIsValidEMail(mbo.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.EMail'),false) then mRecipient:=mbo.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.EMail');
  if NxMessageBox('Dotaz','Přejete si odeslat reklamaci '+mBO.DisplayName+ '?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
           mDir:=cRootPath01+'vpo\B_abra\'+mbo.GetFieldValueAsString('ActQueue_ID.Code')+'\'+mbo.GetFieldValueAsString('Period_ID.Code')+'\'+NxSearchReplace(mbo.DisplayName,'/','-',[srAll])+'\';
           NxGetFileList(mDir,mFileList,'*.*',false);
           if mFileList.Count>0 then begin
           for i:=0 to mFileList.count-1 do begin
            if Length(mFileList.strings[i])>3 then
            mCMDString:=mCMDString+' -a '+mdir+mFileList.strings[i];
           end;
           end;
       if not(NxIsValidEMail(mRecipient,False)) then ShellAPI.Execute('open', 'mapimail.exe',
          ' -b "'+mbo.GetFieldValueAsString('Description')+'" -s "'+mEmailSubject+'" -d '+mCMDString,
          mMailPath)

       else
       ShellAPI.Execute('open', 'mapimail.exe',
          '-t "'+mRecipient+'"  -b "'+mbo.GetFieldValueAsString('Description')+'" -s "'+mEmailSubject+'" -d '+mCMDString,
          mMailPath);
       end;
 end;
 end;
end;


begin
end.