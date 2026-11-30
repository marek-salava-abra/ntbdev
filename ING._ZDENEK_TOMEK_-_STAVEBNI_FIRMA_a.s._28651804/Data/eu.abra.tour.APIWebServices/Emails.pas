uses         'eu.abra.tour.APIWebServices.Lib';



function GetSQLForWarnEmail (OS:TNxCustomObjectSpace) :string;
var mBOModul : TNxCustomBusinessObject;
    mSQL, mWarnRecipient : string;
    i : integer;
    mList : TStringList;
    mFirst : boolean;
begin
  mList := TStringList.Create();
  result := '';
  mFirst := true;
  mBOModul := OS.CreateObject(Class_WebServiceModuleBusinessObject);
  try
    mWarnRecipient := GetStorageWarnRecipient(OS);
    mSQL := 'select  Document_ID, UserEmail, TypeName, URLPAth, FirstText, SeccondText, Amount, CurrSymbol from (';
    OS.SQLSelect('select id from defrolldata where clsid = '+ QuotedStr(Class_WebServiceModuleBusinessObject)+
                 ' and  X_FieldForObject = ''A'' and hidden =''N'' order by X_FieldListPosIndex ', mList);

    for i := 0 to mList.Count - 1 do
    begin
      mBOModul.Load(mList[i],nil);
      if mBOModul.GetFieldValueAsString('X_ModulWarnEmailSQL') <> '' then
      begin
        if not mFirst then
          mSQL := mSQL + ' union all '
        else
          mFirst := false;
        mSQL := mSQL + mBOModul.GetFieldValueAsString('X_ModulWarnEmailSQL');
      end;
    end;

    mSQL := mSQL + ') x order by x.UserEmail, x.URLPath, x.FirstText, x.Amount  ';
    mSQL := ReplaceStr(mSQL,'$warnemail$',mWarnRecipient);
    result := mSQL;
  finally
    mList.Free;
    mBOModul.Free;
  end;
end;



// procedura, ktera zjisti co ma kdo ke schvaleni a seradi to dle data založení a pošle do emailu uživateli
procedure EmailWarning (OS: TNxCustomObjectSpace;
  var Success: Boolean; var LogInfoStr: String);
var mOldEmail, mText,mOldURLPath : string;
    mData : TMemoryDataset;
    mEmailList : TStringList;
    mBO : TNxCustomBusinessObject;
    mSQL, mWarnRecipient, mOldDocumentType, mLine : string;
begin

  Try
    try
      mEmailList := TStringList.Create();
      mData := TMemoryDataset.Create(nil);
      Success := True;
      LogInfoStr := '';
      mOldEmail := '';

      mSQL := GetSQLForWarnEmail(OS);

      OS.SQLSelect2 (mSQL, mData);
      if not mData.Eof then
      begin
        mData.First;
        while not mData.Eof do
        begin
          if mOldEmail <> mData.FieldByName('UserEmail').AsString then
          begin
            if mOldEmail <> '' then
            begin

              mText :=  mText + NxSearchReplace(cLngButton,'$urlbutton$', GetStorageWebURL(OS)+'/'+trim(mOldURLPath)+'/default/list?&checkall=1',[srAll] );

              mEmailList.Clear;
              mEmaillist.Add(mOldEmail);
              EmailSentTemplate (OS,mEmaillist,nil,nil,
                         cLngEmailCaption,
                         cLngReportHeader,
                         mText,
                         '','EmailWarning',false)

            end;
            mOldEmail := mData.FieldByName('UserEmail').AsString ;
            mText := '';
            mOldDocumentType := '';
          end;


          if Assigned(mBO) then mBO.Free;
          if not (mOldDocumentType  =  mData.FieldByName('TypeName').AsString) then
          begin
            if not (mOldDocumentType = '') then
            begin
              mText :=  mText + NxSearchReplace(cLngButton,'$urlbutton$', GetStorageWebURL(OS)+'/'+trim(mOldURLPath)+'/default/list?&checkall=1',[srAll] );
            end;
            mOldDocumentType   :=mData.FieldByName('TypeName').AsString;
            mOldURLPath :=   mData.FieldByName('URLPath').AsString;
            mText  := mTExt + NxSearchReplace( cLngReportCaption,'$documenttype$', mOldDocumentType ,[srAll]);
          end;

          mLine := NxSearchReplace(cLngReportBody,'$docdescription$',  mData.FieldByName('FirstText').AsString +
                        NxIif( mData.FieldByName('SeccondText').AsString <> '',', '+ mData.FieldByName('SeccondText').AsString,''),[srall]);
          if mData.FieldByName('CurrSymbol').AsString <> '' then
            mLine := NxSearchReplace(mLine,'$docamount$', FormatFloat('0.00,',mData.FieldByName('Amount').AsFloat ) + ' ' +mData.FieldByName('CurrSymbol').AsString,[srall])
          else
            mLine := NxSearchReplace(mLine,'$docamount$','',[srall]);

          mLine := NxSearchReplace(mLine,'$urldocument$', GetStorageWebURL(OS)+'/'+trim(mOldURLPath) + '/default/form/'+MData.FieldByName('Document_ID').AsString,[srAll]);

          mText := mText + mLine;
          mData.Next;
        end;
        mText :=  mText + NxSearchReplace(cLngButton,'$urlbutton$', GetStorageWebURL(OS)+'/'+trim(mOldURLPath)+'/default/list?&checkall=1',[srAll] );
        mEmailList.Clear;
        mEmaillist.Add(mOldEmail);
        EmailSentTemplate (OS,mEmaillist,nil,nil,
                         cLngEmailCaption,
                         cLngReportHeader,
                         mText,
                         '','EmailWarning',false)

      end;
    except
      Success :=false;
      LogInfoStr :=  LogInfoStr + ExceptionMessage + #13#10;
      LogInfoStr :=  LogInfoStr + 'Poslední Email '+mOldEmail  + #13#10;
    end;
  finally
    if assigned(mBO) then mBO.FRee;
    mEmailList.Free;
    if mData.Active then
      LogInfoStr :=  LogInfoStr + 'Záznam '+ inttostr(mData.Recno) + '/' + inttostr(mData.RecordCount)  + #13#10;
    mData.Free;
    mData := nil;
  end;

end;
 //AbraCaption - titulek emailu - název modulu
 //AbraTitle - titulek
 //AbraBody - body
 //AbraFooter - patička


procedure EmailFomCRMMessages (OS: TNxCustomObjectSpace;
  var Success: Boolean; var LogInfoStr: String);
var mList, mEmails : TStringList;
    mContext : TNxContext;
    mBOAct, mBODoc : TNxCustomBusinessObject;
    mSQL, mEmail, mUrl : string;
    i : integer;
begin
  LogInfoStr := '';
  Success := True;
  mList := TStringList.Create();
  mEmails := TStringList.Create();
  mContext :=  NxCreateNotLoggedcontext(OS);

   try
    mContext.LogOn (GetStorageUserLogin(OS), GetStorageUserPass(OS));
    mBOAct := mContext.GetObjectSpace.CreateObject(Class_CRMActivity);
    mContext.GetObjectSpace.SQLSelect(cSQLEmailForCRMMessage, mList);
    if  mList.Count > 0 then
    for i := 0 to mList.Count - 1 do
    begin
      try
      try
        mEmails.Clear;
        mBOAct.Load(mList[i], nil);
        LogInfoStr := LogInfoStr + #13#10 + ' -- '+ mBOAct.DisplayName + ' -------------------------------------' ;
        // zjisteni jaky je to doklad
        if mBOAct.GEtFieldValueAsString('X_SourceObject') <> '' then
        begin
          mBODoc := mContext.GetObjectSpace.CreateObject(mBOAct.GEtFieldValueAsString('X_SourceObject'));
          mURL := GetStorageWebURL(OS)+'/'+ mBODoc.ClassName + '/default/view/'+mBOAct.GEtFieldValueAsString('X_Source');
          LogInfoStr :=  LogInfoStr + #13#10 + mURL ;
          mBODoc.load(mBOAct.GEtFieldValueAsString('X_Source') ,nil);

          if CFXNxRuntime.NXGetDatabaseCode = 'MSSQL' then
            mBOAct.ObjectSpace.SQLSElect(Format(cSQLRecipientsComment_MS,[mBOAct.GetFieldValueAsString('SolverRole_ID')]), mEmails)
          else
            mBOAct.ObjectSpace.SQLSElect(Format(cSQLRecipientsComment,[mBOAct.GetFieldValueAsString('SolverRole_ID')]), mEmails);

          if mEmails.Count = 0 then
          begin
            mEmail := NxEvalObjectExprAsString(mBOAct,'SolverUser_ID.@Address_ID.@Email');
           if mEmail <> '' then   mEmails.Add(mEmail);
           end;

          if mEmails.Count = 0 then
          begin
            mEmail := '';
            if not NxIsEmptyOID(NxEvalObjectExprAsString(mBODoc,'CorrectedBy_ID')) then
            begin
              mEmail := NxEvalObjectExprAsString(mBODoc,'CorrectedBy_ID.@Address_ID.@Email');
              if mEmail <> '' then   mEmails.Add(mEmail);
            end;
            if mEmail <> NxEvalObjectExprAsString(mBODoc,'CreatedBy_ID.@Address_ID.@Email') then
            begin
              mEmail := NxEvalObjectExprAsString(mBODoc,'CreatedBy_ID.@Address_ID.@Email');
              if mEmail <> '' then   mEmails.Add(mEmail);
            end;
          end;
          if mEmails.Count = 0 then mEmails.Add(GetStorageWarnRecipient(OS));

          LogInfoStr := LogInfoStr + #13#10 + mEmails.Text ;

          EmailSentTemplate (mContext.GetObjectSpace, mEmails,nil,nil,
             mBOAct.GetFieldValueAsString('Subject'),
             'Komentář k dokladu ' + mBODoc.DisplayName + ' od '+mBOAct.GEtFieldValueAsString('CreatedBy_ID.Name'),
             Format( cLngRelationMessageHeader,[mURL,mBODoc.DisplayName]) +
             ' od '+mBOAct.GEtFieldValueAsString('CreatedBy_ID.Name') +
             mBOAct.GetFieldValueAsString('Description'),
             Format(cLngEmailCRMFooter,[mURL,GetStorageWebURL(OS)]),'MessagesMail', false);

          LogInfoStr := LogInfoStr + #13#10 + 'Send' ;
//          mBOAct.SetFieldValueAsBoolean('X_ForMessage', false);
//          mBOAct.Save;
          OS.SQLExecute('update crmactivities set  X_ForMessage = '+ QuotedStr('N') +' where  ID = '+ QuotedStr(mBOAct.OID) );
        end;
      finally
        mBODoc.Free;
      end;
      except
        LogInfoStr := LogInfoStr + #13#10 + 'Error  = ' + ExceptionMessage + ' ' + ExceptionClassName;
        Success := false;
      end;

    end;
  finally
    mList.Free;
    mBOAct.Free;
    mContext.Free;
    mEmails.Free;
  end;
end;




{
poslání objednávek v PDF po schválení , odděleno od skutečného procesu schválení kvůli pomalosti reakce ABRA, zdržovalo to odpověd ABRA web služby
}
procedure SendIOPDFS (OS: TNxCustomObjectSpace;
  var Success: Boolean; var LogInfoStr: String);
var mEmails, mDocuments, mList : TStringList;
    mEmail, mOID , mEmailSmlouva: string;
    mBO, mBOConf : TNxCustomBusinessObject;
    mConfState : integer;
    mContext : TNxContext;
    i : integer;
begin
  Success := false;
  LogInfoStr := '';
  mList := TStringList.create();
  try
  OS.SQLSelect('select id from docconfirmations where x_forMessage = ''A''',mList);
  for i := 0 to mList.Count  - 1 do
  begin
    mBOConf:= OS.CreateObject(Class_DocConfirmation);
    mBOCOnf.Load(mList[i],nil);
    mBO := OS.CreateObject(class_IssuedOrder);
    mEmails := TStringList.Create();
    mDocuments := tStringList.Create();
    mContext := NxcreateContext(OS);
    try

      if  (mBOConf.GetFieldValueAsString('DocType')= 'IO') then
      begin
        mBO.Load(mBOConf.GetFieldValueAsString('Document_ID'),nil);

        if mContext.GetCompanyCache.OrgIdentNumber = '45247650' then
        begin
          if mBO.GetFieldValueAsFloat('LocalAmount')  >= 50000 then
            mEmails.Add('brabcova@lesy-praha.cz');


          OS.SQLselect('select a.id from documents a join relations rel on rel.rightside_id = a.id   '+
                     ' where rel.rel_def = 632 and a.docqueue_id = '+ QuotedStr('1Z10000101')+ ' and rel.leftside_id = ' + QuotedStr(mBO.OID ),mDocuments );

          mEmail := NxEvalObjectExprAsStringDef(mBOConf,'Document_ID.@X_EmailDodavatele','');
          if mEmail <> '' then   mEmails.Add(mEmail);


        end;


        if not mBO.GetFieldValueAsBoolean ('Firm_ID.Hidden') then
        begin
          mOID := SavePDF(mBO);
          mDocuments.Add(mOID);
        end;



      end;

      mEmail :='';
      if not NxIsEmptyOID(NxEvalObjectExprAsString(mBOConf,'Document_ID.@CorrectedBy_ID')) then
      begin
        mEmail := NxEvalObjectExprAsString(mBOConf,'Document_ID.@CorrectedBy_ID.@Address_ID.@Email');
        if mEmail <> '' then   mEmails.Add(mEmail);
      end;
      if mEmail <> NxEvalObjectExprAsString(mBOConf,'Document_ID.@CreatedBy_ID.@Address_ID.@Email') then
      begin
        mEmail := NxEvalObjectExprAsString(mBOConf,'Document_ID.@CreatedBy_ID.@Address_ID.@Email');
        if mEmail <> '' then   mEmails.Add(mEmail);
      end;

      mEmail := '';
      mEmail := NxEvalObjectExprAsStringDef(mBOConf,'Document_ID.@X_OdpovednaOsoba_ID.@Address_ID.@Email','' );

      if mEmail <> '' then
        if  NxAt(mEmail, mEmails.Text)  < 1 then
          mEmails.Add(mEmail);

      if mEmails.Count = 0 then memails.Add(GetStorageWarnRecipient(OS));

      EmailSentTemplate (OS, mEmails,nil,mDocuments,
         Format(cLngEmailConfirmSubject,[NxEvalObjectExprAsString(mBOConf,'Document_ID.DisplayName')]),
         Format(cLngEmailConfirmSubject,[NxEvalObjectExprAsString(mBOConf,'Document_ID.DisplayName')]),
         cLngEmailConfirmBody,
         '','EmailApproved', false);

      mBOConf.SetFieldValueAsBoolean('X_ForMessage', false);
      mBOConf.Save;
    finally
      mEmails.Free;
      mDocuments.Free;
      mBO.Free;
      mBOConf.Free;
    end;
  end;
  finally
    mList.Free;
  end;
  Success := true;

end;

begin
end.