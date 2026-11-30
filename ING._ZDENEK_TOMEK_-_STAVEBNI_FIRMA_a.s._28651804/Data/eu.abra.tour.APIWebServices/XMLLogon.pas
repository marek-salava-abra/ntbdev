uses 'eu.abra.tour.APIWebServices.Const',
     'eu.abra.tour.APIWebServices.Lib',
     'eu.abra.tour.APIWebServices.Licences' ;

procedure  ChangePassword(aOS :TNxCustomObjectSpace;aRequest,aXML, aErrorXML :TNxScriptingXMLWrapper);
var mBOUser: TNxCustomBusinessObject;
    mUser, mPasw, mNewPasw: string;
begin
  mBOUser := aOS.CreateObject(class_SecurityUser);
  try
    try
        mBOUser.Load(NxGetActualUserID(aOS),nil);
        mNewPasw := aXML.GetElementAsString('data.NewPassword');
        mPasw := aXML.GetElementAsString('data.OldPassword');
        mUser :=  mBOUser.GetFieldValueAsString('Name');
        If NxChangeUserPassword(mUser, mPasw,mNewPasw) then
          aXmL.AddElement('data')
        else
          ErrorPost(aErrorXML,99,'Změna hesla se nepodařila', 'eu.abra.tour.APIWebServices.XMLLogon.ChangePassword');
    except
      ErrorPost(aErrorXML,99,ExceptionClassName + ' - '+ EXceptionMessage, 'eu.abra.tour.APIWebServices.XMLLogon.ChangePassword')
    end;
  finally
    mBOUser.FRee;
    mBOUser := nil;
  end;
end;

procedure  ResetPassword(aOS :TNxCustomObjectSpace;aXML, aErrorXML :TNxScriptingXMLWrapper);
var    mBOUser : TNxCustomBusinessObject;
       mList, mEmail : TStringList;
       mUser, mPasw, mOID, mTemp,mSendEmail : string;
begin
  mBOUser :=aOS.CreateObject(Class_SecurityUser);
  mEmail := TStringList.Create;
  mOID := '';
  mPasw := RandomPassword();
  try
    try
      mBOUser.Load(NxGetActualUserID(aOS),nil) ;
      mUser := mBOUser.GetFieldValueASString('LoginName');
      mSendEmail := mBOUser.GetFieldValueAsString('Address_ID.Email');
      if mSendEmail <> '' then
      begin
        mTemp := mBOUser.GetFieldValueAsString('SecPassword');
        mBOUser.SetFieldValueAsString('SecPassword', '');
        mBOUser.Save;
        If not NxChangeUserPassword(mUser, '',mPasw) then
        begin
          mBOUser.Load(mOID,nil);
          mBOUser.SetFieldValueAsString('SecPassword', mTemp);
          mBOUser.Save;
          ErrorPost(aErrorXML,99,'Change password is not possible', 'eu.abra.tour.APIWebServices.XMLLogon.ResetPassword');
          mSendEmail :='';
        End
        else
          aXML.AddElement('data');
      end
      else
        ErrorPost(aErrorXML,10,'Change password is not possible, user email is empty', 'eu.abra.tour.APIWebServices.XMLLogon.ResetPassword');

  //    if (( mSendEmail<> '') and( mUser <> '') and (mPasw <> '')) then
//      begin
//        mEmail.Add(mSendEmail);
//        EmailSentTemplate (aOS, mEmail,nil,nil,
//         'Přístup do webové aplikace '+  TNxCompanyCache.CompanyName,
//         'Váš přístup do webové aplikace' +  TNxCompanyCache.CompanyName,
//         '<p>Uživatelské jméno : ' + mUser+'<p>'+
//         'Uživatelské heslo : ' + mPasw +
//         '<p>Adresa : <a href="'+GetStorageWebURL(aOS)+'">'+GetStorageWebURL(aOS)+'</a>' +
//         '<p><p>Do systému se přihlaste celým přihlašovacím jménem a heslem. Po přihlášení doporučujeme heslo změnit.' ,
//         '','Na email neodpovídejte.');
 //     end;
    except
      ErrorPost(aErrorXML,99,ExceptionClassName + ' - '+ EXceptionMessage, 'eu.abra.tour.UserWebServices.XMLLogon.ResetPassword');
    end;

  finally
    if  (mBOUser <> nil) then mBOUser.FRee;
    if  (mEmail <> nil) then mEmail.Free;
  end;
end;


function RandomPassword: string;
var mGuid, mResult : string;
    mPole :array[1..10] of string;
    i:  integer;
begin
  mGuid := CFxGuid.CreateNew;
  For i := 1 to 10 do
    mPole[i] := NxRight(NxLeft(mGuid,i*2),2);
  Randomize;
  mResult := '';
  mResult := mPole[RandomRange(5,10)]+IntToStr(RandomRange(0,4)) + lowercase(mPole[RandomRange(1,10)])+
             mPole[RandomRange(1,4)]+ IntToStr(RandomRange(5,9));

  result := mResult;
end;







procedure XMLLogon (aOS :TNxCustomObjectSpace; aXML, aErrorXML :TNxScriptingXMLWrapper;);
var mOID : string;
    mBOUser : TNxCustomBusinessObject;
begin

  // Licence control before login
  if not  ControlLicWebModules( aOS , aErrorXML ) then exit;


  mBOUser := aOS.CreateObject(Class_SecurityUser);
  try
    try
      mBOUser.Load(NxGetActualUserID(aOS),nil);
      aXML.SetElementAsString('data.user.id',mBOUSer.OID);
      aXML.SetElementAsString('data.user.name',mBOUSer.GetFieldValueAsString('Name'));
      aXML.SetElementAsString('data.user.email',mBOUSer.GetFieldValueAsString('Address_ID.Email'));
      if mBOUser.GetFieldValueAsInteger('X_WebListRowCount') = 0 then
        aXML.SetElementAsInteger('data.user.limit', 20)
      else
        aXML.SetElementAsInteger('data.user.limit', mBOUser.GetFieldValueAsInteger('X_WebListRowCount'));
      
      if not mBOUser.GetFieldValueAsBoolean('X_WebUSer') then ErrorPost(aErrorXML,8,cErrorLoginWithoutAcces, 'eu.abra.tour.UserWebServices.XMLLogon.XMLLogon')
      else
      begin
        aXML.SetElementAsString('auth.token',  CfxGuid.CreateNew());
        aXML.SetElementAsDateTime('auth.datetime',Now());
        aXML.SetElementAsString('auth.version',cVersion);
      end;
    except
      ErrorPost(aErrorXML,99,ExceptionClassName + ' - '+ EXceptionMessage, 'eu.abra.tour.UserWebServices.XMLLogon.XMLLogon')
    end;
  finally
    if (mBOUser <> nil) then mBOUser.FRee;
  end;
end;



function ControlLogin(aOS :TNxCustomObjectSpace;aErrorXML :TNxScriptingXMLWrapper):boolean;
var mOID : string;
    mBOUser : TNxCustomBusinessObject;
begin
  result := false;
  // Licence control before login
  if not  ControlLicWebModules( aOS , aErrorXML ) then exit;

  mBOUser := aOS.CreateObject(Class_SecurityUser);
  try
    try
      mBOUser.Load(NxGetActualUserID(aOS),nil);
      if not mBOUser.GetFieldValueAsBoolean('X_WebUSer') then
        ErrorPost(aErrorXML,8,cErrorLoginWithoutAcces, 'eu.abra.tour.APIWebServices.XMLLogon.XMLLogon')
      else
        result := true;
    except
      ErrorPost(aErrorXML,99,ExceptionClassName + ' - '+ EXceptionMessage, 'eu.abra.tour.APIWebServices.XMLLogon.ControlLogin')
    end;
  finally
    mBOUser.FRee;
    mBOUser := nil;
  end;
end;


begin
end.
