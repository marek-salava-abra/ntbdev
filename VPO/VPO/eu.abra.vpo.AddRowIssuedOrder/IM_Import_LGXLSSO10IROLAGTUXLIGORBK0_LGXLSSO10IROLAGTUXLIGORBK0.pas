{
Vyvolává se po vyplnění hlavičky výstupního dokladu importovacím managerem
}
procedure AfterFillOptputHeader_Hook(Self: TNxDocumentImportManager);
var
 mFirstRowBO:TNxCustomBusinessObject;
 i,j :integer;
 mBool:Boolean;
 mOutPutRows:TNxCustomBusinessMonikerCollection;
 mOutPutRowBO:TNxCustomBusinessObject;
begin
 if self.InputDocumentCount=1 then begin
    for i:=0 to self.InputDocument.GetLoadedCollectionMonikerForFieldCode(self.InputDocument.GetFieldCode('Rows')).Count-1 do begin
      mFirstRowBO:=self.inputDocument.GetLoadedCollectionMonikerForFieldCode(self.inputDocument.GetFieldCode('Rows')).BusinessObject[i];

    end;
    if Assigned(mFirstRowBO) then begin
      if not(NxIsEmptyOID(mFirstRowBO.GetFieldValueAsString('BusOrder_ID'))) then
       mBool:=mFirstRowBO.GetFieldValueAsBoolean('BusOrder_ID.X_DRC');
       if mFirstRowBO.GetFieldValueAsBoolean('Division_ID.U_fransiza') then begin
        Self.OutputDocument.SetFieldValueAsString('Firm_id',mFirstRowBO.GetFieldValueAsString('Division_ID.U_firm_id'));
       end;
        self.OutputDocument.SetFieldValueAsString('FirmOffice_ID',GetFirmOffice_ID(self.OutputDocument.ObjectSpace,Self.OutputDocument.GetFieldValueAsString('Firm_id')));
        if mBool then begin
          self.OutputDocument.SetFieldValueAsBoolean('IsReverseChargeDeclared',true);
        end;
    end;
  end;
  if self.InputDocumentCount>1 then begin
    for i:=0 to self.InputDocuments[0].GetLoadedCollectionMonikerForFieldCode(self.InputDocuments[0].GetFieldCode('Rows')).Count-1 do begin
      mFirstRowBO:=self.inputDocuments[0].GetLoadedCollectionMonikerForFieldCode(self.inputDocuments[0].GetFieldCode('Rows')).BusinessObject[i];

    end;
    if Assigned(mFirstRowBO) then begin
      if not(NxIsEmptyOID(mFirstRowBO.GetFieldValueAsString('BusOrder_ID'))) then
       mBool:=mFirstRowBO.GetFieldValueAsBoolean('BusOrder_ID.X_DRC');
       if mFirstRowBO.GetFieldValueAsBoolean('Division_ID.U_fransiza') then begin
        Self.OutputDocument.SetFieldValueAsString('Firm_id',mFirstRowBO.GetFieldValueAsString('Division_ID.U_firm_id'));
       end;
        self.OutputDocument.SetFieldValueAsString('FirmOffice_ID',GetFirmOffice_ID(self.OutputDocument.ObjectSpace,Self.OutputDocument.GetFieldValueAsString('Firm_id')));
        if mBool then begin
          self.OutputDocument.SetFieldValueAsBoolean('IsReverseChargeDeclared',true);
        end;
    end;
  end;
end;





{
Vyvolává se po vyplnění výstupního řádku dokladu z vstupního řádku dokladu importovacím managerem
}
procedure AfterFillOutputRowFromInputRow_Hook(Self: TNxDocumentImportManager; AInputRow: TNxCustomBusinessObject; aOutputRow: TNxCustomBusinessObject);
var
 mPrice:extended;
begin
  if aOutputRow.GetFieldValueAsBoolean('BusOrder_ID.X_DRC') then aOutputRow.SetFieldValueAsInteger('VATMode',1);
  if (AInputRow.GetFieldValueAsString('Parent_ID.DocQueue_ID.Code')='SRPS') and (aOutputRow.GetFieldValueAsInteger('RowType')=3) then begin
    mPrice:=GetASP(AInputRow.ObjectSpace,aOutputRow.GetFieldValueAsString('StoreCard_ID'), aOutputRow.GetFieldValueAsString('Store_ID'));
    if mprice>0 then mPrice:=NxRoundByValue(mPrice*1.2,ctUp,1);
    aOutputRow.SetFieldValueAsFloat('UnitPrice',mPrice);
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

function GetASP(AOS : TNxCustomObjectSpace; aStoreCard_ID, aStore_ID : string;) : Extended;
const
  cSQL = 'SELECT AverageStorePrice FROM StoreSubCards WHERE StoreCard_ID=''%s'' and Store_ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [aStoreCard_ID, aStore_ID]), mList);
    if mList.Count > 0 then
      Result := NxIBStrToFloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;


begin
end.