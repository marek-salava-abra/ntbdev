uses 'eu.abra.alec.forbyt.SCImport.fce';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Vygenerovat EAN';
  mAction.Hint := 'Vygeneruje EAN';
  mAction.Category := 'tabList';
  mAction.OnExecute := @exeGenEAN;
end;

procedure exeGenEAN(Sender: TObject);
var
  mSite: TSiteForm;
  mBO : TNxCustomBusinessObject;
  mMainUnitCode : string;
  mUnits : TNxCustomBusinessMonikerCollection;
  i,a : integer;
  mUnit : TNxCustomBusinessObject;
  mEAN : string;
  mIDs: TStringList;
  mOS: TNxCustomObjectSpace;
begin
  if Sender is TComponent then begin
    try
      mSite := TComponent(Sender).Site;
      mOS := mSite.SiteContext.GetObjectSpace;
      mIDs:= TStringList.Create;
      //mBO := TBusRollSiteForm(mSite).CurrentObject;
      TBusRollSiteForm(mSite).List.GetSelectedId(mIDs);
      mBO:= mOS.CreateObject(Class_StoreCard);
      for a:= 0 to mIDS.Count - 1 do begin
        mBO.Load(mIDS.Strings[a],nil);
        if NxIsBlank(mBO.GetFieldValueAsString('EAN')) then begin
          mMainUnitCode := mBO.GetFieldValueAsString('MainUnitCode');
          mUnits := mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('StoreUnits'));
          for i := 0 to mUnits.count - 1 do begin
            mUnit := mUnits.BusinessObject[i];
            if mUnit.GetFieldValueAsString('Code') = mMainUnitCode then begin
              mEAN := GetLatestEAN(mOS, '8591034', 13); //GenIntEan_v2(mBO, '8591034');
              mUnit.SetFieldValueAsString('EAN', mEAN);
            end;
          end;
          mBO.Save;
        end;
      end;
      TBusRollSiteForm(mSite).RefreshData;
    Except
      ShowMessage('Vyskytla se chyba: '+ ExceptionMessage + ' Vygenerovaný EAN: '+mEAN);
      mBO.Free;
      mUnit.Free;
      mIDs.Free;
    end;
  end;
  mBO.Free;
  mUnit.Free;
  mIDs.Free;
end;


begin
end.