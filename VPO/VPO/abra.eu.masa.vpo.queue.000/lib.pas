uses 'abra.eu.masa.vpo.queue.000.fce', 'eu.vpo.constants.const';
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
  nestandarttext, aPromenna, aPromenna_ID: string;
  mHead, mBusOrder, mFirm, mAddress, mDivisionBO, mFirmOffice: TNxCustomBusinessObject;
  mRows : TNxCustomBusinessMonikerCollection;
  lodziev, lodzien, oknas, oknad, hlinikv, hlinikn, rolety,placservis: double;
  mMemory:TMemoryStream;
  mBytes:TBytes;
begin
  try
    mFile := TStringList.Create();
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
      if not(mBusOrder_ID='') then begin
      mBusOrder:=OS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
      mBusOrder.Load(mBusOrder_id,nil);
      mDivision_ID:=mBusOrder.GetFieldValueAsString('Division_ID');
        mDivisionBO:=OS.CreateObject('O1X54EUXPZCL35CH000ILPWJF4');
        mDivisionBO.Load(mDivision_ID,nil);
        if not(NxIsBlank(mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak'))) then mTo:=mDivisionBO.GetFieldValueAsString('X_mail_notifikace_zak') else
        mto:= mDivisionBO.GetMonikerForFieldCode(mDivisionBO.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('Email');;
        if mBusOrder.GetFieldValueAsBoolean('X_uvolneno') then begin
          SendMail('isabra@vpo.cz', mTO, '', scrEmailBusOrder(OS) ,trim(nxleft(mheader,Length(mheader)-1))+ ' byla již uvolněna do TPV, Z60 soubor nebyl znovu zpracován', 'Kontaktujte dispečera výroby!!!', '', 1);
          //NxCopyFile(Directory +'\'+ FileName, cRootPath02+'klaes\vyroba\exporty\plast_o\zpracovano\'+Filename);
          DeleteFile(Directory +'\'+ FileName);
        exit;
        end;
      mFirm:=mBusOrder.GetMonikerForFieldCode(mbusorder.getfieldcode('Firm_ID')).BusinessObject;
      maddress:=mfirm.GetMonikerForFieldCode(mFirm.GetFieldCode('ResidenceAddress_id')).BusinessObject;
      demontaz:=0;
      demontazzelezo:=0;
      montaz:=0;
      pripsparint:=0;
      zplech:=0;
      parapetinterierbm:=0;
      parapetexterierbm:=0;
      horizontzalm:=0;
      dversit:=0;
      oknosit:=0;
      zzednicek2o:=0;
      zednickakastl:=0;
      odvozsuti:=0;
      parapetintks:=0;
      parapetextks:=0;
      zaluzieks:=0;
      oknositks:=0;
      dversitks:=0;
      vratamontaz:=0;
      vrata:=0;
      zednickakastlkolma:=0;
      lista:=0;
      lodzien:=0;
      lodziev:=0;
      oknas:=0;
      oknad:=0;
      hlinikn:=0;
      hlinikv:=0;
      rolety:=0;
      placservis:=0;
      


      for i := 0 to TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count - 1 do begin
        mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));
         { aPromenna_id:='';
          aPromenna_ID:=scrGetMOPR_ID(OS,'X_KODklaes',mParRow.ParamByName('StoreCard_Code').AsString);
          if not(NxIsEmptyOID(aPromenna_ID)) then begin
             if  scrGetMOPR_Standart(OS,'ID',aPromenna_ID)='N' then begin
                 aPromenna:=scrGetMOPR_Promena(OS,'ID',aPromenna_ID);
                   aPromenna:=aPromenna++NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
                 end;
          end;
        }
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132140' then demontaz:=demontaz+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132141' then demontazzelezo:=demontazzelezo+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132142' then montaz:=montaz+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132143' then pripsparint:=pripsparint+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132144' then zplech:=zplech+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132146' then parapetinterierbm:=parapetinterierbm+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132147' then parapetexterierbm:=parapetexterierbm+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132148' then horizontzalm:=horizontzalm+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132149' then dversit:=dversit+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132150' then oknosit:=oknosit+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132151' then zzednicek2o:=zzednicek2o+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132152' then zednickakastl:=zednickakastl+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132212' then vratamontaz:=vratamontaz+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132153' then zednickakastlkolma:=zednickakastlkolma+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132154' then odvozsuti:=odvozsuti+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132202' then nestandart:=nestandart+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132202' then nestandarttext:=nestandarttext+ (mParRow.ParamByName('Position').AsString)+' | '+((mParRow.ParamByName('Storecard_name').AsString))+' | '+(mParRow.ParamByName('Quantity_m').AsString)+(mParRow.ParamByName('Qunit').AsString)+' | '+(mParRow.ParamByName('Price').AsString)+ 'Kč'+chr(13)+chr(10);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132222' then nestandarttext:=nestandarttext+ (mParRow.ParamByName('Position').AsString)+' | '+((mParRow.ParamByName('Storecard_name').AsString))+' | '+(mParRow.ParamByName('Quantity_m').AsString)+(mParRow.ParamByName('Qunit').AsString)+' | '+(mParRow.ParamByName('Price').AsString)+ 'Kč'+chr(13)+chr(10);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1303050947' then nestandarttext:=nestandarttext+ (mParRow.ParamByName('Position').AsString)+' | '+((mParRow.ParamByName('Storecard_name').AsString))+' | '+(mParRow.ParamByName('Quantity_m').AsString)+(mParRow.ParamByName('Qunit').AsString)+' | '+(mParRow.ParamByName('Price').AsString)+ 'Kč'+chr(13)+chr(10);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132210' then parapetintks:=parapetintks+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132211' then parapetextks:=parapetextks+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132212' then zaluzieks:=zaluzieks+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132213' then oknositks:=oknositks+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132214' then dversitks:=dversitks+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132216' then vrata:=vrata+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202132215' then lista:=lista+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202211201' then sparaext:=sparaext+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1202211159' then sparaint:=sparaint+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1303041619' then lodzien:=lodzien+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1303041618' then lodziev:=lodziev+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1303041620' then oknas:=oknas+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1303041621' then oknad:=oknad+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1303041623' then hlinikn:=hlinikn+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1303041622' then hlinikv:=hlinikv+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1303050914' then rolety:=rolety+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);
        if trim(mParRow.ParamByName('StoreCard_Code').AsString)='MOPR1305201501' then placservis:=placservis+NxIBStrToFloat(mParRow.ParamByName('Quantity_m').AsString)*NxIBStrToFloat(mParRow.ParamByName('Quantity_ks').AsString);






      end;
      mActivity_id:=scrGetActivity_ID(OS,'1000000101','1000000101','1000000101',mBusOrder_id);
      if not(NxIsEmptyOID(mActivity_ID)) or ((montaz+demontaz+demontazzelezo+pripsparint+zplech+parapetinterierbm+nestandart+placservis+
      parapetexterierbm+horizontzalm+dversit+oknosit+zzednicek2o+zednickakastl+odvozsuti+vrata+vratamontaz+lodzien+lodziev+oknas+oknad+hlinikn+hlinikv+rolety)>0) then begin
      mHead := OS.CreateObject('AVV1JYV5AVNOZHQCK0D4CJFUCS');

      if NxIsEmptyOID(mActivity_ID) then begin
      mHead.New;
      mHead.Prefill;

      if placservis=0 then begin
         //mHead.SetFieldValueAsString('Description','Plán montáže pro zakázku '+ trim(nxleft(mheader,Length(mheader)-1)));
         mHead.SetFieldValueAsString('ActivityArea_ID','1000000101');
         mHead.SetFieldValueAsString('ActivityType_ID','1000000101');
         mHead.SetFieldValueAsString('ActQueue_id','1000000101');
      end;
      if placservis>0 then begin
         //mHead.SetFieldValueAsString('Description','Placený servis pro zakázku '+ trim(nxleft(mheader,Length(mheader)-1)));
         mHead.SetFieldValueAsString('ActivityArea_ID','1000000101');
         mHead.SetFieldValueAsString('ActivityType_ID','1100000101');
         mHead.SetFieldValueAsString('ActQueue_id','1400000101');
      end;
      if copy(Trim(trim(nxleft(mheader,Length(mheader)-1))),1,2)='QL' then begin
         mHead.SetFieldValueAsString('ActivityType_ID','1100000101');
         mHead.SetFieldValueAsString('ActQueue_id','1400000101');
      end;
      if copy(Trim(trim(nxleft(mheader,Length(mheader)-1))),1,2)='YR' then begin
         mHead.SetFieldValueAsString('ActivityType_ID','1100000101');
         mHead.SetFieldValueAsString('ActQueue_id','1100000101');
      end;
      
      mHead.SetFieldValueAsString('SolverRole_id','1N00000101');
      mhead.SetFieldValueAsString('BusOrder_ID',mbusOrder_ID);
      mHead.SetFieldValueAsDateTime('SheduledStart$DATE', mbusorder.GetFieldValueAsDateTime('PlannedEndDate$date')+7);
      mHead.setFieldValueAsString('Division_ID',mbusorder.GetFieldValueAsString('Division_ID'));
      mhead.setfieldvalueasstring('Firm_ID',mBusOrder.GetFieldValueAsString('Firm_ID'));

      end;
      if not(NxIsEmptyOID(mActivity_ID)) then begin
      mhead.Load(mActivity_ID,nil);
      end;
      mHead.SetFieldValueAsString('Description',nestandarttext);
      mhead.SetFieldValueAsString('FirmOffice_ID',mBusOrder.GetFieldValueAsString('X_firmoffice_ID'));
      mFirmOffice:=mhead.GetMonikerForFieldCode(mHead.GetFieldCode('FirmOffice_ID')).BusinessObject;
      mHead.SetFieldValueAsString('Subject', trim(nxleft(mheader,Length(mheader)-1))+', '+mfirmoffice.GetMonikerForFieldCode(mFirmOffice.GetFieldCode('Address_ID')).BusinessObject.GetFieldValueAsString('City'));
      mhead.SetFieldValueAsFloat('X_montaz',montaz);
      mhead.SetFieldValueAsFloat('X_demontaz',demontaz);
      mhead.SetFieldValueAsFloat('X_demontazzelezo',demontazzelezo);
      mhead.SetFieldValueAsFloat('X_montazvrata',vratamontaz);
      mHead.SetFieldValueAsFloat('X_pripsparaint',sparaint);
      mHead.SetFieldValueAsFloat('X_montspara',pripsparint);
      mHead.SetFieldValueAsFloat('X_pripsparaext',sparaext);
      mHead.SetFieldValueAsFloat('X_zplech',zplech);
      mHead.SetFieldValueAsFloat('X_parapetinterierbm',parapetinterierbm);
      mHead.SetFieldValueAsFloat('X_parapetexterierbm',parapetexterierbm);
      mHead.SetFieldValueAsInteger('X_zaluzie',StrToInt(NxFloatToStr(horizontzalm,4,0)));
      mHead.SetFieldValueAsInteger('X_dvernisite',StrToInt(NxFloatToStr(dversit,4,0)));
      mHead.SetFieldValueAsInteger('X_okennisite',StrToInt(NxFloatToStr(oknosit,4,0)));
      mHead.SetFieldValueAsFloat('X_zednickazdvojena',zzednicek2o);
      mHead.SetFieldValueAsFloat('X_zednickakastlova',zednickakastl);
      mHead.SetFieldValueAsFloat('X_zednickakastlovakolma',zednickakastlkolma);
      mHead.SetFieldValueAsInteger('X_odvozsuti',StrToInt(NxFloatToStr(odvozsuti,4,0)));
      mHead.SetFieldValueAsInteger('X_parapetinterier',StrToInt(NxFloatToStr(parapetintks,4,0)));
      mHead.SetFieldValueAsInteger('X_parapetexterier',StrToInt(NxFloatToStr(parapetextks,4,0)));
      mHead.SetFieldValueAsInteger('X_zaluzieks',StrToInt(NxFloatToStr(zaluzieks,4,0)));
      mHead.SetFieldValueAsInteger('X_dvernisiteks',StrToInt(NxFloatToStr(dversitks,4,0)));
      mHead.SetFieldValueAsInteger('X_okennisiteks',StrToInt(NxFloatToStr(oknositks,4,0)));
      mHead.SetFieldValueAsInteger('X_vrata',StrToInt(NxFloatToStr(vrata,4,0)));
      
      mHead.SetFieldValueAsInteger('X_lodzien',StrToInt(NxFloatToStr(lodzien,4,0)));
      mHead.SetFieldValueAsInteger('X_lodziev',StrToInt(NxFloatToStr(lodziev,4,0)));
      mHead.SetFieldValueAsInteger('X_oknas',StrToInt(NxFloatToStr(oknas,4,0)));
      mHead.SetFieldValueAsInteger('X_oknad',StrToInt(NxFloatToStr(oknad,4,0)));
      mHead.SetFieldValueAsInteger('X_hlinikv',StrToInt(NxFloatToStr(hlinikv,4,0)));
      mHead.SetFieldValueAsInteger('X_hlinikn',StrToInt(NxFloatToStr(hlinikn,4,0)));
      mHead.SetFieldValueAsInteger('X_rolety',StrToInt(NxFloatToStr(rolety,4,0)));
      
      MHEAD.SetFieldValueAsBoolean('X_express',mBusOrder.GetFieldValueAsBoolean('X_express'));
      mHead.SetFieldValueAsFloat('X_llista',lista);
      
         mHead.Save;
      end;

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
      mMemory.Free;
    end;
  except
    ProcessContinue := False;
    RaiseException(ExceptionMessage);
  end;
end;

begin
end.