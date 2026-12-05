uses '.fce';

procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
  mSentMail_ID:String;
  mOS: TNxCustomObjectSpace;
  mBody: String;
  mSC,mMail_ID: String;
  msite: TSiteForm;
  mXLink: TNxCustomBusinessObject;
begin
  mOS:=Self.ObjectSpace;
  if Self.GetFieldValueAsInteger('X_ComplaintType') = 2 then begin
    mSentMail_ID:=mOS.SQLSelectFirstAsString(
      'select id from userxlinks where sourceclsid = '+QuotedStr(Class_CRMActivity)+' '+
      'and destinationclsid = '+QuotedStr(Class_EmailSent)+' and source_id = '+
      QuotedStr(Self.OID)
    ,'');

    if NxIsEmptyOID(mSentMail_ID) then begin
      mSC := mOS.SQLSelectFirstAsString(
        'select sc.code || ' + QuotedStr(' ') + ' || sc.name from crmactivities ac ' +
        'join defrolldata drd on ac.id = drd.X_activity_id ' +
        'join storecards sc on drd.X_Storecard_ID = sc.id ' +
        'where drd.clsid = ' + QuotedStr('IFZ1DE0NGHG4TJYD0ERXD3OBG0') + ' ' +
        'and drd.X_Activity_ID = ' + QuotedStr(Self.OID),
        ''
      );

      mBody:=NxSearchReplace(cbody,'%CISLO_AKTIVITY%',Self.DisplayName,[srAll]);
      mBody:=NxSearchReplace(mBody,'%PREDMET_AKTIVITY%',Self.GetFieldValueAsString('subject'),[srAll]);
      //mBody:=NxSearchReplace(mBody,'%REKLAMACE_SKLADOVA_KARTA%',mSC,[srAll]);

      mMail_ID:=SendInternalMail(mOS,cRecipients,cCopies,'','Infrmace pro PRRC - Potenciální zdravotní riziko'+' ID:'+Self.OID,mBody,'',Self.GetFieldValueAsString('firm_ID'), Self.GetFieldValueAsString('division_ID'), Self.GetFieldValueAsString('busorder_ID'),'reklamace@ambg.cz');
      if not NxIsEmptyOID(mMail_ID) then begin
        mXLink:=mOS.CreateObject(Class_UserXLink);
        mXLink.New;
        mXLink.Prefill;
        mXLink.SetFieldValueAsString('SourceCLSID', Class_CRMActivity);
        mXLink.SetFieldValueAsString('Source_ID', Self.OID);
        mXLink.SetFieldValueAsString('DestinationCLSID', Class_EmailSent);
        mXLink.SetFieldValueAsString('Destination_ID', mMail_ID);
        mXLink.Save;
        mXLink.Free;

        NxShowSimpleMessage('E-mail odeslán.', msite);
      end;
    end
    else begin
      NxShowSimpleMessage('Email byl již odeslán.', msite);
    end;
  end;
end;

procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
  if AFieldCode = self.GetFieldCode('ActivityType_ID') then begin
    if ((AValue <> AOriginalValue) and (AValue.AsString = '1000000101')) then begin
      Self.SetFieldValueAsString('SolverRole_ID','2000000101');
      self.SetFieldValueAsString('Division_ID','1000000101');
    end;
  end;
end;

procedure Prefill_Hook(Self: TNxCustomBusinessObject);
begin
  self.SetFieldValueAsString('ResolvedBy_ID', NxGetActualUserID_1(Self));
end;


procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
  if self.GetFieldValueAsString('ActQueue_id') = '1000000101' then begin
    if self.GetFieldValueAsInteger('X_ComplaintType') < 1 then begin
      self.AddValidateError(self.GetFieldCode('X_ComplaintType'),
        'Pro řadu aktivit Reklamace je povinné vyplnit rizika.'
      );
      AResult:=False;
    end;
  end;
end;





begin
end.