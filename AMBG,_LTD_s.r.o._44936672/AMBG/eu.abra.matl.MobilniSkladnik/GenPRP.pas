uses '.const', 'MATL_functions.fcs';

procedure GenPRP (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mOuts, mErrors, mNewIDs: TStringList;
  i: Integer;
  mOutgoingTrBO, mInTrBO: TNxCustomBusinessObject;
  mNew_ID: String;
begin
  mOuts:=TStringList.Create;
  mErrors:=TStringList.Create;
  mNewIDs:=TStringList.Create;
  OS.SQLSelect(
    'select id from storedocuments where documenttype = ''22'' and '+
    'pmstate_id = '+QuotedStr(cFinState)+' and isavailablefordelivery = ''A'' and '+
    'docqueue_id = '+QuotedStr(cReVDQ)
  ,mOuts);

  if mOuts.Count > 0 then begin
    for i:=0 to mOuts.Count - 1 do begin
      mNew_ID:='';
      mNew_ID:= ITCreate(OS,mOuts[i],cRePDQ);
      if not NxIsEmptyOID(mNew_ID) then begin
        if ObjectExists(OS,mNew_ID,Class_IncomingTransfer) then begin
          mInTrBO:=OS.CreateObject(Class_IncomingTransfer);
          mInTrBO.Load(mNew_ID, nil);
          mInTrBO.PMChangeStateByTransition('~000000202','','');
          if mInTrBO.NeedSave then mInTrBO.Save;
          mInTrBO.Free;
          mNewIDs.Add(mNew_ID);
        end
        else begin
          mErrors.Add('Převodka výdej ID: '+mOuts[i]+' - žádné řádky k příjmu.');
        end;
      end
      else begin
        mErrors.Add('Převodka výdej ID: '+mOuts[i]+' - žádné řádky k příjmu.');
      end;
    end;
  end
  else begin
    mErrors.Add('Žádné převodky - výdej ke zpracování.');
  end;

  Success := True;

  if mErrors.Count = 0 then begin
    LogInfoStr := 'Bez chyb vznikly tyto nové převodky příjem:'+#13#10+mNewIDs.Text;
  end
  else begin
    LogInfoStr := 'Nově vzniklé převodky příjem: '+#13#10+mNewIDs.Text+#13#13+
                  'Chyby: '+#13#10+mErrors.Text;
  end;

  mErrors.Free;
  mNewIDs.Free;
  mOuts.Free;
end;

function ITCreate (AOS: TNxCustomObjectSpace; AOutTr_ID: String; ADQ: String): String;
var
  mImportMgr: TNxDocumentImportManager;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
begin
  mImportMgr:=NxCreateDocumentImportManager(AOS,Class_OutgoingTransfer,Class_IncomingTransfer);
  mImportMgr.AddInputDocument(AOutTr_ID);
  mInputParams:=TNxParameters.Create;
  mParam:=mInputParams.GetOrCreateParam(dtString,'DocQueue_ID'); // ŘD
  mParam.AsString:=ADQ;
  mParam:=mInputParams.GetOrCreateParam(dtString,'SelectedHeader'); // hlavička
  mParam.AsString:=mImportMgr.InputDocument.OID;
  mParam:=mInputParams.GetOrCreateParam(dtString,'Store_ID');
  mParam.AsString:=
    mImportMgr.InputDocument.GetFieldValueAsString('PlannedReverseDocumentStore_ID'); // Sklad

  mImportMgr.LoadParams(mInputParams);
  try
    mImportMgr.Execute;
    if mImportMgr.OutputDocument.NeedSave then mImportMgr.OutputDocument.Save;
    Result:=mImportMgr.OutputDocument.OID;
  except
    Result:= '';
  end;

  mImportMgr.Free;
  mInputParams.Free;
end;

begin
end.