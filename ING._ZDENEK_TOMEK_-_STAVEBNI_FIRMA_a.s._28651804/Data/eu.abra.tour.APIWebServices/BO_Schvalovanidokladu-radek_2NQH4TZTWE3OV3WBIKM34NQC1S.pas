uses 'eu.abra.tour.APIWebServices.Lib';

{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var mEmails : TStringList;
    mEmail, mOID : string;
    mBO : TNxCustomBusinessObject;
    mOrigConfirm : string;
    mStr : string;
    mContext, mContextStorage : TNxContext;
    mCLSID, mDocType : string;

begin
  Self.GetOriginalValue('CanceledBy_ID', mOrigConfirm);
  mDocType := NxEvalObjectExprAsString(Self,'Parent_ID.DocType' ) ;
  mCLSID := GetDocTypeCLSID(mDocType);

  if ((Self.GetFieldValueAsInteger('ConfirmationState') <>2)   and
      (not NxIsEmptyOID(self.GetFieldValueAsString('CanceledBy_ID'))) and
      (NxIsEmptyOID(mOrigConfirm)) and
      (mCLSID <> '')
     )
  then
  begin
    mContext :=  NxCreateNotLoggedcontext_1(Self);
    mContextStorage := NxCreateContext_1(Self);

    mContext.LogOn (GetStorageUserLogin (Self.ObjectSpace), GetStorageUserPass (Self.ObjectSpace));


    mBO := mContext.GetObjectSpace.CreateObject(mCLSID);

    mEmails := TStringList.Create();
    mStr := '';
    try
      mBO.Load(NxEvalObjectExprAsString(Self,'Parent_ID.Document_ID'),nil);
      case Self.GetFieldValueAsInteger('ConfirmationState') of
        1 : begin

               mStr := '<li>'+Format(cLngEmailReturnBody,[mBO.DisplayName,GetUserField(Self.ObjectSpace, 'LoginName')]);
               if Self.GetFieldValueAsString('Note') <> '' then
                 mStr := mStr + '<li>'+cLngEmailNoteBody+' : '+ cFXHTML.TExt2HTML(Self.GetFieldValueAsString('Note'));
            end;
        3 : begin
               mStr := '<li>'+Format(cLngEmailRejectBody,[mBO.DisplayName,GetUserField(Self.ObjectSpace, 'LoginName')]);
               if Self.GetFieldValueAsString('Note') <> '' then
                 mStr := mStr + '<li>'+cLngEmailNoteBody+' : '+ cFXHTML.TExt2HTML(Self.GetFieldValueAsString('Note'));
            end;
        4 : begin
               mStr := '<li>'+Format(cLngEmailChangedBody,[mBO.DisplayName,GetUserField(Self.ObjectSpace, 'LoginName')]);
               mStr := mStr + '<li>'+cLngEmailCheckBody;
            end;
      end;
      mEmail :='';
      if not NxIsEmptyOID(NxEvalObjectExprAsString(mBO,'CorrectedBy_ID')) then
      begin
        mEmail := NxEvalObjectExprAsString(mBO,'CorrectedBy_ID.@Address_ID.@Email');
        if mEmail <> '' then   mEmails.Add(mEmail);
      end;
      if mEmail <> NxEvalObjectExprAsString(mBO,'CreatedBy_ID.@Address_ID.@Email') then
      begin
        mEmail := NxEvalObjectExprAsString(mBO,'CreatedBy_ID.@Address_ID.@Email');
        if mEmail <> '' then   mEmails.Add(mEmail);
      end;
      if mEmails.Count = 0 then memails.Add(GetStorageWarnRecipient(Self.ObjectSpace));
      if mStr <> '' then
        EmailSentTemplate (mContext.GetObjectSpace, mEmails,nil,nil,
        cLngEmailCaption,
        Format(cLngEmailSubject,[mBO.DisplayName]),
        mStr,
        Format(cLngEmailFooter,[GetStorageWebURL (Self.ObjectSpace),'schvalovani.abra.eu']),'CancelMessage', true);
    finally
      mEmails.Free;
      mBO.Free;
      mContext.Free;
      mContextStorage.Free;
    end;
  end;
end;


begin
end.