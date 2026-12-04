uses 'eu.abra.vpo.montaze.fce' ;
const
cRowDescription = ['Position', 'Storecard_code', 'quantity_ks', 'price','Glass_X', 'Glass_Y', 'Glass_colour', 'Quantity_m', 'qunit', 'Storecard_name'];
  cSeparator = ';';
  errStoreCardNotFound = 'Skladová karta s kodem %s nenalezena.';

{
  funkce rozloží vstupní parametry a uloží je do TNxParameters > hierarchická struktura s pojmenovanými parametry
  pořadí parametru v řetězcích a jejich pojmenování je definováno poli cHeadDescription a cRowDescription
}
function ParseData(ARows : TStrings ) : TNxParameters;
var
  mRows, mRow : TNxParameters;
  i, j, mPos : integer;
  mToken, mStr : string;
  x : TStringList;
begin
  OutputDebugString('Enter procedure ParseData');
  Result := TNxParameters.Create;
  mRows := TNxParameters(Result.GetOrCreateParam(dtList, 'rows', pkInput));
  for j := 0 to ARows.Count - 1 do begin
    mRow := TNxParameters(mRows.GetOrCreateParam(dtList, IntToStr(j), pkInput));
    mStr := ARows.Strings[j];
   for i := 0 to  Length(cRowDescription) - 1 do begin
      mPos := AnsiPos(cSeparator, mStr);
      if mPos = 0 then
        mPos := Length(mStr) + 1;
      mToken := NxLeft(mStr, mPos - 1);
      mStr := copy(mStr, mPos + 1, Length(mStr) - mPos);
      mRow.GetOrCreateParam(dtString, cRowDescription[i], pkInput).AsString := Trim(mToken);
    end;
  end;

//  Result.GetOrCreateParam(dtString, 'id', pkInput).AsString := '0000000000';
  OutputDebugString('Leave procedure ParseData');
end;




procedure  CrmActivityCreate(OS: TNxCustomObjectSpace; var ProcessContinue: Boolean; Directory: string; FileName: string);
Var
  mFile : TstringList;
  mBusOrder_id, mHeader, mActivity_ID, mDivision_ID,mTO : string;
  mParams, mParRow : TNxParameters;
  i : integer;
  demontaz, demontazzelezo, montaz, pripsparint, zplech, parapetinterierbm, vratamontaz, vrata: double;
  parapetexterierbm, horizontzalm, dversit, oknosit,zzednicek2o, zednickakastl, lista, sparaext, sparaint: double;
  odvozsuti, parapetintks, parapetextks, zaluzieks, oknositks, dversitks, zednickakastlkolma,nestandart: double;
  nestandarttext, aPromenna, aPromennaTyp, aPromennaStandart, aPromennaRada, aPromennaText, aPromenna_ID: string;
  mHead, mBusOrder, mFirm, mAddress, mDivisionBO, mRelMOPR: TNxCustomBusinessObject;
  mRows : TNxCustomBusinessMonikerCollection;
  lodziev, lodzien, oknas, oknad, hlinikv, hlinikn, rolety,placservis: double;
  mHodnoty: TStringList;
  mAktPromena:string;
  mAktTypPromena:Integer;
  mAktHodnotaCislo:String;
  mAktHodnotaText: string;
  mMemory:TMemoryStream;
  mBytes:TBytes;
  mMOPRSelect:String;
  mMOPRList:TStringList;
begin
  try
    aPromennaRada:='';
    mFile := TStringList.Create();
    mHodnoty := TStringList.Create;
    try
      mMemory:= TMemoryStream.Create;
      mMemory.LoadFromFile(Directory +'\'+ FileName);
      mBytes:=mMemory.GetBytes;
      mFile.Text := TEncoding.CP852.GetString(mBytes);
      if mFile.Count <=1 then
        RaiseException(format('Soubor %s má málo řádku', [FileName]));
      mHeader := mFile.Strings[0];
      mFile.Delete(0);
      mParams := ParseData(mFile);
      try

      mBusOrder_id:=scrGetBusOrder_ID(OS,'code',trim(nxleft(mheader,Length(mheader)-1)));
      if NxIsEmptyOID(mBusOrder_id) then begin
        ProcessContinue := False;
        RaiseException('neni zakázka');
        exit;
      end;
      if not(NxIsEmptyOID(mBusOrder_ID)) then begin
      mBusOrder:=OS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
      mBusOrder.Load(mBusOrder_id,nil);
      mDivision_ID:=mBusOrder.GetFieldValueAsString('Division_ID');
        mDivisionBO:=OS.CreateObject('O1X54EUXPZCL35CH000ILPWJF4');
        mDivisionBO.Load(mDivision_ID,nil);
        mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');;
        if mBusOrder.GetFieldValueAsBoolean('X_uvolneno') then begin
          SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(OS) ,trim(nxleft(mheader,Length(mheader)-1))+ ' byla již uvolněna do TPV, Z60 soubor nebyl znovu zpracován', 'Kontaktujte dispečera výroby!!!', '', 1);
          //NxCopyFile(Directory +'\'+ FileName, '\\term00\klaes\vyroba\exporty\plast_o\zpracovano\'+Filename);
          DeleteFile(Directory +'\'+ FileName);
        exit;
        end;
      mFirm:=mBusOrder.GetMonikerForFieldCode(mbusorder.getfieldcode('Firm_ID')).BusinessObject;
      maddress:=mfirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_id')).BusinessObject;



      for i := 0 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
        mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
          aPromenna_id:='';
          aPromenna_ID:=scrGetMOPR_ID(OS,'X_KODklaes',mParRow.ParamByName('StoreCard_Code').AsString);
          if not(NxIsEmptyOID(aPromenna_ID)) then begin
                  NxScriptingLog.WriteEvent(logInfo, 'MOPR '+mParRow.ParamByName('StoreCard_Code').AsString);
                  aPromenna:=scrGetMOPR_Promena(OS,'ID',aPromenna_ID);
                  aPromennaText:=' ';
                  aPromennaTyp:=scrGetMOPR_Typ(OS,'ID',aPromenna_ID);
                  aPromennaStandart:=scrGetMOPR_Standart(OS,'ID',aPromenna_ID);
                  if not(NxIsBlank(NxSearchReplace(scrGetMOPR_Rada(OS,'ID',aPromenna_ID),'"','',[srAll]))) then aPromennaRada:=NxSearchReplace(scrGetMOPR_Rada(OS,'ID',aPromenna_ID),'"','',[srAll]);
                  if not(aPromennaRada='D') and not(NxIsBlank(aPromennaRada)) then begin
                  if aPromennaStandart='A' then aPromennaText:=nestandarttext+ (mParRow.ParamByName('Position').AsString)+' | '+((mParRow.ParamByName('Storecard_name').AsString))+' | '+(mParRow.ParamByName('Quantity_m').AsString)+(mParRow.ParamByName('Qunit').AsString)+' | '+(mParRow.ParamByName('Price').AsString)+ 'Kč';
                    mHodnoty.Add(aPromenna+';'+aPromennaTyp+';'+aPromennaText+';'+FloatToStr(NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString))+';'+aPromennaStandart);
                  end;
                  NxScriptingLog.WriteEvent(logInfo, 'MOPR '+mParRow.ParamByName('StoreCard_Code').AsString+ ' Zkratka řady aktivit '+aPromennaRada);
                  if aPromennaRada='D' then begin
                    mActivity_id:=scrGetActivity_ID(OS,'1000000101','1000000101','1800000101',mBusOrder_id);
                      if not(NxIsEmptyOID(mActivity_ID)) then begin
                        mHead := OS.CreateObject('AVV1JYV5AVNOZHQCK0D4CJFUCS');
                        mhead.Load(mActivity_ID,nil);
                        mhead.Delete;
                        mHead.free;
                        mActivity_ID:='';
                      end;
                    if NxIsEmptyOID(mActivity_ID) then begin
                     mHead := OS.CreateObject('AVV1JYV5AVNOZHQCK0D4CJFUCS');
                     mHead.New;
                     mHead.Prefill;
                     mHead.SetFieldValueAsString('Description','Plán dopravy pro zakázku '+ trim(nxleft(mheader,Length(mheader)-1)));
                     mHead.SetFieldValueAsString('ActivityArea_ID','1000000101');
                     mHead.SetFieldValueAsString('ActivityType_ID','1000000101');
                     mHead.SetFieldValueAsString('ActQueue_id','1800000101');
                     mHead.SetFieldValueAsString('SolverRole_id','1N00000101');
                     mhead.SetFieldValueAsString('BusOrder_ID',mbusOrder_ID);
                     mHead.SetFieldValueAsDateTime('SheduledStart$DATE', mbusorder.GetFieldValueAsDateTime('PlannedEndDate$date')+7);
                     mHead.setFieldValueAsString('Division_ID',mbusorder.GetFieldValueAsString('Division_ID'));
                     mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Firm_ID'));
                     if not(NxIsEmptyOID(mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'))) then mHead.SetFieldValueAsString('FirmOffice_ID',mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'));
                     mRelMOPR:= os.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
                     mRelMOPR.New;
                     mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
                     mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
                     mRelMOPR.SetFieldValueAsString('Code', mHead.GetFieldValueAsString('BusOrder_ID.Code'));
                     mRelMOPR.SetFieldValueAsString('Name', mHead.DisplayName);
                     mRelMOPR.SetFieldValueAsString('U_popis',mParRow.ParamByName('Storecard_name').AsString);
                     mRelMOPR.SetFieldValueAsString('U_Qunit',mParRow.ParamByName('qunit').AsString);
                     mRelMOPR.SetFieldValueAsString('U_position',mParRow.ParamByName('Position').AsString);
                     mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
                     mRelMOPR.SetFieldValueAsFloat('U_Quantity',(NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString)));

                     if mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0 then mRelMOPR.Save;
                     mRelMOPR.Free;
                     mHead.save;
                     mHead.free;
                    end;


                  end;
          end;








      end;
      mActivity_id:=scrGetActivity_ID(OS,'1000000101','1000000101','1000000101',mBusOrder_id);
      if NxIsBlank(aPromennaRada) and not(NxIsEmptyOID(mActivity_ID)) then begin
       mHead := OS.CreateObject('AVV1JYV5AVNOZHQCK0D4CJFUCS');
       mhead.Load(mActivity_ID,nil);
       mhead.Delete;
       exit;
      
      end;
      NxScriptingLog.WriteEvent(logInfo, 'počet hodnot pro aktivitu '+IntToStr(mhodnoty.Count));
      if ((mHodnoty.count>0) and not(NxIsBlank(aPromennaRada))) or not(NxIsEmptyOID(mActivity_ID)) then begin
      mHead := OS.CreateObject('AVV1JYV5AVNOZHQCK0D4CJFUCS');

      if NxIsEmptyOID(mActivity_ID) then begin
      mHead.New;
      mHead.Prefill;
      if aPromennaRada='M' then begin
         mHead.SetFieldValueAsString('Description','Plán montáže pro zakázku '+ trim(nxleft(mheader,Length(mheader)-1)));
         mHead.SetFieldValueAsString('ActivityArea_ID','1000000101');
         mHead.SetFieldValueAsString('ActivityType_ID','1000000101');
         mHead.SetFieldValueAsString('ActQueue_id','1000000101');
      end;
      if aPromennaRada='MS' then begin
         mHead.SetFieldValueAsString('Description','Plán montáže pro zakázku '+ trim(nxleft(mheader,Length(mheader)-1)));
         mHead.SetFieldValueAsString('ActivityArea_ID','1000000101');
         mHead.SetFieldValueAsString('ActivityType_ID','1000000101');
         mHead.SetFieldValueAsString('ActQueue_id','1000000101');
      end;
      if aPromennaRada='PS' then begin
         mHead.SetFieldValueAsString('Description','Placený servis pro zakázku '+ trim(nxleft(mheader,Length(mheader)-1)));
         mHead.SetFieldValueAsString('ActivityArea_ID','1000000101');
         mHead.SetFieldValueAsString('ActivityType_ID','1100000101');
         mHead.SetFieldValueAsString('ActQueue_id','1400000101');
      end;

      {if copy(Trim(trim(nxleft(mheader,Length(mheader)-1))),1,2)='QL' then begin
         mHead.SetFieldValueAsString('ActivityType_ID','1100000101');
         mHead.SetFieldValueAsString('ActQueue_id','1400000101');
      end;
      if copy(Trim(trim(nxleft(mheader,Length(mheader)-1))),1,2)='YR' then begin
         mHead.SetFieldValueAsString('ActivityType_ID','1100000101');
         mHead.SetFieldValueAsString('ActQueue_id','1100000101');
      end;}

      mHead.SetFieldValueAsString('SolverRole_id','1N00000101');
      mhead.SetFieldValueAsString('BusOrder_ID',mbusOrder_ID);
      mHead.SetFieldValueAsDateTime('SheduledStart$DATE', mbusorder.GetFieldValueAsDateTime('PlannedEndDate$date')+7);
      mHead.setFieldValueAsString('Division_ID',mbusorder.GetFieldValueAsString('Division_ID'));
      mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Firm_ID'));
      if not(NxIsEmptyOID(mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'))) then mHead.SetFieldValueAsString('FirmOffice_ID',mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'));
      end;
      if not(NxIsEmptyOID(mActivity_ID)) then begin
      mhead.Load(mActivity_ID,nil);
      //smazaní vazeb na MOPR
          mMOPRSelect:=format('SELECT A.ID FROM DefRollData A WHERE A.CLSID=''PQQWVZ0ZBST455PE3KQYYZRDCG'' AND A.X_Activity_ID=''%s''',[ mActivity_ID]);
          mMOPRList:=TStringList.Create;
          OS.SQLSelect(mMOPRSelect,mMOPRList);
          for i:=0 to mMOPRList.count-1 do begin
            mRelMOPR:= os.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
            mRelMOPR.Load(mMOPRList.Strings[i],nil);
            mRelMOPR.Delete;
          end;
      // konec smazání
      end;

      mHead.SetFieldValueAsString('Subject', trim(nxleft(mheader,Length(mheader)-1))+', '+mAddress.GetFieldValueAsString('City'));
      MHEAD.SetFieldValueAsBoolean('X_express',mBusOrder.GetFieldValueAsBoolean('X_express'));
      mHead.SetFieldValueAsString('Description','');
      mhead.SetFieldValueAsFloat('X_montaz',0);
      mhead.SetFieldValueAsFloat('X_demontaz',0);
      mhead.SetFieldValueAsFloat('X_demontazzelezo',0);
      mhead.SetFieldValueAsFloat('X_montazvrata',0);
      mHead.SetFieldValueAsFloat('X_pripsparaint',0);
      mHead.SetFieldValueAsFloat('X_montspara',0);
      mHead.SetFieldValueAsFloat('X_pripsparaext',0);
      mHead.SetFieldValueAsFloat('X_zplech',0);
      mHead.SetFieldValueAsFloat('X_parapetinterierbm',0);
      mHead.SetFieldValueAsFloat('X_parapetexterierbm',0);
      mHead.SetFieldValueAsInteger('X_zaluzie',0);
      mHead.SetFieldValueAsInteger('X_dvernisite',0);
      mHead.SetFieldValueAsInteger('X_okennisite',0);
      mHead.SetFieldValueAsFloat('X_zednickazdvojena',0);
      mHead.SetFieldValueAsFloat('X_zednickakastlova',0);
      mHead.SetFieldValueAsFloat('X_zednickakastlovakolma',0);
      mHead.SetFieldValueAsInteger('X_odvozsuti',0);
      mHead.SetFieldValueAsInteger('X_parapetinterier',0);
      mHead.SetFieldValueAsInteger('X_parapetexterier',0);
      mHead.SetFieldValueAsInteger('X_zaluzieks',0);
      mHead.SetFieldValueAsInteger('X_dvernisiteks',0);
      mHead.SetFieldValueAsInteger('X_okennisiteks',0);
      mHead.SetFieldValueAsInteger('X_vrata',0);

      mHead.SetFieldValueAsInteger('X_lodzien',0);
      mHead.SetFieldValueAsInteger('X_lodziev',0);
      mHead.SetFieldValueAsInteger('X_oknas',0);
      mHead.SetFieldValueAsInteger('X_oknad',0);
      mHead.SetFieldValueAsInteger('X_hlinikv',0);
      mHead.SetFieldValueAsInteger('X_hlinikn',0);
      mHead.SetFieldValueAsInteger('X_rolety',0);
      mHead.SetFieldValueAsFloat('X_llista',0);
      mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Firm_ID'));
      if not(NxIsEmptyOID(mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'))) then mhead.setfieldvalueasstring('FirmOffice_ID',mBusOrder.GetFieldValueAsString('X_FirmOffice_ID'));
            { for i:=0 to mHodnoty.count-1 do begin

                mAktPromena:=NxToken(mhodnoty.Strings[i],';');
                mAktTypPromena:=StrToInt(NxToken(mhodnoty.Strings[i],';'));
                mAktHodnotaText:=NxToken(mhodnoty.Strings[i],';');
                mAktHodnotaCislo:=NxToken(mhodnoty.Strings[i],';');
                if mAktTypPromena=1 then mhead.SetFieldValueAsFloat(mAktPromena,mHead.GetFieldValueAsFloat(mAktPromena)+StrToFloat(mAktHodnotaCislo));
                if mAktTypPromena=2 then mhead.SetFieldValueAsInteger(mAktPromena,mHead.GetFieldValueAsInteger(mAktPromena)+StrToInt(mAktHodnotaCislo));
                if mAktTypPromena=3 then mhead.SetFieldValueAsString(mAktPromena,mHead.GetFieldValueAsString(mAktPromena)+(mAktHodnotaText)+chr(13)+chr(10));
             end; }
        mhead.save;
     //záložka příslušenství
       for i := 0 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
        mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
          aPromenna_id:='';
          aPromenna_ID:=scrGetMOPR_ID(OS,'X_KODklaes',mParRow.ParamByName('StoreCard_Code').AsString);
          aPromennaRada:=NxSearchReplace(scrGetMOPR_Rada(OS,'ID',aPromenna_ID),'"','',[srAll]);
          if not(NxIsEmptyOID(aPromenna_ID)) and not(aPromennaRada='D') then begin
               mRelMOPR:= os.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
               mRelMOPR.New;
               mRelMOPR.SetFieldValueAsString('X_Activity_ID', mhead.OID);
               mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
               mRelMOPR.SetFieldValueAsString('Code', mHead.GetFieldValueAsString('BusOrder_ID.Code'));
               mRelMOPR.SetFieldValueAsString('Name', mHead.DisplayName);
               mRelMOPR.SetFieldValueAsString('U_popis',mParRow.ParamByName('Storecard_name').AsString);
               mRelMOPR.SetFieldValueAsString('U_Qunit',mParRow.ParamByName('qunit').AsString);
               mRelMOPR.SetFieldValueAsString('U_position',mParRow.ParamByName('Position').AsString);
               mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
               mRelMOPR.SetFieldValueAsFloat('U_Quantity',(NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString)));

               if mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0 then mRelMOPR.Save;
               mRelMOPR.Free;
          end;
       end;
     //konec záložky příslušenství
          //mHead.Save;
          //NxCopyFile(Directory +'\'+ FileName, '\\term00\klaes\vyroba\exporty\plast_o\zpracovano\'+Filename);
          //DeleteFile(Directory +'\'+ FileName);

      mHodnoty.free;
    mhead.Free;
      end;

      if NxIsBlank(aPromennaRada) and FileExists(Directory +'\'+ FileName) then begin
       exit
       end;
      
     //    NxCopyFile(Directory +'\'+ FileName, '\\term00\klaes\vyroba\exporty\plast_o\zpracovano\'+Filename);
     //     DeleteFile(Directory +'\'+ FileName);
      
     // end;
      end;
{        mParams.SaveToFile('d:\params.dat');
        mFile.Clear;
        mFile.Text := mParams.Text;
        mFile.SaveToFile('d:\params.txt');}
      finally
        mParams.Free;
      end;
    finally
      mFile.Free;
    end;
  except
    ProcessContinue := False;
    RaiseException(ExceptionMessage);
  end;
end;

begin
end.