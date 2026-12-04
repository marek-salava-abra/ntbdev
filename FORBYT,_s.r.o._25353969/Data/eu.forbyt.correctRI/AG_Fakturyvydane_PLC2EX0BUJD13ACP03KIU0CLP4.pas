procedure OnMyExecute(Sender: TObject; Index: integer);
var
  mDynSite: TDynSiteForm;
  mO: TNxHeaderBusinessObject;
  mORow: TNxRowBusinessObject;
  mOSC, mRORow: TNxCustomBusinessObject;
  i, mPOSIndex: integer;
  ss, ss2: TStringList;
  s, mSCName: String;
  mDS: TDataSet;
  mGRows:TMultiGrid;
begin
  mDynSite := TDynSiteForm(NxFindSiteForm(TComponent(Sender)));
  if not Assigned(mDynSite) then begin
    NxShowSimpleMessage('Nenašel se objekt "TNxSiteform"!'#13#10'Nelze provést požadovaný úkol.',nil);
    exit;
  end;
  try
    ss := TStringList.Create;
    ss2 := TStringList.Create;
    case Index of
      0,1: begin
        mO := TNxHeaderBusinessObject(mDynSite.CurrentObject);
        if not Assigned(mO) or (mO.Rows.Count < 2) then begin
          NxShowSimpleMessage('Není co třídit.',mDynSite);
          exit;
        end;
        for i:=0 to mO.Rows.Count-1 do begin
          mORow := TNxRowBusinessObject(mO.Rows.BusinessObject[i]);
          mPOSIndex := mORow.GetFieldValueAsInteger('POSIndex');
          if NxIsEmptyOID(mORow.GetFieldValueAsString('ProvideRow_ID')) then
            mSCName := '_' + IntToStr(mPOSIndex)
          else begin
            mOSC := mORow.ObjectSpace.CreateObject(Class_BillOfDeliveryRow);
            mOSC.Load(mORow.GetFieldValueAsString('ProvideRow_ID'),nil);
            if NxIsEmptyOID(mOSC.GetFieldValueAsString('ProvideRow_ID')) then
             mSCName:= '_' + IntToStr(mPOSIndex)
            else begin
              mRORow:= mORow.ObjectSpace.CreateObject(Class_ReceivedOrderRow);
              mRORow.Load(mOSC.GetFieldValueAsString('ProvideRow_ID'),nil);
              mSCName:= NxRight('00000'+IntToStr(mRORow.GetFieldValueAsInteger('PosIndex')),5);
              NxShowSimpleMessage(mSCName,mDynSite);
            end;

            mOSC.Free;
          end;
          ss.Values[mSCName + mORow.OID] := mORow.OID + IntToStr(mPOSIndex);
        end;
        ss.Sort;
        for i:=0 to ss.Count-1 do begin
          s := Copy(ss.ValueFromIndex(i), 1, 10);
          ss2.Values[s] := IntToStr(i+1);
        end;
        for i:=0 to mO.Rows.Count-1 do begin
          mORow := TNxRowBusinessObject(mO.Rows.BusinessObject[i]);
          mORow.Position := StrToInt(ss2.Values[mORow.OID]);
        end;
        //mo.save;
        mGRows := TMultiGrid(NxFindChildControl(NxGetSiteAppForm(mDynSite), 'grdRows'));
        if Assigned(mGRows) then
            mGRows.DataSource.DataSet.Refresh;

        NxShowSimpleMessage('Seřazeno', mDynSite);

      end;
    end;
  finally
    ss.Free;
    ss2.Free;
  end;
end;

{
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
  mMAction.Hint := 'Řazení faktury dle OP';
  mMAction.Caption := 'Řazeni faktury';
  mMAction.Items.Add('Řazení Faktury');
  mMAction.Category := 'tabDetail';
  mMAction.OnExecuteItem := @onMyExecute;

end; }

begin
end.
