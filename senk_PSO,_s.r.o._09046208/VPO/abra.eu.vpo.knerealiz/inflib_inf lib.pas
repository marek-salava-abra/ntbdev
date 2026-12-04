uses 'abra.eu.vpo.knerealiz.fce';

procedure  ReceivedOrderFromInf(OS: TNxCustomObjectSpace; var ProcessContinue: Boolean;
  Directory: string; FileName: string);

Var
  mFirm, mFirmOffice, mBusProject, mROHead, mRORow, mDivisionBO, mMyOBJ : TNxCustomBusinessObject;
  mBusProject_ID, mFirm_ID, mFirmName, mFirmOffice_ID, mDivision_ID, mTO, mROOID: String;
  mHodnoty : Tstrings;
  mVatRate: Double;
  mStav: Integer;
  mColl, mRows : TNxCustomBusinessMonikerCollection;
  mMemory:TMemoryStream;
  mBytes:TBytes;
begin

  mHodnoty := TStringList.Create;
  try
    mMemory:= TMemoryStream.Create;
    mMemory.LoadFromFile(Directory +'\'+ FileName);
    mBytes:=mMemory.GetBytes;
    mHodnoty.Text := TEncoding.CP852.GetString(mBytes);
    mMyOBJ:=OS.CreateObject('QOKMKIQUJF34L3DUICTBWEDQJC');
    mBusProject_ID:=scrGetBusOrder_ID(OS,'Code',Trim(fce(mHodnoty, 'Cislo dokladu')));
    if NxIsEmptyOID(mBusProject_id) then begin
    //mFirm_ID:=scrFirm_ID(OS,'OrgIdentNumber',Trim(fce(mHodnoty, 'Ic')));
    mFirm_ID:=scrFirmCustom_ID(OS,'f.Name',Trim(fce(mHodnoty, 'Prijmeni')+' '+fce(mHodnoty, 'Jmeno')),'A.Street',(fce(mHodnoty,'Ulice')),'F.orgidentnumber', trim(NXSearchreplace(fce(mHodnoty, 'Ic'),' ','',2)));
    {if mFirm_ID='' then begin
    if (not(trim(NxTranslateText(Trim(fce(mHodnoty, 'Prijmeni')+' '+fce(mHodnoty, 'Jmeno')),4,2))='') and
    not(trim(NxTranslateText(fce(mHodnoty, 'Ulice'),4,2))='') and
    not(trim(NxTranslateText(fce(mHodnoty, 'Mesto'),4,2))='') and
    not(trim(fce(mHodnoty,'PSC'))='') and
    not(trim(fce(mHodnoty,'Tel'))=''))
    then begin
    mFirm:= OS.CreateObject('4K3EXM5PQBCL35CH000ILPWJF4');
    mFirmOffice:= OS.CreateObject('AT011EZZ5DFO115YJ1HCZJDXJ4');
    mFirm.New;
    mFirm.Prefill;
            mFirm.SetFieldValueAsString('Name', NxTranslateText(Trim(fce(mHodnoty, 'Prijmeni')+' '+fce(mHodnoty, 'Jmeno')),4,2));
            mFirmName:=NxTranslateText(Trim(fce(mHodnoty, 'Prijmeni')+' '+fce(mHodnoty, 'Jmeno')),4,2);
           // mFirm.SetFieldValueAsString('Code', '');
            mFirm.SetFieldValueAsString('OrgIdentNumber',NXSearchreplace(fce(mHodnoty, 'Ic'),' ','',2));
            mFirm.SetFieldValueAsString('VATIdentNumber',NxLeft(NXSearchreplace(fce(mHodnoty, 'Dic'),' ','',2),20));
            mFirm.SetFieldValueAsString('X_ucet_dodavatel','321126');
            mFirm.SetFieldValueAsString('X_ucet_odberatele','311126');
            mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('PostCode',Nxleft(fce(mHodnoty,'PSC'),3)+' '+NxRight(fce(mHodnoty,'PSC'),2));
             mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('Street',NxTranslateText(fce(mHodnoty,'Ulice'),4,2));
            mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber1',fce(mHodnoty,'Tel'));
            mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber2',fce(mHodnoty,'Fax'));
            mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('City',NxTranslateText(fce(mHodnoty,'Mesto'),4,2));
            mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('EMail',fce(mHodnoty,'Email'));
            mColl := mFirm.GetCollectionMonikerForFieldCode(mFirm.GetfieldCode('FirmOffices'));
            mFirmOffice := mColl.FirstBusinessObject;
            //mFirmOffice.SetFieldValueAsString('Name','Provozovna2');
            if not (Trim(fce(mHodnoty, 'Jmeno Stavba')+' '+fce(mHodnoty, 'Prijmeni Stavba'))='') then mFirmOffice.SetFieldValueAsString('Name', Trim(fce(mHodnoty, 'Jmeno Stavba')+' '+fce(mHodnoty, 'Prijmeni Stavba')));
            mFirmOffice.SetFieldValueAsBoolean('SynchronizeAddress', False);
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('City',NxTranslateText(fce(mHodnoty,'Mesto Stavba'),4,2));
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('Street',NxTranslateText(fce(mHodnoty,'Ulice Stavba'),4,2));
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
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('City',NxTranslateText(fce(mHodnoty,'Mesto Stavba'),4,2));
            mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('Street',NxTranslateText(fce(mHodnoty,'Ulice Stavba'),4,2));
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

     end;}


        mBusProject:=OS.CreateObject('QOKMKIQUJF34L3DUICTBWEDQJC');
        mBusProject.New;
        mBusProject.Prefill;
        mBusProject.SetFieldValueAsString('Code',trim(fce(mHodnoty, 'Cislo dokladu')));
        if nxisblank(NXSearchreplace(fce(mHodnoty, 'Ic'),' ','',2)) then mBusProject.SetFieldValueAsString('Name', (Trim(fce(mHodnoty, 'Prijmeni')+' '+fce(mHodnoty, 'Jmeno'))));
        if not(nxisblank(NXSearchreplace(fce(mHodnoty, 'Ic'),' ','',2))) then mBusProject.SetFieldValueAsString('Name', (Trim(fce(mHodnoty, 'Jmeno')+' '+fce(mHodnoty, 'Prijmeni'))));
        if NxIsBlankEx(mBusProject.GetFieldValueAsString('Name')) then mBusProject.SetFieldValueAsString('Name',mFirmName);
        mBusProject.SetFieldValueAsString('Firm_id', mFirm_ID);
        mBusProject.SetFieldValueAsString('Parent_id', '1E00000101');
        //mBusProject.SetFieldValueAsString('FirmOffice_id', mFirmOffice_ID);
        mBusProject.setfieldvalueasstring('Division_ID',scrGetDivision_ID(OS,'Code',NxLeft(Trim(fce(mHodnoty, 'Cislo dokladu')),2)));
        if not(Trim(fce(mHodnoty, 'Pozadovany termin montaze'))='') then mBusProject.SetFieldValueAsDateTime('X_datummontaze',StrToDateTime(Trim(fce(mHodnoty, 'Pozadovany termin montaze'))));
        mBusProject.SetFieldValueAsString('U_poznmont', (Trim(fce(mHodnoty, 'Termin montaze poznamka'))));
        mBusProject.SetFieldValueAsString('U_poznvyr', (Trim(fce(mHodnoty, 'Termin vyroby poznamka'))));
        if NxSearch((Trim(fce(mHodnoty, 'Termin vyroby poznamka'))),'@@',2,0)>0 then mBusProject.SetFieldValueAsBoolean('X_express',true);
        mBusProject.SetFieldValueAsDateTime('date$date',StrToDateTime(Trim(fce(mHodnoty, 'Datum vyhotoveni'))));
        //mBusProject.SetFieldValueAsDateTime('plannedenddate$date',StrToDateTime(Trim(fce(mHodnoty, 'Pozadovany termin vyroby'))));
        mBusProject.SetFieldValueAsInteger('X_typ_zakazky',1);
        mBusProject.SetFieldValueAsFloat('X_cena_zak',NxIBStrToFloat(Trim(fce(mHodnoty, 'Suma celkem po sleve'))));
        mBusProject.SetFieldValueAsFloat('X_cena_zak_dph',NxIBStrToFloat(Trim(fce(mHodnoty, 'Suma dokladu celkem'))));
        if trim(fce(mHodnoty,'Platebni klic'))='P10' then mBusProject.SetFieldValueAsBoolean('X_DRC',true);
        mBusProject.Save;
        mBusProject_ID:=mBusProject.OID;
        mBusProject.free;
    end;
    if not NxIsEmptyOID(mBusProject_ID) then begin
        mBusProject:=OS.CreateObject('QOKMKIQUJF34L3DUICTBWEDQJC');
        mBusProject.Load(mBusProject_id,nil);
        mBusProject.SetFieldValueAsString('Firm_id',mFirm_ID);
        mBusProject.SetFieldValueAsString('Name',(Trim(fce(mHodnoty, 'Prijmeni')+' '+fce(mHodnoty, 'Jmeno'))));
        mBusProject.SetFieldValueAsFloat('X_cena_zak',NxIBStrToFloat(Trim(fce(mHodnoty, 'Suma celkem po sleve'))));
        mBusProject.SetFieldValueAsFloat('X_cena_zak_dph',NxIBStrToFloat(Trim(fce(mHodnoty, 'Suma dokladu celkem'))));
        if NxIsBlankEx(mBusProject.GetFieldValueAsString('Name')) then mBusProject.SetFieldValueAsString('Name',mFirmName);
        mBusProject.setfieldvalueasstring('Division_ID',scrGetDivision_ID(OS,'Code',NxLeft(Trim(fce(mHodnoty, 'Cislo dokladu')),2)));
        if not(Trim(fce(mHodnoty, 'Pozadovany termin montaze'))='') then mBusProject.SetFieldValueAsDateTime('X_datummontaze',StrToDateTime(Trim(fce(mHodnoty, 'Pozadovany termin montaze'))));
        mBusProject.SetFieldValueAsString('U_poznmont', (Trim(fce(mHodnoty, 'Termin montaze poznamka'))));
        mBusProject.SetFieldValueAsString('U_poznvyr', (Trim(fce(mHodnoty, 'Termin vyroby poznamka'))));
        if NxSearch((Trim(fce(mHodnoty, 'Termin vyroby poznamka'))),'@@',2,0)>0 then mBusProject.SetFieldValueAsBoolean('X_express',true);
        mBusProject.SetFieldValueAsInteger('X_typ_zakazky',1);
        mBusProject.SetFieldValueAsBoolean('X_znovuzpracovat',false);
        if trim(fce(mHodnoty,'Platebni klic'))='P10' then mBusProject.SetFieldValueAsBoolean('X_DRC',true);
        mBusProject.SetFieldValueAsString('X_obor',Trim(fce(mHodnoty, 'Obor-klic')));
        mBusProject.SetFieldValueAsDateTime('date$date',StrToDateTime(Trim(fce(mHodnoty, 'Datum vyhotoveni'))));
        //mBusProject.SetFieldValueAsDateTime('plannedenddate$date',StrToDateTime(Trim(fce(mHodnoty, 'Pozadovany termin vyroby'))));
        mBusProject.Save;
        mBusProject.Free;
    end;



  finally
   mHodnoty.Free;

  end;

end;





begin
end.