const
// konstanty pro objednavky
 cDocqueue_ID='B100000101';
 cStore_ID='1B00000101';
 cDivision_ID='1A00000101';


// konstanty pro export
 conSQL0='Select id from storemenu where hidden= ''N'' ';
 conExportID0='1E00000101';
 conDynSource0='C1PBCWYCQVDL342W01C0CX3FCC';
 conFileName0='c:\ABRA\eshop\storemenu.xml';

 conSQL1='Select id from storecards where X_DekorTextil=''A'' and not(category=3) and hidden= ''N'' ';
 conSQL1d='Select id from storecards where hidden= ''N'' and not(category=3) and (correctedat$date>=%s or createdat$date>=%s) ';
 conExportID1='2E00000101';
 conDynSource1='OGQQA2C25JDL342N01C0CX3FCC';
 conFileName1='c:\ABRA\eshop\StoreCards.xml';

 conSQL2='Select ssc.id from storesubcards ssc left join storecards sc on sc.id=ssc.storecard_ID where sc.X_DekorTextil=''A'' and ssc.store_id=''1000000101'' and not(sc.category=3) and sc.hidden= ''N'' ';
 conExportID2='1G00000101';
 conDynSource2='G0XYJHQFQVDL342W01C0CX3FCC';
 conFileName2='c:\ABRA\eshop\StoreQuantity.xml';

 conSQL3='Select id from pricelists where id=''7E00000102'' ';
 conExportID3='1F00000101';
 conDynSource3='WBZSRQS0AZE1342Y01C0CX3FCC';
 conFileName3='c:\ABRA\eshop\StorePrice.xml';



begin
end.