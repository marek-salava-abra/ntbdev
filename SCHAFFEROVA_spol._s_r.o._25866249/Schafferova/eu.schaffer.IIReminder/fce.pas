procedure SendInternalMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ABCC:String; ASubject:String;
        ABody:String; AAtachement:String; AFirm_ID:String; ADivision_ID:String; ABusOrder_ID:String; AReplyTo:string;
        aTo2,aTo3, aBusTransaction_ID, aDocumentID:string;var aType:Integer; ADocumentList: TStringList = nil);
Var
  mMailBO, mUserXLink:TNxCustomBusinessObject;
  mMRecipients:TNxCustomBusinessMonikerCollection;
  mMailRecipient:TNxCustomBusinessObject;
begin
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('EmailAccount_ID','2110000101');
     if (aBusTransaction_ID='1200000101') then mMailBO.SetFieldValueAsString('EmailAccount_ID','2100000101');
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
     {if not(aTo2='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',aTo2);
     mMailRecipient.SetFieldValueAsInteger('EmailType',0);
     end;
     if not(aTo3='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',aTo3);
     mMailRecipient.SetFieldValueAsInteger('EmailType',0);
     end;  }
     if not(AAtachement='') then begin
      if FileExists(AAtachement) then TNxEmailSent(mMailBO).AttachFile(AAtachement);

     end;




     mMailBO.Save;
     if not(NxIsEmptyOID(aDocumentID)) then begin
     mUserXLink := aOS.CreateObject(Class_UserXLink);
      try
        mUserXLink.New;
        mUserXLink.Prefill;
        if aType=1 then mUserXLink.SetFieldValueAsString('SourceCLSID', Class_IssuedInvoice);
        if aType=2 then mUserXLink.SetFieldValueAsString('SourceCLSID', Class_ServicedObject);
        if aType=3 then mUserXLink.SetFieldValueAsString('SourceCLSID', Class_BillOfDelivery);
        mUserXLink.SetFieldValueAsString('Source_ID', aDocumentID);
        mUserXLink.SetFieldValueAsString('DestinationCLSID', Class_EmailSent);
        mUserXLink.SetFieldValueAsString('Destination_ID', mMailBO.OID);
        mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
        mUserXLink.SetFieldValueAsString('Description',ASubject);
        mUserXLink.Save;
      finally
        mUserXLink.Free;
      end;
     end else
     begin
       CreateUserXLinksToEmailSent(AOS, ADocumentList, aType, mMailBO.OID, ASubject);
     end;
     mMailBO.free;

  end;
end;

function GetStartDate(AReportHelper:TNxQRScriptHelper):Extended;
begin
  if GlobParams.ParamExist('mStartDate') then
  Result:=GlobParams.ParamByName('mStartDate').AsDateTime else
  Result:=0;
end;

function GetEndDate(AReportHelper:TNxQRScriptHelper):Extended;
begin
  if GlobParams.ParamExist('mEndDate') then
  Result:=GlobParams.ParamByName('mEndDate').AsDateTime else
  Result:=0;
end;

function GetType(AReportHelper:TNxQRScriptHelper; mServicedObject_ID: string; mStartDate, mEndDate:extended):string;
var
 mSOBO:TNxCustomBusinessObject;
 mType:string;
begin
 Result:='';
 mType:='';
 if not(NxIsEmptyOID(mServicedObject_ID)) then begin
    mSOBO:=AReportHelper.ObjectSpace.CreateObject(Class_ServicedObject);
    mSOBO.Load(mServicedObject_ID,nil);
     if (mSOBO.GetFieldValueAsDateTime('NextContactDate1$DATE')>=mStartDate) and (mSOBO.GetFieldValueAsDateTime('NextContactDate1$DATE')<mEndDate) then begin
      mType:='BTK';
      if mSOBO.GetFieldValueAsInteger('X_BTKTYPE') in [1,2,9,11,12,13,14] then
       mType:='BTK s údržbou';
     end;
     if (mSOBO.GetFieldValueAsDateTime('NextContactDate2$DATE')>=mStartDate) and (mSOBO.GetFieldValueAsDateTime('NextContactDate2$DATE')<mEndDate) then begin
      mType:='Servisní údržba';
      if mSOBO.GetFieldValueAsInteger('X_BTKTYPE')=6 then mType:='Kalibrace';
     end;
     if (mSOBO.GetFieldValueAsDateTime('X_NextContactDate3$DATE')>=mStartDate) and (mSOBO.GetFieldValueAsDateTime('X_NextContactDate3$DATE')<mEndDate) then begin
      mType:='Elektrická revize';
     end;
    mSOBO.free;
    Result:=mType;
 end;
end;

procedure CreateUserXLinksToEmailSent(AOS: TNxCustomObjectSpace; ADocumentList: TStringList; AType: integer; AMail_ID, ASubject: string);
var
  mUserXLink: TNxCustomBusinessObject;
  i: integer;
begin
  for i:= 0 to ADocumentList.Count -1 do begin
    mUserXLink := aOS.CreateObject(Class_UserXLink);
    try
      mUserXLink.New;
      mUserXLink.Prefill;
      if aType=1 then mUserXLink.SetFieldValueAsString('SourceCLSID', Class_IssuedInvoice);
      if aType=2 then mUserXLink.SetFieldValueAsString('SourceCLSID', Class_ServicedObject);
      if aType=3 then mUserXLink.SetFieldValueAsString('SourceCLSID', Class_BillOfDelivery);
      mUserXLink.SetFieldValueAsString('Source_ID', ADocumentList[i]);
      mUserXLink.SetFieldValueAsString('DestinationCLSID', Class_EmailSent);
      mUserXLink.SetFieldValueAsString('Destination_ID', AMail_ID);
      mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
      mUserXLink.SetFieldValueAsString('Description',ASubject);
      mUserXLink.Save;
    finally
      mUserXLink.Free;
    end;
  end;
end;

function scrEmail(AOS : TNxCustomObjectSpace) : String;
const
  cSQL = 'SELECT ud.stringfieldvalue from userdata ud where ud.clsid=''54UQK50OEKGOJBINOV1U5OYSGK'' and ud.fieldcode=2000014 and ud.id=''1W10000101'' ';
var
  mList : TStringList;
  mEmail: string;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(cSQL, mList);
    Result:='';
    if mList.Count > 0 then
      mEmail:= (mList.Strings[0]);
      if NxIsValidEMail(mEmail,true) then Result:=mEmail;

  finally
    mList.Free;
  end;
end;

function scrText(var AOS : TNxCustomObjectSpace;var AValue:String) : String;
const
  cSQL = 'SELECT id from defrolldata  where clsid=''DCHDUXZ0S3RO1DVWDVB0PD51U0'' and code=''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(format(cSQL,[AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result:= (mList.Strings[0]);

  finally
    mList.Free;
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