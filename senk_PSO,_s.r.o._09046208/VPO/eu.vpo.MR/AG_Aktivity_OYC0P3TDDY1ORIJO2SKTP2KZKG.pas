uses 'eu.vpo.mr.getdata', 'eu.vpo.constants.const';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mMAction: TMultiAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '+ Založ MR';
  mAction.Hint := 'Založí zakázky a aktivity řady MR pro specifické montáže Realizace';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @CreateMR;

end;

procedure _PreLoadingProperties_PreHook(Self: TSiteForm; AParams: TNxParameters);
begin

end;

Procedure CreateMR(sender:TComponent);
var
 mSite:TSiteForm;
 mActivityBO, mBusOrderBO, mFirmBO, mFOBO: TNxCustomBusinessObject;
 mFirm_ID, mBOCode, mBusOrder_ID, mStreet, mCity, mPostCode, mEmail, mPhoneNumber, mName, mFirmOffice_ID, mActivity_ID:string;
 mDialog:boolean;
 mResult:integer;
 mOS:TNxCustomObjectSpace;
 mFirmOffices:TNxCustomBusinessMonikerCollection;
 mWorkCode, mDescription:string;
 mTermin:Extended;
 mAdresar:string;
begin
  mSite:=TComponent(sender).DynSite;
  mOS:=msite.BaseObjectSpace;
  mFirm_ID:='';
  mStreet:='';
  mCity:='';
  mPhoneNumber:='';
  mEmail:='';
  mName:='';
  mFirmOffice_ID:='';
  mWorkCode:='';
  mDescription:='';
  mTermin:=0;
  if NxMessageBox('Dotaz','Přejete vytvořit zakázku a aktivitu v řadě MR?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
     if GetBOData(msite, mFirm_ID, mStreet, mCity, mPostcode, mEmail, mPhoneNumber, mName, mWorkCode, mDescription, mTermin) then begin
        if NxIsEmptyOID(mFirm_ID) then begin
          NxShowSimpleMessage('Nebyla vybrána firma, ukončuji',msite);
          exit;
        end else begin
           mBOCode:=GetMaxCode(mOS,'MR'+AnsiRightstr(FormatDateTime('YYYY',date),2));
           mFirmBO:=mOS.CreateObject(Class_Firm);
           mFirmBO.Load(mFirm_ID,nil);
           mFirmOffices:=mFirmBO.GetLoadedCollectionMonikerForFieldCode(mFirmBO.GetFieldCode('FirmOffices'));
           mFOBO:=mFirmOffices.AddNewObject;
           mFOBO.prefill;
           mFOBO.SetFieldValueAsString('Name','Adresa stavby '+mBOCode);
           mFOBO.SetFieldValueAsBoolean('SynchronizeAddress',false);
           mFOBO.SetFieldValueAsString('Address_ID.Street',mStreet);
           mFOBO.SetFieldValueAsString('Address_ID.City',mCity);
           mFOBO.SetFieldValueAsString('Address_ID.PostCode',mPostCode);
           mFOBO.SetFieldValueAsString('Address_ID.Email',mEmail);
           mFOBO.SetFieldValueAsString('Address_ID.PhoneNumber1',mPhoneNumber);
           mFirmOffice_ID:=mFOBO.OID;
           mFirmBO.save;
           mFirmBO.free;


           mBusOrderBO:=mOS.CreateObject(Class_BusOrder);
           mBusOrderBO.new;
           mBusOrderBO.SetFieldValueAsString('Code', mBOCode);
           mBusOrderBO.SetFieldValueAsString('Firm_ID', mFirm_ID);
           if NxIsBlank(mName) then mBusOrderBO.SetFieldValueAsString('Name',mBusOrderBO.GetFieldValueAsString('Firm_ID.Name')) else
           mBusOrderBo.SetFieldValueAsString('Name', mBusOrderBO.GetFieldValueAsString('Firm_ID.Name') +' - '+mName);
           mBusOrderBO.SetFieldValueAsString('Division_ID','I000000101');
           mBusOrderBO.SetFieldValueAsString('X_FirmOffice_ID', mFirmOffice_ID);
           mBusOrderBO.SetFieldValueAsString('X_Stav','2100000101');
           mBusOrderBO.SetFieldValueAsDateTime('X_date_uvolneno_do_tpv',date);
           mBusOrderBO.SetFieldValueAsInteger('X_Termin_dodani',trunc(mTermin));
           mBusOrderBO.Save;
           mBusOrder_ID:=mBusOrderBO.OID;
           mAdresar:=Format('%s\%s\%s\%s', [cRootPath01+'vpo\A_zakazky', 'MR','20'+AnsiRightstr(FormatDateTime('YYYY',date),2),NxLeft(mBOCode,7)]);
           if not(DirectoryExists(mAdresar)) then NxCreateDir(mAdresar);
           mBusOrderBO.free;

           mActivityBO:=mOS.CreateObject(Class_CRMActivity);
           mActivityBO.New;
           mActivityBO.prefill;
           mActivityBO.SetFieldValueAsString('Description',mDescription);
           mActivityBO.SetFieldValueAsString('ActivityArea_ID','1000000101');
           mActivityBO.SetFieldValueAsString('ActivityType_ID','1000000101');
           mActivityBO.SetFieldValueAsString('ActQueue_id','1910000101');
           mActivityBO.SetFieldValueAsString('SolverRole_id','1N00000101');
           mActivityBO.SetFieldValueAsString('BusOrder_ID',mbusOrder_ID);
           //mActivityBO.SetFieldValueAsDateTime('SheduledStart$DATE', mActivityBO.GetFieldValueAsDateTime('PlannedEndDate$date')+7);
           mActivityBO.setFieldValueAsString('Division_ID',mActivityBO.GetFieldValueAsString('BusOrder_ID.Division_ID'));
           mActivityBO.setfieldvalueasstring('Firm_ID',mActivityBO.GetFieldValueAsString('BusOrder_ID.Firm_ID'));
           if not(NxIsEmptyOID(mActivityBO.GetFieldValueAsString('BusOrder_ID.X_FirmOffice_ID'))) then mActivityBO.SetFieldValueAsString('FirmOffice_ID',mActivityBO.GetFieldValueAsString('BusOrder_ID.X_FirmOffice_ID'));
           mActivityBO.SetFieldValueAsString('X_WorkCode',mWorkCode);
           mActivityBO.SetFieldValueAsString('Subject',mBOCode+' '+mActivityBO.GetFieldValueAsString('FirmOffice_ID.Address_ID.City'));
           mActivityBO.save;
           mActivity_ID:=mActivityBO.OID;
           mActivityBO.free;


           TDynSiteForm(mSite).RefreshData;
           TDynSiteForm(mSite).ActiveDataSet.SeekID(mActivity_ID);
        end;
     end;
  end;
end;

function GetMaxCode(var OS:TNxCustomObjectSpace; var aPrefix:string;):string;
var
 mList:TStringList;
 mStr:string;
begin
  Result:='';
  mList:=TStringList.Create;
  os.SQLSelect(format('Select max(code) from busorders where code like ''%s'' ',[aPrefix+'___']),mList);
  if (Length(mList.strings[0]))< 7 then Result:=aPrefix+'001' else begin
   mStr:=AnsiRightStr('000'+IntToStr(StrToInt(AnsiRightStr(mlist.Strings[0],3))+1),3);
   Result:=aPrefix+mStr;
  end;
end;

begin
end.