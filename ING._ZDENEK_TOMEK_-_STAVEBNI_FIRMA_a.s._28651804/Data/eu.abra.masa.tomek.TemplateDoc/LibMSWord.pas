uses 'eu.abra.masa.tomek.TemplateDoc.Consts',
     'eu.abra.masa.tomek.TemplateDoc.Common',
     'eu.abra.masa.tomek.TemplateDoc.Form';

procedure WordSaveDocument(aDoc:Variant;aFileName: string;const aIndex : Integer);
var
  mExt : String;
begin
  if aIndex>0 then begin
    mExt := ExtractFileExt(aFileName);
    aFileName := Copy(aFileName,1,Length(aFileName)-Length(mExt))+IntToStr(aIndex)+mExt;
  end;
  if FileExists(aFileName) then
    DeleteFile(aFileName);
  aDoc.SaveAs(aFileName);
end;

procedure FillInTheTable(aBo:TNxCustomBusinessObject;const aItemsBookmark:String;aIniFile,aIniTemplates:TIniFile;aEditor:Variant);
const
  wdCell =12;
var
  mStr : TStringList;
  N,M,mTable : Integer;
  mIni : TIniFile;
  mRows : TNxCustomBusinessMonikerCollection;
  mRow : TNxCustomBusinessObject;
  S : String;
  mPosIndex : Integer;
begin
  if Assigned(aIniFile) and (aIniFile.SectionExists(aItemsBookmark)) then
    mIni := aIniFile;
  if (not Assigned(mIni)) and Assigned(aIniTemplates) and (aIniTemplates.SectionExists(aItemsBookmark)) then
    mIni := aIniTemplates;
  if Assigned(mIni) then begin // mame ini file, kde jsou polozky
    mStr := TStringList.Create;
    try
      mIni.ReadSectionValues(aItemsBookmark,mStr);
      if mStr.Count>0 then
        mRows := aBo.GetLoadedCollectionMonikerForFieldCode(aBo.GetFieldCode(mIni.ReadString(aItemsBookmark,cRowsIniField,'')));
        mPosIndex := 0;
        N := 0;
        for N := 0 to mRows.Count - 1 do
          if FoundNextRow(mRows,mPosIndex,mRow) then begin
            mPosIndex := mRow.GetFieldValueAsInteger('PosIndex');
            for M := 0 to mStr.Count - 1 do begin
               if Pos(UpperCase(cRowsIniField),UpperCase(mStr.Strings[M])) = 1 then // pole s definic9 kolekce
                 Continue;
               S:=Trim(Copy(mStr.Strings[M],Pos('=',mStr.Strings[M])+1,Length(mStr.Strings[M])));
               S:= NxEvalObjectExprAsString(mRow,S);
               aEditor.Selection.TypeText(S);
               if not ((M=(mStr.Count-1)) and (N=(mRows.Count-1))) then // na poslední buňce nebudeme přidávat prázdný řádek
                 aEditor.Selection.MoveRight(wdCell);
            end;
        end;
    finally
      mStr.Free;
    end;
  end;
end;

procedure WordTmeplate(aSite : TSiteForm;aEditor:Variant; const aPathTemplateini,aPathTemplate,aPathSaveFile:String);
var
  N,i : Integer;
  mBookName,S : string;
  mStr : TStringList;
  mIniFile,mIniTemplates: TIniFile;
  mWordDoc : Variant;
  mBo:TNxCustomBusinessObject;
begin
   if FileExists(aPathTemplateini) then
     mIniFile := TIniFile.Create(aPathTemplateini);
   if FileExists(ExtractFilePath(aPathTemplateini) + cTemplateFile) then
     mIniTemplates := TIniFile.Create(ExtractFilePath(aPathTemplateini) + cTemplateFile);
   try
     aEditor.Visible := True;
     mStr := TStringList.Create;
     mBo := aSite.BaseObjectSpace.CreateObject(GetClsIDCurrentObject(aSite));
     try
       aSite.List.GetSelectedId(mStr);
       for N := 0 to mStr.Count - 1 do begin
         mBo.Load(mStr.Strings[N],nil);
         mWordDoc := aEditor.Documents.Add(aPathTemplate);
         for i := 1 to mWordDoc.bookmarks.count do begin// bacha kolekce je od 1 do count
          try
           mBookName := mWordDoc.bookmarks(i).Name;
           if Pos(UpperCase(cIniItemsSection),UpperCase(mBookName)) = 1 then begin
              mWordDoc.bookmarks(i).Select;//umistime do tabulky
             FillInTheTable(mBo,mBookName,mIniFile,mIniTemplates,aEditor);
           end else begin
             S := GetBookmarkValue(mBo,mIniFile,mBookName);//Dohledá v Ini výraz nebo se pokusí s BO načíst přímo
             if S = '' then
               S := GetBookmarkValue(mBo,mIniTemplates,mBookName);//Dohledá v Templates.Ini výraz nebo se pokusí s BO načíst přímo
             if S <> '' then
               mWordDoc.Bookmarks(mBookName).Range.Text := S;
           end;
          except end;// Bohužel neumím ošteřit některá umístění bookmarků např. v záhlaví, ve vyplň poli...
         end;
         WordSaveDocument(mWordDoc,aPathSaveFile,N);
         mWordDoc.Save;
       end;
     finally
       mStr.Free;
     end;
     aEditor.Activate;
     aEditor.WindowState := wsMaximized;
   finally
   if FileExists(aPathTemplateini) then
     mIniFile.Free;
   if FileExists(ExtractFilePath(aPathTemplateini) + cTemplateFile) then
     mIniTemplates.Free;
   end;
end;

procedure WordTmeplateToEmail(aSite : TSiteForm;aEditor:Variant; const aPathTemplateini,aPathTemplate:String);
var
  N,i : Integer;
  mBookName,mMailAccountID,mPssword,mSubject,mBody,mFilePath, S : string;
  mStr,mStrEmails,mStrOut,mStrNoEmail : TStringList;
  mIniFile,mIniTemplates: TIniFile;
  mWordDoc : Variant;
  mBo:TNxCustomBusinessObject;
  mConcept : Boolean;
  mOS : TNxCustomObjectSpace;
begin
   if FileExists(aPathTemplateini) then
     mIniFile := TIniFile.Create(aPathTemplateini);
   if FileExists(ExtractFilePath(aPathTemplateini) + cTemplateFile) then
     mIniTemplates := TIniFile.Create(ExtractFilePath(aPathTemplateini) + cTemplateFile);
   SendTemplateEmail(aSite,mMailAccountID,mPssword,mSubject,mBody,mConcept);
   try
     mOs := aSite.BaseObjectSpace;
     aEditor.Visible := True;
     mStr := TStringList.Create;
     mStrOut := TStringList.Create;
     mStrNoEmail := TStringList.Create;
     mStrEmails := TStringList.Create;
     mBo := mOS.CreateObject(GetClsIDCurrentObject(aSite));
     try
       aSite.List.GetSelectedId(mStr);
       for N := 0 to mStr.Count - 1 do begin
         mBo.Load(mStr.Strings[N],nil);
         mStrEmails.Clear;
         if mBo.CLSID = Class_Firm then
           GetEmailsAdddresses(mOS,mBo.OID,mStrEmails)
         else GetEmailsAdddresses(mOS,mBo.GetFieldValueAsString('Firm_ID'),mStrEmails);
         if mStrEmails.Count = 0 then begin
           if mBo.CLSID = Class_Firm then
             mStrNoEmail.Add(mBo.OID)
           else mStrNoEmail.Add(mBo.GetFieldValueAsString('Firm_ID'));
           Continue;
         end;
         if aSite is TBusRollSiteForm then
           mFilePath :=  NxGetTempDir + GetFileName(mBo.GetFieldValueAsString('Code'),'docx')
         else mFilePath :=  NxGetTempDir + GetFileName(mBo.DisplayName,'docx');
         DeleteFile(mFilePath);
         mWordDoc := aEditor.Documents.Add(aPathTemplate);
         for i := 1 to mWordDoc.bookmarks.count do begin// bacha kolekce je od 1 do count
          try
           mBookName := mWordDoc.bookmarks(i).Name;
           if Pos(UpperCase(cIniItemsSection),UpperCase(mBookName)) = 1 then begin
              mWordDoc.bookmarks(i).Select;//umistime do tabulky
             FillInTheTable(mBo,mBookName,mIniFile,mIniTemplates,aEditor);
           end else begin
             S := GetBookmarkValue(mBo,mIniFile,mBookName);//Dohledá v Ini výraz nebo se pokusí s BO načíst přímo
             if S = '' then
               S := GetBookmarkValue(mBo,mIniTemplates,mBookName);//Dohledá v Templates.Ini výraz nebo se pokusí s BO načíst přímo
             if S <> '' then
               mWordDoc.Bookmarks(mBookName).Range.Text := S;
           end;
          except end;// Bohužel neumím ošteřit některá umístění bookmarků např. v záhlaví, ve vyplň poli...
         end;
          if mPssword<>'' then
            mWordDoc.Protect(2,true,mPssword,false,false);
          try
           WordSaveDocument(mWordDoc,mFilePath,0);
           mWordDoc.Save;
           mWordDoc.Close;
           mStrOut.Add(SendEmail(mOS,NxIIfInt(mConcept,0,1),
               mMailAccountID,
               NxIIfStr(mBo.CLSID = Class_Firm,mBo.OID,mBo.GetFieldValueAsString('Firm_ID')),
               mSubject,mBody,mFilePath,mStrEmails));
         finally
           DeleteFile(mFilePath);
         end;
       end;
       if mStrOut.Count = 0 then
         NxShowSimpleMessage('Nebyl vytvořen žádný E-mail',aSite)
       else  ShowAgenda(Site_EmailsSent,mStrOut,aSite.SiteContext);
       if mStrNoEmail.Count>0 then
         GetFilteredRoll(Roll_Firms,mStrNoEmail,'',aSite);
     finally
       mStr.Free;
       mStrEmails.Free;
       mBo.Free;
       mStrOut.Free;
       mStrNoEmail.Free;
     end;
     aEditor.Activate;
     aEditor.WindowState := wsMaximized;
   finally
   if FileExists(aPathTemplateini) then
     mIniFile.Free;
   if FileExists(ExtractFilePath(aPathTemplateini) + cTemplateFile) then
     mIniTemplates.Free;
   end;
end;

begin
end.