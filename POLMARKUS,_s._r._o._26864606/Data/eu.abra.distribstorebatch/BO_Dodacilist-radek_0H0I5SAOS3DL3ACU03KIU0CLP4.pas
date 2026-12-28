uses 'eu.abra.distribstorebatch.fce';

const
  cSQL = 'SELECT sb.Name,sb.expirationdate$date, ssb.quantity, sb.ID FROM StoreBatches sb left join storesubbatches ssb on sb.id=ssb.storebatch_id '+
         'WHERE sb.StoreCard_ID like ''%s'' and ssb.store_id=''%s'' and ssb.quantity>0 order by sb.expirationdate$date, sb.name';
  
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
Var
 mStoreCardBO:TNxCustomBusinessObject;
 mSToreBatchList:TStringList;
 i: Integer;
 mName:String;
begin
  //if (NxGetActualUserID_1(self)='SUPER00000') or (NxGetActualUserID_1(self)='3100000101')  or (NxGetActualUserID_1(self)='2100000101')   or (NxGetActualUserID_1(self)='1C00000101') then begin
   //   if (NxGetActualUserID_1(self)='1C00000101') then begin
      if (AFieldCode=self.GetFieldCode('StoreCard_ID')) and (AValue.AsString<>AOriginalValue.AsString) then begin
        if not(NxIsEmptyOID(self.GetFieldValueAsString('StoreCard_ID')))  and not(self.GetFieldValueAsBoolean('U_inserted')) then begin
        //self.SetFieldValueAsFloat('quantity',1);
        //self.save;
          mStoreCardBO:=Self.ObjectSpace.CreateObject(Class_StoreCard);
          mStoreCardBO.Load(self.GetFieldValueAsString('StoreCard_ID'),nil);
          mName:=mStoreCardBO.GetFieldValueAsString('Name');
          if mStoreCardBO.GetFieldValueAsInteger('Category')=2 then begin
             mSToreBatchList:=Tstringlist.Create;
             self.ObjectSpace.SQLSelect(Format(cSQL, [self.GetFieldValueAsString('StoreCard_ID'),self.GetFieldValueAsString('Store_ID')]), mSToreBatchList);
             if mSToreBatchList.Count>0 then begin
             StorebatchesQuantity(self.ObjectSpace,self,self.GetFieldValueAsString('StoreCard_ID'),self.GetFieldValueAsString('Store_ID'),self.GetFieldValueAsString('Division_ID'), mName);
             End
             else begin
              self.SetFieldValueAsString('X_Storebatch_ID',NxtokenR(mSToreBatchList.Strings[0],';'));
             end;

          end;
        end;
      end;
  // end;
end;


Function StorebatchesQuantity(AOS:TNxCustomObjectSpace;ABO:TNxCustomBusinessObject;AStoreCard_ID:String;AStore_ID:String;ADivision_ID:String; aName:String):TStringList;

 var
  mForm: TForm;
  mSite:TSiteForm;
  mLab: TLabel;
  mEd0, mEd1, med2, med3, med4, med5, med6, med7, med8, med9, med10, med11: TNumEdit;
  mResult: integer;
  mBut: TButton;
  j, k: integer;
  msblist:TStringList;
  mHeader:TNxHeaderBusinessObject;
  mRow:TNxCustomBusinessObject;
  mDataSet: TDataSet;
  mCollDRB: TNxCustomBusinessMonikerCollection;
  mID_SB:String;
begin
  mForm := TForm.Create(Nil);
  msite:=NxFindSiteForm(mForm);

  try
    msblist:=TStringList.create;
    AOS.SQLSelect(Format(cSQL, [AstoreCard_ID, AStore_ID]), mSbList);
    k:=msblist.count;
    mForm.Caption := 'Šarže pro '+aName;
    mForm.FormStyle := fsStayOnTop;
    mForm.BorderStyle := bsDialog;
    mForm.Width := 450;
    mForm.Height := 90+msblist.count*25;
    mForm.Scaled := False;
    mForm.Position := poScreenCenter;
    med0:= TNumEdit.Create(mForm);
    med1:= TNumEdit.Create(mForm);
    med2:= TNumEdit.Create(mForm);
    med3:= TNumEdit.Create(mForm);
    med4:= TNumEdit.Create(mForm);
    med5:= TNumEdit.Create(mForm);
    med6:= TNumEdit.Create(mForm);
    med7:= TNumEdit.Create(mForm);
    med8:= TNumEdit.Create(mForm);
    med9:= TNumEdit.Create(mForm);
    med10:= TNumEdit.Create(mForm);
    med11:= TNumEdit.Create(mForm);
    for j:=0 to mSBList.count-1 do begin
    
    mLab := TLabel.Create(mForm);
    mLab.Left := 10;
    mLab.Top := 10+j*25;
    mLab.Caption := NxToken(msblist.strings[j],';');

    mLab.Parent := mForm;
    mLab := TLabel.Create(mForm);
    mLab.Left := 110;
    mLab.Top := 10+j*25;
    mLab.Caption := DateTimeToStr(StrToFloat(NxToken(msblist.strings[j],';')));
    mLab.Parent := mForm;
    mLab := TLabel.Create(mForm);
    mLab.Left := 210;
    mLab.Top := 10+j*25;
    mLab.Caption := NxToken(msblist.strings[j],';');
    mLab.Parent := mForm;

    if j=0 then begin
    //med0:= TNumEdit.Create(mForm);
    med0.Left:= 310;
    med0.Top := 6+j*25;
    med0.Width := 100;
    med0.Parent := mForm;
    end;
    if j=1 then begin
    //med1:= TNumEdit.Create(mForm);
    med1.Left:= 310;
    med1.Top := 6+j*25;
    med1.Width := 100;
    med1.Parent := mForm;
    end;
    if j=2 then begin
    //med2:= TNumEdit.Create(mForm);
    med2.Left:= 310;
    med2.Top := 6+j*25;
    med2.Width := 100;
    med2.Parent := mForm;
    end;
    if j=3 then begin
    //med3:= TNumEdit.Create(mForm);
    med3.Left:= 310;
    med3.Top := 6+j*25;
    med3.Width := 100;
    med3.Parent := mForm;
    end;
    if j=4 then begin
    //med4:= TNumEdit.Create(mForm);
    med4.Left:= 310;
    med4.Top := 6+j*25;
    med4.Width := 100;
    med4.Parent := mForm;
    end;
    if j=5 then begin
    //med5:= TNumEdit.Create(mForm);
    med5.Left:= 310;
    med5.Top := 6+j*25;
    med5.Width := 100;
    med5.Parent := mForm;
    end;
    if j=6 then begin
    //med6:= TNumEdit.Create(mForm);
    med6.Left:= 310;
    med6.Top := 6+j*25;
    med6.Width := 100;
    med6.Parent := mForm;
    end;
    if j=7 then begin
    //med7:= TNumEdit.Create(mForm);
    med7.Left:= 310;
    med7.Top := 6+j*25;
    med7.Width := 100;
    med7.Parent := mForm;
    end;
    if j=8 then begin
    //med8:= TNumEdit.Create(mForm);
    med8.Left:= 310;
    med8.Top := 6+j*25;
    med8.Width := 100;
    med8.Parent := mForm;
    end;
    if j=9 then begin
    //med9:= TNumEdit.Create(mForm);
    med9.Left:= 310;
    med9.Top := 6+j*25;
    med9.Width := 100;
    med9.Parent := mForm;
    end;
    if j=10 then begin
    //med10:= TNumEdit.Create(mForm);
    med10.Left:= 310;
    med10.Top := 6+j*25;
    med10.Width := 100;
    med10.Parent := mForm;
    end;
    if j=11 then begin
    //med11:= TNumEdit.Create(mForm);
    med11.Left:= 310;
    med11.Top := 6+j*25;
    med11.Width := 100;
    med11.Parent := mForm;
    end;
    
    
    end;
    
    CreateButton(mForm, mForm, 10+msblist.count*25, 20, 70, 25, 'OK', 1);
    CreateButton(mForm, mForm, 10+msblist.count*25, 120, 70, 25, 'Cancel', 2);

    mResult := mForm.Showmodal(msite);
    if mResult = 1 then

      if (med0.Value>0) and (ABO.GetFieldValueAsFloat('Quantity')=0) then begin
       ABO.SetFieldValueAsFloat('Quantity', mEd0.Value);
        if NxCheckBit(ABO.State, osNew) then begin
            mID_SB := NxTokenR(msblist.Strings[0],';');
            if not NxIsEmptyOID(mID_SB) then begin
            mCollDRB := ABO.GetCollectionMonikerForFieldCode(ABO.GetFieldCode('DocRowBatches'));
            if mCollDRB.Count = 0 then // pouze když není připojena žádná šarže
                with mCollDRB.AddNewObject do begin
                SetFieldValueAsBoolean('NewBatch', False);
                SetFieldValueAsString('StoreBatch_ID', mID_SB);
                SetFieldValueAsFloat('Quantity', ABO.GetFieldValueAsFloat('Quantity'));
                SetFieldValueAsString('QUnit', ABO.GetFieldValueAsString('QUnit'));
              end;
            end;
       end;
       //ABO.SetFieldValueAsString('X_StoreBatch_ID',NxTokenR(msblist.Strings[0],';'));
       ABO.SetFieldValueAsBoolean('U_inserted',True);
      end;
      if  (med1.value>0) and (ABO.GetFieldValueAsFloat('Quantity')=0) then begin
       ABO.SetFieldValueAsFloat('Quantity', mEd1.Value);
       if NxCheckBit(ABO.State, osNew) then begin
            mID_SB := NxTokenR(msblist.Strings[1],';');
            if not NxIsEmptyOID(mID_SB) then begin
            mCollDRB := ABO.GetCollectionMonikerForFieldCode(ABO.GetFieldCode('DocRowBatches'));
            if mCollDRB.Count = 0 then // pouze když není připojena žádná šarže
                with mCollDRB.AddNewObject do begin
                SetFieldValueAsBoolean('NewBatch', False);
                SetFieldValueAsString('StoreBatch_ID', mID_SB);
                SetFieldValueAsFloat('Quantity', ABO.GetFieldValueAsFloat('Quantity'));
                SetFieldValueAsString('QUnit', ABO.GetFieldValueAsString('QUnit'));
              end;
            end;
       end;
       //ABO.SetFieldValueAsString('X_StoreBatch_ID',NxTokenR(msblist.Strings[1],';'));
       ABO.SetFieldValueAsBoolean('U_inserted',True);
      end
      else if (med1.Value>0) and not( (ABO.GetFieldValueAsFloat('Quantity')=0)) then begin
        mID_SB := NxTokenR(msblist.Strings[1],';');
        mHeader:=TNxHeaderBusinessObject(abo.GetMonikerForFieldCode(abo.GetFieldCode('parent_id')).BusinessObject);
        mrow:=mHeader.Rows.AddNewObject;
        mrow.Prefill;
        mrow.SetFieldValueAsBoolean('U_inserted',True);
        mrow.SetFieldValueAsInteger('RowType',3);
        mrow.SetFieldValueAsString('Store_ID',AStore_ID);
        mrow.SetFieldValueAsString('StoreCard_ID',AStoreCard_ID);
        mrow.SetFieldValueAsFloat('Quantity',med1.Value);
        mCollDRB:= mrow.GetCollectionMonikerForFieldCode(mrow.GetFieldCode('DocRowBatches'));
        if mCollDRB.Count = 0 then // pouze když není připojena žádná šarže
                with mCollDRB.AddNewObject do begin
                SetFieldValueAsBoolean('NewBatch', False);
                SetFieldValueAsString('StoreBatch_ID', mID_SB);
                SetFieldValueAsFloat('Quantity', mrow.GetFieldValueAsFloat('Quantity'));
                SetFieldValueAsString('QUnit', mrow.GetFieldValueAsString('QUnit'));
              end;
        //mrow.SetFieldValueAsString('X_StoreBatch_ID',NxTokenR(msblist.Strings[1],';'));
        mrow.SetFieldValueAsString('Division_ID',ADivision_ID);
        validateobject(mrow);
         if GlobParams.ParamExist('KAMADatasetPointer') then
        begin
          mDataSet := TDataSet(GlobParams.ParamByName('KAMADatasetPointer').AsInteger);
          if mDataSet <> nil then
            begin
              mDataSet.Refresh;
              mDataSet.Resync(rmCenter);
            end;
         end;
       End
      else begin
        if GlobParams.ParamExist('KAMADatasetPointer') then
        begin
          mDataSet := TDataSet(GlobParams.ParamByName('KAMADatasetPointer').AsInteger);

         end;
        //RefreshDataset(TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnRows')), 'grdRows')));
      end;
      if (med2.value>0) and (ABO.GetFieldValueAsFloat('Quantity')=0) then begin
       ABO.SetFieldValueAsFloat('Quantity', mEd2.Value);
       if NxCheckBit(ABO.State, osNew) then begin
            mID_SB := NxTokenR(msblist.Strings[2],';');
            if not NxIsEmptyOID(mID_SB) then begin
            mCollDRB := ABO.GetCollectionMonikerForFieldCode(ABO.GetFieldCode('DocRowBatches'));
            if mCollDRB.Count = 0 then // pouze když není připojena žádná šarže
                with mCollDRB.AddNewObject do begin
                SetFieldValueAsBoolean('NewBatch', False);
                SetFieldValueAsString('StoreBatch_ID', mID_SB);
                SetFieldValueAsFloat('Quantity', ABO.GetFieldValueAsFloat('Quantity'));
                SetFieldValueAsString('QUnit', ABO.GetFieldValueAsString('QUnit'));
              end;
            end;
       end;
       //ABO.SetFieldValueAsString('X_StoreBatch_ID',NxTokenR(msblist.Strings[2],';'));
       ABO.SetFieldValueAsBoolean('U_inserted',True);
      end
      else if (med2.value>0)  and not((ABO.GetFieldValueAsFloat('Quantity')=0)) then begin
        mID_SB := NxTokenR(msblist.Strings[2],';');
        mHeader:=TNxHeaderBusinessObject(abo.GetMonikerForFieldCode(abo.GetFieldCode('parent_id')).BusinessObject);
        mrow:=mHeader.Rows.AddNewObject;
        mrow.Prefill;
        mrow.SetFieldValueAsBoolean('U_inserted',True);
        mrow.SetFieldValueAsInteger('RowType',3);
        mrow.SetFieldValueAsString('Store_ID',AStore_ID);
        mrow.SetFieldValueAsString('StoreCard_ID',AStoreCard_ID);
        mrow.SetFieldValueAsFloat('Quantity',med2.Value);
        mCollDRB:= mrow.GetCollectionMonikerForFieldCode(mrow.GetFieldCode('DocRowBatches'));
        if mCollDRB.Count = 0 then // pouze když není připojena žádná šarže
                with mCollDRB.AddNewObject do begin
                SetFieldValueAsBoolean('NewBatch', False);
                SetFieldValueAsString('StoreBatch_ID', mID_SB);
                SetFieldValueAsFloat('Quantity', mrow.GetFieldValueAsFloat('Quantity'));
                SetFieldValueAsString('QUnit', mrow.GetFieldValueAsString('QUnit'));
              end;
        //mrow.SetFieldValueAsString('X_StoreBatch_ID',NxTokenR(msblist.Strings[2],';'));
        mrow.SetFieldValueAsString('Division_ID',ADivision_ID);
         validateobject(mrow);
         if GlobParams.ParamExist('KAMADatasetPointer') then
        begin
          mDataSet := TDataSet(GlobParams.ParamByName('KAMADatasetPointer').AsInteger);
          if mDataSet <> nil then
            begin
              mDataSet.Refresh;
              mDataSet.Resync(rmCenter);
            end;
         end;
      End
      else begin
        if GlobParams.ParamExist('KAMADatasetPointer') then
        begin
          mDataSet := TDataSet(GlobParams.ParamByName('KAMADatasetPointer').AsInteger);

         end;
        //RefreshDataset(TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnRows')), 'grdRows')));
      end;
      if (med3.value>0) and (ABO.GetFieldValueAsFloat('Quantity')=0) then begin
       ABO.SetFieldValueAsFloat('Quantity', mEd3.Value);
       if NxCheckBit(ABO.State, osNew) then begin
            mID_SB := NxTokenR(msblist.Strings[3],';');
            if not NxIsEmptyOID(mID_SB) then begin
            mCollDRB := ABO.GetCollectionMonikerForFieldCode(ABO.GetFieldCode('DocRowBatches'));
            if mCollDRB.Count = 0 then // pouze když není připojena žádná šarže
                with mCollDRB.AddNewObject do begin
                SetFieldValueAsBoolean('NewBatch', False);
                SetFieldValueAsString('StoreBatch_ID', mID_SB);
                SetFieldValueAsFloat('Quantity', ABO.GetFieldValueAsFloat('Quantity'));
                SetFieldValueAsString('QUnit', ABO.GetFieldValueAsString('QUnit'));
              end;
            end;
       end;
       //ABO.SetFieldValueAsString('X_StoreBatch_ID',NxTokenR(msblist.Strings[3],';'));
       ABO.SetFieldValueAsBoolean('U_inserted',True);
      end
      else if (med3.value>0) and not((ABO.GetFieldValueAsFloat('Quantity')=0)) then begin
        mID_SB := NxTokenR(msblist.Strings[3],';');
        mHeader:=TNxHeaderBusinessObject(abo.GetMonikerForFieldCode(abo.GetFieldCode('parent_id')).BusinessObject);
        mrow:=mHeader.Rows.AddNewObject;
        mrow.Prefill;
        mrow.SetFieldValueAsBoolean('U_inserted',True);
        mrow.SetFieldValueAsInteger('RowType',3);
        mrow.SetFieldValueAsString('Store_ID',AStore_ID);
        mrow.SetFieldValueAsString('StoreCard_ID',AStoreCard_ID);
        mrow.SetFieldValueAsFloat('Quantity',med3.Value);
        mCollDRB:= mrow.GetCollectionMonikerForFieldCode(mrow.GetFieldCode('DocRowBatches'));
        if mCollDRB.Count = 0 then // pouze když není připojena žádná šarže
                with mCollDRB.AddNewObject do begin
                SetFieldValueAsBoolean('NewBatch', False);
                SetFieldValueAsString('StoreBatch_ID', mID_SB);
                SetFieldValueAsFloat('Quantity', mrow.GetFieldValueAsFloat('Quantity'));
                SetFieldValueAsString('QUnit', mrow.GetFieldValueAsString('QUnit'));
              end;
       // mrow.SetFieldValueAsString('X_StoreBatch_ID',NxTokenR(msblist.Strings[3],';'));
        mrow.SetFieldValueAsString('Division_ID',ADivision_ID);
         validateobject(mrow);
         if GlobParams.ParamExist('KAMADatasetPointer') then
        begin
          mDataSet := TDataSet(GlobParams.ParamByName('KAMADatasetPointer').AsInteger);
          if mDataSet <> nil then
            begin
              mDataSet.Refresh;
              mDataSet.Resync(rmCenter);
            end;
         end;
      End
      else begin
        if GlobParams.ParamExist('KAMADatasetPointer') then
        begin
          mDataSet := TDataSet(GlobParams.ParamByName('KAMADatasetPointer').AsInteger);

         end;
        //RefreshDataset(TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnRows')), 'grdRows')));
      end;
      if (med4.value>0) and (ABO.GetFieldValueAsFloat('Quantity')=0) then begin
       ABO.SetFieldValueAsFloat('Quantity', mEd4.Value);
       if NxCheckBit(ABO.State, osNew) then begin
            mID_SB := NxTokenR(msblist.Strings[4],';');
            if not NxIsEmptyOID(mID_SB) then begin
            mCollDRB := ABO.GetCollectionMonikerForFieldCode(ABO.GetFieldCode('DocRowBatches'));
            if mCollDRB.Count = 0 then // pouze když není připojena žádná šarže
                with mCollDRB.AddNewObject do begin
                SetFieldValueAsBoolean('NewBatch', False);
                SetFieldValueAsString('StoreBatch_ID', mID_SB);
                SetFieldValueAsFloat('Quantity', ABO.GetFieldValueAsFloat('Quantity'));
                SetFieldValueAsString('QUnit', ABO.GetFieldValueAsString('QUnit'));
              end;
            end;
       end;
       //ABO.SetFieldValueAsString('X_StoreBatch_ID',NxTokenR(msblist.Strings[4],';'));
       ABO.SetFieldValueAsBoolean('U_inserted',True);
      end
      else if (med4.value>0) and not((ABO.GetFieldValueAsFloat('Quantity')=0)) then begin
        mID_SB := NxTokenR(msblist.Strings[4],';');
        mHeader:=TNxHeaderBusinessObject(abo.GetMonikerForFieldCode(abo.GetFieldCode('parent_id')).BusinessObject);
        mrow:=mHeader.Rows.AddNewObject;
        mrow.Prefill;
        mrow.SetFieldValueAsBoolean('U_inserted',True);
        mrow.SetFieldValueAsInteger('RowType',3);
        mrow.SetFieldValueAsString('Store_ID',AStore_ID);
        mrow.SetFieldValueAsString('StoreCard_ID',AStoreCard_ID);
        mrow.SetFieldValueAsFloat('Quantity',med4.Value);
        mCollDRB:= mrow.GetCollectionMonikerForFieldCode(mrow.GetFieldCode('DocRowBatches'));
        if mCollDRB.Count = 0 then // pouze když není připojena žádná šarže
                with mCollDRB.AddNewObject do begin
                SetFieldValueAsBoolean('NewBatch', False);
                SetFieldValueAsString('StoreBatch_ID', mID_SB);
                SetFieldValueAsFloat('Quantity', mrow.GetFieldValueAsFloat('Quantity'));
                SetFieldValueAsString('QUnit', mrow.GetFieldValueAsString('QUnit'));
              end;
        //mrow.SetFieldValueAsString('X_StoreBatch_ID',NxTokenR(msblist.Strings[4],';'));
        mrow.SetFieldValueAsString('Division_ID',ADivision_ID);
         validateobject(mrow);
         if GlobParams.ParamExist('KAMADatasetPointer') then
        begin
          mDataSet := TDataSet(GlobParams.ParamByName('KAMADatasetPointer').AsInteger);
          if mDataSet <> nil then
            begin
              mDataSet.Refresh;
              mDataSet.Resync(0);
            end;
         end;
      End
      else begin
        if GlobParams.ParamExist('KAMADatasetPointer') then
        begin
          mDataSet := TDataSet(GlobParams.ParamByName('KAMADatasetPointer').AsInteger);

         end;
        //RefreshDataset(TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnRows')), 'grdRows')));
      end;
      if  (med5.value>0) and (ABO.GetFieldValueAsFloat('Quantity')=0) then begin
       ABO.SetFieldValueAsFloat('Quantity', mEd5.Value);
       if NxCheckBit(ABO.State, osNew) then begin
            mID_SB := NxTokenR(msblist.Strings[5],';');
            if not NxIsEmptyOID(mID_SB) then begin
            mCollDRB := ABO.GetCollectionMonikerForFieldCode(ABO.GetFieldCode('DocRowBatches'));
            if mCollDRB.Count = 0 then // pouze když není připojena žádná šarže
                with mCollDRB.AddNewObject do begin
                SetFieldValueAsBoolean('NewBatch', False);
                SetFieldValueAsString('StoreBatch_ID', mID_SB);
                SetFieldValueAsFloat('Quantity', ABO.GetFieldValueAsFloat('Quantity'));
                SetFieldValueAsString('QUnit', ABO.GetFieldValueAsString('QUnit'));
              end;
            end;
       end;
       //ABO.SetFieldValueAsString('X_StoreBatch_ID',NxTokenR(msblist.Strings[5],';'));
       ABO.SetFieldValueAsBoolean('U_inserted',True);
      end
      else if (med5.value>0) and not((ABO.GetFieldValueAsFloat('Quantity')=0)) then begin
        mID_SB := NxTokenR(msblist.Strings[5],';');
        mHeader:=TNxHeaderBusinessObject(abo.GetMonikerForFieldCode(abo.GetFieldCode('parent_id')).BusinessObject);
        mrow:=mHeader.Rows.AddNewObject;
        mrow.Prefill;
        mrow.SetFieldValueAsBoolean('U_inserted',True);
        mrow.SetFieldValueAsInteger('RowType',3);
        mrow.SetFieldValueAsString('Store_ID',AStore_ID);
        mrow.SetFieldValueAsString('StoreCard_ID',AStoreCard_ID);
        mrow.SetFieldValueAsFloat('Quantity',med5.Value);
        mCollDRB:= mrow.GetCollectionMonikerForFieldCode(mrow.GetFieldCode('DocRowBatches'));
        if mCollDRB.Count = 0 then // pouze když není připojena žádná šarže
                with mCollDRB.AddNewObject do begin
                SetFieldValueAsBoolean('NewBatch', False);
                SetFieldValueAsString('StoreBatch_ID', mID_SB);
                SetFieldValueAsFloat('Quantity', mrow.GetFieldValueAsFloat('Quantity'));
                SetFieldValueAsString('QUnit', mrow.GetFieldValueAsString('QUnit'));
              end;
        //mrow.SetFieldValueAsString('X_StoreBatch_ID',NxTokenR(msblist.Strings[5],';'));
        mrow.SetFieldValueAsString('Division_ID',ADivision_ID);
         validateobject(mrow);
         if GlobParams.ParamExist('KAMADatasetPointer') then
        begin
          mDataSet := TDataSet(GlobParams.ParamByName('KAMADatasetPointer').AsInteger);
          if mDataSet <> nil then
            begin
              mDataSet.Refresh;
              mDataSet.Resync(0);
            end;
         end;
      End
      else begin
        if GlobParams.ParamExist('KAMADatasetPointer') then
        begin
          mDataSet := TDataSet(GlobParams.ParamByName('KAMADatasetPointer').AsInteger);

         end;
        //RefreshDataset(TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnRows')), 'grdRows')));
      end;
      if (med6.value>0) and (ABO.GetFieldValueAsFloat('Quantity')=0) then begin
       ABO.SetFieldValueAsFloat('Quantity', mEd6.Value);
       if NxCheckBit(ABO.State, osNew) then begin
            mID_SB := NxTokenR(msblist.Strings[6],';');
            if not NxIsEmptyOID(mID_SB) then begin
            mCollDRB := ABO.GetCollectionMonikerForFieldCode(ABO.GetFieldCode('DocRowBatches'));
            if mCollDRB.Count = 0 then // pouze když není připojena žádná šarže
                with mCollDRB.AddNewObject do begin
                SetFieldValueAsBoolean('NewBatch', False);
                SetFieldValueAsString('StoreBatch_ID', mID_SB);
                SetFieldValueAsFloat('Quantity', ABO.GetFieldValueAsFloat('Quantity'));
                SetFieldValueAsString('QUnit', ABO.GetFieldValueAsString('QUnit'));
              end;
            end;
       end;
       //ABO.SetFieldValueAsString('X_StoreBatch_ID',NxTokenR(msblist.Strings[6],';'));
       ABO.SetFieldValueAsBoolean('U_inserted',True);
      end
      else if (med6.value>0) and not((ABO.GetFieldValueAsFloat('Quantity')=0)) then begin
        mID_SB := NxTokenR(msblist.Strings[6],';');
        mHeader:=TNxHeaderBusinessObject(abo.GetMonikerForFieldCode(abo.GetFieldCode('parent_id')).BusinessObject);
        mrow:=mHeader.Rows.AddNewObject;
        mrow.Prefill;
        mrow.SetFieldValueAsBoolean('U_inserted',True);
        mrow.SetFieldValueAsInteger('RowType',3);
        mrow.SetFieldValueAsString('Store_ID',AStore_ID);
        mrow.SetFieldValueAsString('StoreCard_ID',AStoreCard_ID);
        mrow.SetFieldValueAsFloat('Quantity',med6.Value);
        mCollDRB:= mrow.GetCollectionMonikerForFieldCode(mrow.GetFieldCode('DocRowBatches'));
        if mCollDRB.Count = 0 then // pouze když není připojena žádná šarže
                with mCollDRB.AddNewObject do begin
                SetFieldValueAsBoolean('NewBatch', False);
                SetFieldValueAsString('StoreBatch_ID', mID_SB);
                SetFieldValueAsFloat('Quantity', mrow.GetFieldValueAsFloat('Quantity'));
                SetFieldValueAsString('QUnit', mrow.GetFieldValueAsString('QUnit'));
              end;
        //mrow.SetFieldValueAsString('X_StoreBatch_ID',NxTokenR(msblist.Strings[6],';'));
        mrow.SetFieldValueAsString('Division_ID',ADivision_ID);
         validateobject(mrow);
         if GlobParams.ParamExist('KAMADatasetPointer') then
        begin
          mDataSet := TDataSet(GlobParams.ParamByName('KAMADatasetPointer').AsInteger);
          if mDataSet <> nil then
            begin
              mDataSet.Refresh;
              mDataSet.Resync(0);
            end;
         end;
       End
      else begin
        if GlobParams.ParamExist('KAMADatasetPointer') then
        begin
          mDataSet := TDataSet(GlobParams.ParamByName('KAMADatasetPointer').AsInteger);

         end;
        //RefreshDataset(TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnRows')), 'grdRows')));
      end;
      if (med7.value>0) and (ABO.GetFieldValueAsFloat('Quantity')=0) then begin
       ABO.SetFieldValueAsFloat('Quantity', mEd7.Value);
       if NxCheckBit(ABO.State, osNew) then begin
            mID_SB := NxTokenR(msblist.Strings[7],';');
            if not NxIsEmptyOID(mID_SB) then begin
            mCollDRB := ABO.GetCollectionMonikerForFieldCode(ABO.GetFieldCode('DocRowBatches'));
            if mCollDRB.Count = 0 then // pouze když není připojena žádná šarže
                with mCollDRB.AddNewObject do begin
                SetFieldValueAsBoolean('NewBatch', False);
                SetFieldValueAsString('StoreBatch_ID', mID_SB);
                SetFieldValueAsFloat('Quantity', ABO.GetFieldValueAsFloat('Quantity'));
                SetFieldValueAsString('QUnit', ABO.GetFieldValueAsString('QUnit'));
              end;
            end;
       end;
       //ABO.SetFieldValueAsString('X_StoreBatch_ID',NxTokenR(msblist.Strings[7],';'));
       ABO.SetFieldValueAsBoolean('U_inserted',True);
      end
      else if (med7.value>0) and not((ABO.GetFieldValueAsFloat('Quantity')=0)) then begin
        mID_SB := NxTokenR(msblist.Strings[7],';');
        mHeader:=TNxHeaderBusinessObject(abo.GetMonikerForFieldCode(abo.GetFieldCode('parent_id')).BusinessObject);
        mrow:=mHeader.Rows.AddNewObject;
        mrow.Prefill;
        mrow.SetFieldValueAsBoolean('U_inserted',True);
        mrow.SetFieldValueAsInteger('RowType',3);
        mrow.SetFieldValueAsString('Store_ID',AStore_ID);
        mrow.SetFieldValueAsString('StoreCard_ID',AStoreCard_ID);
        mrow.SetFieldValueAsFloat('Quantity',med7.Value);
        mCollDRB:= mrow.GetCollectionMonikerForFieldCode(mrow.GetFieldCode('DocRowBatches'));
        if mCollDRB.Count = 0 then // pouze když není připojena žádná šarže
                with mCollDRB.AddNewObject do begin
                SetFieldValueAsBoolean('NewBatch', False);
                SetFieldValueAsString('StoreBatch_ID', mID_SB);
                SetFieldValueAsFloat('Quantity', mrow.GetFieldValueAsFloat('Quantity'));
                SetFieldValueAsString('QUnit', mrow.GetFieldValueAsString('QUnit'));
              end;
        //mrow.SetFieldValueAsString('X_StoreBatch_ID',NxTokenR(msblist.Strings[7],';'));
        mrow.SetFieldValueAsString('Division_ID',ADivision_ID);
         validateobject(mrow);
         if GlobParams.ParamExist('KAMADatasetPointer') then
        begin
          mDataSet := TDataSet(GlobParams.ParamByName('KAMADatasetPointer').AsInteger);
          if mDataSet <> nil then
            begin
              mDataSet.Refresh;
              mDataSet.Resync(0);
            end;
         end;
      End
      else begin
        if GlobParams.ParamExist('KAMADatasetPointer') then
        begin
          mDataSet := TDataSet(GlobParams.ParamByName('KAMADatasetPointer').AsInteger);

         end;
        //RefreshDataset(TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnRows')), 'grdRows')));
      end;
      if (med8.value>0) and (ABO.GetFieldValueAsFloat('Quantity')=0) then begin
       ABO.SetFieldValueAsFloat('Quantity', mEd8.Value);
       if NxCheckBit(ABO.State, osNew) then begin
            mID_SB := NxTokenR(msblist.Strings[8],';');
            if not NxIsEmptyOID(mID_SB) then begin
            mCollDRB := ABO.GetCollectionMonikerForFieldCode(ABO.GetFieldCode('DocRowBatches'));
            if mCollDRB.Count = 0 then // pouze když není připojena žádná šarže
                with mCollDRB.AddNewObject do begin
                SetFieldValueAsBoolean('NewBatch', False);
                SetFieldValueAsString('StoreBatch_ID', mID_SB);
                SetFieldValueAsFloat('Quantity', ABO.GetFieldValueAsFloat('Quantity'));
                SetFieldValueAsString('QUnit', ABO.GetFieldValueAsString('QUnit'));
              end;
            end;
       end;
       //ABO.SetFieldValueAsString('X_StoreBatch_ID',NxTokenR(msblist.Strings[3],';'));
       ABO.SetFieldValueAsBoolean('U_inserted',True);
      end
      else if (med8.value>0) and not(ABO.GetFieldValueAsFloat('Quantity')=0) then begin
        mID_SB := NxTokenR(msblist.Strings[8],';');
        mHeader:=TNxHeaderBusinessObject(abo.GetMonikerForFieldCode(abo.GetFieldCode('parent_id')).BusinessObject);
        mrow:=mHeader.Rows.AddNewObject;
        mrow.Prefill;
        mrow.SetFieldValueAsBoolean('U_inserted',True);
        mrow.SetFieldValueAsInteger('RowType',3);
        mrow.SetFieldValueAsString('Store_ID',AStore_ID);
        mrow.SetFieldValueAsString('StoreCard_ID',AStoreCard_ID);
        mrow.SetFieldValueAsFloat('Quantity',med8.Value);
        mCollDRB:= mrow.GetCollectionMonikerForFieldCode(mrow.GetFieldCode('DocRowBatches'));
        if mCollDRB.Count = 0 then // pouze když není připojena žádná šarže
                with mCollDRB.AddNewObject do begin
                SetFieldValueAsBoolean('NewBatch', False);
                SetFieldValueAsString('StoreBatch_ID', mID_SB);
                SetFieldValueAsFloat('Quantity', mrow.GetFieldValueAsFloat('Quantity'));
                SetFieldValueAsString('QUnit', mrow.GetFieldValueAsString('QUnit'));
              end;
        //mrow.SetFieldValueAsString('X_StoreBatch_ID',NxTokenR(msblist.Strings[8],';'));
        mrow.SetFieldValueAsString('Division_ID',ADivision_ID);
         validateobject(mrow);
         if GlobParams.ParamExist('KAMADatasetPointer') then
        begin
          mDataSet := TDataSet(GlobParams.ParamByName('KAMADatasetPointer').AsInteger);
          if mDataSet <> nil then
            begin
              mDataSet.Refresh;
              mDataSet.Resync(0);
            end;
         end;
      End
      else begin
        if GlobParams.ParamExist('KAMADatasetPointer') then
        begin
          mDataSet := TDataSet(GlobParams.ParamByName('KAMADatasetPointer').AsInteger);

         end;
        //RefreshDataset(TDBGrid(NxFindChildControl(TWinControl(NxFindChildControl(mSite.GetSiteAppForm, 'pnRows')), 'grdRows')));
      end;

  finally
    mForm.Free;
  end;
end;


function CreateButton(AOwner: TComponent; AParent: TWinControl; ATop, ALeft, AWidth, AHeight: integer; ACaption: string; AModalResult: integer): TButton;
begin
  Result := TButton.Create(AOwner);
  Result.Top := ATop;
  Result.Left := ALeft;
  Result.Width := AWidth;
  Result.Height := AHeight;
  Result.Caption := ACaption;
  Result.ModalResult := AModalResult;
  Result.Parent := AParent;
end;


begin
end.