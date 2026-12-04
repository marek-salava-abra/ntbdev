uses 'eu.vpo.xml.fce', 'eu.vpo.constants.const', 'eu.vpo.xml.doc' ;


procedure  LomaxActivity(OS: TNxCustomObjectSpace; var ProcessContinue: Boolean; Directory: string; FileName: string);
Var
 mActivity_ID, aPromennaRada,aPromenna_ID,mBusOrder_id, mBO_Code, mMOPRSelect,mWorkCode,mMOPRCode, aDirectory, mTO:string;
 i,j,k, mAL:integer;
 mXMLHead:TNxScriptingXMLWrapper;
 AOS:TNxCustomObjectSpace;
 mHead, mRelMOPR, mbusorder :TNxCustomBusinessObject;
 mMOPRList:TStringList;
 mDurationHours:Extended;
 mMOPRFound:Boolean;
begin
   // zakládání montážní aktivity
      AOS:=OS;
      mXMLHead := TNxScriptingXMLWrapper.Create;
      mXMLHead.loadFromFile(Directory+'\'+filename);
      if (mXMLHead.getElementAsString('document_kind')='order') or (mXMLHead.getElementAsString('document_kind')='quotation') then begin
      mBusOrder_ID:=GetBusOrder_ID(AOS,AnsiLeftStr(mXMLHead.getElementAsString('document_number'),7));
      mbusorder:=aos.CreateObject(Class_BusOrder);
      mbusorder.Load(mBusOrder_id,nil);
      for k:=0 to  mXMLHead.getElementsCountInArray('document_userfields.userfield')-1 do begin

       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_10_TEXT_INTERN__IDENTIFIKACE' then begin
        if not(NxIsBlank(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value'))) then
         mBusOrder.SetFieldValueAsString('X_InternalIdentification',(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')));
       end;
       if mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_key')='BSX_11_TEXT_EXTERN__IDENTIFIKACE' then begin
        if not(NxIsBlank(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value'))) then
         mBusOrder.SetFieldValueAsString('X_ExternalIdentification',(mXMLHead.getElementAsString('document_userfields.userfield['+IntToStr(k)+'].field_value')));
       end;
      end;
      mBO_Code:=mbusorder.GetFieldValueAsString('Code');
       // zakládání montážní aktivity
      if mbusorder.NeedSave then mbusorder.save;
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
      if NxIsEmptyOID(mActivity_ID) then mActivity_id:=scrGetActivity_ID(AOS,'1000000101','1000000101','1910000101',mBusOrder_id);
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
      mHead.SetFieldValueAsBoolean('X_ExternalPlan',True);
      if aPromennaRada='M' then begin
         //mHead.SetFieldValueAsString('Description','Plán montáže pro zakázku '+ trim(mBO_Code));
         mHead.SetFieldValueAsString('ActivityArea_ID','1000000101');
         mHead.SetFieldValueAsString('ActivityType_ID','1000000101');
         mHead.SetFieldValueAsString('ActQueue_id','1910000101');
      end;
      if aPromennaRada='D' then begin
         mHead.SetFieldValueAsString('Description','Plán dopravy pro zakázku '+ trim(mBO_Code));
         mHead.SetFieldValueAsString('ActivityArea_ID','1000000101');
         mHead.SetFieldValueAsString('ActivityType_ID','1000000101');
         mHead.SetFieldValueAsString('ActQueue_id','1910000101');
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
         mHead.SetFieldValueAsString('ActQueue_id','1910000101');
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
          aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
          NxScriptingLog.WriteEvent(logInfo,'řádek 132 '+ mhead.DisplayName+' promenna_ID : '+aPromenna_ID+' klaes'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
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
          aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
          NxScriptingLog.WriteEvent(logInfo,'řádek 165 '+ mhead.DisplayName+'articleitem promenna_ID : '+aPromenna_ID+' klaes'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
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
              aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
              NxScriptingLog.WriteEvent(logInfo, mhead.DisplayName+'Zkouším vložit parapet promenna_ID : '+aPromenna_ID+' klaes'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
              if not(NxIsEmptyOID(aPromenna_ID)) then begin
                   mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
                   mRelMOPR.New;
                   mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
                   mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
                   mRelMOPR.SetFieldValueAsString('Code', mHead.GetFieldValueAsString('BusOrder_ID.Code'));
                   mRelMOPR.SetFieldValueAsString('Name', mHead.DisplayName);
                   if mMOPRCode='MOPR1202132202' then mRelMOPR.SetFieldValueAsFloat('U_FACorrPrice',0.9*NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_price')));
                   mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].item_piece')));
                   mRelMOPR.SetFieldValueAsString('U_popis',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].short_description'));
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
          aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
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
              aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
              if not(NxIsEmptyOID(aPromenna_ID)) then begin
                   mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
                   mRelMOPR.New;
                   mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
                   mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
                   mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].item_piece')));
                   mRelMOPR.SetFieldValueAsString('U_popis',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].short_description'));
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
          aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));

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
               mRelMOPR.SetFieldValueAsString('X_PosIndex',GetSortPosition(AOS,mBusOrder.OID,mRelMOPR.GetFieldValueAsString('U_Position'),mMOPRCode));
               if NxSearch(mWorkCode,mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_CodeForActivity'),[srAll],0)=0 then mWorkCode:=mWorkCode+mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_CodeForActivity');
               mDurationHours:=mDurationHours+(mRelMOPR.GetFieldValueAsFloat('X_MOPR_ID.X_NormoHodiny')*mRelMOPR.GetFieldValueAsFloat('U_Quantity'));
               if mRelMOPR.GetFieldValueAsBoolean('X_MOPR_ID.X_CopyFile') then begin
                  mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_Firm_ID'));
                  mhead.setfieldvalueasstring('FirmOffice_ID',mBusOrder.GetFieldValueAsString('Division_ID.U_FirmOffice_ID'));

               end;
               //NxShowSimpleMessage(mMOPRCode+' '+aPromenna_ID+' '+FloatToStr(mRelMOPR.GetFieldValueAsFloat('U_Quantity'))+' '+mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta'),nil);
               if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) and not(mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') then begin
                //NxShowSimpleMessage('jdeme ukládat',nil);
                mRelMOPR.Save;
               end;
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
                    aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
                    if not(NxIsEmptyOID(aPromenna_ID)) then begin
                         mRelMOPR:= AOS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
                         mRelMOPR.New;
                         mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
                         mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
                         mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].dimensions.width.dim_count'))
                                                        *NxIBStrToFloat(mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_piece')));
                         mRelMOPR.SetFieldValueAsString('U_popis',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].short_description'));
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
                    aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].construction_item['+inttostr(j)+'].item_extension_list.additional_unit_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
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
          mHead.Save;
          if NxIsValidEMail(mHead.GetFieldValueAsString('Division_ID.X_mail_notifikace_zak'),false) then mTo:=mHead.GetFieldValueAsString('Division_ID.X_mail_notifikace_zak') else
          mto:= mHead.GetFieldValueAsString('Division_ID.Address_ID.Email');
          SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(aOS) ,mXMLHead.getElementAsString('document_number')+ ' zpracována do Abry '+mHead.DisplayName, 'Zakázka byla zpracována do Abry', '', 1);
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
          aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
          NxScriptingLog.WriteEvent(logInfo,'radek 503'+ mhead.DisplayName+' promenna_ID : '+aPromenna_ID+' klaes'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].article_for_sale_number_internal'));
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

               NxScriptingLog.WriteEvent(logInfo,'radek 523 množství:'+FloatToStr(mRelMOPR.GetFieldValueAsFloat('U_Quantity'))+' cesta: '+mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta'));
               if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) and
                ((mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') or (mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='M')) then begin
                mRelMOPR.Save;
                NxScriptingLog.WriteEvent(logInfo,'radek 527 splněno');
               end;
               mRelMOPR.Free;
          end;
         end;
         if mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
          for mAL:=0 to  mXMLHead.getElementsCountInArray('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
          aPromenna_id:='';
          aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
          NxScriptingLog.WriteEvent(logInfo,'radek 536'+ mhead.DisplayName+' promenna_ID : '+aPromenna_ID+' klaes'+mXMLHead.getElementAsString('document_items[0].article_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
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
               NxScriptingLog.WriteEvent(logInfo,'radek 555 množství:'+FloatToStr(mRelMOPR.GetFieldValueAsFloat('U_Quantity'))+' cesta: '+mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta'));
               if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) and
                ((mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='D') or (mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_Cesta')='M')) then begin
                mRelMOPR.Save;
                NxScriptingLog.WriteEvent(logInfo,'radek 559 splněno');
               end;
               mRelMOPR.Free;
           end;
          end;
         end;
       end;
       for j:=0 to mXMLHead.getElementsCountInArray('document_items[0].referred_item')-1 do begin
        if mXMLHead.getElementsCountInArray('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item')>0 then begin
        for mAL:=0 to  mXMLHead.getElementsCountInArray('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item')-1 do begin
          aPromenna_id:='';
          aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].accessory_list.accessory_item['+inttostr(mAL)+'].article_for_sale_number_internal'));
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
          aPromenna_ID:=scrGetMOPR_ID(AOS,'X_KODklaes',mXMLHead.getElementAsString('document_items[0].referred_item['+inttostr(j)+'].article_for_sale_number_internal'));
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
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES.pdf',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'-SMLOUVA-KLAES.pdf');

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
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJPARAPETYPRM.CSV',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'-OBJPARAPETYPRM.CSV');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJPARAPETYPRM.CSV');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.000_U') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.000_U',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'.000_U');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.000_U');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJSPH.TXT') then begin

     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJSPH.TXT',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'-OBJSPH.TXT');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJSPH.TXT');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-OBJZALUZIE.TXT') then begin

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
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.T60_U') then begin
     NxCopyFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.T60_U',
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'.T60_U');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'.T60_U');
  end;
  if FileExists(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-fakturace.xml') then begin
     NxCopyFile((aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-fakturace.xml'),
      cRootPath02+'klaes\vyroba\exporty\klaes_7\zpracovano\'+mXMLHead.getElementAsString('document_number')+'-fakturace.xml');
     DeleteFile(aDirectory+'\'+mXMLHead.getElementAsString('document_number')+'-fakturace.xml');
  end;



  ProcessContinue := True;
  
end;

begin
end.