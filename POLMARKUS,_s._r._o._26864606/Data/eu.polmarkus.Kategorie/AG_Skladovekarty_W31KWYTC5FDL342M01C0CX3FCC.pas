procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImportSC';
  mAction.Caption := 'Import skl. karet';
  mAction.Hint := 'Naimportuje data z CSV';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportData;
end;

Procedure ImportData(sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mList:TStringList;
 mBO, mUnitBO, mSupplierBO, mSMBO, mStorePrice, mSSBO, mKNBO:TNxCustomBusinessObject;
 mUnits,mStorePrices:TNxCustomBusinessMonikerCollection;
 i,j,k:integer;
 mOpenDlg:TOpenDialog;
 mTempStr:String;
 AA,Datum_OV,Pocet,Hlavjedn,Kod,Nazev,Specifikace,PLU,EAN,CCC,Zkrnazev,Specifikace2,Ci_nazev,Datum_schvaleni,Schvalil,Kombinovana_nomenklatura,MOP,MOV,Nic,Hlav_dodavatel,Menu,Vyrobce,spodny_limit,kategoria:string;
 mStoreCard_ID :string;
begin
  mSite:=TComponent(sender).BusRollSite;
  mOS:=mSite.BaseObjectSpace;
  mList:=tstringlist.create;
  mOpenDlg := TOpenDialog.Create(Sender);
  if mOpenDlg.Execute then begin
    mList.LoadFromFile(mOpenDlg.FileName);
    if mList.Count>0 then begin
     WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
      for i:=1 to mlist.count-1 do begin
         mTempStr:=mlist.Strings[i];
         AA:=NxTrapStr(mTempStr,';');
         Datum_OV:=NxTrapStr(mTempStr,';');
         Pocet:=NxTrapStr(mTempStr,';');
         Hlavjedn:=NxTrapStr(mTempStr,';');
         Kod:=NxTrapStr(mTempStr,';');
         Nazev:=NxTrapStr(mTempStr,';');
         Specifikace:=NxTrapStr(mTempStr,';');
         PLU:=NxTrapStr(mTempStr,';');
         EAN:=NxTrapStr(mTempStr,';');
         CCC:=NxTrapStr(mTempStr,';');
         Zkrnazev:=NxTrapStr(mTempStr,';');
         Specifikace2:=NxTrapStr(mTempStr,';');
         Ci_nazev:=NxTrapStr(mTempStr,';');
         Datum_schvaleni:=NxTrapStr(mTempStr,';');
         Schvalil:=NxTrapStr(mTempStr,';');
         Kombinovana_nomenklatura:=NxTrapStr(mTempStr,';');
         MOP:=NxTrapStr(mTempStr,';');
         MOV:=NxTrapStr(mTempStr,';');
         Nic:=NxTrapStr(mTempStr,';');
         Hlav_dodavatel:=NxTrapStr(mTempStr,';');
         Menu:=NxTrapStr(mTempStr,';');
         Vyrobce:=NxTrapStr(mTempStr,';');
         spodny_limit:=NxTrapStr(mTempStr,';');
         kategoria:=NxTrapStr(mTempStr,';');
         mStoreCard_ID:='';
         mStoreCard_ID:=GetStoreCard_ID(mOS, kod);
         if NxIsEmptyOID(mStoreCard_ID) then mStoreCard_ID:=GetStoreCard2_ID(mOS, EAN);
         if not(NxIsEmptyOID(mStoreCard_ID)) then begin
           mBO:=mOS.CreateObject(Class_StoreCard);
           mBO.Load(mStoreCard_ID,nil);
           if kategoria='A' then mBO.SetFieldValueAsInteger('X_Category',1);
           if kategoria='B' then mBO.SetFieldValueAsInteger('X_Category',2);
           if kategoria='C' then mBO.SetFieldValueAsInteger('X_Category',3);
           if kategoria='D' then mBO.SetFieldValueAsInteger('X_Category',4);
           if kategoria='E' then mBO.SetFieldValueAsInteger('X_Category',5);
           mbo.save;
           mbo.free;
         end;
         WaitWin.ChangeText(IntToStr(i) + ' / ' + IntToStr(mList.Count));
         WaitWin.StepIt;
      end;
     WaitWin.Stop;
     NxShowSimpleMessage('Nahráno '+IntToStr(mlist.count)+' karet.',mSite);
    end;
   end;
end;

function GetStoreCard_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM StoreCards WHERE CODE=''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;
function GetStoreCard2_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM StoreCards WHERE EAN=''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetKN_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM intraSTATCOMMODITIES WHERE CODE=''%s''  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetCountry_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM Countries WHERE CODE=''%s''  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetStorePrice_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM StorePrices WHERE StoreCard_ID=''%s'' and pricelist_id=''1000000101'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetSToreSubCard_ID(AOS : TNxCustomObjectSpace; aCode, bCode : string) : string;
const
  cSQL = 'SELECT ID FROM StoreSubCards WHERE StoreCard_ID=''%s'' and Store_ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode,bCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;



function GetFirm_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM Firms WHERE X_ElvinID=''%s''  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetSM_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM StoreMenu WHERE X_ElvinID=''%s''  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetLocation_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM Locations WHERE Code=''%s''  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;


begin
end.