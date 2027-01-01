

{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure AfterSave_Hook(Self: TNxCustomBusinessObject);
 var
mcRows: TNxCustomBusinessMonikerCollection;
   I: integer;
   ole, vysledekDotazu: Variant;
   id_rady_faktur: string;
   RadekCeny: TNxCustomBusinessObject;
   CenaCela :  TNxCustomBusinessObject;

begin
  mcRows := Self.GetLoadedCollectionMonikerForFieldCode(Self.GetFieldCode('Rows'));
  for I := 0 to mcRows.Count-1 do begin
    ole := GetAbraOLEApplication;
    vysledekDotazu := nil;
    vysledekDotazu := GetAbraOLEStrings;
    ole.SQLSelect('Select StorePrices2.amount from StorePrices left Join StorePrices2 on StorePrices.id = StorePrices2.parent_id'
               + ' where StorePrices.storecard_id = '+ QuotedStr(mcRows.BusinessObject[I].GetFieldValueAsString('StoreCard_ID'))
               + ' and StorePrices2.Qunit=' + QuotedStr(mcRows.BusinessObject[I].GetFieldValueAsString('QUnit')) +' and StorePrices2.price_id = '+  QuotedStr('1400000101'), vysledekDotazu );
    if (vysledekDotazu.Count<1) then begin

      // pro jistotu vynulujeme vysledky z minula
      vysledekDotazu := nil;
      vysledekDotazu := GetAbraOLEStrings;
      ole.SQLSelect('Select id from StorePrices where StorePrices.storecard_id = '+ QuotedStr(mcRows.BusinessObject[I].GetFieldValueAsString('StoreCard_ID'))
                 + ' and storeprices.pricelist_id =' + QuotedStr('1000000101'), vysledekDotazu);

      if (vysledekDotazu.Count>0) then begin

        RadekCeny :=  Self.ObjectSpace.CreateObject('GHYLVQXQ3FE13DQC01C0CX3F40');  // vytvoření řádku ceny a přidání
        RadekCeny.New;
        RadekCeny.SetFieldValueAsString('Parent_ID', vysledekDotazu.Strings[0]);
        RadekCeny.SetFieldValueAsString('Price_ID', '1400000101');
        RadekCeny.SetFieldValueAsString('QUnit',mcRows.BusinessObject[I].GetFieldValueAsString('QUnit'));
        RadekCeny.SetFieldValueAsString('UnitRate',mcRows.BusinessObject[I].GetFieldValueAsString('UnitRate'));
        RadekCeny.SetFieldValueAsFloat('Amount',mcRows.BusinessObject[I].GetFieldValueAsFloat('UnitPrice'));
        RadekCeny.Save;
       
      end
      Else begin
        CenaCela :=  Self.ObjectSpace.CreateObject('GDYLVQXQ3FE13DQC01C0CX3F40');     // vytvoření ceny -  položky ceníku
        CenaCela.New;
        CenaCela.SetFieldValueAsString('PriceList_ID','1000000101');
        CenaCela.SetFieldValueAsString('StoreCard_ID', mcRows.BusinessObject[I].GetFieldValueAsString('StoreCard_ID'));
        CenaCela.Save;

        RadekCeny :=  Self.ObjectSpace.CreateObject('GHYLVQXQ3FE13DQC01C0CX3F40');  // vytvoření řádku s cenou
        RadekCeny.New;
        RadekCeny.SetFieldValueAsString('Parent_ID', CenaCela.OID);
        RadekCeny.SetFieldValueAsString('Price_ID', '1400000101');
        RadekCeny.SetFieldValueAsString('QUnit',mcRows.BusinessObject[I].GetFieldValueAsString('QUnit'));
        RadekCeny.SetFieldValueAsString('UnitRate',mcRows.BusinessObject[I].GetFieldValueAsString('UnitRate'));
        RadekCeny.SetFieldValueAsFloat('Amount',mcRows.BusinessObject[I].GetFieldValueAsFloat('UnitPrice'));
        RadekCeny.Save;

      end;
                               


                          //if ( vysledekDotazu.Strings[0] <> '') then ShowMessage(vysledekDotazu.Strings[0]);




                     end
                     else begin
                                  vysledekDotazu := nil;
                                  vysledekDotazu := GetAbraOLEStrings;
                            
                            
                                   ole.SQLSelect('Select StorePrices2.id from StorePrices left Join StorePrices2 on StorePrices.id = StorePrices2.parent_id where StorePrices.storecard_id = '+ QuotedStr(mcRows.BusinessObject[I].GetFieldValueAsString('StoreCard_ID'))+' and StorePrices2.Qunit=' + QuotedStr(mcRows.BusinessObject[I].GetFieldValueAsString('QUnit')) +' and StorePrices2.price_id = '+  QuotedStr('1400000101'), vysledekDotazu );
                                              if (vysledekDotazu.Strings[0] = '') then begin
                                              ShowMessage('Chyba. Neexistuje cena k úpravě.');
                                                Exit;
                                              end;
                        
                                    RadekCeny :=  Self.ObjectSpace.CreateObject('GHYLVQXQ3FE13DQC01C0CX3F40');
                                    RadekCeny.Load(vysledekDotazu.Strings[0], nil);


                                  RadekCeny.SetFieldValueAsFloat('Amount', mcRows.BusinessObject[I].GetFieldValueAsFloat('UnitPrice'));

                                  RadekCeny.Save;


                     end;
               //ShowMessage(mcRows.BusinessObject[I].GetFieldValueAsString('StoreCard_ID'));
               //ShowMessage(mcRows.BusinessObject[I].GetFieldValueAsString('QUnit'));

          end;

end;


{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);

       var
mcRows: TNxCustomBusinessMonikerCollection;

   I: integer;
   marzeVypoctena, marzePredepsana, NovaCena: Double;
   ole, vysledekDotazu, StorePrices2ID, existujeIDceny : Variant;
   id_rady_faktur, id_sortimentniSkupiny: string;
   RadekCeny: TNxCustomBusinessObject;
   CenaCela, SkladovaKarta :  TNxCustomBusinessObject;
   buttonSelected : Integer;
   boRow: TNxCustomBusinessObject;
   mRow: TNxCustomBusinessMonikerCollection;
begin
//  ShowMessage('Po uložení');
    //  mApp := GetAbraOLEApplication;
     mcRows := Self.GetLoadedCollectionMonikerForFieldCode(Self.GetFieldCode('Rows'));
             ole := GetAbraOLEApplication;



           for I := 0 to mcRows.Count-1 do begin
           

           
           
                    vysledekDotazu := nil;
                    vysledekDotazu := GetAbraOLEStrings;
                    ole.SQLSelect('Select Amount from StorePrices left Join StorePrices2 on StorePrices.id = StorePrices2.parent_id where StorePrices.storecard_id = '+ QuotedStr(mcRows.BusinessObject[I].GetFieldValueAsString('StoreCard_ID'))+' and StorePrices2.Qunit=' + QuotedStr(mcRows.BusinessObject[I].GetFieldValueAsString('QUnit')) +' and StorePrices2.price_id = '+  QuotedStr('1000000101'), vysledekDotazu );

                           if (vysledekDotazu.Count < 1) then begin
                                            ShowMessage('Nebyla nalezena cena pro '+mcRows.BusinessObject[I].GetFieldValueAsString('DisplayName')+#13#10+'U tohoto řádku tedy bude doplněna cena dle přiřazené marže.');

                                // začátek
                                
                                            vysledekDotazu := nil;
                                            vysledekDotazu := GetAbraOLEStrings;


                                            SkladovaKarta :=  Self.ObjectSpace.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
                                            SkladovaKarta.Load( mcRows.BusinessObject[I].GetFieldValueAsString('StoreCard_ID'), nil);


                                            id_sortimentniSkupiny := SkladovaKarta.GetFieldValueAsString('StoreAssortmentGroup_ID');

                                            ole.SQLSelect('Select UsualGrossProfit from StoreAssortmentGroups where id='+QuotedStr(id_sortimentniSkupiny) , vysledekDotazu );


                                            if (vysledekDotazu.Count < 1) then begin
                                            ShowMessage('Nebyla nalezena sortimentní skupina u '+mcRows.BusinessObject[I].GetFieldValueAsString('DisplayName')+#13#10+'U tohoto řádku tedy nelze provést kontrolu na marži.');
                                            AResult := true;
                                            Exit;

                                             marzePredepsana :=  StrToFloat(vysledekDotazu.Strings[0]);
                                             if (marzePredepsana - 100) <> 0
                                               then NovaCena := -1*(100*mcRows.BusinessObject[I].GetFieldValueAsFloat('UnitPrice'))/(marzePredepsana-100)
                                               else NovaCena := 0;
                                             


                                             //start

                                               existujeIDceny := nil;
                                               existujeIDceny := GetAbraOLEStrings;
                                             
                                             
                                              ole.SQLSelect('Select id from StorePrices where StorePrices.storecard_id = '+ QuotedStr(mcRows.BusinessObject[I].GetFieldValueAsString('StoreCard_ID')) + ' and storeprices.pricelist_id =' + QuotedStr('1000000101'), existujeIDceny);





                                             if (existujeIDceny.Count>0) then begin


                                             RadekCeny :=  Self.ObjectSpace.CreateObject('GHYLVQXQ3FE13DQC01C0CX3F40');  // vytvoření řádku ceny a přidání
                                             RadekCeny.New;
                                             RadekCeny.SetFieldValueAsString('Parent_ID', vysledekDotazu.Strings[0]);
                                             RadekCeny.SetFieldValueAsString('Price_ID', '1000000101');
                                             RadekCeny.SetFieldValueAsString('QUnit',mcRows.BusinessObject[I].GetFieldValueAsString('QUnit'));
                                             RadekCeny.SetFieldValueAsString('UnitRate',mcRows.BusinessObject[I].GetFieldValueAsString('UnitRate'));
                                             RadekCeny.SetFieldValueAsFloat('Amount',SimpleRoundTo(NovaCena, -2 ));


                                             RadekCeny.Save;
                                             Continue;
                                             end
                                             Else begin
                                             CenaCela :=  Self.ObjectSpace.CreateObject('GDYLVQXQ3FE13DQC01C0CX3F40');     // vytvoření ceny -  položky ceníku
                                             CenaCela.New;
                                             CenaCela.SetFieldValueAsString('PriceList_ID','1000000101');
                                             CenaCela.SetFieldValueAsString('StoreCard_ID', mcRows.BusinessObject[I].GetFieldValueAsString('StoreCard_ID'));
                                             
                                             mRow := CenaCela.GetCollectionMonikerForFieldCode(CenaCela.GetFieldCode('PriceRows'));
                                             
                                             RadekCeny := mRow.AddNewObject;

                                             //RadekCeny :=  Self.ObjectSpace.CreateObject('GHYLVQXQ3FE13DQC01C0CX3F40');  // vytvoření řádku s cenou
                                             //RadekCeny.New;
                                             //RadekCeny.SetFieldValueAsString('Parent_ID', CenaCela.OID);

                                             RadekCeny.SetFieldValueAsString('Price_ID', '1000000101');
                                             RadekCeny.SetFieldValueAsString('QUnit',mcRows.BusinessObject[I].GetFieldValueAsString('QUnit'));
                                             RadekCeny.SetFieldValueAsString('UnitRate',mcRows.BusinessObject[I].GetFieldValueAsString('UnitRate'));
                                             RadekCeny.SetFieldValueAsFloat('Amount',SimpleRoundTo(NovaCena, -2 ));

                                             //RadekCeny.Save;
                                             
                                             CenaCela.Save;
                                             
                                             Continue;

                                             end;

                                             
                                             
                                             
                                             
                                             //end









                                            end;
                            end;







                    //ShowMessage('Prodejní cena:'+vysledekDotazu.Strings[0] );

                    if StrToFloat(vysledekDotazu.Strings[0]) <> 0
                      then marzeVypoctena := (100*(StrToFloat(vysledekDotazu.Strings[0])-mcRows.BusinessObject[I].GetFieldValueAsFloat('UnitPrice') )/StrToFloat(vysledekDotazu.Strings[0]))
                      else marzeVypoctena := 0;

                 // ID skladové karty    mcRows.BusinessObject[I].GetFieldValueAsString('StoreCard_ID')

                    SkladovaKarta :=  Self.ObjectSpace.CreateObject('C3V5QDVZ5BDL342M01C0CX3FCC');
                    SkladovaKarta.Load( mcRows.BusinessObject[I].GetFieldValueAsString('StoreCard_ID'), nil);


                    id_sortimentniSkupiny := SkladovaKarta.GetFieldValueAsString('StoreAssortmentGroup_ID');
                    //ShowMessage('Id sortimentni skupiny: '+id_sortimentniSkupiny);



                    //ShowMessage('Marže vypočtená:'+ FloatToStr( marzeVypoctena ) );


               vysledekDotazu := nil;
               vysledekDotazu := GetAbraOLEStrings;
               

                ole.SQLSelect('Select UsualGrossProfit from StoreAssortmentGroups where id='+QuotedStr(id_sortimentniSkupiny) , vysledekDotazu );


                                if (vysledekDotazu.Count < 1) then begin
                                ShowMessage('Nebyla nalezena sortimentní skupina u '+mcRows.BusinessObject[I].GetFieldValueAsString('DisplayName')+#13#10+'U tohoto řádku tedy nelze provést kontrolu na marži.');
                                 AResult := true;
                                Exit;

                                end;

                       marzePredepsana :=  StrToFloat(vysledekDotazu.Strings[0]);
                       marzePredepsana := SimpleRoundTo(marzePredepsana,-2);
                       //ShowMessage('marzePredepsana: '+vysledekDotazu.Strings[0]);

                       if (marzePredepsana > marzeVypoctena) then begin


                         if (marzePredepsana - 100) <> 0
                           then  NovaCena := -1*(100*mcRows.BusinessObject[I].GetFieldValueAsFloat('UnitPrice'))/(marzePredepsana-100)
                           else NovaCena := 0;



                           buttonSelected := MessageDlg('Pozor! Není dodržena předepsaná marže u položky řádku: '+ mcRows.BusinessObject[I].GetFieldValueAsString('Text')  +', která má činit: '+vysledekDotazu.Strings[0]+'%'+#13#10+'Momentální marže je:'+FloatToStr(SimpleRoundTo(marzeVypoctena,-2))+'%'+#13#10+'Klepnutím na OK přijmete cenu s předepsanou marží: '+FloatToStr(SimpleRoundTo(NovaCena,-2))+'Kč'+#13#10+'Klepnutím na storno ponecháte Vaši původní cenu'  ,mtConfirmation, mbOKCancel, 0);

                             // Show the button type selected
                                if buttonSelected = mrOK     then begin
                                      ole := GetAbraOLEApplication;

                                      StorePrices2ID := nil;
                                      StorePrices2ID := GetAbraOLEStrings;

                                     // ole.SQLSelect('Select id from StorePrices where StorePrices.storecard_id = '+ QuotedStr(mcRows.BusinessObject[I].GetFieldValueAsString('StoreCard_ID')) + ' and storeprices.pricelist_id =' + QuotedStr('1000000101'), vysledekDotazu);


                                      ole.SQLSelect('Select StorePrices2.id from StorePrices left Join StorePrices2 on StorePrices.id = StorePrices2.parent_id where StorePrices.storecard_id = '+ QuotedStr(mcRows.BusinessObject[I].GetFieldValueAsString('StoreCard_ID'))+' and StorePrices2.Qunit=' + QuotedStr(mcRows.BusinessObject[I].GetFieldValueAsString('QUnit')) +' and StorePrices2.price_id = '+  QuotedStr('1000000101'), StorePrices2ID );

                                      //ShowMessage('po4et zaznamu:!!!!!!'+IntToStr(StorePrices2ID.Count));

                                      if (StorePrices2ID.Count<1) then begin



                                        
                                        CenaCela :=  Self.ObjectSpace.CreateObject('GDYLVQXQ3FE13DQC01C0CX3F40');
                                        CenaCela.New;
                                        CenaCela.SetFieldValueAsString('PriceList_ID','1000000101');
                                        CenaCela.SetFieldValueAsString('StoreCard_ID', mcRows.BusinessObject[I].GetFieldValueAsString('StoreCard_ID'));

                                        mRow := CenaCela.GetCollectionMonikerForFieldCode(CenaCela.GetFieldCode('PriceRows'));

                                        RadekCeny := mRow.AddNewObject;
                                        //RadekCeny :=  Self.ObjectSpace.CreateObject('GHYLVQXQ3FE13DQC01C0CX3F40');
                                        //RadekCeny.New;
                                        //RadekCeny.SetFieldValueAsString('Parent_ID', CenaCela.OID);

                                        RadekCeny.SetFieldValueAsString('Price_ID', '1000000101');
                                        RadekCeny.SetFieldValueAsString('QUnit',mcRows.BusinessObject[I].GetFieldValueAsString('QUnit'));
                                        RadekCeny.SetFieldValueAsString('UnitRate',mcRows.BusinessObject[I].GetFieldValueAsString('UnitRate'));
                                        RadekCeny.SetFieldValueAsFloat('Amount',SimpleRoundTo(NovaCena,-2));

                                        //RadekCeny.Save;
                                        CenaCela.Save;

                                      end;
                                      
                                       if (StorePrices2ID.Count>0) then begin
                                       
                                             vysledekDotazu := nil;
                                             vysledekDotazu := GetAbraOLEStrings;


                                      ole.SQLSelect('Select id from StorePrices where StorePrices.storecard_id = '+ QuotedStr(mcRows.BusinessObject[I].GetFieldValueAsString('StoreCard_ID')) + ' and storeprices.pricelist_id =' + QuotedStr('1000000101'), vysledekDotazu);



                                       
                                       
                                               RadekCeny :=  Self.ObjectSpace.CreateObject('GHYLVQXQ3FE13DQC01C0CX3F40');
                                               RadekCeny.load(StorePrices2ID.strings[0], nil);
                                               RadekCeny.SetFieldValueAsString('Parent_ID', vysledekDotazu.Strings[0]);
                                               RadekCeny.SetFieldValueAsString('Price_ID', '1000000101');
                                               RadekCeny.SetFieldValueAsString('QUnit',mcRows.BusinessObject[I].GetFieldValueAsString('QUnit'));
                                               RadekCeny.SetFieldValueAsString('UnitRate',mcRows.BusinessObject[I].GetFieldValueAsString('UnitRate'));
                                               RadekCeny.SetFieldValueAsFloat('Amount',SimpleRoundTo(NovaCena, -2));
                                               RadekCeny.Save;
                                       
                                       
                                       
                                       
                                       end;



                                end;

                       end;

          end;


           AResult := true;
end;

begin
end.