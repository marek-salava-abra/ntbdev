uses 'eu.abra.sendinternalmail.sendinternalmail';

procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
mStav_ID:String;
begin
   mStav_ID:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows')).FirstBusinessObject.GetFieldValueAsString('BusOrder_ID.X_stav');
   if (mStav_ID='3100000101') or (mStav_ID='21W3000101') or (mStav_ID='2100000101') or (mStav_ID='1Q10000101') or (mStav_ID='2810000101') then begin
   NxShowSimpleMessage('fakturována v nedokončeném stavu! Je nezbytné zkontrolovat úplnost dokladů v IS Abra. Zakázka nemá všechny náležitosti potřebné k fakturaci.',nil);
   SendInternalMail(self.ObjectSpace, self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows')).FirstBusinessObject.GetFieldValueAsString('BusOrder_ID.Division_ID.X_mail_notifikace_zak'),'',scrEmailBusOrder(self.ObjectSpace),
                         'Chyba stavu na zakázce '+self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows')).FirstBusinessObject.GetFieldValueAsString('BusOrder_ID.Code'),
                         'Zakázka '+self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows')).FirstBusinessObject.GetFieldValueAsString('BusOrder_ID.Code')+' '+self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows')).FirstBusinessObject.GetFieldValueAsString('busOrder_ID.Name')+' '+
                         'fakturována v nedokončeném stavu! Je nezbytné zkontrolovat úplnost dokladů v IS Abra. Zakázka nemá všechny náležitosti potřebné k fakturaci.'
                         ,'',self.GetFieldValueAsString('Firm_ID'),self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows')).FirstBusinessObject.GetFieldValueAsString('Division_ID'),
                         self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows')).FirstBusinessObject.GetFieldValueAsString('BusOrder_ID'));
  end;
  aResult:=True;
end;

procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mBusOrder, mActivity, mDivisionBO: TNxCustomBusinessObject;
 mIssuedInvoiceRow:TNxCustomBusinessObject;
 mRows: TNxCustomBusinessMonikerCollection;
 mActivity_ID:String;
 k: integer;
 mto:string;
 OS: TNxCustomObjectSpace;
begin

   mRows:=Self.GetLoadedCollectionMonikerForFieldCode(self.getfieldcode('Rows'));
   for k:=0 to mRows.count-1 do begin
     mIssuedInvoiceRow:=mrows.BusinessObject[k];
     if not(NxIsEmptyOID(mIssuedInvoiceRow.GetFieldValueAsString('BusOrder_ID'))) then begin
        mBusOrder:=self.ObjectSpace.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
        mBusOrder.Load(mIssuedInvoiceRow.GetFieldValueAsString('BusOrder_ID'),nil);
          if (mBusOrder.GetFieldValueAsString('X_stav')='1810000101') and NxIsEmptyOID(scrGetActivitytype_ID(self.ObjectSpace,mBusOrder.OID)) then begin
            mBusOrder.SetFieldValueAsString('X_stav','2Q50000101');

        end;
        if (mBusOrder.GetFieldValueAsString('X_stav')='3810000101') then begin
            mBusOrder.SetFieldValueAsString('X_stav','2Q50000101');

        end;
        if mBusOrder.NeedSave then mBusOrder.save;
        mBusOrder.Free;

     end;

   end;

end;

function scrGetActivitytype_ID(AOS : TNxCustomObjectSpace; AValue : string) : string;
const
  cSQL = 'select id from crmactivities where ActQueue_ID=''1000000101'' and  busorder_id=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;


function scrGetIOClosed(AOS : TNxCustomObjectSpace; AValue : string) : Extended;
const
  cSQL = 'select sum(Quantity-deliveredquantity) from issuedorders2 where busorder_id=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:=0;
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := StrToFloat(mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

begin
end.