uses 'eu.tomek.datefromreceivedorder.lib';

{
Vyvolává se po uložení vlastních dat objektu do databáze.
}




//procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mRows:TNxCustomBusinessMonikerCollection;
 mBusOrder, mRowBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 i:integer;
begin
 mOS:=self.ObjectSpace;
 mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
 for i:=0 to mRows.count-1 do begin
   mRowBO:=mrows.BusinessObject[i];
   if not(NxIsEmptyOID(mRowBO.GetFieldValueAsString('BusOrder_ID'))) then begin
       mBusOrder:=mos.CreateObject(Class_BusOrder);
       mBusOrder.Load(mRowBO.GetFieldValueAsString('BusOrder_ID'),nil);
        if self.GetFieldValueAsBoolean('U_Studie') then begin
         if  not(NxIsEmptyOID(mRowBO.GetFieldValueAsString('BusProject_ID'))) then begin
          if mRowBO.GetFieldValueAsString('BusProject_ID')='1300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_01',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='2300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_02',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='3300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_03',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='4300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_05',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          //if mRowBO.GetFieldValueAsString('BusProject_ID')='5300000101' then mBusOrder.SetFieldValueAsDateTime('U_ST_5_PL',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='6300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_08',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='6300000101' then mBusOrder.SetFieldValueAsDateTime('PlannedEndDate$DATE',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          end;
          mBusOrder.SetFieldValueAsBoolean('X_sm_PS',true);
          mBusOrder.SetFieldValueAsBoolean('X_demolice',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_DUR',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_DZS_DSP',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_VDS',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_rds',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_AD',false);
          mBusOrder.SetFieldValueAsBoolean('X_OstatniO',false);
          CreateOrUpdateActivity(mOS,'1110000101',mRowBO.GetFieldValueAsString('BusOrder_ID'),Self.GetFieldValueAsString('Firm_ID'),self.GetFieldValueAsString('U_Odpovedny_projektant'),mRowBO.GetFieldValueAsString('Division_ID'));
        end;
        if self.GetFieldValueAsBoolean('U_demolice') then begin
          if  not(NxIsEmptyOID(mRowBO.GetFieldValueAsString('BusProject_ID'))) then begin
          //if mRowBO.GetFieldValueAsString('BusProject_ID')='1300000101' then mBusOrder.SetFieldValueAsDateTime('U_ST_1_PL',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='2300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_02',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='3300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_03',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='4300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_05',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='5300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_07',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='6300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_08',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='6300000101' then mBusOrder.SetFieldValueAsDateTime('PlannedEndDate$DATE',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          end;
          mBusOrder.SetFieldValueAsBoolean('X_sm_PS',false);
          mBusOrder.SetFieldValueAsBoolean('X_demolice',true);
          mBusOrder.SetFieldValueAsBoolean('X_sm_DUR',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_DZS_DSP',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_VDS',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_rds',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_AD',false);
          mBusOrder.SetFieldValueAsBoolean('X_OstatniO',false);
        end;
        if self.GetFieldValueAsBoolean('U_DUR') then begin
          if  not(NxIsEmptyOID(mRowBO.GetFieldValueAsString('BusProject_ID'))) then begin
          if mRowBO.GetFieldValueAsString('BusProject_ID')='1300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_01',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='2300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_02',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='3300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_03',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='4300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_05',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='5300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_07',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='6300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_08',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='6300000101' then mBusOrder.SetFieldValueAsDateTime('PlannedEndDate$DATE',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          end;
          mBusOrder.SetFieldValueAsBoolean('X_sm_PS',False);
          mBusOrder.SetFieldValueAsBoolean('X_demolice',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_DUR',True);
          mBusOrder.SetFieldValueAsBoolean('X_sm_DZS_DSP',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_VDS',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_rds',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_AD',false);
          mBusOrder.SetFieldValueAsBoolean('X_OstatniO',false);
        end;
        if self.GetFieldValueAsBoolean('U_DSP') then begin
          if  not(NxIsEmptyOID(mRowBO.GetFieldValueAsString('BusProject_ID'))) then begin
          if mRowBO.GetFieldValueAsString('BusProject_ID')='1300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_01',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='2300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_02',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='3300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_03',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='4300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_05',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='5300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_07',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='6300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_08',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='6300000101' then mBusOrder.SetFieldValueAsDateTime('PlannedEndDate$DATE',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          end;
          mBusOrder.SetFieldValueAsBoolean('X_sm_PS',false);
          mBusOrder.SetFieldValueAsBoolean('X_demolice',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_DUR',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_DZS_DSP',True);
          mBusOrder.SetFieldValueAsBoolean('X_sm_VDS',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_rds',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_AD',false);
          mBusOrder.SetFieldValueAsBoolean('X_OstatniO',false);
        end;
        if self.GetFieldValueAsBoolean('U_DVZ') then begin
          if  not(NxIsEmptyOID(mRowBO.GetFieldValueAsString('BusProject_ID'))) then begin
          if mRowBO.GetFieldValueAsString('BusProject_ID')='6300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_08',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='6300000101' then mBusOrder.SetFieldValueAsDateTime('PlannedEndDate$DATE',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          end;
          mBusOrder.SetFieldValueAsBoolean('X_sm_PS',False);
          mBusOrder.SetFieldValueAsBoolean('X_demolice',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_DUR',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_DZS_DSP',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_VDS',True);
          mBusOrder.SetFieldValueAsBoolean('X_sm_rds',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_AD',false);
          mBusOrder.SetFieldValueAsBoolean('X_OstatniO',false);
        end;
        if self.GetFieldValueAsBoolean('U_DPS') then begin
          if  not(NxIsEmptyOID(mRowBO.GetFieldValueAsString('BusProject_ID'))) then begin
          if mRowBO.GetFieldValueAsString('BusProject_ID')='6300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_08',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='6300000101' then mBusOrder.SetFieldValueAsDateTime('PlannedEndDate$DATE',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          end;
          mBusOrder.SetFieldValueAsBoolean('X_sm_PS',false);
          mBusOrder.SetFieldValueAsBoolean('X_demolice',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_DUR',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_DZS_DSP',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_VDS',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_rds',True);
          mBusOrder.SetFieldValueAsBoolean('X_sm_AD',false);
          mBusOrder.SetFieldValueAsBoolean('X_OstatniO',false);
        end;
        if self.GetFieldValueAsBoolean('U_Ostatni') then begin
          if  not(NxIsEmptyOID(mRowBO.GetFieldValueAsString('BusProject_ID'))) then begin
          if mRowBO.GetFieldValueAsString('BusProject_ID')='6300000101' then mBusOrder.SetFieldValueAsDateTime('X_planneddate_08',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          if mRowBO.GetFieldValueAsString('BusProject_ID')='6300000101' then mBusOrder.SetFieldValueAsDateTime('PlannedEndDate$DATE',mRowBO.GetFieldValueAsDateTime('DeliveryDate$Date'));
          end;
          mBusOrder.SetFieldValueAsBoolean('X_sm_PS',false);
          mBusOrder.SetFieldValueAsBoolean('X_demolice',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_DUR',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_DZS_DSP',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_VDS',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_rds',false);
          mBusOrder.SetFieldValueAsBoolean('X_sm_AD',false);
          mBusOrder.SetFieldValueAsBoolean('X_OstatniO',true);
        end;
       if not(NxIsEmptyOID(self.GetFieldValueAsString('U_Odpovedny_projektant'))) then
        mbusorder.SetFieldValueAsString('MAsterSolverRole_ID',self.GetFieldValueAsString('U_Odpovedny_projektant'));
       mBusOrder.save;
       mbusorder.free;
   end;
 end;
end;

{
Umožňuje ovlivnit validaci.
}



begin
end.