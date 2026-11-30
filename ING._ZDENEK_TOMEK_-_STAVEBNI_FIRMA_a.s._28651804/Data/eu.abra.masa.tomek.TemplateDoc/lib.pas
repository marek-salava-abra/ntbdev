uses
   'eu.abra.masa.tomek.TemplateDoc.Consts',
  'eu.abra.masa.tomek.TemplateDoc.uLicence',
  'eu.abra.masa.tomek.TemplateDoc.Common',
  'eu.abra.masa.tomek.TemplateDoc.LibMsWord',
  'eu.abra.masa.tomek.TemplateDoc.LibOO';



function GetTemplateID(Self:TSiteForm):string;
const
 cSQL= 'select dr.ID from defrolldata dr inner join UserData UDU on udu.id =dr.id and udu.clsid = dr.clsid and udu.fieldcode = %d'+
    ' where dr.clsid = '''+Class_TemplatesDoc+''' and dr.name = ''%s'' and udu.stringfieldvalue =''%s''';


var
  mFieldCode : Integer;
begin
  mFieldCode := GetUserFieldCode(Self.BaseObjectSpace,Class_TemplatesDoc,'U_User_ID');

  Result := Trim(GetFirstSQLResult(Self.BaseObjectSpace,Format(cSQL,[mFieldCode,Self.GetSiteCLSID,NxGetActualUserID(Self.BaseObjectSpace)])));
// Ještě ověříme, není-li na agendu obecná definice pro všechny uživatele
  if NxIsEmptyOID(Result) then
    Result := Trim(GetFirstSQLResult(Self.BaseObjectSpace,Format(cSQL,[mFieldCode,Self.GetSiteCLSID,'0000000000'])));
end;

function GetTemplate(Self:TSiteForm;Const aID:string):string;
const
 cSQL= 'select udu.stringfieldvalue from defrolldata dr inner join UserData UDU on udu.id = dr.id and udu.clsid = dr.clsid and udu.fieldcode =%d' +
    ' where dr.clsid = '''+Class_TemplatesDoc+''' and dr.id = ''%s''';
 var
   S,S1 : string;
   N : integer;
begin
  S := UpperCase(Trim(GetFirstSQLResult(Self.BaseObjectSpace,Format(cSql,[GetUserFieldCode(Self.BaseObjectSpace,Class_TemplatesDoc,'U_PathTemplate'),aID]))));
  N := Pos(cAppPath,S);
  if N>0 then
    S := NxSearchReplace(S,cAppPath,ExtractFilePath(ParamStr(0)),[srAll]);
  Result := S;
end;


procedure actTempateDoc(Self:TBasicAction; aIndex:Integer);
var
  mPathSaveFile,mPathTemplate,mPathTemplateIni,mExt:string;
  mDlg: TFileOpenDialog;
  mDlgSave: TFileSaveDialog;
  mEditor : Variant;
  mEditorType : Integer; {-1 -  nedef, 0: MS word, 1: open office}
begin
  mEditorType := -1;
  if not TestLicence(Self.Site.SiteContext,true,mExt) then begin
    NxShowSimpleMessage(mExt,Self.Site);
    Exit;
  end;
  mPathTemplate := Trim(GetTemplate(Self.Site,GetTemplateID(Self.Site)));
  if mPathTemplate = '' then begin
    NxShowSimpleMessage('Není nalezena cesta k šabloně',Self.Site);
    Exit;
  end;
  mDlg:= TFileOpenDialog.Create(Self.Site);
  try
    mDlg.Name := 'TemplateDialog';
    mDlg.DefaultFolder := mPathTemplate;
    mDlg.Filter := 'Vzorový dokument|*.doc;*.docx;*.dot;*.dotx;*.odt;*.ott';
    mDlg.Options := [ofHideReadOnly, ofAllowMultiSelect, ofEnableSizing];
    mDlg.Title := 'Výběr souboru šablon...';
    if mDlg.Execute then
      mPathTemplate := mDlg.FileName;
    finally
    mDlg.Free;
  end;
  if not FileExists(mPathTemplate) then begin
    NxShowSimpleMessage('Nebyla vybrána žádná šablona',Self.Site);
    Exit;
  end;

   mPathTemplateini := ChangeFileExt(mPathTemplate,'.ini');
   if (not FileExists(mPathTemplateini)) and  (not FileExists(ExtractFilePath(mPathTemplateini) + cTemplateFile)) then
     NxShowSimpleMessage('Není ini soubor: ' + mPathTemplateini,Self.Site);
  mExt := UpperCase(ExtractFileExt(mPathTemplate));
  if Copy(mExt,1,1) = '.' then
     Delete(mExt,1,1);
  if mExt<>'ODT' then begin
    try
      mEditor:= CreateOleObject('Word.Application');
      mEditorType := 0;
    except
      mEditor:= nil;
    end;
  end;
  if mEditorType<0 then begin
    try
      mEditor:= CreateOleObject('com.sun.star.ServiceManager');
      mEditorType := 1;
    except
      mEditor:= nil;
    end;
  end;
  if mEditorType>=0 then begin
    if (mEditorType <> 0) and (aIndex >0) then begin
      NxShowSimpleMessage('Tato volba je implementována jen zatím jen pro MS Word.',Self.Site);
      Exit;
    end;
    mDlgSave:= TFileSaveDialog.Create(Self.Site);
    try
      mDlgSave.Name := 'TemplateDialog';
//      mDlgSave.DefaultFolder := mPathTemplate;
      case mEditorType of
        0:begin
           mDlgSave.Filter := 'Vyplněný okument MS Word|*.doc;*.docx';
           mDlgSave.FileName := ExtractFileName(mPathTemplate);
          end;
        1:begin
           mDlgSave.Filter := 'Vyplněný dokument OpenOffice|*.odt';
           if mExt='ODT' then
             mDlgSave.FileName := ExtractFileName(mPathTemplate)
           else mDlgSave.FileName := Copy(ExtractFileName(mPathTemplate),1,Length(ExtractFileName(mPathTemplate))-Length(ExtractFileExt(mPathTemplate))+1)+'odt';
         end;
      end;
      if aIndex = 0 then begin
        mDlgSave.Options := [ofHideReadOnly, ofAllowMultiSelect, ofEnableSizing];
        mDlgSave.Title := 'Cílový dokument...';
        if mDlgSave.Execute then begin
          mPathSaveFile := mDlgSave.FileName;
          if UpperCase(mPathTemplate) = UpperCase(mPathSaveFile) then begin
             NxMessageBox(Application.Title, 'Není povoleno cílovým souborem přepsat původní šablonu!', mdError, mdbOk, mbOk, nil, False, TSiteForm(Self.Site));
             Exit;
          end;
          case mEditorType of
            0:WordTmeplate(Self.Site,mEditor,mPathTemplateini,mPathTemplate,mPathSaveFile);
            1:OpenOfficeTmeplate(Self.Site,mEditor,mPathTemplateini,mPathTemplate,mPathSaveFile);
          end;
        end;
      end else begin
       WordTmeplateToEmail(Self.Site,mEditor,mPathTemplateini,mPathTemplate);
      end;
    finally
      mEditor.Quit;
      mDlgSave.Free;
    end;
  end else NxMessageBox(Application.Title, 'Na PC Není pravděpodobně instalovaný MS Word nebo OpenOffice- bohužel nemohu pokračovat. ', mdError, mdbOk, mbOk, nil, False, TSiteForm(Self.Site));
end;

begin
end.