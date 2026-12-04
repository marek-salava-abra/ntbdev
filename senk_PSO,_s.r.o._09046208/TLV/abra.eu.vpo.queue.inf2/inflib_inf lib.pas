uses 'abra.eu.vpo.queue.inf2.fce';

procedure  ReceivedOrderFromInf(OS: TNxCustomObjectSpace; var ProcessContinue: Boolean;
  Directory: string; FileName: string);
Const
mMailText='Zkontrolujte si prosím povinné položky!'+chr(13)+chr(10)+
' '+chr(13)+chr(10)+
'Adresa zákazníka:'+chr(13)+chr(10)+
'- jméno'+chr(13)+chr(10)+
'- příjmení'+chr(13)+chr(10)+
'- Ulice č.'+chr(13)+chr(10)+
'- PSČ'+chr(13)+chr(10)+
'- obec'+chr(13)+chr(10)+
'- telefon 1'+chr(13)+chr(10)+
'- IČ/DIČ (pouze u firmy)'+chr(13)+chr(10)+
' '+chr(13)+chr(10)+
'Pokud je  adresa stavby odlišná od adresy zákazníka:'+chr(13)+chr(10)+
'- ulice č.'+chr(13)+chr(10)+
'- PSČ'+chr(13)+chr(10)+
'- obec'+chr(13)+chr(10)+
' '+chr(13)+chr(10)+
'Ostatní:'+chr(13)+chr(10)+
'- celočíselné značení položek v nabídce'+chr(13)+chr(10)+
'- požadovaný termín výroby';

Var
  mFirm, mFirmOffice, mBusOrder, mROHead, mRORow, mDivisionBO : TNxCustomBusinessObject;
  mBusOrder_ID, mFirm_ID, mFirmName, mFirmOffice_ID, mDivision_ID, mTO, mROOID, mBO_Code: String;
  mHodnoty : Tstrings;
  mVatRate: Double;
  mStav: integer;
  mColl, mRows : TNxCustomBusinessMonikerCollection;
  d: Integer;
  mMemory:TMemoryStream;
  mBytes:TBytes;
begin

  mHodnoty := TStringList.Create;
  try
     mMemory:= TMemoryStream.Create;
      mMemory.LoadFromFile(Directory +'\'+ FileName);
      mBytes:=mMemory.GetBytes;
      mHodnoty.Text := TEncoding.CP852.GetString(mBytes);
    //mFirm_ID:=scrFirm_ID(OS,'OrgIdentNumber',Trim(fce(mHodnoty, 'Ic')));
    mFirm_ID:=scrFirmCustom_ID(OS,'f.Name',(Trim(fce(mHodnoty, 'Prijmeni')+' '+fce(mHodnoty, 'Jmeno'))),'A.Street',(fce(mHodnoty,'Ulice')), 'F.orgidentnumber', trim(NXSearchreplace(fce(mHodnoty, 'Ic'),' ','',2)));
    if NxIsEmptyOID(mFirm_ID) then mFirm_ID:=scrGetFirm_ID(OS,'Code',Trim(fce(mHodnoty, 'Cislo dokladu')));
    //showmessage(mFirm_ID);

     if not NxIsEmptyOID(mFirm_ID) then begin
        mFirm:= OS.CreateObject('4K3EXM5PQBCL35CH000ILPWJF4');
        mFirmOffice:= OS.CreateObject('AT011EZZ5DFO115YJ1HCZJDXJ4');
        mFirm.Load(mFirm_ID,nil);
        if (not(trim(fce(mHodnoty,'Ulice Stavba'))=trim(fce(mHodnoty,'Ulice'))) and not(trim(fce(mHodnoty,'Ulice Stavba'))='')) then begin
        mColl := mFirm.GetLoadedCollectionMonikerForFieldCode(mFirm.GetfieldCode('FirmOffices'));
        for d:=0 to mColl.Count-1 do begin
          if (NxSearch(mcoll.BusinessObject[d].GetFieldValueAsString('Name'),Trim(fce(mHodnoty, 'Cislo dokladu')),[srAll],0)>0) and (Length(Trim(fce(mHodnoty, 'Cislo dokladu')))>6) then begin
          mFirmOffice_ID:=mcoll.BusinessObject[d].OID;
          mColl.BusinessObject[d].GetMonikerForFieldCode( mColl.BusinessObject[d].GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('City',(fce(mHodnoty,'Mesto Stavba')));
          mColl.BusinessObject[d].GetMonikerForFieldCode( mColl.BusinessObject[d].GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('Street',(fce(mHodnoty,'Ulice Stavba')));
          mColl.BusinessObject[d].GetMonikerForFieldCode( mColl.BusinessObject[d].GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PostCode',(fce(mHodnoty,'PSC Stavba')));
          mColl.BusinessObject[d].GetMonikerForFieldCode( mColl.BusinessObject[d].GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber1',(fce(mHodnoty,'Tel Stavba')));
          mColl.BusinessObject[d].GetMonikerForFieldCode( mColl.BusinessObject[d].GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber2',(fce(mHodnoty,'Fax Stavba')));
          mColl.BusinessObject[d].GetMonikerForFieldCode( mColl.BusinessObject[d].GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('Email',(fce(mHodnoty,'Email Stavba')));
          end;
        end;
        mcoll.Free;



        try
                mFirm.Save;
                except
                ShowMessage(ExceptionMessage);
        end;
       end;
     end;
    mBusOrder_ID:=scrGetBusOrder_ID(OS,'Code',Trim(fce(mHodnoty, 'Cislo dokladu')));
    if not NxIsEmptyOID(mBusOrder_ID) then begin
        mBusOrder:=OS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
        mBusOrder.Load(mBusOrder_id,nil);
        if (NxIsEmptyOID(mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'))) then
        mBusOrder.SetFieldValueAsString('X_FirmOffice_ID', mFirmOffice_ID);
        mBusOrder.save;
        mBusOrder.free;
    end;
  finally
 mFirm.Free;
  end;

  //NxSleep(30000);
end;





begin
end.
{uses 'abra.eu.vpo.queue.inf.fce';

procedure  ReceivedOrderFromInf(OS: TNxCustomObjectSpace; var ProcessContinue: Boolean;
  Directory: string; FileName: string);
Const
mMailText='Zkontrolujte si prosím povinné položky!'+chr(13)+chr(10)+
' '+chr(13)+chr(10)+
'Adresa zákazníka:'+chr(13)+chr(10)+
'- jméno'+chr(13)+chr(10)+
'- příjmení'+chr(13)+chr(10)+
'- Ulice č.'+chr(13)+chr(10)+
'- PSČ'+chr(13)+chr(10)+
'- obec'+chr(13)+chr(10)+
'- telefon 1'+chr(13)+chr(10)+
'- IČ/DIČ (pouze u firmy)'+chr(13)+chr(10)+
' '+chr(13)+chr(10)+
'Pokud je  adresa stavby odlišná od adresy zákazníka:'+chr(13)+chr(10)+
'- ulice č.'+chr(13)+chr(10)+
'- PSČ'+chr(13)+chr(10)+
'- obec'+chr(13)+chr(10)+
' '+chr(13)+chr(10)+
'Ostatní:'+chr(13)+chr(10)+
'- celočíselné značení položek v nabídce'+chr(13)+chr(10)+
'- požadovaný termín výroby';

Var
  mFirm, mFirmOffice, mBusOrder, mROHead, mRORow, mDivisionBO : TNxCustomBusinessObject;
  mBusOrder_ID, mFirm_ID, mFirmName, mFirmOffice_ID, mDivision_ID, mTO, mROOID: String;
  mHodnoty : Tstrings;
  mVatRate: Double;
  mStav: Integer;
  mColl, mRows : TNxCustomBusinessMonikerCollection;
begin

  mHodnoty := TStringList.Create;
  try
    mHodnoty.LoadFromFile(Directory +'\'+ FileName);
    mBusOrder_ID:=scrGetBusOrder_ID(OS,'Code',Trim(fce(mHodnoty, 'Cislo dokladu')));
    if mBusOrder_ID='' then begin
    //mFirm_ID:=scrFirm_ID(OS,'OrgIdentNumber',Trim(fce(mHodnoty, 'Ic')));
    mFirm_ID:=scrFirmCustom_ID(OS,'f.Name',(Trim(fce(mHodnoty, 'Prijmeni')+' '+fce(mHodnoty, 'Jmeno'))),'A.Street',(fce(mHodnoty,'Ulice')), 'F.orgidentnumber', trim(NXSearchreplace(fce(mHodnoty, 'Ic'),' ','',2)));
    if mFirm_ID='' then begin
    if (not(trim((Trim(fce(mHodnoty, 'Prijmeni')+' '+fce(mHodnoty, 'Jmeno'))))='') and
    not(trim((fce(mHodnoty, 'Ulice')))='') and
    not(trim((fce(mHodnoty, 'Mesto')))='') and
    not(trim(fce(mHodnoty,'PSC'))='') and
    not(trim(fce(mHodnoty,'Tel'))=''))
    then begin
    mFirm:= OS.CreateObject('4K3EXM5PQBCL35CH000ILPWJF4');
    mFirmOffice:= OS.CreateObject('AT011EZZ5DFO115YJ1HCZJDXJ4');
    mFirm.New;
    mFirm.Prefill;
            mFirm.SetFieldValueAsString('Name', (Trim(fce(mHodnoty, 'Prijmeni')+' '+fce(mHodnoty, 'Jmeno'))));
            mFirmName:=(Trim(fce(mHodnoty, 'Prijmeni')+' '+fce(mHodnoty, 'Jmeno')));
           // mFirm.SetFieldValueAsString('Code', '');
            mFirm.SetFieldValueAsString('OrgIdentNumber',NXSearchreplace(fce(mHodnoty, 'Ic'),' ','',2));
            mFirm.SetFieldValueAsString('VATIdentNumber',NxLeft(NXSearchreplace(fce(mHodnoty, 'Dic'),' ','',2),20));
            mFirm.SetFieldValueAsString('X_ucet_dodavatel','321126');
            mFirm.SetFieldValueAsString('X_ucet_odberatele','311126');
            mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('PostCode',Nxleft(fce(mHodnoty,'PSC'),3)+' '+NxRight(fce(mHodnoty,'PSC'),2));
             mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('Street',(fce(mHodnoty,'Ulice')));
            mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber1',fce(mHodnoty,'Tel'));
            mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber2',fce(mHodnoty,'Fax'));
            mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('City',(fce(mHodnoty,'Mesto')));
            mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('EMail',fce(mHodnoty,'Email'));
            mColl := mFirm.GetCollectionMonikerForFieldCode(mFirm.GetfieldCode('FirmOffices'));
            mFirmOffice := mColl.FirstBusinessObject;
            //mFirmOffice.SetFieldValueAsString('Name','Provozovna2');
            if not (Trim(fce(mHodnoty, 'Jmeno Stavba')+' '+fce(mHodnoty, 'Prijmeni Stavba'))='') then mFirmOffice.SetFieldValueAsString('Name', Trim(fce(mHodnoty, 'Jmeno Stavba')+' '+fce(mHodnoty, 'Prijmeni Stavba')));
            mFirmOffice.SetFieldValueAsBoolean('SynchronizeAddress', False);
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('City',(fce(mHodnoty,'Mesto Stavba')));
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('Street',(fce(mHodnoty,'Ulice Stavba')));
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PostCode',fce(mHodnoty,'PSC Stavba'));
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber1',fce(mHodnoty,'Tel Stavba'));
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber2',fce(mHodnoty,'Fax Stavba'));
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('Email',fce(mHodnoty,'Email Stavba'));
            mFirmOffice_id := mFirmOffice.OID;
        try
                mFirm.Save;
                mFirm_ID:=mFirm.OID;
                except
                ShowMessage(ExceptionMessage);
        end;
       end;
     end;
     if not NxIsEmptyOID(mFirm_ID) then begin
        mFirm:= OS.CreateObject('4K3EXM5PQBCL35CH000ILPWJF4');
        mFirmOffice:= OS.CreateObject('AT011EZZ5DFO115YJ1HCZJDXJ4');
        mFirm.Load(mFirm_ID,nil);
        if (not(trim(fce(mHodnoty,'Ulice Stavba'))=trim(fce(mHodnoty,'Ulice'))) and not(trim(fce(mHodnoty,'Ulice Stavba'))='')) then begin
        mColl := mFirm.GetCollectionMonikerForFieldCode(mFirm.GetfieldCode('FirmOffices'));
        mFirmOffice :=mColl.AddNewObject;
        mFirmOffice.SetFieldValueAsString('Name', 'Adresa stavby '+Trim(fce(mHodnoty, 'Cislo dokladu')));
            mFirmOffice.SetFieldValueAsBoolean('SynchronizeAddress', False);
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('City',(fce(mHodnoty,'Mesto Stavba')));
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('Street',(fce(mHodnoty,'Ulice Stavba')));
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PostCode',fce(mHodnoty,'PSC Stavba'));
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber1',fce(mHodnoty,'Tel Stavba'));
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber2',fce(mHodnoty,'Fax Stavba'));
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('Email',fce(mHodnoty,'Email Stavba'));
            mFirmOffice_ID := mFirmOffice.OID;
        end;

        try
                mFirm.Save;
                except
                ShowMessage(ExceptionMessage);
        end;

     end;


        mBusOrder:=OS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
        mBusOrder.New;
        MBusORder.Prefill;
        mBusOrder.SetFieldValueAsString('Code',trim(fce(mHodnoty, 'Cislo dokladu')));
        mBusOrder.SetFieldValueAsString('Name', (Trim(fce(mHodnoty, 'Prijmeni')+' '+fce(mHodnoty, 'Jmeno'))));
        if NxIsBlankEx(mBusOrder.GetFieldValueAsString('Name')) then mBusOrder.SetFieldValueAsString('Name',mFirmName);
        mBusOrder.SetFieldValueAsString('Firm_id', mFirm_ID);
        //mBusOrder.SetFieldValueAsString('FirmOffice_id', mFirmOffice_ID);
        mbusorder.setfieldvalueasstring('Division_ID',scrGetDivision_ID(OS,'Code',NxLeft(Trim(fce(mHodnoty, 'Cislo dokladu')),2)));
        if not(Trim(fce(mHodnoty, 'Pozadovany termin vyroby'))='') then mBusOrder.SetFieldValueAsDateTime('PlannedEndDate$date',StrToDateTime(Trim(fce(mHodnoty, 'Pozadovany termin vyroby'))));
        if StrToDateTime(Trim(fce(mHodnoty, 'Pozadovany termin vyroby')))<date then mBusOrder.SetFieldValueAsDateTime('PlannedEndDate$date',Date+35);
        if (Trim(fce(mHodnoty, 'Pozadovany termin vyroby'))='') then mBusOrder.SetFieldValueAsDateTime('PlannedEndDate$date',Date+35);
        if not(Trim(fce(mHodnoty, 'Pozadovany termin montaze'))='') then mBusOrder.SetFieldValueAsDateTime('X_datummontaze',StrToDateTime(Trim(fce(mHodnoty, 'Pozadovany termin montaze'))));
        mBusOrder.SetFieldValueAsString('U_poznmont', (Trim(fce(mHodnoty, 'Termin montaze poznamka'))));
        mBusOrder.SetFieldValueAsString('U_poznvyr', (Trim(fce(mHodnoty, 'Termin vyroby poznamka'))));
        if NxSearch((Trim(fce(mHodnoty, 'Termin vyroby poznamka'))),'@@',2,0)>0 then mBusOrder.SetFieldValueAsBoolean('X_express',true);
        mBusOrder.Save;
        mDivision_ID:=mBusOrder.GetFieldValueAsString('Division_ID');
        mDivisionBO:=OS.CreateObject('O1X54EUXPZCL35CH000ILPWJF4');
        mDivisionBO.Load(mDivision_ID,nil);
        mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');;
        mBusOrder.SetFieldValueAsInteger('X_typ_zakazky',1);
        if trim(fce(mHodnoty,'Platebni klic'))='P10' then mBusOrder.SetFieldValueAsBoolean('X_DRC',true);
        mBusOrder_ID:=mBusOrder.OID;
        mBusOrder.free;
    end;
    if not NxIsEmptyOID(mBusOrder_ID) then begin
        mBusOrder:=OS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
        mBusOrder.Load(mBusOrder_id,nil);
       // if mBusOrder.GetFieldValueAsBoolean('X_znovuzpracovat')=False then begin
       // SendMail('isabra@vpo.cz', mTO, '', 'koudelka@vpo.cz' ,Trim(fce(mHodnoty, 'Cislo dokladu'))+ ' byla již jednou zpracována ', 'Odmažte související doklady a nastavte znovu zpracovat na zakazce!!!', '', 1);
       // NxCopyFile(Directory +'\'+ FileName, '\\term00\klaes\vyroba\exporty\plast_o\zpracovano\'+Filename);
       // DeleteFile(Directory +'\'+ FileName);
       // exit;
       // end;
        mBusOrder.SetFieldValueAsString('Firm_id',mFirm_ID);
        if NxIsBlankEx(mBusOrder.GetFieldValueAsString('Name')) then mBusOrder.SetFieldValueAsString('Name',mFirmName);
        mbusorder.setfieldvalueasstring('Division_ID',scrGetDivision_ID(OS,'Code',NxLeft(Trim(fce(mHodnoty, 'Cislo dokladu')),2)));
        if not(Trim(fce(mHodnoty, 'Pozadovany termin vyroby'))='') then mBusOrder.SetFieldValueAsDateTime('PlannedEndDate$date',StrToDateTime(Trim(fce(mHodnoty, 'Pozadovany termin vyroby'))));
        if (Trim(fce(mHodnoty, 'Pozadovany termin vyroby'))='') then mBusOrder.SetFieldValueAsDateTime('PlannedEndDate$date',Date+35);
        if not(Trim(fce(mHodnoty, 'Pozadovany termin montaze'))='') then mBusOrder.SetFieldValueAsDateTime('X_datummontaze',StrToDateTime(Trim(fce(mHodnoty, 'Pozadovany termin montaze'))));
        mBusOrder.SetFieldValueAsString('U_poznmont', (Trim(fce(mHodnoty, 'Termin montaze poznamka'))));
        mBusOrder.SetFieldValueAsString('U_poznvyr', (Trim(fce(mHodnoty, 'Termin vyroby poznamka'))));
        if NxSearch((Trim(fce(mHodnoty, 'Termin vyroby poznamka'))),'@@',2,0)>0 then mBusOrder.SetFieldValueAsBoolean('X_express',true);
        mBusOrder.SetFieldValueAsInteger('X_typ_zakazky',1);
        mbusorder.SetFieldValueAsBoolean('X_znovuzpracovat',false);
        if trim(fce(mHodnoty,'Platebni klic'))='P10' then mBusOrder.SetFieldValueAsBoolean('X_DRC',true);
        mBusOrder.Save;
        mDivision_ID:=mBusOrder.GetFieldValueAsString('Division_ID');
        mDivisionBO:=OS.CreateObject('O1X54EUXPZCL35CH000ILPWJF4');
        mDivisionBO.Load(mDivision_ID,nil);
        mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');;
        mBusOrder.Free;
    end;
    mROOID:=scrGetReceivedOrder_ID(OS,'X_zakazka',(trim(fce(mHodnoty, 'Cislo dokladu'))));
    if not(NxIsEmptyOID(mROOID)) then mStav:=1;
    if (NxIBStrToFloat(Trim(fce(mHodnoty, 'Suma celkem po sleve')))>0) and NxIsEmptyOID(mROOID) then begin
    mROHead:=OS.CreateObject('01CPMINJW3DL342X01C0CX3FCC');
    mROHead.New;
    mROHead.Prefill;
    mROHead.SetFieldValueAsString('Firm_ID',mFirm_ID);
    if not(mfirmoffice_id='') then mROHead.SetFieldValueAsString('FirmOffice_ID',mFirmOffice_ID);
    mROhead.SetFieldValueAsString('Docqueue_id','B200000101');
    mROhead.setfieldvalueasstring('X_zakazka',trim(fce(mHodnoty, 'Cislo dokladu')));
    mROhead.SetFieldValueAsString('X_dph', '0'+Trim(fce(mHodnoty,'DPH v %'))+'00X0000');
    mROHead.SetFieldValueAsFloat('X_dph_sazba',NxIBStrToFloat(Trim(fce(mHodnoty, 'DPH v %'))));
     mRows := mROHead.GetCollectionMonikerForFieldCode(mROHead.GetFieldCode('Rows'));
     mRORow := mRows.AddNewObject;
     mRORow.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
     mRORow.SetFieldValueAsInteger('RowType',0);
     mRORow.SetFieldValueAsString('Division_ID',mDivision_ID);
     mRORow.SetFieldValueAsInteger('Posindex',1);
     mRORow.SetFieldValueAsString('Text','Fakturujeme Vám za zakázku '+Trim(fce(mHodnoty, 'Cislo dokladu')));
     //mRORow.SetFieldValueAsFloat('TAmountWithoutVAT',NxIBStrToFloat(Trim(fce(mHodnoty, 'Suma celkem po sleve'))));
     //mRORow.SetFieldValueAsFloat('VatRate', NxIBStrToFloat(Trim(fce(mHodnoty, 'DPH v %'))));
     //mRORow.SetFieldValueAsFloat('TotalPrice', NxIBStrToFloat(Trim(fce(mHodnoty, 'Suma celkem po sleve'))));
     //mRORow.SetFieldValueAsString('VatRate_ID', '0'+Trim(fce(mHodnoty,'DPH v %'))+'00X0000');
     if not(Trim(fce(mHodnoty, 'Pozadovany termin montaze'))='') then mRORow.SetFieldValueAsDateTime('DeliveryDate$date',StrToDateTime(Trim(fce(mHodnoty, 'Pozadovany termin montaze'))));
    mROHead.SetFieldValueAsString('Description','smlouva obchod '+ (Trim(fce(mHodnoty, 'Suma celkem po sleve')))+ ' Kč');
    mROHead.Save;
    mStav:=0;
    mROOID:= mROHead.OID;
   end;


  finally
    if NxIsEmptyOID(mROOID) or ((Trim(fce(mHodnoty, 'Pozadovany termin vyroby'))='')) then begin
    SendMail('isabra@vpo.cz', mTO, '', 'koudelka@vpo.cz' ,Trim(fce(mHodnoty, 'Cislo dokladu'))+ ' NEBYLA ZPRACOVANA ', mMailText, '', 1);
    NxCopyFile(Directory +'\'+ FileName, '\\term00\klaes\vyroba\exporty\plast_o\zpracovano\'+Filename);
    DeleteFile(Directory +'\'+ FileName);
    end;
    if not(NxIsEmptyOID(mROOID)) and (mStav=0) then  SendMail('isabra@vpo.cz', mTO, '', 'koudelka@vpo.cz' ,Trim(fce(mHodnoty, 'Cislo dokladu'))+ ' zpracovana do abry', 'Právě byla zpracována zakázka do abry', '', 1);
    //if not(NxIsEmptyOID(mROOID)) and (mStav=1) then  SendMail('isabra@vpo.cz', mTO, '', 'koudelka@vpo.cz' ,Trim(fce(mHodnoty, 'Cislo dokladu'))+ ' znovu zpracovana do abry', 'Právě byla znovu zpracována zakázka do abry', '', 1);
     mHodnoty.Free;
    mFirm.Free;

    mROHead.Free;
  end;

end;





begin
end.}