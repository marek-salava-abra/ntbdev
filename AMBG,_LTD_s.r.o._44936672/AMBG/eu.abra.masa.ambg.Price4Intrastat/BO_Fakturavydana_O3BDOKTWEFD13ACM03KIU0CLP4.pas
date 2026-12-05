
{
Umožňuje ovlivnit validaci.

procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mRows:TNxCustomBusinessMonikerCollection;
 i:integer;
 mRowBO:TNxCustomBusinessObject;
begin
 if self.GetFieldValueAsInteger('TradeType')>1 then begin
  mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
  for i:=0 to mRows.count-1 do begin
    mRowBO:=mRows.BusinessObject[i];
    if mRowBO.GetFieldValueAsInteger('RowType')=3 then begin
      if mRowBO.GetFieldValueAsString('StoreCard_ID.IntrastatCommodity_ID.Code')='42023210' then begin
        if mRowBO.GetFieldValueAsFloat('RowDiscount')=100 then begin

        end;
      end;
    end;
  end;
 end;
end; }

{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
var
 mRows:TNxCustomBusinessMonikerCollection;
 i:integer;
 mRowBO:TNxCustomBusinessObject;
 mAmount:Extended;
begin
 if self.GetFieldValueAsInteger('TradeType')>1 then begin
  mRows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
  for i:=0 to mRows.count-1 do begin
    mRowBO:=mRows.BusinessObject[i];
    if mRowBO.GetFieldValueAsInteger('RowType')=3 then begin
      if mRowBO.GetFieldValueAsString('StoreCard_ID.IntrastatCommodity_ID.Code')='42023210' then begin
        if mRowBO.GetFieldValueAsFloat('RowDiscount')=100 then begin
         try
          mAmount:=mRowBO.GetFieldValueAsFloat('TotalPrice')*(self.GetFieldValueAsFloat('CurrRate')/self.GetFieldValueAsFloat('RefCurrRate'));
          self.ObjectSpace.SQLExecute('update issuedinvoices2 set tointrastat='+Quotedstr('A')+', localintrastatamount='+NxFloatToIBStr(mAmount)+' where id='+QuotedStr(mRowBO.OID));
         except
          CFxLog.SaveLog(NxCreateContext(self.ObjectSpace),'LOGS','Update intrastat',ExceptionMessage,2,Now);
         end;
        end;
      end;
    end;
  end;
 end;
end;

begin
end.