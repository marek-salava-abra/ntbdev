uses 'eu.vpo.import.fce';

procedure InitSite_Hook(Self: TSiteForm);

var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  //mAction.Name := 'Import dokladu';
  mAction.Caption := '+ Import montáže';
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Category := 'tablist';
  mAction.Hint := 'Naimportuje XML výstup aktivity z plánu montáží';
  mAction.OnExecute := @ImportOV;

   mAction := Self.GetNewAction;
  //mAction.Name := 'Import dokladu';
  mAction.Caption := '+ Import reklamace';
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Category := 'tablist';
  mAction.Hint := 'Naimportuje XML výstup aktivity z reklamací';
  mAction.OnExecute := @ImportReklamace;

  mAction := Self.GetNewAction;
  //mAction.Name := 'Import dokladu';
  mAction.Caption := '+ Import SRPS';
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Category := 'tablist';
  mAction.Hint := 'Naimportuje XML výstup objednávky z VPO';
  mAction.OnExecute := @ImportSRPS;

end;

Procedure importOV(sender:TComponent);
var
 mSite:TSiteForm;
 mOpenDlg:TOpenDialog;
 mXMLHead:TNxScriptingXMLWrapper;
 i,j:integer;
 mOrderBO, mOrderRowBO, mStoreCardBO, mBusOrderBO, mUnitBO:TNxCustomBusinessObject;
 mRows, mUnits:TNxCustomBusinessMonikerCollection;
 mOS:TNxCustomObjectSpace;
 mFirm_ID, mStoreCard_ID, mBusOrder_ID, mOrder_ID, mStoreCardCategory_ID:String;
begin
 mSite:=TComponent(sender).DynSite;
 mOS:=mSite.BaseObjectSpace;
 mOpenDlg := TOpenDialog.Create(Sender);
 mOpenDlg.Filter:='XML objednávky|*.xml';
 mOpenDlg.InitialDir:='\\sql02\AbraGen\DataExchange\REA\';
 //mOpenDlg.Options :=[fdoFileMustExist];
 if mOpenDlg.Execute then begin
   try
     mXMLHead := TNxScriptingXMLWrapper.Create;
     mXMLHead.loadFromFile(mOpenDlg.FileName);
     for i:=0 to mXMLHead.getElementsCountInArray('order')-1 do begin
      if not(AnsiLeftStr(mXMLHead.getElementAsString('order['+inttostr(i)+'].AbraName'),1)='M') then begin
        NxShowSimpleMessage(mXMLHead.getElementAsString('order['+inttostr(i)+'].AbraName')+ ' není montážní. Ukončuji.',mSite);
        exit;
      end;
      mOrderBO:=mOS.CreateObject(Class_ReceivedOrder);
      mOrderBO.New;
      mOrderBO.Prefill;
      mOrderBO.SetFieldValueAsString('DocQueue_ID','2080000101');
      mOrderbo.SetFieldValueAsString('BankAccount_ID','1000000101');
      mFirm_ID:=GetFirm_ID(mOS,mXMLHead.getElementAsString('order['+inttostr(i)+'].OwnOrgIdentNumber'));
      mOrderBO.SetFieldValueAsString('Firm_ID',mFirm_ID);
      mOrderBo.SetFieldValueAsString('ExternalNumber',NxLeft(mXMLHead.getElementAsString('order['+inttostr(i)+'].InternalIdentification'),30));
     // if mXMLHead.getElementAsString('order['+inttostr(i)+'].PDP')='Ano' then
          mOrderBO.SetFieldValueAsBoolean('IsReverseChargeDeclared',True);
      morderbo.SetFieldValueAsDateTime('DocDate$Date',mXMLHead.getElementAsDateTime('order['+inttostr(i)+'].VAtDate'));
      mOrderBO.SetFieldValueAsString('Period_ID',GetPeriodID(mOS,mOrderBO.GetFieldValueAsDateTime('DocDate$DATE')));
      mRows:=mOrderBO.GetLoadedCollectionMonikerForFieldCode(mOrderBO.GetFieldCode('Rows'));
       if mXMLHead.getElementsCountInArray('order['+inttostr(i)+'].rows.row')>0 then begin
        for j:=0 to  mXMLHead.getElementsCountInArray('order['+inttostr(i)+'].rows.row')-1 do begin
          mOrderBO.SetFieldValueAsString('Description','Montáž '+mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].BusOrderCode')+' '+mXMLHead.getElementAsString('order['+inttostr(i)+'].AbraName'));
          mOrderRowBO:=mRows.AddNewObject;
          mOrderRowBO.Prefill;
          mOrderRowBO.SetFieldValueAsInteger('RowType',2);
          mOrderRowBO.SetFieldValueAsString('Text',mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].BusOrderCode')+' '+mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].text'));
          mOrderRowBo.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].Quantity')));
          mOrderRowBo.SetFieldValueAsString('QUnit',mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].QUnit'));
          if mOrderBO.GetFieldValueAsBoolean('IsReverseChargeDeclared') then mOrderRowBO.SetFieldValueAsInteger('VATMode',1);
          mOrderRowBO.SetFieldValueAsString('VatRate_ID',GetVatRate_ID(mOS,mXMLHead.getElementAsString('order['+inttostr(i)+'].VATRate')));
          if mOrderBO.GetFieldValueAsBoolean('IsReverseChargeDeclared') then mOrderRowBO.SetFieldValueAsString('DRCArticle_ID','1100000000');
          mOrderRowBo.SetFieldValueAsFloat('UnitPrice',0);
          mOrderRowBO.SetfieldvalueasFloat('TotalPrice',NxIBStrToFloat(mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].TotalPrice')));
          mOrderRowBO.SetFieldValueAsString('Division_ID','1000000101');
          mOrderRowBO.SetFieldValueAsString('X_MOPRCode',mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].MOPRCode'));
          mOrderRowBo.SetFieldValueAsString('IncomeType_ID',GetIncomeType_ID(mOS,mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].IncomeCode')));
          if (mOrderRowBO.GetFieldValueAsString('IncomeType_ID.Code')='602001') and (mXMLHead.getElementAsString('order['+inttostr(i)+'].Plan') in ['1','2']) then mOrderRowBO.SetFieldValueAsString('Division_ID','1060000101');
          if (mOrderRowBO.GetFieldValueAsString('IncomeType_ID.Code')='602001') and (mXMLHead.getElementAsString('order['+inttostr(i)+'].Plan') in ['3','4']) then mOrderRowBO.SetFieldValueAsString('Division_ID','1070000101');
          if (mOrderRowBO.GetFieldValueAsString('IncomeType_ID.Code')='602001') and (mXMLHead.getElementAsString('order['+inttostr(i)+'].Plan') in ['6']) then mOrderRowBO.SetFieldValueAsString('Division_ID','1060000101');
          if (mOrderRowBO.GetFieldValueAsString('IncomeType_ID.Code')='602002') and (mXMLHead.getElementAsString('order['+inttostr(i)+'].Plan') in ['1','2']) then mOrderRowBO.SetFieldValueAsString('Division_ID','1010000101');
          if (mOrderRowBO.GetFieldValueAsString('IncomeType_ID.Code')='602002') and (mXMLHead.getElementAsString('order['+inttostr(i)+'].Plan') in ['3','4']) then mOrderRowBO.SetFieldValueAsString('Division_ID','2050000101');
          if (mOrderRowBO.GetFieldValueAsString('IncomeType_ID.Code')='602002') and (mXMLHead.getElementAsString('order['+inttostr(i)+'].Plan') in ['6']) then mOrderRowBO.SetFieldValueAsString('Division_ID','1010000101');
          mOrderRowBO.SetFieldValueAsDateTime('DeliveryDate$Date',mOrderBO.GetFieldValueAsDateTime('DocDate$DATE'));
          if mOrderRowBO.GetFieldValueAsString('X_MOPRCode')='MOPR2107151512' then mOrderRowBO.SetFieldValueAsString('Division_ID','1060000101');
        end;
       end;
      mOrderBO.Save;
      mOrder_ID:=mOrderBO.OID;
      mOrderBO.free;
     end;
   finally
     //NxShowSimpleMessage(mOpenDlg.filename+#13#10+NxSearchReplace(mOpenDlg.FileName,'\\sql02\AbraGen\DataExchange\','\\sql02\AbraGen\DataExchange\Processed\',[srall]),nil);
     NxCopyFile(mOpenDlg.FileName,NxSearchReplace(mOpenDlg.FileName,'\\sql02\AbraGen\DataExchange\','\\sql02\AbraGen\DataExchange\Processed\',[srall]));
     DeleteFile(mOpenDlg.FileName);
     TDynSiteForm(mSite).RefreshData;
     TDynSiteForm(mSite).ActiveDataSet.SeekID(mOrder_ID);
   end;
 end;
end;

Procedure importReklamace(sender:TComponent);
var
 mSite:TSiteForm;
 mOpenDlg:TOpenDialog;
 mXMLHead:TNxScriptingXMLWrapper;
 i,j:integer;
 mOrderBO, mOrderRowBO, mStoreCardBO, mBusOrderBO, mUnitBO:TNxCustomBusinessObject;
 mRows, mUnits:TNxCustomBusinessMonikerCollection;
 mOS:TNxCustomObjectSpace;
 mFirm_ID, mStoreCard_ID, mBusOrder_ID, mOrder_ID, mStoreCardCategory_ID:String;
begin
 mSite:=TComponent(sender).DynSite;
 mOS:=mSite.BaseObjectSpace;
 mOpenDlg := TOpenDialog.Create(Sender);
 mOpenDlg.Filter:='XML objednávky|*.xml';
 mOpenDlg.InitialDir:='\\sql02\AbraGen\DataExchange\REA\';
 //mOpenDlg.Options :=[fdoFileMustExist];
 if mOpenDlg.Execute then begin
   try
     mXMLHead := TNxScriptingXMLWrapper.Create;
     mXMLHead.loadFromFile(mOpenDlg.FileName);
     for i:=0 to mXMLHead.getElementsCountInArray('order')-1 do begin
      if not(AnsiLeftStr(mXMLHead.getElementAsString('order['+inttostr(i)+'].AbraName'),1)='R') then begin
        NxShowSimpleMessage(mXMLHead.getElementAsString('order['+inttostr(i)+'].AbraName')+ ' není reklamační. Ukončuji.',mSite);
        exit;
      end;
      mOrderBO:=mOS.CreateObject(Class_ReceivedOrder);
      mOrderBO.New;
      mOrderBO.Prefill;
      mOrderBO.SetFieldValueAsString('DocQueue_ID','10A0000101');
      mOrderbo.SetFieldValueAsString('BankAccount_ID','1000000101');
      mFirm_ID:=GetFirm_ID(mOS,mXMLHead.getElementAsString('order['+inttostr(i)+'].OwnOrgIdentNumber'));
      mOrderBO.SetFieldValueAsString('Firm_ID',mFirm_ID);
      mOrderBo.SetFieldValueAsString('ExternalNumber',mXMLHead.getElementAsString('order['+inttostr(i)+'].AbraName'));
     // if mXMLHead.getElementAsString('order['+inttostr(i)+'].PDP')='Ano' then
      mOrderBO.SetFieldValueAsBoolean('IsReverseChargeDeclared',True);
      morderbo.SetFieldValueAsDateTime('DocDate$Date',mXMLHead.getElementAsDateTime('order['+inttostr(i)+'].VAtDate'));
      mOrderBO.SetFieldValueAsString('Period_ID',GetPeriodID(mOS,mOrderBO.GetFieldValueAsDateTime('DocDate$DATE')));
      mRows:=mOrderBO.GetLoadedCollectionMonikerForFieldCode(mOrderBO.GetFieldCode('Rows'));
       if mXMLHead.getElementsCountInArray('order['+inttostr(i)+'].rows.row')>0 then begin
        for j:=0 to  mXMLHead.getElementsCountInArray('order['+inttostr(i)+'].rows.row')-1 do begin
          mOrderBO.SetFieldValueAsString('Description','Reklamace '+mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].BusOrderCode'));
          mOrderRowBO:=mRows.AddNewObject;
          mOrderRowBO.Prefill;
          mOrderRowBO.SetFieldValueAsInteger('RowType',2);
          mOrderRowBO.SetFieldValueAsString('Text',mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].BusOrderCode')+' '+mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].Name'));
          mOrderRowBo.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].Quantity')));
          mOrderRowBo.SetFieldValueAsString('QUnit',mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].QUnit'));
          if mOrderBO.GetFieldValueAsBoolean('IsReverseChargeDeclared') then mOrderRowBO.SetFieldValueAsInteger('VATMode',1);
          mOrderRowBO.SetFieldValueAsString('VatRate_ID',GetVatRate_ID(mOS,mXMLHead.getElementAsString('order['+inttostr(i)+'].VATRate')));
          if mOrderBO.GetFieldValueAsBoolean('IsReverseChargeDeclared') then mOrderRowBO.SetFieldValueAsString('DRCArticle_ID','1100000000');
          mOrderRowBo.SetFieldValueAsFloat('UnitPrice',0);
          mOrderRowBO.SetfieldvalueasFloat('TotalPrice',NxIBStrToFloat(mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].TotalPrice')));

          mOrderRowBO.SetFieldValueAsString('X_MOPRCode',mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].MOPRCode'));
          mOrderRowBO.SetFieldValueAsString('U_poznamka',mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].Text'));
          mOrderRowBo.SetFieldValueAsString('IncomeType_ID',GetIncomeType_ID(mOS,mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].IncomeCode')));
          mOrderRowBO.SetFieldValueAsString('Division_ID','2070000101');
          if (mOrderRowBO.GetFieldValueAsString('IncomeType_ID.Code')='602001') and (mXMLHead.getElementAsString('order['+inttostr(i)+'].Plan') in ['1','2']) then mOrderRowBO.SetFieldValueAsString('Division_ID','1000000101');
          if (mOrderRowBO.GetFieldValueAsString('IncomeType_ID.Code')='602001') and (mXMLHead.getElementAsString('order['+inttostr(i)+'].Plan') in ['3','4']) then mOrderRowBO.SetFieldValueAsString('Division_ID','1070000101');
          if (mOrderRowBO.GetFieldValueAsString('IncomeType_ID.Code')='602002') and (mXMLHead.getElementAsString('order['+inttostr(i)+'].Plan') in ['1','2']) then mOrderRowBO.SetFieldValueAsString('Division_ID','1010000101');
          if (mOrderRowBO.GetFieldValueAsString('IncomeType_ID.Code')='602002') and (mXMLHead.getElementAsString('order['+inttostr(i)+'].Plan') in ['3','4']) then mOrderRowBO.SetFieldValueAsString('Division_ID','2050000101');
          mOrderRowBO.SetFieldValueAsDateTime('DeliveryDate$Date',mOrderBO.GetFieldValueAsDateTime('DocDate$DATE'));

        end;
       end;
      mOrderBO.Save;
      mOrder_ID:=mOrderBO.OID;
      mOrderBO.free;
     end;
   finally
     //NxShowSimpleMessage(mOpenDlg.filename+#13#10+NxSearchReplace(mOpenDlg.FileName,'\\sql02\AbraGen\DataExchange\','\\sql02\AbraGen\DataExchange\Processed\',[srall]),nil);
     NxCopyFile(mOpenDlg.FileName,NxSearchReplace(mOpenDlg.FileName,'\\sql02\AbraGen\DataExchange\','\\sql02\AbraGen\DataExchange\Processed\',[srall]));
     DeleteFile(mOpenDlg.FileName);
     TDynSiteForm(mSite).RefreshData;
     TDynSiteForm(mSite).ActiveDataSet.SeekID(mOrder_ID);
   end;
 end;
end;

Procedure importSRPS(sender:TComponent);
var
 mSite:TSiteForm;
 mOpenDlg:TOpenDialog;
 mXMLHead:TNxScriptingXMLWrapper;
 i,j,k:integer;
 mOrderBO, mOrderRowBO, mStoreCardBO, mBusOrderBO, mUnitBO, mFirmBO, mFirmOfficeBO:TNxCustomBusinessObject;
 mRows, mUnits, mFirmOffices:TNxCustomBusinessMonikerCollection;
 mOS:TNxCustomObjectSpace;
 mFirm_ID, mStoreCard_ID, mBusOrder_ID, mOrder_ID, mStoreCardCategory_ID, mFirmOffice_ID:String;
begin
 mSite:=TComponent(sender).DynSite;
 mOS:=mSite.BaseObjectSpace;
 mOpenDlg := TOpenDialog.Create(Sender);
 mOpenDlg.Filter:='XML objednávky|*.xml';
 mOpenDlg.InitialDir:='\\sql02\AbraGen\DataExchange\REA\';
 //mOpenDlg.Options :=[fdoFileMustExist];
 if mOpenDlg.Execute then begin
   try
     mXMLHead := TNxScriptingXMLWrapper.Create;
     mXMLHead.loadFromFile(mOpenDlg.FileName);
     for i:=0 to mXMLHead.getElementsCountInArray('order')-1 do begin
      mFirmOffice_ID:='';
      mFirm_ID:='';
      mOrderBO:=mOS.CreateObject(Class_ReceivedOrder);
      mOrderBO.New;
      mOrderBO.Prefill;
      mOrderBO.SetFieldValueAsString('DocQueue_ID','3080000101');
      mOrderbo.SetFieldValueAsString('BankAccount_ID','1000000101');
      mOrderBO.SetFieldValueAsInteger('TotalRounding',257); //celkové zakrouhlení na celé
      mFirm_ID:=GetFirm2_ID(mOS,mXMLHead.getElementAsString('order['+inttostr(i)+'].VPOFirm_ID'));
      if NxIsEmptyOID(mFirm_ID) and not(NxIsBlank(mXMLHead.getElementAsString('order['+inttostr(i)+'].FirmOrgIdentNumber'))) then mFirm_ID:=GetFirm_ID(mOS,mXMLHead.getElementAsString('order['+inttostr(i)+'].FirmOrgIdentNumber'));
      if NxIsEmptyOID(mFirm_ID) and not(NxIsBlank(mXMLHead.getElementAsString('order['+inttostr(i)+'].FirmEmail'))) then mFirm_ID:=GetFirmEmail_ID(mOS,mXMLHead.getElementAsString('order['+inttostr(i)+'].FirmEmail'));
      if NxIsEmptyOID(mFirm_ID) then mFirm_ID:=scrFirmCustom_ID(mOS,'f.Name',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].FirmName')),'A.Street',mXMLHead.getElementAsString('order['+inttostr(i)+'].FirmStreet'), 'F.orgidentnumber', trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].FirmOrgIdentNumber')));
      if NxIsEmptyOID(mFirm_ID) then begin
        mFirmBO:=mOS.CreateObject(Class_Firm);
        mFirmBO.New;
        mFirmBO.Prefill;
        mFirmBO.SetFieldValueAsString('Name',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].FirmName')));
        mFirmBO.SetFieldValueAsString('OrgIdentNumber',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].FirmOrgIdentNumber')));
        mFirmBO.SetFieldValueAsString('VatIdentNumber',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].FirmVATIdentNumber')));
        mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.Street',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].FirmStreet')));
        mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.City',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].FirmCity')));
        mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.PostCode',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].FirmPostCode')));
        mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.Phonenumber1',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].FirmPhonenumber1')));
        mFirmBO.SetFieldValueAsString('ResidenceAddress_ID.Email',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].FirmEmail')));
        mFirmBO.SetFieldValueAsString('X_VPOFirm_ID',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].VPOFirm_ID')));
        if mXMLHead.getElementAsString('order['+inttostr(i)+'].FOSync')='Ne' then begin
          mFirmOffices:=mFirmBO.GetLoadedCollectionMonikerForFieldCode(mFirmBO.GetFieldCode('FirmOffices'));
          mFirmOfficeBO:=mFirmOffices.AddNewObject;
          mFirmOfficeBO.SetFieldValueAsString('Name',mXMLHead.getElementAsString('order['+inttostr(i)+'].FirmOfficeName'));
          mFirmOfficeBO.SetFieldValueAsBoolean('SynchronizeAddress', False);
          mFirmOfficeBO.SetFieldValueAsString('Address_ID.Street',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].FOStreet')));
          mFirmOfficeBO.SetFieldValueAsString('Address_ID.City',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].FOCity')));
          mFirmOfficeBO.SetFieldValueAsString('Address_ID.PostCode',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].FOPostCode')));
          mFirmOfficeBO.SetFieldValueAsString('Address_ID.PhoneNumber1',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].FOPhoneNumber1')));
          mFirmOfficeBO.SetFieldValueAsString('Address_ID.Email',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].FOEmail')));
          mFirmOfficeBO.SetFieldValueAsString('X_VPOFirmOffice_ID',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].VPOFirmOffice_ID')));
          mFirmOffice_ID:=mFirmOfficeBO.OID;
        end;
        mFirmBO.Save;
        mFirm_ID:=mFirmBO.OID;
        mFirmBO.free;
      end else begin
        mFirmBO:=mOS.CreateObject(Class_Firm);
        mFirmBO.load(mFirm_ID,nil);
        mFirmOffices:=mFirmBO.GetLoadedCollectionMonikerForFieldCode(mFirmBO.GetFieldCode('FirmOffices'));
        if mXMLHead.getElementAsString('order['+inttostr(i)+'].FOSync')='Ne' then begin
          for k:=0 to mFirmOffices.count-1 do begin
             if mFirmOffices.BusinessObject[k].GetFieldValueAsString('X_VPOFirmOffice_ID')=Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].VPOFirmOffice_ID')) then mFirmOffice_ID:=mFirmOffices.BusinessObject[k].OID;
          end;
          if NxIsEmptyOID(mFirmOffice_ID) then begin
            mFirmOfficeBO:=mFirmOffices.AddNewObject;
            mFirmOfficeBO.SetFieldValueAsString('Name',mXMLHead.getElementAsString('order['+inttostr(i)+'].FirmOfficeName'));
            mFirmOfficeBO.SetFieldValueAsBoolean('SynchronizeAddress', False);
            mFirmOfficeBO.SetFieldValueAsString('Address_ID.Street',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].FOStreet')));
            mFirmOfficeBO.SetFieldValueAsString('Address_ID.City',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].FOCity')));
            mFirmOfficeBO.SetFieldValueAsString('Address_ID.PostCode',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].FOPostCode')));
            mFirmOfficeBO.SetFieldValueAsString('Address_ID.PhoneNumber1',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].FOPhoneNumber1')));
            mFirmOfficeBO.SetFieldValueAsString('Address_ID.Email',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].FOEmail')));
            mFirmOfficeBO.SetFieldValueAsString('X_VPOFirmOffice_ID',Trim(mXMLHead.getElementAsString('order['+inttostr(i)+'].VPOFirmOffice_ID')));
            mFirmOffice_ID:=mFirmOfficeBO.OID;
            mFirmBO.save;
          end;
        end;
      end;
      mOrderBO.SetFieldValueAsString('Firm_ID',mFirm_ID);
      mOrderBO.SetFieldValueAsString('FirmOffice_ID',mFirmOffice_ID);

      mOrderBo.SetFieldValueAsString('ExternalNumber',mXMLHead.getElementAsString('order['+inttostr(i)+'].ExternalNumber'));

      morderbo.SetFieldValueAsDateTime('DocDate$Date',mXMLHead.getElementAsDateTime('order['+inttostr(i)+'].VAtDate'));
      mOrderBO.SetFieldValueAsString('Period_ID',GetPeriodID(mOS,mOrderBO.GetFieldValueAsDateTime('DocDate$DATE')));
      mRows:=mOrderBO.GetLoadedCollectionMonikerForFieldCode(mOrderBO.GetFieldCode('Rows'));
       if mXMLHead.getElementsCountInArray('order['+inttostr(i)+'].rows.row')>0 then begin
        for j:=0 to  mXMLHead.getElementsCountInArray('order['+inttostr(i)+'].rows.row')-1 do begin
          mOrderBO.SetFieldValueAsString('Description','Placený servis '+mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].BusOrderCode')+' '+mXMLHead.getElementAsString('order['+inttostr(i)+'].AbraName'));
          mOrderRowBO:=mRows.AddNewObject;
          mOrderRowBO.Prefill;
          if NxIBStrToFloat(mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].Quantity'))>0 then
          mOrderRowBO.SetFieldValueAsInteger('RowType',2) else mOrderRowBO.SetFieldValueAsInteger('RowType',0);
          mOrderRowBO.SetFieldValueAsString('Text',mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].BusOrderCode')+' '+mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].text'));
          if NxIBStrToFloat(mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].Quantity'))>0 then mOrderRowBo.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].Quantity')));
          if NxIBStrToFloat(mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].Quantity'))>0 then mOrderRowBo.SetFieldValueAsString('QUnit',mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].QUnit'));
          if mOrderBO.GetFieldValueAsBoolean('IsReverseChargeDeclared') then mOrderRowBO.SetFieldValueAsInteger('VATMode',1);
          mOrderRowBO.SetFieldValueAsString('VatRate_ID',GetVatRate_ID(mOS,mXMLHead.getElementAsString('order['+inttostr(i)+'].VATRate')));
          if mOrderBO.GetFieldValueAsBoolean('IsReverseChargeDeclared') then mOrderRowBO.SetFieldValueAsString('DRCArticle_ID','1100000000');
          mOrderRowBo.SetFieldValueAsFloat('UnitPrice',0);
          mOrderRowBO.SetfieldvalueasFloat('TotalPrice',NxIBStrToFloat(mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].TotalPrice')));
          mOrderRowBO.SetFieldValueAsString('Division_ID','1000000101');
          mOrderRowBO.SetFieldValueAsString('X_MOPRCode',mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].MOPRCode'));
          mOrderRowBO.SetFieldValueAsString('U_poznamka',mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].Note'));
          {mOrderRowBo.SetFieldValueAsString('IncomeType_ID',GetIncomeType_ID(mOS,mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].IncomeCode')));
          if (mOrderRowBO.GetFieldValueAsString('IncomeType_ID.Code')='602001') and (mXMLHead.getElementAsString('order['+inttostr(i)+'].Plan') in ['1','2']) then mOrderRowBO.SetFieldValueAsString('Division_ID','1000000101');
          if (mOrderRowBO.GetFieldValueAsString('IncomeType_ID.Code')='602001') and (mXMLHead.getElementAsString('order['+inttostr(i)+'].Plan') in ['3','4']) then mOrderRowBO.SetFieldValueAsString('Division_ID','1040000101');
          if (mOrderRowBO.GetFieldValueAsString('IncomeType_ID.Code')='602002') and (mXMLHead.getElementAsString('order['+inttostr(i)+'].Plan') in ['1','2']) then mOrderRowBO.SetFieldValueAsString('Division_ID','1010000101');
          if (mOrderRowBO.GetFieldValueAsString('IncomeType_ID.Code')='602002') and (mXMLHead.getElementAsString('order['+inttostr(i)+'].Plan') in ['3','4']) then mOrderRowBO.SetFieldValueAsString('Division_ID','2050000101');}
          mOrderRowBO.SetFieldValueAsString('IncomeType_ID','1040000101');
          mOrderRowBO.SetFieldValueAsDateTime('DeliveryDate$Date',mOrderBO.GetFieldValueAsDateTime('DocDate$DATE'));
        end;
       end;
      mOrderBO.Save;
      mOrder_ID:=mOrderBO.OID;
      mOrderBO.free;
     end;
   finally
     //NxShowSimpleMessage(mOpenDlg.filename+#13#10+NxSearchReplace(mOpenDlg.FileName,'\\sql02\AbraGen\DataExchange\','\\sql02\AbraGen\DataExchange\Processed\',[srall]),nil);
     NxCopyFile(mOpenDlg.FileName,NxSearchReplace(mOpenDlg.FileName,'\\sql02\AbraGen\DataExchange\','\\sql02\AbraGen\DataExchange\Processed\',[srall]));
     DeleteFile(mOpenDlg.FileName);
     TDynSiteForm(mSite).RefreshData;
     TDynSiteForm(mSite).ActiveDataSet.SeekID(mOrder_ID);
   end;
 end;
end;

begin
end.