uses 'eu.vpo.xml.fce', 'eu.vpo.constants.const', 'eu.vpo.xml.doc' ;

Procedure ImportFile(aFileName:String;AOS:TNxCustomObjectSpace; mSite:TSiteForm; aDirectory:String);
var
 mXMLHead, mXMLHead2:TNxScriptingXMLWrapper;
 i,j,k,d, z, mInt, mRaz, mPOSIndex, mAL, c, mFAL, mRI:integer;
 mBusOrder, mFirm, mFirmOffice, mDivisionBO, mROHead, mRORow, mStoreCard,mHead, mRelMOPR, mBusProject :TNxCustomBusinessObject;
 mBusOrder_ID, mFirm_ID, mFirmOffice_ID, mTo, mDivision_ID, mBO_Code, mROOID, mStoreCard_ID, aStorecard_ID, mBusProject_ID:String;
 mColl, mRows : TNxCustomBusinessMonikerCollection;
 MOPRName, MOPRsuffix, MOPRCategory, mRam:String;
 MOPRIndex:integer;
 mDescList,mMOPRList:TstringList;
 mPrice:Extended;
 mO: TNxHeaderBusinessObject;
 mORow: TNxRowBusinessObject;
 ss, ss2: TStringList;
 s,mScname:String;
 mActivity_id, aPromennaRada, aPromenna_ID, mMOPRSelect:String;
 mMemory:TMemoryStream;
 mBytes:TBytes;
 mFile:TStringList;
 mParams, mParRow : TNxParameters;
 mBarva:String;
 mBarvaList, mRamList:TStringList;
 mTime1, mTime2:Extended;
 mMOPRCount:integer;
 mMOPREmail, mAdresar:string;
 mRowIndex:Integer;
 mValidPosition:boolean;
begin
  NxScriptingLog.EnterSection('XML',logInfo);
  mXMLHead := TNxScriptingXMLWrapper.Create;
  mXMLHead.loadFromFile(aFilename);
  mFirm_ID:='';
  mFirmOffice_ID:='';
  mBusOrder_ID:='';
  mBusProject_ID:='';
  mBarva:='';
  mRam:='';
  mTime1:=0;
  mtime2:=0;
  mBarvaList:=TStringList.Create;
  mRamList:=TStringList.Create;
  for i:=0 to mXMLHead.getElementsCountInArray('document_number')-1 do begin
   if mXMLHead.getElementAsString('document_kind')='quotation' then begin
     mBusProject_ID:=GetBusProject_ID(AOS,mXMLHead.getElementAsString('document_number'));
     mFirm_ID:=scrFirm_ID(AOS,'OrgIdentNumber',NxSearchReplace(mXMLHead.getElementAsString('document_address.additional_2'),' ','',[srAll]));
     if NxIsEmptyOID(mFirm_ID) and nxisblank(mXMLHead.getElementAsString('document_address.additional_2')) then
      mFirm_ID:=scrFirmCustom_ID(AOS,'f.Name',(Trim(mXMLHead.getElementAsString('document_address.name')+' '+mXMLHead.getElementAsString('document_address.first_name'))),'A.Street',mXMLHead.getElementAsString('document_address.street'), 'F.orgidentnumber', trim(NXSearchreplace(mXMLHead.getElementAsString('document_address.additional_2'),' ','',2)));

     if NxIsEmptyOID(mBusProject_ID) then begin
        mBusProject:=AOS.CreateObject(Class_BusProject);
        mBusProject.New;
        mBusProject.SetFieldValueAsString('Code',mXMLHead.getElementAsString('document_number'));
     end;
     if not(NxIsEmptyOID(mBusProject_ID)) then begin
        mBusProject:=AOS.CreateObject(Class_BusProject);
        mBusProject.Load(mBusProject_id,nil);
     end;
     if Assigned(mBusProject) then begin



        mBusProject.setfieldvalueasstring('Division_ID',scrGetDivision_ID(AOS,'Code',NxLeft(mXMLHead.getElementAsString('document_number'),2)));
        mBusProject.SetFieldValueAsString('Firm_id', mFirm_ID);
        if NxIsBlank(mXMLHead.getElementAsString('delivery_address.additional_2')) then mBusProject.SetFieldValueAsString('Name', mXMLHead.getElementAsString('delivery_address.name')+' '+mXMLHead.getElementAsString('delivery_address.first_name'));
        if not(NxIsBlank(mXMLHead.getElementAsString('delivery_address.additional_2'))) then mBusProject.SetFieldValueAsString('Name', mXMLHead.getElementAsString('delivery_address.additional'));
        {if not(NxIsBlank(mXMLHead.getElementAsString('production_beginning.starting_date'))) then
          mBusProject.SetFieldValueAsDateTime('PlannedEndDate$date',iicompiledate(mXMLHead.getElementAsString('production_beginning.starting_date')))
          else mBusProject.SetFieldValueAsDateTime('PlannedEndDate$date',date+35);
        if not(NxIsBlank(mXMLHead.getElementAsString('production_beginning.starting_date'))) and (iicompiledate(mXMLHead.getElementAsString('production_beginning.starting_date'))<date) then
         mBusProject.SetFieldValueAsDateTime('PlannedEndDate$date',date+35);
        if not(NxIsBlank(mXMLHead.getElementAsString('installationdate.starting_date'))) then
          mBusProject.SetFieldValueAsDateTime('X_datummontaze',iicompiledate(mXMLHead.getElementAsString('installationdate.starting_date'))); }
        //mBusProject.SetFieldValueAsString('U_poznmont', mXMLHead.getElementAsString('installationdate.description'));
        //mBusProject.SetFieldValueAsString('U_poznvyr', mXMLHead.getElementAsString('production_beginning.description'));
        for k:=0 to  mXMLHead.getElementsCountInArray('document_userfields.userfield')-1 do begin
          if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_0_BOOL_EXP_ZAK' then  begin
           if (mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')='true') then
             mBusProject.SetFieldValueAsBoolean('X_express',true);
          end;
          if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_1_BOOL_PDP' then begin
           if (mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')='true') then begin
             mBusProject.SetFieldValueAsBoolean('X_DRC',true);
          end;
        end;
        if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_3_BOOL_NESTD_ZAK' then begin
         if (mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')='true') then begin
            mBusOrder.SetFieldValueAsBoolean('X_nestandart',true);
          end;
         end;

     end;
     //if NxSearch(mXMLHead.getElementAsString('production_beginning.description'),'##',2,0)>0 then mBusProject.SetFieldValueAsBoolean('X_nestandart',true);
     //barvy a rámy do zakázky
       mFile := TStringList.Create();
       mMemory:= TMemoryStream.Create;
       //mMemory.LoadFromFile(Directory +'\'+mBusOrder.GetFieldValueAsString('Code')+'.A60_U');
       mMemory.LoadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'.A60_U');
       if mMemory.Size>0 then begin
       mBytes:=mMemory.GetBytes;
       mFile.Text := TEncoding.UTF8.GetString(mBytes);
       mParams := ParseData(mFile);
       mBarvaList.Clear;
       mBarvaList.Duplicates := dupIgnore;
       mRamList.Clear;
       for i := 1 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin

        mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
        if not(nxisblank(mParRow.ParamByName('barvaname').AsString)) then begin
         //NxShowSimpleMessage(mParRow.ParamByName('barvaname').AsString+' '+ IntToStr(mBarvaList.IndexOfName(mParRow.ParamByName('barvaname').AsString)),mSite);
         if mBarvaList.IndexOf(mParRow.ParamByName('barvaname').AsString) < 0 then mBarvaList.Add(mParRow.ParamByName('barvaname').AsString);

        end;
        if not(nxisblank(mParRow.ParamByName('RamSystem').AsString)) then begin
           if mRamList.IndexOf(mParRow.ParamByName('RamSystem').AsString) < 0 then mRamList.Add(mParRow.ParamByName('RamSystem').AsString);
        end;
       end;
       end;
      if mBarvaList.count>0 then begin
        for i:=0 to mBarvaList.Count-1 do begin
          if i=0 then mBarva:=mBarvaList.strings[i] else mBarva:= mBarva+'|'+mBarvaList.strings[i];
        end;
      end;
      if mRamList.count>0 then begin
        for i:=0 to mRamList.Count-1 do begin
          if i=0 then mRam:=mRamList.strings[i] else mRam:= mRam+'|'+mRamList.strings[i];
        end;
      end;
     //konec barev a rámů do zakázek
     //Jednotky
       if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'.KAP_U') then begin
       mFile := TStringList.Create();
       mMemory:= TMemoryStream.Create;
       //mMemory.LoadFromFile(Directory +'\'+mBusOrder.GetFieldValueAsString('Code')+'.A60_U');
       mMemory.LoadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'.KAP_U');
       if mMemory.Size>0 then begin
       mBytes:=mMemory.GetBytes;
       mFile.Text := TEncoding.UTF8.GetString(mBytes);
       mParams := ParseDataJednotky(mFile);
       mTime1 := 0;
       mtime2 := 0;

      for i := 0 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
        mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
        if mParRow.ParamByName('Type').AsString='7401' then mTime1:=mTime1+strtofloat(NxSearchReplace(NxLeft(mParRow.ParamByName('Time').AsString,Length(mParRow.ParamByName('Time').AsString)-3),'.',',',2));
        if mParRow.ParamByName('Type').AsString='7501' then mTime2:=mTime2+strtofloat(NxSearchReplace(NxLeft(mParRow.ParamByName('Time').AsString,Length(mParRow.ParamByName('Time').AsString)-3),'.',',',2));
      end;
      end;
      end;
      {if mTime1>0 then} mBusProject.SetFieldValueAsFloat('X_kap_ob_std',mTime1);
      {if mTime2>0 then} mBusProject.SetFieldValueAsFloat('X_kap_ob_atyp',mTime2);
     //konec Jednotek
     mBusProject.SetFieldValueAsString('X_colour',NxLeft(mBarva,100));
     mBusProject.SetFieldValueAsString('X_profil',NxLeft(mRam,100));
     mBusProject.SetFieldValueAsString('X_stav','3100000101');
     mBusProject.SetFieldValueAsInteger('X_typ_zakazky',1);
     mBusProject.SetFieldValueAsBoolean('X_znovuzpracovat',false);
     mBusProject.SetFieldValueAsString('Parent_id', '1E00000101');
     mBusProject.SetFieldValueAsFloat('X_cena_zak',NxIBStrToFloat(mXMLHead.getElementAsString('list_of_balances.VAT_item.initial_amount')));
     mBusProject.SetFieldValueAsFloat('X_cena_zak_dph',NxIBStrToFloat(mXMLHead.getElementAsString('list_of_balances.VAT_item.final_amount')));
     mBusProject.SetFieldValueAsDateTime('date$date',iicompiledate(mXMLHead.getElementAsString('Document_date')));
     for k:=0 to  mXMLHead.getElementsCountInArray('document_userfields.userfield')-1 do begin
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_2_AUSWAHL_DRUH_KONTAKTU' then  begin
        mBusProject.SetFieldValueAsString('X_obor',AnsiLeftStr(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value'),4));
       end;


     end;

     mBusProject.Save;
     if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'.KAP_U') then
        DeleteFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'.KAP_U');
     if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'.A60_U') then
        DeleteFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'.A60_U');
     if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'.000_U') then
        DeleteFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'.000_U');
     if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'.Z60_U') then
        DeleteFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'.Z60_U');
     if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'.K60_U') then
        DeleteFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'.K60_U');
     if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'.B60_U') then
        DeleteFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'.B60_U');
     if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'.G60_U') then
        DeleteFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'.G60_U');
     if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'-OBJSKLO.G08_U') then
        DeleteFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'-OBJSKLO.G08_U');
     if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'-SMLOUVA-KLAES.pdf') then
        DeleteFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'-SMLOUVA-KLAES.pdf');
     if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'-OBJSKLO.RTF') then
        DeleteFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'-OBJSKLO.RTF');
     if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'-VYZTUHY.TXT') then
        DeleteFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'-VYZTUHY.TXT');
     if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'-ZASKLISTY.TXT') then
        DeleteFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'-ZASKLISTY.TXT');
     if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'-VYRLIST.RTF') then
        DeleteFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'-VYRLIST.RTF');
     if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'-OBJPURENIT.TXT') then
        DeleteFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'-OBJPURENIT.TXT');
     end;
   end;
   if mXMLHead.getElementAsString('document_kind')='order' then begin
   mValidPosition:=GetValidPositions(AOS, mXMLHead);
   mBusOrder_ID:=GetBusOrder_ID(AOS,mXMLHead.getElementAsString('document_number'));
   mFirm_ID:=scrFirm_ID(AOS,'OrgIdentNumber',NxSearchReplace(mXMLHead.getElementAsString('document_address.additional_2'),' ','',[srAll]));
   if NxIsEmptyOID(mFirm_ID) and nxisblank(mXMLHead.getElementAsString('document_address.additional_2')) then
    mFirm_ID:=scrFirmCustom_ID(AOS,'f.Name',(Trim(mXMLHead.getElementAsString('document_address.name')+' '+mXMLHead.getElementAsString('document_address.first_name'))),'A.Street',mXMLHead.getElementAsString('document_address.street'), 'F.orgidentnumber', trim(NXSearchreplace(mXMLHead.getElementAsString('document_address.additional_2'),' ','',2)));
   if NxIsEmptyOID(mFirm_ID) then begin
    if (not(trim(Trim(mXMLHead.getElementAsString('document_address.name')+' '+mXMLHead.getElementAsString('document_address.additional')+
    mXMLHead.getElementAsString('document_address.first_name')))='') and
    not(trim((mXMLHead.getElementAsString('document_address.street')))='') and
    not(trim((mXMLHead.getElementAsString('document_address.city')))='') and
    not(trim(mXMLHead.getElementAsString('document_address.postcode'))=''))
    then begin
    mFirm:= AOS.CreateObject('4K3EXM5PQBCL35CH000ILPWJF4');
    mFirmOffice:= AOS.CreateObject('AT011EZZ5DFO115YJ1HCZJDXJ4');
    mFirm.New;
    mFirm.Prefill;
            if nxisblank(mXMLHead.getElementAsString('document_address.additional_2')) then mFirm.SetFieldValueAsString('Name', (Trim(mXMLHead.getElementAsString('document_address.name')+' '+mXMLHead.getElementAsString('document_address.first_name'))));
            if not(nxisblank(mXMLHead.getElementAsString('document_address.additional_2'))) then mFirm.SetFieldValueAsString('Name', (Trim(mXMLHead.getElementAsString('document_address.additional'))));
            mFirm.SetFieldValueAsString('OrgIdentNumber',NxSearchReplace(mXMLHead.getElementAsString('document_address.additional_2'),' ','',[srAll]));
            mFirm.SetFieldValueAsString('VatIdentNumber',mXMLHead.getElementAsString('customer_turnover_tax_id'));
            mFirm.SetFieldValueAsString('X_ucet_dodavatel','321126');
            mFirm.SetFieldValueAsString('X_ucet_odberatele','311126');
            mFirm.SetFieldValueAsString('X_ucet_dodavatele_d','321711');
            mFirm.SetFieldValueAsString('X_ucet_odberatele_d','311711');
            mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('PostCode',ansileftstr(Nxleft(mXMLHead.getElementAsString('document_address.postcode'),3)+' '+NxRight(mXMLHead.getElementAsString('document_address.postcode'),2),10));
            mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('Street',mXMLHead.getElementAsString('document_address.street'));
            mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('City',mXMLHead.getElementAsString('document_address.city'));
            for j:=0 to mXMLHead.getElementsCountInArray('it_contact_list[0].it_contact')-1 do begin
             if mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].type')='email' then
               mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('EMail',mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].connection_sequence'));
             if mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].type')='mobile' then
               mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber1',mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].connection_sequence'));
             if mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].type')='telephone' then
               mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber2',mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].connection_sequence'));

            end;
            mColl := mFirm.GetCollectionMonikerForFieldCode(mFirm.GetfieldCode('FirmOffices'));
            mFirmOffice := mColl.FirstBusinessObject;
            if not (Trim(mXMLHead.getElementAsString('delivery_address.street')+' '+mXMLHead.getElementAsString('delivery_address.city'))='') then begin
             mFirmOffice.SetFieldValueAsString('Name',  'Adresa stavby '+Trim(mXMLHead.getElementAsString('document_number')));
            mFirmOffice.SetFieldValueAsBoolean('SynchronizeAddress', False);
            mFirmOffice.SetFieldValueAsString('Address_ID.City',mXMLHead.getElementAsString('delivery_address.city'));
            mFirmOffice.SetFieldValueAsString('Address_ID.Street',mXMLHead.getElementAsString('delivery_address.street'));
            mFirmOffice.SetFieldValueAsString('Address_ID.PostCode',AnsiLeftStr(mXMLHead.getElementAsString('delivery_address.postcode'),3)+' '+AnsiRightStr(mXMLHead.getElementAsString('delivery_address.postcode'),2));
            mFirmOffice.SetFieldValueAsString('Address_ID.Location', Trim(mXMLHead.getElementAsString('document_number')));
            for j:=0 to mXMLHead.getElementsCountInArray('it_contact_list[0].it_contact')-1 do begin
              if mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].type')='email_used_for_delivery' then
               mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('Email',mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].connection_sequence'));
              if mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].type')='mobile_used_for_delivery' then
               mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber1',mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].connection_sequence'));
              if mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].type')='phone_used_for_delivery' then
               mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber2',mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].connection_sequence'));
            end;
             mFirmOffice_id := mFirmOffice.OID;
            end;
            if (Trim(mXMLHead.getElementAsString('delivery_address.street')+' '+mXMLHead.getElementAsString('delivery_address.city'))='') then begin
             mFirmOffice.SetFieldValueAsString('Name',  'Adresa stavby '+Trim(mXMLHead.getElementAsString('document_number')));
             mFirmOffice.SetFieldValueAsBoolean('SynchronizeAddress', False);
             mFirmOffice.SetFieldValueAsString('Address_ID.City',mXMLHead.getElementAsString('document_address.city'));
             mFirmOffice.SetFieldValueAsString('Address_ID.Street',mXMLHead.getElementAsString('document_address.street'));
             mFirmOffice.SetFieldValueAsString('Address_ID.PostCode',AnsiLeftStr(mXMLHead.getElementAsString('document_address.postcode'),3)+' '+AnsiRightStr(mXMLHead.getElementAsString('document_address.postcode'),2));
             mFirmOffice.SetFieldValueAsString('Address_ID.Location', Trim(mXMLHead.getElementAsString('document_number')));

            for j:=0 to mXMLHead.getElementsCountInArray('it_contact_list[0].it_contact')-1 do begin
              if mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].type')='email' then
               mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('Email',mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].connection_sequence'));
              if mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].type')='mobile' then
               mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber1',mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].connection_sequence'));
              if mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].type')='telephone' then
               mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber2',mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].connection_sequence'));
            end;
             mFirmOffice_id := mFirmOffice.OID;
            end;
                    for d:=0 to mColl.Count-1 do begin
                    if NxSearch(mcoll.BusinessObject[d].GetFieldValueAsString('Name'),'Provozovna',[srAll],0)=0 then
                    mFirmOffice :=mColl.AddNewObject;
            mFirmOffice.SetFieldValueAsBoolean('SynchronizeAddress', True);
            mFirmOffice.SetFieldValueAsString('Name', 'Provozovna');
            if NxIsEmptyOID(mFirmOffice_ID) then mFirmOffice_ID:=mFirmOffice.OID;
            end;

        try
                mFirm.Save;
                mFirm_ID:=mFirm.OID;
                except
                //ShowMessage(ExceptionMessage);
        end;
       end;
     end;
   if not NxIsEmptyOID(mFirm_ID) then begin
        mFirm:= AOS.CreateObject(Class_Firm);
        mFirmOffice:= AOS.CreateObject(Class_FirmOffice);
        mFirm.Load(mFirm_ID,nil);
        //if (not(trim(fce(mHodnoty,'Ulice Stavba'))=trim(fce(mHodnoty,'Ulice'))) and not(trim(fce(mHodnoty,'Ulice Stavba'))='')) then begin
        mColl := mFirm.GetLoadedCollectionMonikerForFieldCode(mFirm.GetfieldCode('FirmOffices'));
        for d:=0 to mColl.Count-1 do begin
          if (NxSearch(mcoll.BusinessObject[d].GetFieldValueAsString('Name'),Trim(mXMLHead.getElementAsString('document_number')),[srAll],0)>0) and (Length(Trim(mXMLHead.getElementAsString('document_number')))>6) then begin
          mFirmOffice_ID:=mcoll.BusinessObject[d].OID;
          if not (Trim(mXMLHead.getElementAsString('delivery_address.street')+' '+mXMLHead.getElementAsString('delivery_address.city'))='') then begin
          mColl.BusinessObject[d].GetMonikerForFieldCode( mColl.BusinessObject[d].GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('City',mXMLHead.getElementAsString('delivery_address.city'));
          mColl.BusinessObject[d].GetMonikerForFieldCode( mColl.BusinessObject[d].GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('Street',mXMLHead.getElementAsString('delivery_address.street'));
          mColl.BusinessObject[d].GetMonikerForFieldCode( mColl.BusinessObject[d].GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PostCode',ansileftstr(mXMLHead.getElementAsString('delivery_address.PostCode'),10));
          end;
          if  (Trim(mXMLHead.getElementAsString('delivery_address.street')+' '+mXMLHead.getElementAsString('delivery_address.city'))='') then begin
          mColl.BusinessObject[d].GetMonikerForFieldCode( mColl.BusinessObject[d].GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('City',mXMLHead.getElementAsString('document_address.city'));
          mColl.BusinessObject[d].GetMonikerForFieldCode( mColl.BusinessObject[d].GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('Street',mXMLHead.getElementAsString('document_address.street'));
          mColl.BusinessObject[d].GetMonikerForFieldCode( mColl.BusinessObject[d].GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PostCode',ansileftstr(mXMLHead.getElementAsString('document_address.PostCode'),10));
          end;
           for j:=0 to mXMLHead.getElementsCountInArray('it_contact_list[0].it_contact')-1 do begin
              if mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].type')='email_used_for_delivery' then
                mColl.BusinessObject[d].GetMonikerForFieldCode( mColl.BusinessObject[d].GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('EMail',mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].connection_sequence'));
              if mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].type')='mobile_used_for_delivery' then
                mColl.BusinessObject[d].GetMonikerForFieldCode( mColl.BusinessObject[d].GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber1',mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].connection_sequence'));
              if mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].type')='phone_used_for_delivery' then
                mColl.BusinessObject[d].GetMonikerForFieldCode( mColl.BusinessObject[d].GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber2',mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].connection_sequence'));
           end;
          end;
        end;
        if NxIsEmptyOID(mFirmOffice_ID) then begin
        if not (Trim(mXMLHead.getElementAsString('delivery_address.street')+' '+mXMLHead.getElementAsString('delivery_address.city'))='') then begin
            mFirmOffice:=mColl.AddNewObject;
            mFirmOffice.SetFieldValueAsString('Name',  'Adresa stavby '+Trim(mXMLHead.getElementAsString('document_number')));
            mFirmOffice.SetFieldValueAsBoolean('SynchronizeAddress', False);
            mFirmOffice.SetFieldValueAsString('Address_ID.City',mXMLHead.getElementAsString('delivery_address.city'));
            mFirmOffice.SetFieldValueAsString('Address_ID.Street',mXMLHead.getElementAsString('delivery_address.street'));
            mFirmOffice.SetFieldValueAsString('Address_ID.PostCode',AnsiLeftStr(mXMLHead.getElementAsString('delivery_address.postcode'),3)+' '+AnsiRightStr(mXMLHead.getElementAsString('delivery_address.postcode'),2));
            mFirmOffice.SetFieldValueAsString('Address_ID.Location', Trim(mXMLHead.getElementAsString('document_number')));
            for j:=0 to mXMLHead.getElementsCountInArray('it_contact_list[0].it_contact')-1 do begin
              if mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].type')='email_used_for_delivery' then
               mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('Email',mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].connection_sequence'));
              if mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].type')='mobile_used_for_delivery' then
               mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber1',mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].connection_sequence'));
              if mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].type')='phone_used_for_delivery' then
               mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber2',mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].connection_sequence'));
            end;
             mFirmOffice_id := mFirmOffice.OID;
            end;
            if (Trim(mXMLHead.getElementAsString('delivery_address.street')+' '+mXMLHead.getElementAsString('delivery_address.city'))='') then begin
             mFirmOffice:=mColl.AddNewObject;
             mFirmOffice.SetFieldValueAsString('Name',  'Adresa stavby '+Trim(mXMLHead.getElementAsString('document_number')));
             mFirmOffice.SetFieldValueAsBoolean('SynchronizeAddress', False);
             mFirmOffice.SetFieldValueAsString('Address_ID.City',mXMLHead.getElementAsString('document_address.city'));
             mFirmOffice.SetFieldValueAsString('Address_ID.Street',mXMLHead.getElementAsString('document_address.street'));
             mFirmOffice.SetFieldValueAsString('Address_ID.PostCode',AnsiLeftStr(mXMLHead.getElementAsString('document_address.postcode'),3)+' '+AnsiRightStr(mXMLHead.getElementAsString('document_address.postcode'),2));
             mFirmOffice.SetFieldValueAsString('Address_ID.Location', Trim(mXMLHead.getElementAsString('document_number')));

            for j:=0 to mXMLHead.getElementsCountInArray('it_contact_list[0].it_contact')-1 do begin
              if mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].type')='email' then
               mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('Email',mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].connection_sequence'));
              if mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].type')='mobile' then
               mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber1',mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].connection_sequence'));
              if mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].type')='telephone' then
               mFirmOffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.SetFieldValueAsString('PhoneNumber2',mXMLHead.getElementAsString('it_contact_list[0].it_contact['+inttostr(j)+'].connection_sequence'));
            end;
             mFirmOffice_id := mFirmOffice.OID;
            end;
        end;
        try
                mFirm.Save;
                except
                //ShowMessage(ExceptionMessage);
        end;
       //end;
     end;
   if (Length(Trim(mXMLHead.getElementAsString('document_number')))>7) then begin
          SendMail('isabra@vpo.cz', 'prodejny@vpo.cz', '', '' ,Trim(mXMLHead.getElementAsString('document_number'))+ ' Dlouhy kod - nezpracuji ', 'kod zakázky delsi jak 7 znaků', '', 1);
          //DeleteFile(Directory +'\'+ FileName);

        exit;
        end;
     mBusOrder_ID:=scrGetBusOrder_ID(AOS,'Code',Trim(mXMLHead.getElementAsString('document_number')));


   if NxIsEmptyOID(mBusOrder_ID) then begin
     mram:='';
     mBusOrder:=aos.CreateObject(Class_BusOrder);
     mBusOrder.New;
     mBusOrder.Prefill;
     mBusOrder.SetFieldValueAsString('Code',mXMLHead.getElementAsString('document_number'));
     mbusorder.setfieldvalueasstring('Division_ID',scrGetDivision_ID(AOS,'Code',NxLeft(mXMLHead.getElementAsString('document_number'),2)));
     mBusOrder.SetFieldValueAsString('Firm_id', mFirm_ID);
     mBusOrder.SetFieldValueAsString('X_FirmOffice_ID', mFirmOffice_ID);
     if NxIsBlank(mXMLHead.getElementAsString('document_address.additional_2')) then
      mBusOrder.SetFieldValueAsString('Name', mXMLHead.getElementAsString('document_address.name')+' '+mXMLHead.getElementAsString('document_address.first_name'))
      else mBusOrder.SetFieldValueAsString('Name', mXMLHead.getElementAsString('document_address.additional'));
     if not(NxIsBlank(mXMLHead.getElementAsString('delivery_address.name'))) then mBusOrder.SetFieldValueAsString('Name',
     mBusOrder.GetFieldValueAsString('Name')+ ' - '+mXMLHead.getElementAsString('delivery_address.name')+' '+mXMLHead.getElementAsString('delivery_address.first_name'));
     if NxIsEmptyOID(mFirmOffice_ID) then mBusOrder.SetFieldValueAsString('X_FirmOffice_ID',scrFirmOffice_ID(aOS,'Parent_ID',mFirm_ID));
     if not(NxIsBlank(mXMLHead.getElementAsString('production_beginning.starting_date'))) then
      mBusOrder.SetFieldValueAsDateTime('PlannedEndDate$date',iicompiledate(mXMLHead.getElementAsString('production_beginning.starting_date')))
     else mBusOrder.SetFieldValueAsDateTime('PlannedEndDate$date',date+35);
     if not(NxIsBlank(mXMLHead.getElementAsString('production_beginning.starting_date'))) and (iicompiledate(mXMLHead.getElementAsString('production_beginning.starting_date'))<date) then
      mBusOrder.SetFieldValueAsDateTime('PlannedEndDate$date',date+35);
     if not(NxIsBlank(mXMLHead.getElementAsString('installationdate.starting_date'))) then
      mBusOrder.SetFieldValueAsDateTime('X_datummontaze',iicompiledate(mXMLHead.getElementAsString('installationdate.starting_date')));
     mBusOrder.SetFieldValueAsString('U_poznmont', mXMLHead.getElementAsString('installationdate.description'));
     mBusOrder.SetFieldValueAsString('U_poznvyr', mXMLHead.getElementAsString('production_beginning.description'));
     for k:=0 to  mXMLHead.getElementsCountInArray('document_userfields.userfield')-1 do begin
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_0_BOOL_EXP_ZAK' then  begin
        if (mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')='true') then
        mBusOrder.SetFieldValueAsBoolean('X_express',true);
       end;
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_1_BOOL_PDP' then begin
        if (mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')='true') then begin
         mBusOrder.SetFieldValueAsBoolean('X_DRC',true);
        end;
       end;
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_3_BOOL_NESTD_ZAK' then begin
        if (mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')='true') then begin
         mBusOrder.SetFieldValueAsBoolean('X_nestandart',true);
        end;
       end;
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_7_ZAHL_TERM_N_PLN_N_' then begin
         mBusOrder.SetFieldValueAsInteger('X_termin_dodani',Trunc(NxIBStrToFloat(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value'))));


       end;
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_8_ZAHL_V__E_Z_LOHY' then begin
         mBusOrder.SetFieldValueAsFloat('U_zaloha_procento',NxIBStrToFloat(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')));
       end;
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_6_TEXT_M_STO_PLN_N_' then begin
         mBusOrder.SetFieldValueAsString('U_misto_plneni',(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')));
       end;
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_5_BOOL_KONTROLA_TPV' then begin
        if (mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')='true') then begin
          if  (mXMLHead.getElementAsString('document_reporting_state')='order_confirmed') then begin
             mBusOrder.SetFieldValueAsString('X_Stav','2100000101');
             mBusOrder.SetFieldValueAsBoolean('X_uvolneno',true);
          end;
        end;
       end;
     end;
     if NxSearch(mXMLHead.getElementAsString('production_beginning.description'),'##',2,0)>0 then mBusOrder.SetFieldValueAsBoolean('X_nestandart',true);
     mBusOrder.SetFieldValueAsString('U_NOProjekt',mXMLHead.getElementAsString('parent_project.project_number'));
     if(NxIsEmptyOID(mBusOrder.GetFieldValueAsString('X_stav'))) then mBusOrder.SetFieldValueAsString('X_stav','3100000101');
     if NxIsBlank(Trim(mBusOrder.GetFieldValueAsString('Name'))) then mBusOrder.SetFieldValueAsString('Name', mXMLHead.getElementAsString('document_address.name')+' '+mXMLHead.getElementAsString('document_address.first_name'));
     mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');;
     if mBusOrder.GetFieldValueAsInteger('X_termin_dodani')=0 then begin
          SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(AOS),Trim(mXMLHead.getElementAsString('document_number'))+ ' nemá termín dodání', 'Správně vyplnit, zakázka nebyla založena do IS ABRA!!!', '', 1);
          //NxCopyFile(Directory +'\'+ FileName, cRootPath02+'klaes\vyroba\exporty\plast_o\zpracovano\'+Filename);
          //DeleteFile(Directory +'\'+ FileName);
         if NxIsBlank(aDirectory) then aDirectory:=cRootPath02+'klaes\vyroba\exporty\klaes_7\';
         MoveFiles(aDirectory,mXMLHead.getElementAsString('document_number'));
        exit;
     end;
     if not(mValidPosition) then begin
          SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(AOS),Trim(mXMLHead.getElementAsString('document_number'))+ ' má nevalidní pozice', 'Správně vyplnit, zakázka nebyla založena do IS ABRA!!!', '', 1);
          //NxCopyFile(Directory +'\'+ FileName, cRootPath02+'klaes\vyroba\exporty\plast_o\zpracovano\'+Filename);
          //DeleteFile(Directory +'\'+ FileName);
         if NxIsBlank(aDirectory) then aDirectory:=cRootPath02+'klaes\vyroba\exporty\klaes_7\';
         MoveFiles(aDirectory,mXMLHead.getElementAsString('document_number'));
        exit;
     end;
     mBusOrder.Save;
     mDivision_ID:=mBusOrder.GetFieldValueAsString('Division_ID');
     mDivisionBO:=AOS.CreateObject(Class_Division);
     mDivisionBO.Load(mDivision_ID,nil);
     mBO_Code:=mBusOrder.GetFieldValueAsString('Code');
     mBusOrder_ID:=mBusOrder.OID;
     mBusOrder.free;
     end;
   if not(NxIsEmptyOID(mBusOrder_ID)) then begin
     mRam:='';
     mBusOrder:=aos.CreateObject(Class_BusOrder);
     mBusOrder.Load(mBusOrder_ID,nil);
     if NxIsEmptyOID(mBusOrder.GetFieldValueAsString('Division_id')) then mbusorder.setfieldvalueasstring('Division_ID',scrGetDivision_ID(AOS,'Code',NxLeft(mXMLHead.getElementAsString('document_number'),2)));
     mDivision_ID:=mBusOrder.GetFieldValueAsString('Division_ID');
     mDivisionBO:=AOS.CreateObject(Class_Division);
     mDivisionBO.Load(mDivision_ID,nil);
     mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');;
        if mBusOrder.GetFieldValueAsBoolean('X_uvolneno') then begin
          SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(AOS),Trim(mXMLHead.getElementAsString('document_number'))+ ' byla již uvolněna do TPV ', 'Kontaktujte dispečera výroby!!!', '', 1);
          //NxCopyFile(Directory +'\'+ FileName, cRootPath02+'klaes\vyroba\exporty\plast_o\zpracovano\'+Filename);
          //DeleteFile(Directory +'\'+ FileName);
         if NxIsBlank(aDirectory) then aDirectory:=cRootPath02+'klaes\vyroba\exporty\klaes_7\';
         MoveFiles(aDirectory,mXMLHead.getElementAsString('document_number'));
        exit;
        end;

     mBusOrder.SetFieldValueAsString('Firm_id',mFirm_ID);
     mBusOrder.SetFieldValueAsString('Firm_id', mFirm_ID);
     mBusOrder.SetFieldValueAsString('X_FirmOffice_ID', mFirmOffice_ID);
     if NxIsEmptyOID(mFirmOffice_ID) then mBusOrder.SetFieldValueAsString('X_FirmOffice_ID',scrFirmOffice_ID(aOS,'Parent_ID',mFirm_ID));
     if not(NxIsBlank(mXMLHead.getElementAsString('production_beginning.starting_date'))) then
      mBusOrder.SetFieldValueAsDateTime('PlannedEndDate$date',iicompiledate(mXMLHead.getElementAsString('production_beginning.starting_date')))
     else mBusOrder.SetFieldValueAsDateTime('PlannedEndDate$date',date+35);
     if not(NxIsBlank(mXMLHead.getElementAsString('production_beginning.starting_date'))) and (iicompiledate(mXMLHead.getElementAsString('production_beginning.starting_date'))<date) then
      mBusOrder.SetFieldValueAsDateTime('PlannedEndDate$date',date+35);
     if not(NxIsBlank(mXMLHead.getElementAsString('installationdate.starting_date'))) then
      mBusOrder.SetFieldValueAsDateTime('X_datummontaze',iicompiledate(mXMLHead.getElementAsString('installationdate.starting_date')));
     mBusOrder.SetFieldValueAsString('U_poznmont', mXMLHead.getElementAsString('installationdate.description'));
     mBusOrder.SetFieldValueAsString('U_poznvyr', mXMLHead.getElementAsString('production_beginning.description'));
     if NxSearch(mXMLHead.getElementAsString('production_beginning.description'),'@@',2,0)>0 then mBusOrder.SetFieldValueAsBoolean('X_express',true);
     if NxSearch(mXMLHead.getElementAsString('production_beginning.description'),'##',2,0)>0 then mBusOrder.SetFieldValueAsBoolean('X_nestandart',true);
     for k:=0 to  mXMLHead.getElementsCountInArray('document_userfields.userfield')-1 do begin
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_0_BOOL_EXP_ZAK' then  begin
        if (mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')='true') then
        mBusOrder.SetFieldValueAsBoolean('X_express',true);
       end;
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_3_BOOL_NESTD_ZAK' then  begin
        if (mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')='true') then
        mBusOrder.SetFieldValueAsBoolean('X_nestandart',true);
       end;
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_1_BOOL_PDP' then begin
        if (mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')='true') then begin
         mBusOrder.SetFieldValueAsBoolean('X_DRC',true);
        end;
       end;
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_7_ZAHL_TERM_N_PLN_N_' then begin
       if NxIBStrToFloat(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value'))>0 then
         mBusOrder.SetFieldValueAsInteger('X_termin_dodani',trunc(NxIBStrToFloat(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value'))));
       end;
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_8_ZAHL_V__E_Z_LOHY' then begin
        if NxIBStrToFloat(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value'))>0 then
         mBusOrder.SetFieldValueAsFloat('U_zaloha_procento',NxIBStrToFloat(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')));
       end;
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_6_TEXT_M_STO_PLN_N_' then begin
        if not(NxIsBlank(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value'))) then
         mBusOrder.SetFieldValueAsString('U_misto_plneni',(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')));
       end;
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_5_BOOL_KONTROLA_TPV' then begin
        if (mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')='true') then begin
          if  (mBusOrder.GetFieldValueAsString('X_stav')='3100000101') and (mXMLHead.getElementAsString('document_reporting_state')='order_confirmed') then begin
             mBusOrder.SetFieldValueAsString('X_Stav','2100000101');
             mBusOrder.SetFieldValueAsBoolean('X_uvolneno',true);
          end;
        end;
      end;
     end;

     if (NxIsEmptyOID(mBusOrder.GetFieldValueAsString('X_stav'))) then mBusOrder.SetFieldValueAsString('X_stav','3100000101');
     {if mXMLHead.getElementAsString('document_reporting_state')='order_confirmed' then begin
        mBusOrder.SetFieldValueAsBoolean('X_uvolneno',true);
     end; }
     mBusOrder.SetFieldValueAsInteger('X_typ_zakazky',1);
     if NxIsBlank(mXMLHead.getElementAsString('document_address.additional_2')) then
      mBusOrder.SetFieldValueAsString('Name', mXMLHead.getElementAsString('document_address.name')+' '+mXMLHead.getElementAsString('document_address.first_name'))
      else mBusOrder.SetFieldValueAsString('Name', mXMLHead.getElementAsString('document_address.additional'));
     if not(NxIsBlank(mXMLHead.getElementAsString('delivery_address.name'))) then mBusOrder.SetFieldValueAsString('Name',
     mBusOrder.GetFieldValueAsString('Name')+ ' - '+mXMLHead.getElementAsString('delivery_address.name')+' '+mXMLHead.getElementAsString('delivery_address.first_name'));

     {if nxisblank(NXSearchreplace(fce(mHodnoty, 'Ic'),' ','',2)) then mBusOrder.SetFieldValueAsString('Name', (Trim(fce(mHodnoty, 'Prijmeni')+' '+fce(mHodnoty, 'Jmeno'))));
        if not(nxisblank(NXSearchreplace(fce(mHodnoty, 'Ic'),' ','',2))) then mBusOrder.SetFieldValueAsString('Name', (Trim(fce(mHodnoty, 'Jmeno')+' '+fce(mHodnoty, 'Prijmeni'))));
        if not(nxisblank(NXSearchreplace(fce(mHodnoty, 'Prijmeni Stavba'),' ','',2))) then mBusOrder.SetFieldValueAsString('Name', (Trim(fce(mHodnoty, 'Jmeno')+' '+fce(mHodnoty, 'Prijmeni')))+' - '+(Trim(fce(mHodnoty, 'Jmeno Stavba')+' '+fce(mHodnoty, 'Prijmeni Stavba'))));
}      //iicompiledate(mXMLHead.getElementAsString('production_beginning.starting_date')))
      // jednatel a datum narození do zakázky
        mXMLHead2:=TNxScriptingXMLWrapper.Create;
        mXMLHead2.loadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\Export fakturačních dat_Smlouva_'+mBusOrder.GetFieldValueAsString('Code')+'.xml');



        mBusOrder.SetFieldValueAsString('Note',
        NxSearchReplace(mXMLHead2.getElementAsString('document_note.content_as_string'),Chr(10),Chr(13)+Chr(10),[srAll]));
        if ElementExists(mXMLHead2, 'related_quotations.quotation') then begin
         if ElementExists(mXMLHead2, 'related_quotations.quotation.document_number') then
         mBusOrder.SetFieldValueAsString('U_NONabidka',mXMLHead2.getElementAsString('related_quotations.quotation.document_number'));
        end;
          for c:=0 to mXMLHead2.getElementsCountInArray('document_number')-1 do begin
             for k:=0 to  mXMLHead2.getElementsCountInArray('additional_customer_data.customer_userfields.userfield')-1 do begin
                if mXMLHead2.getElementAsString('additional_customer_data.customer_userfields.userfield['+IntToStr(k)+'].field_key')='GPX_0_DATUM_DATUM_NAROZEN_' then  begin
                    mBusOrder.SetFieldValueAsDateTime('U_date_of_birth',iicompiledate(mXMLHead2.getElementAsString('additional_customer_data.customer_userfields.userfield['+IntToStr(k)+'].field_value')));
                end;
                if mXMLHead2.getElementAsString('additional_customer_data.customer_userfields.userfield['+IntToStr(k)+'].field_key')='GPX_1_TEXT_JEDNATEL' then begin
                    mBusOrder.SetFieldValueAsString('U_reponsible',mXMLHead2.getElementAsString('additional_customer_data.customer_userfields.userfield['+IntToStr(k)+'].field_value'));
                end;

             end;


          end;
         NxCopyFile(aDirectory+'\'+'Export fakturačních dat_Smlouva_'+mBusOrder.GetFieldValueAsString('Code')+'.xml',
            cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+'Export fakturačních dat_Smlouva_'+mBusOrder.GetFieldValueAsString('Code')+'.xml');
         //DeleteFile(aDirectory+'\'+'Export fakturačních dat_Smlouva_'+mBusOrder.GetFieldValueAsString('Code')+'.xml');
        mXMLHead2.Free;
      //konec jednatel

      //barvy a rámy do zakázky
       mFile := TStringList.Create();
       mMemory:= TMemoryStream.Create;
       //mMemory.LoadFromFile(Directory +'\'+mBusOrder.GetFieldValueAsString('Code')+'.A60_U');

       mMemory.LoadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.A60_U');
       if mMemory.size>0 then begin
       mBytes:=mMemory.GetBytes;
       mFile.Text := TEncoding.UTF8.GetString(mBytes);
       mParams := ParseData(mFile);
       mBarvaList.Clear;
       mBarvaList.Duplicates := dupIgnore;
       mRamList.Clear;
       for i := 1 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin

        mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
        if not(nxisblank(mParRow.ParamByName('barvaname').AsString)) then begin
         //NxShowSimpleMessage(mParRow.ParamByName('barvaname').AsString+' '+ IntToStr(mBarvaList.IndexOfName(mParRow.ParamByName('barvaname').AsString)),mSite);
         if mBarvaList.IndexOf(mParRow.ParamByName('barvaname').AsString) < 0 then mBarvaList.Add(mParRow.ParamByName('barvaname').AsString);

        end;
        if not(nxisblank(mParRow.ParamByName('RamSystem').AsString)) then begin
           if mRamList.IndexOf(mParRow.ParamByName('RamSystem').AsString) < 0 then mRamList.Add(mParRow.ParamByName('RamSystem').AsString);
        end;
       end;
       end;
      if mBarvaList.count>0 then begin
        for i:=0 to mBarvaList.Count-1 do begin
          if i=0 then mBarva:=mBarvaList.strings[i] else mBarva:= mBarva+'|'+mBarvaList.strings[i];
        end;
      end;
      if mRamList.count>0 then begin
        for i:=0 to mRamList.Count-1 do begin
          if i=0 then mRam:=mRamList.strings[i] else mRam:= mRam+'|'+mRamList.strings[i];
        end;
      end;
     //konec barev a rámů do zakázek
     //Jednotky
       if FileExists((cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.KAP_U')) then begin
       mFile := TStringList.Create();
       mMemory:= TMemoryStream.Create;
       //mMemory.LoadFromFile(Directory +'\'+mBusOrder.GetFieldValueAsString('Code')+'.A60_U');

       mMemory.LoadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.KAP_U');
       if mMemory.size>0 then begin
       mBytes:=mMemory.GetBytes;
       mFile.Text := TEncoding.UTF8.GetString(mBytes);
       mParams := ParseDataJednotky(mFile);
       mTime1 := 0;
       mtime2 := 0;

      for i := 0 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
        mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
        if mParRow.ParamByName('Type').AsString='7401' then mTime1:=mTime1+strtofloat(NxSearchReplace(NxLeft(mParRow.ParamByName('Time').AsString,Length(mParRow.ParamByName('Time').AsString)-3),'.',',',2));
        if mParRow.ParamByName('Type').AsString='7501' then mTime2:=mTime2+strtofloat(NxSearchReplace(NxLeft(mParRow.ParamByName('Time').AsString,Length(mParRow.ParamByName('Time').AsString)-3),'.',',',2));
      end;
      end;
      end;
      {if mTime1>0 then} mBusOrder.SetFieldValueAsFloat('X_kap_ob_std',mTime1);
      {if mTime2>0 then} mBusOrder.SetFieldValueAsFloat('X_kap_ob_atyp',mTime2);
     //konec Jednotek
     mBusOrder.SetFieldValueAsString('X_colour',NxLeft(mBarva,100));
     mbusorder.SetFieldValueAsString('X_profil',NxLeft(mRam,100));
     mBusOrder.SetFieldValueAsString('U_NOProjekt',mXMLHead.getElementAsString('parent_project.project_number'));
     if NxIsBlank(Trim(mBusOrder.GetFieldValueAsString('Name'))) then mBusOrder.SetFieldValueAsString('Name', mXMLHead.getElementAsString('document_address.name')+' '+mXMLHead.getElementAsString('document_address.first_name'));
     mbusorder.Save;
     //SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(aOS) ,mXMLHead.getElementAsString('document_number')+ ' zpracována do Abry', 'Zakázka byla zpracována do Abry', '', 1);
     mBO_Code:=mBusOrder.GetFieldValueAsString('Code');
     mBusOrder_ID:=mBusOrder.oid;
     mBusOrder.Free;
   end;

    mROOID:=scrGetReceivedOrder_ID(AOS,'X_zakazka',(trim(mBO_Code)));
   if not(NxIsEmptyOID(mROOID)) then begin
      mROHead:=AOS.CreateObject(Class_ReceivedOrder);
      mROHead.Load(mROOID,nil);
      mBusOrder:=AOS.CreateObject(Class_BusOrder);
      mbusorder.Load(mBusOrder_ID,nil);
      mRows := mROHead.GetLoadedCollectionMonikerForFieldCode(mROHead.GetFieldCode('Rows'));
      if (mBusOrder.GetFieldValueAsString('X_stav')='2100000101') then begin
         for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item')-1 do begin
           for mRowIndex:=0 to mRows.count-1 do begin
             if mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number')=mrows.BusinessObject[mRowIndex].GetFieldValueAsString('U_Position') then begin
              mrows.BusinessObject[mRowIndex].setFieldVAlueasfloat('U_CostPrice',NxRoundByValue(StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_primary_cost'),'.',',',[srAll])),1,1));
              mFile := TStringList.Create();
             mMemory:= TMemoryStream.Create;
             mMemory.LoadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.A60_U');
             mBytes:=mMemory.GetBytes;
             mFile.Text := TEncoding.UTF8.GetString(mBytes);
             mParams := ParseData(mFile);
             mrows.BusinessObject[mRowIndex].SetFieldValueAsString('U_Poznamka','');
           for i := 1 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
             mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
             if mParRow.ParamByName('Position2').AsString=mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number') then begin
              if not(nxisblank(mParRow.ParamByName('Skupina').AsString)) then mrows.BusinessObject[mRowIndex].SetFieldValueAsString('U_Poznamka',AnsiLeftstr(mrows.BusinessObject[mRowIndex].GetFieldValueAsString('U_Poznamka')+'Systém: '+mParRow.ParamByName('Skupina').AsString,100));
              if not(nxisblank(mParRow.ParamByName('RamSystem').AsString)) then mrows.BusinessObject[mRowIndex].SetFieldValueAsString('U_Poznamka',AnsiLeftstr(mrows.BusinessObject[mRowIndex].GetFieldValueAsString('U_Poznamka')+', Rám: '+mParRow.ParamByName('RamSystem').AsString,100));
              if not(nxisblank(mParRow.ParamByName('barvaname').AsString)) then mrows.BusinessObject[mRowIndex].SetFieldValueAsString('U_Poznamka',AnsiLeftstr(mrows.BusinessObject[mRowIndex].GetFieldValueAsString('U_Poznamka')+', Barva: '+mParRow.ParamByName('barvaname').AsString,100));
              //NxScriptingLog.WriteEvent(logInfo, 'bez zápisu_Index '+IntToStr(i)+' Pozice'+mParRow.ParamByName('Position2').AsString+' ItemNumberInternal:'+mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number'));
             end;
           end;

             end;
           end;
         end;
      end;
      if (mBusOrder.GetFieldValueAsString('X_stav')='3100000101') then begin
      for z:=0 to mrows.Count-1 do begin
        mRORow:=mRows.BusinessObject[z];
        if not(mRORow.GetFieldValueAsInteger('RowType')=0) then begin
          mRORow.MarkForDelete;
        end;
      end;
      //opětovný import řádků
           for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item')-1 do begin
          mDescList:=TStringList.create;
          mRORow:=mRows.AddNewObject;
          mRORow.SetFieldValueAsInteger('RowType',3);
        //mReceivedOrderRowBO.SetFieldValueAsString('Store_ID','1000000101');
          mRORow.SetFieldValueAsString('Store_ID',scrGetStore_ID(aOS,'Code',Trim(NxLeft(mXMLHead.getElementAsString('document_number'),2))));
          AStoreCard_id:=scrGetStoreCard_ID(AOS,'Code',mBusOrder.GetFieldValueAsString('Code')+'-PLV');
          if NxIsEmptyOID(astorecard_id) then begin
              mStoreCard := AOS.CreateObject(Class_StoreCard);
              mStoreCard.New;
              mStoreCard.Prefill;
              mStoreCard.SetFieldValueAsString('Code',mBusOrder.GetFieldValueAsString('Code')+'-PLV');
              mStoreCard.SetFieldValueAsString('name', 'Okna,dveře zakázka '+mBusOrder.GetFieldValueAsString('Code'));
              mStoreCard.SetFieldValueAsString('VatRate_ID', '0'+mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].value_added_tax_percent')+'00X0000');
              mStorecard.SetFieldValueAsString('StoreCardCategory_id','K100000101');
              mStoreCard.Save;
              astorecard_id:=mStoreCard.OID;
              mstorecard.free;

          end;
          mRORow.SetFieldValueAsString('StoreCard_ID', AStoreCard_ID);
          {mDescList.Text:=mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_text.content_as_string');
          for i:=0 to mDescList.count-1 do begin
            NxShowSimpleMessage(mdesclist.strings[i],nil);
            if NxLeft(mDescList.strings[i],7)='Profil:' then mRORow.SetFieldValueAsString('U_Poznamka', copy(mDescList.strings[i],9,30));
            if NxLeft(mDescList.strings[i],4)='rám:' then mRORow.SetFieldValueAsString('U_Poznamka', mRORow.GetFieldValueAsString('U_Poznamka')+','+copy(mDescList.strings[i],5,30));
            if NxLeft(mDescList.strings[i],6)='barva:' then mRORow.SetFieldValueAsString('U_Poznamka', mRORow.GetFieldValueAsString('U_Poznamka')+','+copy(mDescList.strings[i],7,30));

          end; }
            mFile := TStringList.Create();
            mMemory:= TMemoryStream.Create;
            mMemory.LoadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.A60_U');
            mBytes:=mMemory.GetBytes;
            mFile.Text := TEncoding.UTF8.GetString(mBytes);
            mParams := ParseData(mFile);

           for i := 1 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
             mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
             if mParRow.ParamByName('Position2').AsString=mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number') then begin
              if not(nxisblank(mParRow.ParamByName('Skupina').AsString)) then mRORow.SetFieldValueAsString('U_Poznamka',mRORow.GetFieldValueAsString('U_Poznamka')+'Systém: '+mParRow.ParamByName('Skupina').AsString);
              if not(nxisblank(mParRow.ParamByName('RamSystem').AsString)) then mRORow.SetFieldValueAsString('U_Poznamka',mRORow.GetFieldValueAsString('U_Poznamka')+', Rám: '+mParRow.ParamByName('RamSystem').AsString);
              if not(nxisblank(mParRow.ParamByName('barvaname').AsString)) then mRORow.SetFieldValueAsString('U_Poznamka',mRORow.GetFieldValueAsString('U_Poznamka')+', Barva: '+mParRow.ParamByName('barvaname').AsString);
              mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+IntToStr(i),3));
              //NxScriptingLog.WriteEvent(logInfo, 'Index '+IntToStr(i)+' Pozice'+mParRow.ParamByName('Position2').AsString+' ItemNumberInternal:'+mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number'));
             end;
           end;
          //mReceivedOrderRowBO.SetFieldValueAsString('StoreCard_ID', scrGetStoreCardRel2_ID(OS, mbusOrder.GetFieldValueAsString('Division_ID')));
          mRORow.SetFieldValueAsFloat('Quantity', StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_piece'),'.',',',[srAll])));
          //mRORow.setFieldVAlueasfloat('UnitPrice',NxRoundByValue(StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_price'),'.',',',[srAll])),1,1));
          mRORow.setFieldVAlueasfloat('U_CostPrice',NxRoundByValue(StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_primary_cost'),'.',',',[srAll])),1,1));
          mRORow.SetFieldValueAsString('Division_id', mBusOrder.GetFieldValueAsString('Division_ID'));
          mRORow.SetFieldValueAsString('BusOrder_id',mBusOrder_id);
          //mRORow.SetFieldValueAsString('VatRate',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].value_added_tax_percent'));
          mRORow.SetFieldValueAsString('VatRate_ID','0'+mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].value_added_tax_percent')+'00X0000');
          mRORow.SetFieldValueAsString('U_Position',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number'));
          //mRORow.SetFieldValueAsString('U_Sort',NxRight('00'+mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number_internal'),3));
          mRORow.SetFieldValueAsFloat('U_glass_x', StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].dimensions.width.dim_value'),'.',',',[srAll])));
          mRORow.SetFieldValueAsFloat('U_glass_y', StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].dimensions.height.dim_value'),'.',',',[srAll])));
          //mRORow.SetFieldValueAsInteger('Posindex',mReceivedOrderRowBO.GetFieldValueAsInteger('Posindex'));
          //mRORow.SetFieldValueAsString('X_kod_MOPR',mParRow.ParamByName('Storecard_code').AsString);
          mRORow.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
          mROROw.SetFieldValueAsString('X_Sashsystem',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].technical_informations.propertys.sashsystem1')+'  ###'+IntToStr(NxCharCount('|',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].technical_informations.propertys.sashsystem1'))));
          if mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
            for mAL:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
              mRORow.SetFieldValueAsFloat('UnitPrice',mRORow.GetFieldValueAsFloat('UnitPrice')+
              NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_piece'))*
              NxRound(NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_price'))
              *NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.value')),ctArithmetic)
               );
              mRORow.SetFieldValueAsFloat('U_CostPrice',mRORow.GetFieldValueAsFloat('U_CostPrice')+NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_primary_cost')));
              if mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].follow-on_accessory_list.follow-on_accessory_item')>0 then begin
                for mFAL:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].follow-on_accessory_list.follow-on_accessory_item')-1 do begin
                  mRORow.SetFieldValueAsFloat('U_CostPrice',mRORow.GetFieldValueAsFloat('U_CostPrice')+NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].follow-on_accessory_list.follow-on_accessory_item['+inttostr(mFAL)+'].item_primary_cost')));
                end;
              end;
            end;
          end;
          //if not(nxisblank((mParRow.ParamByName('Colour').AsString))) then mRORow.SetFieldValueAsString('U_Poznamka',(mParRow.ParamByName('Colour').AsString));
      end;
     for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].article_item')-1 do begin
         if not(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal')='INFO') then begin
          mprice:=0;
          mRORow:=mRows.AddNewObject;
          mRORow.SetFieldValueAsInteger('RowType',3);
        //mReceivedOrderRowBO.SetFieldValueAsString('Store_ID','1000000101');
          //Nove dohledavani
            AStoreCard_ID:= scrgetStorecardnewMOPR_ID(aOS,mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
            if not(NxIsEmptyOID(AStoreCard_ID)) then mstorecard_ID:=AStoreCard_ID;
            if NxIsEmptyOID(astorecard_id) then begin
                MOPRSuffix:=scrgetStorecardnewMOPRsuffix_ID(AOS,mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
                MOPRSuffix:=(NxSearchReplace(MOPRSuffix,'"','',[srAll]));
                MOPRIndex:= scrgetStorecardnewMOPRIndex_ID(AOS,mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
                MOPRName:= scrgetStorecardnewMOPRName_ID(AOS,mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
                MOPRName:=(NxSearchReplace(MOPRName,'"','',[srAll]));
                MOPRCategory:=scrgetStorecardnewMOPRCategory_ID(AOS,mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
                AStoreCard_id:=scrGetStoreCard_ID(AOS,'Code',mBusOrder.GetFieldValueAsString('Code')+'-'+MOPRSuffix);
                if NxIsEmptyOID(astorecard_id) and not(NxIsBlank(MOPRSuffix))then begin
                  mStoreCard := AOS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
                  mStoreCard.New;
                  mStoreCard.Prefill;
                  mStoreCard.SetFieldValueAsString('Code',mBusOrder.GetFieldValueAsString('Code')+'-'+MOPRSuffix);
                  mStoreCard.SetFieldValueAsString('name', MOPRName+' '+mBusOrder.GetFieldValueAsString('Code'));
                  mStoreCard.SetFieldValueAsString('VatRate_ID', '0'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].value_added_tax_percent')+'00X0000');
                  mStorecard.SetFieldValueAsString('StoreCardCategory_id',MOPRCategory);
                  mStoreCard.Save;
                  astorecard_id:=mStoreCard.OID;
                  mstorecard.free;

                end;
                mstorecard_id:=AStoreCard_ID;


            end;
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes', mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes2', mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes3', mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes4', mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));

         //konec noveho dohledavani
         if not(NxIsEmptyOID(mStoreCard_ID)) then begin
          mRORow.SetFieldValueAsInteger('RowType',3);
          mRORow.SetFieldValueAsString('Store_ID',scrGetStore_ID(aOS,'Code',Trim(NxLeft(mXMLHead.getElementAsString('document_number'),2))));
          mrorow.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);

          end;
          if NxIsEmptyOID(mStoreCard_ID) then begin
          mRORow.SetFieldValueAsInteger('RowType',2);
          mrorow.SetFieldValueAsString('Text',MOPRName);
          if NxIsBlank(MOPRName) then mrorow.SetFieldValueAsString('Text',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].short_description'));
          // generování emailu
            {  if countMOPr(aos,mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'))=0 then begin
                 mDivisionBO:=aOS.CreateObject('O1X54EUXPZCL35CH000ILPWJF4');
                 mDivisionBO.Load(mBusOrder.GetFieldValueAsString('Division_ID'),nil);
                 mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');
                  mMOPREmail:=scrEmailMOPR(aOS);
                SendInternalMail(aOS, mTo,'',mMOPREmail,
                         'Zakázka '+mBusOrder.GetFieldValueAsString('Code')+ ' Nesp.přísl'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'),
                         'Zakázka obsahuje příslušenství nebo slevu, která není specifikována v číselníku "Příslušenství - sklad".',
                         'Přílohy',mROHead.GetFieldValueAsString('Firm_ID'),mBusOrder.GetFieldValueAsString('Division_ID'),mBusOrder.OID);
              end;       }
          // konec generování emailu

          end;
          mRORow.SetFieldValueAsFloat('Quantity', StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_quantity.value'),'.',',',[srAll]))*StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_piece'),'.',',',[srAll])));
          mRORow.SetFieldValueAsString('Qunit',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_quantity.unit'));
          //mRORow.setFieldVAlueasfloat('UnitPrice',NxRoundByValue(StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_price'),'.',',',[srAll])),1,1));
          if mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
            for z:=0 to mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
              mPrice:= mPrice+NxRoundByValue(
              StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+IntToStr(z)+'].item_piece'),'.',',',[srAll]))*
              StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+IntToStr(z)+'].item_quantity.value'),'.',',',[srAll]))*
              StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+IntToStr(z)+'].item_price'),'.',',',[srAll])),1,1)
            end;
          end;
          if mPrice>0 then begin
            mPrice:=mprice+(StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_quantity.value'),'.',',',[srAll]))*mRORow.GetFieldVAlueasfloat('UnitPrice'));
            //mRORow.setFieldVAlueasfloat('UnitPrice',mprice);
            mRORow.SetFieldValueAsFloat('Quantity',StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_piece'),'.',',',[srAll])));


          end;
          mFile := TStringList.Create();
          mMemory:= TMemoryStream.Create;
          mMemory.LoadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.A60_U');
          mBytes:=mMemory.GetBytes;
          mFile.Text := TEncoding.UTF8.GetString(mBytes);
          mParams := ParseData(mFile);
          for i := 1 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do
          begin
             mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
             if mParRow.ParamByName('Position2').AsString=mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number') then
             begin
               mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+IntToStr(i),3));
               //NxScriptingLog.WriteEvent(logInfo, 'Index '+IntToStr(i)+' Pozice'+mParRow.ParamByName('Position2').AsString+' ItemNumberInternal:'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number'));
             end;
          end;
          mRORow.SetFieldValueAsString('Division_id', mBusOrder.GetFieldValueAsString('Division_ID'));
          mRORow.SetFieldValueAsString('BusOrder_id',mBusOrder_id);
          //mRORow.SetFieldValueAsString('VatRate',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].value_added_tax_percent'));
          mRORow.SetFieldValueAsString('VatRate_ID','0'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].value_added_tax_percent')+'00X0000');
          mRORow.SetFieldValueAsString('U_Position',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number'));
          //mRORow.SetFieldValueAsString('U_Sort',NxRight('00'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number'),3));
          //mRORow.SetFieldValueAsInteger('Posindex',mReceivedOrderRowBO.GetFieldValueAsInteger('Posindex'));
          mRORow.SetFieldValueAsString('X_kod_MOPR',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
          mRORow.SetFieldValueAsString('U_Poznamka',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].short_description'));
          mRORow.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
          //if not(nxisblank((mParRow.ParamByName('Colour').AsString))) then mRORow.SetFieldValueAsString('U_Poznamka',(mParRow.ParamByName('Colour').AsString));
         end;
      end;
      for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].referred_item')-1 do begin
          if not(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal')='INFO') then begin
          mRORow:=mRows.AddNewObject;
          mStoreCard_ID:='';
          mPrice:=0;
        //mReceivedOrderRowBO.SetFieldValueAsString('Store_ID','1000000101');
          //Nove dohledavani
            AStoreCard_ID:= scrgetStorecardnewMOPR_ID(aOS,mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
            if not(NxIsEmptyOID(AStoreCard_ID)) then mstorecard_ID:=AStoreCard_ID;
            if NxIsEmptyOID(astorecard_id) then begin
                MOPRSuffix:=scrgetStorecardnewMOPRsuffix_ID(AOS,mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
                MOPRSuffix:=(NxSearchReplace(MOPRSuffix,'"','',[srAll]));
                MOPRIndex:= scrgetStorecardnewMOPRIndex_ID(AOS,mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
                MOPRName:= scrgetStorecardnewMOPRName_ID(AOS,mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
                MOPRName:=(NxSearchReplace(MOPRName,'"','',[srAll]));
                MOPRCategory:=scrgetStorecardnewMOPRCategory_ID(AOS,mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
                AStoreCard_id:=scrGetStoreCard_ID(AOS,'Code',mBusOrder.GetFieldValueAsString('Code')+'-'+MOPRSuffix);
                if NxIsEmptyOID(astorecard_id) and not(NxIsBlank(MOPRSuffix))then begin
                  mStoreCard := AOS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
                  mStoreCard.New;
                  mStoreCard.Prefill;
                  mStoreCard.SetFieldValueAsString('Code',mBusOrder.GetFieldValueAsString('Code')+'-'+MOPRSuffix);
                  mStoreCard.SetFieldValueAsString('name', MOPRName+' '+mBusOrder.GetFieldValueAsString('Code'));
                  mStoreCard.SetFieldValueAsString('VatRate_ID', '0'+mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].value_added_tax_percent')+'00X0000');
                  mStorecard.SetFieldValueAsString('StoreCardCategory_id',MOPRCategory);
                  mStoreCard.Save;
                  astorecard_id:=mStoreCard.OID;
                  mstorecard.free;

                end;
                mstorecard_id:=AStoreCard_ID;


            end;
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes', mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes2', mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes3', mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes4', mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));

         //konec noveho dohledavani
          if not(NxIsEmptyOID(mStoreCard_ID)) then begin
          mRORow.SetFieldValueAsInteger('RowType',3);
          mRORow.SetFieldValueAsString('Store_ID',scrGetStore_ID(aOS,'Code',Trim(NxLeft(mXMLHead.getElementAsString('document_number'),2))));
          mrorow.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
          end;
          if NxIsEmptyOID(mStoreCard_ID) then begin
          mRORow.SetFieldValueAsInteger('RowType',2);
          mrorow.SetFieldValueAsString('Text',MOPRName);
          if NxIsBlank(MOPRName) then mrorow.SetFieldValueAsString('Text',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].short_description'));
          // generování emailu
            {  if countMOPr(aos,mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'))=0 then begin
                 mDivisionBO:=aOS.CreateObject('O1X54EUXPZCL35CH000ILPWJF4');
                 mDivisionBO.Load(mBusOrder.GetFieldValueAsString('Division_ID'),nil);
                 mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');
                  mMOPREmail:=scrEmailMOPR(aOS);
                SendInternalMail(aOS, mto,'',mMOPREmail,
                         'Zakázka '+mBusOrder.GetFieldValueAsString('Code')+ ' Nesp.přísl'+mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'),
                         'Zakázka obsahuje příslušenství nebo slevu, která není specifikována v číselníku "Příslušenství - sklad".',
                         'Přílohy',mROHead.GetFieldValueAsString('Firm_ID'),mBusOrder.GetFieldValueAsString('Division_ID'),mBusOrder.OID);
              end;   }
          // konec generování emailu
          end;
          //NxShowSimpleMessage(MOPRName,nil);
          mRORow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_quantity.value'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_piece')));
          mRORow.SetFieldValueAsString('Qunit',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_quantity.unit'));
          mRORow.setFieldVAlueasfloat('UnitPrice',NxRoundByValue(NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_price')),1,1));
          if mXMLHead.getElementsCountInArray('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
            for z:=0 to mXMLHead.getElementsCountInArray('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
              mPrice:= mPrice+NxRoundByValue(
              NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+IntToStr(z)+'].item_piece'))*
              NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+IntToStr(z)+'].item_quantity.value'))*
              NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+IntToStr(z)+'].item_price')),1,1)
            end;
          end;
          if mPrice>0 then begin
            mPrice:=mprice+(NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_quantity.value'))*mRORow.GetFieldVAlueasfloat('UnitPrice'));
            //mRORow.setFieldVAlueasfloat('UnitPrice',mprice);
            mRORow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_piece')));
          end;
          mFile := TStringList.Create();
          mMemory:= TMemoryStream.Create;
          mMemory.LoadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.A60_U');
          mBytes:=mMemory.GetBytes;
          mFile.Text := TEncoding.UTF8.GetString(mBytes);
          mParams := ParseData(mFile);
          for i := 1 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
            mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
            if mParRow.ParamByName('Position2').AsString=mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number') then begin
               mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+IntToStr(i),3));
               //NxScriptingLog.WriteEvent(logInfo, 'Index '+IntToStr(i)+' Pozice'+mParRow.ParamByName('Position2').AsString+' ItemNumberInternal:'+mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'));
            end;
          end;

          mRORow.SetFieldValueAsString('Division_id', mBusOrder.GetFieldValueAsString('Division_ID'));
          mRORow.SetFieldValueAsString('BusOrder_id',mBusOrder_id);
          //mRORow.SetFieldValueAsString('VatRate',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].value_added_tax_percent'));
          mRORow.SetFieldValueAsString('VatRate_ID','0'+mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].value_added_tax_percent')+'00X0000');
          mRORow.SetFieldValueAsString('U_Position',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'));
          //mRORow.SetFieldValueAsString('U_Sort',NxRight('00'+mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'),3));
          //mRORow.SetFieldValueAsInteger('Posindex',mReceivedOrderRowBO.GetFieldValueAsInteger('Posindex'));
          mRORow.SetFieldValueAsString('X_kod_MOPR',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
          mRORow.SetFieldValueAsString('U_Poznamka',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].short_description'));
          mRORow.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
       end;
      end;
     end;
    //mROHead.SetFieldValueAsString('Description','smlouva obchod '+ FloatToStr(NxIBStrToFloat(mXMLHead.getElementAsString('list_of_balances.amount_for_payment.final_amount')))+ ' Kč');
    mROHead.SetFieldValueAsString('Description','smlouva obchod ');
    //dohledání cen z fakturačního reportu
     if  (mBusOrder.GetFieldValueAsString('X_stav')='3100000101') then begin
        mXMLHead2:=TNxScriptingXMLWrapper.Create;
        mXMLHead2.loadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\Export fakturačních dat_Smlouva_'+mBusOrder.GetFieldValueAsString('Code')+'.xml');
        NxScriptingLog.WriteEvent(logInfo, 'načetl jsem soubor');
        { BOMAnotice: nesmí se používat CountOfNotDeleted ... OMG
         for i:=0 to mXMLHead2.getElementsCountInArray('document_items')-1 do begin
            for j:=0 to mXMLHead2.getElementsCountInArray('document_items[0].item_list.construction_item')-1 do begin
               for mRI:=0 to mrows.CountOfNotDeleted-1 do begin
                 if mrows.BusinessObject[mRI].GetFieldValueAsString('U_Position')=mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_number') then begin
                   if  ElementExists(mXMLHead2, 'document_items[0].item_list.construction_item['+inttostr(j)+'].printing_prices.item_unit_price') then begin
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].quantity_multiplied_by_piece.value')));
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('U_sellprice', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].printing_prices.item_unit_price')));
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('UnitPrice',mrows.BusinessObject[mRI].GetFieldValueAsFloat('U_sellprice'));
                   end;
                 end;
               end;
            end;
            for j:=0 to mXMLHead2.getElementsCountInArray('document_items[0].item_list.article_item')-1 do begin
              for mRI:=0 to mrows.CountOfNotDeleted-1 do begin
                 if mrows.BusinessObject[mRI].GetFieldValueAsString('U_Position')=mXMLHead2.getElementAsString('document_items[0].item_list.article_item['+inttostr(j)+'].item_number') then begin
                   if  ElementExists(mXMLHead2, 'document_items[0].item_list.article_item['+inttostr(j)+'].printing_prices.item_total_price') then begin
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.article_item['+inttostr(j)+'].quantity_multiplied_by_piece.value')));
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('U_sellprice', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.article_item['+inttostr(j)+'].printing_prices.item_total_price')));
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('UnitPrice',0);
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('TotalPrice',mrows.BusinessObject[mRI].GetFieldValueAsFloat('U_sellprice'));
                   end;
                 end;
               end;

            end;
            for j:=0 to mXMLHead2.getElementsCountInArray('document_items[0].item_list.referred_item')-1 do begin
              for mRI:=0 to mrows.CountOfNotDeleted-1 do begin
                 if mrows.BusinessObject[mRI].GetFieldValueAsString('U_Position')=mXMLHead2.getElementAsString('document_items[0].item_list.referred_item['+inttostr(j)+'].item_number') then begin
                  if ElementExists(mXMLHead2, 'document_items[0].item_list.referred_item['+inttostr(j)+'].printing_prices.item_total_price') then begin
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.referred_item['+inttostr(j)+'].quantity_multiplied_by_piece.value')));
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('U_sellprice', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.referred_item['+inttostr(j)+'].printing_prices.item_total_price')));
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('UnitPrice',0);
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('TotalPrice',mrows.BusinessObject[mRI].GetFieldValueAsFloat('U_sellprice'));
                   end;
                  end;
               end;

            end;
         end; }
          for i:=0 to mXMLHead2.getElementsCountInArray('document_items')-1 do
          begin
            for j:=0 to mXMLHead2.getElementsCountInArray('document_items[0].item_list.construction_item')-1 do
            begin
              for mRI:=0 to mrows.Count -1 do
              begin
                mRORow := mrows.BusinessObject[mRI];
                if not(osMarkForDelete in mRORow.State) then
                begin
                  if mRORow.GetFieldValueAsString('U_Position')=mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_number') then
                  begin
                    if  ElementExists(mXMLHead2, 'document_items[0].item_list.construction_item['+inttostr(j)+'].printing_prices.item_unit_price') then
                    begin
                      mRORow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].quantity_multiplied_by_piece.value')));
                      mRORow.SetFieldValueAsFloat('U_sellprice', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].printing_prices.item_unit_price')));
                      mRORow.SetFieldValueAsFloat('UnitPrice',mRORow.GetFieldValueAsFloat('U_sellprice'));
                    end;
                  end;
                end;
              end;
            end;
            for j:=0 to mXMLHead2.getElementsCountInArray('document_items[0].item_list.article_item')-1 do
            begin
              for mRI:=0 to mrows.Count -1 do
              begin
                mRORow := mrows.BusinessObject[mRI];
                if not(osMarkForDelete in mRORow.State) then
                begin
                  if mRORow.GetFieldValueAsString('U_Position')=mXMLHead2.getElementAsString('document_items[0].item_list.article_item['+inttostr(j)+'].item_number') then
                  begin
                    if  ElementExists(mXMLHead2, 'document_items[0].item_list.article_item['+inttostr(j)+'].printing_prices.item_total_price') then
                    begin
                     mRORow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.article_item['+inttostr(j)+'].quantity_multiplied_by_piece.value')));
                     mRORow.SetFieldValueAsFloat('U_sellprice', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.article_item['+inttostr(j)+'].printing_prices.item_total_price')));
                     mRORow.SetFieldValueAsFloat('UnitPrice',0);
                     mRORow.SetFieldValueAsFloat('TotalPrice',mRORow.GetFieldValueAsFloat('U_sellprice'));
                    end;
                  end;
                end;
              end;
            end;
            for j:=0 to mXMLHead2.getElementsCountInArray('document_items[0].item_list.referred_item')-1 do
            begin
              for mRI:=0 to mrows.Count -1 do
              begin
                mRORow := mrows.BusinessObject[mRI];
                if not(osMarkForDelete in mRORow.State) then
                begin
                  if mRORow.GetFieldValueAsString('U_Position')=mXMLHead2.getElementAsString('document_items[0].item_list.referred_item['+inttostr(j)+'].item_number') then
                  begin
                    if ElementExists(mXMLHead2, 'document_items[0].item_list.referred_item['+inttostr(j)+'].printing_prices.item_total_price') then
                    begin
                      mRORow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.referred_item['+inttostr(j)+'].quantity_multiplied_by_piece.value')));
                      mRORow.SetFieldValueAsFloat('U_sellprice', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.referred_item['+inttostr(j)+'].printing_prices.item_total_price')));
                      mRORow.SetFieldValueAsFloat('UnitPrice',0);
                      mRORow.SetFieldValueAsFloat('TotalPrice',mRORow.GetFieldValueAsFloat('U_sellprice'));
                    end;
                  end;
                end;
              end;
            end;
          end;
        mXMLHead2.free;
        DeleteFile(aDirectory+'\'+'Export fakturačních dat_Smlouva_'+mBusOrder.GetFieldValueAsString('Code')+'.xml');
       end;
    // konec dohledávání cen z fakturačního reportu
    mROHead.Save;
    mROOID:= mROHead.OID;
    //mO := TNxHeaderBusinessObject(mROHead);
    mROHead.Free;
    //řazení

     if not(NxIsEmptyOID(mROOID)) then begin
        mROHead:=AOS.CreateObject(Class_ReceivedOrder);
        mrohead.Load(mROOID,nil);
       ss := TStringList.Create;
       ss2 := TStringList.Create;
       for mRaz:=0 to mROHead.GetLoadedCollectionMonikerForFieldCode(mROHead.GetFieldCode('Rows')).count-1 do begin
          mRORow:= mROHead.GetLoadedCollectionMonikerForFieldCode(mROHead.GetFieldCode('Rows')).BusinessObject[mRaz];
          mPOSIndex := mRORow.GetFieldValueAsInteger('POSIndex');
          mSCName := mRORow.GetFieldValueAsString('U_Sort');
          ss.Values[mSCName + mRORow.OID] := mRORow.OID + IntToStr(mPOSIndex);
        end;
        ss.Sort;
        for mRaz:=0 to ss.Count-1 do begin
          s := Copy(ss.ValueFromIndex(mRaz), 1, 10);
          ss2.Values[s] := IntToStr(mRaz+1);
        end;
        for mRaz:=0 to mROHead.GetLoadedCollectionMonikerForFieldCode(mROHead.GetFieldCode('Rows')).count-1 do begin
          mRORow:= mROHead.GetLoadedCollectionMonikerForFieldCode(mROHead.GetFieldCode('Rows')).BusinessObject[mRaz];
          mRORow.SetFieldValueAsInteger('Posindex',StrToInt(ss2.Values[mRORow.OID]));
        end;
        mROHead.save;
        mROHead.Free;



      end;
    //konec řazení
     //mStav:=1;
    end;
    if NxIsEmptyOID(mROOID) then begin
    mROHead:=AOS.CreateObject(Class_ReceivedOrder);
    mBusOrder:=AOS.CreateObject(Class_BusOrder);
    mBusOrder.load(mBusOrder_ID,nil);
    mROHead.New;
    mROHead.Prefill;
    mROHead.SetFieldValueAsString('Firm_ID',mFirm_ID);
    mROHead.SetFieldValueAsInteger('TotalRounding',257);
    if not(mfirmoffice_id='') then mROHead.SetFieldValueAsString('FirmOffice_ID',mFirmOffice_ID);
    if NxIsEmptyOID(mFirmOffice_ID) then mROHead.SetFieldValueAsString('FirmOffice_ID',scrFirmOffice_ID(AOS,'Parent_ID',mFirm_ID));
    mROhead.SetFieldValueAsString('Docqueue_id','B200000101');
    if copy(mXMLHead.getElementAsString('document_number'),1,2)='QL' then mROhead.SetFieldValueAsString('Docqueue_id','1F30000101');
    if copy(mXMLHead.getElementAsString('document_number'),1,2)='YR' then mROhead.SetFieldValueAsString('Docqueue_id','1130000101');
    mROhead.setfieldvalueasstring('X_zakazka',mXMLHead.getElementAsString('document_number'));
    {mROHead.SetFieldValueAsFloat('DocumentDiscount',100-(100*(NxIBStrToFloat(mXMLHead.getElementAsString('list_of_balances.amount_net.initial_amount'))/
    NxIBStrToFloat(mXMLHead.getElementAsString('list_of_balances.amount_item_prices.initial_amount')
    ))));}
    //mROHead.SetFieldValueAsFloat('DocumentDiscount',-NxIBStrToFloat(Trim(fce(mHodnoty, 'Sleva 1 v %'))));
    if NxSearch(mXMLHead.getElementAsString('production_beginning.description'),'##',2,0)>0 then mROHead.SetFieldValueAsBoolean('X_nestandart',true);
    if mbusorder.GetFieldValueAsBoolean('X_express') then mROHead.SetFieldValueAsBoolean('X_express',true);
     mRows := mROHead.GetCollectionMonikerForFieldCode(mROHead.GetFieldCode('Rows'));
     mRORow := mRows.AddNewObject;
     mRORow.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
     mRORow.SetFieldValueAsInteger('RowType',0);
     mRORow.SetFieldValueAsString('Division_ID',mDivision_ID);
     mRORow.SetFieldValueAsInteger('Posindex',1);
     mRORow.SetFieldValueAsString('U_Sort','000');
     mRORow.SetFieldValueAsString('Text','Fakturujeme Vám za zakázku '+mXMLHead.getElementAsString('document_number'));
     mRORow.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
     for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item')-1 do begin
          mDescList:=TStringList.create;
          mRORow:=mRows.AddNewObject;
          mRORow.SetFieldValueAsInteger('RowType',3);
        //mReceivedOrderRowBO.SetFieldValueAsString('Store_ID','1000000101');
          mRORow.SetFieldValueAsString('Store_ID',scrGetStore_ID(aOS,'Code',Trim(NxLeft(mXMLHead.getElementAsString('document_number'),2))));
          AStoreCard_id:=scrGetStoreCard_ID(AOS,'Code',mBusOrder.GetFieldValueAsString('Code')+'-PLV');
          if NxIsEmptyOID(astorecard_id) then begin
              mStoreCard := AOS.CreateObject(Class_StoreCard);
              mStoreCard.New;
              mStoreCard.Prefill;
              mStoreCard.SetFieldValueAsString('Code',mBusOrder.GetFieldValueAsString('Code')+'-PLV');
              mStoreCard.SetFieldValueAsString('name', 'Okna,dveře zakázka '+mBusOrder.GetFieldValueAsString('Code'));
              mStoreCard.SetFieldValueAsString('VatRate_ID', '0'+mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].value_added_tax_percent')+'00X0000');
              mStorecard.SetFieldValueAsString('StoreCardCategory_id','K100000101');
              mStoreCard.Save;
              astorecard_id:=mStoreCard.OID;
              mstorecard.free;

          end;
          mRORow.SetFieldValueAsString('StoreCard_ID', AStoreCard_ID);
          {mDescList.Text:=mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_text.content_as_string');
          for i:=0 to mDescList.count-1 do begin
            //NxShowSimpleMessage(mdesclist.strings[i],nil);
            if NxLeft(mDescList.strings[i],7)='Profil:' then mRORow.SetFieldValueAsString('U_Poznamka', copy(mDescList.strings[i],9,30));
            if NxLeft(mDescList.strings[i],4)='rám:' then mRORow.SetFieldValueAsString('U_Poznamka', mRORow.GetFieldValueAsString('U_Poznamka')+','+copy(mDescList.strings[i],5,30));
            if NxLeft(mDescList.strings[i],6)='barva:' then mRORow.SetFieldValueAsString('U_Poznamka', mRORow.GetFieldValueAsString('U_Poznamka')+','+copy(mDescList.strings[i],7,30));

          end;}
          mFile := TStringList.Create();
            mMemory:= TMemoryStream.Create;
            mMemory.LoadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.A60_U');
            mBytes:=mMemory.GetBytes;
            mFile.Text := TEncoding.UTF8.GetString(mBytes);
            mParams := ParseData(mFile);
          for i := 1 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
             mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
             if mParRow.ParamByName('Position2').AsString=mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number') then begin
              if not(nxisblank(mParRow.ParamByName('Skupina').AsString)) then mRORow.SetFieldValueAsString('U_Poznamka',mRORow.GetFieldValueAsString('U_Poznamka')+'Systém: '+mParRow.ParamByName('Skupina').AsString);
              if not(nxisblank(mParRow.ParamByName('RamSystem').AsString)) then mRORow.SetFieldValueAsString('U_Poznamka',mRORow.GetFieldValueAsString('U_Poznamka')+', Rám: '+mParRow.ParamByName('RamSystem').AsString);
              if not(nxisblank(mParRow.ParamByName('barvaname').AsString)) then mRORow.SetFieldValueAsString('U_Poznamka',mRORow.GetFieldValueAsString('U_Poznamka')+', Barva: '+mParRow.ParamByName('barvaname').AsString);
              mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+IntToStr(i),3));
              //NxScriptingLog.WriteEvent(logInfo, 'Index '+IntToStr(i)+' Pozice'+mParRow.ParamByName('Position2').AsString+' ItemNumberInternal:'+mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number'));
             end;
           end;
          //mReceivedOrderRowBO.SetFieldValueAsString('StoreCard_ID', scrGetStoreCardRel2_ID(OS, mbusOrder.GetFieldValueAsString('Division_ID')));
          mRORow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_piece')));
          //mRORow.setFieldVAlueasfloat('UnitPrice',NxRoundByValue(NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_price')),1,1));
          mRORow.setFieldVAlueasfloat('U_CostPrice',NxRoundByValue(StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_primary_cost'),'.',',',[srAll])),1,1));
          mRORow.SetFieldValueAsString('Division_id', mBusOrder.GetFieldValueAsString('Division_ID'));
          mRORow.SetFieldValueAsString('BusOrder_id',mBusOrder_id);
          //mRORow.SetFieldValueAsString('VatRate',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].value_added_tax_percent'));
          mRORow.SetFieldValueAsString('VatRate_ID','0'+mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].value_added_tax_percent')+'00X0000');
          mRORow.SetFieldValueAsString('U_Position',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number'));
          //mRORow.SetFieldValueAsString('U_Sort',NxRight('00'+mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number_internal'),3));
          mRORow.SetFieldValueAsFloat('U_glass_x', StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].dimensions.width.dim_value'),'.',',',[srAll])));
          mRORow.SetFieldValueAsFloat('U_glass_y', StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].dimensions.height.dim_value'),'.',',',[srAll])));
          //mRORow.SetFieldValueAsInteger('Posindex',mReceivedOrderRowBO.GetFieldValueAsInteger('Posindex'));
          //mRORow.SetFieldValueAsString('X_kod_MOPR',mParRow.ParamByName('Storecard_code').AsString);
          mROROw.SetFieldValueAsString('X_Sashsystem',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].technical_informations.propertys.sashsystem1')+'  ###'+IntToStr(NxCharCount('|',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].technical_informations.propertys.sashsystem1'))));
          mRORow.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
          if mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
            for mAL:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
              mRORow.SetFieldValueAsFloat('UnitPrice',mRORow.GetFieldValueAsFloat('UnitPrice')+
              NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_piece'))*
              NxRound(NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_price'))
              *NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.value')),ctArithmetic)
               );
              mRORow.SetFieldValueAsFloat('U_CostPrice',mRORow.GetFieldValueAsFloat('U_CostPrice')+NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_primary_cost')));
              if mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].follow-on_accessory_list.follow-on_accessory_item')>0 then begin
                for mFAL:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].follow-on_accessory_list.follow-on_accessory_item')-1 do begin
                  mRORow.SetFieldValueAsFloat('U_CostPrice',mRORow.GetFieldValueAsFloat('U_CostPrice')+NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].follow-on_accessory_list.follow-on_accessory_item['+inttostr(mFAL)+'].item_primary_cost')));
                end;
              end;
            end;
          end;
          //if not(nxisblank((mParRow.ParamByName('Colour').AsString))) then mRORow.SetFieldValueAsString('U_Poznamka',(mParRow.ParamByName('Colour').AsString));
      end;
     for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].article_item')-1 do begin
          if not(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal')='INFO') then begin
          mprice:=0;
          mRORow:=mRows.AddNewObject;
          mRORow.SetFieldValueAsInteger('RowType',3);
        //mReceivedOrderRowBO.SetFieldValueAsString('Store_ID','1000000101');
          //Nove dohledavani
            AStoreCard_ID:= scrgetStorecardnewMOPR_ID(aOS,mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
            if not(NxIsEmptyOID(AStoreCard_ID)) then mstorecard_ID:=AStoreCard_ID;
            if NxIsEmptyOID(astorecard_id) then begin
                MOPRSuffix:=scrgetStorecardnewMOPRsuffix_ID(AOS,mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
                MOPRSuffix:=(NxSearchReplace(MOPRSuffix,'"','',[srAll]));
                MOPRIndex:= scrgetStorecardnewMOPRIndex_ID(AOS,mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
                MOPRName:= scrgetStorecardnewMOPRName_ID(AOS,mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
                MOPRName:=(NxSearchReplace(MOPRName,'"','',[srAll]));
                MOPRCategory:=scrgetStorecardnewMOPRCategory_ID(AOS,mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
                AStoreCard_id:=scrGetStoreCard_ID(AOS,'Code',mBusOrder.GetFieldValueAsString('Code')+'-'+MOPRSuffix);
                if NxIsEmptyOID(astorecard_id) and not(NxIsBlank(MOPRSuffix))then begin
                  mStoreCard := AOS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
                  mStoreCard.New;
                  mStoreCard.Prefill;
                  mStoreCard.SetFieldValueAsString('Code',mBusOrder.GetFieldValueAsString('Code')+'-'+MOPRSuffix);
                  mStoreCard.SetFieldValueAsString('name', MOPRName+' '+mBusOrder.GetFieldValueAsString('Code'));
                  mStoreCard.SetFieldValueAsString('VatRate_ID', '0'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].value_added_tax_percent')+'00X0000');
                  mStorecard.SetFieldValueAsString('StoreCardCategory_id',MOPRCategory);
                  mStoreCard.Save;
                  astorecard_id:=mStoreCard.OID;
                  mstorecard.free;

                end;
                mstorecard_id:=AStoreCard_ID;


            end;
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes', mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
        if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes2', mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
        if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes3', mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
        if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes4', mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));

         //konec noveho dohledavani
         if not(NxIsEmptyOID(mStoreCard_ID)) then begin
          mRORow.SetFieldValueAsInteger('RowType',3);
          mRORow.SetFieldValueAsString('Store_ID',scrGetStore_ID(aOS,'Code',Trim(NxLeft(mXMLHead.getElementAsString('document_number'),2))));
          mrorow.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
           end;
          if NxIsEmptyOID(mStoreCard_ID) then begin
          mRORow.SetFieldValueAsInteger('RowType',2);
          mrorow.SetFieldValueAsString('Text',MOPRName);
          if NxIsBlank(MOPRName) then mrorow.SetFieldValueAsString('Text',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].short_description'));
          // generování emailu
             { if countMOPr(aos,mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'))=0 then begin
                 mDivisionBO:=aOS.CreateObject('O1X54EUXPZCL35CH000ILPWJF4');
                 mDivisionBO.Load(mBusOrder.GetFieldValueAsString('Division_ID'),nil);
                 mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');
                  mMOPREmail:=scrEmailMOPR(aOS);
                SendInternalMail(aOS, mTo,'',mMOPREmail,
                         'Zakázka '+mBusOrder.GetFieldValueAsString('Code')+ ' Nesp.přísl'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'),
                         'Zakázka obsahuje příslušenství nebo slevu, která není specifikována v číselníku "Příslušenství - sklad".',
                         'Přílohy',mROHead.GetFieldValueAsString('Firm_ID'),mBusOrder.GetFieldValueAsString('Division_ID'),mBusOrder.OID);
              end;    }
          // konec generování emailu
          end;
          mRORow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_quantity.value'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_piece')));
          mRORow.SetFieldValueAsString('Qunit',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_quantity.unit'));
          //mRORow.setFieldVAlueasfloat('UnitPrice',NxRoundByValue(NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_price')),1,1));
          if mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
            for z:=0 to mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
              mPrice:= mPrice+NxRoundByValue(
              NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+IntToStr(z)+'].item_piece'))*
              NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+IntToStr(z)+'].item_quantity.value'))*
              NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+IntToStr(z)+'].item_price')),1,1)
            end;
          end;
          if mPrice>0 then begin
            mPrice:=mprice+(NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_quantity.value'))*mRORow.GetFieldVAlueasfloat('UnitPrice'));
            //mRORow.setFieldVAlueasfloat('UnitPrice',mprice);
            mRORow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_piece')));


          end;


           mFile := TStringList.Create();
            mMemory:= TMemoryStream.Create;
            mMemory.LoadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.A60_U');
            mBytes:=mMemory.GetBytes;
            mFile.Text := TEncoding.UTF8.GetString(mBytes);
            mParams := ParseData(mFile);
          for i := 1 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
             mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
             if mParRow.ParamByName('Position2').AsString=mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number') then begin
               mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+IntToStr(i),3));
               //NxScriptingLog.WriteEvent(logInfo, 'Index '+IntToStr(i)+' Pozice'+mParRow.ParamByName('Position2').AsString+' ItemNumberInternal:'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number'));
             end;
           end;


          mRORow.SetFieldValueAsString('Division_id', mBusOrder.GetFieldValueAsString('Division_ID'));
          mRORow.SetFieldValueAsString('BusOrder_id',mBusOrder_id);
          //mRORow.SetFieldValueAsString('VatRate',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].value_added_tax_percent'));
          mRORow.SetFieldValueAsString('VatRate_ID','0'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].value_added_tax_percent')+'00X0000');
          mRORow.SetFieldValueAsString('U_Position',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number'));
          //mRORow.SetFieldValueAsString('U_Sort',NxRight('00'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number_internal'),3));
          mRORow.SetFieldValueAsString('X_kod_MOPR',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
          mRORow.SetFieldValueAsString('U_Poznamka',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].short_description'));
          mRORow.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
          //if not(nxisblank((mParRow.ParamByName('Colour').AsString))) then mRORow.SetFieldValueAsString('U_Poznamka',(mParRow.ParamByName('Colour').AsString));
        end;
      end;
      for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].referred_item')-1 do begin
         if not(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal')='INFO') then begin
          mRORow:=mRows.AddNewObject;
          mStoreCard_ID:='';
          mPrice:=0;
        //mReceivedOrderRowBO.SetFieldValueAsString('Store_ID','1000000101');
          //Nove dohledavani
            AStoreCard_ID:= scrgetStorecardnewMOPR_ID(aOS,mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
            if not(NxIsEmptyOID(AStoreCard_ID)) then mstorecard_ID:=AStoreCard_ID;
            if NxIsEmptyOID(astorecard_id) then begin
                MOPRSuffix:=scrgetStorecardnewMOPRsuffix_ID(AOS,mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
                MOPRSuffix:=(NxSearchReplace(MOPRSuffix,'"','',[srAll]));
                MOPRIndex:= scrgetStorecardnewMOPRIndex_ID(AOS,mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
                MOPRName:= scrgetStorecardnewMOPRName_ID(AOS,mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
                MOPRName:=(NxSearchReplace(MOPRName,'"','',[srAll]));
                MOPRCategory:=scrgetStorecardnewMOPRCategory_ID(AOS,mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
                AStoreCard_id:=scrGetStoreCard_ID(AOS,'Code',mBusOrder.GetFieldValueAsString('Code')+'-'+MOPRSuffix);
                if NxIsEmptyOID(astorecard_id) and not(NxIsBlank(MOPRSuffix))then begin
                  mStoreCard := AOS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
                  mStoreCard.New;
                  mStoreCard.Prefill;
                  mStoreCard.SetFieldValueAsString('Code',mBusOrder.GetFieldValueAsString('Code')+'-'+MOPRSuffix);
                  mStoreCard.SetFieldValueAsString('name', MOPRName+' '+mBusOrder.GetFieldValueAsString('Code'));
                  mStoreCard.SetFieldValueAsString('VatRate_ID', '0'+mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].value_added_tax_percent')+'00X0000');
                  mStorecard.SetFieldValueAsString('StoreCardCategory_id',MOPRCategory);
                  mStoreCard.Save;
                  astorecard_id:=mStoreCard.OID;
                  mstorecard.free;

                end;
                mstorecard_id:=AStoreCard_ID;


            end;
         //konec noveho dohledavani

        if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes', mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
        if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes2', mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
        if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes3', mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
        if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes4', mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
          if not(NxIsEmptyOID(mStoreCard_ID)) then begin
          mRORow.SetFieldValueAsInteger('RowType',3);
          mRORow.SetFieldValueAsString('Store_ID',scrGetStore_ID(aOS,'Code',Trim(NxLeft(mXMLHead.getElementAsString('document_number'),2))));
          mrorow.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
          end;
          if NxIsEmptyOID(mStoreCard_ID) then begin
          mRORow.SetFieldValueAsInteger('RowType',2);
          mrorow.SetFieldValueAsString('Text',MOPRName);
          if NxIsBlank(MOPRName) then mrorow.SetFieldValueAsString('Text',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].short_description'));
          // generování emailu
            {  if countMOPr(aos,mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'))=0 then begin
                 mDivisionBO:=aOS.CreateObject('O1X54EUXPZCL35CH000ILPWJF4');
                 mDivisionBO.Load(mBusOrder.GetFieldValueAsString('Division_ID'),nil);
                 mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');
                  mMOPREmail:=scrEmailMOPR(aOS);
                SendInternalMail(aOS, mTo,'',mMOPREmail,
                         'Zakázka '+mBusOrder.GetFieldValueAsString('Code')+ ' Nesp.přísl'+mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'),
                         'Zakázka obsahuje příslušenství nebo slevu, která není specifikována v číselníku "Příslušenství - sklad".',
                         'Přílohy',mROHead.GetFieldValueAsString('Firm_ID'),mBusOrder.GetFieldValueAsString('Division_ID'),mBusOrder.OID);
              end;   }
          // konec generování emailu
          end;
          //NxShowSimpleMessage(MOPRName,nil);
          mRORow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_quantity.value'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_piece')));
          mRORow.SetFieldValueAsString('Qunit',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_quantity.unit'));
          //mRORow.setFieldVAlueasfloat('UnitPrice',NxRoundByValue(NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_price')),1,1));
          if mXMLHead.getElementsCountInArray('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
            for z:=0 to mXMLHead.getElementsCountInArray('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
              mPrice:= mPrice+NxRoundByValue(
              NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+IntToStr(z)+'].item_piece'))*
              NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+IntToStr(z)+'].item_quantity.value'))*
              NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+IntToStr(z)+'].item_price')),1,1)
            end;
          end;
          if mPrice>0 then begin
            mPrice:=mprice+(NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_quantity.value'))*mRORow.GetFieldVAlueasfloat('UnitPrice'));
            //mRORow.setFieldVAlueasfloat('UnitPrice',mprice);
            mRORow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_piece')));


          end;

           mFile := TStringList.Create();
            mMemory:= TMemoryStream.Create;
            mMemory.LoadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.A60_U');
            mBytes:=mMemory.GetBytes;
            mFile.Text := TEncoding.UTF8.GetString(mBytes);
            mParams := ParseData(mFile);
          for i := 1 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
             mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
             if mParRow.ParamByName('Position2').AsString=mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number') then begin
               mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+IntToStr(i),3));
               //NxScriptingLog.WriteEvent(logInfo, 'Index '+IntToStr(i)+' Pozice'+mParRow.ParamByName('Position2').AsString+' ItemNumberInternal:'+mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'));
             end;
           end;



          mRORow.SetFieldValueAsString('Division_id', mBusOrder.GetFieldValueAsString('Division_ID'));
          mRORow.SetFieldValueAsString('BusOrder_id',mBusOrder_id);
          //mRORow.SetFieldValueAsString('VatRate',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].value_added_tax_percent'));
          mRORow.SetFieldValueAsString('VatRate_ID','0'+mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].value_added_tax_percent')+'00X0000');
          mRORow.SetFieldValueAsString('U_Position',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'));
          //mRORow.SetFieldValueAsString('U_Sort',NxRight('00'+mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number_internal'),3));
          mRORow.SetFieldValueAsString('U_Poznamka',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].short_description'));
          mRORow.SetFieldValueAsString('X_kod_MOPR',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
          mRORow.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
         end;
      end;
    // slevy
      {for j:=0 to mXMLHead.getElementsCountInArray('list_of_balances.customer_discount_item')-1 do begin
        mRORow:=mRows.AddNewObject;
        mRORow.SetFieldValueAsInteger('RowType',1);
        mRORow.SetFieldValueAsString('Text',mXMLHead.getElementAsString('list_of_balances.customer_discount_item['+IntToStr(j)+'].item_text.content_as_string'));
        mRoRow.SetFieldValueAsFloat('TotalPrice',NxIBStrToFloat(mXMLHead.getElementAsString('list_of_balances.customer_discount_item['+IntToStr(j)+'].addition_amount')));
        mRORow.SetFieldValueAsString('VatRate',mXMLHead.getElementAsString('list_of_balances.VAT_item.value_added_tax_percent'));
        mRORow.SetFieldValueAsString('VatRate_ID','0'+mXMLHead.getElementAsString('list_of_balances.VAT_item.value_added_tax_percent')+'00X0000');
        mRORow.SetFieldValueAsString('Division_id', mBusOrder.GetFieldValueAsString('Division_ID'));
        mRORow.SetFieldValueAsString('BusOrder_id',mBusOrder_id);
        mRORow.SetFieldValueAsString('X_kod_MOPR',mXMLHead.getElementAsString('list_of_balances.customer_discount_item['+IntToStr(j)+'].short_description'));
        mRORow.SetFieldValueAsString('U_Sort',inttostr(900+j));
      end;
      for j:=0 to mXMLHead.getElementsCountInArray('list_of_balances.addition_reduction_item')-1 do begin
        mRORow:=mRows.AddNewObject;
        mRORow.SetFieldValueAsInteger('RowType',1);
        mRORow.SetFieldValueAsString('Text',mXMLHead.getElementAsString('list_of_balances.addition_reduction_item['+IntToStr(j)+'].item_text.content_as_string'));
        mRoRow.SetFieldValueAsFloat('TotalPrice',NxIBStrToFloat(mXMLHead.getElementAsString('list_of_balances.addition_reduction_item['+IntToStr(j)+'].addition_amount')));
        mRORow.SetFieldValueAsString('VatRate',mXMLHead.getElementAsString('list_of_balances.VAT_item.value_added_tax_percent'));
        mRORow.SetFieldValueAsString('VatRate_ID','0'+mXMLHead.getElementAsString('list_of_balances.VAT_item.value_added_tax_percent')+'00X0000');
        mRORow.SetFieldValueAsString('Division_id', mBusOrder.GetFieldValueAsString('Division_ID'));
        mRORow.SetFieldValueAsString('BusOrder_id',mBusOrder_id);
        mRORow.SetFieldValueAsString('X_kod_MOPR',mXMLHead.getElementAsString('list_of_balances.addition_reduction_item['+IntToStr(j)+'].short_description'));
        mRORow.SetFieldValueAsString('U_Sort',inttostr(920+j));
      end;
      for j:=0 to mXMLHead.getElementsCountInArray('list_of_balances.delivery_kind_item')-1 do begin
        mRORow:=mRows.AddNewObject;
        mRORow.SetFieldValueAsInteger('RowType',1);
        mRORow.SetFieldValueAsString('Text',mXMLHead.getElementAsString('list_of_balances.delivery_kind_item['+IntToStr(j)+'].item_text.content_as_string'));
        mRoRow.SetFieldValueAsFloat('TotalPrice',NxIBStrToFloat(mXMLHead.getElementAsString('list_of_balances.delivery_kind_item['+IntToStr(j)+'].addition_amount')));
        mRORow.SetFieldValueAsString('VatRate',mXMLHead.getElementAsString('list_of_balances.VAT_item.value_added_tax_percent'));
        mRORow.SetFieldValueAsString('VatRate_ID','0'+mXMLHead.getElementAsString('list_of_balances.VAT_item.value_added_tax_percent')+'00X0000');
        mRORow.SetFieldValueAsString('Division_id', mBusOrder.GetFieldValueAsString('Division_ID'));
        mRORow.SetFieldValueAsString('BusOrder_id',mBusOrder_id);
        mRORow.SetFieldValueAsString('X_kod_MOPR',mXMLHead.getElementAsString('list_of_balances.delivery_kind_item['+IntToStr(j)+'].short_description'));
        mRORow.SetFieldValueAsString('U_Sort',inttostr(940+j));
      end;   }
      //NxShowSimpleMessage('jdeme hledat',msite);
      //NxShowSimpleMessage(IntToStr((mXMLHead.getElementsCountInArray('list_of_balances.customer_discount_item')+mXMLHead.getElementsCountInArray('list_of_balances.addition_reduction_item')+mXMLHead.getElementsCountInArray('list_of_balances.delivery_kind_item'))),msite);
       if  (mXMLHead.getElementsCountInArray('list_of_balances.customer_discount_item')+mXMLHead.getElementsCountInArray('list_of_balances.addition_reduction_item')+mXMLHead.getElementsCountInArray('list_of_balances.delivery_kind_item'))>0 then begin
         SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(AOS),Trim(mXMLHead.getElementAsString('document_number'))+ ' nepovolený typ slevy ', 'Zakázka obsahuje nepovolený typ slevy.', '', 1);
         if NxIsBlank(aDirectory) then aDirectory:=cRootPath02+'klaes\vyroba\exporty\klaes_7\';
         MoveFiles(aDirectory,mXMLHead.getElementAsString('document_number'));
         exit;

       end;
       if  mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date')<date+11 then begin
         SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(AOS),Trim(mXMLHead.getElementAsString('document_number'))+ ' neplatné datum výroby ', 'Zakázka obsahuje neplatné datum výroby.', '', 1);
         if NxIsBlank(aDirectory) then aDirectory:=cRootPath02+'klaes\vyroba\exporty\klaes_7\';
         MoveFiles(aDirectory,mXMLHead.getElementAsString('document_number'));
         exit;

       end;
    // konec slev
    //mROHead.SetFieldValueAsString('Description','smlouva obchod '+ FloatToStr(NxIBStrToFloat(mXMLHead.getElementAsString('list_of_balances.amount_for_payment.final_amount'))) + ' Kč');
    mROHead.SetFieldValueAsString('Description', 'Smlouva obchod');
    //dohledání cen z fakturačního reportu
     if  (mBusOrder.GetFieldValueAsString('X_stav')='3100000101') then begin
        mXMLHead2:=TNxScriptingXMLWrapper.Create;
        mXMLHead2.loadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\Export fakturačních dat_Smlouva_'+mBusOrder.GetFieldValueAsString('Code')+'.xml');
        NxScriptingLog.WriteEvent(logInfo, 'načetl jsem soubor');
         for i:=0 to mXMLHead2.getElementsCountInArray('document_items')-1 do begin
            for j:=0 to mXMLHead2.getElementsCountInArray('document_items[0].item_list.construction_item')-1 do begin
               for mRI:=0 to mrows.CountOfNotDeleted-1 do begin  //BOMANotice - tady je to jedno, je to nový doklad
                 if mrows.BusinessObject[mRI].GetFieldValueAsString('U_Position')=mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_number') then begin
                   if  ElementExists(mXMLHead2, 'document_items[0].item_list.construction_item['+inttostr(j)+'].printing_prices.item_unit_price') then begin
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].quantity_multiplied_by_piece.value')));
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('U_sellprice', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].printing_prices.item_unit_price')));
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('UnitPrice',mrows.BusinessObject[mRI].GetFieldValueAsFloat('U_sellprice'));
                   end;
                 end;
               end;
            end;
            for j:=0 to mXMLHead2.getElementsCountInArray('document_items[0].item_list.article_item')-1 do begin
              for mRI:=0 to mrows.CountOfNotDeleted-1 do begin
                 if mrows.BusinessObject[mRI].GetFieldValueAsString('U_Position')=mXMLHead2.getElementAsString('document_items[0].item_list.article_item['+inttostr(j)+'].item_number') then begin
                   if  ElementExists(mXMLHead2, 'document_items[0].item_list.article_item['+inttostr(j)+'].printing_prices.item_total_price') then begin
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.article_item['+inttostr(j)+'].quantity_multiplied_by_piece.value')));
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('U_sellprice', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.article_item['+inttostr(j)+'].printing_prices.item_total_price')));
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('UnitPrice',0);
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('TotalPrice',mrows.BusinessObject[mRI].GetFieldValueAsFloat('U_sellprice'));
                   end;
                 end;
               end;

            end;
            for j:=0 to mXMLHead2.getElementsCountInArray('document_items[0].item_list.referred_item')-1 do begin
              for mRI:=0 to mrows.CountOfNotDeleted-1 do begin
                 if mrows.BusinessObject[mRI].GetFieldValueAsString('U_Position')=mXMLHead2.getElementAsString('document_items[0].item_list.referred_item['+inttostr(j)+'].item_number') then begin
                  if ElementExists(mXMLHead2, 'document_items[0].item_list.referred_item['+inttostr(j)+'].printing_prices.item_total_price') then begin
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.referred_item['+inttostr(j)+'].quantity_multiplied_by_piece.value')));
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('U_sellprice', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.referred_item['+inttostr(j)+'].printing_prices.item_total_price')));
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('UnitPrice',0);
                    mrows.BusinessObject[mRI].SetFieldValueAsFloat('TotalPrice',mrows.BusinessObject[mRI].GetFieldValueAsFloat('U_sellprice'));
                   end;
                  end;
               end;

            end;
         end;
        mXMLHead2.free;
        DeleteFile(aDirectory+'\'+'Export fakturačních dat_Smlouva_'+mBusOrder.GetFieldValueAsString('Code')+'.xml');
       end;
    // konec dohledávání cen z fakturačního reportu
    mROHead.Save;
    mROOID:= mROHead.OID;
    //mO := TNxHeaderBusinessObject(mROHead);
    if mROHead.Validated then SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(aOS) ,mXMLHead.getElementAsString('document_number')+ ' zpracována do Abry', 'Zakázka byla zpracována do Abry', '', 1);
    mROHead.Free;
    //řazení

     if not(NxIsEmptyOID(mROOID)) then begin
        mROHead:=AOS.CreateObject(Class_ReceivedOrder);
        mrohead.Load(mROOID,nil);
       ss := TStringList.Create;
       ss2 := TStringList.Create;
       for mRaz:=0 to mROHead.GetLoadedCollectionMonikerForFieldCode(mROHead.GetFieldCode('Rows')).count-1 do begin
          mRORow:= mROHead.GetLoadedCollectionMonikerForFieldCode(mROHead.GetFieldCode('Rows')).BusinessObject[mRaz];
          mPOSIndex := mRORow.GetFieldValueAsInteger('POSIndex');
          mSCName := mRORow.GetFieldValueAsString('U_Sort');
          ss.Values[mSCName + mRORow.OID] := mRORow.OID + IntToStr(mPOSIndex);
        end;
        ss.Sort;
        for mRaz:=0 to ss.Count-1 do begin
          s := Copy(ss.ValueFromIndex(mRaz), 1, 10);
          ss2.Values[s] := IntToStr(mRaz+1);
        end;
        for mRaz:=0 to mROHead.GetLoadedCollectionMonikerForFieldCode(mROHead.GetFieldCode('Rows')).count-1 do begin
          mRORow:= mROHead.GetLoadedCollectionMonikerForFieldCode(mROHead.GetFieldCode('Rows')).BusinessObject[mRaz];
          mRORow.SetFieldValueAsInteger('Posindex',StrToInt(ss2.Values[mRORow.OID]));
        end;
        mROHead.save;
        mROHead.Free;



      end;
    //konec řazení
   end;
   // zakládání montážní aktivity

      mActivity_id:='';
      aPromennaRada:='';
      for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].article_item')-1 do begin
         aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));

         if aPromennaRada='' then aPromennaRada:=NxSearchReplace(scrGetMOPR_Rada(AOS,'ID',aPromenna_ID),'"','',[srAll]);
         if aPromennaRada='D' then aPromennaRada:='';

      end;
      if aPromennaRada='' then begin
        for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].referred_item')-1 do begin
         //aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
         aPromenna_ID:=scrGetMOPR2_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
         if aPromennaRada='' then aPromennaRada:=NxSearchReplace(scrGetMOPR_Rada(AOS,'ID',aPromenna_ID),'"','',[srAll]);
         if aPromennaRada='D' then aPromennaRada:='';

      end;

      end;
      mActivity_id:=scrGetActivity_ID(AOS,'1000000101','1000000101','1000000101',mBusOrder_id);
      if {NxIsBlank(aPromennaRada) and} not(NxIsEmptyOID(mActivity_ID)) then begin
       mHead := AOS.CreateObject('AVV1JYV5AVNOZHQCK0D4CJFUCS');
       mhead.Load(mActivity_ID,nil);
       mActivity_id:='';
       mhead.Delete;
       //exit;

      end;
      if ({(mHodnoty.count>0) and not(NxIsBlank(aPromennaRada))) or not(NxIsEmptyOID(mActivity_ID))} true) then begin


      if NxIsEmptyOID(mActivity_ID) and not(nxisblank(aPromennaRada)) then begin
      mHead := AOS.CreateObject('AVV1JYV5AVNOZHQCK0D4CJFUCS');
      mHead.New;
      mHead.Prefill;

      if aPromennaRada='M' then begin
         mHead.SetFieldValueAsString('Description','Plán montáže pro zakázku '+ trim(mBO_Code));
         mHead.SetFieldValueAsString('ActivityArea_ID','1000000101');
         mHead.SetFieldValueAsString('ActivityType_ID','1000000101');
         mHead.SetFieldValueAsString('ActQueue_id','1000000101');
      end;
      if aPromennaRada='D' then begin
         mHead.SetFieldValueAsString('Description','Plán dopravy pro zakázku '+ trim(mBO_Code));
         mHead.SetFieldValueAsString('ActivityArea_ID','1000000101');
         mHead.SetFieldValueAsString('ActivityType_ID','1000000101');
         mHead.SetFieldValueAsString('ActQueue_id','1800000101');
      end;
      if aPromennaRada='MS' then begin
         mHead.SetFieldValueAsString('Description','Plán montáže pro zakázku '+ trim(mBO_Code));
         mHead.SetFieldValueAsString('ActivityArea_ID','1000000101');
         mHead.SetFieldValueAsString('ActivityType_ID','1000000101');
         mHead.SetFieldValueAsString('ActQueue_id','1000000101');
      end;
      if aPromennaRada='PS' then begin
         mHead.SetFieldValueAsString('Description','Placený servis pro zakázku '+ trim(mBO_Code));
         mHead.SetFieldValueAsString('ActivityArea_ID','1000000101');
         mHead.SetFieldValueAsString('ActivityType_ID','1100000101');
         mHead.SetFieldValueAsString('ActQueue_id','1400000101');
      end;
      mHead.SetFieldValueAsString('SolverRole_id','1N00000101');
      mhead.SetFieldValueAsString('BusOrder_ID',mbusOrder_ID);
      mHead.SetFieldValueAsDateTime('SheduledStart$DATE', mbusorder.GetFieldValueAsDateTime('PlannedEndDate$date')+7);
      mHead.setFieldValueAsString('Division_ID',mbusorder.GetFieldValueAsString('Division_ID'));
      mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Firm_ID'));
      if not(NxIsEmptyOID(mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'))) then mHead.SetFieldValueAsString('FirmOffice_ID',mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'));

      if not(NxIsEmptyOID(mActivity_ID)) then begin
      mhead.Load(mActivity_ID,nil);
      //smazaní vazeb na MOPR
          mMOPRSelect:=format('SELECT A.ID FROM DefRollData A WHERE A.CLSID=''PQQWVZ0ZBST455PE3KQYYZRDCG'' AND A.X_Activity_ID=''%s''',[ mActivity_ID]);
          mMOPRList:=TStringList.Create;
          AOS.SQLSelect(mMOPRSelect,mMOPRList);
          for i:=0 to mMOPRList.count-1 do begin
            mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
            NxScriptingLog.WriteEvent(logInfo,'mazání 1382 '+mRelMOPR.DisplayName);
            mRelMOPR.Load(mMOPRList.Strings[i],nil);
            mRelMOPR.Delete;
          end;
      // konec smazání
      end;

      mHead.SetFieldValueAsString('Subject', mBO_Code+', '+mBusOrder.GetFieldValueAsString('Firm_ID.ResidenceAddress_id.City'));
      MHEAD.SetFieldValueAsBoolean('X_express',mBusOrder.GetFieldValueAsBoolean('X_express'));
      for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].article_item')-1 do begin
         if mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')=0 then begin
          aPromenna_id:='';
          //aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
          aPromenna_ID:=scrGetMOPR2_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
          NxScriptingLog.WriteEvent(logInfo, mhead.DisplayName+' promenna_ID : '+aPromenna_ID+' klaes'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
          if not(NxIsEmptyOID(aPromenna_ID)) then begin
               mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
               mRelMOPR.New;
               mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
               mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
               mRelMOPR.SetFieldValueAsString('Code', mHead.GetFieldValueAsString('BusOrder_ID.Code'));
               mRelMOPR.SetFieldValueAsString('Name', mHead.DisplayName);
               mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_quantity.value'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_piece')));
               mRelMOPR.SetFieldValueAsString('U_popis',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].short_description'));
               mRelMOPR.SetFieldValueAsString('U_Qunit',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_quantity.unit'));
               mRelMOPR.SetFieldValueAsString('U_position',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number'));
               mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
               if mRelMOPR.GetFieldValueAsBoolean('X_MOPR_ID.X_CopyFile') then begin
                  mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_Firm_ID'));
                  mhead.setfieldvalueasstring('FirmOffice_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_FirmOffice_ID'));

               end;

               if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) {and ((mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') or (mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='M'))} then mRelMOPR.Save;
               mRelMOPR.Free;
          end;
         end;
         if mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
          for mAL:=0 to  mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
          aPromenna_id:='';
          //aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
          aPromenna_ID:=scrGetMOPR2_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
          NxScriptingLog.WriteEvent(logInfo, mhead.DisplayName+' promenna_ID : '+aPromenna_ID+' klaes'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
          if not(NxIsEmptyOID(aPromenna_ID)) then begin
               mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
               mRelMOPR.New;
               mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
               mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
               mRelMOPR.SetFieldValueAsString('Code', mHead.GetFieldValueAsString('BusOrder_ID.Code'));
               mRelMOPR.SetFieldValueAsString('Name', mHead.DisplayName);
               mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.value'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_piece')));
               mRelMOPR.SetFieldValueAsString('U_popis',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].short_description'));
               mRelMOPR.SetFieldValueAsString('U_Qunit',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.unit'));
               mRelMOPR.SetFieldValueAsString('U_position',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number'));
               mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
               if mRelMOPR.GetFieldValueAsBoolean('X_MOPR_ID.X_CopyFile') then begin
                  mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_Firm_ID'));
                  mhead.setfieldvalueasstring('FirmOffice_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_FirmOffice_ID'));

               end;

               if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) {and ((mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') or (mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='M'))} then mRelMOPR.Save;
               mRelMOPR.Free;
           end;
          end;
         end;
       end;

       for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].referred_item')-1 do begin
        if mXMLHead.getElementsCountInArray('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
        for mAL:=0 to  mXMLHead.getElementsCountInArray('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
          aPromenna_id:='';
          //aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
          aPromenna_ID:=scrGetMOPR2_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
          if not(NxIsEmptyOID(aPromenna_ID)) then begin
               mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
               mRelMOPR.New;
               mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
               mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
               mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.value'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_piece')));
               mRelMOPR.SetFieldValueAsString('U_popis',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].short_description'));
               mRelMOPR.SetFieldValueAsString('U_Qunit',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.unit'));
               mRelMOPR.SetFieldValueAsString('U_position',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'));
               mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
               if mRelMOPR.GetFieldValueAsBoolean('X_MOPR_ID.X_CopyFile') then begin
                  mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_Firm_ID'));
                  mhead.setfieldvalueasstring('FirmOffice_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_FirmOffice_ID'));

               end;

               if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) and not(mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') then mRelMOPR.Save;
               mRelMOPR.Free;
          end;
         end;
       end;
       if mXMLHead.getElementsCountInArray('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item')=0 then begin
          aPromenna_id:='';
          //aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
          aPromenna_ID:=scrGetMOPR2_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
          if not(NxIsEmptyOID(aPromenna_ID)) then begin
               mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
               mRelMOPR.New;
               mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
               mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
               mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_quantity.value'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_piece')));
               mRelMOPR.SetFieldValueAsString('U_popis',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].short_description'));
               mRelMOPR.SetFieldValueAsString('U_Qunit',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_quantity.unit'));
               mRelMOPR.SetFieldValueAsString('U_position',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'));
               mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
               if mRelMOPR.GetFieldValueAsBoolean('X_MOPR_ID.X_CopyFile') then begin
                  mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_Firm_ID'));
                  mhead.setfieldvalueasstring('FirmOffice_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_FirmOffice_ID'));

               end;

               if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) and not(mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') then mRelMOPR.Save;
               mRelMOPR.Free;
          end;

        end;
       end;
     //konec záložky příslušenství
          mHead.Save;
    end;
   end;

   // konec montážní aktivity
   // zakládání dopravní aktivity

      mActivity_id:='';
      aPromennaRada:='';
      for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].article_item')-1 do begin
         //aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
         aPromenna_ID:=scrGetMOPR2_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
         if aPromennaRada='' then aPromennaRada:=NxSearchReplace(scrGetMOPR_Rada(AOS,'ID',aPromenna_ID),'"','',[srAll]);
         if not(aPromennaRada='D') then aPromennaRada:='';

      end;
      if aPromennaRada='' then begin
        for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].referred_item')-1 do begin
         //aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
         aPromenna_ID:=scrGetMOPR2_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
         if aPromennaRada='' then aPromennaRada:=NxSearchReplace(scrGetMOPR_Rada(AOS,'ID',aPromenna_ID),'"','',[srAll]);
         if not(aPromennaRada='D') then aPromennaRada:='';

      end;

      end;

      mActivity_id:=scrGetActivity_ID(AOS,'1000000101','1000000101','1800000101',mBusOrder_id);
      if {NxIsBlank(aPromennaRada) and}  not(NxIsEmptyOID(mActivity_ID)) then begin
       mHead := AOS.CreateObject('AVV1JYV5AVNOZHQCK0D4CJFUCS');
       mhead.Load(mActivity_ID,nil);
       mMOPRSelect:=format('SELECT A.ID FROM DefRollData A WHERE A.CLSID=''PQQWVZ0ZBST455PE3KQYYZRDCG'' AND A.X_Activity_ID=''%s''',[ mActivity_ID]);
          mMOPRList:=TStringList.Create;
          AOS.SQLSelect(mMOPRSelect,mMOPRList);
          for i:=0 to mMOPRList.count-1 do begin
            mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
            NxScriptingLog.WriteEvent(logInfo,'mazání 1566 '+mRelMOPR.DisplayName);
            mRelMOPR.Load(mMOPRList.Strings[i],nil);
            mRelMOPR.Delete;
          end;
       mActivity_id:='';
       mhead.Delete;
       //exit;

      end;
      if ({(mHodnoty.count>0) and} not(NxIsBlank(aPromennaRada))) or not(NxIsEmptyOID(mActivity_ID)) then begin


      if NxIsEmptyOID(mActivity_ID) then begin
      mHead := AOS.CreateObject('AVV1JYV5AVNOZHQCK0D4CJFUCS');
      mHead.New;
      mHead.Prefill;

       if aPromennaRada='D' then begin
         mHead.SetFieldValueAsString('Description','Plán dopravy pro zakázku '+ trim(mBO_Code));
         mHead.SetFieldValueAsString('ActivityArea_ID','1000000101');
         mHead.SetFieldValueAsString('ActivityType_ID','1000000101');
         mHead.SetFieldValueAsString('ActQueue_id','1800000101');
      end;
      //NxShowSimpleMessage(aPromennaRada,nil);
      mHead.SetFieldValueAsString('SolverRole_id','1310000101');
      mhead.SetFieldValueAsString('BusOrder_ID',mbusOrder_ID);
      mHead.SetFieldValueAsDateTime('SheduledStart$DATE', mbusorder.GetFieldValueAsDateTime('PlannedEndDate$date')+7);
      if not(NxIsBlank(mXMLHead.getElementAsString('installationdate.starting_date'))) then begin
        if iicompiledate(mXMLHead.getElementAsString('installationdate.starting_date'))>0 then mHead.SetFieldValueAsDateTime('SheduledStart$DATE',iicompiledate(mXMLHead.getElementAsString('installationdate.starting_date')));
      end;
      mHead.setFieldValueAsString('Division_ID',mbusorder.GetFieldValueAsString('Division_ID'));
      mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Firm_ID'));
      if not(NxIsEmptyOID(mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'))) then mHead.SetFieldValueAsString('FirmOffice_ID',mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'));

      if not(NxIsEmptyOID(mActivity_ID)) then begin
      mhead.Load(mActivity_ID,nil);
      //smazaní vazeb na MOPR
          mMOPRSelect:=format('SELECT A.ID FROM DefRollData A WHERE A.CLSID=''PQQWVZ0ZBST455PE3KQYYZRDCG'' AND A.X_Activity_ID=''%s''',[ mActivity_ID]);
          mMOPRList:=TStringList.Create;
          AOS.SQLSelect(mMOPRSelect,mMOPRList);
          for i:=0 to mMOPRList.count-1 do begin
            mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
            NxScriptingLog.WriteEvent(logInfo,'mazání 1566 '+mRelMOPR.DisplayName);
            mRelMOPR.Load(mMOPRList.Strings[i],nil);
            mRelMOPR.Delete;
          end;
      // konec smazání
      end;

      mHead.SetFieldValueAsString('Subject', mBO_Code+', '+mBusOrder.GetFieldValueAsString('Firm_ID.ResidenceAddress_id.City'));
      MHEAD.SetFieldValueAsBoolean('X_express',mBusOrder.GetFieldValueAsBoolean('X_express'));
      mHead.SetFieldValueAsString('Subject', mBO_Code+', '+mHead.GetFieldValueAsString('FirmOffice_ID.Address_id.Street')+', '+mHead.GetFieldValueAsString('FirmOffice_ID.Address_id.City'));
      mHead.Save;
      for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].article_item')-1 do begin
         if mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')=0 then begin
          aPromenna_id:='';
          //aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
          aPromenna_ID:=scrGetMOPR2_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
          NxScriptingLog.WriteEvent(logInfo,'radek 1580'+ mhead.DisplayName+' promenna_ID : '+aPromenna_ID+' klaes'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
          if not(NxIsEmptyOID(aPromenna_ID)) then begin
               mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
               mRelMOPR.New;
               mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
               mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
               mRelMOPR.SetFieldValueAsString('Code', mHead.GetFieldValueAsString('BusOrder_ID.Code'));
               mRelMOPR.SetFieldValueAsString('Name', mHead.DisplayName);
               mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_quantity.value'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_piece')));
               mRelMOPR.SetFieldValueAsString('U_popis',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].short_description'));
               mRelMOPR.SetFieldValueAsString('U_Qunit',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_quantity.unit'));
               mRelMOPR.SetFieldValueAsString('U_position',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number'));
               mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
               if mRelMOPR.GetFieldValueAsBoolean('X_MOPR_ID.X_CopyFile') then begin
                  mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_Firm_ID'));
                  mhead.setfieldvalueasstring('FirmOffice_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_FirmOffice_ID'));

               end;

               if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) {and ((mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') or (mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='M'))} then mRelMOPR.Save;
               mRelMOPR.Free;
          end;
         end;
         if mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
          for mAL:=0 to  mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
          aPromenna_id:='';
          //aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
          aPromenna_ID:=scrGetMOPR2_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
          NxScriptingLog.WriteEvent(logInfo,'radek1607'+ mhead.DisplayName+' promenna_ID : '+aPromenna_ID+' klaes'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
          if not(NxIsEmptyOID(aPromenna_ID)) then begin
               mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
               mRelMOPR.New;
               mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
               mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
               mRelMOPR.SetFieldValueAsString('Code', mHead.GetFieldValueAsString('BusOrder_ID.Code'));
               mRelMOPR.SetFieldValueAsString('Name', mHead.DisplayName);
               mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.value'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_piece')));
               mRelMOPR.SetFieldValueAsString('U_popis',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].short_description'));
               mRelMOPR.SetFieldValueAsString('U_Qunit',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.unit'));
               mRelMOPR.SetFieldValueAsString('U_position',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number'));
               mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
               if mRelMOPR.GetFieldValueAsBoolean('X_MOPR_ID.X_CopyFile') then begin
                  mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_Firm_ID'));
                  mhead.setfieldvalueasstring('FirmOffice_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_FirmOffice_ID'));

               end;

               if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) {and ((mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') or (mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='M'))} then mRelMOPR.Save;
               mRelMOPR.Free;
           end;
          end;
         end;
       end;
       for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].referred_item')-1 do begin
        if mXMLHead.getElementsCountInArray('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
        for mAL:=0 to  mXMLHead.getElementsCountInArray('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
          aPromenna_id:='';
          //aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
          aPromenna_ID:=scrGetMOPR2_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
          if not(NxIsEmptyOID(aPromenna_ID)) then begin
               mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
               mRelMOPR.New;
               mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
               mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
               mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.value'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_piece')));
               mRelMOPR.SetFieldValueAsString('U_popis',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].short_description'));
               mRelMOPR.SetFieldValueAsString('U_Qunit',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.unit'));
               mRelMOPR.SetFieldValueAsString('U_position',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'));
               mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
               if mRelMOPR.GetFieldValueAsBoolean('X_MOPR_ID.X_CopyFile') then begin
                  mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_Firm_ID'));
                  mhead.setfieldvalueasstring('FirmOffice_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_FirmOffice_ID'));

               end;

               if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) and not(mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') then mRelMOPR.Save;
               mRelMOPR.Free;
          end;
         end;
       end;
       if mXMLHead.getElementsCountInArray('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item')=0 then begin
          aPromenna_id:='';
          //aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
          aPromenna_ID:=scrGetMOPR2_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
          if not(NxIsEmptyOID(aPromenna_ID)) then begin
               mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
               mRelMOPR.New;
               mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
               mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
               mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_quantity.value'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_piece')));
               mRelMOPR.SetFieldValueAsString('U_popis',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].short_description'));
               mRelMOPR.SetFieldValueAsString('U_Qunit',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_quantity.unit'));
               mRelMOPR.SetFieldValueAsString('U_position',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'));
               mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
               if mRelMOPR.GetFieldValueAsBoolean('X_MOPR_ID.X_CopyFile') then begin
                  mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_Firm_ID'));
                  mhead.setfieldvalueasstring('FirmOffice_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_FirmOffice_ID'));

               end;

               if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) and not(mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') then mRelMOPR.Save;
               mRelMOPR.Free;
          end;

        end;
       end;
     //konec záložky příslušenství

    end;
   end;

   // konec dopravní aktivity

    if (NxIBStrToFloat(mXMLHead.getElementAsString('list_of_balances.amount_for_payment.final_amount'))=0) then begin
          SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(aOS) ,mXMLHead.getElementAsString('document_number')+ ' Suma celkem po sleve =0 ', 'hodnota zakázky je nulová', '', 1);
          {DeleteFile(Directory +'\'+ FileName);
          DeleteFile(Directory+'\'+Copy(FileName,1,Length(Trim(fce(mHodnoty, 'Cislo dokladu'))))+'.POL');
          DeleteFile(Directory+'\'+Copy(FileName,1,Length(Trim(fce(mHodnoty, 'Cislo dokladu'))))+'.AUF');
          DeleteFile(Directory+'\'+Copy(FileName,1,Length(Trim(fce(mHodnoty, 'Cislo dokladu'))))+'.SMLOUVA-KLAES.RTF');
          DeleteFile(Directory+'\'+Copy(FileName,1,Length(Trim(fce(mHodnoty, 'Cislo dokladu'))))+'.KAP');
          DeleteFile(Directory+'\'+Copy(FileName,1,Length(Trim(fce(mHodnoty, 'Cislo dokladu'))))+'.PZN');
          DeleteFile(Directory+'\'+Copy(FileName,1,Length(Trim(fce(mHodnoty, 'Cislo dokladu'))))+'.Z60');}
       end;
     if NxIsBlank(aDirectory) then aDirectory:=cRootPath02+'klaes\vyroba\exporty\klaes_7\';
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJSKLO.G08_U') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJSKLO.G08_U',
     cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'-OBJSKLO.G08_U');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJSKLO.G08_U');
  end;
   if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.G61_U') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.G61_U',
     cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'.G61_U');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.G61_U');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJSKLO.RTF') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJSKLO.RTF',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'-OBJSKLO.RTF');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJSKLO.RTF');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJVYPLN.RTF') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJVYPLN.RTF',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'-OBJVYPLN.RTF');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJVYPLN.RTF');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES.pdf') then begin
     if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES.pdf')
       then DeleteFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES.pdf');
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES.pdf',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES.pdf');
     mAdresar:=Format('%s\%s\%s\%s', [cRootPath01+'vpo\A_zakazky', NxLeft(mXMLHead.getElementAsString('document_number'),2),'20'+NxRight(NxLeft(mXMLHead.getElementAsString('document_number'),4),2),NxLeft(mXMLHead.getElementAsString('document_number'),7)]);
     if not(DirectoryExists(mAdresar)) then NxCreateDir(mAdresar);
     if (mBusOrder.GetFieldValueAsString('X_Stav')='3100000101') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES.pdf',
        mAdresar+'\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES-OBCHOD.pdf');
     NxScriptingLog.WriteEvent(logInfo,'jdeme založit dokument '+mAdresar+'\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES-OBCHOD.pdf');
      CreateDocument(AOS, mBusOrder,mAdresar+'\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES-OBCHOD.pdf', 'Smlouva obchod');
     end;
     if (mBusOrder.GetFieldValueAsString('X_Stav')='2100000101') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES.pdf',
        mAdresar+'\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES-TPV.pdf');
      CreateDocument(AOS, mBusOrder,mAdresar+'\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES-TPV.pdf','Smlouva TPV');
     end;
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES.pdf');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-VYRLIST.RTF') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-VYRLIST.RTF',
     cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'-VYRLIST.RTF');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-VYRLIST.RTF');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-VYZTUHY.TXT') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-VYZTUHY.TXT',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'-VYZTUHY.TXT');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-VYZTUHY.TXT');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-ZASKLISTY.TXT') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-ZASKLISTY.TXT',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'-ZASKLISTY.TXT');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-ZASKLISTY.TXT');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJPURENIT.TXT') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJPURENIT.TXT',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'-OBJPURENIT.TXT');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJPURENIT.TXT');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.000_U') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.000_U',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'.000_U');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.000_U');
  end;
   if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.A60_U') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.A60_U',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'.A60_U');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.A60_U');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.B60_U') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.B60_U',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'.B60_U');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.B60_U');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.G60_U') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.G60_U',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'.G60_U');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.G60_U');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.K60_U') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.K60_U',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'.K60_U');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.K60_U');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.KAP_U') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.KAP_U',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'.KAP_U');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.KAP_U');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.Z60_U') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.Z60_U',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'.Z60_U');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.Z60_U');
  end;
  if FileExists(aDirectory+'\Export fakturačních dat_Smlouva_'+mXMLHead.getElementAsString('document_number')+'.xml') then begin
     NxCopyFile((aDirectory+'\Export fakturačních dat_Smlouva_'+mXMLHead.getElementAsString('document_number')+'.xml'),
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\Export fakturačních dat_Smlouva_'+mXMLHead.getElementAsString('document_number')+'.xml');
     DeleteFile(aDirectory+'\Export fakturačních dat_Smlouva_'+mXMLHead.getElementAsString('document_number')+'.xml');
  end;
  //finally
    {if (NxIsEmptyOID(mROOID)) or ((Trim(fce(mHodnoty, 'Pozadovany termin vyroby'))='')) then begin
    SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(OS) ,Trim(fce(mHodnoty, 'Cislo dokladu'))+ ' NEBYLA ZPRACOVANA ', mMailText, '', 1);
    NxCopyFile(Directory +'\'+ FileName, cRootPath02+'klaes\vyroba\exporty\plast_o\zpracovano\'+Filename);
    DeleteFile(Directory +'\'+ FileName);
    end;
    if not((NxIsEmptyOID(mROOID)) or ((Trim(fce(mHodnoty, 'Pozadovany termin vyroby'))=''))) then begin
    // SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(OS) ,Trim(fce(mHodnoty, 'Cislo dokladu'))+ ' zpracovana do abry', 'Právě byla zpracována zakázka do abry', '', 1);
     //NxCopyFile(Directory +'\'+ FileName, cRootPath02+'klaes\vyroba\exporty\plast_o\zpracovano\'+Filename);
    //DeleteFile(Directory +'\'+ FileName);
    end;  }
    mFirm.Free;



   end;
  end;
  NxScriptingLog.LeaveSection('XML',logInfo);
end;

begin
end.