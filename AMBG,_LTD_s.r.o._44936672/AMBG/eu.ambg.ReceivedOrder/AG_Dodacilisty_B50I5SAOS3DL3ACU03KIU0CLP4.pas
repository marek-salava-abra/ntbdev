procedure OnMyExecute(Sender: TObject; Index: integer);
var
  mDynSite: TDynSiteForm;
  mO: TNxHeaderBusinessObject;
  mORow: TNxRowBusinessObject;
  mOSC, mBO: TNxCustomBusinessObject;
  i, j, mPOSIndex: integer;
  ss, ss2, mBOList: TStringList;
  s, mSCName: String;
  mDS: TDataSet;
begin
  mDynSite := TDynSiteForm(NxFindSiteForm(TComponent(Sender)));
  if not Assigned(mDynSite) then begin
    NxShowSimpleMessage('Nenašel se objekt "TNxSiteform"!'#13#10'Nelze provést požadovaný úkol.',nil);
    exit;
  end;
  mBOList:=TStringList.create;
  mDynSite.List.GetSelectedId(mBOList);
  for j:=0 to mBOList.Count-1 do begin
   mBO:=mDynSite.BaseObjectSpace.CreateObject(Class_BillOfDelivery);
   mBO.Load(mBOList.strings[j],nil);
  try
    ss := TStringList.Create;
    ss2 := TStringList.Create;
    case Index of
      0,1: begin
        mO := TNxHeaderBusinessObject(mBO);
        if not Assigned(mBO) or (mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows')).Count < 2) then begin
          NxShowSimpleMessage('Není co třídit.',mDynSite);
          exit;
        end;
        for i:=0 to mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows')).Count-1 do begin
          mORow := TNxRowBusinessObject(mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows')).BusinessObject[i]);
          mPOSIndex := mORow.GetFieldValueAsInteger('POSIndex');
          if NxIsEmptyOID(mORow.GetFieldValueAsString('StoreCard_ID')) then
            mSCName := '_' + IntToStr(mPOSIndex)
          else begin
            mOSC := mORow.GetMonikerForFieldCode(mORow.GetFieldCode('StoreCard_ID')).BusinessObject;
            mSCName := mOSC.GetFieldValueAsString('Code');
          end;
          ss.Values[mSCName + mORow.OID] := mORow.OID + IntToStr(mPOSIndex);
        end;
        ss.Sort;
        for i:=0 to ss.Count-1 do begin
          s := Copy(ss.ValueFromIndex(i), 1, 10);
          ss2.Values[s] := IntToStr(i+1);
        end;
        for i:=0 to mO.Rows.Count-1 do begin
          mORow := TNxRowBusinessObject(mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows')).BusinessObject[i]);
          mORow.Position := StrToInt(ss2.Values[mORow.OID]);
        end;
        mBO.save;


      end;
    end;
  finally
    ss.Free;
    ss2.Free;
  end;
  mbo.Free;

  end;
  TDynSiteForm(mDynSite).RefreshData;
  NxShowSimpleMessage('Seřazeno', mDynSite);
end;


procedure InitSite_Hook(Self: TSiteForm);
var
  mMAction: TMultiAction;

  i: integer;
  mUser : TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;


  mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Hint := 'Řazení dodacího listu';
  mMAction.Caption := 'Řazeni DL';
  mMAction.Items.Add('Řazení DL');
  mMAction.Category := 'tabList';
  mMAction.OnExecuteItem := @onMyExecute;

end;

begin
end.
