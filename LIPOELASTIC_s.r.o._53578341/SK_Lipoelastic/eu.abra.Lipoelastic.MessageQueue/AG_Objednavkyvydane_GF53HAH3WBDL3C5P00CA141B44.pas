uses '.const';

procedure _CanEdit_Hook(Self: TDynSiteForm; var ACanEdit: Boolean);
begin
  if TDynSiteForm(Self).CurrentObject.GetFieldValueAsString('DocQueue_ID') = cMQ_IO_DocQueue_ID_OVDS then begin
    NxShowSimpleMessage('Doklad nelze opravovat.', self);
    ACanEdit:=False;
  end;
end;

begin
end.