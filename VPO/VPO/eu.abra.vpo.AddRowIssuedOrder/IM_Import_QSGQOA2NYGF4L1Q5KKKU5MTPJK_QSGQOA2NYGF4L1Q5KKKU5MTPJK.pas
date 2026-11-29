{
Vyvolává se po vyplnění hlavičky výstupního dokladu importovacím managerem
}
procedure AfterFillOptputHeader_Hook(Self: TNxDocumentImportManager);
var
 mFirstRowBO:TNxCustomBusinessObject;
 i:integer;
begin
  for i:=0 to self.InputDocument.GetLoadedCollectionMonikerForFieldCode(self.InputDocument.GetFieldCode('Rows')).Count-1 do begin
    mFirstRowBO:=self.inputDocument.GetLoadedCollectionMonikerForFieldCode(self.inputDocument.GetFieldCode('Rows')).BusinessObject[i];

  end;
  if Assigned(mFirstRowBO) then begin
     if mFirstRowBO.GetFieldValueAsBoolean('Division_ID.U_fransiza') then begin
      Self.OutputDocument.SetFieldValueAsString('Firm_id',mFirstRowBO.GetFieldValueAsString('Division_ID.U_firm_id'));
     end;
      self.OutputDocument.SetFieldValueAsString('FirmOffice_ID',GetFirmOffice_ID(self.OutputDocument.ObjectSpace,Self.OutputDocument.GetFieldValueAsString('Firm_id')));

  end;
end;



function GetFirmOffice_ID(AOS : TNxCustomObjectSpace; aFirm_ID : string;) : string;
const
  cSQL = 'SELECT ID FROM firmoffices WHERE parent_ID=''%s'' and synchronizeaddress=''A'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [aFirm_ID]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;


begin
end.