procedure ImportTranslator(var AOS:TNxCustomObjectSpace; var Arow:String);
var
 mCode, mCode2, mUnit:String;
 mTranslator_ID:String;
 mBO, mUnitBO:TNxCustomBusinessObject;
 i:Integer;
begin
 mCode:=NxToken(Arow,';');
 mCode2:=NxToken(Arow,';');
 if Assigned(AOS) then begin
 mTranslator_ID:=GetStoreCard_ID( AOS, mCode);
 if not(NxIsEmptyOID(mTranslator_ID)) then begin
 try
   mBO:=aos.CreateObject(Class_StoreCard);
   mbo.Load(mTranslator_ID,nil);
   mUnit:=mbo.GetFieldValueAsString('MainUnitCode');
   for i:=0 to mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('StoreUnits')).count-1 do begin
      mUnitBO:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('StoreUnits')).BusinessObject[i];
      if mUnitBO.GetFieldValueAsString('Code')=mUnit then
       mUnitBO.SetFieldValueAsString('Code',mCode2);


   end;
   mbo.SetFieldValueAsString('MainUnitCode',mcode2);
   if mbo.needsave then mbo.save;
   mbo.free;
  finally
  end;
  end;


 end;

end;
procedure ImportTranslator2(var AOS:TNxCustomObjectSpace; var Arow:String);
var
 mCode, mCode2, mUnit:String;
 mTranslator_ID:String;
 mBO, mUnitBO:TNxCustomBusinessObject;
 i:Integer;
 mIndivQ:Extended;
begin
 mCode:=NxToken(Arow,';');
 mCode2:=NxToken(Arow,';');
 mIndivQ:=StrToFloat(NxToken(Arow,';'));
 if Assigned(AOS) then begin
 mTranslator_ID:=GetStoreCard_ID( AOS, mCode);
 if not(NxIsEmptyOID(mTranslator_ID)) then begin
 try
   mBO:=aos.CreateObject(Class_StoreCard);
   mbo.Load(mTranslator_ID,nil);
   mUnit:=mbo.GetFieldValueAsString('MainUnitCode');
   for i:=0 to mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('StoreUnits')).count-1 do begin
      mUnitBO:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('StoreUnits')).BusinessObject[i];
      if mUnitBO.GetFieldValueAsString('Code')=mCode2 then
       mUnitBO.SetFieldValueAsFloat('IndivisibleQuantity',mIndivQ);


   end;
   //mbo.SetFieldValueAsString('MainUnitCode',mcode2);
   if mbo.needsave then mbo.save;
   mbo.free;
  finally
  end;
  end;


 end;

end;
procedure ImportTranslator3(var AOS:TNxCustomObjectSpace; var Arow:String);
var
 mCode, mCode2, mUnit:String;
 mTranslator_ID:String;
 mBO, mUnitBO:TNxCustomBusinessObject;
 i:Integer;
begin
 mCode:=NxToken(Arow,';');
 mCode2:=NxToken(Arow,';');
 if Assigned(AOS) then begin
 mTranslator_ID:=GetStoreCard_ID( AOS, mCode);
 if not(NxIsEmptyOID(mTranslator_ID)) then begin
 try
   mBO:=aos.CreateObject(Class_StoreCard);
   mbo.Load(mTranslator_ID,nil);
   mbo.SetFieldValueAsString('X_ZdravProstredek_ID',GetZP_ID(aos, mCode2));
   if mbo.needsave then mbo.save;
   mbo.free;
  finally
  end;
  end;


 end;

end;

procedure ImportTranslator4(var AOS:TNxCustomObjectSpace; var Arow:String);
var
 mCode, mCode2, mUnit:String;
 mTranslator_ID:String;
 mBO, mUnitBO:TNxCustomBusinessObject;
 i:Integer;
begin
 mCode:=NxToken(Arow,';');
 mCode2:=NxToken(Arow,';');
 if Assigned(AOS) then begin
 mTranslator_ID:=GetStoreCard_ID( AOS, mCode);
 if not(NxIsEmptyOID(mTranslator_ID)) then begin
 try
   mBO:=aos.CreateObject(Class_StoreCard);
   mbo.Load(mTranslator_ID,nil);
   mbo.SetFieldValueAsInteger('U_Kat_pozice_I',StrToInt(mCode2));
   if mbo.needsave then mbo.save;
   mbo.free;
  finally
  end;
  end;


 end;

end;

procedure ImportTranslator5(var AOS:TNxCustomObjectSpace; var Arow:String);
var
 mCode, mCode2, mUnit:String;
 mTranslator_ID:String;
 mBO, mUnitBO:TNxCustomBusinessObject;
 i:Integer;
begin
 mCode:=NxToken(Arow,';');
 mCode2:=NxToken(Arow,';');
 if Assigned(AOS) then begin
 mTranslator_ID:=GetStoreCard_ID( AOS, mCode);
 if not(NxIsEmptyOID(mTranslator_ID)) then begin
 try
   mBO:=aos.CreateObject(Class_StoreCard);
   mbo.Load(mTranslator_ID,nil);
   mbo.SetFieldValueAsInteger('U_Kat_pozice_II',StrToInt(mCode2));
   if mbo.needsave then mbo.save;
   mbo.free;
  finally
  end;
  end;


 end;

end;

procedure ImportTranslator6(var AOS:TNxCustomObjectSpace; var Arow:String);
var
 mCode, mCode2, mUnit:String;
 mTranslator_ID:String;
 mBO, mUnitBO:TNxCustomBusinessObject;
 i:Integer;
begin
 mCode:=NxToken(Arow,';');
 mCode2:=NxToken(Arow,';');
 if Assigned(AOS) then begin
 mTranslator_ID:=GetStoreCard_ID( AOS, mCode);
 if not(NxIsEmptyOID(mTranslator_ID)) then begin
 try
   mBO:=aos.CreateObject(Class_StoreCard);
   mbo.Load(mTranslator_ID,nil);
   mbo.SetFieldValueAsString('X_SynNote',(mCode2));
   if mbo.needsave then mbo.save;
   mbo.free;
  finally
  end;
  end;


 end;

end;


procedure ImportTranslator7(var AOS:TNxCustomObjectSpace; var Arow:String);
var
 mCode, mCode2, mUnit:String;
 mTranslator_ID:String;
 mBO, mUnitBO:TNxCustomBusinessObject;
 i:Integer;
begin
 mCode:=NxToken(Arow,';');
 mCode2:=NxToken(Arow,';');
 if Assigned(AOS) then begin
 mTranslator_ID:=GetStoreCard_ID( AOS, mCode);
 if not(NxIsEmptyOID(mTranslator_ID)) then begin
 try
   mBO:=aos.CreateObject(Class_StoreCard);
   mbo.Load(mTranslator_ID,nil);
   mbo.SetFieldValueAsString('Code',(mCode2));
   if mbo.needsave then mbo.save;
   mbo.free;
  finally
  end;
  end;


 end;

end;

procedure ImportTranslator13(var AOS:TNxCustomObjectSpace; var Arow:String);
var
 mCode, mCode2, mUnit:String;
 mTranslator_ID:String;
 mBO, mUnitBO:TNxCustomBusinessObject;
 i:Integer;
begin
 mCode:=NxToken(Arow,';');
 mCode2:=NxToken(Arow,';');
 if Assigned(AOS) then begin
 mTranslator_ID:=GetStoreCard_ID( AOS, mCode);
 if not(NxIsEmptyOID(mTranslator_ID)) then begin
 try
   mBO:=aos.CreateObject(Class_StoreCard);
   mbo.Load(mTranslator_ID,nil);
   mbo.SetFieldValueAsString('Name',(mCode2));
   if mbo.needsave then mbo.save;
   mbo.free;
  finally
  end;
  end;


 end;

end;

procedure ImportTranslator14(var AOS:TNxCustomObjectSpace; var Arow:String);
var
 mCode, mCode2, mUnit:String;
 mTranslator_ID:String;
 mBO, mUnitBO:TNxCustomBusinessObject;
 i:Integer;
begin
 mCode:=NxToken(Arow,';');
 mCode2:=NxToken(Arow,';');
 if Assigned(AOS) then begin
 mTranslator_ID:=GetStoreCard_ID( AOS, mCode);
 if not(NxIsEmptyOID(mTranslator_ID)) then begin
 try
   mBO:=aos.CreateObject(Class_StoreCard);
   mbo.Load(mTranslator_ID,nil);
   mbo.SetFieldValueAsString('X_META_KEYWORDS_CS',AnsiLeftStr(mCode2,500));
   if mbo.needsave then mbo.save;
   mbo.free;
  finally
  end;
  end;


 end;

end;


procedure ImportTranslator8(var AOS:TNxCustomObjectSpace; var Arow:String);
var
 mCode, mCode2, mUnit:String;
 mTranslator_ID:String;
 mBO, mUnitBO:TNxCustomBusinessObject;
 i:Integer;
begin
 mCode:=NxToken(Arow,';');
 mCode2:=NxToken(Arow,';');
 if Assigned(AOS) then begin
 mTranslator_ID:=GetStoreCard_ID( AOS, mCode);
 if not(NxIsEmptyOID(mTranslator_ID)) then begin
 try
   mBO:=aos.CreateObject(Class_StoreCard);
   mbo.Load(mTranslator_ID,nil);
   mbo.SetFieldValueAsInteger('Category',2);
   if mbo.needsave then mbo.save;
   mbo.free;
  finally
  end;
  end;


 end;

end;

procedure ImportTranslator11(var AOS:TNxCustomObjectSpace; var Arow:String);
var
 mCode, mCode2, mUnit:String;
 mTranslator_ID:String;
 mBO, mUnitBO:TNxCustomBusinessObject;
 mUnits:TNxCustomBusinessMonikerCollection;
 i:Integer;
begin
 mCode:=NxToken(Arow,';');
 mCode2:=NxToken(Arow,';');
 if Assigned(AOS) then begin
 mTranslator_ID:=GetStoreCard_ID( AOS, mCode);
 if not(NxIsEmptyOID(mTranslator_ID)) then begin
 try
   mBO:=aos.CreateObject(Class_StoreCard);
   mbo.Load(mTranslator_ID,nil);
   mbo.SetFieldValueAsInteger('Category',1);
   mUnits:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('StoreUnits'));
   for i:=0 to munits.Count-1 do begin
     if mUnits.BusinessObject[i].GetFieldValueAsString('Code')=mbo.GetFieldValueAsString('MainUnitCode') then mUnits.BusinessObject[i].SetFieldValueAsFloat('IndivisibleQuantity',1);
   end;
   if mbo.needsave then mbo.save;
   mbo.free;
  finally
  end;
  end;


 end;

end;


procedure ImportTranslator9(var AOS:TNxCustomObjectSpace; var Arow:String);
var
 mCode, mCode2, mUnit:String;
 mTranslator_ID:String;
 mBO, mUnitBO:TNxCustomBusinessObject;
 i:Integer;
begin
 mCode:=NxToken(Arow,';');
 mCode2:=NxToken(Arow,';');
 if Assigned(AOS) then begin
 mTranslator_ID:=GetStoreCard_ID( AOS, mCode);
 if not(NxIsEmptyOID(mTranslator_ID)) then begin
 try
   mBO:=aos.CreateObject(Class_StoreCard);
   mbo.Load(mTranslator_ID,nil);
   mbo.SetFieldValueAsInteger('Category',0);
   if mbo.needsave then mbo.save;
   mbo.free;
  finally
  end;
  end;


 end;

end;


function GetStoreCard_ID(var BOS : TNxCustomObjectSpace;var AValue : string) : string;
const
  cSQL = 'SELECT ID FROM storecards where code=''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    BOS.SQLSelect(Format(cSQL, [AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetZP_ID(var BOS : TNxCustomObjectSpace;var AValue : string) : string;
const
  cSQL = 'SELECT ID FROM Defrolldata where clsid=''DX2E0PCW3R4OT1RQ0KLNYQWZRO'' and code=''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    BOS.SQLSelect(Format(cSQL, [AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

procedure AddEANs(AStoreCard: TNxCustomBusinessObject; AEANs: TstringList);
var
  mEANCode: String;
  i, mCode: Integer;
  mEANsStr: TStringList;
  mMainUnit, mEAN: TNxCustomBusinessObject;
  mEANs: TNxCustomBusinessMonikerCollection;

  //trosku zverstvo - vrati kolekci EANu hlavni jednotky a naplni jimi AEANSS
  function iGetMainStoreUnitEANs(AStoreCard: TNxCustomBusinessObject; AEANSS: TStrings): TNxCustomBusinessMonikerCollection;
  var
    i: Integer;
    mCode: Integer;
    mMainUnitCode: String;
    mUnits: TNxCustomBusinessMonikerCollection;
    mUnit: TNxCustomBusinessObject;
  begin
    mMainUnitCode := AStoreCard.GetFieldValueAsString('MainUnitCode');
    mCode := AStoreCard.GetFieldCode('StoreUnits');
    mUnits := AStoreCard.GetLoadedCollectionMonikerForFieldCode(mCode);
    for i := 0 to mUnits.Count - 1 do begin
      mUnit := mUnits.BusinessObject[i];
      if mUnit.GetFieldValueAsString('Code') = mMainUnitCode then begin
        break;
      end;
    end;
    //tady musi byt mUnit assigned jinak si to tu vyjimku zaslouzi :]
    mCode := mUnit.GetFieldCode('StoreEANs');
    Result := mUnit.GetLoadedCollectionMonikerForFieldCode(mCode);
    for i := 0 to Result.Count - 1 do begin
      AEANSS.Add(Result.BusinessObject[i].GetFieldValueAsString('EAN'));
    end;
  end;

begin
  mEANsStr := TStringList.Create;
  try
    mEANs := iGetMainStoreUnitEANs(AStoreCard, mEANsStr);
    for i := 0 to AEANs.Count - 1 do begin
      mEANCode := AEANs.Strings[i];
      if mEANsStr.IndexOf(mEANCode) < 0 then begin
        mEAN := mEANs.AddNewObject;
        mEAN.Prefill;
        mEAN.SetFieldValueAsString('EAN', mEANCode);
      end;
    end;
  finally
    mEANsStr.Free;
  end;
end;

procedure ImportTranslator15(var AOS:TNxCustomObjectSpace; var Arow:String);
var
 mCode, mCode2, mUnit:String;
 mTranslator_ID:String;
 mBO, mUnitBO:TNxCustomBusinessObject;
 i:Integer;
begin
 mCode:=NxToken(Arow,';');
 mCode2:=NxToken(Arow,';');
 if Assigned(AOS) then begin
 mTranslator_ID:=GetStoreCard_ID( AOS, mCode);
 if not(NxIsEmptyOID(mTranslator_ID)) then begin
 try
   mBO:=aos.CreateObject(Class_StoreCard);
   mbo.Load(mTranslator_ID,nil);
   mbo.SetFieldValueAsString('Specification2',(mCode2));
   if mbo.needsave then mbo.save;
   mbo.free;
  finally
  end;
  end;


 end;

end;

procedure ImportTranslator16(var AOS:TNxCustomObjectSpace; var Arow:String);
var
 mCode, mCode2, mUnit:String;
 mTranslator_ID:String;
 mBO, mUnitBO:TNxCustomBusinessObject;
 i:Integer;
begin
 mCode:=NxToken(Arow,';');
 mCode2:=NxToken(Arow,';');
 if Assigned(AOS) then begin
 mTranslator_ID:=GetStoreCard_ID( AOS, mCode);
 if not(NxIsEmptyOID(mTranslator_ID)) then begin
 try
   mBO:=aos.CreateObject(Class_StoreCard);
   mbo.Load(mTranslator_ID,nil);
   mbo.SetFieldValueAsString('X_DocumentsPath',(mCode2));
   if mbo.needsave then mbo.save;
   mbo.free;
  finally
  end;
  end;


 end;

end;


begin
end.