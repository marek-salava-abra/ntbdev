procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.Name:= 'actCreateINTforWages';
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '## Import mezd ##';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @InsertWages;
  mAction.OnUpdate := @My_OnUpdate;
end;

procedure My_OnUpdate(Sender: TControl);
var
  mSite: TSiteForm;
begin
  mSite := NxFindSiteForm(Sender);
  if Assigned(mSite) then begin
    if mSite is TDynSiteForm then begin
      TBasicAction(Sender).Enabled := TDynSiteForm(mSite).Edit;
    end;
  end;
end;

Procedure InsertWages(Sender:tcomponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mList:TStringList;
 i,j,mYear, mMonth:integer;
 mDateEx:Extended;
 mOpenDlg:TOpenDialog;
 mControl: TControl;
 mDataset: TNxRowsObjectDataSet;
 mRow:TNxCustomBusinessObject;
 mTempStr, mDate, mMaDS, mMaDA, mDalS, mDalA, mCiastka, mKodStred, mKodZak, mKodCin, mKodPrac, mPopis:string;
begin
  mSite:=TComponent(sender).DynSite;
  mOS:=mSite.BaseObjectSpace;
  mList:=tstringlist.create;
  mOpenDlg := TOpenDialog.Create(Sender);
  mOpenDlg.Title := 'Import mezd';
  mOpenDlg.Filter := 'Mzdové soubory (*.txt| *.txt';
  if mOpenDlg.Execute then begin
      try
        mList.LoadFromFile(mOpenDlg.FileName);
        mDate:=mList.strings[2];
        mYear:=StrToInt(AnsiLeftStr(mDate,4));
        mMonth:=StrToInt(AnsiRightStr(mDate,2));
        mDateEx:=EndOfAMonth(mYear,mMonth);
        mControl:= mSite.FindChildControl('tabRows.grdRows');
        mDataset := TNxRowsObjectDataSet(TMultiGrid(mControl).DataSource.DataSet);
        if Assigned(mDataset) then begin
           mDataSet.DisableControls;
           TDynSiteForm(mSite).CurrentObject.SetFieldValueAsDateTime('DocDate$Date',mDateEx);
           TDynSiteForm(mSite).CurrentObject.SetFieldValueAsString('Description','Mzdy '+IntToStr(mMonth)+'/'+IntToStr(mYear));
           TDynSiteForm(mSite).CurrentObject.SetFieldValueAsString('DocQueue_ID','~S00000D03');
           TDynSiteForm(mSite).CurrentObject.SetFieldValueAsString('Period_ID',mOS.SQLSelectFirstAsString('Select id from periods where code='+QuotedStr(AnsiLeftStr(mDate,4)),''));
           j:=mList.Count;
           WaitWin.StartProgress('Prosím, čekejte ...', '', j);
           for i:=6 to mlist.count-1 do begin
             mTempStr:=mList.Strings[i];
             mMaDS:=NxTrapStrTrim(mTempStr,Chr(9));
             mMaDA:=NxTrapStrTrim(mTempStr,Chr(9));
             mDalS:=NxTrapStrTrim(mTempStr,Chr(9));
             mDalA:=NxTrapStrTrim(mTempStr,Chr(9));
             mCiastka:=NxTrapStrTrim(mTempStr,Chr(9));
             mKodStred:=NxTrapStrTrim(mTempStr,Chr(9));
             mKodZak:=NxTrapStrTrim(mTempStr,Chr(9));
             mKodCin:=NxTrapStrTrim(mTempStr,Chr(9));
             mKodPrac:=NxTrapStrTrim(mTempStr,Chr(9));
             mPopis:=NxTrapStrTrim(mTempStr,Chr(9));
             if not(NxIBStrToFloat(mCiastka)=0) then begin
               mRow := mDataSet.CreateBusinessObject;
               mRow.Prefill;
               mRow.SetFieldValueAsFloat('TAmount',NxIBStrToFloat(mCiastka));
               mRow.SetFieldValueAsString('Text',mPopis);
               mRow.SetFieldValueAsString('CreditAccount_ID', GetAccountID(mOS,mDalS+mDalA));
               mRow.SetFieldValueAsString('DebitAccount_ID', GetAccountID(mOS,mMaDS+mMaDA));
               mRow.SetFieldValueAsString('CreditDivision_ID','5O10000101');
               mRow.SetFieldValueAsString('DebitDivision_ID','5O10000101');
             end;
             WaitWin.ChangeText(IntToStr(i-5) + ' / ' + IntToStr(j-5));
             WaitWin.StepIt;
           end;
           WaitWin.Stop;
        end;
        TDynSiteForm(mSite).ActiveDataSet.UpdateFields; //Aby se o změně dozvěděl hlavičkový dataset
        mDataset.RefreshAndRestoreLastSelectedItem;
        mDataSet.EnableControls;
      except
        NxShowSimpleMessage(ExceptionMessage,mSite);
        WaitWin.Stop;
      end;
  end;
end;

function GetAccountID(var AOS:TNxCustomObjectSpace; var aCode:string):string;
begin
  Result:=AOS.SQLSelectFirstAsString('Select id from accounts where code='+QuotedStr(aCode)+' and hidden=''N'' ','');
end;

begin
end.