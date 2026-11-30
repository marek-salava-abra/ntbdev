procedure CountPanelData(Sender: TControl);
var mSite: TForm;
    mGrid: TMultiGrid;
    i: Integer;

    mInfoGridPanel, mInfo2 : TPanel;

    mErrs, mResults, mLists: TStrings;

    mOS: TNxCustomObjectSpace;
   mTotal, mPrace,mLek, mDov, mObed, mNemoc, mOstatni, mSvatek, mSvatba, mPohreb, mSoukrome, mPrestavka, mZbytek:Extended;
   mID, mCaption, mCaption2, mCaption3, mCaption4: String;
    mParams: TNxParameters;
    mbo: TNxCustomBusinessObject;
begin
  //mSite:= TForm(NxGetSiteAppForm(NxFindSiteForm(Sender)));
  mSite:= NxGetSiteAppForm(NxFindSiteForm(Sender));
  mGrid:= TMultiGrid(NxFindChildControl(mSite, 'grdParams'));
//  mGrid.DataSource.DataSet.DisableControls;
  mErrs:= TStringList.Create;
  mResults:= TStringList.Create;
  mOS:= NxFindSiteForm(Sender).SiteContext.GetObjectSpace;
  try
    mParams:=TNxParameters.Create;
    mBO:= mOS.CreateObject('RMARGHBPNL5OFFIXP301XNXFSC');
    mID:=mGrid.DataSource.DataSet.FieldByName('ID').AsString;
    if mbo.Test(mid) then begin
    try
    mbo.load(mID,nil);
    mInfoGridPanel:=TPanel(NxFindChildControl(mSite, 'SumPanel'));
      //mCaption:='Celkový čas : %s hod ( z toho pracovní čas: %s hod)';
      mCaption:=mbo.GetFieldValueAsString('X_Note');
      mCaption2:=mbo.GetFieldValueAsString('X_Text');
      mCaption3:=mbo.GetFieldValueAsString('X_Text2');
      mCaption4:=mbo.GetFieldValueAsString('X_Text3');

      if GetNote(NxFindSiteForm(Sender),mCaption, mCaption2, mCaption3, mCaption4) then begin
       mbo.SetFieldValueAsString('X_note',mCaption);
       mbo.SetFieldValueAsString('X_Text',mCaption2);
       mbo.SetFieldValueAsString('X_Text2',mCaption3);
       mbo.SetFieldValueAsString('X_Text3',mCaption4);
       mbo.save;
       TBusRollSiteForm(NxFindSiteForm(Sender)).CurrentObject.Refresh;
      end;



      //mInfoGridPanel.Caption:=mCaption;

    finally
      mParams.Free;
      mBO.Free;
      if mErrs.Count>0 then ShowMessage(mErrs.Text);
    end;
    end;
  finally
//    mGrid.DataSource.DataSet.EnableControls;
    mResults.Free;
    mErrs.Free;
  end;

end;

procedure CountPanelData2(Sender: TControl);
var mSite: TForm;
    mGrid: TMultiGrid;
    i: Integer;

    mInfoGridPanel, mInfo2 : TPanel;

    mErrs, mResults, mLists: TStrings;

    mOS: TNxCustomObjectSpace;
   mTotal, mPrace,mLek, mDov, mObed, mNemoc, mOstatni, mSvatek, mSvatba, mPohreb, mSoukrome, mPrestavka, mZbytek:Extended;
   mID, mCaption, mCaption2, mCaption3, mCaption4: String;
    mParams: TNxParameters;
    mbo: TNxCustomBusinessObject;
begin
  //mSite:= TForm(NxGetSiteAppForm(NxFindSiteForm(Sender)));
  mSite:= NxGetSiteAppForm(NxFindSiteForm(Sender));
  mGrid:= TMultiGrid(NxFindChildControl(mSite, 'grdParams2'));
//  mGrid.DataSource.DataSet.DisableControls;
  mErrs:= TStringList.Create;
  mResults:= TStringList.Create;
  mOS:= NxFindSiteForm(Sender).SiteContext.GetObjectSpace;
  try
    mParams:=TNxParameters.Create;
    mBO:= mOS.CreateObject('RMARGHBPNL5OFFIXP301XNXFSC');
    mID:=mGrid.DataSource.DataSet.FieldByName('ID').AsString;
    if mbo.Test(mid) then begin
    try
    mbo.load(mID,nil);
    mInfoGridPanel:=TPanel(NxFindChildControl(mSite, 'SumPanel'));
      //mCaption:='Celkový čas : %s hod ( z toho pracovní čas: %s hod)';
      mCaption:=mbo.GetFieldValueAsString('X_Note');
      mCaption2:=mbo.GetFieldValueAsString('X_Text');
      mCaption3:=mbo.GetFieldValueAsString('X_Text2');
      mCaption4:=mbo.GetFieldValueAsString('X_Text3');
      if GetNote(NxFindSiteForm(Sender),mCaption, mCaption2, mCaption3, mCaption4) then begin
       mbo.SetFieldValueAsString('X_note',mCaption);
       mbo.SetFieldValueAsString('X_Text',mCaption2);
       mbo.SetFieldValueAsString('X_Text2',mCaption3);
       mbo.SetFieldValueAsString('X_Text3',mCaption4);
       mbo.save;
       TBusRollSiteForm(NxFindSiteForm(Sender)).CurrentObject.Refresh;
      end;



      //mInfoGridPanel.Caption:=mCaption;

    finally
      mParams.Free;
      mBO.Free;
      if mErrs.Count>0 then ShowMessage(mErrs.Text);
    end;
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
  mGrid, mGrid2: TMultiGrid;
begin
  mGrid:= TMultiGrid(Self.FindChildControl('grdParams'));
  if Assigned(mGrid) then mGrid.OnDblClick:=@CountPanelData;
  mGrid2:= TMultiGrid(Self.FindChildControl('grdParams2'));
  if Assigned(mGrid2) then mGrid2.OnDblClick:=@CountPanelData2;

  {mPanel:= TPanel(NxFindChildControl(NxGetSiteAppForm(Self), 'pnlParams'));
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
  minfo2.Alignment:=taLeftJustify; }
end;


Function GetNote(var aSite:TSiteForm; var aMemo, aMemo2, aMemo3, aMemo4:string):boolean;
var
mForm: TForm;
 mButOk, mButCancel : TButton;
 mResult:Integer;
 mLabel1:TLabel;
 mEd, mEd2, mEd3, mEd4:TMemo;

begin
  Result:=False;
  if ASite <> nil then begin
    mForm:= TForm.Create(ASite);
    //mForm.Left:= 300;
    //mForm.Top:= 300;
    mForm.Width:= 1000;
    mForm.Height:= 815;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Zadejte poznámku/text';



    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Poznámka:';
    mLabel1.Top := 10;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;




    mEd := TMemo.Create(mForm);
    mEd.Left := 125;
    mEd.Top := 10;
    mEd.Width := 800;
    med.Height:= 100;
    mEd.Text := aMemo;
    mEd.Parent := mForm;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Volný text žádosti:';
    mLabel1.Top := 120;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mEd2 := TMemo.Create(mForm);
    mEd2.Left := 125;
    mEd2.Top := 120;
    mEd2.Width := 800;
    med2.Height:= 200;
    mEd2.Text := aMemo2;
    mEd2.Parent := mForm;

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Přílohy k žádosti:';
    mLabel1.Top := 325;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mEd4 := TMemo.Create(mForm);
    mEd4.Left := 125;
    mEd4.Top := 325;
    mEd4.Width := 800;
    med4.Height:= 150;
    mEd4.Text := aMemo4;
    mEd4.Parent := mForm;


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Podmínky:';
    mLabel1.Top := 480;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mEd3 := TMemo.Create(mForm);
    mEd3.Left := 125;
    mEd3.Top := 480;
    mEd3.Width := 800;
    med3.Height:= 150;
    mEd3.Text := aMemo3;
    mEd3.Parent := mForm;






    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 730;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 730;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    if mResult = 1 then begin

        aMemo:=mEd.Text;
        aMemo2:=mEd2.Text;
        Amemo3:=med3.text;
        aMemo4:=med4.text;
        Result:=true;
    end;

  end;
end;

begin
end.