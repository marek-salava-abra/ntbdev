{
Validace před uzavřením účtenky.
}
procedure BeforeCloseDocument_Hook(AContext: TNxContext; aDocument: TNxCustomBusinessObject; var AResult: Boolean; var aErrorMessage: string);
var
 mPayments:TNxCustomBusinessMonikerCollection;
 i:integer;
 mBool:Boolean;
begin
 mBool:=True;
 mPayments:=aDocument.GetLoadedCollectionMonikerForFieldCode(aDocument.GetFieldCode('Payments'));
 for i:=0 to mPayments.CountOfNotDeleted-1 do begin
   if mBool then begin
      if mPayments.BusinessObject[i].GetFieldValueAsString('PaymentType_ID')='1100000101' then mBool:=false;
   end;
 end;
 if aDocument.GetFieldValueAsBoolean('OverPayment') and not(mBool) then begin
   aErrorMessage:='POZOR hradíte kartou více než je hodnota účtenky.';
   AResult:=False;
 end;
end;

begin
end.