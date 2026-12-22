procedure _CanSaveNow_Hook(Self: TDynSiteForm; var ACanSaveNow: Boolean);
var
  mBO: TNxCustomBusinessObject;
  mDL, mFP, mFV, mZL, mCredit:Extended;
  mUser:TNxCustomBusinessObject;
begin
  mUser:=Self.BaseObjectSpace.CreateObject(Class_SecurityUser);
  mBO := Self.CurrentObject;
  try
    mUser.Load(NxGetActualUserID_1(mBO),nil);
    if not(mUser.GetFieldValueAsBoolean('U_CreditOver')) then
    begin
     if mbo.GetFieldValueAsBoolean('Firm_ID.CheckCredit') then begin
      //NxShowSimpleMessage('Kontrola kreditu',nil);
      mCredit:=mBO.GetFieldValueAsFloat('Firm_ID.Credit');
      mZL :=GetSumZL(mBO.ObjectSpace, mBO.GetFieldValueAsString('Firm_ID'));
      mFV :=GetSumFV(mBO.ObjectSpace, mBO.GetFieldValueAsString('Firm_ID'));
      mFP :=GetSumFP(mBO.ObjectSpace, mBO.GetFieldValueAsString('Firm_ID'));
      mDL :=GetSumDL(mBO.ObjectSpace, mBO.GetFieldValueAsString('Firm_ID'));
      if ((mFV+mBO.GetFieldValueAsFloat('localamount')-mFP-mZL+(mDL*1.3))>mCredit) then
      begin
        NxShowSimpleMessage('Tímto dokladem dojde k překročení povoleného kreditu včetně tolerance pro firmu '+mBO.GetFieldValueAsString('Firm_id.Name')+Chr(10)+Chr(13)+
        'Kredit  '+FormatFloat(',0.00',mCredit)+Chr(10)+Chr(13)+
        'FV      '+FormatFloat(',0.00',mFV)+Chr(10)+Chr(13)+
        'FP      '+FormatFloat(',0.00',mfP)+Chr(10)+Chr(13)+
        'ZL      '+FormatFloat(',0.00',mZL)+Chr(10)+Chr(13)+
        'DL cca  '+FormatFloat(',0.00',mDL)+Chr(10)+Chr(13)+Chr(10)+Chr(13)+
        'Doklad se uloží, ale DO VYROVNÁNÍ POHLEDÁVEK NEOBJEDNÁVEJTE A NEDODÁVEJTE ZBOŽÍ.'+Chr(10)+Chr(13)+
        'KONTAKTUJTE PŘÍSLUŠNÉHO OBCHODNÍHO ZÁSTUPCE PRO VYŘEŠENÍ OTÁZKY KREDITU',Self.GetSiteAppForm);
      end;
    end;
   end;
  finally
   mUser.Free;
   mBO.Free;
  end;
  ACanSaveNow:=True;
end;

function GetSumZL(AOS : TNxCustomObjectSpace; aFirm_ID : string) : Extended;
const
  cSQL = 'SELECT sum(LocalPaidAmount-LocalUsedAmount) from IssuedDInvoices where firm_id=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aFirm_ID]), mList);
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0])
      else Result:=0;
  finally
    mList.Free;
  end;
end;

function GetSumFV(AOS : TNxCustomObjectSpace; aFirm_ID : string) : Extended;
const
  cSQL = 'SELECT sum(LocalAmount-localpaidamount-LocalCreditAmount+localPaidCreditamount) from issuedinvoices where firm_id=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aFirm_ID]), mList);
    //NxShowSimpleMessage(Format(cSQL, [aFirm_ID]),nil);
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0])
      else Result:=0;
  finally
    mList.Free;
  end;
end;

function GetSumFP(AOS : TNxCustomObjectSpace; aFirm_ID : string) : Extended;
const
  cSQL = 'SELECT sum(LocalAmount-localpaidamount-LocalCreditAmount+localPaidCreditamount) from receivedinvoices where firm_id=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aFirm_ID]), mList);
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0])
      else Result:=0;
  finally
    mList.Free;
  end;
end;

function GetSumDL(AOS : TNxCustomObjectSpace; aFirm_ID : string) : Extended;
const
  cSQL = 'SELECT sum(SD2.LocalTAmount) from StoreDocuments sd left join StoreDocuments2 sd2 on SD2.parent_id=sd.id where sd.IsAvailableForDelivery=''A'' and sd.documenttype=''21'' and sd.firm_id=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aFirm_ID]), mList);
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0])
      else Result:=0;
  finally
    mList.Free;
  end;
end;

begin
end.