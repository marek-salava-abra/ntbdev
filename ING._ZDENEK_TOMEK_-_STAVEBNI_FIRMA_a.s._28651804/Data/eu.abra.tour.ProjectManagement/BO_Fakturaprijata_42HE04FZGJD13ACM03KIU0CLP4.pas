 uses 'eu.abra.tour.ProjectManagement.Lib';
{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var mList : TStringList;
    mSQLCondition, mSQL : string;
    i : integer;
    mBORel : TNxCustomBusinessObject;
    mRelation_ID:string;
begin
  try
    mList := tStringList.Create();
    mBORel := Self.ObjectSpace.CreateObject(Class_Relation);
    // zjisteni, zda jsou dokumenty DL, ktere se daji pripojit podle obsazenych zakazek
    Self.ObjectSpace.SQLSelect('select distinct doc.id from documents doc left join relations rel on rel.rel_def = 601 and rel.rightside_id = doc.id '+
                                    ' where doc.busorder_id  in(select x.busorder_id from receivedinvoices2 x where x.parent_id = '+QuotedStr(Self.OID)+')' +
                                    ' and rel.leftside_id is null', mList);

    mRelation_ID:=self.ObjectSpace.SQLSelectFirstAsString('Select id from relations where rel_def=1627 and leftside_id='+QuotedStr(Self.OID),'');
    if (mList.Count > 0) and not(NxIsEmptyOID(mRelation_ID)) then
    begin
      if NxMessageBox('Přidání příloh dle zakázek', 'Chcete připojit '+ inttostr(mList.Count) + ' příloh. ',mdConfirm, mdbYesNo,mrYes,nil,false, nil) = mrYes then
      for i := 0 to mList.Count - 1 do
        NewRelation(Self.ObjectSpace, 601, Self.OID, mList[i]);
    end;
    mList.Clear;
  // zjisteni, zda exituji dokumenty DL, ktere se daji odpojit, protože už sem nepatří

    Self.ObjectSpace.SQLSelect('select distinct doc.id from documents doc join relations rel on rel.rel_def = 601 and rel.rightside_id = doc.id'+
                               ' where doc.busorder_id not in (select x.busorder_id from receivedinvoices2 x where x.parent_id = '+QuotedStr(Self.OID)+')' +
                               ' and rel.leftside_id =' + QuotedStr(Self.OID) + ' and doc.busorder_id is not null ', mList);

    if mList.Count > 0 then
    begin
      if NxMessageBox('Odebrání příloh dle zakázek', 'Chcete skutečně odpojit '+ inttostr(mList.Count) + ' příloh. ',mdWarning, mdbYesNo,mrYes,nil,true, nil) = mrYes then
      for i := 0 to mList.Count - 1 do
      begin
        mBORel.Load(mList[i], nil);
        mBORel.Delete;
      end;
    end;
  finally
    mList.Free;
    mBORel.Free;
  end;
end;

begin
end.