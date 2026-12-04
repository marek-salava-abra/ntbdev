procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
 mDiscountBO:TNxCustomBusinessObject;
 mSQL:String;
 mList, mFirmList:TStringList;
 mCol:TNxCustomBusinessMonikerCollection;
 i,index:Integer;
begin
  if ((NxCheckBit(Self.State, osNew)) and (Self.GetFieldValueAsString('CreatedBy_ID') = 'AUTO000000')) then begin
    Self.SetFieldValueAsFloat('Credit', 10000);
    Self.SetFieldValueAsBoolean('CheckCredit', true);
    Self.SetFieldValueAsInteger('DueTerm', 10);
{    if (Self.GetFieldValueAsString('WWWAddress') = '') then begin
        Self.SetFieldValueAsString('DealerCategory_ID', '5670000101');
    end;  }

    Self.SetFieldValueAsBoolean('PrefillDiscountKind', true);
    Self.SetFieldValueAsInteger('DealerDiscountKind', 3);

    mSQL:='Select id from StoreAssortmentGroups where hidden=''N'' order by code';
    mList:=TStringList.Create;
    Self.ObjectSpace.SQLSelect(mSQL,mList);
    mCol:= Self.GetLoadedCollectionMonikerForFieldCode(Self.GetFieldCode('AssortmentDiscounts'));
    for i:=0 to mlist.Count-1 do begin
      mDiscountBO:=mCol.AddNewObject;
      mDiscountBO.Prefill;
      mDiscountBO.SetFieldValueAsString('StoreAssortmentGroup_ID', mList.Strings[i]);
      mDiscountBO.SetFieldValueAsFloat('Discount',mDiscountBO.GetFieldValueAsFloat('StoreAssortmentGroup_ID.X_Sch_Online'));
    end;


    {Predvyplnuje se z vychozi hodnoty def. polozky}
    {Self.SetFieldValueAsString('U_BoDForm_ID', '6P20000101');
    Self.SetFieldValueAsString('U_InvoiceForm_ID', '3P20000101');}
    Self.SetFieldValueAsString('PaymentType_ID', '1000000102');
  end;
end;


begin
end.