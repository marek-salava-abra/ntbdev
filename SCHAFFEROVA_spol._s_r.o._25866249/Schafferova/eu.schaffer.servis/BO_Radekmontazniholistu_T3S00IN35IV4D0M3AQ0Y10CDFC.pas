{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
  mBO:TNxCustomBusinessObject;
  i:integer;
  mRows:TNxCustomBusinessMonikerCollection;
begin
  if osNew in self.state then begin
    if not(NxIsEmptyOID(self.GetFieldValueAsString('StoreCard_ID'))) then begin
      if not(self.GetFieldValueAsString('StoreCard_ID.Code') in ['PR99','PR97','PR78','PR80','PR83','PR11','PR25','PR105','PR101','PR29',
                                                              'PR24','PR26','PR82','PR34','PR23','PR77','PR10','PR104','PR98','PR100',
                                                              'PR79','PR81','PR84','PR70']) then begin
        mBO:=self.GetMonikerForFieldCode(self.GetFieldCode('Parent_ID')).BusinessObject;
        mRows:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
        for i:=0 to mRows.Count-1 do begin
          if not(mrows.BusinessObject[i].OID=self.OID) then begin
            if mRows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID')=self.GetFieldValueAsString('StoreCard_ID') then begin
              self.AddValidateError(self.GetFieldCode('StoreCard_ID'),'Vkládáte duplicitní skladovou kartu');
              AResult:=False;
            end;
          end;
        end;
      end;
    end;
  end;
end;

{
Vyvolává se po změně každé položky. A to pouze, pokud k této změně nedochází díky načítání objektu z databáze nebo díky vytváření kopie.
}
procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
  mPrice: Extended;
  mSpecialPrice_ID: string;
begin
  mSpecialPrice_ID:= '';
  {if (AFieldCode = Self.GetFieldCode('CommonState')) and (AValue. <> AOriginalValue) then begin
    self.SetFieldValueAsDateTime('Parent_ID.EndDate$DATE', now);
  end;}
  if (AFieldCode = Self.GetFieldCode('StoreCard_ID')) and (AValue.AsString <> AOriginalValue.AsString) then begin
    mSpecialPrice_ID:= Self.ObjectSpace.SQLSelectFirstAsString(
      ' SELECT ID FROM DefRollData DRD '+
      ' WHERE DRD.CLSID = '+QuotedStr(Class_BO_IndividualContractPrices)+
      ' AND DRD.X_ServicedObject_ID = '+QuotedStr(Self.GetFieldValueAsString('Parent_ID.ServiceDocument_ID.ServicedObject_ID'))+
      ' AND DRD.X_StoreCard_ID = '+QuotedStr(Self.GetFieldValueAsString('StoreCard_ID'))+
      ' AND DRD.X_Date <= '+NxDateToStr(Date));
    if not(NxIsEmptyOID(mSpecialPrice_ID)) then begin
      mPrice:= Self.ObjectSpace.SQLSelectFirstAsExtended(
        ' SELECT X_Price FROM DefRollData DRD '+
        ' WHERE DRD.CLSID = '+QuotedStr(Class_BO_IndividualContractPrices)+
        ' AND DRD.X_ServicedObject_ID = '+QuotedStr(Self.GetFieldValueAsString('Parent_ID.ServiceDocument_ID.ServicedObject_ID'))+
        ' AND DRD.X_StoreCard_ID = '+QuotedStr(Self.GetFieldValueAsString('StoreCard_ID'))+
        ' AND DRD.X_Date <= '+NxDateToStr(Date));

      Self.SetFieldValueAsFloat('UnitPriceWithoutVAT', mPrice);
    end;

    if (Self.GetFieldValueAsString('Parent_ID.ServiceDocument_ID.DocQueue_ID') = 'CFQ0000101') then begin
      Self.SetFieldValueAsInteger('ToInvoiceType', 1);
    end;
  end;
end;

begin
end.