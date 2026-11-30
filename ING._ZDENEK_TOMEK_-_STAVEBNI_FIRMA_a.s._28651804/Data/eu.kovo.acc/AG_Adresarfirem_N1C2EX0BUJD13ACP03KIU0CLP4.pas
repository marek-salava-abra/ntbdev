uses 'eu.kovo.acc.ParseData', 'eu.kovo.acc.Progress';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import klíčů';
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
 mSMBO, mBlobData:TNxCustomBusinessObject;
 mPLRows:TNxCustomBusinessMonikerCollection;
 mPLRow:TNxCustomBusinessObject;
 mList, mKeyList:TStringList;
 mopenDLG:TOpenDialog;
 mParams, mParRow : TNxParameters;
 i, j, k, z:integer;
 mFirm_ID:String;
 mNew:Boolean;
 mGRows : TMultiGrid;
 mString, mTmpStr:String;
 {'puv_cislo','nove_produktu','vyrobce','sortimen','nazev','popis','mj','dph','obj_cis'}
begin
 mKeyList:=TStringList.Create;

 mSite:=TComponent(sender).BusRollSite;
 mOS:=msite.BaseObjectSpace;
 mString:=NxEvalObjectExprAsString(TBusRollSiteForm(msite).CurrentObject,'NxGetAdrKeysDefinition(1,-1)');
 for z:=0 to 150 do begin
  mTmpStr:=NxEvalObjectExprAsString(TBusRollSiteForm(msite).CurrentObject,'NxGetAdrKeysDefinition(1,'+inttostr(z)+')');
  //NxShowSimpleMessage(mTmpStr,mSite);
  if not(NxIsBlank(mTmpStr)) then mKeyList.Add(trim(UpperCase(mTmpStr)));
  //if trim(UpperCase(mTmpStr))='PLYNÁRNY' then NxShowSimpleMessage(IntToStr(z),mSite);
 end;
  if index=0 then begin
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      try
        mList := TStringList.Create;
        mList.LoadFromFile(mOpenDlg.FileName);
        mParams := ParseData(mlist);
        j:=TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count;
        try
           ProgressInit(mSite, 'Import klíčů...', j);
           for i := 0 to j - 1 do begin
                     mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
                     mFirm_ID:='';
                     mFirm_ID:=GetFirm_ID(mOS,NxSearchReplace(mParRow.ParamByName('TinyID').AsString,'"','',[srall]));
                     if not(NxIsEmptyOID(mFirm_ID)) then begin
                     mSMBO:=mos.CreateObject(Class_firm);
                     k:=mKeyList.IndexOf(UpperCase(NxSearchReplace(mParRow.ParamByName('KeyName').AsString,'"','',[srall])));

                     mSMBO.Load(mFirm_ID,nil);
                     //NxShowSimpleMessage(msmbo.GetFieldValueAsString('K1'),mSite);
                     mSMBO.SetFieldValueAsString('K1',Copy(mSMBO.GetFieldValueAsString('K1'),0,k)+'1'+Copy(mSMBO.GetFieldValueAsString('K1'),k+2,255-(k+1)));
                     //NxShowSimpleMessage(msmbo.GetFieldValueAsString('K1'),mSite);
                     mSMBO.save;
                     mSMBO.free;
                     end;
           ProgressSetPos(i+1);
           end;



        finally
          ProgressDispose();

        end;
      finally
      end;
    end;
  finally
  end;
  end;

end;

function GetBlobContentAsString(ABO: TNxCustomBusinessObject; AFieldName: String): String;
var
  mParams: TNxParameters;
  mFields: TStringList;
begin
  mParams := TNxParameters.Create;
  try
    mFields := TStringList.Create;
    try
      mFields.Add(AFieldName);
      ABO.GetFields(mFields, mParams);
      ABO.GetFieldValues(mParams);
      Result := mParams.ParamByName(AFieldName).AsString;
    finally
      mFields.Free;
    end;
  finally
    mParams.Free;
  end;
end;


begin
end.