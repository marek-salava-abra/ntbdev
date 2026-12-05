procedure MyAfterScroll(Sender: TNxRowsObjectDataSet);
var
   mBO: TNxCustomBusinessObject;
   mRows: TNxCustomBusinessMonikerCollection;
   mRow: TNxCustomBusinessObject;
   mSC_ID:string;
   i: Integer;
   mSumaks, mSumaPar: Double;
   mQunit1, mQunit2: String;
   mPanelKs, mPanelPar : TPanel;
begin
   if Assigned(Sender.DynSite) then
   begin
      mPanelKs:= TPanel(Sender.DynSite.FindChildControl('AMBGPanelks'));
      mPanelPar:= TPanel(Sender.DynSite.FindChildControl('AMBGPanelpar'));
      mBO := Sender.CurrentObject;  //aktuální řádekExpression
      if assigned(mbo) then begin
        try
          mSC_ID:=mBO.GetFieldValueAsString('StoreCard_ID');
          if not(NxIsEmptyOID(mSC_ID)) then begin
            mQunit1:='ks';
            mQunit2:='pár';
            mSumaks:= 0;
            mSumaPar:=0;
          end;
        finally
          mBO.Free;
        end;
      end;
      if Not NxIsEmptyOID(mSC_ID) then
      begin
         mBO:= Sender.DynSite.CurrentObject;
         if Assigned(mbo) then begin
         try
            mRows:= mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
            For i:= 0 to mRows.Count - 1 do
            begin
               mRow:= mRows.BusinessObject[i];
               if mQunit1 = mRow.GetFieldValueAsString('qunit') then
               begin
                  mSumaks:= mSumaks + mRow.GetFieldValueAsFloat('Quantity');
               end;
               if mQunit2 = mRow.GetFieldValueAsString('qunit') then
               begin
                  mSumaPar:= mSumaPar + mRow.GetFieldValueAsFloat('Quantity');
               end;
            end;
         finally
            mBO.Free;
         end;
         end;
      end;
     mPanelKs.Font.Style:=[fsBold];
     mPanelKs.Caption:=Format('Počet kusů: %s',[NxFormatNumeric('0,',mSumaks)]);
     mPanelPar.Font.Style:=[fsBold];
     mPanelpar.Caption:=Format('Počet párů: %s',[NxFormatNumeric('0,',mSumaPar)]);
   end;
end;

procedure _AfterChangeUDF_Hook(Self: TSiteForm; AUDFCLSID: string; AUDFForm: TForm);
var
   tabRows: TTabSheet;
   UserFormPanelNamegrdRows: TPanel;
   mLabel: TLabel;
begin
   if Assigned(Self.FindChildControl('tabRows')) then
   begin
      tabRows:= TTabSheet(Self.FindChildControl('tabRows'));
      UserFormPanelNamegrdRows:= TPanel(Self.FindChildControl('AMBGPanelks'));
      if Assigned(UserFormPanelNamegrdRows) then
      begin
                TMultiGrid(Self.FindChildControl('tabRows.grdRows')).DataSource.DataSet.AfterScroll:= @MyAfterScroll;
      end;
   end;
end;

procedure InitSite_Hook(Self: TSiteForm);
var
  mPanel: TPanel;
  mPanelKs, mPanelPar : TPanel;
begin
  mPanel:= TPanel(NxFindChildControl(NxGetSiteAppForm(Self), 'pnDetailPageControl'));
  mPanelKs:=TPanel.Create(mPanel);
  mPanelKs.Parent:=mPanel;
  mPanelKs.Left:=800;
  mPanelKs.Width:=200;
  mPanelKs.top:=-3;
  mPanelKs.Font.Style:=[fsBold];
  mPanelKs.Name:='AMBGPanelks';
  mPanelKs.Caption:='Počet kusů: 0';
  mPanelPar:=TPanel.Create(mPanel);
  mPanelPar.Parent:=mPanel;
  mPanelPar.Left:=1000;
  mPanelPar.Width:=200;
  mPanelPar.top:=-3;
  mPanelPar.Font.Style:=[fsBold];
  mPanelPar.Name:='AMBGPanelpar';
  mPanelPar.Caption:='Počet párů: 0';
end;

begin
end.