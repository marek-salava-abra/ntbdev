uses 'EU.Aabra.Mask.Validace.lib';

procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
begin
 { if NxGetUserName()<>'abraadmn' then begin
        if not nxisemptyoid(self.GetFieldValueAsString('X_PrintReport_ID')) then begin
              AResult := False;

          Self.AddValidateError(Self.GetFieldCode('Docdate$date'), 'Faktura je již archivovaná');
        end;
   end; }
end;

begin
end.