

function Receivedorder_State_ID (Self:TNxCustomBusinessObject):string;
var
   mr:tstringlist;
   mState_ID:string;
begin
mState_ID:='';
 if self.getFieldValueAsString('PMState_ID')<>'3070000101' then begin   // není stornováno

          if ((self.GetFieldValueAsInteger('PMState_ID.SequenceNumber')<5) and (self.GetFieldValueAsBoolean('Confirmed'))) then begin   // Přijato    5
              mState_ID:=('4000000101');
              mr:=TStringList.create;
              try
                 self.ObjectSpace.SQLSelect('Select sum(Amount-PaidAmount) from IssuedDInvoices where ReceivedOrder_ID=' + quotedstr(self.oid) + ' and DocQueue_ID<>' + quotedstr(''),mr);
                 if NxIBStrToFloat(mr.Strings[0])>0 then begin
                      mState_ID:=('RODEF00000');     // čeká na platbu
                 end else begin
                      mState_ID:=('2000000101');     // v přípravě
                 end;
              finally
                  mr.free;
              end;
          end;
          if ((self.GetFieldValueAsInteger('PMState_ID.SequenceNumber')<30) and (not nxisemptyoid(self.GetFieldValueAsString('X_Logistik_ID')))) then begin   // Vychystávání  30
              mState_ID:=('5050000101');
          end;

          if ((self.GetFieldValueAsInteger('PMState_ID.SequenceNumber')<90) and (self.GetFieldValueAsBoolean('Closed'))) then begin   // vyřízeno      90
              mState_ID:=('3040000101');
          end;

          if ((self.GetFieldValueAsBoolean('X_canceled'))) then begin   // stornováno          99
              mState_ID:=('3070000101');
          end;

           if not (self.GetFieldValueAsBoolean('Confirmed')) then begin
              mState_ID:=('1000000101');
           end;

   end;

   result:=mState_ID;
end;

begin
end.