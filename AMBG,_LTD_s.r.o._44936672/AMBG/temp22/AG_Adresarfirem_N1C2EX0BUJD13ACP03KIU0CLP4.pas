procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
  i : integer;
begin
    mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Provozovna';
  mAction.Hint := 'Zobrazí kartu z řádku';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportFO;
end;

Procedure ImportFO(sender:TComponent);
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
           if true then begin
            i:=2;
            //ProgressInit(mSite, 'Mažu datumy...', j);
            while (VarToStr(mSheet.Cells[i, 1]) <> '') do begin
                mStoreCardCode:=VarToStr(msheet.cells(i,1));
                mStoreCard_ID:='';
                mStoreCard_ID:=mos.SQLSelectFirstAsString('Select id from firms where firm_id is null and hidden=''N'' and code='+QuotedStr(mStoreCardCode),'');
                if not(NxIsEmptyOID(mStoreCard_ID)) then begin
                  Try
                    mStoreCardBO:=mOS.CreateObject(Class_Firm);
                    mStoreCardBO.load(mStoreCard_ID,nil);
                    mStoreCardBO.SetFieldValueAsString('ResidenceAddress_ID.X_Region',VarToStr(msheet.cells(i,6)));
                    if mStoreCardBO.NeedSave then mStoreCardBO.save;
                    mStoreCardBO.free;
                  except
                    NxShowSimpleMessage(ExceptionMessage, mSite);
                  end;
                end;
               Inc(i);
              //ProgressSetPos(i);
            end;


            mWB.Close;
            //ProgressDispose();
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