procedure PrintActivities(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mRoleList, mBusOrderList, mCrmActivitiesList:tstringlist;
 i,j,k:integer;
 mBusOrderBO, mRoleBO:TNxCustomBusinessObject;
 mReport_ID, fName:string;
begin                     //specialista do subject
  mReport_ID:='3YQ1000101';
  mRoleList:=TStringList.create;
  OS.SQLSelect('Select id from securityroles where X_CRMMail=''A'' and hidden=''N'' ', mRoleList);
  if mRoleList.count>0 then begin
    mBusOrderList:=TStringList.Create;
    OS.SQLSelect('Select id from busorders where X_CRMMail=''A'' and hidden=''N'' ', mBusOrderList);
    if mBusOrderList.Count>0 then begin
      for i:=0 to mRoleList.count-1 do begin
        for j:=0 to mBusOrderList.count-1 do begin
          mCrmActivitiesList:=TStringList.Create;
          OS.SQLSelect('SELECT ID FROM CRMActivities WHERE ACTIVITYTYPE_ID IN (''1700000101'',''1100000101'') and Status = 1 '+
                       'and SolverRole_ID='+QuotedStr(mRoleList.strings[i])+' and BusOrder_ID='+QuotedStr(mBusOrderList.Strings[j]),mCrmActivitiesList);
          if mCrmActivitiesList.count>0 then begin
            mRoleBO:=OS.CreateObject(Class_SecurityRole);
            mRoleBO.load(mRoleList.strings[i],nil);
            mBusOrderBO:=OS.CreateObject(Class_BusOrder);
            mBusOrderBO.load(mBusOrderList.strings[j],nil);
            fName:=NxSearchReplace(mRoleBO.GetFieldValueAsString('Name')+'_'+mBusOrderBO.GetFieldValueAsString('code'),' ','_',[srAll])+'.pdf';
            CFxReportManager.PrintByIDs(NxCreateContext(OS),mCrmActivitiesList,GetDynSource(os,mReport_ID),mReport_ID,rtoFile,pekPDF,NxGetTempDir,fName);
            SendInternalMail(OS,mBusOrderBO.GetFieldValueAsString('X_Email'),'schaffer@odonto.cz;koval@odonto.cz;muranyi@odonto.cz','',
               'Aktivity specialista '+mRoleBO.GetFieldValueAsString('Name'),'viz příloha',NxGetTempDir+fName,
               mBusOrderBO.GetFieldValueAsString('Firm_ID'),mBusOrderBO.GetFieldValueAsString('Division_ID'),mBusOrderBO.OID,'','');
            if FileExists(NxGetTempDir+fName) then DeleteFile(NxGetTempDir+fName);
          end;
        end;
      end;
    end;
  end;
  Success := True;
  LogInfoStr := '';
end;


procedure SendInternalMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ABCC:String; ASubject:String;
        ABody:String; AAtachement:String; AFirm_ID:String; ADivision_ID:String; ABusOrder_ID:String; AReplyTo:string; aBusTransaction_ID:string;);
Var
  mMailBO, mUserXLink:TNxCustomBusinessObject;
  mMRecipients:TNxCustomBusinessMonikerCollection;
  mMailRecipient:TNxCustomBusinessObject;
begin
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('EmailAccount_ID','1000000101');
     mMailBO.SetFieldValueAsString('Subject',ASubject);
     mMailbo.SetFieldValueAsInteger('SentState',1);
     mMailBO.SetFieldValueAsInteger('BodySavedAs',1);
     mMailBO.SetFieldValueAsString('Body',ABody);
     mMailBO.SetFieldValueAsString('Firm_ID',AFirm_ID);
     mMailBO.SetFieldValueAsString('Division_ID',ADivision_ID);
     mMailBO.SetFieldValueAsString('BusOrder_ID',ABusOrder_ID);
     mMailBO.SetFieldValueAsString('ReplyTo',AReplyTo);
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
      if FileExists(AAtachement) then TNxEmailSent(mMailBO).AttachFile(AAtachement);

     end;
     mMailBO.Save;

     mMailBO.free;

  end;
end;

function GetDynSource (AOS : TNxCustomObjectSpace; AValue : string) : String;

const
  cSQL = 'SELECT DataSource FROM Reports WHERE ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [ AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

begin
end.