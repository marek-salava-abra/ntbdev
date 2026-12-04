uses 'eu.vpo.xml.fce', 'eu.vpo.constants.const', 'eu.vpo.xml.doc', 'eu.vpo.xml.B60_u', 'eu.vpo.xml.Z60_u';

Procedure ImportFile2(aFileName:String;AOS:TNxCustomObjectSpace; mSite:TSiteForm; aDirectory:String);
var
 mXMLHead, mXMLHead2:TNxScriptingXMLWrapper;
 i,j,k,d, x,z, mInt, mRaz, mPOSIndex, mAL, c, mFAL, mRI, mIEL :integer;
 mBusOrder, mFirm, mFirmOffice, mDivisionBO, mROHead, mRORow, mStoreCard,mHead, mRelMOPR, mBusProject :TNxCustomBusinessObject;
 mBusOrder_ID, mFirm_ID, mFirmOffice_ID, mTo, mDivision_ID, mBO_Code, mROOID, mStoreCard_ID, aStorecard_ID, mBusProject_ID:String;
 mColl, mRows : TNxCustomBusinessMonikerCollection;
 MOPRName, MOPRsuffix, MOPRCategory, mRam:String;
 MOPRIndex:integer;
 mDescList,mMOPRList:TstringList;
 mPrice, mRecyPopl:Extended;
 mO: TNxHeaderBusinessObject;
 mORow: TNxRowBusinessObject;
 ss, ss2: TStringList;
 s,mScname:String;
 mActivity_id, aPromennaRada, aPromenna_ID, mMOPRSelect, mRecyPoplCard_ID:String;
 mMemory:TMemoryStream;
 mBytes:TBytes;
 mFile:TStringList;
 mParams, mParRow : TNxParameters;
 mBarva, mPostCode:String;
 mBarvaList, mRamList:TStringList;
 mTime1, mTime2:Extended;
 mMOPRCount:integer;
 mMOPREmail, mAdresar:string;
 mRowIndex:Integer;
 mMOPRFound:Boolean;
 mMOPRCode, mWorkCode:string;
 mDurationHours:Extended;
 mParapetyListIn, mParapetyListOut:TStringList;
 pI:integer;
 mPString, mPQuantity, mPQunit, mPCount:string;
 mTempList:TStringList;
 mTempInt:Integer;
 mTempBool, mMailSend:Boolean;
 mSashCount, mSC:integer;
 mSashString, mFinalSashString, mZeroSash:string;
 mSashSC_ID, aSashMOPR_ID, mOV_ID:string;
 mSashSCBO, mRepSCBO:TNxCustomBusinessObject;
 mCreateCard:Boolean;
 mWasteBO:TNxCustomBusinessObject;
 mWasteList:tstringlist;
 mW:integer;
 mPositionString,mBalast,mTimeString, mTempStr, mSecurityUser_ID:string;
begin
  mMailSend:=False;
  NxScriptingLog.EnterSection('XML',logInfo);
  mXMLHead := TNxScriptingXMLWrapper.Create;
  mXMLHead.loadFromFile(aFilename);
  mFirm_ID:='';
  mFirmOffice_ID:='';
  mBusOrder_ID:='';
  mBusProject_ID:='';
  mBarva:='';
  mRam:='';
  mSecurityUser_ID:='';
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
       if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7'+mBusProject.GetFieldValueAsString('Code')+'.KAP_U') then begin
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
     if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'.T60_U') then
        DeleteFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusProject.GetFieldValueAsString('Code')+'.T60_U');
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
   try
    mSecurityUser_ID:=mXMLHead.getElementAsString('parent_project.project_related_business_partners.related_business_partner[0].business_partner.number_internal');
    mSecurityUser_ID:=AOS.SQLSelectFirstAsString('Select id from SecurityUsers where id='+QuotedStr(mSecurityUser_ID),'');
   except

   end;
   mBusOrder_ID:=GetBusOrder_ID(AOS,mXMLHead.getElementAsString('document_number'));
   if not(nxisblank(mXMLHead.getElementAsString('document_address.additional_2'))) then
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
            mPostCode:=NxSearchReplace(NxTrim(mXMLHead.getElementAsString('document_address.postcode'),' '),Chr(20),'',[srAll]);
            mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('PostCode',ansileftstr(Nxleft(mPostCode,3)+' '+NxRight(mPostCode,2),10));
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
            //Adresa neobsahuje mail
               {if NxIsBlank(mFirm.GetFieldValueAsString('ResidenceAddress_ID.Email')) then begin
                 mDivision_ID:=scrGetDivision_ID(AOS,'Code',NxLeft(mXMLHead.getElementAsString('document_number'),2));
                 if not(NxIsEmptyOID(mDivision_ID)) then begin
                 mDivisionBO:=AOS.CreateObject(Class_Division);
                 mDivisionBO.Load(mDivision_ID,nil);
                 if not(NxIsBlank(mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak'))) then mTo:=mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak') else
                 mto:= mDivisionBO.GetFieldValueAsString('Address_ID.Email');
                 SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(AOS),Trim(mXMLHead.getElementAsString('document_number'))+ ' neobsahuje email pro adresu ', 'Není správně vyplněna adresa, chybí email', '', 1);
                 if NxIsBlank(aDirectory) then aDirectory:=cRootPath02+'klaes\vyroba\exporty\klaes_7\';
                 MoveFiles(aDirectory,mXMLHead.getElementAsString('document_number'));
                 exit;
                 end

               end;}
            //Konec adresa neobsahuje mail
            mColl := mFirm.GetCollectionMonikerForFieldCode(mFirm.GetfieldCode('FirmOffices'));
            mFirmOffice := mColl.FirstBusinessObject;
            if not (Trim(mXMLHead.getElementAsString('delivery_address.street')+' '+mXMLHead.getElementAsString('delivery_address.city'))='') then begin
             mFirmOffice.SetFieldValueAsString('Name',  'Adresa stavby '+Trim(mXMLHead.getElementAsString('document_number')));
            mFirmOffice.SetFieldValueAsBoolean('SynchronizeAddress', False);
            mFirmOffice.SetFieldValueAsString('Address_ID.City',mXMLHead.getElementAsString('delivery_address.city'));
            mFirmOffice.SetFieldValueAsString('Address_ID.Street',mXMLHead.getElementAsString('delivery_address.street'));
            mPostCode:=NxSearchReplace(mXMLHead.getElementAsString('delivery_address.postcode'),' ','',[srAll]);
            mFirmOffice.SetFieldValueAsString('Address_ID.PostCode',AnsiLeftStr(mPostCode,3)+' '+AnsiRightStr(mPostCode,2));
            //mFirmOffice.SetFieldValueAsString('Address_ID.Location', Trim(mXMLHead.getElementAsString('document_number')));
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
             mPostCode:=NxSearchReplace(mXMLHead.getElementAsString('document_address.postcode'),' ','',[srAll]);
            mFirmOffice.SetFieldValueAsString('Address_ID.PostCode',AnsiLeftStr(mPostCode,3)+' '+AnsiRightStr(mPostCode,2));
             //mFirmOffice.SetFieldValueAsString('Address_ID.Location', Trim(mXMLHead.getElementAsString('document_number')));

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
    // end else begin
    //  SendMail('isabra@vpo.cz', 'koudelka@vpo.cz', '', '' ,Trim(mXMLHead.getElementAsString('document_number'))+ ' nezaložena firma ', 'nesplněny podmínky pro založení firmy', '', 1);
    //  SendInternalMail(aOS, 'koudelka@vpo.cz','','',
    //                     'Firma',
    //                     'Neni firma',
    //                     'Přílohy','','','');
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
            //mFirmOffice.SetFieldValueAsString('Address_ID.Location', Trim(mXMLHead.getElementAsString('document_number')));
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
             //mFirmOffice.SetFieldValueAsString('Address_ID.Location', Trim(mXMLHead.getElementAsString('document_number')));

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
     mBusOrder.SetFieldValueAsString('X_SecurityUser_ID',mSecurityUser_ID);
     //zápis stavu S100
     if(NxIsEmptyOID(mBusOrder.GetFieldValueAsString('X_stav'))) then mBusOrder.SetFieldValueAsString('X_stav','3100000101');
     mBusOrder.save;
     mBusOrder_ID:=mBusOrder.OID;
     mBusOrder.free;
     mBusOrder:=aos.CreateObject(Class_BusOrder);
     mBusOrder.load(mBusOrder_ID,nil);
     // konec zápisu stavu S100
     if not(NxIsBlank(mbusorder.GetFieldValueAsString('Division_ID.X_mail_notifikace_zak'))) then mTo:=mBusOrder.GetFieldValueAsString('Division_ID.X_mail_notifikace_zak') else
     mto:= mBusOrder.GetFieldValueAsString('Division_ID.Address_ID.Email');
     if not(FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES.pdf')) then begin
           SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(AOS),Trim(mXMLHead.getElementAsString('document_number'))+ ' neobsahuje PDF ', 'Export neobsahuje PDF soubor.', '', 1);
           if NxIsBlank(aDirectory) then aDirectory:=cRootPath02+'klaes\vyroba\exporty\klaes_7\';
           MoveFiles(aDirectory,mXMLHead.getElementAsString('document_number'));
           exit;

     end;
     if NxIsEmptyOID(mFirm_ID) then begin
           SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(AOS),Trim(mXMLHead.getElementAsString('document_number'))+ ' neobsahuje data pro adresu ', 'Není správně vyplněna adresa', '', 1);
           if NxIsBlank(aDirectory) then aDirectory:=cRootPath02+'klaes\vyroba\exporty\klaes_7\';
           MoveFiles(aDirectory,mXMLHead.getElementAsString('document_number'));
           exit;
     end;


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
     mBusOrder.SetFieldValueAsString('U_poznmont', AnsiLeftStr(mXMLHead.getElementAsString('installationdate.description'),100));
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
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_10_TEXT_INTERN__IDENTIFIKACE' then begin
        if not(NxIsBlank(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value'))) then
         mBusOrder.SetFieldValueAsString('X_InternalIdentification',(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')));
       end;
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_11_TEXT_EXTERN__IDENTIFIKACE' then begin
        if not(NxIsBlank(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value'))) then
         mBusOrder.SetFieldValueAsString('X_ExternalIdentification',(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')));
       end;
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_12_TEXT_CISLO_SMLOUVY' then begin
        if not(NxIsBlank(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value'))) then
         mBusOrder.SetFieldValueAsString('X_Cislo_smlouvy',(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')));
         if NxIsBlank(mBusOrder.GetFieldValueAsString('X_Cislo_smlouvy')) then mBusOrder.SetFieldValueAsString('X_Cislo_smlouvy',mXMLHead.getElementAsString('document_number')+'-S');
       end;
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_5_BOOL_KONTROLA_TPV' then begin
        if (mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')='true') then begin
          if  (mXMLHead.getElementAsString('document_reporting_state')='order_confirmed') then begin
                 //if not(NxIsBlank(mbusorder.GetFieldValueAsString('Division_ID.X_mail_notifikace_zak'))) then mTo:=mBusOrder.GetFieldValueAsString('Division_ID.X_mail_notifikace_zak') else
                 //mto:= mBusOrder.GetFieldValueAsString('Division_ID.Address_ID.Email');
                 mTO:=scrEMailTech(AOS);
                 if not(FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES.pdf')) then begin
                       SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(AOS),Trim(mXMLHead.getElementAsString('document_number'))+ ' neobsahuje PDF ', 'Export neobsahuje PDF soubor.', '', 1);
                       if NxIsBlank(aDirectory) then aDirectory:=cRootPath02+'klaes\vyroba\exporty\klaes_7\';
                       MoveFiles(aDirectory,mXMLHead.getElementAsString('document_number'));
                       exit;

                 end;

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
     mBusOrder.Save;
     mDivision_ID:=mBusOrder.GetFieldValueAsString('Division_ID');
     mDivisionBO:=AOS.CreateObject(Class_Division);
     mDivisionBO.Load(mDivision_ID,nil);
     if not(NxIsBlank(mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak'))) then mTo:=mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak') else
     mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');
     mBO_Code:=mBusOrder.GetFieldValueAsString('Code');
     mBusOrder_ID:=mBusOrder.OID;
     mBusOrder.free;
     end;
   if not(NxIsEmptyOID(mBusOrder_ID)) then begin
     mRam:='';
     mBusOrder:=aos.CreateObject(Class_BusOrder);
     mBusOrder.Load(mBusOrder_ID,nil);
     mBusOrder.SetFieldValueAsString('X_SecurityUser_ID',mSecurityUser_ID);
     if NxIsEmptyOID(mBusOrder.GetFieldValueAsString('Division_id')) then mbusorder.setfieldvalueasstring('Division_ID',scrGetDivision_ID(AOS,'Code',NxLeft(mXMLHead.getElementAsString('document_number'),2)));
     mDivision_ID:=mBusOrder.GetFieldValueAsString('Division_ID');
     mDivisionBO:=AOS.CreateObject(Class_Division);
     mDivisionBO.Load(mDivision_ID,nil);
     if not(NxIsBlank(mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak'))) then mTo:=mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak') else
     mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');;
        if mBusOrder.GetFieldValueAsBoolean('X_uvolneno') then begin
          SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(AOS),Trim(mXMLHead.getElementAsString('document_number'))+ ' byla již uvolněna do TPV ', 'Kontaktujte dispečera výroby!!!', '', 1);
          //NxCopyFile(Directory +'\'+ FileName, cRootPath02+'klaes\vyroba\exporty\plast_o\zpracovano\'+Filename);
          //DeleteFile(Directory +'\'+ FileName);
         if NxIsBlank(aDirectory) then aDirectory:=cRootPath02+'klaes\vyroba\exporty\klaes_7\';
         MoveFiles(aDirectory,mXMLHead.getElementAsString('document_number'));
        exit;
        end;
        if mBusOrder.GetFieldValueAsString('X_Stav')='4810000101' then begin
          SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(AOS),Trim(mXMLHead.getElementAsString('document_number'))+ ' byla již uzavřena', 'Zakázku nelze upravovat standardním způsobem !!!', '', 1);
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
     mBusOrder.SetFieldValueAsString('U_poznmont', AnsiLeftStr(mXMLHead.getElementAsString('installationdate.description'),100));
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
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_10_TEXT_INTERN__IDENTIFIKACE' then begin
        if not(NxIsBlank(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value'))) then
         mBusOrder.SetFieldValueAsString('X_InternalIdentification',(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')));
       end;
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_11_TEXT_EXTERN__IDENTIFIKACE' then begin
        if not(NxIsBlank(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value'))) then
         mBusOrder.SetFieldValueAsString('X_ExternalIdentification',(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')));
       end;
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_12_TEXT_CISLO_SMLOUVY' then begin
        if not(NxIsBlank(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value'))) then
         mBusOrder.SetFieldValueAsString('X_Cislo_smlouvy',(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')));
         if NxIsBlank(mBusOrder.GetFieldValueAsString('X_Cislo_smlouvy')) then mBusOrder.SetFieldValueAsString('X_Cislo_smlouvy',mXMLHead.getElementAsString('document_number')+'-S');
       end;
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_5_BOOL_KONTROLA_TPV' then begin
        if (mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')='true') then begin
          if  (mBusOrder.GetFieldValueAsString('X_stav')='3100000101') and (mXMLHead.getElementAsString('document_reporting_state')='order_confirmed') then begin
                 //if not(NxIsBlank(mbusorder.GetFieldValueAsString('Division_ID.X_mail_notifikace_zak'))) then mTo:=mBusOrder.GetFieldValueAsString('Division_ID.X_mail_notifikace_zak') else
                 mTO := scrEmailTech(AOS);
                 //mto:= mBusOrder.GetFieldValueAsString('Division_ID.Address_ID.Email');
                 if not(FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES.pdf')) then begin
                       SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(AOS),Trim(mXMLHead.getElementAsString('document_number'))+ ' neobsahuje PDF ', 'Export neobsahuje PDF soubor.', '', 1);
                       if NxIsBlank(aDirectory) then aDirectory:=cRootPath02+'klaes\vyroba\exporty\klaes_7\';
                       MoveFiles(aDirectory,mXMLHead.getElementAsString('document_number'));
                       exit;

                 end;

             mBusOrder.SetFieldValueAsString('X_Stav','2100000101');
             mBusOrder.SetFieldValueAsBoolean('X_uvolneno',true);
             SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(AOS),Trim(mXMLHead.getElementAsString('document_number'))+ ' Zpracováno TPV ', 'Zpracováno TPV', '', 1);
          end;
        end;
      end;
     end;

     if (NxIsEmptyOID(mBusOrder.GetFieldValueAsString('X_stav'))) then mBusOrder.SetFieldValueAsString('X_stav','3100000101');
     {if mXMLHead.getElementAsString('document_reporting_state')='order_confirmed' then begin
        mBusOrder.SetFieldValueAsBoolean('X_uvolneno',true);
     end; }
     mBusOrder.SetFieldValueAsInteger('X_typ_zakazky',1);
     if NxLeft(mXMLHead.getElementAsString('document_number'),2) in ['SP','QL'] then mBusOrder.SetFieldValueAsInteger('X_typ_zakazky',3);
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
        ///mXMLHead2.loadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'-fakturace.xml');
          mXMLHead2.loadFromFile(aDirectory+'\'+mBusOrder.GetFieldValueAsString('Code')+'-fakturace.xml');


        mBusOrder.SetFieldValueAsString('Note',
        NxSearchReplace(mXMLHead2.getElementAsString('document_note.content_as_string'),Chr(10),Chr(13)+Chr(10),[srAll]));
          try
           NxScriptingLog.WriteEvent(logInfo,'Číslo nabídky '+mXMLHead2.getElementAsString('related_quotations.quotation.document_number'));
           mBusOrder.SetFieldValueAsString('U_NONabidka',mXMLHead2.getElementAsString('related_quotations.quotation.document_number'));
          except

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
         NxCopyFile(aDirectory+'\'+mBusOrder.GetFieldValueAsString('Code')+'-fakturace.xml',
            cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mBusOrder.GetFieldValueAsString('Code')+'-fakturace.xml');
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
     mBusOrder.SetFieldValueAsString('X_colour',NxLeft(mBarva,50));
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
      mROHead.SetFieldValueAsString('Firm_ID',mBusOrder.GetFieldValueAsString('Firm_ID'));
      mROHead.SetFieldValueAsString('FirmOffice_ID',mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'));
      mROHead.SetFieldValueAsBoolean('X_express',mbusorder.GetFieldValueAsBoolean('X_express'));
      mRows := mROHead.GetLoadedCollectionMonikerForFieldCode(mROHead.GetFieldCode('Rows'));
      if not(NxIsBlank(mBusOrder.GetFieldValueAsString('Division_ID.X_mail_notifikace_zak'))) then mTo:=mBusOrder.GetFieldValueAsString('Division_ID.X_mail_notifikace_zak') else
      mto:= mBusOrder.GetFieldValueAsString('Division_ID.Address_ID.Email');
      if not(FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES.pdf')) then begin
                       SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(AOS),Trim(mXMLHead.getElementAsString('document_number'))+ ' neobsahuje PDF ', 'Export neobsahuje PDF soubor.', '', 1);
                       if NxIsBlank(aDirectory) then aDirectory:=cRootPath02+'klaes\vyroba\exporty\klaes_7\';
                       MoveFiles(aDirectory,mXMLHead.getElementAsString('document_number'));
                       exit;

      end;
      if (mBusOrder.GetFieldValueAsString('X_stav')='2100000101') then begin
         mROHead.SetFieldValueAsBoolean('Confirmed',True);
         for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item')-1 do begin
           for mRowIndex:=0 to mRows.count-1 do begin
             mWasteList:=TStringList.Create;
             AOS.SQLSelect(format('Select id from defrolldata where X_Parent_ID=''%s'' and clsid=''B4RUTE2AI5NOT343YRUXJEJ5PS'' ',[mRows.BusinessObject[mRowIndex].OID]),mWasteList);
             for mW:=0 to mWasteList.Count-1 do begin
               mWasteBO:=AOS.CreateObject('B4RUTE2AI5NOT343YRUXJEJ5PS');
               mWasteBO.Load(mWasteList.Strings[mW],nil);
               mWasteBO.Delete;
             end;
             //rp z b60_U
                    if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.B60_U') then begin
                      mFile := TStringList.Create();
                      mMemory:= TMemoryStream.Create;
                      mMemory.LoadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.B60_U');
                      mBytes:=mMemory.GetBytes;
                      mFile.Text := TEncoding.UTF8.GetString(mBytes);
                      mParams := ParseDataB(mFile);
                      for i := 1 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
                       mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
                       if mParRow.ParamByName('Position').AsString=mRows.BusinessObject[mRowIndex].GetFieldValueAsString('U_Position') then begin
                          //NxScriptingLog.WriteEvent(logInfo, 'B60_U Index '+IntToStr(i)+' Pozice'+mParRow.ParamByName('Position').AsString+' kód :'+ mParRow.ParamByName('Position').AsString);
                          mRecyPoplCard_ID := scrGetStoreCard_ID(AOS, 'Code', mParRow.ParamByName('Storecard_code').AsString);
                          if mRecyPoplCard_ID='' then mRecyPoplCard_ID := scrGetStoreCard_ID(AOS, 'X_Klaes', mParRow.ParamByName('Storecard_code').AsString);
                          if mRecyPoplCard_ID='' then mRecyPoplCard_ID := scrGetStoreCard_ID(AOS, 'X_Klaes2', mParRow.ParamByName('Storecard_code').AsString);
                          if mRecyPoplCard_ID='' then mRecyPoplCard_ID := scrGetStoreCard_ID(AOS, 'X_Klaes3', mParRow.ParamByName('Storecard_code').AsString);
                          if mRecyPoplCard_ID='' then mRecyPoplCard_ID := scrGetStoreCard_ID(AOS, 'X_Klaes4', mParRow.ParamByName('Storecard_code').AsString);
                          if not(NxIsEmptyOID(mRecyPoplCard_ID)) then begin
                             mRepSCBO:=AOS.CreateObject(Class_StoreCard);
                             mrepscbo.Load(mRecyPoplCard_ID,nil);
                             if mRepSCBO.GetFieldValueAsFloat('WasteAmount')>0 then begin
                             mWasteBO:=AOS.CreateObject('B4RUTE2AI5NOT343YRUXJEJ5PS');
                             mWasteBO.New;
                             mWasteBO.SetFieldValueAsString('Name',mROHead.DisplayName);
                             mWasteBO.SetFieldValueAsString('X_SC_Abra',mRepSCBO.OID);
                             mWasteBO.SetFieldValueAsFloat('X_Cena1',mRepSCBO.GetFieldValueAsFloat('WasteAmount')*mParRow.ParamByName('Quantity_ks').AsFloat);
                             mWasteBO.SetFieldValueAsString('X_WasteCategory_ID',mRepSCBO.GetFieldValueAsString('WasteCategory_ID'));
                             mWasteBO.SetFieldValueAsString('X_Parent_ID',mRows.BusinessObject[mRowIndex].OID);
                             mWasteBO.SetFieldValueAsString('X_BusOrder_ID',mrows.BusinessObject[mRowIndex].GetFieldValueAsString('BusOrder_ID'));
                             mWasteBO.save;
                             mWasteBO.free;
                             end;
                             NxScriptingLog.WriteEvent(logInfo, 'B60_U Index '+IntToStr(i)+' Pozice_txt: '+mParRow.ParamByName('Position').AsString+' pozice řádek :'+ mRows.BusinessObject[mRowIndex].GetFieldValueAsString('U_Position')+' '+mRepSCBO.DisplayName+' odpad: '+FloatToStr(mRepSCBO.GetFieldValueAsFloat('WasteAmount'))+' odpad za pozici '+FloatToStr(mRepSCBO.GetFieldValueAsFloat('WasteAmount')*mParRow.ParamByName('Quantity_ks').AsFloat)+' celkem RP:'+FloatToStr(mRecyPopl));
                             mrepscbo.free;
                          end;
                       end;
                      end;
                      end;
                      //rp z Z60_U
                      if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.Z60_U') then begin
                      mFile := TStringList.Create();
                      mMemory:= TMemoryStream.Create;
                      mMemory.LoadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.Z60_U');
                      mBytes:=mMemory.GetBytes;
                      mFile.Text := TEncoding.UTF8.GetString(mBytes);
                      mParams := ParseDataZ(mFile);
                      for i := 1 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
                       mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
                       if mParRow.ParamByName('Position').AsString=mRows.BusinessObject[mRowIndex].GetFieldValueAsString('U_Position') then begin

                          mRecyPoplCard_ID := scrGetStoreCard_ID(AOS, 'Code', mParRow.ParamByName('Storecard_code').AsString);
                          if mRecyPoplCard_ID='' then mRecyPoplCard_ID := scrGetStoreCard_ID(AOS, 'X_Klaes', mParRow.ParamByName('Storecard_code').AsString);
                          if mRecyPoplCard_ID='' then mRecyPoplCard_ID := scrGetStoreCard_ID(AOS, 'X_Klaes2', mParRow.ParamByName('Storecard_code').AsString);
                          if mRecyPoplCard_ID='' then mRecyPoplCard_ID := scrGetStoreCard_ID(AOS, 'X_Klaes3', mParRow.ParamByName('Storecard_code').AsString);
                          if mRecyPoplCard_ID='' then mRecyPoplCard_ID := scrGetStoreCard_ID(AOS, 'X_Klaes4', mParRow.ParamByName('Storecard_code').AsString);
                          if not(NxIsEmptyOID(mRecyPoplCard_ID)) then begin
                             mRepSCBO:=AOS.CreateObject(Class_StoreCard);
                             mrepscbo.Load(mRecyPoplCard_ID,nil);
                             if mRepSCBO.GetFieldValueAsFloat('WasteAmount')>0 then begin
                             mWasteBO:=AOS.CreateObject('B4RUTE2AI5NOT343YRUXJEJ5PS');
                             mWasteBO.New;
                             mWasteBO.SetFieldValueAsString('Name',mROHead.DisplayName);
                             mWasteBO.SetFieldValueAsString('X_SC_Abra',mRepSCBO.OID);
                             mWasteBO.SetFieldValueAsFloat('X_Cena1',mRepSCBO.GetFieldValueAsFloat('WasteAmount')*mParRow.ParamByName('Quantity_ks').AsFloat);
                             mWasteBO.SetFieldValueAsString('X_WasteCategory_ID',mRepSCBO.GetFieldValueAsString('WasteCategory_ID'));
                             mWasteBO.SetFieldValueAsString('X_Parent_ID',mRows.BusinessObject[mRowIndex].OID);
                             mWasteBO.SetFieldValueAsString('X_BusOrder_ID',mrows.BusinessObject[mRowIndex].GetFieldValueAsString('BusOrder_ID'));
                             mWasteBO.save;
                             mWasteBO.free;
                             end;
                             NxScriptingLog.WriteEvent(logInfo, 'Z60_U Index '+IntToStr(i)+' Pozice_txt: '+mParRow.ParamByName('Position').AsString+' pozice řádek :'+ mRows.BusinessObject[mRowIndex].GetFieldValueAsString('U_Position')+' '+mRepSCBO.DisplayName+' odpad: '+FloatToStr(mRepSCBO.GetFieldValueAsFloat('WasteAmount'))+' odpad za pozici '+FloatToStr(mRepSCBO.GetFieldValueAsFloat('WasteAmount')*mParRow.ParamByName('Quantity_ks').AsFloat)+' celkem RP:'+FloatToStr(mRecyPopl));
                             mrepscbo.free;
                          end;
                       end;
                      end;
                     end;
                  mrows.BusinessObject[mRowIndex].SetFieldValueAsFloat('U_RP',mRecyPopl);



             if mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number')=mrows.BusinessObject[mRowIndex].GetFieldValueAsString('U_Position') then begin
              mrows.BusinessObject[mRowIndex].setFieldVAlueasfloat('U_CostPrice',NxRoundByValue(StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_primary_cost'),'.',',',[srAll])),1,0.01));
              mrows.BusinessObject[mRowIndex].setFieldVAlueasfloat('U_Weight',NxRoundByValue(NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_weight.value')),1,0.01));
              //nápočet costprice pro S150
                 if mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
                    for mAL:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
                       if not(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_price_representation')='represent_as_unit_price') then begin
                           mrows.BusinessObject[mRowIndex].SetFieldValueAsFloat('U_CostPrice',mrows.BusinessObject[mRowIndex].GetFieldValueAsFloat('U_CostPrice')+NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_primary_cost')));
                       if mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].follow-on_accessory_list.follow-on_accessory_item')>0 then begin
                        for mFAL:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].follow-on_accessory_list.follow-on_accessory_item')-1 do begin
                          mrows.BusinessObject[mRowIndex].SetFieldValueAsFloat('U_CostPrice',mrows.BusinessObject[mRowIndex].GetFieldValueAsFloat('U_CostPrice')+NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].follow-on_accessory_list.follow-on_accessory_item['+inttostr(mFAL)+'].item_primary_cost')));
                        end;
                      end;
                     end;
                    end;
                  end;

                  mFile := TStringList.Create();
                 mMemory:= TMemoryStream.Create;
                 mMemory.LoadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.A60_U');
                 mBytes:=mMemory.GetBytes;
                 mFile.Text := TEncoding.UTF8.GetString(mBytes);
                 mParams := ParseData(mFile);
                 //mrows.BusinessObject[mRowIndex].SetFieldValueAsString('U_Poznamka','');
               for i := 1 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
                 mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
                 if mParRow.ParamByName('Position2').AsString=mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number') then begin
                  if not(NxIsEmptyOID(mRows.BusinessObject[mRowIndex].GetFieldValueAsString('StoreCard_ID'))) then begin
                  if (mRows.BusinessObject[mRowIndex].GetFieldValueAsInteger('RowType')=3) and ((AnsiRightStr(mrows.BusinessObject[mRowIndex].GetFieldValueAsString('StoreCard_ID.Code'),3)='PLO') or (AnsiRightStr(mrows.BusinessObject[mRowIndex].GetFieldValueAsString('StoreCard_ID.Code'),3)='PLV') or (AnsiRightStr(mrows.BusinessObject[mRowIndex].GetFieldValueAsString('StoreCard_ID.Code'),3)='PLD') or (AnsiRightStr(mrows.BusinessObject[mRowIndex].GetFieldValueAsString('StoreCard_ID.Code'),3)='PLS') or (AnsiRightStr(mrows.BusinessObject[mRowIndex].GetFieldValueAsString('StoreCard_ID.Code'),3)='PLB') or (AnsiRightStr(mrows.BusinessObject[mRowIndex].GetFieldValueAsString('StoreCard_ID.Code'),3)='PLM') or (AnsiRightStr(mrows.BusinessObject[mRowIndex].GetFieldValueAsString('StoreCard_ID.Code'),3)='HST')) then begin
                  mRows.BusinessObject[mRowIndex].SetFieldValueAsString('U_poznamka','');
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



       end;
      end;
      if (mBusOrder.GetFieldValueAsString('X_stav')='3100000101') then begin
      //kontrola na vazbu na libovolné OV
          mOV_ID:=AOS.SQLSelectFirstAsString('Select Target_id from receivedorderstoIssuedOrders where sourceheader_id='+QuotedStr(mROHead.OID),'');
          if not(NxIsEmptyOID(mOV_ID)) then begin
            SendMail('isabra@vpo.cz', mTO, scrEmailTech(AOS), scrEmailBusOrder(AOS),Trim(mXMLHead.getElementAsString('document_number'))+ ' obsahuje Objednávku vydanou ', 'Zakázka obsahuje objednávku vydanou, opakovaný import není povolen.', '', 1);
            if NxIsBlank(aDirectory) then aDirectory:=cRootPath02+'klaes\vyroba\exporty\klaes_7\';
            MoveFiles(aDirectory,mXMLHead.getElementAsString('document_number'));
            exit;
          end;
      // konec kontroly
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
          mSashCount:= NxCharCount('|',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].technical_informations.propertys.sashsystem1'));
          mSashString:= mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].technical_informations.propertys.sashsystem1');
          mFinalSashString:='';
          aStoreCard_ID:='';
          mCreateCard:=True;
          aSashMOPR_ID:='';
          if NxIsEmptyOID(aSashMOPR_ID) and not(Trim(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].revenue_accounts_key'))='') then
          aSashMOPR_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].revenue_accounts_key'));
          if NxIsEmptyOID(aSashMOPR_ID) and not(Trim(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].technical_informations.propertys.profilesystem1'))='') then
          aSashMOPR_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].technical_informations.propertys.profilesystem1'));
          for mSC:=0 to mSashCount-1 do begin
            mZeroSash:=NxTrapStr(NxTrapStr(mSashString,'|'),'#');
            if not(Trim(mZeroSash)='') then begin
              mFinalSashString:=mFinalSashString+' '+mZeroSash;
              if NxIsEmptyOID(aSashMOPR_ID) then aSashMOPR_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mZeroSash);
              if not(NxIsEmptyOID(aSashMOPR_ID)) then begin
                mSashSCBO:=aos.CreateObject('QFVCIXECTYYOZD50NCRCWB5XH4');
                mSashSCBO.load(aSashMOPR_ID,nil);
                mRORow.SetFieldValueAsString('X_kod_MOPR',mSashSCBO.GetFieldValueAsString('X_KODKlaes'));
                AStoreCard_id:=scrGetStoreCard_ID(AOS,'Code',mBusOrder.GetFieldValueAsString('Code')+'-'+mSashSCBO.GetFieldValueAsString('X_String100'));
                if NxIsEmptyOID(aStorecard_ID) and mCreateCard then begin
                    mStoreCard := AOS.CreateObject(Class_StoreCard);
                    mStoreCard.New;
                    mStoreCard.Prefill;
                    mStoreCard.SetFieldValueAsString('Code',mBusOrder.GetFieldValueAsString('Code')+'-'+mSashSCBO.GetFieldValueAsString('X_String100'));
                    mStoreCard.SetFieldValueAsString('name', mSashSCBO.GetFieldValueAsString('Name')+' '+mBusOrder.GetFieldValueAsString('Code'));
                    mStoreCard.SetFieldValueAsString('VatRate_ID', '0'+mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].value_added_tax_percent')+'00X0000');
                    mStorecard.SetFieldValueAsString('StoreCardCategory_id',mSashSCBO.GetFieldValueAsString('X_StoreCardCategory_ID'));
                    mStoreCard.Save;
                    astorecard_id:=mStoreCard.OID;
                    mstorecard.free;
                    mCreateCard:=false;
                end;
                mSashSCBO.free;
              end;
            end;
          end;
          mROROw.SetFieldValueAsString('X_Sashsystem', mFinalSashString);
          if NxIsEmptyOID(aStorecard_ID) then
          AStoreCard_id:=scrGetStoreCard_ID(AOS,'Code',mBusOrder.GetFieldValueAsString('Code')+'-PLO');
          if NxIsEmptyOID(astorecard_id) then begin
              mStoreCard := AOS.CreateObject(Class_StoreCard);
              mStoreCard.New;
              mStoreCard.Prefill;
              mStoreCard.SetFieldValueAsString('Code',mBusOrder.GetFieldValueAsString('Code')+'-PLO');
              mStoreCard.SetFieldValueAsString('name', 'Okna plastová '+mBusOrder.GetFieldValueAsString('Code'));
              mStoreCard.SetFieldValueAsString('VatRate_ID', '0'+mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].value_added_tax_percent')+'00X0000');
              mStorecard.SetFieldValueAsString('StoreCardCategory_id','1N10000101');
              mStoreCard.Save;
              astorecard_id:=mStoreCard.OID;
              mstorecard.free;

          end;
          mRORow.SetFieldValueAsString('StoreCard_ID', AStoreCard_ID);
          if not(NxIsEmptyOID(mRORow.GetFieldValueAsString('StoreCard_ID'))) then begin
            if AnsiRightStr(mRORow.GetFieldValueAsString('StoreCard_ID.Code'),3)='PLO' then mRORow.SetFieldValueAsString('X_kod_MOPR','OKNO');
          end;
          {mDescList.Text:=mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_text.content_as_string');
          for i:=0 to mDescList.count-1 do begin
            NxShowSimpleMessage(mdesclist.strings[i],nil);
            if NxLeft(mDescList.strings[i],7)='Profil:' then mRORow.SetFieldValueAsString('U_Poznamka', copy(mDescList.strings[i],9,30));
            if NxLeft(mDescList.strings[i],4)='rám:' then mRORow.SetFieldValueAsString('U_Poznamka', mRORow.GetFieldValueAsString('U_Poznamka')+','+copy(mDescList.strings[i],5,30));
            if NxLeft(mDescList.strings[i],6)='barva:' then mRORow.SetFieldValueAsString('U_Poznamka', mRORow.GetFieldValueAsString('U_Poznamka')+','+copy(mDescList.strings[i],7,30));

          end; }
          mRORow.SetFieldValueAsString('U_Position',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number'));
           mRecyPopl:=0;
                    //popis
                      mFile := TStringList.Create();
                      mMemory:= TMemoryStream.Create;
                      mMemory.LoadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.A60_U');
                      mBytes:=mMemory.GetBytes;
                      mFile.Text := TEncoding.UTF8.GetString(mBytes);
                      mParams := ParseData(mFile);

                     for i := 1 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
                       mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
                       if mParRow.ParamByName('Position2').AsString=mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number') then begin
                        if not(NxIsEmptyOID(mRORow.GetFieldValueAsString('StoreCard_ID'))) then begin
                        if (mRORow.GetFieldValueAsInteger('RowType')=3) and ((AnsiRightStr(mRORow.GetFieldValueAsString('StoreCard_ID.Code'),3)='PLO') or (AnsiRightStr(mRORow.GetFieldValueAsString('StoreCard_ID.Code'),3)='PLV') or (AnsiRightStr(mRORow.GetFieldValueAsString('StoreCard_ID.Code'),3)='PLD') or (AnsiRightStr(mRORow.GetFieldValueAsString('StoreCard_ID.Code'),3)='PLS') or (AnsiRightStr(mRORow.GetFieldValueAsString('StoreCard_ID.Code'),3)='PLB') or (AnsiRightStr(mRORow.GetFieldValueAsString('StoreCard_ID.Code'),3)='PLM') or (AnsiRightStr(mRORow.GetFieldValueAsString('StoreCard_ID.Code'),3)='HST')) then begin
                        if not(nxisblank(mParRow.ParamByName('Skupina').AsString)) then mRORow.SetFieldValueAsString('U_Poznamka',AnsiLeftStr(mRORow.GetFieldValueAsString('U_Poznamka')+'Systém: '+mParRow.ParamByName('Skupina').AsString,100));
                        if not(nxisblank(mParRow.ParamByName('RamSystem').AsString)) then mRORow.SetFieldValueAsString('U_Poznamka',AnsiLeftStr(mRORow.GetFieldValueAsString('U_Poznamka')+', Rám: '+mParRow.ParamByName('RamSystem').AsString,100));
                        if not(nxisblank(mParRow.ParamByName('barvaname').AsString)) then mRORow.SetFieldValueAsString('U_Poznamka',AnsiLeftStr(mRORow.GetFieldValueAsString('U_Poznamka')+', Barva: '+mParRow.ParamByName('barvaname').AsString,100));
                        end;
                        end;
                        mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+IntToStr(i),3)+'0');
                        //NxScriptingLog.WriteEvent(logInfo, 'Index '+IntToStr(i)+' Pozice'+mParRow.ParamByName('Position2').AsString+' ItemNumberInternal:'+mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number'));
                       end;
                     end;
                    //rp z b60_U
                     if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.B60_U') then begin
                      mFile := TStringList.Create();
                      mMemory:= TMemoryStream.Create;
                      mMemory.LoadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.B60_U');
                      mBytes:=mMemory.GetBytes;
                      mFile.Text := TEncoding.UTF8.GetString(mBytes);
                      mParams := ParseDataB(mFile);
                      for i := 1 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
                       mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
                       if mParRow.ParamByName('Position').AsString=mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number') then begin
                          NxScriptingLog.WriteEvent(logInfo, 'B60_U Index '+IntToStr(i)+' Pozice'+mParRow.ParamByName('Position').AsString+' kód :'+ mParRow.ParamByName('Position').AsString);
                          mRecyPoplCard_ID := scrGetStoreCard_ID(AOS, 'Code', mParRow.ParamByName('Storecard_code').AsString);
                          if mRecyPoplCard_ID='' then mStoreCard_ID := scrGetStoreCard_ID(AOS, 'X_Klaes', mParRow.ParamByName('Storecard_code').AsString);
                          if mRecyPoplCard_ID='' then mStoreCard_ID := scrGetStoreCard_ID(AOS, 'X_Klaes2', mParRow.ParamByName('Storecard_code').AsString);
                          if mRecyPoplCard_ID='' then mStoreCard_ID := scrGetStoreCard_ID(AOS, 'X_Klaes3', mParRow.ParamByName('Storecard_code').AsString);
                          if mRecyPoplCard_ID='' then mStoreCard_ID := scrGetStoreCard_ID(AOS, 'X_Klaes4', mParRow.ParamByName('Storecard_code').AsString);
                          if not(NxIsEmptyOID(mRecyPoplCard_ID)) then begin
                             mRepSCBO:=AOS.CreateObject(Class_StoreCard);
                             mrepscbo.Load(mRecyPoplCard_ID,nil);
                             mRecyPopl:=mRecyPopl+(mRepSCBO.GetFieldValueAsFloat('WasteAmount')*mParRow.ParamByName('Quantity_ks').AsFloat);
                             NxScriptingLog.WriteEvent(logInfo, 'B60_U Index '+IntToStr(i)+' Pozice'+mParRow.ParamByName('Position').AsString+' kód :'+ mParRow.ParamByName('Position').AsString+' '+mRepSCBO.DisplayName+' odpad: '+FloatToStr(mRepSCBO.GetFieldValueAsFloat('WasteAmount')));
                             mrepscbo.free;
                          end;
                       end;
                      end;
                      end;
                      //rp z Z60_U
                      if FileExists(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.Z60_U') then begin
                      mFile := TStringList.Create();
                      mMemory:= TMemoryStream.Create;
                      mMemory.LoadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.Z60_U');
                      mBytes:=mMemory.GetBytes;
                      mFile.Text := TEncoding.UTF8.GetString(mBytes);
                      mParams := ParseDataZ(mFile);
                      for i := 1 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
                       mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
                       if mParRow.ParamByName('Position').AsString=mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number') then begin

                          mRecyPoplCard_ID := scrGetStoreCard_ID(AOS, 'Code', mParRow.ParamByName('Storecard_code').AsString);
                          if mRecyPoplCard_ID='' then mStoreCard_ID := scrGetStoreCard_ID(AOS, 'X_Klaes', mParRow.ParamByName('Storecard_code').AsString);
                          if mRecyPoplCard_ID='' then mStoreCard_ID := scrGetStoreCard_ID(AOS, 'X_Klaes2', mParRow.ParamByName('Storecard_code').AsString);
                          if mRecyPoplCard_ID='' then mStoreCard_ID := scrGetStoreCard_ID(AOS, 'X_Klaes3', mParRow.ParamByName('Storecard_code').AsString);
                          if mRecyPoplCard_ID='' then mStoreCard_ID := scrGetStoreCard_ID(AOS, 'X_Klaes4', mParRow.ParamByName('Storecard_code').AsString);
                          if not(NxIsEmptyOID(mRecyPoplCard_ID)) then begin
                             mRepSCBO:=AOS.CreateObject(Class_StoreCard);
                             mrepscbo.Load(mRecyPoplCard_ID,nil);
                             NxScriptingLog.WriteEvent(logInfo, 'Z60_U Index '+IntToStr(i)+' Pozice'+mParRow.ParamByName('Position').AsString+' kód :'+ mParRow.ParamByName('Position').AsString+' '+mRepSCBO.DisplayName+' odpad: '+FloatToStr(mRepSCBO.GetFieldValueAsFloat('WasteAmount')));
                             mRecyPopl:=mRecyPopl+(mRepSCBO.GetFieldValueAsFloat('WasteAmount')*mParRow.ParamByName('Quantity_ks').AsFloat);
                             mrepscbo.free;
                          end;
                       end;
                      end;
                     end;
          mRORow.SetFieldValueAsFloat('U_RP',mRecyPopl);
          mRORow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_piece'),'.',',',[srAll])));
          //mRORow.setFieldVAlueasfloat('UnitPrice',NxRoundByValue(StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_price'),'.',',',[srAll])),1,1));
          mRORow.setFieldVAlueasfloat('U_CostPrice',NxIBStrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_primary_cost'),'.',',',[srAll])));
          mRORow.setFieldVAlueasfloat('U_Weight',NxRoundByValue(NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_weight.value')),1,0.01));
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
          if mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
            for mAL:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
              mRORow.SetFieldValueAsFloat('UnitPrice',mRORow.GetFieldValueAsFloat('UnitPrice')+
              NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_piece'))*
              NxRound(NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_price'))
              *NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.value')),ctArithmetic)
               );
              if not(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_price_representation')='represent_as_unit_price') then begin
                   mRORow.SetFieldValueAsFloat('U_CostPrice',mRORow.GetFieldValueAsFloat('U_CostPrice')+NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_primary_cost')));
               if mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].follow-on_accessory_list.follow-on_accessory_item')>0 then begin
                for mFAL:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].follow-on_accessory_list.follow-on_accessory_item')-1 do begin
                  mRORow.SetFieldValueAsFloat('U_CostPrice',mRORow.GetFieldValueAsFloat('U_CostPrice')+NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].follow-on_accessory_list.follow-on_accessory_item['+inttostr(mFAL)+'].item_primary_cost')));
                end;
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

          end;
          mRORow.SetFieldValueAsFloat('Quantity', StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_quantity.value'),'.',',',[srAll]))*StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_piece'),'.',',',[srAll])));
           // generování emailu
             { if  mRORow.GetFieldValueAsFloat('Quantity')=0 then begin
                 if not(NxIsBlank(mBusOrder.GetFieldValueAsString('Division_ID.X_mail_notifikace_zak'))) then mTo:=mBusOrder.GetFieldValueAsString('Division_ID.X_mail_notifikace_zak') else
                 mto:= mBusOrder.GetFieldValueAsString('Division_ID.Address_ID.Email');
                 mMOPREmail:=scrEmailZERO(aOS);
                 SendInternalMail(aOS, mMOPREmail,mTO,'',
                         'Zakázka '+mBusOrder.GetFieldValueAsString('Code')+ ' obsahuje nulové množstí',
                         'Zakázka obsahuje nulové množství u položky: '+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'),
                         'Přílohy',mROHead.GetFieldValueAsString('Firm_ID'),mBusOrder.GetFieldValueAsString('Division_ID'),mBusOrder.OID);
              end;   }
          // konec generování emailu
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
               mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+IntToStr(i),3)+'0');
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
          if NxIsBlank(mRORow.GetFieldValueAsString('U_Poznamka')) then
            mRORow.SetFieldValueAsString('U_Poznamka',AnsiLeftStr(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].short_description'),96));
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
               mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+IntToStr(i),3)+'0');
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
          if nxisblank(mRORow.GetFieldValueAsString('U_Poznamka')) then
           mRORow.SetFieldValueAsString('U_Poznamka',AnsiLeftStr(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].short_description'),95));
          mRORow.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
       end;
      end;
     end;
    //mROHead.SetFieldValueAsString('Description','smlouva obchod '+ FloatToStr(NxIBStrToFloat(mXMLHead.getElementAsString('list_of_balances.amount_for_payment.final_amount')))+ ' Kč');
    mROHead.SetFieldValueAsString('Description','smlouva obchod ');
    if mBusOrder.GetFieldValueAsInteger('X_typ_zakazky')=3 then mROHead.SetFieldValueAsString('Description','smlouva servis');
    //dohledání cen z fakturačního reportu
     if  (mBusOrder.GetFieldValueAsString('X_stav')='3100000101') then begin
        mXMLHead2:=TNxScriptingXMLWrapper.Create;
        //mXMLHead2.loadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'-fakturace.xml');
        mXMLHead2.loadFromFile(aDirectory+'\'+mBusOrder.GetFieldValueAsString('Code')+'-fakturace.xml');
        NxScriptingLog.WriteEvent(logInfo, 'načetl jsem soubor '+adirectory+'\'+mBusOrder.GetFieldValueAsString('Code')+'-fakturace.xml');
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
                    if  ElementExists(mXMLHead2, 'document_items[0].item_list.construction_item['+inttostr(j)+'].printing_prices.unit_price') then
                    begin
                      mRORow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].quantity_multiplied_by_piece.value')));
                      mRORow.SetFieldValueAsFloat('U_sellprice', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].printing_prices.unit_price')));
                      mRORow.SetFieldValueAsFloat('UnitPrice',mRORow.GetFieldValueAsFloat('U_sellprice'));
                    end;
                  end;
                end;
              end;
              //item extension list

              for mIEL:=0 to mXMLHead2.getElementsCountInArray('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item')-1 do begin
                  if mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].price_representation')='represent_as_unit_price' then begin
                 NxScriptingLog.WriteEvent(logInfo,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
                     mRORow:=mRows.AddNewObject;
            AStoreCard_ID:= scrgetStorecardnewMOPR_ID(aOS,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
            if not(NxIsEmptyOID(AStoreCard_ID)) then mstorecard_ID:=AStoreCard_ID;
            if NxIsEmptyOID(astorecard_id) then begin
                MOPRSuffix:=scrgetStorecardnewMOPRsuffix_ID(AOS,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
                MOPRSuffix:=(NxSearchReplace(MOPRSuffix,'"','',[srAll]));
                MOPRIndex:= scrgetStorecardnewMOPRIndex_ID(AOS,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
                MOPRName:= scrgetStorecardnewMOPRName_ID(AOS,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
                MOPRName:=(NxSearchReplace(MOPRName,'"','',[srAll]));
                MOPRCategory:=scrgetStorecardnewMOPRCategory_ID(AOS,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
                AStoreCard_id:=scrGetStoreCard_ID(AOS,'Code',mBusOrder.GetFieldValueAsString('Code')+'-'+MOPRSuffix);
                if NxIsEmptyOID(astorecard_id) and not(NxIsBlank(MOPRSuffix))then begin
                  mStoreCard := AOS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
                  mStoreCard.New;
                  mStoreCard.Prefill;
                  mStoreCard.SetFieldValueAsString('Code',mBusOrder.GetFieldValueAsString('Code')+'-'+MOPRSuffix);
                  mStoreCard.SetFieldValueAsString('name', MOPRName+' '+mBusOrder.GetFieldValueAsString('Code'));
                  mStoreCard.SetFieldValueAsString('VatRate_ID', '0'+mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].VAT.value_added_tax_percent')+'00X0000');
                  mStorecard.SetFieldValueAsString('StoreCardCategory_id',MOPRCategory);
                  mStoreCard.Save;
                  astorecard_id:=mStoreCard.OID;
                  mstorecard.free;

                end;
                mstorecard_id:=AStoreCard_ID;


            end;
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes', mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes2', mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes3', mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes4', mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));

         //konec noveho dohledavani
          if not(NxIsEmptyOID(mStoreCard_ID)) then begin
          mRORow.SetFieldValueAsInteger('RowType',3);
          mRORow.SetFieldValueAsString('Store_ID',scrGetStore_ID(aOS,'Code',Trim(NxLeft(mXMLHead.getElementAsString('document_number'),2))));
          mrorow.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
          end;
          if NxIsEmptyOID(mStoreCard_ID) then begin
          mRORow.SetFieldValueAsInteger('RowType',2);
          mrorow.SetFieldValueAsString('Text',MOPRName);
           if NxIsBlank(MOPRName) then mrorow.SetFieldValueAsString('Text',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].short_description'));

          end;
          //NxShowSimpleMessage(MOPRName,nil);
          //mRORow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].item_piece')));
          mRORow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].dimensions.width.dim_count'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_piece')));
          mRORow.SetFieldValueAsString('Qunit','ks');
          mrorow.SetFieldValueAsFloat('UnitPrice',0);
          mRORow.setFieldVAlueasfloat('TotalPrice',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].printing_prices.total_price')));



          mRORow.SetFieldValueAsString('Division_id', mBusOrder.GetFieldValueAsString('Division_ID'));
          mRORow.SetFieldValueAsString('BusOrder_id',mBusOrder_id);
          //mRORow.SetFieldValueAsString('VatRate',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].value_added_tax_percent'));
          mRORow.SetFieldValueAsString('VatRate_ID','0'+mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].VAT.value_added_tax_percent')+'00X0000');
          mRORow.SetFieldValueAsString('U_Position',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_number'));
          mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+inttostr(j+1)+'1',4));
          //mRORow.SetFieldValueAsString('U_Sort',NxRight('00'+mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'),3));
          //mRORow.SetFieldValueAsInteger('Posindex',mReceivedOrderRowBO.GetFieldValueAsInteger('Posindex'));
          mRORow.SetFieldValueAsString('X_kod_MOPR',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
          //mRORow.SetFieldValueAsString('U_Poznamka',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].short_description'));
          mRORow.SetFieldValueAsString('U_Poznamka',
          AnsiLeftStr(NxSearchReplace(NxSearchReplace(
          mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].item_text.content_as_string'),
          Chr(13),',',[srAll]),Chr(10),' ',[srAll]),100)
          );
          mRORow.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
                  end;
              end;

              for mIEL:=0 to mXMLHead2.getElementsCountInArray('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
                  if mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].price_representation')='represent_as_unit_price' then begin
                     mRORow:=mRows.AddNewObject;
            AStoreCard_ID:= scrgetStorecardnewMOPR_ID(aOS,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
            if not(NxIsEmptyOID(AStoreCard_ID)) then mstorecard_ID:=AStoreCard_ID;
            if NxIsEmptyOID(astorecard_id) then begin
                MOPRSuffix:=scrgetStorecardnewMOPRsuffix_ID(AOS,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
                MOPRSuffix:=(NxSearchReplace(MOPRSuffix,'"','',[srAll]));
                MOPRIndex:= scrgetStorecardnewMOPRIndex_ID(AOS,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
                MOPRName:= scrgetStorecardnewMOPRName_ID(AOS,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
                MOPRName:=(NxSearchReplace(MOPRName,'"','',[srAll]));
                MOPRCategory:=scrgetStorecardnewMOPRCategory_ID(AOS,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
                AStoreCard_id:=scrGetStoreCard_ID(AOS,'Code',mBusOrder.GetFieldValueAsString('Code')+'-'+MOPRSuffix);
                if NxIsEmptyOID(astorecard_id) and not(NxIsBlank(MOPRSuffix))then begin
                  mStoreCard := AOS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
                  mStoreCard.New;
                  mStoreCard.Prefill;
                  mStoreCard.SetFieldValueAsString('Code',mBusOrder.GetFieldValueAsString('Code')+'-'+MOPRSuffix);
                  mStoreCard.SetFieldValueAsString('name', MOPRName+' '+mBusOrder.GetFieldValueAsString('Code'));
                  mStoreCard.SetFieldValueAsString('VatRate_ID', '0'+mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].VAT.value_added_tax_percent')+'00X0000');
                  mStorecard.SetFieldValueAsString('StoreCardCategory_id',MOPRCategory);
                  mStoreCard.Save;
                  astorecard_id:=mStoreCard.OID;
                  mstorecard.free;

                end;
                mstorecard_id:=AStoreCard_ID;


            end;
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes', mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes2', mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes3', mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes4', mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));

         //konec noveho dohledavani
          if not(NxIsEmptyOID(mStoreCard_ID)) then begin
          mRORow.SetFieldValueAsInteger('RowType',3);
          mRORow.SetFieldValueAsString('Store_ID',scrGetStore_ID(aOS,'Code',Trim(NxLeft(mXMLHead.getElementAsString('document_number'),2))));
          mrorow.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
          end;
          if NxIsEmptyOID(mStoreCard_ID) then begin
          mRORow.SetFieldValueAsInteger('RowType',2);
          mrorow.SetFieldValueAsString('Text',MOPRName);
           if NxIsBlank(MOPRName) then mrorow.SetFieldValueAsString('Text',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].short_description'));

          end;
          //NxShowSimpleMessage(MOPRName,nil);
          mRORow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].printing_quantity.value')));
          mRORow.SetFieldValueAsString('Qunit',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].printing_quantity.unit'));
          mrorow.SetFieldValueAsFloat('UnitPrice',0);
          mRORow.setFieldVAlueasfloat('TotalPrice',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].printing_prices.total_price')));



          mRORow.SetFieldValueAsString('Division_id', mBusOrder.GetFieldValueAsString('Division_ID'));
          mRORow.SetFieldValueAsString('BusOrder_id',mBusOrder_id);
          //mRORow.SetFieldValueAsString('VatRate',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].value_added_tax_percent'));
          mRORow.SetFieldValueAsString('VatRate_ID','0'+mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].VAT.value_added_tax_percent')+'00X0000');
          mRORow.SetFieldValueAsString('U_Position',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_number'));
          mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+inttostr(j+1)+'1',4));
          //mRORow.SetFieldValueAsInteger('Posindex',mReceivedOrderRowBO.GetFieldValueAsInteger('Posindex'));
          mRORow.SetFieldValueAsString('X_kod_MOPR',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
          mRORow.SetFieldValueAsString('U_Poznamka',AnsiLeftStr(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].short_description'),100));
          mRORow.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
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
                     if not((mRORow.GetFieldValueAsString('X_kod_MOPR')='MOPR1202132210') or (mRORow.GetFieldValueAsString('X_kod_MOPR')='MOPR1202132211')) then begin
                         mRORow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.article_item['+inttostr(j)+'].quantity_multiplied_by_piece.value')));
                         mRORow.SetFieldValueAsFloat('U_sellprice', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.article_item['+inttostr(j)+'].printing_prices.item_total_price')));
                         mRORow.SetFieldValueAsFloat('UnitPrice',0);
                         mRORow.SetFieldValueAsFloat('TotalPrice',mRORow.GetFieldValueAsFloat('U_sellprice'));
                      end;
                     if ((mRORow.GetFieldValueAsString('X_kod_MOPR')='MOPR1202132210') or (mRORow.GetFieldValueAsString('X_kod_MOPR')='MOPR1202132211')) then begin
                         mRORow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.article_item['+inttostr(j)+'].printing_quantity.value')));
                         mRORow.SetFieldValueAsString('Qunit',mXMLHead2.getElementAsString('document_items[0].item_list.article_item['+inttostr(j)+'].printing_quantity.unit'));
                         mRORow.SetFieldValueAsFloat('U_sellprice', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.article_item['+inttostr(j)+'].printing_prices.item_total_price')));
                         mRORow.SetFieldValueAsFloat('UnitPrice',0);
                         mRORow.SetFieldValueAsFloat('TotalPrice',mRORow.GetFieldValueAsFloat('U_sellprice'));
                      end;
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
                      if not((mRORow.GetFieldValueAsString('X_kod_MOPR')='MOPR1202132210') or (mRORow.GetFieldValueAsString('X_kod_MOPR')='MOPR1202132211')) then begin
                          mRORow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.referred_item['+inttostr(j)+'].quantity_multiplied_by_piece.value')));
                          mRORow.SetFieldValueAsFloat('U_sellprice', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.referred_item['+inttostr(j)+'].printing_prices.item_total_price')));
                          mRORow.SetFieldValueAsFloat('UnitPrice',0);
                          mRORow.SetFieldValueAsFloat('TotalPrice',mRORow.GetFieldValueAsFloat('U_sellprice'));
                      end;
                      if ((mRORow.GetFieldValueAsString('X_kod_MOPR')='MOPR1202132210') or (mRORow.GetFieldValueAsString('X_kod_MOPR')='MOPR1202132211')) then begin
                          mRORow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.referred_item['+inttostr(j)+'].printing_quantity.value')));
                          mROROW.SetFieldValueAsString('Qunit', mXMLHead2.getElementAsString('document_items[0].item_list.referred_item['+inttostr(j)+'].printing_quantity.unit'));
                          mRORow.SetFieldValueAsFloat('U_sellprice', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.referred_item['+inttostr(j)+'].printing_prices.total_price')));
                          mRORow.SetFieldValueAsFloat('UnitPrice',0);
                          mRORow.SetFieldValueAsFloat('TotalPrice',mRORow.GetFieldValueAsFloat('U_sellprice'));
                      end;
                    end;
                  end;
                end;
              end;
            end;
          end;
        mXMLHead2.free;
        DeleteFile(aDirectory+'\'+mBusOrder.GetFieldValueAsString('Code')+'-fakturace.xml');
       end;
    // konec dohledávání cen z fakturačního reportu
    if  (mXMLHead.getElementsCountInArray('list_of_balances.customer_discount_item')+mXMLHead.getElementsCountInArray('list_of_balances.addition_reduction_item')+mXMLHead.getElementsCountInArray('list_of_balances.delivery_kind_item'))>0 then begin
         SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(AOS),Trim(mXMLHead.getElementAsString('document_number'))+ ' nepovolený typ slevy ', 'Zakázka obsahuje nepovolený typ slevy.', '', 1);
         if NxIsBlank(aDirectory) then aDirectory:=cRootPath02+'klaes\vyroba\exporty\klaes_7\';
         MoveFiles(aDirectory,mXMLHead.getElementAsString('document_number'));
         exit;

    end;
    try
    mROHead.Save;
     SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(aOS) ,mXMLHead.getElementAsString('document_number')+ ' zpracována do Abry', 'Zakázka byla zpracována do Abry (2)', '', 1);
    mROOID:= mROHead.OID;
    except
     SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(aOS) ,mXMLHead.getElementAsString('document_number')+ ' nebyla zpracována do Abry', 'Chyba při ukládání '+#13#10+ExceptionMessage, '', 1);

    end;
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
          if mRORow.GetFieldValueAsFloat('U_SellPrice')=0 then mRORow.SetFieldValueAsFloat('U_CostPrice',0);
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
    //if not(mfirmoffice_id='') then mROHead.SetFieldValueAsString('FirmOffice_ID',mFirmOffice_ID);
    //if NxIsEmptyOID(mFirmOffice_ID) then mROHead.SetFieldValueAsString('FirmOffice_ID',scrFirmOffice_ID(AOS,'Parent_ID',mFirm_ID));
    mROHead.SetFieldValueAsString('FirmOffice_ID',mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'));
    mROhead.SetFieldValueAsString('Docqueue_id','B200000101');
    mROHead.SetFieldValueAsInteger('TotalRounding',257);
    if copy(mXMLHead.getElementAsString('document_number'),1,2)='QL' then mROhead.SetFieldValueAsString('Docqueue_id','1F30000101');
    if copy(mXMLHead.getElementAsString('document_number'),1,2)='YR' then mROhead.SetFieldValueAsString('Docqueue_id','1130000101');
    if copy(mXMLHead.getElementAsString('document_number'),1,2)='SP' then mROhead.SetFieldValueAsString('Docqueue_id','1RA1000101');
    mROhead.setfieldvalueasstring('X_zakazka',mXMLHead.getElementAsString('document_number'));
    {mROHead.SetFieldValueAsFloat('DocumentDiscount',100-(100*(NxIBStrToFloat(mXMLHead.getElementAsString('list_of_balances.amount_net.initial_amount'))/
    NxIBStrToFloat(mXMLHead.getElementAsString('list_of_balances.amount_item_prices.initial_amount')
    ))));}
    //mROHead.SetFieldValueAsFloat('DocumentDiscount',-NxIBStrToFloat(Trim(fce(mHodnoty, 'Sleva 1 v %'))));
    if NxSearch(mXMLHead.getElementAsString('production_beginning.description'),'##',2,0)>0 then mROHead.SetFieldValueAsBoolean('X_nestandart',true);
    mROHead.SetFieldValueAsBoolean('X_express',mbusorder.GetFieldValueAsBoolean('X_express'));
     mRows := mROHead.GetCollectionMonikerForFieldCode(mROHead.GetFieldCode('Rows'));
     mRORow := mRows.AddNewObject;
     mRORow.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
     mRORow.SetFieldValueAsInteger('RowType',0);
     mRORow.SetFieldValueAsString('Division_ID',mDivision_ID);
     mRORow.SetFieldValueAsInteger('Posindex',1);
     mRORow.SetFieldValueAsString('U_Sort','0000');
     mRORow.SetFieldValueAsString('Text','Fakturujeme Vám za zakázku '+mXMLHead.getElementAsString('document_number'));
     mRORow.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
     for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item')-1 do begin
          mDescList:=TStringList.create;
          mRORow:=mRows.AddNewObject;
          mRORow.SetFieldValueAsInteger('RowType',3);
        //mReceivedOrderRowBO.SetFieldValueAsString('Store_ID','1000000101');
          mRORow.SetFieldValueAsString('Store_ID',scrGetStore_ID(aOS,'Code',Trim(NxLeft(mXMLHead.getElementAsString('document_number'),2))));
          mSashCount:= NxCharCount('|',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].technical_informations.propertys.sashsystem1'));
          mSashString:= mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].technical_informations.propertys.sashsystem1');
          mFinalSashString:='';
          aStoreCard_ID:='';
          mCreateCard:=True;
          aSashMOPR_ID:='';
          if NxIsEmptyOID(aSashMOPR_ID) and not(Trim(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].revenue_accounts_key'))='') then
          aSashMOPR_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].revenue_accounts_key'));
          if NxIsEmptyOID(aSashMOPR_ID) and not(Trim(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].technical_informations.propertys.profilesystem1'))='') then
          aSashMOPR_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].technical_informations.propertys.profilesystem1'));
          for mSC:=0 to mSashCount-1 do begin
            mZeroSash:=NxTrapStr(NxTrapStr(mSashString,'|'),'#');
            if not(Trim(mZeroSash)='') then begin
              mFinalSashString:=mFinalSashString+' '+mZeroSash;
              if NxIsEmptyOID(aSashMOPR_ID) then aSashMOPR_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mZeroSash);
              if not(NxIsEmptyOID(aSashMOPR_ID)) then begin
                mSashSCBO:=aos.CreateObject('QFVCIXECTYYOZD50NCRCWB5XH4');
                mSashSCBO.load(aSashMOPR_ID,nil);
                mRORow.SetFieldValueAsString('X_kod_MOPR',mSashSCBO.GetFieldValueAsString('X_KODKlaes'));
                AStoreCard_id:=scrGetStoreCard_ID(AOS,'Code',mBusOrder.GetFieldValueAsString('Code')+'-'+mSashSCBO.GetFieldValueAsString('X_String100'));
                if NxIsEmptyOID(aStorecard_ID) and mCreateCard then begin
                    mStoreCard := AOS.CreateObject(Class_StoreCard);
                    mStoreCard.New;
                    mStoreCard.Prefill;
                    mStoreCard.SetFieldValueAsString('Code',mBusOrder.GetFieldValueAsString('Code')+'-'+mSashSCBO.GetFieldValueAsString('X_String100'));
                    mStoreCard.SetFieldValueAsString('name', mSashSCBO.GetFieldValueAsString('Name')+' '+mBusOrder.GetFieldValueAsString('Code'));
                    mStoreCard.SetFieldValueAsString('VatRate_ID', '0'+mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].value_added_tax_percent')+'00X0000');
                    mStorecard.SetFieldValueAsString('StoreCardCategory_id',mSashSCBO.GetFieldValueAsString('X_StoreCardCategory_ID'));
                    mStoreCard.Save;
                    astorecard_id:=mStoreCard.OID;
                    mstorecard.free;
                    mCreateCard:=false;
                end;
                mSashSCBO.free;
              end;
            end;
          end;
          mROROw.SetFieldValueAsString('X_Sashsystem', mFinalSashString);
          if NxIsEmptyOID(aStorecard_ID) then
          AStoreCard_id:=scrGetStoreCard_ID(AOS,'Code',mBusOrder.GetFieldValueAsString('Code')+'-PLO');

          if NxIsEmptyOID(astorecard_id) then begin
              mStoreCard := AOS.CreateObject(Class_StoreCard);
              mStoreCard.New;
              mStoreCard.Prefill;
              mStoreCard.SetFieldValueAsString('Code',mBusOrder.GetFieldValueAsString('Code')+'-PLO');
              mStoreCard.SetFieldValueAsString('name', 'Okna plastová '+mBusOrder.GetFieldValueAsString('Code'));
              mStoreCard.SetFieldValueAsString('VatRate_ID', '0'+mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].value_added_tax_percent')+'00X0000');
              mStorecard.SetFieldValueAsString('StoreCardCategory_id','1N10000101');
              mStoreCard.Save;
              astorecard_id:=mStoreCard.OID;
              mstorecard.free;

          end;
          mRORow.SetFieldValueAsString('StoreCard_ID', AStoreCard_ID);
          if not(NxIsEmptyOID(mRORow.GetFieldValueAsString('StoreCard_ID'))) then begin
            if AnsiRightStr(mRORow.GetFieldValueAsString('StoreCard_ID.Code'),3)='PLO' then mRORow.SetFieldValueAsString('X_kod_MOPR','OKNO');
          end;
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
              if not(NxIsEmptyOID(mRORow.GetFieldValueAsString('StoreCard_ID'))) then begin
              if (mRORow.GetFieldValueAsInteger('RowType')=3) and ((AnsiRightStr(mRORow.GetFieldValueAsString('StoreCard_ID.Code'),3)='PLO') or (AnsiRightStr(mRORow.GetFieldValueAsString('StoreCard_ID.Code'),3)='PLV') or (AnsiRightStr(mRORow.GetFieldValueAsString('StoreCard_ID.Code'),3)='PLD') or (AnsiRightStr(mRORow.GetFieldValueAsString('StoreCard_ID.Code'),3)='PLS') or (AnsiRightStr(mRORow.GetFieldValueAsString('StoreCard_ID.Code'),3)='PLB') or (AnsiRightStr(mRORow.GetFieldValueAsString('StoreCard_ID.Code'),3)='PLM') or (AnsiRightStr(mRORow.GetFieldValueAsString('StoreCard_ID.Code'),3)='HST')) then begin
              if not(nxisblank(mParRow.ParamByName('Skupina').AsString)) then mRORow.SetFieldValueAsString('U_Poznamka', AnsiLeftStr(mRORow.GetFieldValueAsString('U_Poznamka')+'Systém: '+mParRow.ParamByName('Skupina').AsString,100));
              if not(nxisblank(mParRow.ParamByName('RamSystem').AsString)) then mRORow.SetFieldValueAsString('U_Poznamka',AnsiLeftStr(mRORow.GetFieldValueAsString('U_Poznamka')+', Rám: '+mParRow.ParamByName('RamSystem').AsString,100));
              if not(nxisblank(mParRow.ParamByName('barvaname').AsString)) then mRORow.SetFieldValueAsString('U_Poznamka',AnsiLeftStr(mRORow.GetFieldValueAsString('U_Poznamka')+', Barva: '+mParRow.ParamByName('barvaname').AsString,100));
              end;
              end;
              mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+IntToStr(i),3)+'0');
              //NxScriptingLog.WriteEvent(logInfo, 'Index '+IntToStr(i)+' Pozice'+mParRow.ParamByName('Position2').AsString+' ItemNumberInternal:'+mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number'));
             end;
           end;
          //mReceivedOrderRowBO.SetFieldValueAsString('StoreCard_ID', scrGetStoreCardRel2_ID(OS, mbusOrder.GetFieldValueAsString('Division_ID')));
          mRORow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_piece')));
          //mRORow.setFieldVAlueasfloat('UnitPrice',NxRoundByValue(NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_price')),1,1));
          mRORow.setFieldVAlueasfloat('U_CostPrice',NxIBStrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_primary_cost'),'.',',',[srAll])));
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

          if mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
            for mAL:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
              mRORow.SetFieldValueAsFloat('UnitPrice',mRORow.GetFieldValueAsFloat('UnitPrice')+
              NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_piece'))*
              NxRound(NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_price'))
              *NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.value')),ctArithmetic)
               );
              if not(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_price_representation')='represent_as_unit_price') then begin
                   mRORow.SetFieldValueAsFloat('U_CostPrice',mRORow.GetFieldValueAsFloat('U_CostPrice')+NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_primary_cost')));
               if mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].follow-on_accessory_list.follow-on_accessory_item')>0 then begin
                for mFAL:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].follow-on_accessory_list.follow-on_accessory_item')-1 do begin
                  mRORow.SetFieldValueAsFloat('U_CostPrice',mRORow.GetFieldValueAsFloat('U_CostPrice')+NxIbStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].follow-on_accessory_list.follow-on_accessory_item['+inttostr(mFAL)+'].item_primary_cost')));
                end;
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
               mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+IntToStr(i),3)+'0');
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
          mRORow.SetFieldValueAsString('U_Poznamka',AnsiLeftStr(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].short_description'),100));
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
               mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+IntToStr(i),3)+'0');
               //NxScriptingLog.WriteEvent(logInfo, 'Index '+IntToStr(i)+' Pozice'+mParRow.ParamByName('Position2').AsString+' ItemNumberInternal:'+mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'));
             end;
           end;



          mRORow.SetFieldValueAsString('Division_id', mBusOrder.GetFieldValueAsString('Division_ID'));
          mRORow.SetFieldValueAsString('BusOrder_id',mBusOrder_id);
          //mRORow.SetFieldValueAsString('VatRate',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].value_added_tax_percent'));
          mRORow.SetFieldValueAsString('VatRate_ID','0'+mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].value_added_tax_percent')+'00X0000');
          mRORow.SetFieldValueAsString('U_Position',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'));
          //mRORow.SetFieldValueAsString('U_Sort',NxRight('00'+mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number_internal'),3));
          mRORow.SetFieldValueAsString('U_Poznamka',AnsiLeftStr(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].short_description'),130));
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
         SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(AOS),Trim(mXMLHead.getElementAsString('document_number'))+ ' neplatné datum výroby ', 'Zakázka obsahuje neplatné datum výroby, opravte datum v Klaesu a znovu vytiskněte.', '', 1);
         if NxIsBlank(aDirectory) then aDirectory:=cRootPath02+'klaes\vyroba\exporty\klaes_7\';
         MoveFiles(aDirectory,mXMLHead.getElementAsString('document_number'));
         exit;

       end;
    // konec slev
    //mROHead.SetFieldValueAsString('Description','smlouva obchod '+ FloatToStr(NxIBStrToFloat(mXMLHead.getElementAsString('list_of_balances.amount_for_payment.final_amount'))) + ' Kč');
    mROHead.SetFieldValueAsString('Description', 'Smlouva obchod');
    mROHead.SetFieldValueAsString('ExternalNumber',mBusOrder.GetFieldValueAsString('X_InternalIdentification'));
    if mBusOrder.GetFieldValueAsInteger('X_typ_zakazky')=3 then mROHead.SetFieldValueAsString('Description','smlouva servis');
    //dohledání cen z fakturačního reportu
     if  (mBusOrder.GetFieldValueAsString('X_stav')='3100000101') then begin
        mXMLHead2:=TNxScriptingXMLWrapper.Create;
        //mXMLHead2.loadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'-fakturace.xml');
        mXMLHead2.loadFromFile(aDirectory+'\'+mBusOrder.GetFieldValueAsString('Code')+'-fakturace.xml');
        NxScriptingLog.WriteEvent(logInfo, 'načetl jsem soubor '+aDirectory+'\'+mBusOrder.GetFieldValueAsString('Code')+'-fakturace.xml');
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
                    if  ElementExists(mXMLHead2, 'document_items[0].item_list.construction_item['+inttostr(j)+'].printing_prices.unit_price') then
                    begin
                      mRORow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].quantity_multiplied_by_piece.value')));
                      mRORow.SetFieldValueAsFloat('U_sellprice', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].printing_prices.unit_price')));
                      mRORow.SetFieldValueAsFloat('UnitPrice',mRORow.GetFieldValueAsFloat('U_sellprice'));
                    end;
                  end;
                end;
              end;
              //item extension list

              for mIEL:=0 to mXMLHead2.getElementsCountInArray('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item')-1 do begin
                  if mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].price_representation')='represent_as_unit_price' then begin
                 NxScriptingLog.WriteEvent(logInfo,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
                     mRORow:=mRows.AddNewObject;
            AStoreCard_ID:= scrgetStorecardnewMOPR_ID(aOS,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
            if not(NxIsEmptyOID(AStoreCard_ID)) then mstorecard_ID:=AStoreCard_ID;
            if NxIsEmptyOID(astorecard_id) then begin
                MOPRSuffix:=scrgetStorecardnewMOPRsuffix_ID(AOS,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
                MOPRSuffix:=(NxSearchReplace(MOPRSuffix,'"','',[srAll]));
                MOPRIndex:= scrgetStorecardnewMOPRIndex_ID(AOS,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
                MOPRName:= scrgetStorecardnewMOPRName_ID(AOS,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
                MOPRName:=(NxSearchReplace(MOPRName,'"','',[srAll]));
                MOPRCategory:=scrgetStorecardnewMOPRCategory_ID(AOS,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
                AStoreCard_id:=scrGetStoreCard_ID(AOS,'Code',mBusOrder.GetFieldValueAsString('Code')+'-'+MOPRSuffix);
                if NxIsEmptyOID(astorecard_id) and not(NxIsBlank(MOPRSuffix))then begin
                  mStoreCard := AOS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
                  mStoreCard.New;
                  mStoreCard.Prefill;
                  mStoreCard.SetFieldValueAsString('Code',mBusOrder.GetFieldValueAsString('Code')+'-'+MOPRSuffix);
                  mStoreCard.SetFieldValueAsString('name', MOPRName+' '+mBusOrder.GetFieldValueAsString('Code'));
                  mStoreCard.SetFieldValueAsString('VatRate_ID', '0'+mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].VAT.value_added_tax_percent')+'00X0000');
                  mStorecard.SetFieldValueAsString('StoreCardCategory_id',MOPRCategory);
                  mStoreCard.Save;
                  astorecard_id:=mStoreCard.OID;
                  mstorecard.free;

                end;
                mstorecard_id:=AStoreCard_ID;


            end;
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes', mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes2', mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes3', mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes4', mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));

         //konec noveho dohledavani
          if not(NxIsEmptyOID(mStoreCard_ID)) then begin
          mRORow.SetFieldValueAsInteger('RowType',3);
          mRORow.SetFieldValueAsString('Store_ID',scrGetStore_ID(aOS,'Code',Trim(NxLeft(mXMLHead.getElementAsString('document_number'),2))));
          mrorow.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
          end;
          if NxIsEmptyOID(mStoreCard_ID) then begin
          mRORow.SetFieldValueAsInteger('RowType',2);
          mrorow.SetFieldValueAsString('Text',MOPRName);
           if NxIsBlank(MOPRName) then mrorow.SetFieldValueAsString('Text',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].short_description'));

          end;
          //NxShowSimpleMessage(MOPRName,nil);
          //mRORow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].item_piece')));
          mRORow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].dimensions.width.dim_count'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_piece')));
          mRORow.SetFieldValueAsString('Qunit','ks');
          mrorow.SetFieldValueAsFloat('UnitPrice',0);
          mRORow.setFieldVAlueasfloat('TotalPrice',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].printing_prices.total_price')));



          mRORow.SetFieldValueAsString('Division_id', mBusOrder.GetFieldValueAsString('Division_ID'));
          mRORow.SetFieldValueAsString('BusOrder_id',mBusOrder_id);
          //mRORow.SetFieldValueAsString('VatRate',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].value_added_tax_percent'));
          mRORow.SetFieldValueAsString('VatRate_ID','0'+mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].VAT.value_added_tax_percent')+'00X0000');
          mRORow.SetFieldValueAsString('U_Position',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_number'));
          mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+inttostr(j+1)+'1',4));
          //mRORow.SetFieldValueAsString('U_Sort',NxRight('00'+mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'),3));
          //mRORow.SetFieldValueAsInteger('Posindex',mReceivedOrderRowBO.GetFieldValueAsInteger('Posindex'));
          mRORow.SetFieldValueAsString('X_kod_MOPR',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
          //mRORow.SetFieldValueAsString('U_Poznamka',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].short_description'));
          mRORow.SetFieldValueAsString('U_Poznamka',
          AnsiLeftStr(NxSearchReplace(NxSearchReplace(
          mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].item_text.content_as_string'),
          Chr(13),',',[srAll]),Chr(10),' ',[srAll]),100)
          );
          mRORow.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
          mROROw.SetFieldValueAsString('X_Sashsystem',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].technical_informations.propertys.sashsystem1')+'  ###'+IntToStr(NxCharCount('|',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].technical_informations.propertys.sashsystem1'))));
                  end;
              end;

              for mIEL:=0 to mXMLHead2.getElementsCountInArray('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
                  if mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].price_representation')='represent_as_unit_price' then begin
                     mRORow:=mRows.AddNewObject;
            AStoreCard_ID:= scrgetStorecardnewMOPR_ID(aOS,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
            if not(NxIsEmptyOID(AStoreCard_ID)) then mstorecard_ID:=AStoreCard_ID;
            if NxIsEmptyOID(astorecard_id) then begin
                MOPRSuffix:=scrgetStorecardnewMOPRsuffix_ID(AOS,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
                MOPRSuffix:=(NxSearchReplace(MOPRSuffix,'"','',[srAll]));
                MOPRIndex:= scrgetStorecardnewMOPRIndex_ID(AOS,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
                MOPRName:= scrgetStorecardnewMOPRName_ID(AOS,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
                MOPRName:=(NxSearchReplace(MOPRName,'"','',[srAll]));
                MOPRCategory:=scrgetStorecardnewMOPRCategory_ID(AOS,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
                AStoreCard_id:=scrGetStoreCard_ID(AOS,'Code',mBusOrder.GetFieldValueAsString('Code')+'-'+MOPRSuffix);
                if NxIsEmptyOID(astorecard_id) and not(NxIsBlank(MOPRSuffix))then begin
                  mStoreCard := AOS.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
                  mStoreCard.New;
                  mStoreCard.Prefill;
                  mStoreCard.SetFieldValueAsString('Code',mBusOrder.GetFieldValueAsString('Code')+'-'+MOPRSuffix);
                  mStoreCard.SetFieldValueAsString('name', MOPRName+' '+mBusOrder.GetFieldValueAsString('Code'));
                  mStoreCard.SetFieldValueAsString('VatRate_ID', '0'+mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].VAT.value_added_tax_percent')+'00X0000');
                  mStorecard.SetFieldValueAsString('StoreCardCategory_id',MOPRCategory);
                  mStoreCard.Save;
                  astorecard_id:=mStoreCard.OID;
                  mstorecard.free;

                end;
                mstorecard_id:=AStoreCard_ID;


            end;
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes', mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes2', mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes3', mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
          if NxIsEmptyOID(mStoreCard_id) then mStoreCard_ID := scrGetStoreCard_ID(aOS, 'X_Klaes4', mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));

         //konec noveho dohledavani
          if not(NxIsEmptyOID(mStoreCard_ID)) then begin
          mRORow.SetFieldValueAsInteger('RowType',3);
          mRORow.SetFieldValueAsString('Store_ID',scrGetStore_ID(aOS,'Code',Trim(NxLeft(mXMLHead.getElementAsString('document_number'),2))));
          mrorow.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
          end;
          if NxIsEmptyOID(mStoreCard_ID) then begin
          mRORow.SetFieldValueAsInteger('RowType',2);
          mrorow.SetFieldValueAsString('Text',MOPRName);
           if NxIsBlank(MOPRName) then mrorow.SetFieldValueAsString('Text',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].short_description'));

          end;
          //NxShowSimpleMessage(MOPRName,nil);
          mRORow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].printing_quantity.value')));
          mRORow.SetFieldValueAsString('Qunit',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].printing_quantity.unit'));
          mrorow.SetFieldValueAsFloat('UnitPrice',0);
          mRORow.setFieldVAlueasfloat('TotalPrice',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].printing_prices.total_price')));



          mRORow.SetFieldValueAsString('Division_id', mBusOrder.GetFieldValueAsString('Division_ID'));
          mRORow.SetFieldValueAsString('BusOrder_id',mBusOrder_id);
          //mRORow.SetFieldValueAsString('VatRate',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].value_added_tax_percent'));
          mRORow.SetFieldValueAsString('VatRate_ID','0'+mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].VAT.value_added_tax_percent')+'00X0000');
          mRORow.SetFieldValueAsString('U_Position',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_number'));
          mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+inttostr(j+1)+'1',4));
          //mRORow.SetFieldValueAsInteger('Posindex',mReceivedOrderRowBO.GetFieldValueAsInteger('Posindex'));
          mRORow.SetFieldValueAsString('X_kod_MOPR',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
          mRORow.SetFieldValueAsString('U_Poznamka',AnsiLeftStr(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].short_description'),130));
          mRORow.SetFieldValueAsDateTime('DeliveryDate$date',mBusOrder.GetFieldValueAsDateTime('PlannedEndDate$date'));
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
                     if not((mRORow.GetFieldValueAsString('X_kod_MOPR')='MOPR1202132210') or (mRORow.GetFieldValueAsString('X_kod_MOPR')='MOPR1202132211')) then begin
                         mRORow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.article_item['+inttostr(j)+'].quantity_multiplied_by_piece.value')));
                         mRORow.SetFieldValueAsFloat('U_sellprice', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.article_item['+inttostr(j)+'].printing_prices.item_total_price')));
                         mRORow.SetFieldValueAsFloat('UnitPrice',0);
                         mRORow.SetFieldValueAsFloat('TotalPrice',mRORow.GetFieldValueAsFloat('U_sellprice'));
                      end;
                     if ((mRORow.GetFieldValueAsString('X_kod_MOPR')='MOPR1202132210') or (mRORow.GetFieldValueAsString('X_kod_MOPR')='MOPR1202132211')) then begin
                         mRORow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.article_item['+inttostr(j)+'].printing_quantity.value')));
                         mRORow.SetFieldValueAsString('Qunit',mXMLHead2.getElementAsString('document_items[0].item_list.article_item['+inttostr(j)+'].printing_quantity.unit'));
                         mRORow.SetFieldValueAsFloat('U_sellprice', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.article_item['+inttostr(j)+'].printing_prices.item_total_price')));
                         mRORow.SetFieldValueAsFloat('UnitPrice',0);
                         mRORow.SetFieldValueAsFloat('TotalPrice',mRORow.GetFieldValueAsFloat('U_sellprice'));
                      end;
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
                      if not((mRORow.GetFieldValueAsString('X_kod_MOPR')='MOPR1202132210') or (mRORow.GetFieldValueAsString('X_kod_MOPR')='MOPR1202132211')) then begin
                          mRORow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.referred_item['+inttostr(j)+'].quantity_multiplied_by_piece.value')));
                          mRORow.SetFieldValueAsFloat('U_sellprice', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.referred_item['+inttostr(j)+'].printing_prices.item_total_price')));
                          mRORow.SetFieldValueAsFloat('UnitPrice',0);
                          mRORow.SetFieldValueAsFloat('TotalPrice',mRORow.GetFieldValueAsFloat('U_sellprice'));
                      end;
                      if ((mRORow.GetFieldValueAsString('X_kod_MOPR')='MOPR1202132210') or (mRORow.GetFieldValueAsString('X_kod_MOPR')='MOPR1202132211')) then begin
                          mRORow.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.referred_item['+inttostr(j)+'].printing_quantity.value')));
                          mROROW.SetFieldValueAsString('Qunit', mXMLHead2.getElementAsString('document_items[0].item_list.referred_item['+inttostr(j)+'].printing_quantity.unit'));
                          mRORow.SetFieldValueAsFloat('U_sellprice', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.referred_item['+inttostr(j)+'].printing_prices.total_price')));
                          mRORow.SetFieldValueAsFloat('UnitPrice',0);
                          mRORow.SetFieldValueAsFloat('TotalPrice',mRORow.GetFieldValueAsFloat('U_sellprice'));
                      end;
                    end;
                  end;
                end;
              end;
            end;
          end;
        mXMLHead2.free;
        DeleteFile(aDirectory+'\'+mBusOrder.GetFieldValueAsString('Code')+'-fakturace.xml');
       end;
    // konec dohledávání cen z fakturačního reportu
    for j:=0 to mRows.Count-1 do begin
     mRORow:=mRows.BusinessObject[j];
     NxScriptingLog.WriteEvent(logInfo,IntToStr(mRORow.GetFieldValueAsInteger('RowType')));
     // generování emailu
              if  (mRORow.GetFieldValueAsFloat('Quantity')=0) and (mRORow.GetFieldValueAsInteger('RowType') in [2,3]) then begin
                 if not(NxIsBlank(mBusOrder.GetFieldValueAsString('Division_ID.X_mail_notifikace_zak'))) then mTo:=mBusOrder.GetFieldValueAsString('Division_ID.X_mail_notifikace_zak') else
                 mto:= mBusOrder.GetFieldValueAsString('Division_ID.Address_ID.Email');
                 mMOPREmail:=scrEmailZERO(aOS);
                 NxScriptingLog.WriteEvent(logInfo,'MTO: '+mto);
                 NxScriptingLog.WriteEvent(logInfo,'mmopr: '+mMOPREmail);

                 SendMail('isabra@vpo.cz', mto,'',mMOPREmail,'Zakázka '+mBusOrder.GetFieldValueAsString('Code')+ ' obsahuje nulové množstí','Zakázka obsahuje nulové množství','', 1);
                 SendInternalMail(AOS, 'marek.salava@abra.eu',mTO,'',
                         'Zakázka '+mBusOrder.GetFieldValueAsString('Code')+ ' obsahuje nulové množstí',
                         'Zakázka obsahuje nulové množství',
                         'Přílohy',mROHead.GetFieldValueAsString('Firm_ID'),mBusOrder.GetFieldValueAsString('Division_ID'),mBusOrder.OID);
              end;
     // konec generování emailu

    end;
    mROHead.Save;
    mROOID:= mROHead.OID;
    //mO := TNxHeaderBusinessObject(mROHead);

    if mROHead.Validated then begin
     SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(aOS) ,mXMLHead.getElementAsString('document_number')+ ' zpracována do Abry', 'Zakázka byla zpracována do Abry (3)', '', 1);
     mMailSend:=True;
    end;

    mROHead.Free;
    //řazení

     if not(NxIsEmptyOID(mROOID)) then begin
        mROHead:=AOS.CreateObject(Class_ReceivedOrder);
        mrohead.Load(mROOID,nil);
        if not(mFirm_ID=mrohead.GetFieldValueAsString('Firm_ID')) then mROHead.SetFieldValueAsString('Firm_ID',mFirm_ID);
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
          if mRORow.GetFieldValueAsFloat('U_SellPrice')=0 then mRORow.SetFieldValueAsFloat('U_CostPrice',0);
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
         aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));

         if aPromennaRada='' then aPromennaRada:=NxSearchReplace(scrGetMOPR_Rada(AOS,'ID',aPromenna_ID),'"','',[srAll]);
         if aPromennaRada='D' then aPromennaRada:='';

      end;

      end;
      mActivity_id:=scrGetActivity_ID(AOS,'1000000101','1000000101','1000000101',mBusOrder_id);
      if not(mBusOrder.GetFieldValueAsString('X_Stav')='2100000101') then begin
       if NxIsEmptyOID(mActivity_id) then mActivity_id:=scrGetActivity_ID(AOS,'1000000101','1000000101','1910000101',mBusOrder_id);
      end;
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
         //mHead.SetFieldValueAsString('Description','Plán montáže pro zakázku '+ trim(mBO_Code));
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
      if aPromennaRada='MR' then begin
         //mHead.SetFieldValueAsString('Description','Plán montáže pro zakázku '+ trim(mBO_Code));
         mHead.SetFieldValueAsString('ActivityArea_ID','1000000101');
         mHead.SetFieldValueAsString('ActivityType_ID','1000000101');
         mHead.SetFieldValueAsString('ActQueue_id','1910000101');
      end;
      if aPromennaRada='PS' then begin
         //mHead.SetFieldValueAsString('Description','Placený servis pro zakázku '+ trim(mBO_Code));
         mHead.SetFieldValueAsString('ActivityArea_ID','1000000101');
         mHead.SetFieldValueAsString('ActivityType_ID','1100000101');
         mHead.SetFieldValueAsString('ActQueue_id','1400000101');
      end;
      mHead.SetFieldValueAsString('SolverRole_id','1N00000101');
      mhead.SetFieldValueAsString('BusOrder_ID',mbusOrder_ID);
      mHead.SetFieldValueAsString('X_InternalIdentification',mHead.GetFieldValueAsString('BusOrder_ID.X_InternalIdentification'));
      mHead.SetFieldValueAsString('X_ExternalIdentification',mHead.GetFieldValueAsString('BusOrder_ID.X_ExternalIdentification'));
      mHead.SetFieldValueAsDateTime('SheduledStart$DATE', mbusorder.GetFieldValueAsDateTime('PlannedEndDate$date')+7+(8/24));
      mHead.SetFieldValueAsDateTime('RealStart$DATE', mbusorder.GetFieldValueAsDateTime('PlannedEndDate$date')+7+(8/24));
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
      mWorkCode:='';
      mDurationHours:=0;
      mHead.SetFieldValueAsString('Subject', mBO_Code+', '+mBusOrder.GetFieldValueAsString('Firm_ID.ResidenceAddress_id.City'));
      MHEAD.SetFieldValueAsBoolean('X_express',mBusOrder.GetFieldValueAsBoolean('X_express'));
      for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].article_item')-1 do begin
         if mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')=0 then begin
          aPromenna_id:='';
          mMOPRCode:='';
          mMOPRCode:= mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal');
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
               mRelMOPR.SetFieldValueAsString('U_popis',AnsiLeftStr(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].short_description'),100));
               mRelMOPR.SetFieldValueAsString('U_Qunit',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_quantity.unit'));
               mRelMOPR.SetFieldValueAsString('U_position',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number'));
               mRelMOPR.SetFieldValueAsString('X_PosIndex',GetSortPosition(AOS,mBusOrder.OID,mRelMOPR.GetFieldValueAsString('U_Position'),mMOPRCode));
               mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
               if NxSearch(mWorkCode,mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_CodeForActivity'),[srAll],0)=0 then mWorkCode:=mWorkCode+mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_CodeForActivity');
               mDurationHours:=mDurationHours+(mRelMOPR.GetFieldValueAsFloat('X_MOPR_ID.X_NormoHodiny')*mRelMOPR.GetFieldValueAsFloat('U_Quantity'));
               if mRelMOPR.GetFieldValueAsBoolean('X_MOPR_ID.X_CopyFile') then begin
                  mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_Firm_ID'));
                  mhead.setfieldvalueasstring('FirmOffice_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_FirmOffice_ID'));

               end;

               if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) and ((mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') or (mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='M')) then mRelMOPR.Save;
               mRelMOPR.Free;
          end;
        end;
        mMOPRFound:=False;
         if mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
          for mAL:=0 to  mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
          aPromenna_id:='';
          mMOPRCode:='';
          mMOPRCode:= mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal');
          //aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
          aPromenna_ID:=scrGetMOPR2_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
          NxScriptingLog.WriteEvent(logInfo, mhead.DisplayName+'articleitem promenna_ID : '+aPromenna_ID+' klaes'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
          if not(NxIsEmptyOID(aPromenna_ID)) then begin
               mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
               mRelMOPR.New;
               mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
               mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
               mRelMOPR.SetFieldValueAsString('Code', mHead.GetFieldValueAsString('BusOrder_ID.Code'));
               mRelMOPR.SetFieldValueAsString('Name', mHead.DisplayName);
               mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.value'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_piece')));
               mRelMOPR.SetFieldValueAsString('U_popis',AnsiLeftStr(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].short_description'),100));
               mRelMOPR.SetFieldValueAsString('U_Qunit',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.unit'));
               mRelMOPR.SetFieldValueAsString('U_position',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number'));
               mRelMOPR.SetFieldValueAsString('X_PosIndex',GetSortPosition(AOS,mBusOrder.OID,mRelMOPR.GetFieldValueAsString('U_Position'),mMOPRCode));
               mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
               if NxSearch(mWorkCode,mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_CodeForActivity'),[srAll],0)=0 then mWorkCode:=mWorkCode+mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_CodeForActivity');
               mDurationHours:=mDurationHours+(mRelMOPR.GetFieldValueAsFloat('X_MOPR_ID.X_NormoHodiny')*mRelMOPR.GetFieldValueAsFloat('U_Quantity'));
               if mRelMOPR.GetFieldValueAsBoolean('X_MOPR_ID.X_CopyFile') then begin
                  mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_Firm_ID'));
                  mhead.setfieldvalueasstring('FirmOffice_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_FirmOffice_ID'));

               end;
               mMOPRFound:=True;
               if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) and ((mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') or (mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='M')) then mRelMOPR.Save;
               mRelMOPR.Free;
           end;
           if not(mMOPRFound) and (mAL=mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')-1) then begin
              aPromenna_id:='';
              mMOPRCode:='';
              mMOPRCode:=mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal');
              //aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
              aPromenna_ID:=scrGetMOPR2_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
              NxScriptingLog.WriteEvent(logInfo, mhead.DisplayName+'Zkouším vložit parapet promenna_ID : '+aPromenna_ID+' klaes'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
              if not(NxIsEmptyOID(aPromenna_ID)) then begin
                   mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
                   mRelMOPR.New;
                   mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
                   mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
                   mRelMOPR.SetFieldValueAsString('Code', mHead.GetFieldValueAsString('BusOrder_ID.Code'));
                   mRelMOPR.SetFieldValueAsString('Name', mHead.DisplayName);
                   mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_piece')));
                   mRelMOPR.SetFieldValueAsString('U_popis',AnsiLeftStr(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].short_description'),100));
                   mRelMOPR.SetFieldValueAsString('U_Qunit','ks');//mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_quantity.unit'));
                   mRelMOPR.SetFieldValueAsString('U_position',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number'));
                   mRelMOPR.SetFieldValueAsString('X_PosIndex',GetSortPosition(AOS,mBusOrder.OID,mRelMOPR.GetFieldValueAsString('U_Position'),mMOPRCode));
                   mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
                   if NxSearch(mWorkCode,mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_CodeForActivity'),[srAll],0)=0 then mWorkCode:=mWorkCode+mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_CodeForActivity');
                   mDurationHours:=mDurationHours+(mRelMOPR.GetFieldValueAsFloat('X_MOPR_ID.X_NormoHodiny')*mRelMOPR.GetFieldValueAsFloat('U_Quantity'));
                   if mRelMOPR.GetFieldValueAsBoolean('X_MOPR_ID.X_CopyFile') then begin
                      mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_Firm_ID'));
                      mhead.setfieldvalueasstring('FirmOffice_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_FirmOffice_ID'));

                   end;
                   NxScriptingLog.WriteEvent(logInfo, 'chci uložit s množstvím '+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_piece'));
                   if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) and ((mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') or (mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='M')) then mRelMOPR.Save;
                   mRelMOPR.Free;
              end;

           end;
          end;
         end;
       end;

       for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].referred_item')-1 do begin



        mMOPRFound:=false;
        if mXMLHead.getElementsCountInArray('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
        for mAL:=0 to  mXMLHead.getElementsCountInArray('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
          aPromenna_id:='';
          mMOPRCode:='';
          mMOPRCode:=mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal');
          //aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
          aPromenna_ID:=scrGetMOPR2_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
          if not(NxIsEmptyOID(aPromenna_ID)) then begin
               mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
               mRelMOPR.New;
               mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
               mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
               mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.value'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_piece')));
               mRelMOPR.SetFieldValueAsString('U_popis',AnsiLeftStr(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].short_description'),100));
               mRelMOPR.SetFieldValueAsString('U_Qunit',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.unit'));
               mRelMOPR.SetFieldValueAsString('U_position',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'));
               mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
               mRelMOPR.SetFieldValueAsString('X_PosIndex',GetSortPosition(AOS,mBusOrder.OID,mRelMOPR.GetFieldValueAsString('U_Position'),mMOPRCode));
               if NxSearch(mWorkCode,mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_CodeForActivity'),[srAll],0)=0 then mWorkCode:=mWorkCode+mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_CodeForActivity');
               mDurationHours:=mDurationHours+(mRelMOPR.GetFieldValueAsFloat('X_MOPR_ID.X_NormoHodiny')*mRelMOPR.GetFieldValueAsFloat('U_Quantity'));
               if mRelMOPR.GetFieldValueAsBoolean('X_MOPR_ID.X_CopyFile') then begin
                  mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_Firm_ID'));
                  mhead.setfieldvalueasstring('FirmOffice_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_FirmOffice_ID'));

               end;
               mMOPRFound:=true;
               if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) and not(mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') then mRelMOPR.Save;
               mRelMOPR.Free;
          end;
          if not(mMOPRFound) and (mAL=mXMLHead.getElementsCountInArray('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item')-1) then begin
              aPromenna_id:='';
              mMOPRCode:='';
              mmoprcode:=mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal');
              //aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
              aPromenna_ID:=scrGetMOPR2_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
              if not(NxIsEmptyOID(aPromenna_ID)) then begin
                   mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
                   mRelMOPR.New;
                   mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
                   mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
                   mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_piece')));
                   mRelMOPR.SetFieldValueAsString('U_popis',AnsiLeftStr(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].short_description'),100));
                   mRelMOPR.SetFieldValueAsString('U_Qunit','ks');//mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_quantity.unit'));
                   mRelMOPR.SetFieldValueAsString('U_position',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'));
                   mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
                   mRelMOPR.SetFieldValueAsString('X_PosIndex',GetSortPosition(AOS,mBusOrder.OID,mRelMOPR.GetFieldValueAsString('U_Position'),mMOPRCode));
                   if NxSearch(mWorkCode,mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_CodeForActivity'),[srAll],0)=0 then mWorkCode:=mWorkCode+mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_CodeForActivity');
                   mDurationHours:=mDurationHours+(mRelMOPR.GetFieldValueAsFloat('X_MOPR_ID.X_NormoHodiny')*mRelMOPR.GetFieldValueAsFloat('U_Quantity'));
                   if mRelMOPR.GetFieldValueAsBoolean('X_MOPR_ID.X_CopyFile') then begin
                      mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_Firm_ID'));
                      mhead.setfieldvalueasstring('FirmOffice_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_FirmOffice_ID'));

                   end;

                   if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) and not(mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') then mRelMOPR.Save;
                   mRelMOPR.Free;
              end;


          end;
         end;
       end;
       if mXMLHead.getElementsCountInArray('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item')=0 then begin
          aPromenna_id:='';
          mMOPRCode:='';
          mMOPRCode:=mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal');
          //aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
          aPromenna_ID:=scrGetMOPR2_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
          if not(NxIsEmptyOID(aPromenna_ID)) then begin
               mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
               mRelMOPR.New;
               mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
               mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
               mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_quantity.value'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_piece')));
               mRelMOPR.SetFieldValueAsString('U_popis',AnsiLeftStr(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].short_description'),100));
               mRelMOPR.SetFieldValueAsString('U_Qunit',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_quantity.unit'));
               mRelMOPR.SetFieldValueAsString('U_position',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'));
               mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
               mRelMOPR.SetFieldValueAsString('X_PosIndex',GetSortPosition(AOS,mBusOrder.OID,mRelMOPR.GetFieldValueAsString('U_Position'),mMOPRCode));
               if NxSearch(mWorkCode,mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_CodeForActivity'),[srAll],0)=0 then mWorkCode:=mWorkCode+mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_CodeForActivity');
               mDurationHours:=mDurationHours+(mRelMOPR.GetFieldValueAsFloat('X_MOPR_ID.X_NormoHodiny')*mRelMOPR.GetFieldValueAsFloat('U_Quantity'));
               if mRelMOPR.GetFieldValueAsBoolean('X_MOPR_ID.X_CopyFile') then begin
                  mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_Firm_ID'));
                  mhead.setfieldvalueasstring('FirmOffice_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_FirmOffice_ID'));

               end;

               if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) and not(mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') then mRelMOPR.Save;
               mRelMOPR.Free;
          end;

        end;
       end;
       for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item')-1 do begin
            if mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
              for mAL:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
                 if mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_price_representation')='represent_as_unit_price' then begin
                    aPromenna_id:='';
                    mMOPRCode:='';
                    mMOPRCode:=mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal');
                    //aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
                    aPromenna_ID:=scrGetMOPR2_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
                    if not(NxIsEmptyOID(aPromenna_ID)) then begin
                         mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
                         mRelMOPR.New;
                         mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
                         mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
                         mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].dimensions.width.dim_count'))
                                                        *NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_piece')));
                         mRelMOPR.SetFieldValueAsString('U_popis',AnsiLeftStr(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].short_description'),100));
                         mRelMOPR.SetFieldValueAsString('U_Qunit','ks');
                         mRelMOPR.SetFieldValueAsString('U_position',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number'));
                         mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
                         mRelMOPR.SetFieldValueAsString('X_PosIndex',GetSortPosition(AOS,mBusOrder.OID,mRelMOPR.GetFieldValueAsString('U_Position'),mMOPRCode));
                         if NxSearch(mWorkCode,mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_CodeForActivity'),[srAll],0)=0 then mWorkCode:=mWorkCode+mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_CodeForActivity');
                         mDurationHours:=mDurationHours+(mRelMOPR.GetFieldValueAsFloat('X_MOPR_ID.X_NormoHodiny')*mRelMOPR.GetFieldValueAsFloat('U_Quantity'));

                         if mRelMOPR.GetFieldValueAsBoolean('X_MOPR_ID.X_CopyFile') then begin
                            mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_Firm_ID'));
                            mhead.setfieldvalueasstring('FirmOffice_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_FirmOffice_ID'));

                         end;

                         if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) and not(mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') then mRelMOPR.Save;
                         mRelMOPR.Free;
                    end;

                 end;
              end;
            end;
             if mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item')>0 then begin
              for mAL:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item')-1 do begin
                 if mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mAL)+'].item_price_representation')='represent_as_unit_price' then begin
                    aPromenna_id:='';
                    mMOPRCode:='';
                    mMOPRCode:=mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mAL)+'].article_for_sale_number_internal');
                    //aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
                    aPromenna_ID:=scrGetMOPR2_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
                    if not(NxIsEmptyOID(aPromenna_ID)) then begin
                         mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
                         mRelMOPR.New;
                         mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
                         mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
                         mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mAL)+'].dimensions.width.dim_count'))
                                                        *NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_piece')));
                         //mRelMOPR.SetFieldValueAsString('U_popis',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mAL)+'].short_description'));
                         mRelMOPR.SetFieldValueAsString('U_Popis',
                         AnsiLeftStr(NxSearchReplace(NxSearchReplace(
                         mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mAL)+'].item_text.content_as_string'),
                         Chr(13),',',[srAll]),Chr(10),' ',[srAll]),100));
                         mRelMOPR.SetFieldValueAsString('U_Qunit','ks');
                         mRelMOPR.SetFieldValueAsString('U_position',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number'));
                         mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
                         mRelMOPR.SetFieldValueAsString('X_PosIndex',GetSortPosition(AOS,mBusOrder.OID,mRelMOPR.GetFieldValueAsString('U_Position'),mMOPRCode));
                         if NxSearch(mWorkCode,mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_CodeForActivity'),[srAll],0)=0 then mWorkCode:=mWorkCode+mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_CodeForActivity');
                         mDurationHours:=mDurationHours+(mRelMOPR.GetFieldValueAsFloat('X_MOPR_ID.X_NormoHodiny')*mRelMOPR.GetFieldValueAsFloat('U_Quantity'));

                         if mRelMOPR.GetFieldValueAsBoolean('X_MOPR_ID.X_CopyFile') then begin
                            mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_Firm_ID'));
                            mhead.setfieldvalueasstring('FirmOffice_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_FirmOffice_ID'));

                         end;

                         if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) and not(mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') then mRelMOPR.Save;
                         mRelMOPR.Free;
                    end;

                 end;
              end;
            end;
       end;
     //konec záložky příslušenství
          mHead.SetFieldValueAsString('X_WorkCode',mWorkCode);
          mHead.SetFieldValueAsFloat('SheduledDuration$DATE',(mDurationHours/24)/mHead.GetFieldValueAsFloat('SolverRole_id.X_PocetPracovniku'));
          mHead.SetFieldValueAsFloat('RealDuration$DATE',(mDurationHours/24)/mHead.GetFieldValueAsFloat('SolverRole_id.X_PocetPracovniku'));
          if not(mHead.GetFieldValueAsString('ActQueue_id')='1800000101') then mHead.Save else begin
             if aos.SQLSelectFirstAsInteger(format('select count(id) from crmactivities where actqueue_id in (''1000000101'',''1910000101'') and busorder_id=''%s'' ',[mbusOrder_ID]))=0 then mHead.save;
          end;
    end;
   end;

   // konec montážní aktivity
   // zakládání dopravní aktivity

      mActivity_id:='';
      aPromennaRada:='';
      for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].article_item')-1 do begin
         aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));

         if aPromennaRada='' then aPromennaRada:=NxSearchReplace(scrGetMOPR_Rada(AOS,'ID',aPromenna_ID),'"','',[srAll]);
         if not(aPromennaRada='D') then aPromennaRada:='';

      end;
      if aPromennaRada='' then begin
        for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].referred_item')-1 do begin
         aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));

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
      mHead.SetFieldValueAsString('X_InternalIdentification',mHead.GetFieldValueAsString('BusOrder_ID.X_InternalIdentification'));
      mHead.SetFieldValueAsString('X_ExternalIdentification',mHead.GetFieldValueAsString('BusOrder_ID.X_ExternalIdentification'));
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
      if aos.SQLSelectFirstAsInteger(format('select count(id) from crmactivities where actqueue_id in (''1000000101'',''1910000101'') and busorder_id=''%s'' ',[mbusOrder_ID]))=0 then mHead.Save;
      for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].article_item')-1 do begin
         if mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')=0 then begin
          aPromenna_id:='';
          //aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
          aPromenna_ID:=scrGetMOPR2_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
          NxScriptingLog.WriteEvent(logInfo,'radek 2837'+ mhead.DisplayName+' promenna_ID : '+aPromenna_ID+' klaes'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
          if not(NxIsEmptyOID(aPromenna_ID)) then begin
               mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
               mRelMOPR.New;
               mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
               mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
               mRelMOPR.SetFieldValueAsString('Code', mHead.GetFieldValueAsString('BusOrder_ID.Code'));
               mRelMOPR.SetFieldValueAsString('Name', mHead.DisplayName);
               mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_quantity.value'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_piece')));
               mRelMOPR.SetFieldValueAsString('U_popis',AnsiLeftStr(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].short_description'),100));
               mRelMOPR.SetFieldValueAsString('U_Qunit',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_quantity.unit'));
               mRelMOPR.SetFieldValueAsString('U_position',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number'));
               mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
               mRelMOPR.SetFieldValueAsString('X_PosIndex',AnsiRightStr('000'+IntToStr(j),4));
               if mRelMOPR.GetFieldValueAsBoolean('X_MOPR_ID.X_CopyFile') then begin
                  mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_Firm_ID'));
                  mhead.setfieldvalueasstring('FirmOffice_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_FirmOffice_ID'));

               end;
                NxScriptingLog.WriteEvent(logInfo,'radek 2856 množství:'+FloatToStr(mRelMOPR.GetFieldValueAsFloat('U_Quantity'))+' cesta: '+mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta'));
               if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) and
               ((mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') or (mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='M')) then begin
                NxScriptingLog.WriteEvent(logInfo,'radek 2859 Podmínka splněna');
                mRelMOPR.Save;
               end;
               mRelMOPR.Free;
          end;
         end;
         if mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
          for mAL:=0 to  mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
          aPromenna_id:='';
          //aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
          aPromenna_ID:=scrGetMOPR2_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
          NxScriptingLog.WriteEvent(logInfo,'radek 2197'+ mhead.DisplayName+' promenna_ID : '+aPromenna_ID+' klaes'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
          if not(NxIsEmptyOID(aPromenna_ID)) then begin
               mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
               mRelMOPR.New;
               mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
               mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
               mRelMOPR.SetFieldValueAsString('Code', mHead.GetFieldValueAsString('BusOrder_ID.Code'));
               mRelMOPR.SetFieldValueAsString('Name', mHead.DisplayName);
               mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.value'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_piece')));
               mRelMOPR.SetFieldValueAsString('U_popis',AnsiLeftStr(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].short_description'),100));
               mRelMOPR.SetFieldValueAsString('U_Qunit',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.unit'));
               mRelMOPR.SetFieldValueAsString('U_position',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number'));
               mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
               mRelMOPR.SetFieldValueAsString('X_PosIndex',AnsiRightStr('000'+IntToStr(j),4));
               if mRelMOPR.GetFieldValueAsBoolean('X_MOPR_ID.X_CopyFile') then begin
                  mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_Firm_ID'));
                  mhead.setfieldvalueasstring('FirmOffice_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_FirmOffice_ID'));

               end;

               if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) and ((mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') or (mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='M')) then mRelMOPR.Save;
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
               mRelMOPR.SetFieldValueAsString('U_popis',AnsiLeftStr(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].short_description'),100));
               mRelMOPR.SetFieldValueAsString('U_Qunit',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.unit'));
               mRelMOPR.SetFieldValueAsString('U_position',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'));
               mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
               mRelMOPR.SetFieldValueAsString('X_PosIndex',AnsiRightStr('000'+IntToStr(j),4));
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
               mRelMOPR.SetFieldValueAsString('U_popis',AnsiLeftStr(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].short_description'),100));
               mRelMOPR.SetFieldValueAsString('U_Qunit',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_quantity.unit'));
               mRelMOPR.SetFieldValueAsString('U_position',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'));
               mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
               mRelMOPR.SetFieldValueAsString('X_PosIndex',AnsiRightStr('000'+IntToStr(j),4));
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
     CreateDocument(AOS, mBusOrder,mAdresar+'\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES-OBCHOD.pdf', 'Smlouva obchod');
     end;
     if (mBusOrder.GetFieldValueAsString('X_Stav')='2100000101') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES.pdf',
        mAdresar+'\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES-TPV.pdf');
     CreateDocument(AOS, mBusOrder,mAdresar+'\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES-TPV.pdf', 'Smlouva TPV');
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
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJPARAPETYPRM.CSV') then begin
     mParapetyListIn:=TStringList.create;
     mParapetyListOut:=TStringList.create;
     mParapetyListIn.LoadFromFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJPARAPETYPRM.CSV');
     for i:=0 to mParapetyListIn.count-1 do begin
        mPString:=mParapetyListIn.strings[i];
        mPQuantity:=trim(Copy(mPString,22,5));
        mPQunit:=Trim(copy(mPString,29,2));
        mPCount:=trim(copy(mPString,36,4));
        if mPQunit='ks' then begin
         mParapetyListOut.Add(Copy(mPString,0,21)+'0.000 ;ks    ;'+AnsiLeftStr(IntToStr(trunc(NxIBStrToFloat(mPQuantity)*NxIBStrToFloat(mPCount)))+'   ',4)+Copy(mPString,40,100));
        end else begin
         mParapetyListOut.Add(mPString);
        end;
     end;
     mParapetyListOut.SaveToFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJPARAPETYPRM.CSV',TEncoding.UTF8);
     if (mBusOrder.GetFieldValueAsString('X_Stav')='2100000101') then
      NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJPARAPETYPRM.CSV',
       mAdresar+'\'+mXMLHead.getElementAsString('document_number')+'-OBJPARAPETYPRM.CSV');
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJPARAPETYPRM.CSV',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'-OBJPARAPETYPRM.CSV');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJPARAPETYPRM.CSV');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.000_U') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.000_U',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'.000_U');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.000_U');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.T60_U') then begin
     if (mBusOrder.GetFieldValueAsString('X_Stav')='2100000101') then begin
       mTempList:=TStringList.Create;
       mTempList.LoadFromFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.T60_U');
       if mTempList.count>0 then begin
         mROHead:=AOS.CreateObject(Class_ReceivedOrder);
         mROHead.Load(mROOID,nil);
         mRows:=mROHead.GetLoadedCollectionMonikerForFieldCode(mROHead.GetFieldCode('Rows'));
         for mTempInt:=1 to mTempList.count-1 do begin
            mTempStr:=mTempList.Strings[mTempInt];
            mPositionString:=NxTrapStrTrim(mTempStr,';');
            mBalast:=NxTrapStrTrim(mTempStr,';');
            mTimeString:=NxTrapStrTrim(mTempStr,';');
            for x:=0 to mRows.count-1 do begin
              if mPositionString=mRows.BusinessObject[x].GetFieldValueAsString('U_Position') then mRows.BusinessObject[x].SetFieldValueAsFloat('U_Duration',NxIBStrToFloat(mTimeString));
            end;
         end;
         if mROHead.NeedSave then mROHead.save;
         mROHead.free;
       end;
     end;
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.T60_U',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'.T60_U');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.T60_U');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJSPH.TXT') then begin
     if (mBusOrder.GetFieldValueAsString('X_Stav')='2100000101') then begin
      mTempList:=TStringList.Create;
      mTempBool:=false;
      mTempList.LoadFromFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJSPH.TXT');
        if mTempList.Count>0 then begin
         for mTempInt:=0 to mTempList.count-1 do begin
            if not(mTempBool) and (Length(NxSearchReplace(mTempList.strings[mTempInt],' ','',[srall]))>15) then mTempBool:=true;
         end;
        if mTempBool then NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJSPH.TXT',
         mAdresar+'\'+mXMLHead.getElementAsString('document_number')+'-OBJSPH.TXT');
        end;
      mTempList.free;
     end;

     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJSPH.TXT',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'-OBJSPH.TXT');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJSPH.TXT');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJZALUZIE.TXT') then begin
     if (mBusOrder.GetFieldValueAsString('X_Stav')='2100000101') then begin
     mTempList:=TStringList.Create;
      mTempBool:=false;
      mTempList.LoadFromFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJZALUZIE.TXT');
        if mTempList.Count>0 then begin
         for mTempInt:=0 to mTempList.count-1 do begin
            if not(mTempBool) and (Length(NxSearchReplace(mTempList.strings[mTempInt],' ','',[srall]))>15) then mTempBool:=true;
         end;
        if mTempBool then NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJZALUZIE.TXT',
         mAdresar+'\'+mXMLHead.getElementAsString('document_number')+'-OBJZALUZIE.TXT');
        end;
      mTempList.free;
     end;
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJZALUZIE.TXT',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'-OBJZALUZIE.TXT');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJZALUZIE.TXT');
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
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-fakturace.xml') then begin
     NxCopyFile((aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-fakturace.xml'),
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'-fakturace.xml');
      if not(mMailSend) and (mBusOrder.GetFieldValueAsString('X_Stav')='3100000101')  then
       SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(aOS) ,
       mXMLHead.getElementAsString('document_number')+ ' zpracována do Abry', 'Zakázka byla zpracována do Abry (4)', '', 1);
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-fakturace.xml');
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