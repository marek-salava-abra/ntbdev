procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin

  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actEshop';
  mAction.Caption := '##Eshop - akce##';
  mAction.Items.Add('- Označení dle XLS');
  mAction.Items.Add('- Nastav příznak Eshop');
  mAction.Items.Add('- Eshop NENÍ SKLADEM');
  mAction.Items.Add('- Eshop JE SKLADEM');
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @EshopActions;
end;


Procedure EshopActions(Sender:TComponent;Index:integer);
var
 mSite:TSiteForm;
 mOpenDlg: TOpenDialog;
 mSaveDlg:TFileSaveDialog;
 mOS:TNxCustomObjectSpace;
 mExcel, mWB, mSheet: Variant;
 i,j,k,l: integer;
 mCode, mRecord_ID:string;
 mGrid:TDBGrid;
 mActiveDataSet:TNxDataDataSet;
 mDir:string;
 mNotFoundList, mSelectedList:TStringList;
 mBO:TNxCustomBusinessObject;
begin

  mSite := TComponent(Sender).Site;
  mOS:=msite.BaseObjectSpace;
  if Index=0 then begin
      mNotFoundList:=TStringList.Create;
      mOpenDlg:=TOpenDialog.Create(sender);
      mOpenDlg.Title := 'Import z Excelu';
      mOpenDlg.Filter := 'Soubory aplikace Excel (*.xls, *.xlsx)| *.xls;*.xlsx';
      if mOpenDlg.Execute then begin
        try
          mExcel := CreateOleObject('Excel.Application');
          mWB := mExcel.Workbooks.Open(mOpenDlg.FileName);
          mSheet := mWB.Sheets[1];
          k:=mSheet.UsedRange.Rows.Count;
           i:=2;
              WaitWin.StartProgress('Čekejte, prosím ...', '', k);
                  mGrid := TDBGrid(NxFindChildControl(mSite.MainPanel, 'grdList'));
                  if not Assigned(mGrid) then begin
                    NxShowMessage('info','Nenalezen dbgrid řádků.',mdInformation,false,mSite);
                    exit;
                  end;
                  mActiveDataSet := TNxDataDataSet(mGrid.DataSource.DataSet);
                  mActiveDataSet.DisableControls;
                   while i<k+1 do begin
                     mCode:=VarToStr(mSheet.Cells[i, 1]);
                     if not(NxIsBlank(mCode)) then begin
                      mRecord_ID:=mOS.SQLSelectFirstAsString('Select id from StoreCards where hidden=''N'' and Code='+QuotedStr(mCode),'');
                      if not(NxIsEmptyOID(mRecord_ID)) then
                       mGrid.SelectRows_1(mRecord_ID)
                       else mNotFoundList.add(VarToStr(mSheet.Cells[i, 1])+';'+VarToStr(mSheet.Cells[i, 4])+';'+VarToStr(mSheet.Cells[i, 6]))
                     end;
                   Inc(i);
                   WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(k));
                   WaitWin.StepIt;
              end;
              mActiveDataSet.EnableControls;
              WaitWin.Stop;
              mWB.Close;
              if mNotFoundList.count>0 then begin
                 NxShowSimpleMessage('Byly nenalezeny tyto karty, uložíme do CSV', mSite);
                 mSaveDlg := TFileSaveDialog.Create(mSite);
                 mSaveDlg.Filter := 'CSV soubory (*.csv)|*.csv|Všechny soubory (*.*)|*.*';
                 mSaveDlg.DefaultExtension := 'csv';
                 mSaveDlg.FileName := 'eshop_notfoundlist.csv';
                 mSaveDlg.DefaultFolder:=GetEnvironmentVariable('USERPROFILE') + '\Documents';
                 if mSaveDlg.Execute then begin
                  mNotFoundList.SaveToFile(mSaveDlg.FileName);
                  ShellAPI.Execute('open','explorer.exe','/select,"' + mSaveDlg.FileName + '"',ExtractFileDir(mSaveDlg.FileName));
                 end;
               end;
        finally

        end;
       end;
   end;
   if Index=1 then begin
      j:=0;
      l:=0;
      mNotFoundList:=TStringList.Create;
      mSelectedList:=TStringList.Create;
      TBusRollSiteForm(mSite).List.GetSelectedId(mSelectedList);
      k:=mSelectedList.Count;
      WaitWin.StartProgress('Čekejte, prosím ...', '', k);
      mBO:=mOS.CreateObject(Class_StoreCard);
      for i:=0 to mSelectedList.count-1 do begin
        mBO.Load(mSelectedList.Strings[i],nil);
        if not(mbo.GetFieldValueAsBoolean('X_eshop_active')) then begin
         j:=j+1;
         mBO.SetFieldValueAsBoolean('X_eshop_active', true);
         mBO.save;
         end  else l:=l+1;
        WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(k));
        WaitWin.StepIt;
      end;
      WaitWin.Stop;
      NxShowSimpleMessage('Celkový počet karet:'+#9+IntToStr(k)+NxCrlf+
                          'Karet s příznakem eshop:'+#9+IntToStr(l)+NxCrLF+
                          'Karet bez příznaku ehsop:'+#9+IntToStr(j),mSite);
   end;
    if Index=2 then begin
      j:=0;
      l:=0;
      mNotFoundList:=TStringList.Create;
      mSelectedList:=TStringList.Create;
      TBusRollSiteForm(mSite).List.GetSelectedId(mSelectedList);
      k:=mSelectedList.Count;
      WaitWin.StartProgress('Čekejte, prosím ...', '', k);
      mBO:=mOS.CreateObject(Class_StoreCard);
      for i:=0 to mSelectedList.count-1 do begin
        mBO.Load(mSelectedList.Strings[i],nil);
        mBO.SetFieldValueAsBoolean('X_NotOnStore', true);
        mBO.save;
        WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(k));
        WaitWin.StepIt;
      end;
      WaitWin.Stop;
      NxShowSimpleMessage('Celkový počet karet:'+#9+IntToStr(k),mSite);
   end;
   if Index=3 then begin
      j:=0;
      l:=0;
      mNotFoundList:=TStringList.Create;
      mSelectedList:=TStringList.Create;
      TBusRollSiteForm(mSite).List.GetSelectedId(mSelectedList);
      k:=mSelectedList.Count;
      WaitWin.StartProgress('Čekejte, prosím ...', '', k);
      mBO:=mOS.CreateObject(Class_StoreCard);
      for i:=0 to mSelectedList.count-1 do begin
        mBO.Load(mSelectedList.Strings[i],nil);
        mBO.SetFieldValueAsBoolean('X_NotOnStore', False);
        mBO.save;
        WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(k));
        WaitWin.StepIt;
      end;
      WaitWin.Stop;
      NxShowSimpleMessage('Celkový počet karet:'+#9+IntToStr(k),mSite);
   end;
end;

begin
end.