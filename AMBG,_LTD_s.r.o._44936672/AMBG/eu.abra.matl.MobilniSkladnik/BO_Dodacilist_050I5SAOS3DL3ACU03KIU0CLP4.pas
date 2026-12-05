uses '.const';

procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
  mPrevState_ID, mState_ID, mProvideRow_ID, mContainer_id: String;
  mRows: TNxCustomBusinessMonikerCollection;
  mRow: TNxCustomBusinessObject;
  mContainerIDS: TStringList;
  i: Integer;
  mOS: TNxCustomObjectSpace;
begin
  mOS:=self.ObjectSpace;
  self.GetOriginalValue('pmstate_id', mPrevState_ID);
  mState_ID:=self.GetFieldValueAsString('pmstate_id');

  if (mPrevState_ID =cProcState) and (mState_ID = cFinState) then begin
    mRows:=self.GetLoadedCollectionMonikerForFieldCode(Self.GetFieldCode('rows'));
    if mRows.Count > 0 then begin
      mContainerIDS:=TStringList.Create;
      for i:=0 to mRows.Count - 1 do begin
        mRow:=mRows.BusinessObject[i];
        mProvideRow_ID:=mRow.GetFieldValueAsString('providerow_id');
        if not NxIsEmptyOID(mProvideRow_ID) then begin
          mContainer_id:=mOS.SQLSelectFirstAsString(
            'select X_Container_ID from receivedorders2 where id = '+QuotedStr(mProvideRow_ID)
          ,'');

          if not NxIsEmptyOID(mContainer_id) then begin
            mContainerIDS.Add(mContainer_id);
          end;
        end;
      end;

      if mContainerIDS.Count > 0 then begin
        for i:=0 to mRows.Count - 1 do begin
          mRow:=mRows.BusinessObject[i];
          if mContainerIDS.IndexOf(mRow.GetFieldValueAsString('Storecard_ID')) <> -1 then begin
            mRow.SetFieldValueAsString('BusTransaction_ID', cAMBGBT);
          end;
        end;
      end;
      mContainerIDS.Free;
    end;
  end;
end;

begin
end.