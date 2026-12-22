


procedure _AfterDwarfSave_Hook(Self: TNxCustomBusinessObject; ADwarfCode: Integer);
var
 mBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mRows, mBODRows:TNxCustomBusinessMonikerCollection;
 i,j:integer;
 mZ1, mZ4, mHala12, mPrubezna, mBOAllChecked:Boolean;
begin
 try
  mZ1:=false;
  mZ4:=false;
  mHala12:=false;
  mPrubezna:=false;
  if (ADwarfCode=25) and self.GetFieldValueAsBoolean('Executed') and (self.GetFieldValueAsString('StoreDocumentType')='21') then begin
    if (self.GetFieldValueAsString('DocQueue_ID')='3X00000101') then begin
       mOS:=self.ObjectSpace;
       mBO:=mOS.CreateObject(Class_BillOfDelivery);
       mBO.Load(self.GetFieldValueAsString('StoreDocument_ID'),nil);
       mBODRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
       mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
       for i:=0 to mBODRows.count-1 do begin
        if not(mBODRows.BusinessObject[i].GetFieldValueAsBoolean('U_VPZChecked')) then begin
         for j:=0 to mRows.count-1 do begin
            if mBODRows.BusinessObject[i].OID=mRows.BusinessObject[j].GetFieldValueAsString('StoreDocRow_ID') then begin
              if AnsiLeftStr(mRows.BusinessObject[j].GetFieldValueAsString('StorePosition_ID.Code'),3)='Z1-' then mBO.SetFieldValueAsBoolean('U_poz_Z1_bimag',true);
              if AnsiLeftStr(mRows.BusinessObject[j].GetFieldValueAsString('StorePosition_ID.Code'),2) in ['Z0','Z4'] then mBO.SetFieldValueAsBoolean('U_poz_Z4_Z0',true);
              if (AnsiLeftStr(mRows.BusinessObject[j].GetFieldValueAsString('StorePosition_ID.Code'),3)='Z5-') or
                 (AnsiLeftStr(mRows.BusinessObject[j].GetFieldValueAsString('StorePosition_ID.Code'),3)='Z2-') or
                 (AnsiLeftStr(mRows.BusinessObject[j].GetFieldValueAsString('StorePosition_ID.Code'),3)='Z8-') or
                 (AnsiLeftStr(mRows.BusinessObject[j].GetFieldValueAsString('StorePosition_ID.Code'),4)='Z16-') or
                 (AnsiLeftStr(mRows.BusinessObject[j].GetFieldValueAsString('StorePosition_ID.Code'),4)='Z13-') or
                 (AnsiLeftStr(mRows.BusinessObject[j].GetFieldValueAsString('StorePosition_ID.Code'),3)='Z9-') or
                 (AnsiLeftStr(mRows.BusinessObject[j].GetFieldValueAsString('StorePosition_ID.Code'),3)='Z6-') or
                 (AnsiLeftStr(mRows.BusinessObject[j].GetFieldValueAsString('StorePosition_ID.Code'),3)='Z9-') or
                 (AnsiLeftStr(mRows.BusinessObject[j].GetFieldValueAsString('StorePosition_ID.Code'),3)='Z7-') or
                 (mRows.BusinessObject[j].GetFieldValueAsString('StorePosition_ID') in ['3320000101','3K10000101','1810000101']) then mBO.SetFieldValueAsBoolean('U_poz_hala1_2',true);
              if mRows.BusinessObject[j].GetFieldValueAsString('StorePosition_ID')='4M00000101' then mBO.SetFieldValueAsBoolean('U_poz_prubezna',true);
              mBODRows.BusinessObject[i].SetFieldValueAsBoolean('U_VPZChecked',true);
            end;
         end;
        end;
       end;
       mbo.save;
       mbo.free;
       mBOAllChecked:=True;
       mBO:=mOS.CreateObject(Class_BillOfDelivery);
       mBO.Load(self.GetFieldValueAsString('StoreDocument_ID'),nil);
       mBODRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
       for i:=0 to mBODRows.Count-1 do begin
         if mBOAllChecked then begin
           if not(mBODRows.BusinessObject[i].GetFieldValueAsBoolean('U_VPZChecked')) then mBOAllChecked:=False;
         end;
       end;
       if mBOAllChecked then mBO.SetFieldValueAsBoolean('U_zakazka_vyrobena',true);
       if mBO.NeedSave then mbo.save;
       mbo.free;
    end;
  end;
  except
   NxShowSimpleMessage(ExceptionMessage,nil);
  end;
end;

begin
end.