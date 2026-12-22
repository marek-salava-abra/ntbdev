procedure InitSite_Hook(Self: TSiteForm);
var
  mACtion: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '#Přidání řádku#';
  mAction.Hint := 'Přidání řádku a aktualizace datasetu';
  mAction.Category := 'tabDetail';
  mAction.ShortCut:=TextToShortCut('ctrl+q');
  mAction.OnExecute := @MyPrompt;
end;
//2902915000879
procedure MyPrompt(Sender: TComponent);
var
  mSite: TDynSiteForm;
  mControl: TControl;
  mBO, mRow: TNxCustomBusinessObject;
  mOS: TNxCustomObjectSpace;
  mDataset: TNxRowsObjectDataSet;
  mUnitCollection:TNxCustomBusinessMonikerCollection;
  mForm: TForm;
  mBaseCode, mPlu, mStoreCard_ID, mTemp, mUnitCode, mStore_ID, mDivision_ID: string;
  mStartPos, mEndPos, mPrefix, mRowType: Integer;
  mUnitValue: Extended;
begin
  mSite := TComponent(Sender).DynSite;
  mOS := mSite.BaseObjectSpace;
  mBO := TDynSiteForm(mSite).CurrentObject;

  if not TDynSiteForm(mSite).Edit then
  begin
    NxShowSimpleMessage('Nejste ve stavu editace, řádky nepůjde vložit.', mSite);
    Exit;
  end;

  if GetPlu(mSite, mBaseCode) then
  begin
    if mBaseCode='' then exit;
    mPrefix := StrToInt(LeftStr(mBaseCode, 2));
    mTemp := LeftStr(mBaseCode, 6);
    mPlu := inttostr(StrToInt(RightStr(mTemp, 4)));
    mTemp := RightStr(mBaseCode, 6);
    mTemp:= LeftStr(mTemp, 5);
    mUnitValue := StrToFloat(mTemp);
    mRowType:=3;
    //mDivision_ID:='';
    //mStore_ID:='';
    mStoreCard_ID := mOS.SQLSelectFirstAsString('SELECT Parent_ID FROM STOREUNITS WHERE PLU=' + mPlu, '');
    mUnitCode:= mOS.SQLSelectFirstAsString('SELECT code FROM STOREUNITS WHERE PLU='+ mPlu,'');
    If mPrefix = 29 then begin
      if mUnitCode = 'g' then begin
        Try
          mControl:= mSite.FindChildControl('tabRows.grdRows');
          mDataset := TNxRowsObjectDataSet(TMultiGrid(mControl).DataSource.DataSet);
          if Assigned(mDataset) then begin
            mDataSet.DisableControls;
            mRow := mDataSet.CreateBusinessObject;
            mRow.Prefill;
            mRow.SetFieldValueAsInteger('RowType',mRowType);
            mRow.SetFieldValueAsString('Store_Id','1000000101');
            mRow.SetFieldValueAsString('Storecard_Id',mStoreCard_ID);
            mRow.SetFieldValueAsString('Division_ID','1000000101');
            mRow.SetFieldValueAsString('QUnit',mUnitCode);
            mRow.SetFieldValueAsFloat('UnitQuantity', mUnitValue);
          end;
        finally
          TDynSiteForm(mSite).ActiveDataSet.UpdateFields;
          mDataset.RefreshAndRestoreLastSelectedItem;
          mDataSet.EnableControls;
        end;
      End
      else begin
        NxShowSimpleMessage('Jednotka není gram (g)!'+#13#10+'Použitá jednotka: '+mUnitCode,mSite);
        Exit;
      end;
    end
    else begin
      if mUnitCode = 'ks' then begin
        Try
          mControl:= mSite.FindChildControl('tabRows.grdRows');
          mDataset := TNxRowsObjectDataSet(TMultiGrid(mControl).DataSource.DataSet);
          if Assigned(mDataset) then begin
            mDataSet.DisableControls;
            mRow := mDataSet.CreateBusinessObject;
            mRow.Prefill;
            mRow.SetFieldValueAsInteger('RowType',mRowType);
            mRow.SetFieldValueAsString('Store_Id',mStore_ID);
            mRow.SetFieldValueAsString('Storecard_Id',mStoreCard_ID);
            mRow.SetFieldValueAsString('Division_ID',mDivision_ID);
            mRow.SetFieldValueAsString('QUnit',mUnitCode);
            mRow.SetFieldValueAsFloat('Quantity', mUnitValue);
          end;
        finally
          TDynSiteForm(mSite).ActiveDataSet.UpdateFields;
          mDataset.RefreshAndRestoreLastSelectedItem;
          mDataSet.EnableControls;
        end;
      end
      else begin
        NxShowSimpleMessage('Jednotka není kus (ks)!'+#13#10+'Použitá jednotka: '+mUnitCode,mSite);
        Exit;
      end;
    end;
  end;
end;


function GetPlu(var Adynsite: TDynSiteForm; var ABaseCode: string): Boolean;
var
  mForm: TForm;
  mBaseCodeEdit: TEdit;
  mButOK: TButton;
  mResult: Integer;
begin
  mForm := TForm.Create(Adynsite);
  try
    mForm.Left := 300;
    mForm.Top := 300;
    mForm.Width := 250;
    mForm.Height := 77;
    mForm.Caption := 'Naskenujte čárový kód';

    mBaseCodeEdit := TEdit.Create(mForm);
    mBaseCodeEdit.Name := 'mBaseCodeEdit';
    mBaseCodeEdit.Width := 222;
    mBaseCodeEdit.Top := 8;
    mBaseCodeEdit.Left := 8;
    mBaseCodeEdit.Text := '';
    mForm.InsertControl(mBaseCodeEdit);

    mButOk := TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'Ok';
    mButOk.Top := 250;
    mButOk.Left := 90;
    mButOk.Height := 25;
    mButOk.Width := 60;
    mButOk.Default := True;
    mButOk.Cancel := False;
    mButOk.ModalResult := mrOk;

    mResult := mForm.ShowModal(Adynsite);

    if mResult = mrOk then
    begin
      ABaseCode := mBaseCodeEdit.Text;
      Result := True;
    end
    else
      Result := False;
  finally
    mForm.Free;
  end;
end;

begin
end.