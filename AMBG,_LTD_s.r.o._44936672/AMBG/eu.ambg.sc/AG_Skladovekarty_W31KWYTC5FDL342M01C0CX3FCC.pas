uses 'eu.ambg.sc.progress', 'eu.ambg.sc.fce';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import XLS';
  mAction.Items.Add('Import dat z XLS');
  mAction.Hint := 'Import z Excelu';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @ImportXLS;

  {mAction2 := Self.GetNewMultiAction;
  mAction2.ShowControl := True;
  mAction2.ShowMenuItem := True;
  mAction2.Caption := 'Import RON';
  mAction2.Items.Add('Import RON');
  mAction2.Hint := 'Import z RONu';
  mAction2.Category := 'tabList';
  mAction2.OnExecuteItem := @ImportRON;  }
//  mAction.OnUpdate := @ImportTXT_OnUpdate;
end;



Procedure ImportXLS(sender:TComponent;Index:integer);
var
 mSite:TSiteForm;
 mOpenDlg:TOpenDialog;
 mOS:TNxCustomObjectSpace;
 mExcel, mWB, mSheet: Variant;
 i, j:integer;
 mStoreCardCode, mStoreCard_ID:string;
 mStoreCardBO:TNxCustomBusinessObject;
 mDate:Extended;
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:=msite.BaseObjectSpace;
 mOpenDlg:=TOpenDialog.Create(sender);
 mOpenDlg.Title := 'Import z Excelu';
    mOpenDlg.Filter := 'Soubory aplikace Excel (*.xls, *.xlsx)| *.xls;*.xlsx';
    if mOpenDlg.Execute then begin
      try

        mExcel := CreateOleObject('Excel.Application');
        mWB := mExcel.Workbooks.Open(mOpenDlg.FileName);
        mSheet := mWB.Sheets[1];
        j:=mSheet.UsedRange.Rows.Count;
           if Index=0 then begin
            i:=2;
            ProgressInit(mSite, 'Mažu datumy...', j);
            while (VarToStr(mSheet.Cells[i, 1]) <> '') do begin
                mStoreCardCode:=VarToStr(msheet.cells(i,5))+'-'+VarToStr(msheet.cells(i,6));
                mStoreCard_ID:='';
                if not(mStoreCardCode='-') then mStoreCard_ID:=GetSC_ID(mOS,mStoreCardCode);
                if not(NxIsEmptyOID(mStoreCard_ID)) then begin
                  Try
                    mStoreCardBO:=mOS.CreateObject(Class_storeCard);
                    mStoreCardBO.load(mStoreCard_ID,nil);
                    mStoreCardBO.SetFieldValueAsDateTime('X_EstimatedPLMDate',0);
                    mStoreCardBO.SetFieldValueAsDateTime('X_EstimatedPLMDate2',0);
                    if mStoreCardBO.NeedSave then mStoreCardBO.save;
                    mStoreCardBO.free;
                  except
                    NxShowSimpleMessage(ExceptionMessage, mSite);
                  end;
                end;
               Inc(i);
              ProgressSetPos(i);
            end;
            //mWB.Close;
            ProgressDispose();
            i:=2;
            ProgressInit(mSite, 'Přidávám datumy...', j);
            while (VarToStr(mSheet.Cells[i, 1]) <> '') do begin
                mStoreCardCode:=VarToStr(msheet.cells(i,5))+'-'+VarToStr(msheet.cells(i,6));
                mStoreCard_ID:='';
                if not(mStoreCardCode='-') then mStoreCard_ID:=GetSC_ID(mOS,mStoreCardCode);
                if not(NxIsEmptyOID(mStoreCard_ID)) then begin
                  Try
                    mStoreCardBO:=mOS.CreateObject(Class_storeCard);
                    mStoreCardBO.load(mStoreCard_ID,nil);
                    if not(VarToStr(mSheet.cells(i,13))='Available') then begin
                      try
                        mDate:=StrToDateTime(VarToStr(msheet.Cells(i,13)));
                        //if (i>6) and (i<20)  then             NxShowSimpleMessage(DateTimeToStr(mDate),msite);
                      except
                        mdate:=0;
                      end;
                     if mStoreCardBO.GetFieldValueAsDateTime('X_EstimatedPLMDate')=0 then mStoreCardBO.SetFieldValueAsDateTime('X_EstimatedPLMDate',mDate);
                     if mDate>mStoreCardBO.GetFieldValueAsDateTime('X_EstimatedPLMDate2') then mStoreCardBO.SetFieldValueAsDateTime('X_EstimatedPLMDate2',mDate);
                     if mDate<mStoreCardBO.GetFieldValueAsDateTime('X_EstimatedPLMDate') then mStoreCardBO.SetFieldValueAsDateTime('X_EstimatedPLMDate',mDate);

                    end;
                    {if mStoreCardBO.NeedSave then} mStoreCardBO.save;
                    mStoreCardBO.free;
                  except
                    NxShowSimpleMessage(ExceptionMessage, mSite);
                  end;
                end;
               Inc(i);
              ProgressSetPos(i);
            end;
            mWB.Close;
            ProgressDispose();
            TBusRollSiteForm(mSite).RefreshData;
          end;

         mExcel.Quit;
       except
        NxShowSimpleMessage(ExceptionMessage,msite);
       end;
    end;
end;


begin
end.