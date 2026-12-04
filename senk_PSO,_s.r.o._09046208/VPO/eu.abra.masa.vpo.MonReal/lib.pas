procedure CreateCRMActivity (OS: TNxCustomObjectSpace; var ProcessContinue: Boolean; Directory: string; FileName: string);
var
 mList:TStringList;
 i,j,k:integer;
 mFirmBO, mFirmOfficeBO:TNxCustomBusinessObject;
 mMOPRCode:string;
 mFirmName, mOrgIdentNumber, mVATIdentNumber, mStreet, mCity, mPostCode, mPhoneNumber, mEmail, mFOName, mFOStreet, mFOCity, mFOPostCode:string;
 mRealFirm_ID, mRealFirmOffice_ID:string;
 mHeaderString, mTempString:string;
 mFirm_ID, mFirmOffice_ID,mFOSync:string;
 mFirmOffices:TNxCustomBusinessMonikerCollection;
 mHeadBOCode:string;
 mBusOrderBO,mActivityBO, mRelMOPR:TNxCustomBusinessObject;
 mBusOrder_ID, mActivity_ID:string;
 mBOCode, mQuantity, mPopis, mQunit, mPozice:string;
 mWorkCode, aPromenna_ID:string;
 mDurationhours:extended;
begin
  mList:=TStringList.Create;
  mList.LoadFromFile(Directory+'\'+FileName);
  mHeaderString:=mList.Strings[0];
  mFirmName:=NxTrapStr(mHeaderString,';');
  mOrgIdentNumber:=NxTrapStr(mHeaderString,';');
  mVATIdentNumber:=NxTrapStr(mHeaderString,';');
  mStreet:=NxTrapStr(mHeaderString,';');
  mCity:=NxTrapStr(mHeaderString,';');
  mPostCode:=NxTrapStr(mHeaderString,';');
  mPhoneNumber:=NxTrapStr(mHeaderString,';');
  mEmail:=NxTrapStr(mHeaderString,';');
  mFOName:=NxTrapStr(mHeaderString,';');
  mFOStreet:=NxTrapStr(mHeaderString,';');
  mFOCity:=NxTrapStr(mHeaderString,';');
  mFOPostCode:=NxTrapStr(mHeaderString,';');
  mFOSync:=NxTrapStr(mHeaderString,';');
  mRealFirm_ID:=NxTrapStr(mHeaderString,';');
  mRealFirmOffice_ID:=NxTrapStr(mHeaderString,';');
  mFirm_ID:='';
  mFirmOffice_ID:='';
  mFirm_ID:=scrFirmCustom_ID(OS,'f.Name',mFirmName,'A.Street',mStreet, 'F.orgidentnumber', mOrgIdentNumber);
  if NxIsEmptyOID(mFirm_ID) then begin
        mFirmBO:=OS.CreateObject(Class_Firm);
        mFirmBO.New;
        mFirmBO.Prefill;
        mFirmBO.SetFieldValueAsString('Name',mFirmName);
        mFirmBO.SetFieldValueAsString('OrgIdentNumber',mOrgIdentNumber);
        mFirmBO.SetFieldValueAsString('VatIdentNumber',mVATIdentNumber);
        mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.Street',mStreet);
        mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.City',mCity);
        mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.PostCode',mPostCode);
        mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.PhoneNumber1',mPhoneNumber);
        mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.Email',mEmail);
        mFirmBO.SetFieldValueAsString('X_REALFirm_ID',mRealFirm_ID);
        if mFOSync='False' then begin
          mFirmOffices:=mFirmBO.GetLoadedCollectionMonikerForFieldCode(mFirmBO.GetFieldCode('FirmOffices'));
          mFirmOfficeBO:=mFirmOffices.AddNewObject;
          mFirmOfficeBO.SetFieldValueAsString('Name', mFOName);
          mFirmOfficeBO.SetFieldValueAsBoolean('SynchronizeAddress', False);
          mFirmOfficeBO.SetFieldValueAsString('Address_ID.Street',mFOStreet);
          mFirmOfficeBO.SetFieldValueAsString('Address_ID.City',mFOCity);
          mFirmOfficeBO.SetFieldValueAsString('Address_ID.PostCode',mFOPostCode);
          mFirmOfficeBO.SetFieldValueAsString('X_RealFirmOffice_ID',mRealFirmOffice_ID);
          mFirmOffice_ID:=mFirmOfficeBO.OID;
        end;
        mFirmBO.Save;
        mFirm_ID:=mFirmBO.OID;
        mFirmBO.free;
      end else begin
        mFirmBO:=OS.CreateObject(Class_Firm);
        mFirmBO.load(mFirm_ID,nil);
        mFirmOffices:=mFirmBO.GetLoadedCollectionMonikerForFieldCode(mFirmBO.GetFieldCode('FirmOffices'));
        if mFOSync='False' then begin
          for k:=0 to mFirmOffices.count-1 do begin
             if mFirmOffices.BusinessObject[k].GetFieldValueAsString('X_RealFirmOffice_ID')=mRealFirmOffice_ID then mFirmOffice_ID:=mFirmOffices.BusinessObject[k].OID;
          end;
          if NxIsEmptyOID(mFirmOffice_ID) then begin
            mFirmOfficeBO:=mFirmOffices.AddNewObject;
            mFirmOfficeBO.SetFieldValueAsString('Name', mFOName);
            mFirmOfficeBO.SetFieldValueAsBoolean('SynchronizeAddress', False);
            mFirmOfficeBO.SetFieldValueAsString('Address_ID.Street',mFOStreet);
            mFirmOfficeBO.SetFieldValueAsString('Address_ID.City',mFOCity);
            mFirmOfficeBO.SetFieldValueAsString('Address_ID.PostCode',mFOPostCode);
            mFirmOfficeBO.SetFieldValueAsString('X_RealFirmOffice_ID',mRealFirmOffice_ID);
            mFirmOffice_ID:=mFirmOfficeBO.OID;
            mFirmBO.save;
          end;
        end;
      end;
   //konec firem
   // založení zakázky
           mHeadBOCode:=NxSearchReplace(FileName,'.csv','',[srall]);
           mBusOrder_ID:=GetBusOrder_ID(OS,mHeadBOCode);
           if NxIsEmptyOID(mBusOrder_ID) then begin
               mBusOrderBO:=OS.CreateObject(Class_BusOrder);
               mBusOrderBO.new;
               mBusOrderBO.SetFieldValueAsString('Code', mHeadBOCode);
               mBusOrderBO.SetFieldValueAsString('Firm_ID', mFirm_ID);
               mBusOrderBo.SetFieldValueAsString('Name', mBusOrderBO.GetFieldValueAsString('Firm_ID.Name'));
               mBusOrderBO.SetFieldValueAsString('Division_ID','1Z20000101');
               mBusOrderBO.SetFieldValueAsString('X_FirmOffice_ID', mFirmOffice_ID);
               mBusOrderBO.SetFieldValueAsString('X_Stav','2100000101');
               mBusOrderBO.SetFieldValueAsDateTime('X_date_uvolneno_do_tpv',date);
               mBusOrderBO.Save;
               mBusOrder_ID:=mBusOrderBO.OID;
               mBusOrderBO.free;
           end;

   //Konec zakázky
   //začátek aktivity
           mActivityBO:=OS.CreateObject(Class_CRMActivity);
           mActivityBO.New;
           mActivityBO.prefill;
           mActivityBO.SetFieldValueAsString('Description','Popisek');
           mActivityBO.SetFieldValueAsString('ActivityArea_ID','1000000101');
           mActivityBO.SetFieldValueAsString('ActivityType_ID','1000000101');
           mActivityBO.SetFieldValueAsString('ActQueue_id','1910000101');
           mActivityBO.SetFieldValueAsString('SolverRole_id','1N00000101');
           mActivityBO.SetFieldValueAsString('BusOrder_ID',mbusOrder_ID);
           //mActivityBO.SetFieldValueAsDateTime('SheduledStart$DATE', mActivityBO.GetFieldValueAsDateTime('PlannedEndDate$date')+7);
           mActivityBO.setFieldValueAsString('Division_ID',mActivityBO.GetFieldValueAsString('BusOrder_ID.Division_ID'));
           mActivityBO.setfieldvalueasstring('Firm_ID',mActivityBO.GetFieldValueAsString('BusOrder_ID.Firm_ID'));
           if not(NxIsEmptyOID(mActivityBO.GetFieldValueAsString('BusOrder_ID.X_FirmOffice_ID'))) then mActivityBO.SetFieldValueAsString('FirmOffice_ID',mActivityBO.GetFieldValueAsString('BusOrder_ID.X_FirmOffice_ID'));
           //mActivityBO.SetFieldValueAsString('X_WorkCode',mWorkCode);
           mActivityBO.SetFieldValueAsString('Subject',mHeadBOCode+' '+mActivityBO.GetFieldValueAsString('FirmOffice_ID.Address_ID.City'));
           mActivityBO.save;
           mActivity_ID:=mActivityBO.OID;
           mActivityBO.free;



    for i:=1 to mList.count-1 do begin
      mTempString:=mList.Strings[i];
      mBOCode:=NxTrapStr(mTempString,';');
      mMOPRCode:=NxTrapStr(mTempString,';');
      mQuantity:=NxTrapStr(mTempString,';');
      mPopis:=NxTrapStr(mTempString,';');
      mQunit:=NxTrapStr(mTempString,';');
      mPozice:=NxTrapStr(mTempString,';');
      if not(mMOPRCode='INFO') then begin
          aPromenna_ID:=scrGetMOPR_ID(OS,'X_KODklaes',mMOPRCode);
          if not(NxIsEmptyOID(aPromenna_ID)) then begin
               mRelMOPR:= OS.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
               mRelMOPR.New;
               mRelMOPR.SetFieldValueAsString('X_Activity_ID', mActivity_ID);
               mRelMOPR.SetFieldValueAsString('X_MOPR_ID', aPromenna_ID);
               mRelMOPR.SetFieldValueAsString('Code', mBOCode);
               //mRelMOPR.SetFieldValueAsString('Name', mHead.DisplayName);
               mRelMOPR.SetFieldValueAsFloat('U_Quantity',NxIBStrToFloat(mQuantity));
               mRelMOPR.SetFieldValueAsString('U_popis',mPopis);
               mRelMOPR.SetFieldValueAsString('U_Qunit',mQunit);
               mRelMOPR.SetFieldValueAsString('U_position',mPozice);
               mRelMOPR.SetFieldValueAsString('X_PosIndex',mPozice);
               //mRelMOPR.SetFieldValueAsDateTime('U_date',mHead.GetFieldValueAsDateTime('SheduledStart$DATE'));
               if NxSearch(mWorkCode,mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_CodeForActivity'),[srAll],0)=0 then mWorkCode:=mWorkCode+mRelMOPR.GetFieldValueAsString('X_MOPR_ID.X_CodeForActivity');
               mDurationHours:=mDurationHours+(mRelMOPR.GetFieldValueAsFloat('X_MOPR_ID.X_NormoHodiny')*mRelMOPR.GetFieldValueAsFloat('U_Quantity'));


               if (mRelMOPR.GetFieldValueAsFloat('U_Quantity')>0) then mRelMOPR.Save;
               mRelMOPR.Free;
          end;


      end;
    end;
          mActivityBO:=os.CreateObject(Class_CRMActivity);
          mActivityBO.load(mActivity_ID,nil);
          mActivityBO.SetFieldValueAsString('X_WorkCode',mWorkCode);
          mActivityBO.SetFieldValueAsFloat('SheduledDuration$DATE',(mDurationHours/24)/mActivityBO.GetFieldValueAsFloat('SolverRole_id.X_PocetPracovniku'));
          mActivityBO.SetFieldValueAsFloat('RealDuration$DATE',(mDurationHours/24)/mActivityBO.GetFieldValueAsFloat('SolverRole_id.X_PocetPracovniku'));
          mActivityBO.Save;
  ProcessContinue := True;
  
end;

function scrGetMOPR_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM DefRollData WHERE %s like ''%s'' and Hidden=''N'' and clsid=''QFVCIXECTYYOZD50NCRCWB5XH4''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function scrFirmCustom_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string;AFieldName2 : string; AValue2 : string;AFieldName3 : string; AValue3 : string) : string;
const
  cSQL = 'SELECT f.ID FROM Firms f left join addresses a on a.id=f.residenceaddress_id WHERE ((%s like ''%s'' and %s like ''%s'') and (%s like ''%s'')) and f.Hidden=''N'' and f.firm_id is null ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue, AFieldName2, AValue2, AFieldName3, AValue3]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

function GetBusOrder_ID(AOS : TNxCustomObjectSpace; aCode : string) : String;
const
  cSQL = 'SELECT id FROM BusOrders WHERE Code=''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

begin
end.