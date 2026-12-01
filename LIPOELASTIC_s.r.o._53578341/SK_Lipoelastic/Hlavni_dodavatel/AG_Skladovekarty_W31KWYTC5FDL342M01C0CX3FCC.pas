uses  '_Knihovny_ALL.Progress',
      '_Knihovny_ALL.Parse';
const
    mFilter='*.xml';

     Var
mTyp_obchodu:string;
  mXMLHead : TNxScriptingXMLWrapper;
  mSite : TSiteForm;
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
  mbusorder: TNxCustomBusinessObject;
  maddress: TNxCustomBusinessObject;
  mBO_SP: TNxCustomBusinessObject;
  mID_Store,mID_StoreCard,mIDdoklad,mID_odberatel, mID_dodavatel, mID_Docqueue, mID_BusOrder, mID_VatCountry,mID_Country, mID_Currency,mID_Vatrate,mID_Row: string;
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
  mBO_Storecard:TNxCustomBusinessObject;
  mMonUnits:TNxCustomBusinessMonikerCollection;




  function Import_FVDV(OS: TNxCustomObjectSpace; AFileName: string;directory: string;filename: string;msite:TSiteForm;rucne:boolean;chyba:boolean;index:integer) : Boolean;
var
    oprava : boolean;
    mImportFile:TStringList;
    mTargetFile:TStringList;
    mRowList:TStringList;
    mFieldHead,mFieldConst,mFieldLabel,mFieldType,mFieldLenght,mfieldValue,mFieldTable,mFieldCLSID,mFieldField,mFieldCreate,mFieldBo:TStringList;
    mDoc,mDocHead : TNxParameters;
    mStr : string;
    mSList : TStrings;
    Head: String;
    Rows: TStringDynArray;
    pozice:integer;
    zapis:boolean;
    mid :string;
    mtable:string;
    id1,id2,id3,id4,id5,id6,id7,id8,id9:string;
    mExist_ID:string;
    mUserFields:Boolean;
    aa:string;
    mstart:integer;
    mstav:string;
    mStav_ID:string;
    pocet_new,pocet_upd,pocet_err:integer;
    mresult:Boolean;
    mr,mr1:TStringList;
    mCustomBusinessObject:TNxCustomBusinessObject;
    mzacatek:boolean;
    moddelovac:string;
    mstartparam:integer;
    mBO_DF,mBO1_DF,mBO_BusOrder:TNxCustomBusinessObject;
    mean,mStoreCard_ID:string;
    mquantity:double;
    mOLEStorecard, mRollStorecard, mOResultStorecard: Variant;
    mOLEBusOrder, mRollBusOrder, mOResultBusOrder: Variant;
   midsStore,midsStorecard:TStringList;
   midsBusOrder:TStringList;
  mGrid: TdbGrid;
  mControl: TControl;
  mDataSource: TDataSource;
  mDataset: TNxRowsObjectDataSet;
  mid_Storecard,mid_BusOrder:string;
  mRows:TNxCustomBusinessMonikerCollection;
  mNewRow:TNxCustomBusinessObject;
  mscname:string;
  mskladnik,mprevzal:string;
  xresult:Boolean;
  mForm : TForm;
  mBtn : TButton;
  mLbl : TLabel;
  mCedAccountingType:TRollComboEdit ;
  mCedAccountingType2:TRollComboEdit ;
  mCedAccountingType3:TRollComboEdit ;
  mCbCc:TComboBevel;
  mCb:TRollComboEdit;
  mLabel1,mLabel2,mLabel3:TLabel;
  mTEdit1,mTEdit2,mTEdit3:TEdit;
  mID_FIRM,mID_person,mID_division:string;
  Mpoz1,mpoz2,mpoz3:string;
  cbPerson: TComboBox;//TRollComboEdit;
  mRow,  mStoreCard,mdocrowbatches ,mbonew: TNxCustomBusinessObject;
  mCnts,mBO_Moniker,mRowsOutput : TNxCustomBusinessMonikerCollection;
  i, j : integer;
  mids_storeunits:TStringList;
  mstorecontainer:TNxCustomBusinessObject;
  mlist,mlist2:TStringList;
  mFirm_ID,mBatch_ID:string;
  mpos:integer;
  mToken:string;
  mChangeBatch:TStringList;
  mShowProgres:Boolean;
  mline:string;
  mPrubezneQuantity,mpomocQuantity:double;
  mImportMan: TNxDocumentImportManager;
  mParams: TNxParameters;
  mParam: TNxParameter;
  mstringline:string;
  mi:integer;
  mBoolean:Boolean;
  mrf:TStringList;
  mpocet:integer;
begin
     mShowProgres:=true;
     mpocet:=0;
    mImportFile := TStringList.Create;
    //mfirm_ID:='';
    //mBoolean:=InputQuery('Specfikace hlavního odavatele','Zadej id Firmy',mfirm_ID);
    // mfirm_ID:='9FL2800101';
  //  if not mBoolean then exit;
  //  if mFirm_ID='' then exit;




    if not FileExists(AFileName) then begin   // soubor nenalezen
      NxShowSimpleMessage('Soubor nedeohledán',nil);
      Result := False;
      exit;
    end;
    try

        mImportFile.LoadFromFile(AFileName);
         ProgressInit(msite, 'Načtení souboru ' + AFileName, 100);

                 for i:=1 to mImportFile.Count-1 do begin   // načtení souboru
                          ProgressSetPos(1+NxFloor((i/mImportFile.Count)*99), inttostr(i) +' z '+inttostr(mImportFile.Count));

                                  // ****** načtení dat ze souboru
                                  mstringline:= mImportFile.strings[i];
                                  //mstringline :=NxSearchReplace(NxSearchReplace(mstringline, '"', '', [srAll]), ';', ';', [srAll]) +';';
                                  //mstringline := NxSearchReplace(mstringline, chr(9), ';', [srAll]);

                                  mfieldValue:= TStringList.Create;
                                  try


                                         Parsevalue(mstringline,';',mstringline,mfieldValue,2);


                                        //NxShowSimpleMessage(mfieldValue.Strings[0],nil);
                                        // NxShowSimpleMessage(mfieldValue.Strings[1],nil);


                                          // 0 ID,
                                          // 1 OBJVERSION,
                                          // 2 STORECARD_ID,
                                          // 3 EXPIRATIONDATE$DATE,
                                          // 4 NAME,
                                          // 5 SERIALNUMBER,
                                          // 6 HIDDEN,
                                          // 7 NOTE,
                                          // 8 SPECIFICATION,
                                          // 9 PRODUCTIONDATE$DATE
                                         if mfieldValue.count>1 then begin

                                          mbonew:= msite.BaseObjectSpace.CreateObject('O0F5OHLYGNDL342T01C0CX3FCC');
                                               try
                                                    mid:='';
                                                    mr:=tstringlist.create;
                                                    try
                                                          os.SQLSelect('select id from Storecards where Code=' + quotedstr(mfieldValue.Strings[0]) + ' and hidden='+ QuotedStr('N'),mr) ;

                                                          if mr.count>0 then begin
                                                               mid:=mr.Strings[0] ;
                                                                   mi:=msite.BaseObjectSpace.SQLExecute('update storecards set MainSupplier_ID= null' + ' where id=' + QuotedStr(mid)) ;
                                                                   //mi:=msite.BaseObjectSpace.SQLExecute('delete from Suppliers where StoreCard_ID=' + QuotedStr(mid)) ;
                                                                   //     NxShowSimpleMessage(mid,nil);
                                                                    mbonew.new;
                                                                    mbonew.Prefill;
                                                                    mbonew.SetFieldValueAsString('StoreCard_ID',mid);


                                                                    mFirm_ID:='';
                                                                    //if i<5 then NxShowSimpleMessage(mfieldValue.Strings[1],nil);
                                                                    mrf:=TStringList.create;
                                                                    try
                                                                         os.SQLSelect('select id from Firms where Name=' + quotedstr(mfieldValue.Strings[1]) + ' and hidden='+ QuotedStr('N'),mrf) ;
                                                                         if mrf.count=1 then begin
                                                                             mFirm_ID:=mrf.Strings[0];
                                                                             //if i<5 then NxShowSimpleMessage(mrf.Strings[0],nil);
                                                                         end else begin
                                                                              //NxShowSimpleMessage('Pro firmu ' +  mfieldValue.Strings[1] + ' není záznam v adresáři',nil);
                                                                              //exit;
                                                                         end;
                                                                    finally
                                                                        mrf.free;
                                                                    end;




                                                                    mbonew.SetFieldValueAsString('Firm_ID',mFirm_ID);
                                                                    if NxIsEmptyOID(mbonew.getFieldValueAsString('Firm_ID.Currency_ID')) then begin
                                                                                      mbonew.SetFieldValueAsString('PurchaseCurrency_ID','0000EUR000');
                                                                                    end else begin
                                                                                      mbonew.SetFieldValueAsString('PurchaseCurrency_ID',mbonew.getFieldValueAsString('Firm_ID.Currency_ID'));
                                                                                    end;
                                                                    mbonew.SetFieldValueAsDateTime('PurchaseDate$DATE',date());
                                                                    mbonew.SetFieldValueAsString('QUnit','ks');
                                                                    mbonew.SetFieldValueAsFloat('UnitRate',1);



                                                                    //mbonew.SetFieldValueAsFloat('PurchaseCurrRate',26.10);

                                                                    mbonew.SetFieldValueAsFloat('UnitPurchasePrice',NxIBStrToFloat(mfieldValue.Strings[1]));
                                                                    mbonew.SetFieldValueAsFloat('PurchasePrice',NxIBStrToFloat(mfieldValue.Strings[1]));

                                                                    mbonew.SetFieldValueAsBoolean('DoDemand',False);
                                                                    mbonew.SetFieldValueAsBoolean('IsApproved',true);

                                                                   mbonew.SetFieldValueAsFloat('DeliveryTime',0)  ;
                                                                   mbonew.SetFieldValueAsFloat('MinimalQuantity',0);

                                                                   if  (not NxIsEmptyOID(mbonew.getFieldValueAsString('Firm_ID'))) and
                                                                        (not NxIsEmptyOID(mbonew.getFieldValueAsString('Storecard_ID'))) then begin
                                                                             mbonew.save;
                                                                             mi:=msite.BaseObjectSpace.SQLExecute('update storecards set MainSupplier_ID=' + QuotedStr(mbonew.oid) + ' where id=' + QuotedStr(mid))  ;

                                                                   end else begin
                                                                   mpocet:=mpocet + 1;
                                                                   end;
                                                          end;

                                                    finally
                                                        mr.free;
                                                    end;


                                               finally
                                                         mbonew.free;
                                               end;



                                          end;
                                  finally
                                      mfieldValue.free;
                                  end;





                 end;
                 ProgressDispose();
       finally
         mImportFile.free ;
       end;


    NxShowSimpleMessage(' počet chyb ' + inttostr(mpocet),nil);

end;



//procedure _CanSaveNow_Hook(Self: TDynSiteForm; var ACanSaveNow: Boolean);
//begin
//  if (Self.CompanyCache.GetUserID= '1600000101') or (Self.CompanyCache.GetUserID ='6K00000101') or (Self.CompanyCache.GetUserID ='2K00000101') or (Self.CompanyCache.GetUserID ='3K00000101') or (Self.CompanyCache.GetUserID='SUPER00000') then begin
//      ACanSaveNow:=false;
//  end;
//end;






procedure OnDVFVExec(Sender: TComponent;index:integer);
var

  zadej:string;
  mfilename:string;
  mdir,mfile:string;
begin
  mdir:='';
  mfile:='';

 mSite := NxFindSiteForm(TComponent(Sender));
     if PromptForFileName(mFileName, mfilter, '', 'Soubory SP', mdir, False) then begin
           mdir:=copy(mfilename,0,NxCharPosR('\',mfilename));
           mFile:=copy(mfilename,1+NxCharPosR('\',mfilename),Length(mfilename));
     end ;
 Import_FVDV(msite.baseobjectspace, mfilename, mdir,mfile,msite,true,false,index);
 msite.Refresh;

end;




{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
 var
 mMAction: TMultiAction;
  mAction: TBasicAction;
  mAList: TActionList;
  i: integer;
  mAct: TBasicAction;
  mUser : TNxCustomBusinessObject;
begin

if not Assigned(Self.BaseObjectSpace) then
    exit;
  mUser := Self.BaseObjectSpace.CreateObject('22AHIVDVAVE13C5S00CA141B44');
  mUser.Load(Self.CompanyCache.GetUserID, nil);
//  if copy(mUser.GetFieldValueAsstring('X_Parametr'),1,1)='1' then begin
           mMAction := Self.GetNewMultiAction;
          mMAction.ShowControl := True;
          mMAction.ShowMenuItem := True;
          mMAction.Hint := 'soubor';
          mMAction.Caption := 'Hlavní dodavatel';
          mMAction.Items.Add('CSV (ID, CODE, CENA)');
          mMAction.Category := 'tabList';
          mMAction.OnExecuteItem := @OnDVFVExec;


//  end;




end;





begin
end.
