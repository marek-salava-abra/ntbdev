const
  // Stavy dokladu
  ReceiptCard_Status_ID_K_Vyskladneni                   = '2000000001';

  BillOfDelivery_Status_ID_K_Vyskladneni                = '2000000001';

  RefundedBillOfDelivery_Status_ID_K_Vyskladneni        = '2000000001';

  RefundedReceiptCard_Status_ID_K_Vyskladneni           = '2000000001';

  OutgoingTransfer_Status_ID_K_Vyskladneni              = '2000000001';

  IncomingTransfer_Status_ID_K_Vyskladneni              = '2000000001';

  ShippingList_Status_ID_K_Vyskladneni                  = '';

  RemovalList_Status_ID_K_Vyskladneni                   = '';

  JobOrder_Status_ID_K_Vyskladneni                      = '';

  MaterialDistribution_Status_ID_K_Vyskladneni          = '';

  ProductReception_Status_ID_K_Vyskladneni              = '';

  RefundedMaterialDistribution_Status_ID_K_Vyskladneni  = '';

  ReceivedOrder_Status_ID_K_Vyskladneni                 = '';

  IssuedOrder_Status_ID_K_Vyskladneni                   = '';

  OutgoingSubstitution_Status_ID_K_Vyskladneni          = '';

  IncomingSubstitution_Status_ID_K_Vyskladneni          = '';

  OutgoingTransformation_Status_ID_K_Vyskladneni        = '';

  IncomingTransformation_Status_ID_K_Vyskladneni        = '';

  WorkshopSchedule_Status_ID_K_Vyskladneni              = '';


  // Přechody mezi stavy
  ReceiptCard_SwitchRule_ID_Zahajeni                    = '3010000101';
  ReceiptCard_SwitchRule_ID_Preruseni                   = '4010000101';
  ReceiptCard_SwitchRule_ID_Ukonceni                    = '7010000101';
  ReceiptCard_SwitchRule_ID_Oddeleni                    = '';
  ReceiptCard_SwitchRule_ID_Vytvoreni                   = '7000000101';

  BillOfDelivery_SwitchRule_ID_Zahajeni                 = '1010000101';
  BillOfDelivery_SwitchRule_ID_Preruseni                = '2010000101';
  BillOfDelivery_SwitchRule_ID_Ukonceni                 = '5010000101';
  BillOfDelivery_SwitchRule_ID_Oddeleni                 = '';
  BillOfDelivery_SwitchRule_ID_Vytvoreni                = '5000000101';

  RefundedBillOfDelivery_SwitchRule_ID_Zahajeni         = 'D030000101';
  RefundedBillOfDelivery_SwitchRule_ID_Preruseni        = 'E030000101';
  RefundedBillOfDelivery_SwitchRule_ID_Ukonceni         = 'F030000101';
  RefundedBillOfDelivery_SwitchRule_ID_Oddeleni         = '';
  RefundedBillOfDelivery_SwitchRule_ID_Vytvoreni        = '2040000101';

  OutgoingTransfer_SwitchRule_ID_Zahajeni               = '9010000101';
  OutgoingTransfer_SwitchRule_ID_Preruseni              = 'A010000101';
  OutgoingTransfer_SwitchRule_ID_Ukonceni               = 'B010000101';
  OutgoingTransfer_SwitchRule_ID_Oddeleni               = '';
  OutgoingTransfer_SwitchRule_ID_Vytvoreni              = 'D010000101';

  IncomingTransfer_SwitchRule_ID_Zahajeni               = 'F010000101';
  IncomingTransfer_SwitchRule_ID_Preruseni              = 'G010000101';
  IncomingTransfer_SwitchRule_ID_Ukonceni               = 'H010000101';
  IncomingTransfer_SwitchRule_ID_Oddeleni               = '';
  IncomingTransfer_SwitchRule_ID_Vytvoreni              = 'I010000101';

  RefundedReceiptCard_SwitchRule_ID_Zahajeni            = '5040000101';
  RefundedReceiptCard_SwitchRule_ID_Preruseni           = 'A040000101';
  RefundedReceiptCard_SwitchRule_ID_Ukonceni            = '6040000101';
  RefundedReceiptCard_SwitchRule_ID_Oddeleni            = '';
  RefundedReceiptCard_SwitchRule_ID_Vytvoreni           = '9040000101';

  JobOrder_SwitchRule_ID_Zahajeni                       = '';
  JobOrder_SwitchRule_ID_Preruseni                      = '';
  JobOrder_SwitchRule_ID_Ukonceni                       = '';

  ShippingList_SwitchRule_ID_Zahajeni                   = '';
  ShippingList_SwitchRule_ID_Preruseni                  = '';
  ShippingList_SwitchRule_ID_Ukonceni                   = '';
  ShippingList_SwitchRule_ID_Oddeleni                   = '';
  ShippingList_SwitchRule_ID_Vytvoreni                  = '';

  RemovalList_SwitchRule_ID_Zahajeni                    = '';
  RemovalList_SwitchRule_ID_Preruseni                   = '';
  RemovalList_SwitchRule_ID_Ukonceni                    = '';
  RemovalList_SwitchRule_ID_Oddeleni                    = '';
  RemovalList_SwitchRule_ID_Vytvoreni                   = '';

  MaterialDistribution_SwitchRule_ID_Zahajeni           = '';
  MaterialDistribution_SwitchRule_ID_Preruseni          = '';
  MaterialDistribution_SwitchRule_ID_Ukonceni           = '';
  MaterialDistribution_SwitchRule_ID_Oddeleni           = '';
  MaterialDistribution_SwitchRule_ID_Vytvoreni          = '';

  ProductReception_SwitchRule_ID_Zahajeni               = '';
  ProductReception_SwitchRule_ID_Preruseni              = '';
  ProductReception_SwitchRule_ID_Ukonceni               = '';
  ProductReception_SwitchRule_ID_Vytvoreni              = '';

  RefundedMaterialDistribution_SwitchRule_ID_Zahajeni   = '';
  RefundedMaterialDistribution_SwitchRule_ID_Preruseni  = '';
  RefundedMaterialDistribution_SwitchRule_ID_Ukonceni   = '';
  RefundedMaterialDistribution_SwitchRule_ID_Vytvoreni  = '';

  ReceivedOrder_SwitchRule_ID_Vytvoreni                 = '';

  IssuedOrder_SwitchRule_ID_Zahajeni                    = '';
  IssuedOrder_SwitchRule_ID_Preruseni                   = '';
  IssuedOrder_SwitchRule_ID_Ukonceni                    = '';
  IssuedOrder_SwitchRule_ID_Oddeleni                    = '';
  IssuedOrder_SwitchRule_ID_Vytvoreni                   = '';

  WorkshopSchedule_SwitchRule_ID_Zahajeni               = '';
  WorkshopSchedule_SwitchRule_ID_Preruseni              = '';
  WorkshopSchedule_SwitchRule_ID_Ukonceni               = '';
  WorkshopSchedule_SwitchRule_ID_Vytvoreni              = '';

  OutgoingSubstitution_SwitchRule_ID_Zahajeni           = '';
  OutgoingSubstitution_SwitchRule_ID_Preruseni          = '';
  OutgoingSubstitution_SwitchRule_ID_Ukonceni           = '';
  OutgoingSubstitution_SwitchRule_ID_Oddeleni           = '';
  OutgoingSubstitution_SwitchRule_ID_Vytvoreni          = '';

  IncomingSubstitution_SwitchRule_ID_Zahajeni           = '';
  IncomingSubstitution_SwitchRule_ID_Preruseni          = '';
  IncomingSubstitution_SwitchRule_ID_Ukonceni           = '';
  IncomingSubstitution_SwitchRule_ID_Oddeleni           = '';
  IncomingSubstitution_SwitchRule_ID_Vytvoreni          = '';

  OutgoingTransformation_SwitchRule_ID_Zahajeni         = '';
  OutgoingTransformation_SwitchRule_ID_Preruseni        = '';
  OutgoingTransformation_SwitchRule_ID_Ukonceni         = '';
  OutgoingTransformation_SwitchRule_ID_Oddeleni         = '';
  OutgoingTransformation_SwitchRule_ID_Vytvoreni        = '';

  IncomingTransformation_SwitchRule_ID_Zahajeni         = '';
  IncomingTransformation_SwitchRule_ID_Preruseni        = '';
  IncomingTransformation_SwitchRule_ID_Ukonceni         = '';
  IncomingTransformation_SwitchRule_ID_Oddeleni         = '';
  IncomingTransformation_SwitchRule_ID_Vytvoreni        = '';

begin
end.