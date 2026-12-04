uses '.fce';
{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
{
  mAction:= Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '## Zkopírovat včetně ML ##';
  mAction.Hint := 'Zkopíruej SL včetně ML do zvoleného data';
  mAction.Category := 'tabType0';
  mAction.OnExecute := @exeCopyServiceDocument;
  }

  mAction:= Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '## Založit nové BTK ##';
  mAction.Category := 'tabType0';
  mAction.OnExecute := @createBTK;
end;

procedure exeCopyServiceDocument(Sender: TComponent);
var
  mSite: TSiteForm;
  mOS: TNxCustomObjectSpace;
  mSDOrigBO, mSDNewBO, mAFOrigBO, mAFNewBO: TNxCustomBusinessObject;
  mAFRows: TNxCustomBusinessMonikerCollection;
  mForm: TForm;
  mDate: TDateTimeEdit;
  mBtnOK, mBtnCancel: TButton;
  mLabel: TLabel;
  mAFList: TStringList;
  i, j: integer;
  mPeriod_ID: string;
  mGrid: TDBGrid;
  mDS: TNxCustomObjectDataSet;
  mTOpenDyn: TOpenDynSite;
  mRequest: TNxCustomSiteRequest;
begin
  mSite:= Sender.Site;
  //ShowMessage(Sender.site.FindParentForm);
  mOS:= mSite.BaseObjectSpace;
  try
    mForm:= TForm.Create(mSite);
    //mForm.Parent:= mSite;
    mForm.Name:= 'DatePicker';
    mForm.Caption:= 'Datum';
    mForm.Position := poScreenCenter;
    mForm.Width:= 285;
    mForm.Height:= 130;
    //mForm.OnClose:= @mFormClose;

    mLabel:= TLabel.Create(mForm);
    mLabel.Parent:= mForm;
    mLabel.Name:= 'mDateLabel';
    mLabel.Caption:= 'Datum serv. listu:';
    mLabel.Left:= 10;
    mLabel.Top:= 13;
    mLabel.Width:= 100;
    mLabel.Height:= 50;

    mDate:= TDateTimeEdit.Create(mForm);
    mDate.Parent:= mForm;
    mDate.DateTime:= Now;
    mDate.Kind:= dtekDateTime;
    mDate.Left:= 110;
    mDate.Top:= 10;
    mDate.Width:= 150;
    mDate.Height:= 23;

    mBtnOK:= TButton.Create(mForm);
    mBtnOK.Parent:= mForm;
    mBtnOK.Caption:= 'OK';
    mBtnOK.Left:= 10;
    mBtnOK.Top:= 50;
    mBtnOK.Width:= 100;
    mBtnOK.Height:= 25;
    mBtnOK.ModalResult:= mrOk;

    mBtnCancel:= TButton.Create(mForm);
    mBtnCancel.Parent:= mForm;
    mBtnCancel.Caption:= 'Cancel';
    mBtnCancel.Left:= 160;
    mBtnCancel.Top:= 50;
    mBtnCancel.Width:= 100;
    mBtnCancel.Height:= 25;
    mBtnCancel.ModalResult:= mrCancel;

    mGrid:= TDBGrid(mSite.FindChildControl('grdFormerSrvDocs'));
    if Assigned(mGrid) then begin
      mDS:= TNxCustomObjectDataSet(mGrid.DataSource.DataSet);
      mSDOrigBO:= mDS.ActiveObject;
      //mDS.Free;
    end;

    try
      //mSDOrigBO:= TDynSiteForm(mSite).CurrentObject;
    except
      mSDOrigBO.Free;
      mSDOrigBO:= nil;
    end;

    if Assigned(mSDOrigBO) then begin
      mForm.ShowModal(mSite);
      if mForm.ModalResult = mrOk then begin
        mAFList:= TStringList.Create;
        //mSDOrigBO:= TDynSiteForm(mSite).CurrentObject;
        try
          mSDNewBO:= mSDOrigBO.Clone;
          mPeriod_ID:= mOS.SQLSelectFirstAsString('SELECT ID FROM Periods WHERE Code = '+QuotedStr(IntToStr(NxExtractYear(mDate.DateTime))));
          mSDNewBO.SetFieldValueAsString('Period_ID', mOS.SQLSelectFirstAsString('SELECT ID FROM Periods WHERE Code = '+QuotedStr(IntToStr(NxExtractYear(mDate.DateTime)))));
          //mSDNewBO.SetFieldValueAsDateTime('DocDate$DATE', mDate.DateTime);       // z nějakého obskurního důvodu nejde změnit zde ve skriptu a je třeba objekt uložit s původním datem a změnit následně
          mSDNewBO.SetFieldValueAsDateTime('PromisedDeadLine$DATE', mDate.DateTime + 30);
          mSDNewBO.SetFieldValueAsString('AcceptedByUser_ID', NxGetActualUserID(mOS));
          mSDNewBO.SetFieldValueAsString('ServiceDocState_ID', 'A102000000'); // rozpracován
          mSDNewBO.SetFieldValueAsString('DocQueue_ID', mSDOrigBO.GetFieldValueAsString('DocQueue_ID'));
          mSDNewBO.Save;
          mSDNewBO.Load(mSDNewBO.OID, nil);
          mSDNewBO.SetFieldValueAsDateTime('DocDate$DATE', mDate.DateTime);
          mSDNewBO.Save;
          mOS.SQLSelect('SELECT ID FROM ServiceAssemblyForms WHERE ServiceDocument_ID = '+QuotedStr(mSDOrigBO.OID), mAFList);
          for i:= 0 to mAFList.Count -1 do begin
            mAFOrigBO:= mOS.CreateObject(Class_ServiceAssemblyForm);
            try
              mAFOrigBO.Load(mAFList[i], nil);
              mAFNewBO:= mAFOrigBO.Clone;
              mAFNewBO.SetFieldValueAsString('ServiceDocument_ID', mSDNewBO.OID);
              mAFNewBO.SetFieldValueAsDateTime('StartDate$DATE', mDate.DateTime);
              mAFNewBO.SetFieldValueAsDateTime('EndDate$DATE', mDate.DateTime + 30);
              //proces zachování jen některých řádků
              mAFRows:= mAFNewBO.GetLoadedCollectionMonikerForFieldCode(mAFNewBO.GetFieldCode('Rows'));
                for j:=0 to mAFRows.Count - 1 do begin
                  mAFRows.BusinessObject[j].SetFieldValueAsBoolean('IsDone', False);
                  mAFRows.BusinessObject[j].SetFieldValueAsFloat('WorkHoursReal', 0);
                  mAFRows.BusinessObject[j].SetFieldValueAsInteger('IsInvoiced', 0);
                  mAFRows.BusinessObject[j].SetFieldValueAsString('InvoicingDoc_ID', '');
                  mAFRows.BusinessObject[j].SetFieldValueAsString('InvoicingDocType', '');
                  if mAFRows.BusinessObject[j].GetFieldValueAsInteger('ItemType') <> 0 then begin
                    mAFRows.BusinessObject[j].MarkForDelete;
                  end;
                end;
              TDynSiteForm.ShowDynFormWithNewDocument(Site_ServiceAssemblyForms, mSite.SiteContext, mAFNewBO, mSite);
              //mAFNewBO.Save;
            finally
              mAFOrigBO.Free;
              mAFNewBO.Free;
              mAFList.Free;
            end;
          end;
        finally
        {
          mRequest:= TNxCustomSiteRequest.Create;
          mTOpenDyn:= TOpenDynSite.Create(mSite.SiteContext, Site_ServiceDocuments);
          mTOpenDyn.ParentForm:= mSite;
          mTOpenDyn.WithoutDecision := True;
          mTOpenDyn.InOtherSlot:= true;
          mTOpenDyn.SiteCommand:= 'DoShow;'+mSDNewBO.OID;
          mTOpenDyn.open;
          }

          mSDOrigBO.Free;
          mSDNewBO.Free;
        end;
      end;
    end;
  finally
    mForm.Free;
  end;
end;

procedure mFormClose(Sender: TComponent);
begin
  //TForm(Sender).DestroyComponents;
  TForm(Sender).Free;
end;

procedure CreateBTK(Sender: TComponent);
var
  mSite: TSiteForm;
  mOS: TNxCustomObjectSpace;
  mSDBO, mSOBO: TNxCustomBusinessObject;
  mGrid: TDBGrid;
  mDS: TNxCustomObjectDataSet;
begin
  mSite:= Sender.Site;
  mOS:= mSite.BaseObjectSpace;
  mGrid:= TDBGrid(mSite.FindChildControl('grdFormerSrvDocs'));
  if Assigned(mGrid) then begin
    mDS:= TNxCustomObjectDataSet(mGrid.DataSource.DataSet);
    mSDBO:= mDS.ActiveObject;
    mSOBO:= mOS.CreateObject(Class_ServicedObject);
    try
      if Assigned(mSDBO) then begin
        mSOBO.Load(mSDBO.GetFieldValueAsString('ServicedObject_ID'), nil);
        BTKFormDialog(Sender, mSOBO);
      end;
    finally
      mSOBO.Free;
      mSDBO.Free;
    end;
  end;
end;




begin
end.