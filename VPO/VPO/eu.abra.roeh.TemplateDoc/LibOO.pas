uses 'eu.abra.roeh.TemplateDoc.Consts',
     'eu.abra.roeh.TemplateDoc.Common';


function ooSetProperty(aServer:Variant;PropName: string; PropValue: variant): variant;
var
  Struct: variant;
begin
  try
    Struct := aServer.Bridge_GetStruct('com.sun.star.beans.PropertyValue');
    Struct.Name := PropName;
    Struct.Value := PropValue;
  except
  end;
  Result := Struct;
end;

function ooLoadFile(aServer,aOODesk:Variant;mTemplateName: string; hidden: boolean = true) : variant;
var
  lParams : variant;
begin
  lParams    := VarArrayCreate([0, 4], varVariant);
  lParams[0] := ooSetProperty(aServer,'ReadOnly', false);
  lParams[1] := ooSetProperty(aServer,'Password', 'secret');
  lParams[2] := ooSetProperty(aServer,'Bookmarks', true);
  lParams[3] := ooSetProperty(aServer,'Hidden', false);
//  lParams[4] := ooSetProperty(aServer,'AsTemplate', true);

  Insert('file:///',mTemplateName,1);
  try
    Result:= aOODesk.LoadComponentFromURL(mTemplateName,'_blank',0,lParams);//'_blank'//'_default'
  except
    Result:= NIL;
  end;
end;

procedure ooSaveDocument(aServer,aDoc:Variant;aFileName: string;const aIndex : Integer);
var
  lParams : variant;
  mExt : String;
begin
  lParams:= VarArrayCreate([0, 0], varVariant);
  lParams[0] := ooSetProperty(aServer,'Overwrite', true);
  //aFileName:= StringReplace(aFileName,':','|',[rfReplaceAll]);
  if aIndex>0 then begin
    mExt := ExtractFileExt(aFileName);
    aFileName := Copy(aFileName,1,Length(aFileName)-Length(mExt))+IntToStr(aIndex)+mExt;
  end;
  if FileExists(aFileName) then
    DeleteFile(aFileName);
  aFileName:= StringReplace(aFileName,'\','/',[rfReplaceAll]);
  aDoc.StoreAsURL('file:///'+aFileName, lParams);
end;

procedure ooGetBookmarks(document : variant;aStr : TStringList);
var
  N : integer;
begin
  aStr.Clear;
  for N:= 0 to document.getBookmarks.getCount-1 do
    aStr.add(document.getBookmarks.getByIndex(N).getName);
end;

{procedure FillOOInTheTable(aBo:TNxCustomBusinessObject;const aItemsBookmark:String;aIniFile,aIniTemplates:TIniFile;aEditor:Variant);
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

 }
procedure OpenOfficeTmeplate(aSite : TSiteForm;aServer:Variant; const aPathTemplateini,aPathTemplate,aPathSaveFile:String);
var
  N,I : Integer;
  mBookName,S : string;
  mStr,mStrBookmars : TStringList;
  mIniFile,mIniTemplates: TIniFile;
  mOODesk,mOODoc,mBookmark : Variant;
  mBo:TNxCustomBusinessObject;
begin
   if FileExists(aPathTemplateini) then
     mIniFile := TIniFile.Create(aPathTemplateini);
   if FileExists(ExtractFilePath(aPathTemplateini) + cTemplateFile) then
     mIniTemplates := TIniFile.Create(ExtractFilePath(aPathTemplateini) + cTemplateFile);
   try
     try
       mOODesk:= aServer.CreateInstance('com.sun.star.frame.Desktop');
     except
       NxShowSimpleMessage('Nepovedlo se inicializovat dokument ',aSite);
       Exit;
     end;
     mStr := TStringList.Create;
     mStrBookmars  := TStringList.Create;
     mBo := aSite.BaseObjectSpace.CreateObject(GetClsIDCurrentObject(aSite));
     try
       aSite.List.GetSelectedId(mStr);
       for N := 0 to mStr.Count - 1 do begin
         mBo.Load(mStr.Strings[N],nil);
         mOODoc := ooLoadFile(aServer,mOODesk,aPathTemplate{,ExtractFileName(aPathTemplate)+IntToStr(N)+ExtractFileExt(aPathTemplate)});
         ooSaveDocument(aServer,mOODoc,aPathSaveFile,N);
         for i := 0 to mOODoc.getBookmarks.getCount - 1 do begin// bacha kolekce je od 1 do count
           try
             mBookName := mOODoc.getBookmarks.getByIndex(i).getName;
  { prace s tabulkou          if Pos(UpperCase(cIniItemsSection),UpperCase(mBookName)) = 1 then begin
                mOODoc.bookmarks(i).Select;//umistime do tabulky
               FillOOInTheTable(mBo,mBookName,mIniFile,mIniTemplates,aServer);
             end else begin}
               S := GetBookmarkValue(mBo,mIniFile,mBookName);//Dohledá v Ini výraz nebo se pokusí s BO načíst přímo
               if S = '' then
                 S := GetBookmarkValue(mBo,mIniTemplates,mBookName);//Dohledá v Templates.Ini výraz nebo se pokusí s BO načíst přímo
               if S <> '' then
                 mOODoc.getBookmarks.getByName(mBookName).getAnchor.setString(S);
             {end;}
           except
           end;
         end;
       end;
     finally
       mStr.Free;
       mStrBookmars.Free;
     end;
    mOODesk.terminate;
   finally
   if FileExists(aPathTemplateini) then
     mIniFile.Free;
   if FileExists(ExtractFilePath(aPathTemplateini) + cTemplateFile) then
     mIniTemplates.Free;
   end;
end;

begin
end.