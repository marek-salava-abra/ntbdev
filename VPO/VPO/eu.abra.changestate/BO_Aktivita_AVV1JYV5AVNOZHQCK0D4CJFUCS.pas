
{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mBusOrder: TNxCustomBusinessObject;
 OS: TNxCustomObjectSpace;
 mDivisionBO:TNxCustomBusinessObject;
 mTo:String;
 mCount:integer;
begin
 if self.GetFieldValueAsString('ActQueue_ID')='1400000101' then begin
   if self.GetFieldValueAsInteger('Status')=1 then begin
     mBusOrder:=self.ObjectSpace.CreateObject(Class_BusOrder);
     mBusOrder.Load(self.GetFieldValueAsString('BusOrder_ID'),nil);
     mBusOrder.SetFieldValueAsString('X_stav','2810000101');
     if mBusOrder.NeedSave then mBusOrder.save;
     mBusOrder.free;
   end;
   if self.GetFieldValueAsInteger('Status')=2 then begin
     mBusOrder:=self.ObjectSpace.CreateObject(Class_BusOrder);
     mBusOrder.Load(self.GetFieldValueAsString('BusOrder_ID'),nil);
     mBusOrder.SetFieldValueAsString('X_stav','3810000101');
     if mBusOrder.NeedSave then mBusOrder.save;
     mBusOrder.free;
   end;
 end;
 if (self.getfieldvalueasstring('ActQueue_ID')='1000000101')  then begin
 mBusOrder:=self.ObjectSpace.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
 mBusOrder.Load(self.GetFieldValueAsString('BusOrder_ID'),nil);
 if not(NxIsEmptyOID(mBusOrder.GetFieldValueAsString('X_FirmOffice_ID')))
  and (osNew in Self.State) then self.SetFieldValueAsString('FirmOffice_ID',mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'));
 mBusOrder.Free;
 end;
 if self.getfieldvalueasstring('ActQueue_ID')='1000000101' then begin
    if not((self.GetFieldValueAsString('SolverRole_ID')='1N00000101') or (self.GetFieldValueAsString('SolverRole_ID')='2N00000101')) and (self.GetFieldValueAsInteger('Status')<2)then begin
       mBusOrder:=self.ObjectSpace.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
       mBusOrder.Load(self.GetFieldValueAsString('BusOrder_ID'),nil);
       //if (mBusOrder.GetFieldValueAsString('X_Stav')='1810000101') then begin // koment 23.5.2023
       //původně bylo  not(mBusOrder.GetFieldValueAsString('X_Stav')='2810000101') tzn z libovolného stavu  se to dostalo do S750
       if (mBusOrder.GetFieldValueAsString('X_Stav') in ['1810000101','2100000101','1Q10000101']) then begin
       if not(self.GetFieldValueAsBoolean('X_ExternalPlan')) and (mBusOrder.GetFieldValueAsString('X_Stav')='1810000101') then mBusOrder.SetFieldValueAsString('X_stav','2810000101');
       OS:=self.ObjectSpace;
             mDivisionBO:=OS.CreateObject('O1X54EUXPZCL35CH000ILPWJF4');
             mDivisionBO.Load(mBusOrder.GetFieldValueAsString('Division_ID'),nil);
             if not(NxIsBlank(mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak'))) then mTo:=mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak') else
             mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');

       //odkomentováno 14.4.2026 po call s L. Zdvořilý
       SendInternalMail(OS, mto,'',scrEmailBusOrder(OS),
                         'Změna stavu na zakázce '+mBusOrder.GetFieldValueAsString('Code'),'Zakázka '+mBusOrder.GetFieldValueAsString('Code')+' '+mBusOrder.GetFieldValueAsString('Name')+' má naplánovanou montáž.'
                         +chr(10)+chr(13)+chr(10)+chr(13)+
                         'Termín: '+DateToStr(self.GetFieldValueAsDateTime('SheduledStart$DATE'))+chr(10)+chr(13)+
                         'Montážní skupina: '+self.GetFieldValueAsString('SolverRole_ID.Name')+chr(10)+chr(13)+
                         'Adresa stavby: '+self.GetFieldValueAsString('FirmOffice_ID.Address_ID.Street')+' '+self.GetFieldValueAsString('FirmOffice_ID.Address_ID.city')
                         +chr(10)+chr(13)+chr(10)+chr(13)+'Při přeplánovaní na jiný termín již není email znovu zasílán!',
                         'Přílohy',self.GetFieldValueAsString('Firm_ID'),mBusOrder.GetFieldValueAsString('Division_ID'),mBusOrder.OID);
       //konec odkomentování

       end;
       mBusOrder.save;

    end;
    if  (self.GetFieldValueAsInteger('Status')=2) then begin
       mCount:=self.ObjectSpace.SQLSelectFirstAsInteger('Select count(id) from crmactivities where not(id='+QuotedStr(self.OID)+') and (actqueue_id=''1000000101'' or actqueue_id=''1910000101'') and busorder_id='+QuotedStr(self.GetFieldValueAsString('BusOrder_ID'))+' and status<2 ',0);
       if mCount=0 then begin
       mBusOrder:=self.ObjectSpace.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
       mBusOrder.Load(self.GetFieldValueAsString('BusOrder_ID'),nil);
        if not((mBusOrder.GetFieldValueAsString('X_Stav')='3810000101') or (mBusOrder.GetFieldValueAsString('X_Stav')='2Q50000101')
            or (mBusOrder.GetFieldValueAsString('X_Stav')='3Q50000101') or (mBusOrder.GetFieldValueAsString('X_Stav')='4810000101')
            or (mBusOrder.GetFieldValueAsString('X_Stav')='1A40000101'))
        then begin
        if not(self.GetFieldValueAsBoolean('X_ExternalPlan')) then mBusOrder.SetFieldValueAsString('X_stav','3810000101');
        OS:=self.ObjectSpace;
             mDivisionBO:=OS.CreateObject('O1X54EUXPZCL35CH000ILPWJF4');
             mDivisionBO.Load(mBusOrder.GetFieldValueAsString('Division_ID'),nil);
             if not(NxIsBlank(mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak'))) then mTo:=mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak') else
             mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');
              SendInternalMail(OS, mto,'',scrEmailBusOrder(OS),
                         'Změna stavu na zakázce '+mBusOrder.GetFieldValueAsString('Code'),'Zakázka '+mBusOrder.GetFieldValueAsString('Code')+' '+mBusOrder.GetFieldValueAsString('Name')+' ma dokončenou montáž',
                         'Přílohy',self.GetFieldValueAsString('Firm_ID'),mBusOrder.GetFieldValueAsString('Division_ID'),mBusOrder.OID);
       end;
       mBusOrder.save;
       end;

    end;
 end;

end;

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

begin
end.