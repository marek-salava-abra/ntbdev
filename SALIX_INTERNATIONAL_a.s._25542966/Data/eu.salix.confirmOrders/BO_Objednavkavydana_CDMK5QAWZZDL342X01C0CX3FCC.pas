{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mList:TStringList;
 mFileName,mBody, mSubject, mTO:string;
begin
  if (self.GetFieldValueAsDateTime('DocDate$Date')>44742) and not(self.GetFieldValueAsString('Firm_ID')='6V50000101') and not(self.GetFieldValueAsBoolean('X_Sent')) and not(self.GetFieldValueAsBoolean('X_Approved')) and (self.GetFieldValueAsString('DocQueue_ID')='6100000101') and (self.GetFieldValueAsFloat('LocalAmount')>10000)  then begin

      mList:=TStringList.Create;
      mlist.Add(self.OID);
      msubject:=' Nákupní objednávka '+self.DisplayName+ ' za ' + FloatToStr(self.GetFieldValueAsFloat('localamountWithoutVAT'))+' korun vyžaduje schválení';
      mBody:=self.GetMonikerForFieldCode(self.GetFieldCode('Createdby_ID')).BusinessObject.GetFieldValueAsString('LoginName') + ' založil objednávku '+self.DisplayName+chr(13)+chr(10)+chr(13)+chr(10)+
           'Prosím odpovězte na tento email pro automatické potvrzení. '+chr(13)+chr(10)+chr(13)+chr(10)+
           'Pro potvrzení napište Potvrzeno '
           +chr(13)+chr(10)+chr(13)+chr(10)+''
           +'Pro zamítnutí napište Zamítnuto '+chr(13)+chr(10)+chr(13)+chr(10)+'GxID:'+self.OID;
      mFileName:=NxSearchReplace(self.DisplayName,'/','-',[srAll]);
      CFxReportManager.PrintByIDs(NxCreateContext_1(self), mList, GetDynSource(self.ObjectSpace,'BI80000101'), 'BI80000101', rtoFile, pekPDF, NxGetTempDir, mFileName + '.pdf');
      SendInternalMail(self.ObjectSpace, 'objednavkyabra@salixtesneni.cz','','',
                         mSubject,mBody,
                         NxGetTempDir+'\'+ mFileName + '.pdf',self.GetFieldValueAsString('Firm_ID'),
                         '2000000101',
                         '');
      if FileExists(NxGetTempDir+'\'+mfilename+'.pdf') then self.ObjectSpace.SQLExecute('Update issuedorders set X_Sent=''A'' where ID='+QuotedStr(Self.OID));
      DeleteFile(NxGetTempDir+'\'+ mFileName + '.pdf');
      mlist.Free;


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


procedure SendInternalMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ABCC:String; ASubject:String; ABody:String; AAtachement:String; AFirm_ID:String; ADivision_ID:String; ABusTransaction_ID:String);
Var
  mMailBO:TNxCustomBusinessObject;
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
     mMailBO.SetFieldValueAsString('Body',ABody);
     mMailBO.SetFieldValueAsString('Firm_ID',AFirm_ID);
     mMailBO.SetFieldValueAsString('Division_ID',ADivision_ID);
     mMailBO.SetFieldValueAsString('BusTransaction_ID',ABusTransaction_ID);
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

begin
end.