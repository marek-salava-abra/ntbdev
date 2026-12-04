{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
  mSAFBO: TNxCustomBusinessObject;
  mSAFRows: TNxCustomBusinessMonikerCollection;
  mDocDocQueue_ID:string;
  i: integer;
  mOnlyWorkRows: Boolean;
begin
  if (osNew in Self.State) and (Self.GetFieldValueAsString('REL_DEF') = '685') then
  begin
    mDocDocQueue_ID:= Self.ObjectSpace.SQLSelectFirstAsString('SELECT DocQueue_ID FROM Documents WHERE ID = '+QuotedStr(Self.GetFieldValueAsString('RIGHTSIDE_ID')));
    if mDocDocQueue_ID <> 'BFM0000101' then exit;
    mSAFBO:= self.ObjectSpace.CreateObject(Class_ServiceAssemblyForm);
    try
      mSAFBO.Load(Self.GetFieldValueAsString('LEFTSIDE_ID'), nil);
      mSAFBO.SetFieldValueAsBoolean('X_EmailSent', True);
      mSAFBO.SetFieldValueAsDateTime('X_SignedAt$DATE', Now);
      //mSAFBO.SetFieldValueAsDateTime('StartDate$DATE', Date);
      //mSAFBO.SetFieldValueAsDateTime('EndDate$DATE', Date);
      //kontrola jestli jsou všechny řádky ML pouze práce, pak uzavřít.
      mSAFRows:= mSAFBO.GetLoadedCollectionMonikerForFieldCode(mSAFBO.GetFieldCode('Rows'));
      mOnlyWorkRows:= True;
      for i:= 0 to mSAFRows.Count -1 do begin
        if mSAFRows.BusinessObject[i].GetFieldValueAsInteger('ItemType') <> 0 then
          mOnlyWorkRows:= false;
      end;
      if mOnlyWorkRows then begin
        mSAFBO.SetFieldValueAsInteger('AssemblyState', 3); //ukončeno
      end;
      mSAFBO.Save;
    finally
      mSAFBO.Free;
    end;
  end;
end;

begin
end.