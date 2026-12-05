
function GenIntEAN(ABO : TNxCustomBusinessObject; APrefix : String) : string;
var
  mContext: TNxContext;
  mList: TStrings;
  mSQLSelect : string;
  mEAN : string;
  mEANPrefix : string;
  mNumEAN : Longint;
  mEANLen : integer;
const
  cSQL =  'select max(cast(left(ean, 12) as varchar(12)) ) from StoreUnits where ean like ''%s_______'' ';
begin
  Result := '';
    mSQLSelect := Format(cSQL, [APrefix]);
    mList := TStringList.Create;
    try
      mContext := NxCreateContext_1(ABO);
      try
        mContext.SQLSelect(mSQLSelect, mList);
      finally
        mContext.Free;
      end;
      if (mList.Count > 0) then begin
        mEAN := mList.Strings[0];
        mEAN := Trim(mEAN);
        mEANPrefix := NxLeft(mEAN, 6);
        mEANLen := Length(mEAN);
        mEAN := NxRight(mEAN, mEANLen - 6);
        mNumEAN := StrToInt(mEAN);
        mNumEAN := mNumEAN + 1;
        mEAN := IntToStr(mNumEAN);
        mEAN := NxPadL(mEAN, mEANLen - 6, '0');
        mEAN := mEANPrefix + mEAN;
        NxCorrectEAN13(mEAN);
        Result := mEAN;
      end;
    finally
      mList.Free;
    end;
end;

function GenGS1EAN(var ABO : TNxCustomBusinessObject;var APrefix : String) : string;
var
  mContext: TNxContext;
  mList: TStrings;
  mSQLSelect : string;
  mEAN : string;
  mEANPrefix : string;
  mNumEAN : Longint;
  mEANLen : integer;
  mSQL:string;
const
  cSQL =  'select max(cast(left(ean, 12) as varchar(12)) ) from StoreUnits where ean like ''%s'' ';
begin
  Result := '';
    mSQLSelect := Format(cSQL, [APrefix]);
    mList := TStringList.Create;
    try
      mContext := NxCreateContext_1(ABO);
      try
        mContext.SQLSelect(mSQLSelect, mList);
      finally
        mContext.Free;
      end;
      if (mList.Count > 0) then begin
        mEAN := mList.Strings[0];
        mEAN := Trim(mEAN);
        mEANPrefix := NxLeft(mEAN, 5);
        mEANLen := Length(mEAN);
        mEAN := NxRight(mEAN, mEANLen - 5);
        mNumEAN := StrToInt(mEAN);
        mNumEAN := mNumEAN + 1;
        mEAN := IntToStr(mNumEAN);
        mEAN := NxPadL(mEAN, mEANLen - 5, '0');
        mEAN := mEANPrefix + mEAN;
        NxCorrectEAN13(mEAN);
        Result := mEAN;
      end;
    finally
      mList.Free;
    end;
end;

function GenGS1EANFromStoreEANs(ABO : TNxCustomBusinessObject; APrefix : String) : string;
var
  mContext: TNxContext;
  mList: TStrings;
  mSQLSelect : string;
  mEAN : string;
  mEANPrefix : string;
  mNumEAN : Longint;
  mEANLen : integer;
  mSQL:string;
const
  cSQL =  'select max(cast(left(ean, 12) as varchar(12)) ) from StoreEANs where ean like ''%s'' ';
begin
  Result := '';
    mSQLSelect := Format(cSQL, [APrefix]);
    mList := TStringList.Create;
    try
      mContext := NxCreateContext_1(ABO);
      try
        mContext.SQLSelect(mSQLSelect, mList);
      finally
        mContext.Free;
      end;
      if (mList.Count > 0) then begin
        mEAN := mList.Strings[0];
        mEAN := Trim(mEAN);
        mEANPrefix := NxLeft(mEAN, 5);
        mEANLen := Length(mEAN);
        mEAN := NxRight(mEAN, mEANLen - 5);
        mNumEAN := StrToInt(mEAN);
        mNumEAN := mNumEAN + 1;
        mEAN := IntToStr(mNumEAN);
        mEAN := NxPadL(mEAN, mEANLen - 5, '0');
        mEAN := mEANPrefix + mEAN;
        NxCorrectEAN13(mEAN);
        Result := mEAN;
      end;
    finally
      mList.Free;
    end;
end;

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '# Generuj EAN #';
  mAction.Items.Add('# Generuj EAN #');
  mAction.Items.Add('# Generuj EAN podle prefixu #');
  //mAction.Items.Add('# Smaž konkrétní EAN #');
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @ForkEans;
end;

procedure ForkEans(sender:TComponent; Index: Integer);
begin
  case Index of
    0: GenerateEAN(sender);
    1: GenDefEAN(sender);
    2: DeleteSelectedEAN(sender);
  end;
end;

procedure ImportOnUpdate(Sender: TObject);
begin
  TBasicAction(Sender).Enabled := True;
end;

Procedure GenerateEAN(Sender:TComponent);
var
 mSite:TSiteForm;
 mList:TStringList;
 i,j,k,l:integer;
 mUnits, mEANs:TNxCustomBusinessMonikerCollection;
 mUnitBO, mEanBO, mBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mEAN:string;
begin
 mSite:=TComponent(Sender).BusRollSite;
 mList:=TStringList.Create;
 TBusRollSiteForm(mSite).List.GetSelectedId(mList);
 mOS:=TBusRollSiteForm(mSite).BaseObjectSpace;
 if mlist.Count>0 then begin
   if NxMessageBox('Dotaz', 'Přejete si doplnit GS1 EAN na '+IntToStr(mList.count)+' označených pložek?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
     l:=mList.Count;
     WaitWin.StartProgress('Čekejte, prosím ...', '',  l);
     try
      for i:=0 to mlist.count-1 do begin
        mBO:=mOS.CreateObject(Class_StoreCard);
        mBO.load(mlist.Strings[i],nil);
        if mBO.GetFieldValueAsBoolean('X_nova_polozka.X_closed') then begin
          if AnsiLeftStr(mbo.GetFieldValueAsString('EAN'),1)='2' then begin
            mEAN := GenGS1EAN(mBO, '8596574%');
            mUnits:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('StoreUnits'));
            for j:=0 to mUnits.count-1 do begin
              mUnitBO:=mUnits.BusinessObject[j];
              if mUnitBO.GetFieldValueAsString('Code')=mbo.GetFieldValueAsString('MainUnitCode') then begin
                mEANs:=mUnitBO.GetLoadedCollectionMonikerForFieldCode(mUnitBO.GetFieldCode('StoreEANs'));
                mEanBO:=mEANs.AddNewObject;
                mEanBO.SetFieldValueAsString('EAN',mEAN);
                mUnitBO.SetFieldValueAsString('EAN',mEAN);
                mBO.SetFieldValueAsString('EAN',mEAN);
              end;
            end;
          end;
        end;
        if mBO.NeedSave then mBO.save;
        mBO.Free;
        WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(l));
        WaitWin.StepIt;
      end;
      WaitWin.Stop;
     Except
      WaitWin.Stop;
      NxShowSimpleMessage('Něco se nepovedlo:'+#13#10+ExceptionMessage,mSite);
     end;
    TBusRollSiteForm(mSite).RefreshData;
    TBusRollSiteForm(mSite).DataSet.SeekID(mList.strings[i]);
   end;
 end;
end;


procedure ImportOnExecute(Sender: TObject);
var
  mSite: TSiteForm;
  mBO : TNxCustomBusinessObject;
  mMainUnitCode : string;
  mUnits : TNxCustomBusinessMonikerCollection;
  i,j : integer;
  mUnit : TNxCustomBusinessObject;
  mEAN : string;
  mList:TStringList;
begin
  if Sender is TComponent then begin
    mSite := NxFindSiteForm(TComponent(Sender));
    if not (mSite is TRollSiteForm) then begin
      NxShowMessage('Info','Nejsem DynSite', mdWarning,false,msite);
      exit;
    end;
    
    if not Assigned(TBusRollSiteForm(mSite).CurrentObject) then begin
      NxShowMessage('Info','Nemám aktuální objekt', mdWarning,false,msite);
      exit;
    end;
   mList:=TStringList.create;
   TBusRollSiteForm(mSite).FillListWithSelectedRows(mList);
   for j:=0 to mlist.Count-1 do begin
//    mBO := TBusRollSiteForm(mSite).CurrentObject.ObjectSpace.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
//    mBO.Load(TBusRollSiteForm(mSite).CurrentObject.OID, nil);
     mbo:=TBusRollSiteForm(mSite).CurrentObject.ObjectSpace.CreateObject(Class_StoreCard);
     mbo.Load(mlist.Strings[j],nil);
     //mBO := TBusRollSiteForm(mSite).CurrentObject;
//    mBO := TBusRollSiteForm(mSite).CurrentObject.Clone;

  if NxIsBlank(mBO.GetFieldValueAsString('EAN')) then begin
    mMainUnitCode := mBO.GetFieldValueAsString('MainUnitCode');
    mUnits := mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('StoreUnits'));
    for i := 0 to mUnits.count - 1 do begin
      mUnit := mUnits.BusinessObject[i];
      if mUnit.GetFieldValueAsString('Code') = mMainUnitCode then begin
        mEAN := GenIntEAN(mBO, '200000');
        mUnit.SetFieldValueAsString('EAN', mEAN);
      end;
    end;
    mBO.Save;
    mbo.free;
  end;
   end;
   mSite.Refresh;
  end;
end;

procedure GenDefEAN(sender: TComponent);
var
  msite: TSiteForm;
  mOS: TNxCustomObjectSpace;
  mList: TStringList;
  i,j: Integer;
  mPrefix: String;
  mBO, mUnit, mNewEAN: TNxCustomBusinessObject;
  mUnits, mEANS: TNxCustomBusinessMonikerCollection;
  mSkip: Boolean;
  mStrEAN: String;
begin
  msite:= sender.Site;
  mOS:=msite.BaseObjectSpace;
  mList:=TStringList.Create;

  TBusRollSiteForm(msite).List.GetSelectedId(mList);

  if mList.Count > 0 then begin
    mprefix:=InputBox('Zadejte prefix EANu','','',msite);
    WaitWin.StartProgress('Přidávam EANY', '', mList.Count);
    for i:=0 to mList.count -1 do begin
      mSkip:=False;
      mBO:=mOS.CreateObject(Class_StoreCard);
      mBO.Load(mList[i], nil);
      mUnits:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('StoreUnits'));
      mUnit:=mUnits.BusinessObject[0];
      mEANS:=mUnit.GetLoadedCollectionMonikerForFieldCode(mUnit.GetFieldCode('Storeeans'));
      if mEANS.Count > 0 then begin
        for j:=0 to mEANS.Count - 1 do begin
          if StartsStr(mPrefix,mEANS.BusinessObject[j].GetFieldValueAsString('EAN')) then begin
            mSkip:=True;
            break;
          end
        end;
      end;

      if not mSkip then begin
        mNewEAN:=mEANS.AddNewObject;
        mNewEAN.Prefill;
        mStrEAN:=GenGS1EANFromStoreEANs(mBO,mPrefix+'%');
        mNewEAN.SetFieldValueAsString('EAN', mStrEAN);
      end;

      if mBO.NeedSave then mBO.Save;
      mBO.Free;

      WaitWin.StepIt;
    end;

    WaitWin.Stop;
  end;

  mList.Free;
end;


procedure DeleteSelectedEAN(Sender: TComponent);
var
  mSite: TSiteForm;
  mOS: TNxCustomObjectSpace;
  mList: TStringList;
  mBO, mUnit, mEAN: TNxCustomBusinessObject;
  mUnits, mEANs: TNxCustomBusinessMonikerCollection;
  mStrEAN: String;
  mChanged: Boolean;
  i,j: Integer;
begin
  mSite:=Sender.Site;
  mOS:=mSite.BaseObjectSpace;
  mList:=TStringList.Create;
  try
    TBusRollSiteForm(mSite).List.GetSelectedId(mList);
    if mList.Count = 0 then Exit;

    mStrEAN:=Trim(InputBox('Smazání EANu', 'Zadejte přesný EAN ke smazání:', '', mSite));
    if NxIsBlankEx(mStrEAN) then Exit;

    WaitWin.StartProgress('Mažu zadaný EAN', '', mList.Count);
    try
      for i:=0 to mList.Count - 1 do begin
        mBO:=mOS.CreateObject(Class_StoreCard);
        try
          mBO.Load(mList[i], nil);
          mChanged:=False;
          mUnits:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('StoreUnits'));
          if mUnits.Count > 0 then begin
            mUnit:=mUnits.BusinessObject[0];
            mEANs:=mUnit.GetLoadedCollectionMonikerForFieldCode(mUnit.GetFieldCode('StoreEANs'));
            for j:=mEANs.Count - 1 downto 0 do begin
              mEAN:=mEANs.BusinessObject[j];
              if mEAN.GetFieldValueAsString('EAN') = mStrEAN then begin
                mEAN.MarkForDelete;
                mChanged:=True;
              end;
            end;
          end;
          if mChanged then mBO.Save;
        finally
          mBO.Free;
        end;
        WaitWin.StepIt;
      end;
    finally
      WaitWin.Stop;
    end;
    TBusRollSiteForm(mSite).RefreshData;
  finally
    mList.Free;
  end;
end;

begin
end.