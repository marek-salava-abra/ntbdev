procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
Var
  AOS: TNxCustomObjectSpace;
  PaymentTypeID: string;
  EmailTo, Subject, Body: string;
  FirmID, DivisionID, OrderID, OrderNumber: string;
begin
  AOS := Self.GetObjectSpace;

  PaymentTypeID := Self.GetFieldValueAsString('PaymentType_ID');

  // 1310000101 = Na fakturu se splatností
  if PaymentTypeID = '1310000101' then
  begin
    OrderNumber := Self.GetFieldValueAsString('ExternalNumber');

    // Nastavení e-mailu
    EmailTo := 'eshop@firma.cz'; // Změň na reálnou adresu
    Subject := 'Objednávka na fakturu: ' + OrderNumber;
    Body := 'Byla přijata objednávka s platbou na fakturu se splatností.' + #13#10 +
            'Číslo objednávky: ' + OrderNumber + #13#10 +
            'Zkontrolujte, prosím, zákazníka.';

    FirmID := Self.GetFieldValueAsString('Firm_ID');
    DivisionID := Self.GetFieldValueAsString('Division_ID');
    OrderID := Self.GetFieldValueAsString('ID');

    // Zavolání procedury pro odeslání interního e-mailu
    SendInternalMail(
      AOS,
      EmailTo,
      '', '', // CC, BCC
      Subject,
      Body,
      '', // Příloha
      FirmID,
      DivisionID,
      OrderID,
      '', // ReplyTo
      '', '' // To2, To3
    );
  end;
end;
