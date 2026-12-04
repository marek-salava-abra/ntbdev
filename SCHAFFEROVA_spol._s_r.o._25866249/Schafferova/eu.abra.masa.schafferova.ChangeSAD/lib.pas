procedure CheckFirmAndChangeStoreAssortmentDiscount(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mFirmList:TStringList;
 mFirmBO:TNxCustomBusinessObject;
 i,j,k:integer;
 mSARows:TNxCustomBusinessMonikerCollection;
begin
  mFirmList:=TStringList.create;
  OS.SQLSelect('SELECT  id FROM Firms A wHERE (A.DealerCategory_ID IN (''5630000101'',''6630000101'',''7630000101'',''6640000101'') ) AND (A.Hidden = ''N'' ) AND (A.Firm_ID is Null)',mFirmList);
  if mFirmList.count>0 then begin
    for i:=0 to mFirmList.count-1 do begin
       mFirmBO:=OS.CreateObject(Class_Firm);
       mFirmBO.load(mFirmList.strings[i],nil);
       mSARows:=mFirmBO.GetLoadedCollectionMonikerForFieldCode(mFirmBO.GetFieldCode('AssortmentDiscounts'));
       for j:=0 to mSARows.count-1 do begin
          mSARows.BusinessObject[j].SetFieldValueAsFloat('Discount',mSARows.BusinessObject[j].GetFieldValueAsFloat('StoreAssortmentGroup_ID.X_Sch_online'));
       end;
       if mFirmBO.NeedSave then mFirmBO.save;
       mFirmBO.free;
    end;
  end;
  mFirmList.Clear;
  OS.SQLSelect('SELECT  id FROM Firms A wHERE (A.DealerCategory_ID IN (''5660000101'') ) AND (A.Hidden = ''N'' ) AND (A.Firm_ID is Null)',mFirmList);
  if mFirmList.count>0 then begin
    for i:=0 to mFirmList.count-1 do begin
       mFirmBO:=OS.CreateObject(Class_Firm);
       mFirmBO.load(mFirmList.strings[i],nil);
       mSARows:=mFirmBO.GetLoadedCollectionMonikerForFieldCode(mFirmBO.GetFieldCode('AssortmentDiscounts'));
       for j:=0 to mSARows.count-1 do begin
          mSARows.BusinessObject[j].SetFieldValueAsFloat('Discount',mSARows.BusinessObject[j].GetFieldValueAsFloat('StoreAssortmentGroup_ID.X_klinika1'));
       end;
       if mFirmBO.NeedSave then mFirmBO.save;
       mFirmBO.free;
    end;
  end;
   mFirmList.Clear;
  OS.SQLSelect('SELECT  id FROM Firms A wHERE (A.DealerCategory_ID IN (''6660000101'') ) AND (A.Hidden = ''N'' ) AND (A.Firm_ID is Null)',mFirmList);
  if mFirmList.count>0 then begin
    for i:=0 to mFirmList.count-1 do begin
       mFirmBO:=OS.CreateObject(Class_Firm);
       mFirmBO.load(mFirmList.strings[i],nil);
       mSARows:=mFirmBO.GetLoadedCollectionMonikerForFieldCode(mFirmBO.GetFieldCode('AssortmentDiscounts'));
       for j:=0 to mSARows.count-1 do begin
          mSARows.BusinessObject[j].SetFieldValueAsFloat('Discount',mSARows.BusinessObject[j].GetFieldValueAsFloat('StoreAssortmentGroup_ID.X_klinika2'));
       end;
       if mFirmBO.NeedSave then mFirmBO.save;
       mFirmBO.free;
    end;
  end;
  Success := True;
  LogInfoStr := '';
end;

begin
end.