uses 'eu.cyprian.japl.imp_buctu.ParseData', 'eu.cyprian.japl.imp_buctu.Progress';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import b. účtů';
  mAction.Items.Add('Nový import');
  //mAction.Items.Add('Revize');
  mAction.Hint := 'Provede import z csv';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @ImportData;

end;

procedure ImportData(sender:Tcomponent; index:integer);
var
 mSite:TsiteForm;
 mOS:TNxCustomObjectSpace;
 mRIBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mRow:TNxCustomBusinessObject;
 mList, mErrors:TStringList;
 mopenDLG:TOpenDialog;
 mParams, mParRow : TNxParameters;
 i, j, k:integer;
 mFirm_ID:String;
 mNew:string;
 mGRows : TMultiGrid;
 {'puv_cislo','nove_produktu','vyrobce','sortimen','nazev','popis','mj','dph','obj_cis'}
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:=msite.BaseObjectSpace;
  if index=0 then begin
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      try
        mList := TStringList.Create;
        mErrors :=Tstringlist.Create;
        mList.LoadFromFile(mOpenDlg.FileName);
        mParams := ParseData(mlist);
        j:=TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count;
        try
           ProgressInit(mSite, 'Import účtů...', j);
           for i := 1 to j - 1 do begin
           mNew := 'A';
           mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
           mFirm_ID:= GetFirm_ID(mos,trim(mParRow.ParamByName('zkratka').AsString));
           If not(NxIsEmptyOID(mFirm_ID)) then begin
              mRIBO:=mos.CreateObject(Class_Firm);
              mRIBO.load(mFirm_ID,nil);

              mRows:= mRIBO.GetLoadedCollectionMonikerForFieldCode(mRibo.GetFieldCode('Rows'));

              for i:=0 to mRows.Count-1 do begin
               if mRows.BusinessObject[i].GetFieldValueAsString('bankaccount') = mParRow.ParamByName('bank_ucet_c').AsString then mNew:='N';
              end;

              if mNew = 'A' then begin
                mRow:=mRows.AddNewObject;
                if not(NxIsBlank(MParRow.ParamByName('bank_kod').AsString)) then
                 mRow.SetFieldValueAsString('bankaccount',mParRow.ParamByName('bank_ucet_c').AsString)
                else
                 mRow.SetFieldValueAsString('bankaccount',mParRow.ParamByName('IBAN').AsString);
                mRow.SetFieldValueAsString('name',mParRow.ParamByName('bank_ucet_n').AsString);
                mRow.SetFieldValueAsString('SpecSymbol',mParRow.ParamByName('bank_ucet_s').AsString);
                mRIBO.save;
              end;
              mNew := 'A';
              mRIBO.free;
           end
            else
            begin
             mErrors.Add('ř. ' + IntToStr(i)+' - Firma nenalezena '+mParRow.ParamByName('nazev').AsString+#13#10+ExceptionMessage);
           end;

           ProgressSetPos(i+1);
           end;

            if (mErrors.Count > 0) then begin
                 NxMessageBox('Upozornění', 'Import účtů byl dokončen.'+#13#10+'Během importu nebyly nastaveny následující účty', mdWarning, mdbOk, 0, 0, false, nil);
                 NxShowEditorSite(mSite.SiteContext, mErrors.Text, True);
                 end else begin
                 NxMessageBox('Informace', 'Import byl dokončen bez chyb.', mdInformation, mdbOk, 0, 0, false, nil);
           end;


        except
          Showmessage('chyba: ' + ExceptionMessage);

        end;
      except
        Showmessage('chyba: ' + ExceptionMessage);

      end;
    end;
  finally
     ProgressDispose();
  end;
  end;

end;
begin
end.