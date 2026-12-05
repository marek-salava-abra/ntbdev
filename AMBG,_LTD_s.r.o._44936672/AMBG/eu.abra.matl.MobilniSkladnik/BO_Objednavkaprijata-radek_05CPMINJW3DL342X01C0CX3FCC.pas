uses '.const';

procedure AfterSetFieldValue_Hook(Self: TNxCustomBusinessObject; AFieldCode: Integer; AValue: TNxParameter; AOriginalValue: TNxParameter);
var
  mContainer_ID: String;
  mOS: TNxCustomObjectSpace;
  mPricePass: Boolean;
begin
  if  ((AFieldCode = Self.GetFieldCode('Storecard_id')) or
      (AFieldCode = Self.GetFieldCode('qunit')) or
      (AFieldCode = Self.GetFieldCode('UnitPrice')) or
      (AFieldCode = self.GetFieldCode('RowDiscount')))
  then begin
    mOS:=Self.ObjectSpace;

    if AValue.AsString <> AOriginalValue.AsString then begin
      if not NxIsBlank(AValue.AsString) then begin
        if not (self.GetFieldValueAsString('parent_id.firm_id') in [cFokusFirm1,cFokusFirm2]) then begin

          mPricePass:=False;
          if self.GetFieldValueAsString('parent_id.currency_id.code') = 'CZK' then begin
            if (self.GetFieldValueAsFloat('unitprice')*(1- self.GetFieldValueAsFloat('RowDiscount')/100)) > cCZKPass then mPricePass := True;
          end
          else if self.GetFieldValueAsString('parent_id.currency_id.code') = 'EUR' then begin
            if (self.GetFieldValueAsFloat('unitprice')*(1- self.GetFieldValueAsFloat('RowDiscount')/100)) > cEURPass then mPricePass := True;
          end;

          if mPricePass = True then begin
            mContainer_ID:=mOS.SQLSelectFirstAsString(
              'select sco.Storecard_id from storecontainers sco '+
              'join storeunits su on sco.parent_id = su.id '+
              'join storecards sc on su.parent_id = sc.id '+
              'where sc.id = '+QuotedStr(Self.GetFieldValueAsString('storecard_id'))+' '+
              'and su.code = '+QuotedStr(self.GetFieldValueAsString('qunit'))
            ,'');

            self.SetFieldValueAsString('X_Container_ID', mContainer_ID);
          end
          else begin
            self.SetFieldValueAsString('X_Container_ID', '');
          end;
        end;
      end;
    end;
  end;
end;

begin
end.