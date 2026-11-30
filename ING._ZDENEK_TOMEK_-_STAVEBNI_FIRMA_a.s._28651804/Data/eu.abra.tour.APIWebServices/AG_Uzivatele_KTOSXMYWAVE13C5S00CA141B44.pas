uses 'eu.abra.tour.APIWebServices.Lib';


procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction, mAction2, mACtion1, mAction3: TBasicAction;

begin


  // Vytvořime novou akci v agendě
  mAction2 := Self.GetNewAction;
  mAction2.ShowControl := True;
  mAction2.ShowMenuItem := True;
  mAction2.Caption := 'Odeslani pristupu ';
  mAction2.Hint := 'Odesle přístupy do emailu vybraným uživatelům';
  mAction2.Category := 'tabList';
  mAction2.OnExecute := @GeneratePasw;

  // Vytvořime novou akci v agendě
  mAction3 := Self.GetNewAction;
  mAction3.ShowControl := True;
  mAction3.ShowMenuItem := True;
  mAction3.Caption := 'Import uživatelů ';
  mAction3.Hint := 'Importuje uživatele (LoginName;Name;Note;Email;PhoneNumber;Location) v CSV s heslem abra';
  mAction3.Category := 'tabList';
  mAction3.OnExecute := @Import;


end;

procedure Import(Sender:TObject);
var mFileName : string;
    mRow, mList : TStringList;
    i : integer;
    mBO : TNXCustomBusinessObject;
    mOS : TNxCustomObjectSpace;
begin
  if not  PromptForFileName(mFileName,'*.csv','*.csv','Import uživatelů') then exit;
  if not FileExists(mFileName) then exit;
  mOS := TComponent(Sender).Site.BaseObjectSpace;
  mList := TStringList.Create();
  mRow :=  TStringList.Create();

  try
    mList.LoadFromFile(mFileName);
    for i := 0 to mList.Count - 1 do
    begin
      mRow.Clear;
      NXTokenToStrings(mList[i],';', mRow);
      if mRow.Count > 0 then
      begin
         mBO := mOS.CreateObject(Class_SecurityUser);
         try
           mBO.New;
           mBO.Prefill;
           mBO.SetFieldValueAsString('LoginName',mRow[0]);
           mBO.SetFieldValueAsString('Name',mRow[1]);
           mBO.SetFieldValueAsString('Note',Trim(mRow[2]));
           mBO.SetFieldValueAsString('Address_ID.Email',mRow[3]);
           if mRow.Count >4 then
           begin
             mBO.SetFieldValueAsString('Address_ID.PhoneNumber1',mRow[4]);
             mBO.SetFieldValueAsString('Address_ID.Location',mRow[4]);
           end;
           if mRow.Count >5 then
             mBO.SetFieldValueAsString('Address_ID.Location',mRow[5]);
           mBO.Save;
           NxChangeUSerPassword(mRow[0],'','abra');
         finally
           mBO.FRee;
         end;
      end;

    end;
  finally
    mList.FRee;
    mRow.Free;

  end;


end;

procedure GeneratePasw (Sender:TObject);
var mList : TStringList;
    mBO : TNxCustomBusinessObject;
    mOS : TNxCustomObjectSpace;
    mStatus : integer;
    mSite : TSiteForm;
    mError: TStringList ;
    mGrid : TDBGrid;
    i, j : integer;
    mPass : string;
    mEmail : TStringList;

begin
  If NxMessageBox('Poslani hesel',
   'Opravdu chcete  poslat hesla vybraným uživatelům ?',
   mdWarning,
   mdbYesNo,
   mrYes,
   nil,
   False,
   TComponent(Sender).Site) <> mrYes then exit;


  mOS := TComponent(Sender).Site.BaseObjectSpace;
  mList:= TStringList.Create();
  mBO := mOS.CreateObject(Class_SecurityUser);
  mEmail :=TStringList.Create();
  try
    mSite := TComponent(Sender).Site;
    mGrid := TDBGrid( msite.FindChildControl('pnList.grdList'));
    If (mGrid <> nil) then mGrid.FillListFromSelectedRows_1(mList);

    for i:=0 to mList.Count-1 do
    begin
       mEmail.Clear;
      mBO.Load(mList[i],nil);
      mEmail.Add(mBO.GEtFieldValueAsString('Address_ID.Email'));
      EmailSentTemplate (mOS, mEmail,nil,nil,
         'Online schvalování - přístup',
         'Online schvalování - přístup',
         'Uživatelské jméno : <strong>' + mBO.GEtFieldValueAsString('LoginName')+'</strong><br>'+
         'Uživatelské heslo : <strong>' + 'stejné jako do systému ABRA.</strong><br><br>' +
         'Do <a href="'+GetStorageWebURL(mOS)+'" style="color: #d13251; text-decoration: none;">online schvalování</a> se přihlašte celým uživatelským jménem a heslem.<br>' +
          ,
         Format(cLngEmailFooter,[GetStorageWebURL(mOS), 'schvalovani.abra.eu']), 'SecurityUsersMessage',false);

    end;
  finally
    mList.FRee;
    mBO.FRee;
    mEmail.FRee;
  end;


end;




begin
end.
