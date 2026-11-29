uses 'eu.abra.vpo.SplitBusOrder.fce';


{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
begin
     if AFieldCode=self.GetFieldCode('X_stav') then begin
         if not(AValue=AOriginalValue) then self.SetFieldValueAsDateTime('X_datum_zmena',Now);
     
     end;
     {if AFieldCode=self.GetFieldCode('Firm_ID') then begin
        if not(AValue.AsString=AOriginalValue.AsString) then begin

          self.SetFieldValueAsString('Name',self.GetFieldValueAsString('Firm_ID.Name'));
        end;
     end;}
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

{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mCount: Integer;
 mSuma, mSumaOP: Extended;
 mValue, mSendMail: String;
 mheader, RO_ID, mTo, mEmailControlPayment: string;
 mDivisionBO, mChangeBO:TNxCustomBusinessObject;
 mResList:TStringList;
 i:integer;
 mReservationBO, mReceivedOrderBO, mRORowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
begin
  if not(NxIsEmptyOID(self.GetFieldValueAsString('U_temp_ID'))) then self.SetFieldValueAsString('Parent_ID',self.GetFieldValueAsString('U_temp_ID'));
  if self.GetFieldValueAsDateTime('ClosingDate$DATE')>1 then self.SetFieldValueAsString('X_Stav','4810000101');
  if not(NxIsEmptyOID(self.GetFieldValueAsString('Parent_ID'))) and NxIsEmptyOID(self.GetFieldValueAsString('X_Firmoffice_ID')) then self.SetFieldValueAsString('X_Firmoffice_ID',self.GetFieldValueAsString('parent_id.X_Firmoffice_ID'));
  //if self.GetFieldValueAsInteger('X_typ_zakazky')=1 then begin
  if true then begin
  self.GetOriginalValue('X_stav',mValue);
  try
    if (not(mvalue=self.GetFieldValueAsString('X_Stav'))) or NxIsEmptyOID(mValue) or NxIsBlank(mValue) or
     NxIsEmptyOID(self.GetFieldValueAsString('X_Stav')) or NxIsBlank(self.GetFieldValueAsString('X_Stav')) then begin
    //if true then begin
       mChangeBO:=self.ObjectSpace.CreateObject('B2RSLK5ZTMVO5GMYNB3V1NURHC');
       mChangeBO.new;
       mChangeBO.SetFieldValueAsString('code',self.GetFieldValueAsString('Code'));
       mChangeBO.SetFieldValueAsString('X_State_ID',self.GetFieldValueAsString('X_stav'));
       mChangeBO.SetFieldValueAsDateTime('X_date_change',Now);
       mChangeBO.SetFieldValueAsString('X_User',NxGetActualUserID(self.ObjectSpace));
       mChangeBO.SetFieldValueAsString('X_BusOrder_ID',self.OID);
       mChangeBO.Save;
       mChangeBO.Free;
    end;
  except
  end;
  if (self.getfieldvalueasstring('X_stav')='1Q10000101') and not(mValue='1Q10000101') then begin
   mcount:=scrGetCount_ID(Self.ObjectSpace,'IO2.BusOrder_ID',Self.OID);
        if mcount=0 then begin
         mheader:=scrGetHeader_ID(Self.ObjectSpace,'Ro2.BusOrder_ID',Self.OID);
         if not(NxIsEmptyOID(mheader)) then RO_ID:=CreateReceipt(self.ObjectSpace,mheader);
         
   
        end;
   end;
   if (self.getfieldvalueasstring('X_stav')='2100000101') and not(mValue='2100000101') then begin
     // vytvoření rezervací nad OP
      mResList:=TStringList.create;
      self.ObjectSpace.SQLSelect(format('select r.id from reservations r left join receivedorders2 ro2 on ro2.id=r.owner_id '+
                                        'left join receivedorders ro on ro.id=ro2.parent_id '+
                                        'where r.busorder_id=''%s'' and ro.docqueue_id=''B200000101'' ',[self.OID]),mResList);
      if mResList.Count=0 then begin
         mheader:=scrGetHeader_ID(Self.ObjectSpace,'Ro2.BusOrder_ID',Self.OID);
         if not(NxIsEmptyOID(mheader)) then begin
           mReceivedOrderBO:=self.ObjectSpace.CreateObject(Class_ReceivedOrder);
           mReceivedOrderBO.Load(mheader,nil);
           mRows:=mReceivedOrderBO.GetLoadedCollectionMonikerForFieldCode(mReceivedOrderBO.GetFieldCode('Rows'));
           for i:=0 to mRows.Count-1 do begin
             mRORowBO:=mRows.BusinessObject[i];
             if mRORowBO.GetFieldValueAsInteger('RowType')=3 then begin
                     mReservationBO:=self.ObjectSpace.CreateObject(Class_Reservation);
                     mReservationBO.New;
                     mreservationbo.Prefill;
                     mReservationBO.SetFieldValueAsString('StoreCard_ID',mRORowBO.GetFieldValueAsString('StoreCard_ID'));
                     mReservationBO.SetFieldValueAsString('Qunit',mRORowBO.GetFieldValueAsString('Qunit'));
                     mReservationBO.SetFieldValueAsString('Store_ID',mRORowBO.GetFieldValueAsString('Store_ID'));
                     mReservationBO.SetFieldValueAsFloat('Reserved',mRORowBO.GetFieldValueAsFloat('Quantity'));
                     mReservationBO.SetFieldValueAsString('Owner_id',mRORowBO.OID);
                     mReservationBO.SetFieldValueAsInteger('OwnerKind',0);
                     mReservationBO.SetFieldValueAsString('BusOrder_ID',mRORowBO.GetFieldValueAsString('BusOrder_ID'));
                     mReservationBO.SetFieldValueAsDateTime('DateFrom$DATE',Date);
                     mReservationBO.SetFieldValueAsDateTime('DateTo$DATE',Date+150);
                     mReservationBO.save;
                     mReservationBO.free;
             end;
           end;
         end;
      end;
      mResList.Free;
     // konec vytvoření rezervací nad OP
     mSuma := scrGetSuma(Self.ObjectSpace,Self.OID) +scrGetSuma2(Self.ObjectSpace,Self.OID) ;
     msumaOP := scrGetSumaOP(Self.ObjectSpace,Self.OID);
     mSendMail := scrSendMail(self.ObjectSpace,'Code',NxLeft(self.GetFieldValueAsString('Code'),2));
      if (mSuma=0) and (mSumaOP>9999) and (mSendMail='A') then begin
          mEmailControlPayment:=scrEmailPayment(self.ObjectSpace);
          if not(NxIsValidEMail(mEmailControlPayment,True)) then mEmailControlPayment:='';
          mDivisionBO:=self.ObjectSpace.CreateObject('O1X54EUXPZCL35CH000ILPWJF4');
             mDivisionBO.Load(Self.GetFieldValueAsString('Division_ID'),nil);
             mTo:=mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak');
             if NxIsBlank(mTo) then
              mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');
             SendInternalMail(self.ObjectSpace, mto,'',mEmailControlPayment,
                         'Zakázka '+self.GetFieldValueAsString('Code')+ ' uvolněna bez zálohové platby!',
                         'Zakázka '+self.GetFieldValueAsString('Code')+' '+self.GetFieldValueAsString('Name')+' byla uvolněna do TPV bez přijaté zálohové platby!'+chr(10)+chr(13)+chr(10)+chr(13)+
                         'středisko: '+mDivisionBO.DisplayName+chr(10)+Chr(13)+'částka OP s DPH: '+FloatToStr(mSumaOP)+' Kč',
                         'Přílohy',self.GetFieldValueAsString('Firm_ID'),self.GetFieldValueAsString('Division_ID'),self.OID);
      end;
   
   end;
   if (self.getfieldvalueasstring('X_stav')='1810000101') and not(mValue='1810000101') then begin
     mSuma := scrGetSuma(Self.ObjectSpace,Self.OID) +scrGetSuma2(Self.ObjectSpace,Self.OID) ;
     msumaOP := scrGetSumaOP(Self.ObjectSpace,Self.OID);
     //mSendMail := scrSendMail(self.ObjectSpace,'Code',NxLeft(self.GetFieldValueAsString('Code'),2));
      if (mSuma=0) and (mSumaOP>1) then begin
          mEmailControlPayment:=scrEmailPayment(self.ObjectSpace);
          if not(NxIsValidEMail(mEmailControlPayment,True)) then mEmailControlPayment:='';
             mDivisionBO:=self.ObjectSpace.CreateObject('O1X54EUXPZCL35CH000ILPWJF4');
             mDivisionBO.Load(Self.GetFieldValueAsString('Division_ID'),nil);
             if not(NxIsBlank(mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak'))) then mTo:=mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak') else
             mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');
             SendInternalMail(self.ObjectSpace, mto,'',mEmailControlPayment,
                         'Zakázka '+self.GetFieldValueAsString('Code')+ ' naskladněna bez zálohové platby!',
                         'Zakázka '+self.GetFieldValueAsString('Code')+' '+self.GetFieldValueAsString('Name')+' byla kompletně naskladněna bez přijaté zálohové platby!'+chr(10)+chr(13)+chr(10)+chr(13)+
                         'středisko: '+mDivisionBO.DisplayName+chr(10)+Chr(13)+'částka OP s DPH: '+FloatToStr(mSumaOP)+' Kč',
                         'Přílohy',self.GetFieldValueAsString('Firm_ID'),self.GetFieldValueAsString('Division_ID'),self.OID);
      end;

   end;
  end;
end;



function CreateReceipt(AOS:  TNxCustomObjectSpace; AHeader:string): string;
var
  mImportMan: TNxDocumentImportManager;
  mOS: TNxCustomObjectSpace;
  mInputParams: TNxParameters;
  mParam: TNxParameter;
  mCollRows: TNxCustomBusinessMonikerCollection;
  i: integer;
  mList: TStringList;
  mRow: TNxCustomBusinessObject;
  mRows:TNxCustomBusinessMonikerCollection;
  mRowBO:TNxCustomBusinessObject;
  mReceivedOrder:TNxCustomBusinessObject;
begin
  mOS := AOS;
  try
    mInputParams := TNxParameters.Create;
    mList := TStringList.Create;
    try
      mReceivedOrder:=mOS.CreateObject('01CPMINJW3DL342X01C0CX3FCC');
      mReceivedOrder.Load(AHeader,nil);
      mCollRows := mReceivedOrder.GetLoadedCollectionMonikerForFieldCode(mReceivedOrder.GetFieldCode('Rows'));
      for i := 0 to mCollRows.Count - 1 do begin
        mRow := mCollRows.BusinessObject(i);
        if mRow.GetFieldValueAsInteger('RowType') = 3 then begin
        if (not (osDeleted in mRow.State)) and (not (osMarkForDelete in mRow.State)) then begin
          if (mRow.GetFieldValueAsInteger('RowType') = 3) and (mrow.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID.Code') in ['V154','V133','V135', 'V100', 'V101','V102'])then
            mList.Add(mRow.OID);
          end;
        end;
      end;
      if mlist.Count>0 then begin
      mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
      mParam.AsString := '2H30000101';
      mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedRows'); // jen povolene radky
      mParam.AsString := mList.Text;
      mImportMan := NxCreateDocumentImportManager(mOS, Class_ReceivedOrder, Class_IssuedOrder);
      try
        mImportMan.AddInputDocument(AHeader);
        mImportMan.LoadParams(mInputParams);
        mImportMan.Execute;
        mImportMan.CheckOutputDocument;
        if Assigned(mImportMan.OutputDocument) then begin
          mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', '2H30000101'); // musi byt...
          mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID', 'AAA1000000');
          mImportMan.OutputDocument.SetFieldValueAsString('Description','Výrobky VPO');
          {mRows:=mImportMan.OutputDocument.GetLoadedCollectionMonikerForFieldCode(mImportMan.OutputDocument.GetFieldCode('Rows'));
          for i:=0 to mRows.count-1 do begin
            mRowBO:=mRows.BusinessObject[i];
            if mRowBO.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID.Code')='V100' then mRowBO.SetFieldValueAsString('Division_ID','2Z80000101');
            if mRowBO.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID.Code')='V101' then mRowBO.SetFieldValueAsString('Division_ID','3Z80000101');
            if mRowBO.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID.Code')='V102' then mRowBO.SetFieldValueAsString('Division_ID','4Z80000101');
            if mRowBO.GetFieldValueAsString('StoreCard_ID.StoreCardCategory_ID.Code')='V135' then mRowBO.SetFieldValueAsString('Division_ID','1O00000101');
          end; }
          mImportMan.OutputDocument.Save;
          Result:=mImportMan.OutputDocument.OID;
        end;
      finally
        mImportMan.Free;
      end;
      end;
    finally
      mInputParams.Free;
      mList.Free;
    end;
  except
    // Roberte - chybu poziram - event se vola opakovane, pri opakovanem volani managera na OP, ktera jiz ma DL vytvoren, manager generuje vyjimku
    //ShowMessage('Chyba DL z OP: ' + ExceptionMessage);
  end;
end;


begin
end.