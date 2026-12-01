  uses  '_Knihovny_ALL.Progress',
      '_Knihovny_ALL.Parse',
      '_Knihovny_ALL.head',
      'NxApiProp.Prop',
      'abra.mask.Pay.lib'

;
const
mtable='Storedocuments';


var
  mSite : TDynSiteForm;
  mfilter:string;
    mDoklad : string;
  i,ii : integer;
  mres,mres1,mr2: TStringList;
  mID: String;
  aaaaa: string;
  x:integer;
  aa:Double;
  mrResult:string;
  mfirm,mfirm_office: TNxCustomBusinessObject;
  mrow: TNxCustomBusinessObject;
  mbusorder,mbustransaction,mbusproject,mbankacount: TNxCustomBusinessObject;
  maddress: TNxCustomBusinessObject;
  mhead: TNxHeaderBusinessObject;
  mID_Store,mID_StoreCard,mIDdoklad,mID_odberatel, mID_dodavatel, mID_Docqueue, mID_BusOrder,mID_Division, mID_VatCountry,mID_Country, mID_Currency,mID_Vatrate,mID_Row: string;
  aresult:Boolean;
  mexistuje:string;
  oprava : boolean;
  mMon : TNxCustomBusinessMonikerCollection;
   mForm : TForm;
  mBtn : TButton;
  mLbl : TLabel;
  mEdtIC, mEdtDIC,mEdtName,mEdtStreet,mEdtCity,mEdtPostCode,mEdtCountry : TEdit;
  cbSrcUnits, cbDstUnits, cbStores, cbDivisions : TEdit;
  mP1, mP2, mP3 : TPanel;
  mI_modalresult:integer;
  mS_code:string;
  mList,mRowList:TStringList;
  mtext:string;
  mID_kost_symbol,mID_payment,mID_delivery:string;
  mCountryName:string;
  mtoESL:boolean;
  mKumulovane:boolean;











function ImportZasilkovna_New(OS: TNxCustomObjectSpace; AFileName: string;directory: string;filename: string;msite:TDynSiteForm;rucne:boolean;chyba:boolean;index:Integer) : Boolean;
var
    mImportFile:TStringList;
    mFieldHead,mFieldConst,mFieldLabel,mFieldType,mFieldLenght,mfieldValue,mFieldTable,mFieldCLSID,mFieldField,mFieldCreate,mFieldBo:TStringList;
     mr,mList:TStringList;
    mbo,mboo,mbon,mrow:TNxCustomBusinessObject;
     mhead,mheado,mheadn:TNxHeaderBusinessObject;
    mMon,mMono,mMonn:TNxCustomBusinessMonikerCollection;
    mline:string;
    mText:string;
    mdivision,mBusOrder, mBustransaction, mBusproject:string;
    mpocet:double;
    mcastka,mpoplatek,mpoplateko,mpoplatekn:double;
    mdatum:string;
    myear, myearo,myearn:integer;
    aPeriod_id,mPeriod_id,mPeriod_o_ID,mPeriod_n_ID:string;
    mdate:TDateTime;
    mperiodnumber:integer;
    msString:string;
    mBDialog:Boolean;
    ii:integer;
    mvarsymbol:string;
    mAmount:double;
    mFieldDate:TStringList;

begin

    if not FileExists(AFileName) then begin   // soubor nenalezen
      Result := False;
      exit;
    end;
    mpoplatek:=0;
    mpoplateko:=0;
    mpoplatekn:=0;

 mShowProgres:=true;
try

     mImportFile := TStringList.Create;
     mImportFile.LoadFromFile(AFileName);

          if  Trim(os.SQLSelectFirstAsString('Select id from BankStatements where BankAccount_ID=' + quotedstr('~S00000001')  + ' AND ExternalNumber=' + quotedstr(filename)))<>'' then begin
                    NxShowSimpleMessage('Výpis s číslem souboru ' +  filename + ' již existuje.  Import bude přerušen',nil);
                    exit;
          end;






        mPeriod_id:='';
        mPeriod_o_ID:='';
        mPeriod_n_ID:='';


          if mShowProgres then ProgressInit(msite, 'Import ' + AFileName, 100);

              if mImportFile.Count >1 then begin
                   ii := 1;

                   while ii < mImportFile.Count do begin
                        if mShowProgres then ProgressSetPos(1+NxFloor((ii/mImportFile.Count)*99), inttostr(ii) +' z '+inttostr(mImportFile.Count));
                                mLine := mImportFile.strings[ii];
                                    mLine :=NxSearchReplace(mLine, '"', '', [srAll]);
                                    mLine := NxSearchReplace(mLine, chr(9), ' ', [srAll]);

                                    mfieldValue:= TStringList.Create;
                                    try
                                         mfieldValue:= fnParsevalue(mline,';');
                                                //if trim(mfieldValue.Strings[0])='t' then begin
                                                if true then begin
                                                      msString:= (NxSearchReplace(mfieldValue.Strings[12], '"', '', [srAll]));
                                                      msString:= (NxSearchReplace(msString, '+', '', [srAll]));
                                                      msString:= (NxSearchReplace(msString, ' ', '', [srAll]));
                                                      mAmount:= NxIBStrToFloat(msString);
                                                      msString:=NxFloatToIBStr(NxIBStrToFloat(msString));
                                                      mpoplatek:=mpoplatek + NxIBStrToFloat(NxSearchReplace(mfieldValue.Strings[10], '"', '', [srAll])) ;

                                                      if mAmount<>0 then begin

                                                                  mdatum:='';
                                                                  mdate:=0;

                                                                    mdatum:=trim((NxSearchReplace(mfieldValue.Strings[3], '"', '', [srAll])));
                                                                    mFieldDate:=TStringList.create;
                                                                    mFieldDate:= fnParsevalue(mdatum,'-');

                                                                    if mFieldDate.count>1 then begin
                                                                          if Length(mFieldDate.Strings[2])>3 then begin
                                                                                  mdate:=NxEncodeDate(StrToInt(mFieldDate.Strings[2]),strtoint(mFieldDate.Strings[1]),strtoint(mFieldDate.Strings[0]));
                                                                              end else begin
                                                                                  mdate:=NxEncodeDate(StrToInt(mFieldDate.Strings[0]),strtoint(mFieldDate.Strings[1]),strtoint(mFieldDate.Strings[2]));
                                                                              end;
                                                                    end;


                                                                    aPeriod_id:='';
                                                                    aPeriod_id := OS.SQLSelectFirstAsString('SELECT ID FROM Periods WHERE DateFrom$DATE <= '+NxFloatToIBStr(mdate)+' AND DateTo$DATE > '+NxFloatToIBStr(mdate));
                                                                    mperiodnumber:= OS.SQLSelectFirstAsInteger('SELECT SequenceNumber FROM Periods WHERE id=' + quotedstr(aPeriod_id));
                                                                        if Trim(os.SQLSelectFirstAsString('Select id from BankStatements where Period_ID=' + quotedstr(aPeriod_id) + ' and BankAccount_ID=' + quotedstr('~S00000002')  + ' AND ExternalNumber=' + quotedstr(filename)))<>'' then begin
                                                                            NxShowSimpleMessage('Výpis s číslem ' +  filename + ' již existuje.  Import bude přerušen',nil);
                                                                            exit;
                                                                        end;

                                                                    if mPeriod_id='' then begin
                                                                          mHead := TNxHeaderBusinessObject(OS.CreateObject('O3SCO4S1BRD13FY1010DELDFKK'));
                                                                          mHead.New;
                                                                          mHead.Prefill;

                                                                          mHeado := TNxHeaderBusinessObject(OS.CreateObject('O3SCO4S1BRD13FY1010DELDFKK'));
                                                                          mHeado.New;
                                                                          mHeado.Prefill;

                                                                          mHeadn := TNxHeaderBusinessObject(OS.CreateObject('O3SCO4S1BRD13FY1010DELDFKK'));
                                                                          mHeadn.New;
                                                                          mHeadn.Prefill;

                                                                                  mhead.SetFieldValueAsString('Docqueue_ID','~S00000202');
                                                                                  mhead.SetFieldValueAsString('BankAccount_ID','~S00000001');
                                                                                  mhead.SetFieldValueAsString('ExternalNumber' ,filename);

                                                                                  mheado.SetFieldValueAsString('Docqueue_ID','~S00000202');
                                                                                  mheado.SetFieldValueAsString('BankAccount_ID','~S00000001');
                                                                                  mheado.SetFieldValueAsString('ExternalNumber' ,filename);

                                                                                  mheadn.SetFieldValueAsString('Docqueue_ID','~S00000202');
                                                                                  mheadn.SetFieldValueAsString('BankAccount_ID','~S00000001');
                                                                                  mheadn.SetFieldValueAsString('ExternalNumber' ,filename);

                                                                                   mPeriod_id := aPeriod_id;
                                                                                   mPeriod_o_id := OS.SQLSelectFirstAsString('SELECT id FROM Periods WHERE SequenceNumber=' +IntToStr(mperiodnumber-1));
                                                                                   mPeriod_n_id := OS.SQLSelectFirstAsString('SELECT id FROM Periods WHERE SequenceNumber=' + IntToStr(mperiodnumber+1));
                                                                                   mhead.SetFieldValueAsString('Period_id' ,mPeriod_id);
                                                                                   mheado.SetFieldValueAsString('Period_id' ,mPeriod_o_ID);
                                                                                   mheadn.SetFieldValueAsString('Period_id' ,mPeriod_n_ID);

                                                                                        mMon := mHead.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('ROWS'));
                                                                                        mMono := mHeado.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('ROWS'));
                                                                                        mMonn := mHeadn.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('ROWS'));
                                                                    end;


                                                                    if aPeriod_id=mhead.GetFieldValueAsString('Period_ID') then begin
                                                                         mRow := mMon.AddNewObject;
                                                                         mhead.SetFieldValueAsDateTime('DocDate$DATE',mdate);
                                                                        // mpoplatek:=mpoplatek + NxIBStrToFloat(NxSearchReplace(mfieldValue.Strings[10], '"', '', [srAll])) ;
                                                                    end;
                                                                    if aPeriod_id=mheado.GetFieldValueAsString('Period_ID') then begin
                                                                           mRow := mMono.AddNewObject;
                                                                           mheado.SetFieldValueAsDateTime('DocDate$DATE',mdate);
                                                                           mpoplateko:=mpoplateko + NxIBStrToFloat(NxSearchReplace(mfieldValue.Strings[10], '"', '', [srAll])) ;
                                                                    end;
                                                                    if aPeriod_id=mheadn.GetFieldValueAsString('Period_ID') then begin
                                                                        mRow := mMonn.AddNewObject;
                                                                        mheadn.SetFieldValueAsDateTime('DocDate$DATE',mdate);
                                                                        mpoplatekn:=mpoplatekn + NxIBStrToFloat(NxSearchReplace(mfieldValue.Strings[10], '"', '', [srAll])) ;
                                                                    end;

                                                                     mRow.Prefill;
                                                                     mRow.SetFieldValueAsDateTime('DocDate$DATE',mdate);
                                                                     mRow.SetFieldValueAsString('Text',copy((NxSearchReplace(mfieldValue.Strings[5], '"', '', [srAll])) + ' '+(NxSearchReplace(mfieldValue.Strings[6], '"', '', [srAll])) + ,1,35));
                                                                     if mAmount>0 then
                                                                        mRow.SetFieldValueAsboolean('Credit',True)
                                                                     else mRow.SetFieldValueAsboolean('Credit',False);
                                                                     mvarsymbol:= trim(NxFloatToIBStr(NxIBStrToFloat(NxSearchReplace(mfieldValue.Strings[4], '"', '', [srAll])))) ;
                                                                     mRow.SetFieldValueAsString('VarSymbol',mvarsymbol);
                                                                     mRow.SetFieldValueAsBoolean('IsMultiPaymentRow',false);
                                                                     mRow.SetFieldValueAsFloat('Amount', mAmount) ;

                                                                          mr:=tstringlist.create;
                                                                          try
                                                                           msite.BaseObjectSpace.sqlselect('SELECT A.ID FROM IssuedDInvoices A WHERE A.VarSymbol= ' + quotedstr(mvarsymbol),mr);

                                                                                  if mr.count>0 then begin
                                                                                      mRow.SetFieldValueAsString('PDocumentType','10');
                                                                                      mRow.SetFieldValueAsString('PDocument_ID',mr.Strings[0]);
                                                                                      //mRow.SetFieldValueAsFloat('PAmount',mcastka);
                                                                                  end else begin
                                                                                         msite.BaseObjectSpace.SQLSelect('Select distinct(ii.id) from Receivedorders2 ro2 join Receivedorders RO on RO.id=ro2.Parent_ID join storedocuments2 SD2 on (sd2.ProvideRow_ID=ro2.id) join storedocuments SD on ((sd.id=sd2.Parent_ID) and (sd.Documenttype=' + QuotedStr('21') + ')) left join IssuedInvoices2 II2 on (ii2.ProvideRow_ID=sd2.id) left join IssuedInvoices II on (ii2.Parent_ID=II.id)'
                                                                                         + ' WHERE RO.Externalnumber= ' + quotedstr(mvarsymbol),mr);
                                                                                                 if mr.count>0 then begin
                                                                                                      mRow.SetFieldValueAsString('PDocumentType','03');
                                                                                                      mRow.SetFieldValueAsString('PDocument_ID',mr.Strings[0]);
                                                                                                      //mRow.SetFieldValueAsFloat('PAmount',mcastka);
                                                                                                 end;


                                                                                  end;
                                                                           finally   ;
                                                                                mr.free;
                                                                           end;
                                                      end;
                                                end;
                                    finally
                                        mfieldValue.free;
                                    end;
                 Inc(ii, 1);
                 end;
           end;

                                    if mpoplatek>0 then begin
                                          mRow := mMon.AddNewObject;
                                          mRow.Prefill;
                                                            mRow.SetFieldValueAsDateTime('DocDate$DATE',mhead.GetFieldValueAsDateTime('DocDate$DATE'));
                                                        mRow.SetFieldValueAsboolean('Credit',false) ;
                                                        mRow.SetFieldValueAsFloat('Amount',mpoplatek);
                                                        mRow.SetFieldValueAsString('Text','Poplatek');
                                                        mRow.SetFieldValueAsBoolean('IsMultiPaymentRow',false);
                                                        mRow.SetFieldValueAsString('VarSymbol',NxTrapStrTrim(filename,'.'));
                                    end;

                                    if mpoplateko>0 then begin
                                          mRow := mMono.AddNewObject;
                                          mRow.Prefill;
                                                            mRow.SetFieldValueAsDateTime('DocDate$DATE',mheado.GetFieldValueAsDateTime('DocDate$DATE'));
                                                        mRow.SetFieldValueAsboolean('Credit',false) ;
                                                         mRow.SetFieldValueAsFloat('Amount',mpoplateko);
                                                         mRow.SetFieldValueAsString('Text','Poplatek');
                                                        mRow.SetFieldValueAsBoolean('IsMultiPaymentRow',false);
                                    end;

                                    if mpoplatekn>0 then begin
                                          mRow := mMonn.AddNewObject;
                                          mRow.Prefill;
                                                        mRow.SetFieldValueAsDateTime('DocDate$DATE',mheadn.GetFieldValueAsDateTime('DocDate$DATE'));
                                                        mRow.SetFieldValueAsboolean('Credit',false) ;
                                                        mRow.SetFieldValueAsFloat('Amount',mpoplatekn);
                                                        mRow.SetFieldValueAsString('Text','Poplatek');
                                                        mRow.SetFieldValueAsBoolean('IsMultiPaymentRow',false);
                                    end;





              if mShowProgres then ProgressDispose();


            if mMon.Count>0 then begin
                  mhead.ClearValidateErrors;
                                        if Not mhead.Validate() then begin
                                              mList := TStringList.Create;
                                              try
                                                 mhead.GetValidateErrors(mList);
                                                 mText := mList.Text;
                                                 NxToken(mText, '=');
                                                 MessageDlg('Automaticky vytvořený doklad nelze uložit z těchto důvodů:' + #13#10 + mText,

                                                 mtWarning, [mbOK], 0);
                                               finally
                                                 mList.Free;
                                               end;
                                               mSite.ShowDynFormWithNewDocument('R1C2EX0BUJD13ACP03KIU0CLP4', mSite.SiteContext, mhead);

                                        end else begin


                                              mhead.Save;
                                        end;
            end;

            if mMono.Count>0 then begin
                  mheado.ClearValidateErrors;
                                  if Not mheado.Validate() then begin
                                        mList := TStringList.Create;
                                        try
                                           mheado.GetValidateErrors(mList);
                                           mText := mList.Text;
                                           NxToken(mText, '=');
                                           MessageDlg('Automaticky vytvořený doklad nelze uložit z těchto důvodů:' + #13#10 + mText,

                                           mtWarning, [mbOK], 0);
                                         finally
                                           mList.Free;
                                         end;
                                         mSite.ShowDynFormWithNewDocument('R1C2EX0BUJD13ACP03KIU0CLP4', mSite.SiteContext, mheado);

                                  end else begin


                                        mheado.Save;
                                  end;
           end;

           if mMonn.Count>0 then begin
                mheadn.ClearValidateErrors;
                                  if Not mheadn.Validate() then begin
                                        mList := TStringList.Create;
                                        try
                                           mheadn.GetValidateErrors(mList);
                                           mText := mList.Text;
                                           NxToken(mText, '=');
                                           MessageDlg('Automaticky vytvořený doklad nelze uložit z těchto důvodů:' + #13#10 + mText,

                                           mtWarning, [mbOK], 0);
                                         finally
                                           mList.Free;
                                         end;
                                         mSite.ShowDynFormWithNewDocument('R1C2EX0BUJD13ACP03KIU0CLP4', mSite.SiteContext, mheadn);

                                  end else begin


                                        mheadn.Save;
                                  end;
             end;
     finally
      mImportFile.Free;
     end;
end;
















  function iExtractDate(AString: String): TDateTime;
  begin
    Result := EncodeDate(StrToInt(Copy(AString,7,4)),StrToInt(Copy(AString,4,2)),StrToInt(Copy(AString,1,2)));
  end;

  function iExtractDateeu(AString: String): TDateTime;
  begin
    Result := EncodeDate(StrToInt(Copy(AString,1,4)),StrToInt(Copy(AString,6,2)),StrToInt(Copy(AString,9,2)));
  end;


    function ImportDPD(OS: TNxCustomObjectSpace; AFileName: string;directory: string;filename: string;msite:TDynSiteForm;rucne:boolean;chyba:boolean;index:Integer) : Boolean;
var

    mImportFile:TStringList;
    mFieldHead,mFieldConst,mFieldLabel,mFieldType,mFieldLenght,mfieldValue,mFieldTable,mFieldCLSID,mFieldField,mFieldCreate,mFieldBo:TStringList;
     mr,mList:TStringList;
    mbo,mrow:TNxCustomBusinessObject;
     mhead:TNxCustomBusinessObject;
    mMon:TNxCustomBusinessMonikerCollection;
    mline:string;
    mText:string;
    mdivision,mBusOrder, mBustransaction, mBusproject:string;
    mpocet:double;
    mcastka:double;
    msString:string;
    mBDialog:Boolean;
    ii:integer;
    mvarsymbol:string;
    mpoplatek:double;
    mDatum:string;
    mAmount:double;
    mFieldDate:TStringList;
begin

    if not FileExists(AFileName) then begin   // soubor nenalezen
      Result := False;
      exit;
    end;

try
 mShowProgres:=true;
 mImportFile := TStringList.Create;
mImportFile.LoadFromFile(AFileName);

  if  Trim(os.SQLSelectFirstAsString('Select id from BankStatements where BankAccount_ID=' + quotedstr('~S00000101')  + ' AND ExternalNumber=' + quotedstr(filename)))<>'' then begin
            NxShowSimpleMessage('Výpis s číslem souboru ' +  filename + ' již existuje.  Import bude přerušen',nil);
            exit;
        end;


mpoplatek:=0;

mHead :=  TDynSiteForm(msite).BaseObjectSpace.CreateObject('O3SCO4S1BRD13FY1010DELDFKK');
mhead.new;
mhead.Prefill;
mhead.SetFieldValueAsString('Docqueue_ID','~S00000202');
mhead.SetFieldValueAsString('BankAccount_ID','~S00000101');
mhead.SetFieldValueAsString('ExternalNumber' ,filename);


         if mShowProgres then ProgressInit(msite, 'Import ' + AFileName, 100);
         mMon := mHead.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('ROWS'));

                                                if mImportFile.Count >1 then begin
                                                                                  ii := 1;

                                                                                   while ii < mImportFile.Count do begin

                                                                                           //     if copy(mImportFile.strings[ii],1,1)<>'' then begin

                                                                                      if mShowProgres then ProgressSetPos(1+NxFloor((ii/mImportFile.Count)*99), inttostr(ii) +' z '+inttostr(mImportFile.Count));
                                                                                                            mLine := mImportFile.strings[ii];
                                                                                                            //NxTokenToStrings(mLine, ';', mLineCols);


                                                                                                            mLine :=NxSearchReplace(mLine, '"', '', [srAll]);
                                                                                                              mLine := NxSearchReplace(mLine, chr(9), ' ', [srAll]);

                                                                                                              mfieldValue:= TStringList.Create;
                                                                                                              try
                                                                                                                 mfieldValue:= fnParsevalue(mline,';');
                                                                                                                    if true then begin    //trim(mfieldValue.Strings[0])='t' then begin


                                                                                                                            msString:= (NxSearchReplace(mfieldValue.Strings[31], '"', '', [srAll]));

                                                                                                                                          msString:= (NxSearchReplace(msString, '+', '', [srAll]));
                                                                                                                                          msString:= (NxSearchReplace(msString, ' ', '', [srAll]));
                                                                                                                            mAmount:= NxIBStrToFloat(msString);
                                                                                                                            msString:=NxFloatToIBStr(NxIBStrToFloat(msString));

                                                                                                                            //mpoplatek:=mpoplatek + NxIBStrToFloat(NxSearchReplace(mfieldValue.Strings[15], '"', '', [srAll])) ;



                                                                                                                            if mAmount<>0 then begin


                                                                                                                                //NxShowSimpleMessage(msstring,nil);


                                                                                                                                mRow := mMon.AddNewObject;
                                                                                                                                                mRow.Prefill;

                                                                                                                                        mdatum:='';
                                                                                                                                        mdatum:=trim((NxSearchReplace(mfieldValue.Strings[7], '"', '', [srAll])));
                                                                                                                                        mFieldDate:=TStringList.create;
                                                                                                                                        mFieldDate:= fnParsevalue(mdatum,'.');

                                                                                                                                        if mFieldDate.count>1 then begin
                                                                                                                                              if Length(mFieldDate.Strings[2])>3 then begin
//                                                                                                                                                  if NxIsNumeric(copy(mdatum,7,4)) then begin
                                                                                                                                                      mRow.SetFieldValueAsDateTime('DocDate$DATE',NxEncodeDate(StrToInt(mFieldDate.Strings[2]),strtoint(mFieldDate.Strings[1]),strtoint(mFieldDate.Strings[0])));
                                                                                                                                                      //mRow.SetFieldValueAsDateTime('DocDate$DATE',NxEncodeDate(StrToInt(copy(mdatum,7,4)),strtoint(copy(mdatum,4,2)),strtoint(copy(mdatum,1,2))));
                                                                                                                                                  end else begin
                                                                                                                                                      mRow.SetFieldValueAsDateTime('DocDate$DATE',NxEncodeDate(StrToInt(mFieldDate.Strings[0]),strtoint(mFieldDate.Strings[1]),strtoint(mFieldDate.Strings[2])));
                                                                                                                                                      //mRow.SetFieldValueAsDateTime('DocDate$DATE',NxEncodeDate(StrToInt(copy(mdatum,7,4)),strtoint(copy(mdatum,4,2)),strtoint(copy(mdatum,1,2))));
                                                                                                                                                  end;
                                                                                                                                        end;

                                                                                                                                        //mRow.SetFieldValueAsDateTime('DocDate$DATE',iExtractDate(mfieldValue.Strings[0]));
                                                                                                                                        mRow.SetFieldValueAsString('Text',copy((NxSearchReplace(mfieldValue.Strings[7], '"', '', [srAll])) + ' '+(NxSearchReplace(mfieldValue.Strings[5], '"', '', [srAll])) + ,1,35));

                                                                                                                                        try
                                                                                                                                            if mAmount>0 then
                                                                                                                                                 mRow.SetFieldValueAsboolean('Credit',True) else mRow.SetFieldValueAsboolean('Credit',False);
                                                                                                                                        finally
                                                                                                                                        end;
                                                                                                                                            ;
                                                                                                                                        mvarsymbol:= NxFloatToIBStr(NxIBStrToFloat(NxSearchReplace(mfieldValue.Strings[22], '"', '', [srAll]))) ;
                                                                                                                                        mRow.SetFieldValueAsString('VarSymbol',mvarsymbol);

                                                                                                                                        mRow.SetFieldValueAsBoolean('IsMultiPaymentRow',false);


                                                                                                                                         //msString:= (NxSearchReplace(mfieldValue.Strings[12], '"', '', [srAll]));
                                                                                                                                         // msString:= (NxSearchReplace(msString, ' ', '', [srAll]));
                                                                                                                                         // msString:= (NxSearchReplace(msString, '+', '', [srAll]));

                                                                                                                                          mRow.SetFieldValueAsFloat('Amount', mAmount) ;


                                                                                                                                     // mRow.SetFieldValueAsString('Division_ID', mMon.BusinessObject[i].getFieldValueAsString('Division_ID')) ;
                                                                                                                                     // mRow.SetFieldValueAsString('BusOrder_ID', mMon.BusinessObject[i].getFieldValueAsString('BusOrder_ID')) ;
                                                                                                                                     // mRow.SetFieldValueAsString('BusTransaction_ID', mMon.BusinessObject[i].getFieldValueAsString('BusTransaction_ID')) ;
                                                                                                                                     // mRow.SetFieldValueAsString('BusProject_ID', mMon.BusinessObject[i].getFieldValueAsString('BusProject_ID')) ;

                                                                                                                                                 mr:=tstringlist.create;
                                                                                                                                                      try
                                                                                                                                                         msite.BaseObjectSpace.sqlselect('SELECT A.ID FROM IssuedDInvoices A WHERE A.VarSymbol= ' + quotedstr(mvarsymbol),mr);

                                                                                                                                                                if mr.count=1 then begin
                                                                                                                                                                    mRow.SetFieldValueAsString('PDocumentType','10');
                                                                                                                                                                    mRow.SetFieldValueAsString('PDocument_ID',mr.Strings[0]);
                                                                                                                                                                    //mRow.SetFieldValueAsFloat('PAmount',mcastka);
                                                                                                                                                                end;
                                                                                                                                                          finally   ;
                                                                                                                                                              mr.free;
                                                                                                                                                          end;
                                                                                                                                  end;
                                                                                                                            end;
                                                                                                              finally
                                                                                                                      mfieldValue.free;
                                                                                                              end;


                                                                                        Inc(ii, 1);
                                                                                      end;         //while


                                                                                  // poplatky
                                                                                  //if mpoplatek<>0 then begin
                                                                                  //    mRow := mMon.AddNewObject;
                                                                                  //    mRow.Prefill;
                                                                                  //           mRow.SetFieldValueAsboolean('Credit',False);
                                                                                  //          mRow.SetFieldValueAsString('Text','poplatek');
                                                                                  //          mRow.SetFieldValueAsBoolean('IsMultiPaymentRow',false);
                                                                                  //            mRow.SetFieldValueAsFloat('Amount', abs(mpoplatek)) ;
                                                                                  //end;



                  end;   // řádky dokladu
            if mShowProgres then ProgressDispose();
            beep;
 finally
     mImportFile.free;
 end;




            mhead.ClearValidateErrors;
                                  if Not mhead.Validate() then begin
                                        mList := TStringList.Create;
                                        try
                                           mhead.GetValidateErrors(mList);
                                           mText := mList.Text;
                                           NxToken(mText, '=');
                                           MessageDlg('Automaticky vytvořený doklad nelze uložit z těchto důvodů:' + #13#10 + mText,

                                           mtWarning, [mbOK], 0);
                                         finally
                                           mList.Free;
                                         end;
                                         mSite.ShowDynFormWithNewDocument('R1C2EX0BUJD13ACP03KIU0CLP4', mSite.SiteContext, mhead);

                                  end else begin


                                        mhead.Save;
                                         result:=nxcopyfile(filename,directory + '\Zpracovane\' + filename);

                                        if result then begin
                                            DeleteFile(filename);
                                            if rucne and result and chyba then begin
                                                   NxShowSimpleMessage('Soubor ' + filename + ' byl přesunut do zpracovaných',nil);
                                            end;
                                        end;
                                  end;

end;






    function ImportZasilkovna(OS: TNxCustomObjectSpace; AFileName: string;directory: string;filename: string;msite:TDynSiteForm;rucne:boolean;chyba:boolean;index:Integer) : Boolean;
var

    mImportFile:TStringList;
    mFieldHead,mFieldConst,mFieldLabel,mFieldType,mFieldLenght,mfieldValue,mFieldTable,mFieldCLSID,mFieldField,mFieldCreate,mFieldBo:TStringList;
     mr,mList:TStringList;
    mbo,mrow:TNxCustomBusinessObject;
     mhead:TNxCustomBusinessObject;
    mMon:TNxCustomBusinessMonikerCollection;
    mline:string;
    mText:string;
    mdivision,mBusOrder, mBustransaction, mBusproject:string;
    mpocet:double;
    mcastka:double;
    msString:string;
    mBDialog:Boolean;
    ii:integer;
    mvarsymbol:string;
    mpoplatek:double;
    mDatum:string;
    mAmount:double;
    mFieldDate:TStringList;
begin

    if not FileExists(AFileName) then begin   // soubor nenalezen
      Result := False;
      exit;
    end;

try
 mShowProgres:=true;
 mImportFile := TStringList.Create;
mImportFile.LoadFromFile(AFileName);

  if  Trim(os.SQLSelectFirstAsString('Select id from BankStatements where BankAccount_ID=' + quotedstr('~S00000001')  + ' AND ExternalNumber=' + quotedstr(filename)))<>'' then begin
            NxShowSimpleMessage('Výpis s číslem souboru ' +  filename + ' již existuje.  Import bude přerušen',nil);
            exit;
        end;


mpoplatek:=0;

mHead :=  TDynSiteForm(msite).BaseObjectSpace.CreateObject('O3SCO4S1BRD13FY1010DELDFKK');
mhead.new;
mhead.Prefill;
mhead.SetFieldValueAsString('Docqueue_ID','~S00000202');
mhead.SetFieldValueAsString('BankAccount_ID','~S00000001');
mhead.SetFieldValueAsString('ExternalNumber' ,filename);


         if mShowProgres then ProgressInit(msite, 'Import ' + AFileName, 100);
         mMon := mHead.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('ROWS'));

                                                if mImportFile.Count >1 then begin
                                                                                  ii := 1;

                                                                                   while ii < mImportFile.Count do begin

                                                                                           //     if copy(mImportFile.strings[ii],1,1)<>'' then begin

                                                                                      if mShowProgres then ProgressSetPos(1+NxFloor((ii/mImportFile.Count)*99), inttostr(ii) +' z '+inttostr(mImportFile.Count));
                                                                                                            mLine := mImportFile.strings[ii];
                                                                                                            //NxTokenToStrings(mLine, ';', mLineCols);


                                                                                                            mLine :=NxSearchReplace(mLine, '"', '', [srAll]);
                                                                                                              mLine := NxSearchReplace(mLine, chr(9), ' ', [srAll]);

                                                                                                              mfieldValue:= TStringList.Create;
                                                                                                              try
                                                                                                                 mfieldValue:= fnParsevalue(mline,';');
                                                                                                                    if trim(mfieldValue.Strings[0])='t' then begin


                                                                                                                            msString:= (NxSearchReplace(mfieldValue.Strings[3], '"', '', [srAll]));

                                                                                                                                          msString:= (NxSearchReplace(msString, '+', '', [srAll]));
                                                                                                                                          msString:= (NxSearchReplace(msString, ' ', '', [srAll]));
                                                                                                                            mAmount:= NxIBStrToFloat(msString);
                                                                                                                            msString:=NxFloatToIBStr(NxIBStrToFloat(msString));

                                                                                                                            mpoplatek:=mpoplatek + NxIBStrToFloat(NxSearchReplace(mfieldValue.Strings[15], '"', '', [srAll])) ;



                                                                                                                            if mAmount<>0 then begin


                                                                                                                                //NxShowSimpleMessage(msstring,nil);


                                                                                                                                mRow := mMon.AddNewObject;
                                                                                                                                                mRow.Prefill;

                                                                                                                                        mdatum:='';
                                                                                                                                        mdatum:=trim((NxSearchReplace(mfieldValue.Strings[1], '"', '', [srAll])));
                                                                                                                                        mFieldDate:=TStringList.create;
                                                                                                                                        mFieldDate:= fnParsevalue(mdatum,'.');

                                                                                                                                        if mFieldDate.count>1 then begin
                                                                                                                                              if Length(mFieldDate.Strings[2])>3 then begin
//                                                                                                                                                  if NxIsNumeric(copy(mdatum,7,4)) then begin
                                                                                                                                                      mRow.SetFieldValueAsDateTime('DocDate$DATE',NxEncodeDate(StrToInt(mFieldDate.Strings[2]),strtoint(mFieldDate.Strings[1]),strtoint(mFieldDate.Strings[0])));
                                                                                                                                                      //mRow.SetFieldValueAsDateTime('DocDate$DATE',NxEncodeDate(StrToInt(copy(mdatum,7,4)),strtoint(copy(mdatum,4,2)),strtoint(copy(mdatum,1,2))));
                                                                                                                                                  end else begin
                                                                                                                                                      mRow.SetFieldValueAsDateTime('DocDate$DATE',NxEncodeDate(StrToInt(mFieldDate.Strings[0]),strtoint(mFieldDate.Strings[1]),strtoint(mFieldDate.Strings[2])));
                                                                                                                                                      //mRow.SetFieldValueAsDateTime('DocDate$DATE',NxEncodeDate(StrToInt(copy(mdatum,7,4)),strtoint(copy(mdatum,4,2)),strtoint(copy(mdatum,1,2))));
                                                                                                                                                  end;
                                                                                                                                        end;

                                                                                                                                        //mRow.SetFieldValueAsDateTime('DocDate$DATE',iExtractDate(mfieldValue.Strings[0]));
                                                                                                                                        mRow.SetFieldValueAsString('Text',copy((NxSearchReplace(mfieldValue.Strings[7], '"', '', [srAll])) + ' '+(NxSearchReplace(mfieldValue.Strings[5], '"', '', [srAll])) + ,1,35));

                                                                                                                                        try
                                                                                                                                            if mAmount>0 then
                                                                                                                                                 mRow.SetFieldValueAsboolean('Credit',True) else mRow.SetFieldValueAsboolean('Credit',False);
                                                                                                                                        finally
                                                                                                                                        end;
                                                                                                                                            ;
                                                                                                                                        mvarsymbol:= NxFloatToIBStr(NxIBStrToFloat(NxSearchReplace(mfieldValue.Strings[2], '"', '', [srAll]))) ;
                                                                                                                                        mRow.SetFieldValueAsString('VarSymbol',mvarsymbol);

                                                                                                                                        mRow.SetFieldValueAsBoolean('IsMultiPaymentRow',false);


                                                                                                                                         //msString:= (NxSearchReplace(mfieldValue.Strings[12], '"', '', [srAll]));
                                                                                                                                         // msString:= (NxSearchReplace(msString, ' ', '', [srAll]));
                                                                                                                                         // msString:= (NxSearchReplace(msString, '+', '', [srAll]));

                                                                                                                                          mRow.SetFieldValueAsFloat('Amount', mAmount) ;


                                                                                                                                     // mRow.SetFieldValueAsString('Division_ID', mMon.BusinessObject[i].getFieldValueAsString('Division_ID')) ;
                                                                                                                                     // mRow.SetFieldValueAsString('BusOrder_ID', mMon.BusinessObject[i].getFieldValueAsString('BusOrder_ID')) ;
                                                                                                                                     // mRow.SetFieldValueAsString('BusTransaction_ID', mMon.BusinessObject[i].getFieldValueAsString('BusTransaction_ID')) ;
                                                                                                                                     // mRow.SetFieldValueAsString('BusProject_ID', mMon.BusinessObject[i].getFieldValueAsString('BusProject_ID')) ;

                                                                                                                                                 mr:=tstringlist.create;
                                                                                                                                                      try
                                                                                                                                                         msite.BaseObjectSpace.sqlselect('SELECT A.ID FROM IssuedDInvoices A WHERE A.VarSymbol= ' + quotedstr(mvarsymbol),mr);

                                                                                                                                                                if mr.count=1 then begin
                                                                                                                                                                    mRow.SetFieldValueAsString('PDocumentType','10');
                                                                                                                                                                    mRow.SetFieldValueAsString('PDocument_ID',mr.Strings[0]);
                                                                                                                                                                    //mRow.SetFieldValueAsFloat('PAmount',mcastka);
                                                                                                                                                                end;
                                                                                                                                                          finally   ;
                                                                                                                                                              mr.free;
                                                                                                                                                          end;
                                                                                                                                  end;
                                                                                                                            end;
                                                                                                              finally
                                                                                                                      mfieldValue.free;
                                                                                                              end;


                                                                                        Inc(ii, 1);
                                                                                      end;         //while


                                                                                  // poplatky
                                                                                  if mpoplatek<>0 then begin
                                                                                      mRow := mMon.AddNewObject;
                                                                                      mRow.Prefill;
                                                                                             mRow.SetFieldValueAsboolean('Credit',False);
                                                                                            mRow.SetFieldValueAsString('Text','poplatek');
                                                                                            mRow.SetFieldValueAsBoolean('IsMultiPaymentRow',false);
                                                                                              mRow.SetFieldValueAsFloat('Amount', abs(mpoplatek)) ;
                                                                                  end;



                  end;   // řádky dokladu
            if mShowProgres then ProgressDispose();
            beep;
 finally
     mImportFile.free;
 end;




            mhead.ClearValidateErrors;
                                  if Not mhead.Validate() then begin
                                        mList := TStringList.Create;
                                        try
                                           mhead.GetValidateErrors(mList);
                                           mText := mList.Text;
                                           NxToken(mText, '=');
                                           MessageDlg('Automaticky vytvořený doklad nelze uložit z těchto důvodů:' + #13#10 + mText,

                                           mtWarning, [mbOK], 0);
                                         finally
                                           mList.Free;
                                         end;
                                         mSite.ShowDynFormWithNewDocument('R1C2EX0BUJD13ACP03KIU0CLP4', mSite.SiteContext, mhead);

                                  end else begin


                                        mhead.Save;
                                         result:=nxcopyfile(filename,directory + '\Zpracovane\' + filename);

                                        if result then begin
                                            DeleteFile(filename);
                                            if rucne and result and chyba then begin
                                                   NxShowSimpleMessage('Soubor ' + filename + ' byl přesunut do zpracovaných',nil);
                                            end;
                                        end;
                                  end;

end;



    function ImportMollie(OS: TNxCustomObjectSpace; AFileName: string;directory: string;filename: string;msite:TDynSiteForm;rucne:boolean;chyba:boolean;index:Integer) : Boolean;
var

    mImportFile:TStringList;
    mFieldHead,mFieldConst,mFieldLabel,mFieldType,mFieldLenght,mfieldValue,mFieldTable,mFieldCLSID,mFieldField,mFieldCreate,mFieldBo:TStringList;
     mr,mList:TStringList;
    mbo,mrow:TNxCustomBusinessObject;
     mhead:TNxCustomBusinessObject;
    mMon:TNxCustomBusinessMonikerCollection;
    mline:string;
    mText:string;
    mdivision,mBusOrder, mBustransaction, mBusproject:string;
    mpocet:double;
    mcastka:double;
    msString:string;
    mBDialog:Boolean;
    ii:integer;
    mvarsymbol:string;
    mpoplatek:double;
    mDatum:string;
begin

    if not FileExists(AFileName) then begin   // soubor nenalezen
      Result := False;
      exit;
    end;

try
 mShowProgres:=true;
 mImportFile := TStringList.Create;
mImportFile.LoadFromFile(AFileName);

mpoplatek:=0;

mHead :=  TDynSiteForm(msite).BaseObjectSpace.CreateObject('O3SCO4S1BRD13FY1010DELDFKK');
mhead.new;
mhead.Prefill;
mhead.SetFieldValueAsString('Docqueue_ID','~000000703');
mhead.SetFieldValueAsString('BankAccount_ID','~000000101');



         if mShowProgres then ProgressInit(msite, 'Import ' + AFileName, 100);
         mMon := mHead.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('ROWS'));

                                                if mImportFile.Count >1 then begin
                                                                                  ii := 1;

                                                                                   while ii < mImportFile.Count do begin

                                                                                           //     if copy(mImportFile.strings[ii],1,1)<>'' then begin

                                                                                      if mShowProgres then ProgressSetPos(1+NxFloor((ii/mImportFile.Count)*99), inttostr(ii) +' z '+inttostr(mImportFile.Count));
                                                                                                            mLine := mImportFile.strings[ii];
                                                                                                            //NxTokenToStrings(mLine, ';', mLineCols);


                                                                                                            //mLine :=NxSearchReplace(NxSearchReplace(mLine, '"', '', [srAll]), ';', '";"', [srAll]) +';';
                                                                                                              mLine := NxSearchReplace(mLine, chr(9), ',', [srAll]);

                                                                                                              mfieldValue:= TStringList.Create;
                                                                                                              try
                                                                                                                 mfieldValue:= fnParsevalue(mline,',');




                                                                                                                  if NxIBStrToFloat(mfieldValue.strings[3])<>0 then begin


                                                                                                                      //NxShowSimpleMessage(msstring,nil);


                                                                                                                      mRow := mMon.AddNewObject;
                                                                                                                                      mRow.Prefill;

                                                                                                                              mdatum:='';
                                                                                                                              mdatum:=(NxSearchReplace(mfieldValue.Strings[0], '"', '', [srAll]));
                                                                                                                              if NxIsNumeric(copy(mdatum,7,4)) then begin
                                                                                                                                  mRow.SetFieldValueAsDateTime('DocDate$DATE',NxEncodeDate(StrToInt(copy(mdatum,7,4)),strtoint(copy(mdatum,4,2)),strtoint(copy(mdatum,1,2))));
                                                                                                                              end else begin
                                                                                                                                  mRow.SetFieldValueAsDateTime('DocDate$DATE',NxEncodeDate(StrToInt(copy(mdatum,1,4)),strtoint(copy(mdatum,6,2)),strtoint(copy(mdatum,9,2))));
                                                                                                                              end;
                                                                                                                               mRow.SetFieldValueAsboolean('Credit',NxIBStrToFloat(mfieldValue.strings[3])>0);
                                                                                                                              //mRow.SetFieldValueAsDateTime('DocDate$DATE',iExtractDate(mfieldValue.Strings[0]));
                                                                                                                              mRow.SetFieldValueAsString('Text',copy((NxSearchReplace(mfieldValue.Strings[6], '"', '', [srAll])) + ' '+(NxSearchReplace(mfieldValue.Strings[7], '"', '', [srAll])) + ,1,35));
                                                                                                                              if NxIsNumeric(copy(mRow.getFieldValueAsString('Text'),1,10)) then begin
                                                                                                                                    mRow.SetFieldValueAsString('VarSymbol',copy(mRow.getFieldValueAsString('Text'),1,10));
                                                                                                                              end;
                                                                                                                              mRow.SetFieldValueAsBoolean('IsMultiPaymentRow',false);


                                                                                                                               //msString:= (NxSearchReplace(mfieldValue.Strings[12], '"', '', [srAll]));
                                                                                                                               // msString:= (NxSearchReplace(msString, ' ', '', [srAll]));
                                                                                                                               // msString:= (NxSearchReplace(msString, '+', '', [srAll]));

                                                                                                                                mRow.SetFieldValueAsFloat('Amount', NxIBStrToFloat(mfieldValue.strings[3])) ;


                                                                                                                           // mRow.SetFieldValueAsString('Division_ID', mMon.BusinessObject[i].getFieldValueAsString('Division_ID')) ;
                                                                                                                           // mRow.SetFieldValueAsString('BusOrder_ID', mMon.BusinessObject[i].getFieldValueAsString('BusOrder_ID')) ;
                                                                                                                           // mRow.SetFieldValueAsString('BusTransaction_ID', mMon.BusinessObject[i].getFieldValueAsString('BusTransaction_ID')) ;
                                                                                                                           // mRow.SetFieldValueAsString('BusProject_ID', mMon.BusinessObject[i].getFieldValueAsString('BusProject_ID')) ;

                                                                                                                                       if NxIBStrToFloat(mRow.getFieldValueAsString('VarSymbol'))<>0 then begin
                                                                                                                                             mr:=tstringlist.create;
                                                                                                                                                  try
                                                                                                                                                     msite.BaseObjectSpace.sqlselect('SELECT A.ID FROM IssuedDInvoices A WHERE A.VarSymbol= ' + quotedstr(mRow.getFieldValueAsString('VarSymbol')),mr);

                                                                                                                                                            if mr.count=1 then begin
                                                                                                                                                                mRow.SetFieldValueAsString('PDocumentType','10');
                                                                                                                                                                mRow.SetFieldValueAsString('PDocument_ID',mr.Strings[0]);
                                                                                                                                                                //mRow.SetFieldValueAsFloat('PAmount',mcastka);
                                                                                                                                                            end;
                                                                                                                                                      finally   ;
                                                                                                                                                          mr.free;
                                                                                                                                                      end;
                                                                                                                                        end;

                                                                                                                  end;
                                                                                                              finally
                                                                                                                      mfieldValue.free;
                                                                                                              end;


                                                                                        Inc(ii, 1);
                                                                                      end;         //while

                  end;   // řádky dokladu
            if mShowProgres then ProgressDispose();
            beep;
 finally
     mImportFile.free;
 end;




            mhead.ClearValidateErrors;
                                  if Not mhead.Validate() then begin
                                        mList := TStringList.Create;
                                        try
                                           mhead.GetValidateErrors(mList);
                                           mText := mList.Text;
                                           NxToken(mText, '=');
                                           MessageDlg('Automaticky vytvořený doklad nelze uložit z těchto důvodů:' + #13#10 + mText,

                                           mtWarning, [mbOK], 0);
                                         finally
                                           mList.Free;
                                         end;
                                         mSite.ShowDynFormWithNewDocument('R1C2EX0BUJD13ACP03KIU0CLP4', mSite.SiteContext, mhead);

                                  end else begin


                                        mhead.Save;
                                         result:=nxcopyfile(filename,directory + '\Zpracovane\' + filename);

                                        if result then begin
                                            DeleteFile(filename);
                                            if rucne and result and chyba then begin
                                                   NxShowSimpleMessage('Soubor ' + filename + ' byl přesunut do zpracovaných',nil);
                                            end;
                                        end;
                                  end;

end;







function  ImportGopay(OS: TNxCustomObjectSpace; AFileName: string;directory: string;filename: string;msite:TDynSiteForm;rucne:boolean;chyba:boolean;index:Integer) : Boolean;
var

    mImportFile:TStringList;
    mFieldHead,mFieldConst,mFieldLabel,mFieldType,mFieldLenght,mfieldValue,mFieldTable,mFieldCLSID,mFieldField,mFieldCreate,mFieldBo:TStringList;
     mr,mList:TStringList;
    mbo,mrow:TNxCustomBusinessObject;
     mhead:TNxCustomBusinessObject;
    mMon:TNxCustomBusinessMonikerCollection;
    mline:string;
    mText:string;
    mdivision,mBusOrder, mBustransaction, mBusproject:string;
    mpocet:double;
    mcastka:double;
    msString:string;
    mBDialog:Boolean;
    ii:integer;
    mvarsymbol:string;
    mpoplatek:double;
    mDatum:string;
begin

    if not FileExists(AFileName) then begin   // soubor nenalezen
      Result := False;
      exit;
    end;

try
 mShowProgres:=true;
 mImportFile := TStringList.Create;
mImportFile.LoadFromFile(AFileName);

mpoplatek:=0;

if  Trim(os.SQLSelectFirstAsString('Select id from BankStatements where BankAccount_ID=' + quotedstr('~S00000002')  + ' AND ExternalNumber=' + quotedstr(copy(mImportFile.strings[0],40,10)))
        )<>'' then begin
            NxShowSimpleMessage('Výpis s číslem ' +  copy(mImportFile.strings[0],40,10) + ' již existuje.  Import bude přerušen',nil);
            exit;
        end;



        mHead := TNxHeaderBusinessObject(OS.CreateObject('O3SCO4S1BRD13FY1010DELDFKK'));
        mHead.New;
        mHead.Prefill;

        if index=0 then begin
            mhead.SetFieldValueAsString('Docqueue_ID','~S00000204');
            mhead.SetFieldValueAsString('BankAccount_ID' ,'~S00000002');
            mhead.SetFieldValueAsString('ExternalNumber' ,copy(mImportFile.strings[0],40,10));


        end;
         mMon := mHead.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('ROWS'));



         if mShowProgres then ProgressInit(msite, 'Import ' + AFileName, 100);
         mMon := mHead.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('ROWS'));

                                                if mImportFile.Count >1 then begin
                                                                                  ii := 1;

                                                                                   while ii < mImportFile.Count do begin

                                                                                           //     if copy(mImportFile.strings[ii],1,1)<>'' then begin

                                                                                      if mShowProgres then ProgressSetPos(1+NxFloor((ii/mImportFile.Count)*99), inttostr(ii) +' z '+inttostr(mImportFile.Count));
                                                                                                            mLine := mImportFile.strings[ii];
                                                                                                            //NxTokenToStrings(mLine, ';', mLineCols);


                                                                                                            //mLine :=NxSearchReplace(NxSearchReplace(mLine, '"', '', [srAll]), ';', '";"', [srAll]) +';';




                                                                                                                  if copy(mline,1,3)='075'then begin


                                                                                                                      //NxShowSimpleMessage(msstring,nil);


                                                                                                                      mRow := mMon.AddNewObject;
                                                                                                                              mRow.Prefill;

                                                                                                                              mdatum:='';
                                                                                                                              mdatum:=copy(mline,92,6);
                                                                                                                              //NxShowSimpleMessage(mdatum,nil);
                                                                                                                              mRow.SetFieldValueAsDateTime('DocDate$DATE',NxEncodeDate(StrToInt(copy(mdatum,5,2)),strtoint(copy(mdatum,3,2)),strtoint(copy(mdatum,1,2))));

                                                                                                                              //mRow.SetFieldValueAsDateTime('DocDate$DATE',iExtractDate(mfieldValue.Strings[0]));
                                                                                                                              mRow.SetFieldValueAsString('Text',Trim(copy(mline,98,20)));

                                                                                                                              if (mRow.getFieldValueAsString('Text')='GOPAY-PLATBA') then begin
                                                                                                                                 mRow.SetFieldValueAsboolean('Credit',True);

                                                                                                                              end else begin
                                                                                                                                  mRow.SetFieldValueAsboolean('Credit',False);

                                                                                                                              end;
                                                                                                                               mRow.SetFieldValueAsFloat('Amount', (NxIBStrToFloat(copy(mline,51,10))*0.01)) ;

                                                                                                                              //NxShowSimpleMessage(copy(mline,62,10),nil);
                                                                                                                              if NxIsNumeric(copy(mline,62,10)) then begin
                                                                                                                                    mRow.SetFieldValueAsString('VarSymbol',IntToStr(StrToInt(copy(mline,62,10))));
                                                                                                                              end;

                                                                                                                              mRow.SetFieldValueAsBoolean('IsMultiPaymentRow',false);


                                                                                                                               //msString:= (NxSearchReplace(mfieldValue.Strings[12], '"', '', [srAll]));
                                                                                                                               // msString:= (NxSearchReplace(msString, ' ', '', [srAll]));
                                                                                                                               // msString:= (NxSearchReplace(msString, '+', '', [srAll]));


                                                                                                                                //NxShowSimpleMessage(copy(mline,51,10),nil);

                                                                                                                           // mRow.SetFieldValueAsString('Division_ID', mMon.BusinessObject[i].getFieldValueAsString('Division_ID')) ;
                                                                                                                           // mRow.SetFieldValueAsString('BusOrder_ID', mMon.BusinessObject[i].getFieldValueAsString('BusOrder_ID')) ;
                                                                                                                           // mRow.SetFieldValueAsString('BusTransaction_ID', mMon.BusinessObject[i].getFieldValueAsString('BusTransaction_ID')) ;
                                                                                                                           // mRow.SetFieldValueAsString('BusProject_ID', mMon.BusinessObject[i].getFieldValueAsString('BusProject_ID')) ;

                                                                                                                                       if NxIBStrToFloat(mRow.getFieldValueAsString('VarSymbol'))<>0 then begin
                                                                                                                                             mr:=tstringlist.create;
                                                                                                                                                  try
                                                                                                                                                     msite.BaseObjectSpace.sqlselect('SELECT A.ID FROM IssuedDInvoices A WHERE A.VarSymbol= ' + quotedstr(mRow.getFieldValueAsString('VarSymbol')),mr);

                                                                                                                                                            if mr.count=1 then begin
                                                                                                                                                                mRow.SetFieldValueAsString('PDocumentType','10');
                                                                                                                                                                mRow.SetFieldValueAsString('PDocument_ID',mr.Strings[0]);
                                                                                                                                                                //mRow.SetFieldValueAsFloat('PAmount',mcastka);
                                                                                                                                                            end;
                                                                                                                                                      finally   ;
                                                                                                                                                          mr.free;
                                                                                                                                                      end;
                                                                                                                                        end;

                                                                                                                  end;



                                                                                        Inc(ii, 1);
                                                                                      end;         //while

                  end;   // řádky dokladu
            if mShowProgres then ProgressDispose();
            beep;
 finally
     mImportFile.free;
 end;




            mhead.ClearValidateErrors;
                                  if Not mhead.Validate() then begin
                                        mList := TStringList.Create;
                                        try
                                           mhead.GetValidateErrors(mList);
                                           mText := mList.Text;
                                           NxToken(mText, '=');
                                           MessageDlg('Automaticky vytvořený doklad nelze uložit z těchto důvodů:' + #13#10 + mText,

                                           mtWarning, [mbOK], 0);
                                         finally
                                           mList.Free;
                                         end;
                                         mSite.ShowDynFormWithNewDocument('R1C2EX0BUJD13ACP03KIU0CLP4', mSite.SiteContext, mhead);

                                  end else begin


                                        mhead.Save;
                                         result:=nxcopyfile(filename,directory + '\Zpracovane\' + filename);

                                        if result then begin
                                            DeleteFile(filename);
                                            if rucne and result and chyba then begin
                                                   NxShowSimpleMessage('Soubor ' + filename + ' byl přesunut do zpracovaných',nil);
                                            end;
                                        end;
                                  end;

end;













function ImportGopay_XML(OS: TNxCustomObjectSpace; AFileName: string;directory: string;filename: string;msite:TDynSiteForm;rucne:boolean;chyba:boolean;index:Integer) : Boolean;
var
    mXMLHead : TNxScriptingXMLWrapper;
    mImportFile:TStringList;
    mFieldHead,mFieldConst,mFieldLabel,mFieldType,mFieldLenght,mfieldValue,mFieldTable,mFieldCLSID,mFieldField,mFieldCreate,mFieldBo:TStringList;
     mr,mList:TStringList;
    mbo,mboo,mbon,mrow:TNxCustomBusinessObject;
     mhead,mheado,mheadn:TNxHeaderBusinessObject;
    mMon,mMono,mMonn:TNxCustomBusinessMonikerCollection;
    mline:string;
    mText:string;
    mdivision,mBusOrder, mBustransaction, mBusproject:string;
    mpocet:double;
    mcastka,mpoplatek,mpoplateko,mpoplatekn:double;
    mdatum:string;
    myear, myearo,myearn:integer;
    aPeriod_id,mPeriod_id,mPeriod_o_ID,mPeriod_n_ID:string;
    mdate:TDateTime;
    mperiodnumber:integer;
begin
    mpoplatek:=0;
    if not FileExists(AFileName) then begin   // soubor nenalezen
      Result := False;
      exit;
    end;
    mpoplatek:=0;
    mpoplateko:=0;
    mpoplatekn:=0;

try
  mXMLHead := TNxScriptingXMLWrapper.Create;
        mXMLHead.loadFromFile(AFileName);

        mPeriod_id:='';
        mPeriod_o_ID:='';
        mPeriod_n_ID:='';


        mdatum:=mXMLHead.getAttributeValue('paymentChannel.movements.movement['+inttostr(0)+']','datePerformed');

                                    if NxIsNumeric(copy(mdatum,7,4)) then begin
                                       mdate:=NxEncodeDate(StrToInt(copy(mdatum,7,4)),strtoint(copy(mdatum,4,2)),strtoint(copy(mdatum,1,2)));
                                    end else begin
                                        mdate:=NxEncodeDate(StrToInt(copy(mdatum,1,4)),strtoint(copy(mdatum,6,2)),strtoint(copy(mdatum,9,2)));
                                    end;
         aPeriod_id:='';
         aPeriod_id := OS.SQLSelectFirstAsString('SELECT ID FROM Periods WHERE DateFrom$DATE <= '+NxFloatToIBStr(mdate)+' AND DateTo$DATE > '+NxFloatToIBStr(mdate));
         mperiodnumber:= OS.SQLSelectFirstAsInteger('SELECT SequenceNumber FROM Periods WHERE id=' + quotedstr(aPeriod_id));


        if  Trim(os.SQLSelectFirstAsString('Select id from BankStatements where Period_ID=' + quotedstr(aPeriod_id) + ' and BankAccount_ID=' + quotedstr('~S00000002')  + ' AND ExternalNumber=' + quotedstr(mXMLHead.getAttributeValue('','clearingId'))))<>'' then begin
            NxShowSimpleMessage('Výpis s číslem ' +  mXMLHead.getAttributeValue('','clearingId')+ ' již existuje.  Import bude přerušen',nil);
            exit;
        end;

        aPeriod_id:='';
        mdatum:='';
        mdate:=0;

        mHead := TNxHeaderBusinessObject(OS.CreateObject('O3SCO4S1BRD13FY1010DELDFKK'));
        mHead.New;
        mHead.Prefill;

        mHeado := TNxHeaderBusinessObject(OS.CreateObject('O3SCO4S1BRD13FY1010DELDFKK'));
        mHeado.New;
        mHeado.Prefill;

        mHeadn := TNxHeaderBusinessObject(OS.CreateObject('O3SCO4S1BRD13FY1010DELDFKK'));
        mHeadn.New;
        mHeadn.Prefill;

        if index=0 then begin
            mhead.SetFieldValueAsString('Docqueue_ID','~S00000204');
            mhead.SetFieldValueAsString('BankAccount_ID' ,'~S00000002');
            mhead.SetFieldValueAsString('ExternalNumber' ,mXMLHead.getAttributeValue('','clearingId'));

            mheado.SetFieldValueAsString('Docqueue_ID','~S00000204');
            mheado.SetFieldValueAsString('BankAccount_ID' ,'~S00000002');
            mheado.SetFieldValueAsString('ExternalNumber' ,mXMLHead.getAttributeValue('','clearingId'));

            mheadn.SetFieldValueAsString('Docqueue_ID','~S00000204');
            mheadn.SetFieldValueAsString('BankAccount_ID' ,'~S00000002');
            mheadn.SetFieldValueAsString('ExternalNumber' ,mXMLHead.getAttributeValue('','clearingId'));


        end;
         mMon := mHead.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('ROWS'));
         mMono := mHeado.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('ROWS'));
         mMonn := mHeadn.GetLoadedCollectionMonikerForFieldCode(mHead.GetFieldCode('ROWS'));
         //if mShowProgres then
         ProgressInit(msite, 'Import ' + AFileName, 100);

                 for i := 0 to mXMLHead.getElementsCountInArray('paymentChannel.movements.movement') - 1 do begin
                    //if mShowProgres then
                    ProgressSetPos(1+NxFloor((i/mXMLHead.getElementsCountInArray('paymentChannel.movements.movement'))*99), inttostr(i) +' z '+inttostr(mXMLHead.getElementsCountInArray('paymentChannel.movements.movement')));

                    mdatum:=mXMLHead.getAttributeValue('paymentChannel.movements.movement['+inttostr(i)+']','datePerformed');

                                    if NxIsNumeric(copy(mdatum,7,4)) then begin
                                       mdate:=NxEncodeDate(StrToInt(copy(mdatum,7,4)),strtoint(copy(mdatum,4,2)),strtoint(copy(mdatum,1,2)));
                                    end else begin
                                        mdate:=NxEncodeDate(StrToInt(copy(mdatum,1,4)),strtoint(copy(mdatum,6,2)),strtoint(copy(mdatum,9,2)));
                                    end;
                                    aPeriod_id:='';
                                    aPeriod_id := OS.SQLSelectFirstAsString('SELECT ID FROM Periods WHERE DateFrom$DATE <= '+NxFloatToIBStr(mdate)+' AND DateTo$DATE > '+NxFloatToIBStr(mdate));






                                     if mPeriod_id='' then begin
                                           mPeriod_id := aPeriod_id;
                                           mPeriod_o_id := OS.SQLSelectFirstAsString('SELECT id FROM Periods WHERE SequenceNumber=' +IntToStr(mperiodnumber-1));
                                           mPeriod_n_id := OS.SQLSelectFirstAsString('SELECT id FROM Periods WHERE SequenceNumber=' + IntToStr(mperiodnumber+1));
                                           mhead.SetFieldValueAsString('Period_id' ,mPeriod_id);
                                           mheado.SetFieldValueAsString('Period_id' ,mPeriod_o_ID);
                                           mheadn.SetFieldValueAsString('Period_id' ,mPeriod_n_ID);
                                     end;
                                    if aPeriod_id=mhead.GetFieldValueAsString('Period_ID') then begin
                                         mRow := mMon.AddNewObject;
                                         mhead.SetFieldValueAsDateTime('DocDate$DATE',mdate);
                                         mpoplatek:=mpoplatek
                                           + NxIBStrToFloat(mXMLHead.getAttributeValue('paymentChannel.movements.movement['+inttostr(i)+']','otherPercentFee'))
                                           + NxIBStrToFloat(mXMLHead.getAttributeValue('paymentChannel.movements.movement['+inttostr(i)+']','interchangeFee'))
                                           + NxIBStrToFloat(mXMLHead.getAttributeValue('paymentChannel.movements.movement['+inttostr(i)+']','associationFee'))
                                           + NxIBStrToFloat(mXMLHead.getAttributeValue('paymentChannel.movements.movement['+inttostr(i)+']','otherTransactionFee'))


                                           ;
                                    end;
                                    if aPeriod_id=mheado.GetFieldValueAsString('Period_ID') then begin
                                           mRow := mMono.AddNewObject;
                                           mheado.SetFieldValueAsDateTime('DocDate$DATE',mdate);
                                           mpoplateko:=mpoplateko
                                           + NxIBStrToFloat(mXMLHead.getAttributeValue('paymentChannel.movements.movement['+inttostr(i)+']','otherPercentFee'))
                                           + NxIBStrToFloat(mXMLHead.getAttributeValue('paymentChannel.movements.movement['+inttostr(i)+']','interchangeFee'))
                                           + NxIBStrToFloat(mXMLHead.getAttributeValue('paymentChannel.movements.movement['+inttostr(i)+']','associationFee'))
                                           + NxIBStrToFloat(mXMLHead.getAttributeValue('paymentChannel.movements.movement['+inttostr(i)+']','otherTransactionFee'))


                                           ;
                                    end;
                                    if aPeriod_id=mheadn.GetFieldValueAsString('Period_ID') then begin
                                        mRow := mMonn.AddNewObject;
                                        mheadn.SetFieldValueAsDateTime('DocDate$DATE',mdate);
                                        mpoplatekn:=mpoplatekn
                                           + NxIBStrToFloat(mXMLHead.getAttributeValue('paymentChannel.movements.movement['+inttostr(i)+']','otherPercentFee'))
                                           + NxIBStrToFloat(mXMLHead.getAttributeValue('paymentChannel.movements.movement['+inttostr(i)+']','interchangeFee'))
                                           + NxIBStrToFloat(mXMLHead.getAttributeValue('paymentChannel.movements.movement['+inttostr(i)+']','associationFee'))
                                           + NxIBStrToFloat(mXMLHead.getAttributeValue('paymentChannel.movements.movement['+inttostr(i)+']','otherTransactionFee'))


                                           ;
                                    end;


                                     mRow.Prefill;


                                    //mdatum:=mXMLHead.getAttributeValue('paymentChannel.movements.movement['+inttostr(i)+']','datePerformed');

                                    //if NxIsNumeric(copy(mdatum,7,4)) then begin
                                    //    mRow.SetFieldValueAsDateTime('DocDate$DATE',NxEncodeDate(StrToInt(copy(mdatum,7,4)),strtoint(copy(mdatum,4,2)),strtoint(copy(mdatum,1,2))));
                                    //end else begin
                                    //    mRow.SetFieldValueAsDateTime('DocDate$DATE',NxEncodeDate(StrToInt(copy(mdatum,1,4)),strtoint(copy(mdatum,6,2)),strtoint(copy(mdatum,9,2))));
                                    //end;

                                     mRow.SetFieldValueAsDateTime('DocDate$DATE',mdate);

                                     if trim(UpperCase(mXMLHead.getAttributeValue('paymentChannel.movements.movement['+inttostr(i)+']','type')))='CREDIT' then
                                           mRow.SetFieldValueAsboolean('Credit',True) else mRow.SetFieldValueAsboolean('Credit',False) ;


                                     mRow.SetFieldValueAsFloat('Amount',NxIBStrToFloat(mXMLHead.getAttributeValue('paymentChannel.movements.movement['+inttostr(i)+']','amount')));
                                     mRow.SetFieldValueAsString('Text',mXMLHead.getAttributeValue('paymentChannel.movements.movement['+inttostr(i)+']','accountMovementId'));
                                     mRow.SetFieldValueAsString('VarSymbol',mXMLHead.getAttributeValue('paymentChannel.movements.movement['+inttostr(i)+']','orderId'));

                                    mRow.SetFieldValueAsBoolean('IsMultiPaymentRow',false);


                                             if NxIBStrToFloat(mRow.getFieldValueAsString('VarSymbol'))<>0 then begin
                                                   mr:=tstringlist.create;
                                                        try
                                                           msite.BaseObjectSpace.sqlselect('SELECT A.ID FROM IssuedDInvoices A WHERE A.VarSymbol= ' + quotedstr(mRow.getFieldValueAsString('VarSymbol')),mr);

                                                                  if mr.count=1 then begin
                                                                      mRow.SetFieldValueAsString('PDocumentType','10');
                                                                      mRow.SetFieldValueAsString('PDocument_ID',mr.Strings[0]);
                                                                      //mRow.SetFieldValueAsFloat('PAmount',mcastka);
                                                                  end;
                                                            finally   ;
                                                                mr.free;
                                                            end;
                                              end;

//                          NxShowSimpleMessage(mXMLHead.getAttributeValue('paymentChannel.movements.movement['+inttostr(i)+']','amount'),nil);
                 end;

                 if mpoplatek>0 then begin
                      mRow := mMon.AddNewObject;
                      mRow.Prefill;
                                        mRow.SetFieldValueAsDateTime('DocDate$DATE',mhead.GetFieldValueAsDateTime('DocDate$DATE'));
                                    mRow.SetFieldValueAsboolean('Credit',false) ;
                                     mRow.SetFieldValueAsFloat('Amount',mpoplatek);
                                     mRow.SetFieldValueAsString('Text','Poplatek');
                                    mRow.SetFieldValueAsBoolean('IsMultiPaymentRow',false);
                 end;

                 if mpoplateko>0 then begin
                      mRow := mMono.AddNewObject;
                      mRow.Prefill;
                                        mRow.SetFieldValueAsDateTime('DocDate$DATE',mheado.GetFieldValueAsDateTime('DocDate$DATE'));
                                    mRow.SetFieldValueAsboolean('Credit',false) ;
                                     mRow.SetFieldValueAsFloat('Amount',mpoplateko);
                                     mRow.SetFieldValueAsString('Text','Poplatek');
                                    mRow.SetFieldValueAsBoolean('IsMultiPaymentRow',false);
                 end;

                 if mpoplatekn>0 then begin
                      mRow := mMonn.AddNewObject;
                      mRow.Prefill;
                                    mRow.SetFieldValueAsDateTime('DocDate$DATE',mheadn.GetFieldValueAsDateTime('DocDate$DATE'));
                                    mRow.SetFieldValueAsboolean('Credit',false) ;
                                    mRow.SetFieldValueAsFloat('Amount',mpoplatekn);
                                    mRow.SetFieldValueAsString('Text','Poplatek');
                                    mRow.SetFieldValueAsBoolean('IsMultiPaymentRow',false);
                 end;


           //if mShowProgres then
           ProgressDispose();
            beep;

            if mMon.Count>0 then begin
                  mhead.ClearValidateErrors;
                                        if Not mhead.Validate() then begin
                                              mList := TStringList.Create;
                                              try
                                                 mhead.GetValidateErrors(mList);
                                                 mText := mList.Text;
                                                 NxToken(mText, '=');
                                                 MessageDlg('Automaticky vytvořený doklad nelze uložit z těchto důvodů:' + #13#10 + mText,

                                                 mtWarning, [mbOK], 0);
                                               finally
                                                 mList.Free;
                                               end;
                                               mSite.ShowDynFormWithNewDocument('R1C2EX0BUJD13ACP03KIU0CLP4', mSite.SiteContext, mhead);

                                        end else begin


                                              mhead.Save;
                                        end;
            end;

            if mMono.Count>0 then begin
                  mheado.ClearValidateErrors;
                                  if Not mheado.Validate() then begin
                                        mList := TStringList.Create;
                                        try
                                           mheado.GetValidateErrors(mList);
                                           mText := mList.Text;
                                           NxToken(mText, '=');
                                           MessageDlg('Automaticky vytvořený doklad nelze uložit z těchto důvodů:' + #13#10 + mText,

                                           mtWarning, [mbOK], 0);
                                         finally
                                           mList.Free;
                                         end;
                                         mSite.ShowDynFormWithNewDocument('R1C2EX0BUJD13ACP03KIU0CLP4', mSite.SiteContext, mheado);

                                  end else begin


                                        mheado.Save;
                                  end;
           end;

           if mMonn.Count>0 then begin
                mheadn.ClearValidateErrors;
                                  if Not mheadn.Validate() then begin
                                        mList := TStringList.Create;
                                        try
                                           mheadn.GetValidateErrors(mList);
                                           mText := mList.Text;
                                           NxToken(mText, '=');
                                           MessageDlg('Automaticky vytvořený doklad nelze uložit z těchto důvodů:' + #13#10 + mText,

                                           mtWarning, [mbOK], 0);
                                         finally
                                           mList.Free;
                                         end;
                                         mSite.ShowDynFormWithNewDocument('R1C2EX0BUJD13ACP03KIU0CLP4', mSite.SiteContext, mheadn);

                                  end else begin


                                        mheadn.Save;
                                  end;
             end;
     finally
      mXMLHead.Free;
     end;
end;





procedure OnBankStatement(Sender: TObject;index:integer);
 var
  zadej:string;
  mfilename:string;
  mdir,mfile:string;
  msite:TDynSiteForm;
begin
  msite:=TComponent(Sender).DynSite;
  {  case inttostr(index) of
       '0': begin                                // gopay
            end;
       '1': begin                                // zásilkovna
            end;
       '2': begin                               // dpd
            end;
       '3': begin                                // mollie
            end;

    end;
   }
  NxShowSimpleMessage(GetToken(msite.BaseObjectSpace),nil);

  msite.ActiveDataSet.RefreshAndRestoreLastSelectedItem;
end;












 procedure OnMultiPay(Sender: TObject;index:integer);
 var

  zadej:string;
  mfilename:string;
  mdir,mfile:string;
  msite:TDynSiteForm;
begin
  //mSite := NxFinddySiteForm(Sender);

  msite:=TComponent(Sender).DynSite;
    case inttostr(index) of
       '0': begin                                // gopay
                if PromptForFileName(mFileName, '*.xml', '', 'Soubor plateb GOPAY', '\\CZVS0006\Data_banky\Slovensko\GoPay\Vypis', False) then begin
                  mdir:=copy(mfilename,0,NxCharPosR('\',mfilename));
                  mFile:=copy(mfilename,1+NxCharPosR('\',mfilename),Length(mfilename));
                  ImportGopay_XML(msite.BaseObjectSpace, mfilename, mdir,mfile,msite,true,true,index);
                end;
            end;
       '1': begin                                // zásilkovna
                if PromptForFileName(mFileName, '*.csv', '', 'Soubor plateb Zásilkovna', '\\CZVS0006\Data_banky\Slovensko\Zasilkovna\Vypis', False) then begin
                  mdir:=copy(mfilename,0,NxCharPosR('\',mfilename));
                  mFile:=copy(mfilename,1+NxCharPosR('\',mfilename),Length(mfilename));
                  Importzasilkovna_new(msite.BaseObjectSpace, mfilename, mdir,mfile,msite,true,true,index);
                end;
            end;
       '2': begin                               // dpd
                if PromptForFileName(mFileName, '*.csv', '', 'Soubor plateb DPD', '\\CZVS0006\Data_banky\Slovensko\DPD\Vypis', False) then begin
                  mdir:=copy(mfilename,0,NxCharPosR('\',mfilename));
                  mFile:=copy(mfilename,1+NxCharPosR('\',mfilename),Length(mfilename));
                  ImportDPD(msite.BaseObjectSpace, mfilename, mdir,mfile,msite,true,true,index);
                end;
            end;
       '3': begin                                // mollie
                if PromptForFileName(mFileName, mfilter, '', 'Soubor plateb Molie', mdir, False) then begin
                  mdir:=copy(mfilename,0,NxCharPosR('\',mfilename));
                  mFile:=copy(mfilename,1+NxCharPosR('\',mfilename),Length(mfilename));
                  Importmollie(msite.BaseObjectSpace, mfilename, mdir,mfile,msite,true,true,index);
                end;
            end;

    end;


  msite.ActiveDataSet.RefreshAndRestoreLastSelectedItem;
end;








procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mMAction: TMultiAction;
  mCAction: TBasicAction;
  mAList: TActionList;
  i : integer;
  mUserFilter: Boolean;
  mUser: TNxCustomBusinessObject;
begin
  mUser := Self.BaseObjectSpace.CreateObject('22AHIVDVAVE13C5S00CA141B44');            // přihlášený uživatel
  try
      mUser.Load(Self.CompanyCache.GetUserID, nil);

    //if copy(muser.GetFieldValueAsString('X_Button_parametr'),9,1)='1' then begin    // hromadná změna stavu
                mMAction := Self.GetNewMultiAction;
                mMAction.ShowControl := True;
                mMAction.ShowMenuItem := True;
                mMAction.Caption := 'Multipay';
                mMAction.Hint := 'Import hromadných plateb ';
                mMAction.Category := 'tabList';
                mMAction.Items.Add('GoPay');
                mMAction.Items.Add('Zásilkovna');
                mMAction.Items.Add('DPD');
                mMAction.OnExecuteItem := @OnMultiPay;
  // end;



  {if copy(muser.GetFieldValueAsString('X_Button_parametr'),9,1)='1' then begin    // hromadná změna stavu
                mMAction := Self.GetNewMultiAction;
                mMAction.ShowControl := True;
                mMAction.ShowMenuItem := True;
                mMAction.Caption := 'Token';
                mMAction.Hint := 'Gettoken ';
                mMAction.Category := 'tabList';
                mMAction.Items.Add('Token');
                mMAction.OnExecuteItem := @OnBankStatement;
   end;
   }
finally
    muser.free;
end;

end;









begin
end.





