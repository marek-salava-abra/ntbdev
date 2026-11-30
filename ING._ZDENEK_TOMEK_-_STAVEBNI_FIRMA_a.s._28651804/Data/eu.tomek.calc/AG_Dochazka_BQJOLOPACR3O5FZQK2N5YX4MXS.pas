procedure CountPanelData(Sender: TControl);
var mSite: TForm;
    mGrid: TDBGrid;
    i: Integer;

    mInfoGridPanel, mInfo2 : TPanel;

    mErrs, mResults, mLists: TStrings;

    mOS: TNxCustomObjectSpace;
   mTotal, mPrace,mLek, mDov, mObed, mNemoc, mOstatni, mSvatek, mSvatba, mPohreb, mSoukrome, mPrestavka, mZbytek:Extended;
   mID, mCaption, mCaption2: String;
    mParams: TNxParameters;
    mWLWorkLog: TNxCustomBusinessObject;
begin
  mSite:= NxGetSiteAppForm(NxFindSiteForm(Sender));
  //mSite:=TForm(TControl(Sender).DynSite);
  mGrid:= TDBGrid(NxFindChildControl(mSite, 'grdList'));
//  mGrid.DataSource.DataSet.DisableControls;
  mErrs:= TStringList.Create;
  mResults:= TStringList.Create;
  mOS:= NxFindSiteForm(Sender).SiteContext.GetObjectSpace;
  try
    mParams:=TNxParameters.Create;
    mWLWorkLog:= mOS.CreateObject(Class_WLWorkLog);
    try
      mPrace:= 0;
      mTotal:=0;
      mDov:=0;
      mLek:=0;
      mObed:=0;
      mPohreb:=0;
      mOstatni:=0;
      mNemoc:=0;
      mSvatba:=0;
      mSvatek:=0;
      mPrestavka:=0;
      mZbytek:=0;

      mParams.GetOrCreateParam(dtString,'ID',pkInputOutput);

      for i := 0 to mGrid.SelectedRows.Count-1 do
      begin
         if mGrid.SelectedRows.Count = 0 then
         begin
           mID:=mGrid.DataSource.DataSet.FieldByName('ID').AsString;
         end
         else
         begin
           mGrid.SelectedDataItem[i].GetFieldValues(mParams);
           mID := mParams.ParamByName('ID').AsString;
         end;

         //Nyní začnu sčítat

         if mWLWorkLog.Test(mID) then
         begin
            mWLWorkLog.Load(mID,nil);
            mTotal:= mTotal+(mWLWorkLog.GetFieldValueAsFloat('DurationInHours'));
            if mWLWorkLog.GetFieldValueAsString('EntryType_ID.Code')='PRA' then
              mPrace:= mPrace+(mWLWorkLog.GetFieldValueAsFloat('DurationInHours'));
            if mWLWorkLog.GetFieldValueAsString('EntryType_ID.Code')='OBE' then
              mObed:= mObed+(mWLWorkLog.GetFieldValueAsFloat('DurationInHours'));
            if mWLWorkLog.GetFieldValueAsString('EntryType_ID.Code')='DOV' then
              mDov:= mDov+(mWLWorkLog.GetFieldValueAsFloat('DurationInHours'));
            if mWLWorkLog.GetFieldValueAsString('EntryType_ID.Code')='LEK' then
              mLek:= mLek+(mWLWorkLog.GetFieldValueAsFloat('DurationInHours'));
            if mWLWorkLog.GetFieldValueAsString('EntryType_ID.Code')='SVT' then
              mSvatek:= mSvatek+(mWLWorkLog.GetFieldValueAsFloat('DurationInHours'));
            if mWLWorkLog.GetFieldValueAsString('EntryType_ID.Code')='SVA' then
              mSvatek:= mSvatek+(mWLWorkLog.GetFieldValueAsFloat('DurationInHours'));
            if mWLWorkLog.GetFieldValueAsString('EntryType_ID.Code')='SOU' then
              mSoukrome:= mSoukrome+(mWLWorkLog.GetFieldValueAsFloat('DurationInHours'));
            if mWLWorkLog.GetFieldValueAsString('EntryType_ID.Code')='POH' then
              mPohreb:= mPohreb+(mWLWorkLog.GetFieldValueAsFloat('DurationInHours'));
            if mWLWorkLog.GetFieldValueAsString('EntryType_ID.Code')='PRE' then
              mPrestavka:= mPrestavka+(mWLWorkLog.GetFieldValueAsFloat('DurationInHours'));
            if mWLWorkLog.GetFieldValueAsString('EntryType_ID.Code')='OST' then
              mOstatni:= mOstatni+(mWLWorkLog.GetFieldValueAsFloat('DurationInHours'));
            if mWLWorkLog.GetFieldValueAsString('EntryType_ID.Code')='NEM' then
              mNemoc:= mNemoc+(mWLWorkLog.GetFieldValueAsFloat('DurationInHours'));
         end;
        mZbytek:=mTotal-mPrace;
      end;

      mInfoGridPanel:=TPanel(NxFindChildControl(mSite, 'SumPanel'));
      mCaption:='Celkový čas : %s hod ( z toho pracovní čas: %s hod)';
      mCaption:=Format(mCaption,[NxFormatNumeric('0.00,',mTotal),NxFormatNumeric('0.00,',mPrace)]);
      mInfoGridPanel.Caption:=mCaption;
      mInfo2:=TPanel(NxFindChildControl(mSite, 'SumPanel2'));
      mCaption2:='Nepracovní čas : %s hod (oběd: %s hod, dovolená: %s hod, lékař: %s hod, svátek: %s hod, soukromé: %s hod, pohřeb %s hod, přestávka %s hod, nemoc: %s hod, svatba %s hod, ostatní %s hod)';
      mCaption2:=Format(mcaption2,[NxFormatNumeric('0.00,',mZbytek),NxFormatNumeric('0.00,',mObed),NxFormatNumeric('0.00,',mDov),NxFormatNumeric('0.00,',mLek),NxFormatNumeric('0.00,',mSvatek),NxFormatNumeric('0.00,',mSoukrome),NxFormatNumeric('0.00,',mPohreb),
                                   NxFormatNumeric('0.00,',mPrestavka),NxFormatNumeric('0.00,',mNemoc),NxFormatNumeric('0.00,',mSvatba),NxFormatNumeric('0.00,',mOstatni)]);
      minfo2.caption:=mcaption2;
    finally
      mParams.Free;
      mWLWorkLog.Free;
      if mErrs.Count>0 then ShowMessage(mErrs.Text);
    end;
  finally
//    mGrid.DataSource.DataSet.EnableControls;
    mResults.Free;
    mErrs.Free;
  end;

end;


{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
  mPanel: TPanel;
  mInfoGridPanel, minfo2 : TPanel;
  mGrid: TDBGrid;
begin
  mGrid:= TDBGrid(Self.FindChildControl('grdList'));
  if Assigned(mGrid) then mGrid.AfterSelectionChanged:=@CountPanelData;

  mPanel:= TPanel(NxFindChildControl(NxGetSiteAppForm(Self), 'pnList'));
  mInfoGridPanel:=TPanel.Create(mPanel);
  mInfoGridPanel.Parent:=mPanel;
  mInfoGridPanel.Left:=20;
  mInfoGridPanel.Width:=500;
  mInfoGridPanel.Name:='SumPanel';
  mInfoGridPanel.Caption:='';
  mInfoGridPanel.Align:=alBottom;
  mInfoGridPanel.Alignment:=taLeftJustify;
  //mInfoGridPanel.Align:=alTop;
  mInfo2:=TPanel.Create(mPanel);
  mInfo2.Parent:=mPanel;
  mInfo2.Left:=20;
  mInfo2.Width:=500;
  mInfo2.Name:='SumPanel2';
  mInfo2.Caption:='';
  mInfo2.Top:=1;
  minfo2.Align:=alBottom;
  minfo2.Alignment:=taLeftJustify;
end;

begin
end.