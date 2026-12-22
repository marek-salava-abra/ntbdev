function GetHelperCaption(const SiteForm: TSiteForm): String;
begin
  Result := 'QMS - dokument schvalen';
end;


function GetHelperDescription(const SiteForm: TSiteForm): String;
begin
  Result := 'Vzkazy na vedomi po schvaleni QMS dokumentu';
end;


function GetWDPInternalName(const SiteForm: TSiteForm): String;
begin
  // InternalName kontrolniho bodu
  Result := 'ZHZ5AUC4SIA4153SPJBVNP0AO0';
end;


function IsConditionHelper(const SiteForm: TSiteForm): Boolean;
begin
  // Definice automatickeho vzkazu bude zalozena na vyrazu,
  // nikoliv na ID jednoho konkretniho dokumentu.
  Result := True;
end;


function GetRequestDescription(const SiteForm: TSiteForm; const ObjId: String;
  Params: TNxParameters): String;
begin
  Result := 'QMS - schvaleny dokument na vedomi';
end;


function GetRequestCondition(const SiteForm: TSiteForm; const ObjId: String;
  Params: TNxParameters): String;
var
  QueueID: String;
begin
  QueueID := SiteForm.BaseObjectSpace.SQLSelectFirstAsString(
    'SELECT ID FROM DOCQUEUES WHERE CODE = ''DO-QMS'''
  );

  if QueueID = '' then
    Result := '(1 = 0)'
  else
    Result :=
      '(OLD.ConfirmationState = 0) And ' +
      '(NEW.ConfirmationState = 2) And ' +
      '(NEW.DocQueue_ID = ' + QuotedStr(QueueID) + ')';
end;


function GetRequestSubject(const SiteForm: TSiteForm; const ObjId: String;
  Params: TNxParameters): String;
begin
  Result := 'QMS - schvaleny dokument k seznameni';
end;


function GetRequestMessage(const SiteForm: TSiteForm; const ObjId: String;
  Params: TNxParameters): String;
begin
  Result :=
    'Byl schvalen novy nebo revidovany QMS dokument.' +
    #13#10 + #13#10 +
    'Seznamte se s dokumentem v ABRA GEN.';
end;


function CreateWizardFrame(const SiteForm: TSiteForm; const Panel: TPanel): Boolean;
begin
  // Zadna dalsi pole v pruvodci nepotrebujeme.
  Result := False;
end;


function ValidateWizardFrame(const SiteForm: TSiteForm; const Panel: TPanel): Boolean;
begin
  Result := True;
end;


procedure GetValuesFromControls(const SiteForm: TSiteForm; const Panel: TPanel;
  Params: TNxParameters);
begin
  // Zadna uzivatelska pole v pruvodci nemame.
end;


begin
end.