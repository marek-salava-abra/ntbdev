//na tab detail
//3x soubor
//emaily z adresátů
procedure InitSite_Hook(Self: TSiteForm);

var
  mAct: TBasicAction;
  mAlist:TActionList;
  i:Integer;
begin
  mAlist:=self.GetMainActionList;
  mAct := Self.GetNewAction;
  mAct.Caption := 'Odešli KD';
  mAct.Category := 'tabDetail';
  mAct.OnExecute := @SendKD;
end;

Procedure SendKD(Sender:TComponent);
var
 mSite:TSiteForm;
 mList, mMailList:TStringList;
 i:integer;
 mBO, mPersonBO:TNxCustomBusinessObject;
 mFileName1, mFileName2, mFileName3:string;
 mIniDir1, mIniDir2, mIniDir3, mRootDir, mName, mBody, mEmStavbyVedouci:string;
 mOpenDlg:TOpenDialog;
 mOutlook, mItem: Variant;
begin
 mSite:=TComponent(Sender).BusRollSite;
 mBO:=TBusRollSiteForm(mSite).CurrentObject;
 if Assigned(mBO) then begin
   mName:=Trim(copy(mbo.GetFieldValueAsString('Name'),NxCharPos('-',mbo.GetFieldValueAsString('Name'))+1,100));
   mBody:='<body lang=CS link="#0563C1" vlink="#954F72" style=''word-wrap:break-word''><div class=WordSection1><p class=MsoNormal><b><u><span style=''color:#2F5597''>Akce: '+mName+'</span></u></b><b><u><span style=''color:#2F5597;mso-ligatures:none''><o:p></o:p></span></u></b></p><p class=MsoNormal><o:p>&nbsp;</o:p></p><p class=MsoNormal>Dobrý den,<o:p></o:p></p><p class=MsoNormal>přílohou zasíláme zápis z dnešního KD a leporelo.<o:p></o:p></p></body>';
   mEmStavbyvedouci:=mbo.GetFieldValueAsString('MasterSolverRole_ID.U_Email');
   if (mbo.GetFieldValueAsInteger('ProcessState')=0) and (mbo.GetFieldValueAsInteger('x_type')=0) then begin
     mRootDir:='\\HLSERVER\kamenictvi\';
     if mBO.GetFieldValueAsString('Division_ID.Code')='1' then mRootDir:='\\HLSERVER\disk_e\Stavby\';
     if mBO.GetFieldValueAsString('Division_ID.Code')='2' then mRootDir:='i:\Projekce\';
     mRootDir:=mRootDir+FormatDateTime('YYYY',mbo.GetFieldValueAsDateTime('Date$DATE'))+'\ CENOVÉ NABÍDKY, POPTÁVKY\';
     if (mbo.GetFieldValueAsInteger('x_type')=0) then begin
      mRootDir:=mRootDir+Copy(mBO.GetFieldValueAsString('Name'),9,100);
     end else begin
      if (mbo.GetFieldValueAsInteger('x_type')<4) then mRootDir:=mRootDir+Copy(mBO.GetFieldValueAsString('parent_id.Name'),9,100) else
         mRootDir:=mRootDir+Copy(mBO.GetFieldValueAsString('parent_id.parent_id.Name'),9,100);
     end;
   end else begin
     mRootDir:='\\HLSERVER\kamenictvi\';
     if mBO.GetFieldValueAsString('Division_ID.Code')='1' then mRootDir:='i:\Stavby\';
     if mBO.GetFieldValueAsString('Division_ID.Code')='2' then mRootDir:='i:\Projekce\';
     mRootDir:=mRootDir+FormatDateTime('YYYY',mbo.GetFieldValueAsDateTime('Date$DATE'))+'\';
     if (mbo.GetFieldValueAsInteger('x_type')=0) then begin
      mRootDir:=mRootDir+Copy(mBO.GetFieldValueAsString('Name'),9,100);
     end else begin
      if (mbo.GetFieldValueAsInteger('x_type')<4) then mRootDir:=mRootDir+Copy(mBO.GetFieldValueAsString('parent_id.Name'),9,100) else
         mRootDir:=mRootDir+Copy(mBO.GetFieldValueAsString('parent_id.parent_id.Name'),9,100);
     end;
   end;
   mIniDir1:=mRootDir+'\9-01 Zápis z jednání - investor';
   mIniDir2:=mRootDir+'\4-09 Leporelo';
   mIniDir3:=mRootDir;
   if NxMessageBox('Dotaz', 'Přejete si odeslat informace o kontrolním dni k zakázce '+mBO.DisplayName+'?', mdConfirm, mdbYesNo, 1, nil, False, mSite) = mrYes then begin
    mMailList:=TStringList.Create;
    mMailList.Delimiter:=Chr(59);
    mList:=TStringList.Create;
    mList.Delimiter:=Chr(59);
    mlist.DelimitedText:=mBO.GetFieldValueAsString('X_PesonsKD');
    for i:=0 to mList.count-1 do begin
      mPersonBO:=mBO.ObjectSpace.CreateObject(Class_Person);
      mPersonBO.load(mlist.Strings[i],nil);
      mMailList.add(Trim(mPersonBO.GetFieldValueAsString('Address_ID.Email')));
      mPersonBO.Free;
    end;
    mOpenDlg:=TOpenDialog.Create(sender);
    mOpenDlg.Title := 'Zápis 1';
    mOpenDlg.Filter := 'Soubory PDF (*.pdf)| *.pdf';
    if not(NxIsBlank(mIniDir1)) and DirectoryExists(mIniDir1) then mOpenDlg.InitialDir:=mIniDir1;
    if mOpenDlg.Execute then mfileName1:=mOpenDlg.FileName;
    mOpenDlg.free;
    mOpenDlg:=TOpenDialog.Create(sender);
    mOpenDlg.Title := 'Zápis 2';
    mOpenDlg.Filter := 'Soubory PDF (*.pdf)| *.pdf';
    if not(NxIsBlank(mIniDir2)) and DirectoryExists(mIniDir2) then mOpenDlg.InitialDir:=mIniDir2;
    if mOpenDlg.Execute then mfileName2:=mOpenDlg.FileName;
    mOpenDlg.free;
    mOpenDlg:=TOpenDialog.Create(sender);
    mOpenDlg.Title := 'Zápis 3';
    mOpenDlg.Filter := 'Soubory PDF (*.pdf)| *.pdf';
    if not(NxIsBlank(mIniDir3)) and DirectoryExists(mIniDir3) then mOpenDlg.InitialDir:=mIniDir3;
    if mOpenDlg.Execute then mfileName3:=mOpenDlg.FileName;
    mOpenDlg.free;
    mOutlook := CreateOleObject('Outlook.Application');
      if VarIsNull(mOutlook) then NxShowSimpleMessage('Chyba při získání instance Outlooku', mSite)
      else begin
        mItem := mOutlook.CreateItem(0);
        mItem.To := mMailList.DelimitedText;
        if NxIsValidEMail(mEmStavbyvedouci,false) then mItem.CC := mEmStavbyvedouci+';jtomek@zdenektomek.cz;ztomek@zdenektomek.cz' else
        mItem.CC := 'jtomek@zdenektomek.cz;ztomek@zdenektomek.cz';  //plus email stavbyvedoucí
        mItem.Subject := mName+' - Zápis z KD č. ';
        mItem.HTMLBody := mBody;
        if FileExists(mFileName1) then mItem.Attachments.Add(mFileName1);
        if FileExists(mFileName2) then mItem.Attachments.Add(mFileName2);
        if FileExists(mFileName3) then mItem.Attachments.Add(mFileName3);
        mItem.Display; //nebo  .Send pro odeslání
        //mItem.Send;
      end;
      mOutlook := Null;
   end;
 end;
end;

begin
end.