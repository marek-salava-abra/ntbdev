procedure ZpracujSouborZFronty (OS: TNxCustomObjectSpace; var ProcessContinue: Boolean; Directory: string; FileName: string);
begin
  ProcessContinue := ImportFile(OS, Directory + '\' + FileName,Directory,filename);
end;


function ImportFile(OS: TNxCustomObjectSpace; AFileName: string;directory: string;filename: string) : Boolean;
var
  mXMLHead : TNxScriptingXMLWrapper;
  mDoklad : string;
  i,ii : integer;
  mres: TStringList;
  mID: String;
  aaaaa: string;
  x:integer;
  aa:Double;
  mfirm: TNxCustomBusinessObject;
  mrow: TNxCustomBusinessObject;
  mbusorder: TNxCustomBusinessObject;
  maddress: TNxCustomBusinessObject;
  mhead: TNxHeaderBusinessObject;
  mIDdoklad,mID_odberatel, mID_dodavatel, mID_Docqueue, mID_BusOrder,mID_Division, mID_Country, mID_Currency,mID_Vatrate,mID_Row: string;
  aresult:Boolean;
  mexistuje:string;
  oprava : boolean;
  mMon : TNxCustomBusinessMonikerCollection;
begin
  NxScriptingLog.EnterSection('ImportFile', logNotice);
  try
    if not FileExists(AFileName) then begin
      Result := False;
      exit;
    end;

    try
      mXMLHead := TNxScriptingXMLWrapper.Create;
      try
        mXMLHead.loadFromFile(AFileName);

        mDoklad := mXMLHead.getElementAsString('ABRADocument');
        mXMLHead.getElementAsString('ABRADocument.Customer');

 mID_odberatel:='';
 mID_dodavatel:='';
 mID_Docqueue:='';
 mID_BusOrder:='';
 mID_Division:='';
 mID_Country:='';
 mID_Currency:='';
 mID_row:='';
 mexistuje:='';

 oprava:=false;

// dokument
                        os.CreateObject('4K3EXM5PQBCL35CH000ILPWJF4');
                        mRes := TStringList.Create;
                        try
                                OS.SQLSelect(format('SELECT ID FROM ReceivedOrders WHERE ExternalNumber=''%s'' order by id', [mXMLHead.getElementAsString('ABRADocument.ExternalNumber')]), mRes);      //hledám id dokladu
                             if mRes.Count > 0 then begin       // záznam nalezen
                                        mID := mRes.Strings[0];
                                        oprava:= true;
                                end;
                        finally
                                mRes.Free;
                        end;
               mexistuje:=mID;


if 'A'='A' then begin
                mID_Docqueue:='1710000101';

// odberatel
{        if mXMLHead.getElementAsString('ABRADocument.Customer')='' then begin    // kontrolliji ID
               if mXMLHead.getElementAsString('ABRADocument.Customer.Name')<>'' then begin // kontroluji název firmy
                        os.CreateObject('4K3EXM5PQBCL35CH000ILPWJF4');
                        mRes := TStringList.Create;
                        try
                                OS.SQLSelect(format('SELECT ID FROM Firms A WHERE Name=''%s'' AND A.Hidden=''N'' order by id', [(mXMLHead.getElementAsString('ABRADocument.Customer.Name'))]), mRes);      //hledám id firmy

                                if mRes.Count = 1 then begin       // záznam nalezen
                                       mfirm:= OS.CreateObject('4K3EXM5PQBCL35CH000ILPWJF4');
                                              mID := mRes.Strings[0];
                                              mFirm.Load(mID,nil) ;
                                              if (mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.GetFieldValueAsString('PostCode') = mXMLHead.getElementAsString('ABRADocument.Customer.ResidenceAddress.PostCode')) AND
                                                (mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.GetFieldValueAsString('Street') = mXMLHead.getElementAsString('ABRADocument.Customer.ResidenceAddress.Street')) AND
                                                (mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.GetFieldValueAsString('City') = mXMLHead.getElementAsString('ABRADocument.Customer.ResidenceAddress.City')) then begin
                                                        mID_odberatel := mRes.Strings[0];
                                              end;

                                end;
                                if mRes.Count > 1 then begin       // záznam nalezen

                                         for ii:=0 to mRes.count-1 do begin
                                              mfirm:= OS.CreateObject('4K3EXM5PQBCL35CH000ILPWJF4');
                                              mID := mRes.Strings[ii];
                                              mFirm.Load(mID,nil) ;
                                              if (mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.GetFieldValueAsString('PostCode') = mXMLHead.getElementAsString('ABRADocument.Customer.ResidenceAddress.PostCode')) AND
                                                (mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.GetFieldValueAsString('Street') = mXMLHead.getElementAsString('ABRADocument.Customer.ResidenceAddress.Street')) AND
                                                (mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.GetFieldValueAsString('City') = mXMLHead.getElementAsString('ABRADocument.Customer.ResidenceAddress.City')) then begin
                                                        mID_odberatel := mRes.Strings[ii];
                                              end;

                                         end;

                                end;

                                 if mID_odberatel='' then begin                // zaznam neexistuje založím nový
                                        mfirm:= OS.CreateObject('4K3EXM5PQBCL35CH000ILPWJF4');
                                        try

                                                mFirm.New;
                                                mFirm.Prefill;
                                                mFirm.SetFieldValueAsString('Code', mXMLHead.getElementAsString('ABRADocument.Customer.OrgIdentNumber'));
                                                mFirm.SetFieldValueAsString('Name', copy(mXMLHead.getElementAsString('ABRADocument.Customer.Name'),1,200));
                                                mFirm.SetFieldValueAsString('OrgIdentNumber',copy(mXMLHead.getElementAsString('ABRADocument.Customer.OrgIdentNumber'),1,15));
                                                mFirm.SetFieldValueAsString('VATIdentNumber', copy(mXMLHead.getElementAsString('ABRADocument.Customer.VATOrgIdentNumber'),1,20));
                                                mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('PostCode',copy(mXMLHead.getElementAsString('ABRADocument.Customer.ResidenceAddress.PostCode'),1,9));
                                                mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('Street',copy(mXMLHead.getElementAsString('ABRADocument.Customer.ResidenceAddress.Street'),1,60));
                                                mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('City',copy(mXMLHead.getElementAsString('ABRADocument.Customer.ResidenceAddress.City'),1,60));
                                                mFirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_ID')).BusinessObject.SetFieldValueAsString('CountryCode',mXMLHead.getElementAsString('ABRADocument.Customer.ResidenceAddress.CountryCode'));
                                                mfirm.Save;
                                                mID_odberatel:=mfirm.oid;
                                        finally
                                                mfirm.Free;
                                        end;

                                end;
                        finally
                                mRes.Free;
                        end;
                end;
        end;
 }
        mID_odberatel:='1WD1000101';
        mid:='';


// Země
                if mXMLHead.getElementAsString('ABRADocument.CountryCode')<>'' then begin // kontroluji název země
                        os.CreateObject('4K3EXM5PQBCL35CH000ILPWJF4');
                        mRes := TStringList.Create;
                        try
                                OS.SQLSelect(format('SELECT ID FROM Countries A WHERE Code=''%s'' AND A.Hidden=''N'' order by id', [mXMLHead.getElementAsString('ABRADocument.CountryCode')]), mRes);      //hledám id firmy
                             if mRes.Count > 0 then begin       // záznam nalezen
                                        mID := mRes.Strings[0];
                                end;
                        finally
                                mRes.Free;
                        end;
                end;
                mID_Country:=mID;
                mid:='';
// Měna
                if mXMLHead.getElementAsString('ABRADocument.CurrencyCode')<>'' then begin // kontroluji kód měny
                        os.CreateObject('4K3EXM5PQBCL35CH000ILPWJF4');
                        mRes := TStringList.Create;
                        try
                                OS.SQLSelect(format('SELECT ID FROM Currencies A WHERE Code=''%s'' AND A.Hidden=''N'' order by id', [mXMLHead.getElementAsString('ABRADocument.CurrencyCode')]), mRes);      //hledám id firmy
                             if mRes.Count > 0 then begin       // záznam nalezen
                                        mID := mRes.Strings[0];
                                end;
                        finally
                                mRes.Free;
                        end;
                end;
                mID_Currency:=mID;
                mID:='';



        mHead := TNxHeaderBusinessObject(OS.CreateObject('01CPMINJW3DL342X01C0CX3FCC'));

        if oprava=false then begin
              mHead.New;
              mHead.Prefill;

              mHead.SetFieldValueAsString('DocQueue_ID', '1710000101');
//              mHead.SetFieldValueAsString('Ordnumber',mXMLHead.getElementAsString('ABRADocument.Ordnumber'));
              mHead.SetFieldValueAsInteger('TradeType', StrToInt(mXMLHead.getElementAsString('ABRADocument.TradeType')));
              mHead.SetFieldValueAsString('Country_id', mID_Country);
       end;
        if oprava =true then begin
              mHead.load(mexistuje,nil);
        end;
//                    mHead.Prefill;
                                  mHead.SetFieldValueAsString('DocQueue_ID', '1710000101');

mHead.SetFieldValueAsString('ExternalNumber',mXMLHead.getElementAsString('ABRADocument.ExternalNumber'));
//                    mHead.SetFieldValueAsstring('Firm_ID', mID_odberatel);

                    if (mXMLHead.getElementAsstring('ABRADocument.VATDocument'))='A' then mHead.SetFieldValueAsBoolean('VATDocument',true );
                    if (mXMLHead.getElementAsstring('ABRADocument.VATDocument'))<>'A' then mHead.SetFieldValueAsBoolean('VATDocument',false );
                    if (mXMLHead.getElementAsstring('ABRADocument.PricesWithVAT'))='A' then mHead.SetFieldValueAsBoolean('PricesWithVAT', true);
                    if (mXMLHead.getElementAsstring('ABRADocument.PricesWithVAT'))<>'A' then mHead.SetFieldValueAsBoolean('PricesWithVAT', false);

                    mHead.SetFieldValueAsString('Description', mXMLHead.getElementAsString('ABRADocument.Description'));
//                    mHead.SetFieldValueAsFloat('VATRounding', strtofloat(mXMLHead.getElementAsString('ABRADocument.VATRounding')));
//                    mHead.SetFieldValueAsFloat('TotalRounding', strtofloat(mXMLHead.getElementAsString('ABRADocument.TotalRounding')));

                    mHead.SetFieldValueAsString('Country_ID', mID_Country);
                    mHead.SetFieldValueAsString('Currency_ID', mID_Currency);




// dohledani radku
                if mexistuje<>'' then begin // hledám existující radek
                        os.CreateObject('4K3EXM5PQBCL35CH000ILPWJF4');
                        mRes := TStringList.Create;
                        try
                               OS.SQLSelect(format('SELECT ID FROM ReceivedOrders2 A WHERE A.Parent_ID=''%s'' order by id', [mexistuje]), mRes);      //hledám id existujícího řádku
                             if mRes.Count > 0 then begin       // záznam nalezen
                                        //x := mRes.Count-1;
                                        mMon:= mhead.GetLoadedCollectionMonikerForFieldCode(mhead.GetFieldCode('ROWS'));
                                        x:= mMon.Count - 1;
                                        for ii := 0 to x do begin
                                                mMon.BusinessObject[0].Delete
                                        end;


                                end;
                        finally
                                mRes.Free;
                        end;
                end;
                mID_RoW:=mID;
                mID:='';








        for i := 0 to mXMLHead.getElementsCountInArray('AbraDocument.Rows.Row') - 1 do begin

// dph
     if mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Vatrate')='21' then begin
     mID_Vatrate:='02100X0000';
     end;

     if mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Vatrate')='15' then begin
     mID_Vatrate:='01500X0000';
     end;


     if mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Vatrate')='20' then begin
     mID_Vatrate:='02000X0000';
     end;
     if mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Vatrate')='14' then begin
     mID_Vatrate:='01400X0000';
     end;
     if mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Vatrate')='0' then begin
     mID_Vatrate:='00000X0000';
     end;

                 mid:='';





                    mRow := mHead.Rows.AddNewObject;
                        mRow.Prefill;
                        mRow.SetFieldValueAsInteger('RowType',3);
                        mRow.SetFieldValueAsString('Store_ID','2G10000101'); //text bude  ...
//            mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity');
//            mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN');
//            mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.CustomerCode');
//            mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.SupplierCode');
//            mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.Name');
//            mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.ForeignName');

                        mRow.SetFieldValueAsString('Storecard_ID',mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.CustomerCode')); //text bude  ...
                        mRow.SetFieldValueAsFloat('Quantity',StrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Quantity'))); //text bude  ...
                        mRow.SetFieldValueAsString('Division_ID','2700000101'); //text bude  ...
                        //aa:=nxStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].UnitPrice'),'.');
                        mRow.SetFieldValueAsFloat('Unitprice',NxIBStrToFloat('0'+mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].UnitPrice'))); //text bude  ...
                        //aa:=nxStrToFloat(mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT'),'.');
                        mRow.SetFieldValueAsFloat('Totalprice',NxIBStrToFloat('0'+mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].TAmountWithoutVAT'))); //text bude  ...


 if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Jmeno')) then begin
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Jmeno')) then  mRow.SetFieldValueAsString('U_Jmenopacienta',mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Jmeno'));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Telefon')) then  mRow.SetFieldValueAsString('Telefon',mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Telefon'));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Vyska')) then  mRow.SetFieldValueAsFloat('U_Vyska',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Vyska')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.TG')) then  mRow.SetFieldValueAsFloat('U_TG',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.TG')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.TF')) then  mRow.SetFieldValueAsFloat('U_TF',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.TF')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.TD')) then  mRow.SetFieldValueAsFloat('U_TD',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.TD')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.TB')) then  mRow.SetFieldValueAsFloat('U_TB',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.TB')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.VG')) then  mRow.SetFieldValueAsFloat('U_VG',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.VG')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.VD')) then  mRow.SetFieldValueAsFloat('U_VD',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.VD')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.VB')) then  mRow.SetFieldValueAsFloat('U_VB',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.VB')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Oblicej')) then  mRow.SetFieldValueAsFloat('U_Oblicej',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Oblicej')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Hlava')) then  mRow.SetFieldValueAsFloat('U_Hlava',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Hlava')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Krk')) then  mRow.SetFieldValueAsFloat('U_Krk',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Krk')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Pres_prsa')) then  mRow.SetFieldValueAsFloat('U_Pres_prsa',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Pres_prsa')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Pod_prsy')) then  mRow.SetFieldValueAsFloat('U_Pod_prsy',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Pod_prsy')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Pas')) then  mRow.SetFieldValueAsFloat('U_Pas',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Pas')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Stehna')) then  mRow.SetFieldValueAsFloat('U_Stehna',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Stehna')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Boky')) then  mRow.SetFieldValueAsFloat('U_Boky',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Boky')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Stehno_horni')) then  mRow.SetFieldValueAsFloat('U_Stehno_horni',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Stehno_horni')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Stehna_stredni')) then  mRow.SetFieldValueAsFloat('U_Stehna_stredni',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Stehna_stredni')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Nad_kolenem')) then  mRow.SetFieldValueAsFloat('U_Nad_kolenem',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Nad_kolenem')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Pod_kolenem')) then  mRow.SetFieldValueAsFloat('U_Pod_kolenem',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Pod_kolenem')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Lytko')) then  mRow.SetFieldValueAsFloat('U_Lytko',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Lytko')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Nad_kotnikem')) then  mRow.SetFieldValueAsFloat('U_Nad_kotnikem',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Nad_kotnikem')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Brada_temeno')) then  mRow.SetFieldValueAsFloat('U_Brada_temeno',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Brada_temeno')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Rukav')) then  mRow.SetFieldValueAsFloat('U_Rukav',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Rukav')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Nad_loktem1')) then  mRow.SetFieldValueAsFloat('U_Nad_loktem1',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Nad_loktem1')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Nad_loktem2')) then  mRow.SetFieldValueAsFloat('U_Nad_loktem2',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Nad_loktem2')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Nad_loktem3')) then  mRow.SetFieldValueAsFloat('U_Nad_loktem3',StrToFloat(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.Nad_loktem3')));
    if not NxIsBlank(mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.barva')) then
     mRow.SetFieldValueAsstring('U_barva',mXMLHead.getElementAsstring('AbraDocument.Rows.Row['+inttostr(i)+'].Specification.barva'));

 end;



//            mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity');
//            mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.EAN');
//
//            mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.SupplierCode');
//            mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.Name');
//            mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].Commodity.ForeignName');

//            mXMLHead.getElementAsString('AbraDocument.Rows.Row['+inttostr(i)+'].VATRate');
        end;
                    mHead.SetFieldValueAsFloat('LocalAmountWithoutVAT', 0);
                    mHead.SetFieldValueAsFloat('LocalAmount', 0);
                    
                   //aa:=nxStrToFloat(mXMLHead.getElementAsString('ABRADocument.Amount'),'.');
                    mHead.SetFieldValueAsFloat('Amount', NxIBStrToFloat('0'+mXMLHead.getElementAsString('ABRADocument.Amount')));
                    //aa:=nxStrToFloat(mXMLHead.getElementAsstring('ABRADocument.AmountWithoutVAT'),'.');
                    mHead.SetFieldValueAsFloat('AmountWithoutVAT', NxIBStrToFloat('0'+mXMLHead.getElementAsstring('ABRADocument.AmountWithoutVAT')));
     mhead.Save;


 end;
      finally
     mXMLHead.Free;
     mhead.free;
//     mrow.free;
      end;
      Result := True;
if copy(filename,1,1)='O' then begin
   if oprava=false then begin
       aresult:=nxcopyfile(AFileName,Directory + '\Zpracovane\' + FileName);
       if Aresult= true then DeleteFile(AFileName);
   end;
     if oprava=true then begin
         aresult:=nxcopyfile(AFileName,Directory + '\Zpracovane\' + FileName);
         if Aresult= true then DeleteFile(AFileName);
     end;
end;
    except
      Result := False;
      NxScriptingLog.WriteEvent(logError, ExceptionMessage);
    end;
  finally
    NxScriptingLog.LeaveSection('ImportFile', logNotice);
  end;
end;

begin
end.