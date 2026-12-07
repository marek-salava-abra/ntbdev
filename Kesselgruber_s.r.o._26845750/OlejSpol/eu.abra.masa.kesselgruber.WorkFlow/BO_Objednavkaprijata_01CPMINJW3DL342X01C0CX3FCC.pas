uses '.fce';

{7

Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mRows,mOTRows,mIORows:TNxCustomBusinessMonikerCollection;
 i:integer;
 mRowBO,mOTBO,mOTRowBO, mIOBO,mIORowBO, mIOReqBO:TNxCustomBusinessObject;
 mAvailableQuantity, mOrderedQuantity, mQuantityH, mRestQuantity:Extended;
 mOT_ID, mOrder_ID:string;
begin
  if (osNew in self.State) and (self.GetFieldValueAsString('DocQueue_ID.Code')='OPE') and
     not(self.GetFieldValueAsString('TransportationType_ID')='6110000101')  then begin
    mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
    for i:=0 to mRows.count-1 do begin
      mRowBO:=mRows.BusinessObject[i];
      if mRowBO.GetFieldValueAsInteger('RowType')=3 then begin
      mAvailableQuantity:=GetAvailableQuantity(Self.ObjectSpace,mRowBO.GetFieldValueAsString('Store_ID'),mRowBO.GetFieldValueAsString('StoreCard_ID'))-
                          GetOrderedQuantity(Self.ObjectSpace,mRowBO.GetFieldValueAsString('StoreCard_ID'), mRowBO.OID,mRowBO.GetFieldValueAsString('Store_ID'), Self.GetFieldValueAsDateTime('CreatedAt$DATE'));
      if mAvailableQuantity<mRowBO.GetFieldValueAsFloat('Quantity') then begin
         //1 zkontrolovat holasovice, vložit do převodky výdej
         mQuantityH:= GetAvailableQuantity(Self.ObjectSpace,'1200000101',mRowBO.GetFieldValueAsString('StoreCard_ID'));
         if (mQuantityH>0) then begin
           self.ObjectSpace.SQLExecute('Update receivedorders2 set X_ToTransfer=''A'' where id='+QuotedStr(mRowBO.OID));
           {mOT_ID:=GetOT_ID(Self.ObjectSpace);
           mOTBO:=self.ObjectSpace.CreateObject(Class_OutgoingTransfer);
           if NxIsEmptyOID(mOT_ID) then begin
            mOTBO.New;
            mOTBO.Prefill;
            mOTBO.SetFieldValueAsString('DocQueue_ID','3FE0000101');
            mOTBO.SetFieldValueAsString('Firm_ID','1QG0000101');
            mOTBO.SetFieldValueAsString('Description','Převod');
           end else begin
            mOTBO.Load(mOT_ID,nil);
           end;
            mOTRows:=mOTBO.GetLoadedCollectionMonikerForFieldCode(mOTBO.GetFieldCode('Rows'));
            mOTRowBO:=mOTRows.AddNewObject;
            mOTRowBO.Prefill;
            mOTRowBO.SetFieldValueAsString('Store_ID','1200000101');
            mOTRowBO.SetFieldValueAsString('StoreCard_ID',mrows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID'));
            if mQuantityH>=mrows.BusinessObject[i].GetFieldValueAsFloat('Quantity') then begin
            mOTRowBO.SetFieldValueAsFloat('Quantity',mrows.BusinessObject[i].GetFieldValueAsFloat('Quantity'))
            end else begin
             mOTRowBO.SetFieldValueAsFloat('Quantity',mQuantityH);
             mRestQuantity:=mrows.BusinessObject[i].GetFieldValueAsFloat('Quantity')-mQuantityH;
            end;
            mOTRowBO.SetFieldValueAsString('Division_ID',mrows.BusinessObject[i].GetFieldValueAsString('Division_ID'));
            mOTRowBO.SetFieldValueAsString('BusTransaction_ID',mrows.BusinessObject[i].GetFieldValueAsString('BusTransaction_ID'));
            mOTRowBO.SetFieldValueAsString('X_RO2_ID',mRows.BusinessObject[i].OID);
            if mOTBO.NeedSave then mOTBO.save;
            mOTBO.free;  }
         end;
         //2 pokud je SKylube karta tak vložit do neodeslané OV na Skylube
         if ((mQuantityH=0)) and (mrows.BusinessObject[i].GetFieldValueAsBoolean('StoreCard_ID.X_Skylube')) then begin
            mOrder_ID:=GetOrder_ID(self.ObjectSpace);
                  try
                    mIOBO:=self.ObjectSpace.CreateObject(Class_IssuedOrder);
                    if NxIsEmptyOID(mOrder_ID) then begin
                    mIOBO.New;
                    mIOBO.Prefill;
                    mIOBO.SetFieldValueAsString('Firm_ID','3433000101');
                    mIOBO.SetFieldValueAsString('DocQueue_ID','I100000101');
                    mIOBO.SetFieldValueAsBoolean('Confirmed',true);
                    end else begin
                      mIOBO.load(mOrder_ID,nil);
                    end;
                       mIORows:=mIOBO.GetLoadedCollectionMonikerForFieldCode(mIOBO.GetFieldCode('Rows'));
                       mIORowBO:=mIORows.AddNewObject;
                       mIORowBO.SetFieldValueAsInteger('RowType',mRowBO.GetFieldValueAsInteger('RowType'));
                       mIORowBO.SetFieldValueAsString('Store_ID',mRowBO.GetFieldValueAsString('Store_ID'));
                       mIORowBO.SetFieldValueAsString('StoreCard_ID',mRowBO.GetFieldValueAsString('StoreCard_ID'));
                       if mRestQuantity>0 then mIORowBO.SetFieldValueAsFloat('Quantity',mRestQuantity) else
                       mIORowBO.SetFieldValueAsFloat('Quantity',mRowBO.GetFieldValueAsFloat('Quantity'));
                       mIORowBO.SetFieldValueAsString('Division_ID',mRowBO.GetFieldValueAsString('Division_ID'));
                       mIORowBO.SetFieldValueAsString('BusTransaction_ID',mRowBO.GetFieldValueAsString('BusTransaction_ID'));
                       mIORowBO.SetFieldValueAsString('X_OP',mRowBO.GetFieldValueAsString('Parent_ID'));
                       mIORowBO.SetFieldValueAsString('X_RowOP',mRowBO.OID);
                    mIOBO.save;
                   except

                   end;
         end else begin
         //3 vytvořit požadavky na Obj vydané
            mIOReqBO:=self.ObjectSpace.CreateObject(Class_OrdersGeneration);
            mIOReqBO.New;
            mIOReqBO.Prefill;
            mIOReqBO.SetFieldValueAsString('StoreCard_ID',mRowBO.GetFieldValueAsString('StoreCard_ID'));
            mIOReqBO.SetFieldValueAsString('Store_ID',mRowBO.GetFieldValueAsString('Store_ID'));
            if mRestQuantity>0 then mIOReqBO.SetFieldValueAsFloat('Quantity',mRestQuantity) else
             mIOReqBO.SetFieldValueAsFloat('Quantity',mRowBO.GetFieldValueAsFloat('Quantity'));
            mIOReqBO.save;
            mIOReqBO.free;
         end;
      end;
    end;
   end;
  end;
end;


function GetOrder_ID(AOS : TNxCustomObjectSpace;) : string;
const
  cSQL = 'SELECT ID FROM IssuedOrders WHERE DocQueue_ID=''%s'' and Firm_ID=''%s'' and confirmed=''A'' and issued=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, ['I100000101', '3433000101']), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:='';
  finally
    mList.Free;
  end;
end;

begin
end.