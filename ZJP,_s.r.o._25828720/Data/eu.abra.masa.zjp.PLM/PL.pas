uses 'eu.abra.masa.zjp.PLM.lib';

Procedure CreateWT(sender:tcomponent);
var
 mSite:tsiteform;
 aOS:TNxCustomObjectSpace;
 mBO:TNxCustomBusinessObject;
 mVyplist:tstringlist;
 mTime, mKoef, mPlannedTime:Extended;
 mOutputItems, mOperations:TNxCustomBusinessMonikerCollection;
 mOutPutItem, mOperation, mVYPBO, mTicket: TNxCustomBusinessObject;
 i,j,k,l:integer;
 aWarr,aErr:string;
begin
 mSite:=TComponent(sender).BusRollSite;
 aOS:=msite.BaseObjectSpace;
 mbo:=TBusRollSiteForm(msite).CurrentObject;
 mVypList:=TStringList.Create;
 if Assigned(mBO) then begin
  if aos.SQLSelectFirstAsInteger('Select count(plmo.id) from  busorders bo left join plmoperations plmo on plmo.busorder_id=bo.id where bo.code='+Quotedstr(mbo.GetFieldValueAsString('Code')))>0 then begin
    NxShowSimpleMessage('Již existuje práce, nelze pokračovat.',mSite);
    exit;
  end;

  if NxMessageBox('Dotaz', 'Přejete si zadat pálení?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
   aOS.SqlSelect(format('Select id from plmjoborders where X_davka_id=''%s'' ',[mBO.OID]),mVypList);
   if (mVYPList.count>0)  then begin
     if GetTime(msite,mTime) then begin
       if mTime=0 then begin
         NxShowSimpleMessage('Není zadáno množství, ukončuji.',msite);
         exit;
       end;
       for i:=0 to mVyplist.count-1 do begin
          mVYPBO:=aos.CreateObject(Class_PLMJobOrder);
          mVYPBO.load(mVyplist.strings[i],nil);
          mOutputItems:=mVYPBO.GetLoadedCollectionMonikerForFieldCode(mVYPBO.GetFieldCode('OutPuts'));
          for j:=0 to mOutputItems.count-1 do begin
           mOutPutItem:=mOutputItems.BusinessObject[j];
            mOperations:=mOutPutItem.GetLoadedCollectionMonikerForFieldCode(mOutPutItem.GetFieldCode('PLMJobOrdersRoutines'));
             for k:=0 to mOperations.count-1 do begin
               mOperation:=mOperations.BusinessObject[k];
               mPlannedTime:=mPlannedTime+(mVYPBO.GetFieldvalueasfloat('quantity')*mOperation.GetFieldValueAsFloat('TAC'));
             end;
          end;
          mVYPBO.free;
       end;
       mKoef:=(mTime*3600)/mPlannedTime;
       //NxShowSimpleMessage(FloatToStr(mPlannedTime),msite);
       for i:=0 to mVyplist.count-1 do begin
          mVYPBO:=aos.CreateObject(Class_PLMJobOrder);
          mVYPBO.load(mVyplist.strings[i],nil);
          mOutputItems:=mVYPBO.GetLoadedCollectionMonikerForFieldCode(mVYPBO.GetFieldCode('OutPuts'));
          for j:=0 to mOutputItems.count-1 do begin
           mOutPutItem:=mOutputItems.BusinessObject[j];
            mOperations:=mOutPutItem.GetLoadedCollectionMonikerForFieldCode(mOutPutItem.GetFieldCode('PLMJobOrdersRoutines'));
             for k:=0 to mOperations.count-1 do begin
               mOperation:=mOperations.BusinessObject[k];
               if mOperation.GetFieldValueAsInteger('PosIndex')=1 then begin
                mTicket:=aOS.CreateObject(Class_PLMOperation);
                mTicket.new;
                mTicket.prefill;
                mTicket.SetFieldValueAsDateTime('StartedAt$DATE',Now);
                mTicket.SetFieldValueAsDateTime('FinishedAt$DATE',now);
                mticket.SetFieldValueAsString('JobOrdersRoutines_ID',mOperation.OID);
                mTicket.SetFieldValueAsString('PerformedBy_ID','1000000101');
                mTicket.SetFieldValueAsFloat('Quantity', mVYPBo.GetFieldValueAsFloat('Quantity'));
                mTicket.SetFieldValueAsFloat('TotalTAC',mKoef*(mVYPBO.GetFieldvalueasfloat('quantity')*mOperation.GetFieldValueAsFloat('TAC')));
                mTicket.SetFieldValueAsBoolean('OperationResult',True);
                mticket.SetFieldValueAsString('BusOrder_ID',mVYPBO.GetFieldValueAsString('BusOrder_ID'));
                mticket.save;
                mticket.free;
               end;
             end;
          end;

          mVYPBO.free;

       end;
     mBO.SetFieldValueAsBoolean('X_PLExists',true);
     mBO.Save;
     TBusRollSiteForm(mSite).RefreshData;
     NxShowSimpleMessage('Provedeno',msite);
     end;
   end;
  end;
 end;
end;

Procedure CreateWTO(sender:tcomponent);
var
 mSite:tsiteform;
 aOS:TNxCustomObjectSpace;
 mBO:TNxCustomBusinessObject;
 mVyplist:tstringlist;
 mTime, mKoef, mPlannedTime:Extended;
 mOutputItems, mOperations:TNxCustomBusinessMonikerCollection;
 mOutPutItem, mOperation, mVYPBO, mTicket: TNxCustomBusinessObject;
 i,j,k,l:integer;
begin
 mSite:=TComponent(sender).BusRollSite;
 aOS:=msite.BaseObjectSpace;
 mbo:=TBusRollSiteForm(msite).CurrentObject;
 mVypList:=TStringList.Create;
 if Assigned(mBO) then begin
  if NxMessageBox('Dotaz', 'Přejete si zadat ohýbání?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
   aOS.SqlSelect(format('Select id from plmjoborders where X_davka_id=''%s'' ',[mBO.OID]),mVypList);
   if (mVYPList.count>0)  then begin
     if GetTime(msite,mTime) then begin
       if mTime=0 then begin
         NxShowSimpleMessage('Není zadáno množství, ukončuji.',msite);
         exit;
       end;
       for i:=0 to mVyplist.count-1 do begin
          mVYPBO:=aos.CreateObject(Class_PLMJobOrder);
          mVYPBO.load(mVyplist.strings[i],nil);
          mOutputItems:=mVYPBO.GetLoadedCollectionMonikerForFieldCode(mVYPBO.GetFieldCode('OutPuts'));
          for j:=0 to mOutputItems.count-1 do begin
           mOutPutItem:=mOutputItems.BusinessObject[j];
            mOperations:=mOutPutItem.GetLoadedCollectionMonikerForFieldCode(mOutPutItem.GetFieldCode('PLMJobOrdersRoutines'));
             for k:=0 to mOperations.count-1 do begin
               mOperation:=mOperations.BusinessObject[k];
               mPlannedTime:=mPlannedTime+(mVYPBO.GetFieldvalueasfloat('quantity')*mOperation.GetFieldValueAsFloat('TAC'));
             end;
          end;
          mVYPBO.free;
       end;
       mKoef:=(mTime*3600)/mPlannedTime;
       //NxShowSimpleMessage(FloatToStr(mPlannedTime),msite);
       for i:=0 to mVyplist.count-1 do begin
          mVYPBO:=aos.CreateObject(Class_PLMJobOrder);
          mVYPBO.load(mVyplist.strings[i],nil);
          mOutputItems:=mVYPBO.GetLoadedCollectionMonikerForFieldCode(mVYPBO.GetFieldCode('OutPuts'));
          for j:=0 to mOutputItems.count-1 do begin
           mOutPutItem:=mOutputItems.BusinessObject[j];
            mOperations:=mOutPutItem.GetLoadedCollectionMonikerForFieldCode(mOutPutItem.GetFieldCode('PLMJobOrdersRoutines'));
             for k:=0 to mOperations.count-1 do begin
               mOperation:=mOperations.BusinessObject[k];
               if mOperation.GetFieldValueAsInteger('PosIndex')=2 then begin
                mTicket:=aOS.CreateObject(Class_PLMOperation);
                mTicket.new;
                mTicket.prefill;
                mTicket.SetFieldValueAsDateTime('StartedAt$DATE',Now);
                mTicket.SetFieldValueAsDateTime('FinishedAt$DATE',now);
                mticket.SetFieldValueAsString('JobOrdersRoutines_ID',mOperation.OID);
                mTicket.SetFieldValueAsString('PerformedBy_ID','1000000101');
                mTicket.SetFieldValueAsFloat('Quantity', mVYPBo.GetFieldValueAsFloat('Quantity'));
                mTicket.SetFieldValueAsFloat('TotalTAC',mKoef*(mVYPBO.GetFieldvalueasfloat('quantity')*mOperation.GetFieldValueAsFloat('TAC')));
                mTicket.SetFieldValueAsBoolean('OperationResult',True);
                mticket.save;
                mticket.free;
               end;
             end;
          end;
          mVYPBO.free;

       end;
     mBO.SetFieldValueAsBoolean('X_PLExistsO',true);
     mBO.Save;
     TBusRollSiteForm(mSite).RefreshData;
     NxShowSimpleMessage('Provedeno',msite);
     end;
   end;
  end;
 end;
end;

begin
end.