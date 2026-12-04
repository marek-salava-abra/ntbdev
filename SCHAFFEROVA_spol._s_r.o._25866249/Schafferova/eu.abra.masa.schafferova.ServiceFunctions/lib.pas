Procedure ChangeDataOnML(Sender:TComponent);
var
 mSite:TSiteForm;
 mStartDate, mEndDate, mDistance:Extended;
 mRole_ID, mOdbornost_ID, mCestovne_ID, mStore_ID, mMessage:string;
 mList:TStringList;
 i,j, k:integer;
 mBO, mRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mOS:TNxCustomObjectSpace;
 mCestovneExists: Boolean;
 mTDBGrid: TDBGrid;
 mDS: TNxCustomObjectDataSet;
begin
  mSite:= Sender.Site;
  mOS:= mSite.BaseObjectSpace;

  mCestovneExists:= false;

  mList:=TStringList.create;
  try

    if mSite.GetSiteCLSID = Site_ServiceDocuments then begin
      mTDBGrid:= TDBGrid(mSite.FindChildControl('grdAssemblyForms'));
      if Assigned(mTDBGrid) then begin
        mDS:= TNxCustomObjectDataSet(mTDBGrid.DataSource.DataSet);
        mList.Add(mDS.ActiveObject.OID);
      end else exit;
    end else
    begin
      TDynSiteForm(mSite).List.GetSelectedId(mList);
    end;

    if mList.count <= 0 then exit;

    if NxMessageBox('Dotaz', 'Přejete si změnit údaje na '+IntToStr(mlist.Count)+' montážních listech?', mdConfirm, mdbYesNo, 0, 0, False, Nil)= mrNo then exit;

    if not(GetDataForChange(msite, mStartDate,mEndDate,mRole_ID, mOdbornost_ID, mCestovne_ID, mDistance)) then exit;

    WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
    try
      for i:=0 to mList.count-1 do begin
        mBO:=mOS.CreateObject(Class_ServiceAssemblyForm);
        try
          try
            mBO.Load(mList.strings[i],nil);
            mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));

            if mStartDate>0 then mBO.SetFieldValueAsDateTime('StartDate$DATE',mStartDate);
            if mEndDate>0 then mBO.SetFieldValueAsDateTime('EndDate$DATE',mEndDate);
            if not(NxIsEmptyOID(mRole_ID)) then mBO.SetFieldValueAsString('ResponsibleRole_ID', mRole_ID);
            if mBO.GetFieldValueAsInteger('AssemblyState') = 0 then mBO.SetFieldValueAsInteger('AssemblyState', 1);

            for j:=0 to mrows.Count-1 do begin
              mRowBO:= mRows.BusinessObject[j];
              if not(NxIsEmptyOID(mRole_ID)) then mRowBO.SetFieldValueAsString('WorkerRole_ID', mRole_ID);
              if mRowBO.DifferentFromOriginal_1('WorkerRole_ID') then mRowBO.SetFieldValueAsString('Store_ID', mRowBO.GetFieldValueAsString('WorkerRole_ID.X_Store_ID'));
              if not(NxIsEmptyOID(mOdbornost_ID)) then mRowBO.SetFieldValueAsString('ServiceWorkCategory_ID', mOdbornost_ID);

              if not(NxIsEmptyOID(mCestovne_ID)) and (mDistance > 0) then begin
                if (mRowBO.GetFieldValueAsString('StoreCard_ID') in ['ATT3000101','MX34000101','NX34000101','YB15000101','ZB15000101','H7N4100101']) then begin
                  mRowBO.SetFieldValueAsString('StoreCard_ID', mCestovne_ID);
                  mRowBO.SetFieldValueAsFloat('WorkHoursPlanned', mDistance);
                  mCestovneExists:= True;
                end;
              end;
            end;

            if (mCestovneExists = false) and (not(NxIsEmptyOID(mCestovne_ID))) and (mDistance > 0) then begin
              mRowBO:= mRows.AddNewObject;
              mRowBO.SetFieldValueAsInteger('ItemType', 0);
              mRowBO.SetFieldValueAsString('ServiceWorkCategory_ID', mOdbornost_ID);
              mRowBO.SetFieldValueAsString('WorkerRole_ID',mRole_ID);
              mRowBO.SetFieldValueAsString('StoreCard_ID', mCestovne_ID);
              mRowBO.SetFieldValueAsString('Store_ID', mRowBO.GetFieldValueAsString('WorkerRole_ID.X_Store_ID'));
              mRowBO.SetFieldValueAsFloat('WorkHoursPlanned', mDistance);
              mRowBO.SetFieldValueAsInteger('ToInvoiceType', 0);
            end;

            mBO.save;
          except
            mMessage:=mMessage+#13#13+mBO.DisplayName+#13#10+ExceptionMessage;
          end;
        finally
          mBO.free;
        end;
        WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(j));
        WaitWin.StepIt;
      end;
      NxShowSimpleMessage('Dokončeno a níže vypsané chyby '+mMessage,mSite);
    finally
      WaitWin.Stop;
    end;
  finally
    mList.Free;
  end;
end;


Function GetDataForChange(var ASite : TSiteform; var aStartDate: extended; var aEndDate:Extended; var aRole_ID:string; var AOdbornost_ID, ACestovne_ID: string; var ADistance: Extended):Boolean;
var
    mLabel, mCbCCRole, mCbCCOdbornost, mCbCCCestovne: TLabel;
    mButOk, mButCancel : TButton;
    mResult, mCount : integer;
    mForm : TForm;
    mCbRole, mCbOdbornost, mCbCestovne: TRollComboEdit;
    mDateFrom, mDateTo:TDateTimeEdit;
    mEditKm: TNumEdit;
    mOS: TNxCustomObjectSpace;
    mAllowed: TStringList;
const
    FIELD_WIDTH = 150;  // Adjusted width
    LABEL_WIDTH = 120;
    SPACING = 10;
begin
 if ASite <> nil then begin
    mOS := ASite.BaseObjectSpace;
    mAllowed := TStringList.Create;
    mOS.SQLSelect('Select SecurityRole_ID from ServiceWorkSpaces2', mAllowed);
    Result := False;
    mCount := 0;
    mForm := TForm.Create(ASite);
    mForm.Width := 600;  // Adjusted width
    mForm.Position := poScreenCenter;
    mForm.Caption := 'Údaje pro změnu na ML:';
    mForm.OnCloseQuery := @OnFormCloseAction;

    // Datum počátku
    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Datum počátku:';
    mLabel.Top := (mCount * 30) + SPACING;
    mLabel.Left := SPACING;
    mLabel.Width := LABEL_WIDTH;

    mDateFrom := TDateTimeEdit.Create(mForm);
    mDateFrom.Left := LABEL_WIDTH + (SPACING * 2);
    mDateFrom.Top := (mCount * 30) + SPACING;
    mDateFrom.Width := FIELD_WIDTH;
    mDateFrom.Kind := dtekDateTime;
    mDateFrom.DateTime := aStartDate;
    mDateFrom.Parent := mForm;

    mCount := mCount + 1;

    // Datum konce
    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Datum konce:';
    mLabel.Top := (mCount * 30) + SPACING;
    mLabel.Left := SPACING;
    mLabel.Width := LABEL_WIDTH;

    mDateTo := TDateTimeEdit.Create(mForm);
    mDateTo.Left := LABEL_WIDTH + (SPACING * 2);
    mDateTo.Top := (mCount * 30) + SPACING;
    mDateTo.Width := FIELD_WIDTH;
    mDateTo.Kind := dtekDateTime;
    mDateTo.DateTime := aEndDate;
    mDateTo.Parent := mForm;

    mCount := mCount + 1;

    // Role
    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Role:';
    mLabel.Top := (mCount * 30) + SPACING;
    mLabel.Left := SPACING;
    mLabel.Width := LABEL_WIDTH;

    mCbRole := TRollComboEdit.Create(mForm);
    mCbRole.Parent := mForm;
    mCbRole.ClassID := Roll_SecurityRoles;
    mCbRole.Complete := True;
    mCbRole.Prefilling := pmNone;
    mCbRole.TextField := 'ShortName';
    mCbRole.Top := (mCount * 30) + SPACING;
    mCbRole.Left := LABEL_WIDTH + (SPACING * 2);
    mCbRole.Width := FIELD_WIDTH;
    mCbRole.Parameters.Add('_Allowed=' + mAllowed.DelimitedText);
    mCount := mCount + 1;

    // Odbornost
    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Odbornost:';
    mLabel.Top := (mCount * 30) + SPACING;
    mLabel.Left := SPACING;
    mLabel.Width := LABEL_WIDTH;

    mCbOdbornost := TRollComboEdit.Create(mForm);
    mCbOdbornost.Parent := mForm;
    mCbOdbornost.ClassID := Roll_ServiceWorkCategories;
    mCbOdbornost.Complete := True;
    mCbOdbornost.Prefilling := pmNone;
    mCbOdbornost.TextField := 'Name';
    mCbOdbornost.Top := (mCount * 30) + SPACING;
    mCbOdbornost.Left := LABEL_WIDTH + (SPACING * 2);
    mCbOdbornost.Width := FIELD_WIDTH;
    mCount := mCount + 1;

    // Cestovné
    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Servisní výjezd:';
    mLabel.Top := (mCount * 30) + SPACING;
    mLabel.Left := SPACING;
    mLabel.Width := LABEL_WIDTH;

    mCbCestovne := TRollComboEdit.Create(mForm);
    mCbCestovne.Parent := mForm;
    mCbCestovne.ClassID := Roll_StoreCards;
    mCbCestovne.Complete := True;
    mCbCestovne.Prefilling := pmNone;
    mCbCestovne.TextField := 'Name';
    mCbCestovne.Top := (mCount * 30) + SPACING;
    mCbCestovne.Left := LABEL_WIDTH + (SPACING * 2);
    mCbCestovne.Width := FIELD_WIDTH;
    //mCbCestovne.Parameters.Add('_Allowed=ATT3000101,MX34000101,NX34000101,YB15000101,ZB15000101,H7N4100101');
    mCbCestovne.Parameters.Add('_Allowed=GIW4100101,HIW4100101,EIW4100101,FIW4100101,IIW4100101');
    mCount := mCount + 1;

    // Kilometry
    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Počet km:';
    mLabel.Top := (mCount * 30) + SPACING;
    mLabel.Left := SPACING;
    mLabel.Width := LABEL_WIDTH;

    mEditKm := TNumEdit.Create(mForm);
    mEditKm.Parent := mForm;
    mEditKm.Left := LABEL_WIDTH + (SPACING * 2);
    mEditKm.Top := (mCount * 30) + SPACING;
    mEditKm.Width := FIELD_WIDTH;
    mCount := mCount + 1;

    // Buttons
    mButOk := TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Default := True;
    mButOk.Top := (mCount * 30) + SPACING;
    mButOk.Left := 300;
    mButOk.Height := 28;
    mButOk.Width := 80;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := (mCount * 30) + SPACING;
    mButCancel.Left := 400;
    mButCancel.Height := 28;
    mButCancel.Width := 80;
    mButCancel.ModalResult := 2;

    mForm.Height := (mCount * 30) + 100;

    mResult := mForm.ShowModal(ASite);
    if mResult = 1 then begin
         Result := True;
         aStartDate := mDateFrom.DateTime;
         aEndDate := mDateTo.DateTime;
         aRole_ID := mCbRole.DataText;
         aOdbornost_ID := mCbOdbornost.DataText;
         aCestovne_ID := mCbCestovne.DataText;
         ADistance := mEditKm.Value;
     end;
    mForm.Free;
  end;
end;


{
Function GetDataForChange(var ASite : TSiteform; var aStartDate: extended; var aEndDate:Extended; var aRole_ID:string):Boolean;
var
    mLabel, mCbCCRole: TLabel;
    mButOk, mButCancel : TButton;
    mResult, mCount : integer;
    mForm : TForm;
    mCbRole: TRollComboEdit;
    mDateFrom, mDateTo:TDateTimeEdit;
    mOS:TNxCustomObjectSpace;
    mAllowed:TStringList;
 begin
 if ASite <> nil then begin
    mOS:=ASite.BaseObjectSpace;
    mAllowed:=TStringList.Create;
    mOS.SQLSelect('Select SecurityRole_ID from ServiceWorkSpaces2',mAllowed);
    Result:=False;
    mCount:=0;
    mForm:= TForm.Create(ASite);
    mForm.Width:= 510;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Údaje pro změnu na ML:';
    mForm.OnCloseQuery:= @OnFormCloseAction;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Datum počátku:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mDateFrom := TDateTimeEdit.Create(mForm);
    mDateFrom.Left := 140;
    mDateFrom.Top := (mCount*25)+10;
    mDateFrom.Width := 80;
    mDateFrom.Kind := dtekDateTime;
    mDateFrom.DateTime := aStartDate;
    mDateFrom.Parent := mForm;

    mCount:= mCount+1;

    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Datum konce:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mDateTo := TDateTimeEdit.Create(mForm);
    mDateTo.Left := 140;
    mDateTo.Top := (mCount*25)+10;
    mDateTo.Width := 80;
    mDateTo.Kind := dtekDateTime;
    mDateTo.DateTime := aEndDate;
    mDateTo.Parent := mForm;

    mCount:= mCount+1;



    mLabel := TLabel.Create(mForm);
    mLabel.Parent := mForm;
    mLabel.Caption := 'Role:';
    mLabel.Top := (mCount*25)+12;
    mLabel.Left := 17;
    mLabel.Height := 13;
    mLabel.Width := 100;
    mLabel.Font.Size := 10;

    mCbCCRole:= TLabel.Create(mForm);
    mCbCCRole.Parent:= mForm;
    mCbCCRole.Left:= 236;
    mCbCCRole.Top:= (mCount*25)+12;
    mCbCCRole.Width:= 255;

    mCbRole:= TRollComboEdit.Create(mForm);
    mCbRole.Parent:= mForm;
    mCbRole.ClassID:= Roll_SecurityRoles;
    mCbRole.Complete:= True;
    mCbRole.Prefilling:= pmNone;
    mCbRole.TextField:= 'ShortName';  // položka podle které se bude vyhledávat TPOperation_ID
    mCbRole.Top:= (mCount*25)+10;
    mCbRole.Left:= 140;
    mCbRole.Width:= 80;
    mCbRole.ConnectedControl:= mCbCCRole;
    mCbRole.ConnectedControlField:= 'Name';
    mCbRole.Parameters.Add('_Allowed=' + mAllowed.DelimitedText);
    mCount:= mCount+1;



    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Default := True;
    mButOk.Top := (mCount*25)+20;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := (mCount*25)+20;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;
    mForm.Height:= (mCount*25)+95;

    mResult := mForm.ShowModal(ASite);
    if mResult = 1 then begin
         Result:=True;
         aStartDate:=mDateFrom.DateTime;
         aEndDate:=mDateTo.DateTime;
         aRole_ID:=mCbRole.DataText;
     end;
    mForm.free;
  end;
end;
}


procedure OnFormCloseAction(Sender: TObject; var Action: TCloseAction);
begin
  if Action = caHide then TForm(Sender).ModalResult := mrCancel;
end;

begin
end.