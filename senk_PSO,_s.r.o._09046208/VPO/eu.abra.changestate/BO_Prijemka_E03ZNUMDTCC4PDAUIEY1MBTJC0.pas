//uses 'eu.abra.sendinternalmail.sendinternalmail';


procedure SendInternalMail(AOS:TNxCustomObjectSpace; ATo:String; ACC:String; ABCC:String; ASubject:String; ABody:String; AAtachement:String; AFirm_ID:String; ADivision_ID:String; ABusOrder_ID:String);
Var
  mMailBO:TNxCustomBusinessObject;
  mMRecipients:TNxCustomBusinessMonikerCollection;
  mMailRecipient:TNxCustomBusinessObject;
begin
  if not(ato='') then begin
     mMailBO:=AOS.CreateObject('5C1HWDQDR3J4NAAYZRO5PWHLWK');
     mMailBO.New;
     mMailBO.Prefill;
     mMailBO.SetFieldValueAsString('EmailAccount_ID','1000000101');
     mMailBO.SetFieldValueAsString('Subject',ASubject);
     mMailbo.SetFieldValueAsInteger('SentState',1);
     mMailBO.SetFieldValueAsString('Body',ABody);
     mMailBO.SetFieldValueAsString('Firm_ID',AFirm_ID);
     mMailBO.SetFieldValueAsString('Division_ID',ADivision_ID);
     mMailBO.SetFieldValueAsString('BusOrder_ID',ABusOrder_ID);
     mMRecipients:=mMailBO.GetCollectionMonikerForFieldCode(mMailBO.GetFieldCode('Recipients'));

     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ATo);
     mMailRecipient.SetFieldValueAsInteger('EmailType',0);
     if not(acc='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ACC);
     mMailRecipient.SetFieldValueAsInteger('EmailType',1);
     end;
     if not(ABCC='') then begin
     mMailRecipient:=mMRecipients.AddNewObject;
     mMailRecipient.SetFieldValueAsString('Email',ABCC);
     mMailRecipient.SetFieldValueAsInteger('EmailType',2);
     end;





     mMailBO.Save;
     mMailBO.free;

  end;
end;

function scrEmailBusOrder(AOS : TNxCustomObjectSpace) : String;
const
  cSQL = 'SELECT ud.stringfieldvalue from userdata ud where ud.clsid=''54UQK50OEKGOJBINOV1U5OYSGK'' and ud.fieldcode=2000013 and ud.id=''1W10000101'' ';
var
  mList : TStringList;
  mEmail: string;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(cSQL, mList);
    Result:='';
    if mList.Count > 0 then
      mEmail:= (mList.Strings[0]);
      if NxIsValidEMail(mEmail,true) then Result:=mEmail;

  finally
    mList.Free;
  end;
end;

function scrEmailtechnik(AOS : TNxCustomObjectSpace) : String;
const
  cSQL = 'SELECT ud.stringfieldvalue from userdata ud where ud.clsid=''54UQK50OEKGOJBINOV1U5OYSGK'' and ud.fieldcode=2000016 and ud.id=''1W10000101'' ';
var
  mList : TStringList;
  mEmail: string;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(cSQL, mList);
    Result:='';
    if mList.Count > 0 then
      mEmail:= (mList.Strings[0]);
      if NxIsValidEMail(mEmail,true) then Result:=mEmail;

  finally
    mList.Free;
  end;
end;



procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mBusOrder, mActivity,mActivity2, mDivisionBO: TNxCustomBusinessObject;
 mIssuedOrderRow:TNxCustomBusinessObject;
 mRows: TNxCustomBusinessMonikerCollection;
 mActivity_ID, mActivity2_ID:String;
 i, k,index: integer;
 mto:string;
 OS: TNxCustomObjectSpace;
 mMailList:TStringList;
begin
   mMailList:=TStringList.Create;
   mRows:=Self.GetLoadedCollectionMonikerForFieldCode(self.getfieldcode('Rows'));
   for k:=0 to mRows.count-1 do begin
     mIssuedOrderRow:=mrows.BusinessObject[k];
     if not(NxIsEmptyOID(mIssuedOrderRow.GetFieldValueAsString('BusOrder_ID'))) then begin
        mBusOrder:=self.ObjectSpace.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
        mBusOrder.Load(mIssuedOrderRow.GetFieldValueAsString('BusOrder_ID'),nil);
        //NxShowSimpleMessage(FloatToStr(scrGetIOClosed(self.ObjectSpace,mBusOrder.OID)),nil);
        if(scrGetIOClosed(self.ObjectSpace,mBusOrder.OID)=0) then begin
          mActivity_ID:=scrGetActivity_ID(self.ObjectSpace,mBusOrder.OID);
          if not(NxIsEmptyOID(mActivity_ID)) then begin
            mActivity:=self.ObjectSpace.CreateObject('AVV1JYV5AVNOZHQCK0D4CJFUCS');
            mActivity.load(mActivity_ID,Nil);
            if mActivity.GetFieldValueAsString('Solverrole_ID')='1N00000101' then begin
              mActivity.SetFieldValueAsString('SolverRole_id','2N00000101');
             mActivity.Save;
            end;
          end;
          mActivity2_ID:=scrGetActivity2_ID(self.ObjectSpace,mBusOrder.OID);
          if not(NxIsEmptyOID(mActivity2_ID)) then begin
            mActivity2:=self.ObjectSpace.CreateObject('AVV1JYV5AVNOZHQCK0D4CJFUCS');
            mActivity2.load(mActivity2_ID,Nil);
            if mActivity2.GetFieldValueAsString('Solverrole_ID')='1310000101' then begin
              mActivity2.SetFieldValueAsString('SolverRole_id','2310000101');
              mActivity2.Save;
            end;
          end;
          if mBusOrder.GetFieldValueAsInteger('X_typ_zakazky')=1 then begin
          if not((mBusOrder.GetFieldValueAsString('X_stav')='1810000101')  or (mBusOrder.GetFieldValueAsString('X_stav')='3100000101')
          or (mBusOrder.GetFieldValueAsString('X_stav')='2Q50000101') or (mBusOrder.GetFieldValueAsString('X_stav')='3Q50000101')
          or (mBusOrder.GetFieldValueAsString('X_stav')='2810000101') or (mBusOrder.GetFieldValueAsString('X_stav')='3810000101')) then begin
            mBusOrder.SetFieldValueAsString('X_stav','1810000101');

            if not(NxIsEmptyOID(mActivity_ID)) then begin
            mActivity:=self.ObjectSpace.CreateObject('AVV1JYV5AVNOZHQCK0D4CJFUCS');
            mActivity.load(mActivity_ID,Nil);
            if not((mActivity.GetFieldValueAsString('Solverrole_ID')='1N00000101') or (mActivity.GetFieldValueAsString('Solverrole_ID')='2N00000101')) then
                mBusOrder.SetFieldValueAsString('X_stav','2810000101');
            if mActivity.GetFieldValueAsString('Solverrole_ID')='1N00000101' then begin
              mActivity.SetFieldValueAsString('SolverRole_id','2N00000101');
             mActivity.Save;


            end;
            end;
             if not(NxIsEmptyOID(mActivity2_ID)) then begin
                mActivity2:=self.ObjectSpace.CreateObject('AVV1JYV5AVNOZHQCK0D4CJFUCS');
                mActivity2.load(mActivity2_ID,Nil);
                if mActivity2.GetFieldValueAsString('Solverrole_ID')='1310000101' then begin
                  mActivity2.SetFieldValueAsString('SolverRole_id','2310000101');
                 mActivity2.Save;
                end;
          end;
            if not(mMailList.Find(mBusOrder.OID,index)) then mMailList.Add(mBusOrder.OID);



          end;
          end;
        end;
        try
         if mbusorder.needsave then mBusOrder.save;
        except
         NxShowSimpleMessage(ExceptionMessage,nil);
        end;
        mBusOrder.Free;

     
     end;
   end;
   if mMailList.count>0 then begin
         for i:=0 to mMailList.count-1 do begin
             OS:=self.ObjectSpace;
             mBusOrder:=os.CreateObject(Class_BusOrder);
             mbusorder.Load(mMailList.Strings[i],nil);
             mDivisionBO:=OS.CreateObject('O1X54EUXPZCL35CH000ILPWJF4');
             mDivisionBO.Load(mBusOrder.GetFieldValueAsString('Division_ID'),nil);
             if not(NxIsBlank(mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak'))) then mTo:=mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak') else
             mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');
             SendInternalMail(OS, mto,'',scrEmailBusOrder(OS),
                         'Změna stavu na zakázce '+mBusOrder.GetFieldValueAsString('Code'),'Zakázka '+mBusOrder.GetFieldValueAsString('Code')+' '+mBusOrder.GetFieldValueAsString('Name')+' je kompletně naskladněna',
                         'Přílohy',self.GetFieldValueAsString('Firm_ID'),mBusOrder.GetFieldValueAsString('Division_ID'),mBusOrder.OID);

             mBusOrder.Free;
             mDivisionBO.Free;
         end;
   end;

end;

function scrGetActivity_ID(AOS : TNxCustomObjectSpace; AValue : string) : string;
const
  cSQL = 'select id from crmactivities where actqueue_id=''1000000101'' and  busorder_id=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function scrGetActivity2_ID(AOS : TNxCustomObjectSpace; AValue : string) : string;
const
  cSQL = 'select id from crmactivities where actqueue_id=''1800000101'' and  busorder_id=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;


function scrGetIOClosed(AOS : TNxCustomObjectSpace; AValue : string) : Extended;
const
  cSQL = 'select sum(Quantity-deliveredquantity) from issuedorders2 where busorder_id=''%s'' and quantity>=deliveredquantity';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mMessage:string;
begin
   if self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows')).FirstBusinessObject.GetFieldValueAsString('BusOrder_ID.X_stav')='3100000101' then begin
     mMessage:='naskladněn materiál ve stavu S100! Zakázka nebyla v informačních systémech potvrzena a objednána! Příjemku je třeba odpojit, zkontrolovat a případně doplnit následující:<br>'+
   '- nastavení stavu hlášení „potvrdit smlouvu“ v IS Klaes<br>'+
   '- provedení TPV exportu z IS Klaes<br>'+
   '- úplnost dokladů v souvislostech IS Abra<br>'+
   '- existenci dokumentu  '+self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows')).FirstBusinessObject.GetFieldValueAsString('BusOrder_ID.Code')+'-SMLOUVA-KLAES-TPV.pdf v přílohách IS Abra<br><br>'+
   'Za správné zadání zakázky v systému zodpovídá obchodní zástupce a technolog. Bez správného zadání zakázky nelze kontrolovat a vyhodnocovat její stav!<br><br>'+
   'V případě potřeby doplnění TPV exportu je nutné odpojit objednávky vydané!';
     NxShowSimpleMessage(mMessage,nil);
     SendInternalMail(self.ObjectSpace, self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows')).FirstBusinessObject.GetFieldValueAsString('BusOrder_ID.Division_ID.X_mail_notifikace_zak'),scrEmailtechnik(self.ObjectSpace),scrEmailBusOrder(self.ObjectSpace),
                         'Chyba stavu na zakázce '+self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows')).FirstBusinessObject.GetFieldValueAsString('BusOrder_ID.Code'),
                         'U zakázky '+self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows')).FirstBusinessObject.GetFieldValueAsString('BusOrder_ID.Code')+' '+self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows')).FirstBusinessObject.GetFieldValueAsString('busOrder_ID.Name')+' '+mMessage
                         ,'',self.GetFieldValueAsString('Firm_ID'),self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows')).FirstBusinessObject.GetFieldValueAsString('Division_ID'),
                         self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows')).FirstBusinessObject.GetFieldValueAsString('BusOrder_ID'));
    end;
  aResult:=True;
end;

begin
end.