function GetHelperCaption(const SiteForm: TSiteForm): String;
begin
  // Helper name in wizard form

  Result := 'QMS - požadavek na schválení';
end;

function GetHelperDescription(const SiteForm: TSiteForm): String;
begin
  // Helper description in wizard form

  Result := 'Upozornění na nový požadavek ke schválení dokumentu QMS';
end;

function GetWDPInternalName(const SiteForm: TSiteForm): String;
begin
 // Should return WatchDogPoint InternalName (packed guid) 
 // or Null packed guid) 

  Result := '14VMQQUKOMUOJ5515MUCBZAGJ0';
end;

function IsConditionHelper(const SiteForm: TSiteForm): Boolean;
begin
  // Return True, if helper use expression.
  // Return False, if helper use business object ID.

  Result := True;
end;

function GetRequestDescription(const SiteForm: TSiteForm; const ObjId: String;
  Params: TNxParameters): String;
begin
  Result := 'QMS - upozorneni na pozadavek ke schvaleni';
end;


function GetRequestCondition(const SiteForm: TSiteForm; const ObjId: String;
  Params: TNxParameters): String;
var
  RoleID: String;
begin
  RoleID := SiteForm.BaseObjectSpace.SQLSelectFirstAsString(
    'SELECT FIRST 1 R.CONFIRMATORROLE_ID ' +
    'FROM DOCCONFIRMATIONS2 R ' +
    'INNER JOIN DOCCONFIRMATIONS H ON H.ID = R.PARENT_ID ' +
    'INNER JOIN DOCUMENTS D ON D.ID = H.DOCUMENT_ID ' +
    'INNER JOIN DOCQUEUES Q ON Q.ID = D.DOCQUEUE_ID ' +
    'WHERE Q.CODE = ''DO-QMS'' ' +
    'AND H.CONFIRMATIONSTATE = 0 ' +
    'AND R.CONFIRMATIONSTATE = 0 ' +
    'AND R.CONFIRMATIONROUND = H.ACTUALCONFIRMATIONROUND'
  );

  if RoleID = '' then
    Result := '(1 = 0)'
  else
    Result :=
      '(NEW.ConfirmationState = 0) And ' +
      '(NEW.Canceled = False) And ' +
      '(NEW.ConfirmatorRole_ID = ' + QuotedStr(RoleID) + ')';
end;

  // if IsConditionHelper return False, return empty string.
  // if IsConditionHelper return True, return expression.
  // ObjId param is business object ID.
  // Params param contain values stored in GetValuesFromControls() function.


function GetRequestSubject(const SiteForm: TSiteForm; const ObjId: String;
  Params: TNxParameters): String;
begin
  Result := 'QMS - dokument ceka na schvaleni';
end;


  // Define message subject which will be sent to user
  // ObjId param is business object ID.
  // Params param contain values stored in GetValuesFromControls() function.


function GetRequestMessage(const SiteForm: TSiteForm; const ObjId: String;
  Params: TNxParameters): String;
begin
  Result :=
    'V ABRA GEN je novy QMS dokument cekajici na schvaleni.' +
    #13#10 + #13#10 +
    'Pozadavek: %DISPLAYNAME%' +
    #13#10 +
    'Otevrete agendu Workflow - Schvalovani dokladu.';
end;

  // Define message body which will be sent to user
  // ObjId param is business object ID.
  // Params param contain values stored in GetValuesFromControls() function.



function CreateWizardFrame(const SiteForm: TSiteForm; const Panel: TPanel): Boolean;
begin
  // Create controls and place them to Panel
  // Return True if any control created.
  // Return False if no control created.

  Result := False;
end;

function ValidateWizardFrame(const SiteForm: TSiteForm; const Panel: TPanel): Boolean;
begin
  // Check control's values.
  // Return True if user fill the controls properly.
  // Return False if any control has an invalid value.

  Result := True;
end;

procedure GetValuesFromControls(const SiteForm: TSiteForm; const Panel: TPanel;
  Params: TNxParameters);
begin
  // Get control's values and store them into Params.

end;

begin
end.
