uses 'eu.abra.rone_automaticka_fakturace.Constants',
     'eu.abra.rone_automaticka_fakturace.uScFuncOS',
     'eu.abra.rone_automaticka_fakturace.Commons',
     'eu.abra.rone_automaticka_fakturace.Process';

procedure _CanEdit_Hook(Self: TDynSiteForm; var ACanEdit: Boolean);
var mBO: TNxCustomBusinessObject;
    mFrm: TForm;
    mInfoText: string;
    mLbl: TLabel;
    mBtn: TButton;
begin
  mInfoText:= GetValueFromStorageOS(cABillingAlreadyBeenProcessed, Self.BaseObjectSpace, '');
  if mInfoText = '' then Exit; // Ak neni text nevyvola se ani zobrazeni
  try
    mBO:= Self.CurrentObject;
    if GetStavZpracovani(mBO) > 0 then
    begin
      mFrm:= TForm.Create(Self);
      mFrm.Caption:= Application.Title;
      mFrm.BorderIcons:= nil;
      mFrm.AutoScroll:= False;

      mLbl:= TLabel.Create(mFrm);
      with mLbl do
      begin
        Parent := mFrm;
        Left := 0;
        Top := 0;
        Width := 616;
        Height := 90;
        Alignment := taCenter;
        Caption := mInfoText;
        Font.Color := clWindowText;
        Font.Name := 'Arial';
        Font.Style := nil;
        Font.Size:= 12;
        ParentFont := False;
        AutoSize:= True;
      end;
      mBtn:= TButton.Create(mFrm);
      with mBtn do
      begin
        Parent := mFrm;
        Top := mLbl.Height + 8;
        Width := 120;
        Height := 30;
        Caption := 'OK';
        Font.Color := clWindowText;
        Font.Height := -10;
        Font.Name := 'Arial';
        Font.Style := nil;
        ParentFont := False;
        TabOrder := 0;
        ModalResult:= mrOk;
      end;

      mFrm.ClientHeight:= mLbl.Height + 45;
      mFrm.ClientWidth:= mLbl.Width;
      mBtn.Left:= (mLbl.Width - mBtn.Width) div 2;
      mFrm.Left:= (Self.Width - mFrm.Width) div 2;
      mFrm.Top:= (Self.Height - mFrm.Height) div 2;

      NxShowModal(mFrm, Self);

      ACanEdit:= GetValueFromStorageOS(cABillingCanEditII, Self.BaseObjectSpace, '') = 'A';
    end;
  except
    // Ak nastane vyjimka tak ji sežerem.
  end;
end;

procedure actFaktClick(Sender: TAction; Index: Integer);
begin
  case Index of
    0: ProcessIDI(Sender);
  end;
end;

function GetRightsParam(AParam: TNXParameters; const ADataType: TNxDataType;
  const AName: string; const AKind: TNxParamKind = pkInput): TNxParameter;
var i: Integer;
begin
  Result:= nil;
  for i:= 0 to AParam.Count - 1 do
    if Copy(AParam.Params[i].Name, 1, 27) = AName + ':' then
    begin
      Result:= AParam.Params[i];
      break;
    end;
end;

{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var mAct: TMultiAction;
    mPrvileg, mPrvileg1: TNXParameters;
    mSuper: Boolean;
begin
  try
    mPrvileg:= TNXParameters.Create;
    try
      GetEffectiveFunctionSecurityRights(Self.CompanyCache, Self.BaseObjectSpace, '5XOXR1PS5OAOR0NCB1MKDXURCO', NxGetActualUserID(Self.BaseObjectSpace), mPrvileg);
      mSuper:= mPrvileg.ParamAsBoolean('G1TDNZSKTVCL33N2010DELDFKK:Supervisor', False);
      mPrvileg1:= GetRightsParam(mPrvileg, dtList, '5XOXR1PS5OAOR0NCB1MKDXURCO').AsList;
      mPrvileg1:= GetRightsParam(mPrvileg1, dtList, '5XOXR1PS5OAOR0NCB1MKDXURCO').AsList;
      if (mSuper) or (GetRightsParam(mPrvileg1, dtBoolean, 'K2G1HCKGPINONBTITSDOE1FCVW').AsBoolean) then
      begin
        mAct:= Self.GetNewMultiAction;
        mAct.Name:= 'actFakt';
        mAct.Caption:= resSpracujFV;
        mAct.Category:= 'tabList';
        mAct.Items.Add(resSpracujFV);
        mAct.OnExecuteItem:= @actFaktClick;
      end;
    finally
      mPrvileg.Free;
    end;
  except
    //Ak je problém s načtením práv tak víjimku sežerem a talčítko nebude vyditelné
  end;
end;

begin
end.