const
// konstanty pro objednavky
 cDocqueue_ID='1400000101';
 cStore_ID='1000000101';
 cDivision_ID='1000000101';
 
// konstanty pro export
 conSQL0='Select id from storemenu where hidden= ''N'' ';
 conExportID0='1600000101';
 conDynSource0='C1PBCWYCQVDL342W01C0CX3FCC';
 conFileName0='c:\eshop\storemenu.xml';

 conSQL1='Select id from storecards where hidden= ''N'' ';
 conSQL1d='Select sc.id from storecards sc '+
          'where (sc.hidden= ''N'' and (sc.correctedat$date>=%s or sc.createdat$date>=%s)) ';
 conExportID1='1700000101';
 conDynSource1='OGQQA2C25JDL342N01C0CX3FCC';
 conFileName1='c:\eshop\StoreCards.xml';

 conSQL2='Select id from firms where hidden= ''N'' and firm_id is null ';
 conSQL2d='Select id from firms where hidden= ''N'' and firm_id is null  and (correctedat$date>=%s or createdat$date>=%s) ';
 conExportID2='6500000101';
 conDynSource2='W0DR1FTE3JD13ACL03KIU0CLP4';
 conFileName2='c:\eshop\firm.xml';

 conSQL3='Select id from DealerDiscounts where hidden= ''N'' ';
 conExportID3='1200000101';
 conDynSource3='GJMJIUL1ARDL3CL100C4RHECN0';
 conFileName3='c:\eshop\dealerdiscount.xml';
 
 conSQL4='Select storecard_id from storesubcards';
 conExportID4='2700000101';
 conDynSource4='G0XYJHQFQVDL342W01C0CX3FCC';
 conFileName4='c:\eshop\StoreCardsQuantity.xml';
 
 conSQL5='Select id from TRANSPORTATIONTYPES where hidden= ''N'' ';
 conExportID5='1300000101';
 conDynSource5='O1DP5VNYGZE13C5T00CA141B44';
 conFileName5='c:\eshop\Transports.xml';
 
 conSQL6='Select id from PAYMENTTYPES where hidden= ''N'' ';
 conExportID6='2300000101';
 conDynSource6='O5DP5VNYGZE13C5T00CA141B44';
 conFileName6='c:\eshop\payment.xml';
 
 conSQL7='Select id from actionpricelists where hidden= ''N'' ';
 conExportID7='4C00000101';
 conDynSource7='LFE4AI3GSCL4DHC4LQ04IMNRCG';
 conFileName7='c:\eshop\actionstoreprices.xml';

 conSQL8='Select id from defrolldata where clsid=''0OEYVCB12ROONHEU3PF1KK2SDG'' and hidden= ''N'' ';
 conExportID8='2D00000101';
 conDynSource8='5IRQVOY2IRY4RAIVIRYT3N2UQC';
 conFileName8='c:\eshop\Options.xml';

 conSQL9='Select id from defrolldata where clsid=''QJWKIDJYWCB4PANWUDMHNKA1R0'' and hidden= ''N'' ';
 conExportID9='1D00000101';
 conDynSource9='JMJV0ZDBPE0432NXSXCTW5WPMS';
 conFileName9='c:\eshop\Materials.xml';
 
 conSQL10='Select id from defrolldata where clsid=''TDSFJ5AVLWLOFCM30VCB2GL3XS'' and hidden= ''N'' ';
 conExportID10='1E00000101';
 conDynSource10='C44LDZQBQK04RJUL1ZGU3H3F1K';
 conFileName10='c:\eshop\Dimensions.xml';
 
 conSQL11='Select id from defrolldata where clsid=''NWQKTX3FKC34DDF2SM1XBNVJG0'' and hidden= ''N'' ';
 conExportID11='2E00000101';
 conDynSource11='XGHHVMNM0YVOTHT0QOQQENJSJK';
 conFileName11='c:\eshop\Design.xml';
 
 conSQL12='Select id from defrolldata where clsid=''R3ZKG15HG5X4XFFAGETQQ35XCK'' and hidden= ''N'' ';
 conExportID12='1G00000101';
 conDynSource12='3SQFLMMADHH4DJTMVX2TH0D4O0';
 conFileName12='c:\eshop\symbols.xml';
 
 conSQL13='Select id from defrolldata where clsid=''DJYFZ2D001L4VBB0GZHBJ52EW0'' and hidden= ''N'' ';
 conExportID13='1H00000101';
 conDynSource13='TEKBUB4L0RU4BDFZHZAZW3HEDK';
 conFileName13='c:\eshop\logos.xml';

 conSQL14='Select id from defrolldata where clsid=''FIFJJQSJ4RXOJCTTK1OJBDCYYC'' and hidden= ''N'' ';
 conExportID14='1I00000101';
 conDynSource14='RYCI1GGFGNKOV2SWBAHTNZXKNK';
 conFileName14='c:\eshop\logos.xml';

 conSQL15='Select id from firms where hidden= ''A'' or firm_id is not null ';
 //conSQL2d='Select id from firms where hidden= ''N'' and firm_id is null  and (correctedat$date>=%s or createdat$date>=%s) ';
 conExportID15='1100000101';
 conDynSource15='W0DR1FTE3JD13ACL03KIU0CLP4';
 conFileName15='c:\eshop\firmd.xml';

 conSQL16='Select id from pricelists where not(id=''pricelists'') ';
 conExportID16='2100000101';
 conDynSource16='WBZSRQS0AZE1342Y01C0CX3FCC';
 conFileName16='c:\eshop\StorePrices.xml';


begin
end.