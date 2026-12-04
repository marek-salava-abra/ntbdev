uses 'eu.senk.xml.fce';

procedure ProcessXML(OS: TNxCustomObjectSpace; var ProcessContinue: Boolean; Directory: string; FileName: string);
var
 mBusOrder, mFirm, mFirmOffice, mROHead, mRORow:TNxCustomBusinessObject;
 i, ii ,j,d,z:integer;
 mXMLHead,mXMLHead2:TNxScriptingXMLWrapper;
 mBusOrder_ID, mFirm_ID, mFirmOffice_ID,s, mSCName:string;
 AOS:TNxCustomObjectSpace;
 mColl, mRows:TNxCustomBusinessMonikerCollection;
 mBO_Code, mROOID:string;
 mMemory:TMemoryStream;
 mBytes:TBytes;
 mFile:TStringList;
 mParams, mParRow : TNxParameters;
 mRaz, mPosindex, mAL, mFAL, mRI, mIEL:integer;
 ss, ss2:TStringList;
 mPrice:Extended;
 mActivityList:TStringList;
 mMOPRCode:string;
begin
  AOS:=OS;
  NxScriptingLog.EnterSection('XML',logInfo);
  mXMLHead := TNxScriptingXMLWrapper.Create;
  mXMLHead.loadFromFile(Directory+'\'+FileName);
  for i:=0 to mXMLHead.getElementsCountInArray('document_number')-1 do begin
   mActivityList:=TStringList.Create;
   if mXMLHead.getElementAsString('document_kind')='order' then begin
   mBO_CODE:='';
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
            mColl := mFirm.GetLoadedCollectionMonikerForFieldCode(mFirm.GetfieldCode('FirmOffices'));
            mFirmOffice := mColl.FirstBusinessObject;
            if not (Trim(mXMLHead.getElementAsString('delivery_address.street')+' '+mXMLHead.getElementAsString('delivery_address.city'))='') then begin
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
     if NxIsEmptyOID(mBusOrder_ID) then begin

       mBusOrder:=aos.CreateObject(Class_BusOrder);
       mBusOrder.New;
       mBusOrder.Prefill;
       mBusOrder.SetFieldValueAsString('Code',mXMLHead.getElementAsString('document_number'));
       mBusOrder.SetFieldValueAsString('Firm_id', mFirm_ID);
       mBusOrder.SetFieldValueAsString('X_FirmOffice_ID',mFirmOffice_ID);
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
        mXMLHead2:=TNxScriptingXMLWrapper.Create;
        mXMLHead2.loadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'-fakturace.xml');
        mBusOrder.SetFieldValueAsString('Note',
        NxSearchReplace(mXMLHead2.getElementAsString('document_note.content_as_string'),Chr(10),Chr(13)+Chr(10),[srAll]));
        mXMLHead2.free;
       mbusorder.save;
       mBO_Code:=mBusOrder.GetFieldValueAsString('Code');
       NxCreateDir(cRootPath01+'vpo\A_zakazky\'+AnsiLeftStr(mBO_Code,1)+AnsiRightStr(AnsiLeftStr(mBO_Code,4),1)+'\20'+AnsiRightStr(AnsiLeftStr(mBO_Code,3),2)+'\'+mBO_Code+'\');
       NxCopyFile(Directory+'\'+mBusOrder.GetFieldValueAsString('Code')+'-SMLOUVA-KLAES.pdf',cRootPath01+'vpo\A_zakazky\'+AnsiLeftStr(mBO_Code,1)+AnsiRightStr(AnsiLeftStr(mBO_Code,4),1)+'\20'+AnsiRightStr(AnsiLeftStr(mBO_Code,3),2)+'\'+mBO_Code+'\'+mBusOrder.GetFieldValueAsString('Code')+'-SMLOUVA-KLAES.pdf');
       CreateDocument(OS, mBusOrder,cRootPath01+'vpo\A_zakazky\'+AnsiLeftStr(mBO_Code,1)+AnsiRightStr(AnsiLeftStr(mBO_Code,4),1)+'\20'+AnsiRightStr(AnsiLeftStr(mBO_Code,3),2)+'\'+mBO_Code+'\'+mBusOrder.GetFieldValueAsString('Code')+'-SMLOUVA-KLAES.pdf', 'Smlouva KLAES');
       mBusOrder_ID:=mBusOrder.OID;
       mBusOrder.free;
     end else begin
       mBusOrder:=aos.CreateObject(Class_BusOrder);
       mBusOrder.Load(mBusOrder_ID,nil);
       mBusOrder.SetFieldValueAsString('Firm_id', mFirm_ID);
       mBusOrder.SetFieldValueAsString('X_FirmOffice_ID',mFirmOffice_ID);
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
        mXMLHead2:=TNxScriptingXMLWrapper.Create;
        mXMLHead2.loadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'-fakturace.xml');
        mBusOrder.SetFieldValueAsString('Note',
        NxSearchReplace(mXMLHead2.getElementAsString('document_note.content_as_string'),Chr(10),Chr(13)+Chr(10),[srAll]));
        mXMLHead2.free;
       mbusorder.save;
       mBO_Code:=mBusOrder.GetFieldValueAsString('Code');
       NxCreateDir(cRootPath01+'vpo\A_zakazky\'+AnsiLeftStr(mBO_Code,1)+AnsiRightStr(AnsiLeftStr(mBO_Code,4),1)+'\20'+AnsiRightStr(AnsiLeftStr(mBO_Code,3),2)+'\'+mBO_Code+'\');
       NxCopyFile(Directory+'\'+mBusOrder.GetFieldValueAsString('Code')+'-SMLOUVA-KLAES.pdf',cRootPath01+'vpo\A_zakazky\'+AnsiLeftStr(mBO_Code,1)+AnsiRightStr(AnsiLeftStr(mBO_Code,4),1)+'\20'+AnsiRightStr(AnsiLeftStr(mBO_Code,3),2)+'\'+mBO_Code+'\'+mBusOrder.GetFieldValueAsString('Code')+'-SMLOUVA-KLAES.pdf');
       CreateDocument(OS, mBusOrder,cRootPath01+'vpo\A_zakazky\'+AnsiLeftStr(mBO_Code,1)+AnsiRightStr(AnsiLeftStr(mBO_Code,4),1)+'\20'+AnsiRightStr(AnsiLeftStr(mBO_Code,3),2)+'\'+mBO_Code+'\'+mBusOrder.GetFieldValueAsString('Code')+'-SMLOUVA-KLAES.pdf', 'Smlouva KLAES');
       mBusOrder_ID:=mBusOrder.OID;
       mBusOrder.free;
     end;
   // zakládání objednávky
    mROOID:=scrGetReceivedOrder_ID(AOS,'X_zakazka',(trim(mBO_Code)));
   /// NxShowSimpleMessage('hledám OP a mám její ID '+mROOID,nil);
    try
    if NxIsEmptyOID(mROOID) then begin
      //nenašel jsem OP
      mROHead:=AOS.CreateObject(Class_ReceivedOrder);
      mROHead.new;
      mROHead.Prefill;
      mBusOrder:=AOS.CreateObject(Class_BusOrder);
      mbusorder.Load(mBusOrder_ID,nil);
      mROHead.SetFieldValueAsString('DocQueue_ID','4200000101');
      mROHead.SetFieldValueAsString('Firm_ID',mBusOrder.GetFieldValueAsString('Firm_ID'));
      mROHead.SetFieldValueAsString('FirmOffice_ID',mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'));
      mROHead.SetFieldValueAsString('X_Zakazka',mBusOrder_ID);
      mRows := mROHead.GetLoadedCollectionMonikerForFieldCode(mROHead.GetFieldCode('Rows'));
        for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item')-1 do begin
           mRORow:=mRows.AddNewObject;
           mRORow.SetFieldValueAsInteger('RowType',2);
           mRORow.SetFieldValueAsString('Text',mXMLHead.getElementAsString('document_items[0].construction_item['+IntToStr(j)+'].short_description'));
           mRORow.SetFieldValueAsString('Division_ID','1000000101');
           mRORow.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
           mRORow.SetFieldValueAsString('X_kod_MOPR',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].article_for_sale_number_internal'));
           mRORow.SetFieldValueAsFloat('Quantity', StrToFloat(NxSearchReplace(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_piece'),'.',',',[srAll])));
           mRORow.SetFieldValueAsString('Qunit',mXMLHead.getElementAsString('document_items[0].construction_item['+IntToStr(j)+'].item_quantity.unit'));
           mRORow.SetFieldValueAsString('VatRate_ID','0'+mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].value_added_tax_percent')+'00X0000');
           mRORow.SetFieldValueAsString('U_Position',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number'));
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

            mFile := TStringList.Create();
            mMemory:= TMemoryStream.Create;
            mMemory.LoadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'.A60_U');
            mBytes:=mMemory.GetBytes;
            mFile.Text := TEncoding.UTF8.GetString(mBytes);
            mParams := ParseData(mFile);

           for ii := 1 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
             mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(ii));
             if mParRow.ParamByName('Position2').AsString=mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number') then begin
              if not(nxisblank(mParRow.ParamByName('Skupina').AsString)) then mRORow.SetFieldValueAsString('U_Poznamka',mRORow.GetFieldValueAsString('U_Poznamka')+'Systém: '+mParRow.ParamByName('Skupina').AsString);
              if not(nxisblank(mParRow.ParamByName('RamSystem').AsString)) then mRORow.SetFieldValueAsString('U_Poznamka',mRORow.GetFieldValueAsString('U_Poznamka')+', Rám: '+mParRow.ParamByName('RamSystem').AsString);
              if not(nxisblank(mParRow.ParamByName('barvaname').AsString)) then mRORow.SetFieldValueAsString('U_Poznamka',mRORow.GetFieldValueAsString('U_Poznamka')+', Barva: '+mParRow.ParamByName('barvaname').AsString);

              mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+IntToStr(ii),3)+'0');
              //NxScriptingLog.WriteEvent(logInfo, 'Index '+IntToStr(i)+' Pozice'+mParRow.ParamByName('Position2').AsString+' ItemNumberInternal:'+mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number'));
             end;
           end;
        end;
        for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].article_item')-1 do begin
         if not(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal')='INFO') then begin
           mRORow:=mRows.AddNewObject;
           mRORow.SetFieldValueAsInteger('RowType',2);
           mRORow.SetFieldValueAsString('Text',mXMLHead.getElementAsString('document_items[0].article_item['+IntToStr(j)+'].short_description'));
           mRORow.SetFieldValueAsString('Division_ID','1000000101');
           mRORow.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
           mRORow.SetFieldValueAsString('X_kod_MOPR',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
           mRORow.SetFieldValueAsString('VatRate_ID','0'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].value_added_tax_percent')+'00X0000');
           mRORow.SetFieldValueAsString('U_Position',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number'));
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
            for ii := 1 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do
            begin
               mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(ii));
               if mParRow.ParamByName('Position2').AsString=mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number') then
               begin
                 mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+IntToStr(ii),3)+'0');
                 //NxScriptingLog.WriteEvent(logInfo, 'Index '+IntToStr(i)+' Pozice'+mParRow.ParamByName('Position2').AsString+' ItemNumberInternal:'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number'));
               end;
            end;
         end;
        end;
        for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].referred_item')-1 do begin
          if not(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal')='INFO') then begin
           mRORow:=mRows.AddNewObject;
           mRORow.SetFieldValueAsInteger('RowType',2);
           mRORow.SetFieldValueAsString('Text',mXMLHead.getElementAsString('document_items[0].referred_item['+IntToStr(j)+'].short_description'));
           mRORow.SetFieldValueAsString('Division_ID','1000000101');
           mRORow.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
           mRORow.SetFieldValueAsString('X_kod_MOPR',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
           mRORow.SetFieldValueAsString('VatRate_ID','0'+mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].value_added_tax_percent')+'00X0000');
           mRORow.SetFieldValueAsString('U_Position',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'));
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
            for ii := 1 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
              mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(ii));
              if mParRow.ParamByName('Position2').AsString=mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number') then begin
                 mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+IntToStr(ii),3)+'0');
                 //NxScriptingLog.WriteEvent(logInfo, 'Index '+IntToStr(i)+' Pozice'+mParRow.ParamByName('Position2').AsString+' ItemNumberInternal:'+mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'));
              end;
            end;
          end;
        end;
      //dohledání cen fakturační report
          mXMLHead2:=TNxScriptingXMLWrapper.Create;
          mXMLHead2.loadFromFile(cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'-fakturace.xml');
          NxScriptingLog.WriteEvent(logInfo, 'načetl jsem soubor '+cRootPath02+'klaes\vyroba\exporty\klaes_7\'+mBusOrder.GetFieldValueAsString('Code')+'-fakturace.xml');
           for i:=0 to mXMLHead2.getElementsCountInArray('document_items')-1 do begin
              for j:=0 to mXMLHead2.getElementsCountInArray('document_items[0].item_list.construction_item')-1 do begin
               // první průchod řádků
                for mRI:=0 to mrows.Count -1 do begin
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
               //konec prvního průchodu řádků
               for mIEL:=0 to mXMLHead2.getElementsCountInArray('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item')-1 do begin
                  if mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].price_representation')='represent_as_unit_price' then begin
                     NxScriptingLog.WriteEvent(logInfo,mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].article_for_sale_number_internal'));
                     mRORow:=mRows.AddNewObject;
                     mRORow.SetFieldValueAsInteger('RowType',2);
                     mRORow.SetFieldValueAsString('Text',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].short_description'));
                     mRORow.SetFieldValueAsString('Division_ID','1000000101');
                     mRORow.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
                     mRORow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].dimensions.width.dim_count'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_piece')));
                     mRORow.SetFieldValueAsString('Qunit','ks');
                     mrorow.SetFieldValueAsFloat('UnitPrice',0);
                     mRORow.setFieldVAlueasfloat('TotalPrice',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].printing_prices.total_price')));
                     mRORow.SetFieldValueAsString('VatRate_ID','0'+mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].VAT.value_added_tax_percent')+'00X0000');
                     mRORow.SetFieldValueAsString('U_Position',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_number'));
                     mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+inttostr(j+1)+'1',4));
                     mRORow.SetFieldValueAsString('U_Poznamka',
                      AnsiLeftStr(NxSearchReplace(NxSearchReplace(
                      mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mIEL)+'].item_text.content_as_string'),
                      Chr(13),',',[srAll]),Chr(10),' ',[srAll]),100)
                      );
                   end;
                end;
               //konec for
               for mIEL:=0 to mXMLHead2.getElementsCountInArray('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
                  if mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].price_representation')='represent_as_unit_price' then begin
                     mRORow:=mRows.AddNewObject;
                     mRORow.SetFieldValueAsInteger('RowType',2);
                     mRORow.SetFieldValueAsString('Text',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].short_description'));
                     mRORow.SetFieldValueAsString('Division_ID','1000000101');
                     mRORow.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
                     mRORow.SetFieldValueAsFloat('Quantity', NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].printing_quantity.value')));
                     mRORow.SetFieldValueAsString('Qunit',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].printing_quantity.unit'));
                     mrorow.SetFieldValueAsFloat('UnitPrice',0);
                     mRORow.setFieldVAlueasfloat('TotalPrice',NxIBStrToFloat(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].printing_prices.total_price')));
                     mRORow.SetFieldValueAsString('VatRate_ID','0'+mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].VAT.value_added_tax_percent')+'00X0000');
                     mRORow.SetFieldValueAsString('U_Position',mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].item_number'));
                     mRORow.SetFieldValueAsString('U_Sort',AnsiRightStr('00'+inttostr(j+1)+'1',4));
                     mRORow.SetFieldValueAsString('U_Poznamka',AnsiLeftStr(mXMLHead2.getElementAsString('document_items[0].item_list.construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mIEL)+'].short_description'),100));
                  end;
                end;
               // konec for
               for j:=0 to mXMLHead2.getElementsCountInArray('document_items[0].item_list.article_item')-1 do begin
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
             end;      //doplněná end
           end;        // doplněný end





      //konec dohledávání cen fakturační report
      mROHead.save;
      mROOID:=mROHead.OID;
      mROHead.free;
    end else begin
      //našel jsem op
      mROHead:=AOS.CreateObject(Class_ReceivedOrder);
      mROHead.Load(mROOID,nil);
      mBusOrder:=AOS.CreateObject(Class_BusOrder);
      mbusorder.Load(mBusOrder_ID,nil);
      mROHead.SetFieldValueAsString('Firm_ID',mBusOrder.GetFieldValueAsString('Firm_ID'));
      mROHead.SetFieldValueAsString('FirmOffice_ID',mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'));
      mRows := mROHead.GetLoadedCollectionMonikerForFieldCode(mROHead.GetFieldCode('Rows'));


      mROHead.save;
      mRoHead.free;
    end;
    except
     NxShowSimpleMessage(ExceptionMessage,nil);
    end;
   //konec zakládání objednávky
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
        mActivityList.Add(mROHead.GetFieldValueAsString('Firm_ID.Name')+';'+
                          mROHead.GetFieldValueAsString('Firm_ID.OrgIdentNumber')+';'+
                          mROHead.GetFieldValueAsString('Firm_ID.VatIdentNumber')+';'+
                          mROHead.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Street')+';'+
                          mROHead.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.City')+';'+
                          mROHead.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.PostCode')+';'+
                          mROHead.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.PhoneNumber1')+';'+
                          mROHead.GetFieldValueAsString('Firm_ID.ResidenceAddress_ID.Email')+';'+
                          mROHead.GetFieldValueAsString('FirmOffice_ID.Name')+';'+
                          mROHead.GetFieldValueAsString('FirmOffice_ID.Address_ID.Street')+';'+
                          mROHead.GetFieldValueAsString('FirmOffice_ID.Address_ID.City')+';'+
                          mROHead.GetFieldValueAsString('FirmOffice_ID.Address_ID.PostCode')+';'+
                          BoolToStr(mrohead.GetFieldValueAsBoolean('Firmoffice_ID.SynchronizeAddress'),true)+';'+
                          mrohead.GetFieldValueAsString('Firm_ID')+';'+
                          mROHead.GetFieldValueAsString('FirmOFfice_ID'));
        mROHead.Free;



      end;
    //konec řazení
         MoveFiles(Directory,mXMLHead.getElementAsString('document_number'));
    for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].article_item')-1 do begin
         if mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')=0 then begin
          mMOPRCode:='';
          mMOPRCode:= mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal');
          mActivityList.add(mXMLHead.getElementAsString('document_number')+';'+
                            mMOPRCode+';'+
                            FloatToStr(NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_quantity.value'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_piece')))+';'+
                            AnsiLeftStr(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].short_description'),100)+';'+
                            mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_quantity.unit')+';'+
                            mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number'));
         end;
         for mAL:=0 to  mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
          mMOPRCode:='';
          mMOPRCode:= mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal');
          mActivityList.add(mXMLHead.getElementAsString('document_number')+';'+
                            mMOPRCode+';'+
                            FloatToStr(NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.value'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_piece')))+';'+
                            AnsiLeftStr(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].short_description'),100)+';'+
                            mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.unit')+';'+
                            mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_number'));
         end;
    end;
    for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].referred_item')-1 do begin
         if mXMLHead.getElementsCountInArray('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item')=0 then begin
            mMOPRCode:='';
            mMOPRCode:=mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal');
            mActivityList.add(mXMLHead.getElementAsString('document_number')+';'+
                            mMOPRCode+';'+
                            FloatToStr(NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_quantity.value'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_piece')))+';'+
                            AnsiLeftStr(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].short_description'),100)+';'+
                            mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_quantity.unit')+';'+
                            mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'));
         end;
        if mXMLHead.getElementsCountInArray('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
         for mAL:=0 to  mXMLHead.getElementsCountInArray('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin

          mMOPRCode:='';
          mMOPRCode:=mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal');
          mActivityList.add(mXMLHead.getElementAsString('document_number')+';'+
                            mMOPRCode+';'+
                            FloatToStr(NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.value'))*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_piece')))+';'+
                            AnsiLeftStr(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].short_description'),100)+';'+
                            mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_quantity.unit')+';'+
                            mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_number'));
         end;
        end;
    end;
    for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item')-1 do begin
            if mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
              for mAL:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
                 if mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].item_price_representation')='represent_as_unit_price' then begin
                    mMOPRCode:='';
                    mMOPRCode:=mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal');
                    mActivityList.add(mXMLHead.getElementAsString('document_number')+';'+
                                      mMOPRCode+';'+
                                      FloatToStr(NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].dimensions.width.dim_count'))
                                                        *NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_piece')))+';'+
                                      AnsiLeftStr(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].short_description'),100)+';'+
                                      'ks;'+
                                      mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number'));
                 end;
              end;
            end;
            if mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item')>0 then begin
              for mAL:=0 to mXMLHead.getElementsCountInArray('document_items[0].construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item')-1 do begin
                 if mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mAL)+'].item_price_representation')='represent_as_unit_price' then begin
                    mMOPRCode:='';
                    mMOPRCode:=mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mAL)+'].article_for_sale_number_internal');
                    mActivityList.add(mXMLHead.getElementAsString('document_number')+';'+
                                      mMOPRCode+';'+
                                      FloatToStr(NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mAL)+'].dimensions.width.dim_count'))
                                                        *NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_piece')))+';'+
                                      AnsiLeftStr(NxSearchReplace(NxSearchReplace(
                                       mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mAL)+'].item_text.content_as_string'),
                                         Chr(13),',',[srAll]),Chr(10),' ',[srAll]),100)+';'+
                                      'ks;'+
                                      mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_number'));

                 end;
              end;
            end;
    end;
    if mActivityList.count>0 then mActivityList.SaveToFile('C:\abra_ex\'+mXMLHead.getElementAsString('document_number')+'.csv');
  end;
  ProcessContinue := True;
  
end;

begin
end.