uses 'eu.cyprian.japl.imp_zam.ParseData', 'eu.cyprian.japl.imp_zam.Progress';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import zaměstnanců';
  mAction.Items.Add('Nový import');
  //mAction.Items.Add('Revize');
  mAction.Hint := 'Provede import z csv';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @ImportData;

end;

procedure ImportData(sender:Tcomponent; index:integer);
var
 mSite:TsiteForm;
 mOS:TNxCustomObjectSpace;
 mSMBO, mSMMasterBO, mbankBO, mUnitBO:TNxCustomBusinessObject;
 mRows,mRows2:TNxCustomBusinessMonikerCollection;
 mRow, mRow2:TNxCustomBusinessObject;
 mList:TStringList;
 mopenDLG:TOpenDialog;
 mParams, mParRow : TNxParameters;
 i, j, k:integer;
 mMaster_ID:String;
 mNew:Boolean;
 mGRows : TMultiGrid;
 {'puv_cislo','nove_produktu','vyrobce','sortimen','nazev','popis','mj','dph','obj_cis'}
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:=msite.BaseObjectSpace;
  if index=0 then begin
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      try
        mList := TStringList.Create;
        mList.LoadFromFile(mOpenDlg.FileName);
        mParams := ParseData(mlist);
        j:=TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count;
        try
           ProgressInit(mSite, 'Import zaměstnanců...', j);
           for i := 1 to j - 1 do begin
           mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));

           mSMBO:=mos.CreateObject(Class_Employee);
           mSMBO.New;
           mSMBO.Prefill;
           mSMBO.SetFieldValueAsString('BirthPlace',mParRow.ParamByName('zam_mnarozeni').AsString);
           mSMBO.SetFieldValueAsString('Person_ID.firstname',mParRow.ParamByName('zam_jmeno').AsString);
           mSMBO.SetFieldValueAsString('Person_ID.lastname',mParRow.ParamByName('zam_prijmeni').AsString);
           mSMBO.SetFieldValueAsString('Person_ID.BirthNumber',mParRow.ParamByName('zam_rcislo').AsString);
           mSMBO.SetFieldValueAsString('Person_ID.Note',mParRow.ParamByName('zam_pozn').AsString);


           mSMBO.SetFieldValueAsString('DateOfBirth$DATE',mParRow.ParamByName('nar').AsString);



           if mParRow.ParamByName('zam_pohlavi').AsString = 'M' then
            mSMBO.SetFieldValueAsInteger('Sex',0);

           if mParRow.ParamByName('zam_pohlavi').AsString = 'Z' then
            mSMBO.SetFieldValueAsInteger('Sex',1);


           if not(NxIsBlank(mParRow.ParamByName('zam_titul').AsString)) then begin
           //showmessage(mParRow.ParamByName('zam_titul').AsString);
           mSMBO.SetFieldValueAsString('Person_ID.title',mParRow.ParamByName('zam_titul').AsString);
           end;

           mSMBO.SetFieldValueAsString('Person_ID.Grade',mParRow.ParamByName('nazev_pr_pozice').AsString);
           mSMBO.SetFieldValueAsBoolean('Person_ID.isEmployee',true);

           mSMBO.SetFieldValueAsString('TemporaryAddress_ID.city',mParRow.ParamByName('pbydliste_mesto').AsString);
           mSMBO.SetFieldValueAsString('TemporaryAddress_ID.countrycode',mParRow.ParamByName('pbydliste_stat').AsString);
           if mParRow.ParamByName('pbydliste_stat').AsString = 'CZ' then
            mSMBO.SetFieldValueAsString('TemporaryAddress_ID.country','Česká republika');

           if  not(nxisblank(mParRow.ParamByName('pbydliste_cpopis').AsString)) and not(nxisblank(mParRow.ParamByName('pbydliste_corient').AsString)) then
           mSMBO.SetFieldValueAsString('TemporaryAddress_ID.Street',mParRow.ParamByName('pbydliste_ulice').AsString + ' ' + mParRow.ParamByName('pbydliste_cpopis').AsString + '/' + mParRow.ParamByName('pbydliste_corient').AsString );

           if  not(nxisblank(mParRow.ParamByName('pbydliste_corient').AsString)) and nxisblank(mParRow.ParamByName('pbydliste_cpopis').AsString) then
           mSMBO.SetFieldValueAsString('TemporaryAddress_ID.Street',mParRow.ParamByName('pbydliste_ulice').AsString + ' ' + mParRow.ParamByName('pbydliste_corient').AsString );

           if  not(nxisblank(mParRow.ParamByName('pbydliste_cpopis').AsString)) and nxisblank(mParRow.ParamByName('pbydliste_corient').AsString) then
           mSMBO.SetFieldValueAsString('TemporaryAddress_ID.Street',mParRow.ParamByName('pbydliste_ulice').AsString + ' ' +  mParRow.ParamByName('pbydliste_cpopis').AsString );
           mSMBO.SetFieldValueAsString('TemporaryAddress_ID.Postcode',mParRow.ParamByName('pbydliste_psc').AsString);


           if not(nxisblank(mParRow.ParamByName('pbydliste_pred').AsString)) then
            mSMBO.SetFieldValueAsString('TemporaryAddress_ID.PhoneNumber1',mParRow.ParamByName('pbydliste_pred').AsString + ' ' +mParRow.ParamByName('pbydliste_tel').AsString)
           else
            mSMBO.SetFieldValueAsString('TemporaryAddress_ID.PhoneNumber1',mParRow.ParamByName('pbydliste_tel').AsString);

           mSMBO.SetFieldValueAsString('Person_ID.Address_ID.city',mParRow.ParamByName('tbydliste_mesto').AsString);
           mSMBO.SetFieldValueAsString('Person_ID.Address_ID.countrycode',mParRow.ParamByName('tbydliste_stat').AsString);
           if mParRow.ParamByName('tbydliste_stat').AsString = 'CZ' then
            mSMBO.SetFieldValueAsString('Person_ID.Address_ID.country','Česká republika');

           if  not(nxisblank(mParRow.ParamByName('tbydliste_cpopis').AsString)) and not(nxisblank(mParRow.ParamByName('tbydliste_corient').AsString)) then
            mSMBO.SetFieldValueAsString('Person_ID.Address_ID.Street',mParRow.ParamByName('tbydliste_ulice').AsString + ' ' + mParRow.ParamByName('tbydliste_cpopis').AsString + '/' + mParRow.ParamByName('tbydliste_corient').AsString );

           if not(nxisblank(mParRow.ParamByName('tbydliste_corient').AsString)) and nxisblank(mParRow.ParamByName('tbydliste_cpopis').AsString) then
            mSMBO.SetFieldValueAsString('Person_ID.Address_ID.Street',mParRow.ParamByName('tbydliste_ulice').AsString + ' ' + mParRow.ParamByName('tbydliste_corient').AsString );

            if not(nxisblank(mParRow.ParamByName('tbydliste_cpopis').AsString)) and nxisblank(mParRow.ParamByName('tbydliste_corient').AsString) then
            mSMBO.SetFieldValueAsString('Person_ID.Address_ID.Street',mParRow.ParamByName('tbydliste_ulice').AsString + ' ' + mParRow.ParamByName('tbydliste_cpopis').AsString );

           mSMBO.SetFieldValueAsString('Person_ID.Address_ID.Postcode',mParRow.ParamByName('tbydliste_psc').AsString);

           if not(nxisblank(mParRow.ParamByName('tbydliste_pred').AsString)) then
            mSMBO.SetFieldValueAsString('Person_ID.Address_ID.PhoneNumber1',mParRow.ParamByName('tbydliste_pred').AsString + ' ' +mParRow.ParamByName('tbydliste_tel').AsString)
           else
            mSMBO.SetFieldValueAsString('Person_ID.Address_ID.PhoneNumber1',mParRow.ParamByName('tbydliste_tel').AsString);
           mSMBO.SetFieldValueAsString('Person_ID.Address_ID.Email',mParRow.ParamByName('tbydliste_email').AsString);

           mSMBO.SetFieldValueAsString('FormerLastname',mParRow.ParamByName('zam_rprij').AsString);

           if (mParRow.ParamByName('zam_rstav').AsString ='svobodný') or (mParRow.ParamByName('zam_rstav').AsString ='svobodná') then
            mSMBO.SetFieldValueAsInteger('MaritalStatus',1);

           if (mParRow.ParamByName('zam_rstav').AsString ='ženatý') or (mParRow.ParamByName('zam_rstav').AsString ='vdaná')  then
           mSMBO.SetFieldValueAsInteger('MaritalStatus',2);

           if (mParRow.ParamByName('zam_rstav').AsString ='rozvedený') or (mParRow.ParamByName('zam_rstav').AsString ='rozvedená')  then
           mSMBO.SetFieldValueAsInteger('MaritalStatus',3);

           mSMBO.SetFieldValueAsString('Nationality_ID',GetNation_ID(mos,mParRow.ParamByName('zam_obcanstvi').AsString));
           //mSMBO.SetFieldValueAsString('EducationGrade_ID',GetEducation_ID(mos,mParRow.ParamByName('zam_vzdelani').AsString));
           mSMBO.SetFieldValueAsString('InsuranceComp_ID',GetInsuranceComp_ID(mos,mParRow.ParamByName('zam_zd_pojistovna').AsString));


           mSMBO.SetFieldValueAsString('CountedDays',mParRow.ParamByName('zam_zap_den').AsString);
           mSMBO.SetFieldValueAsString('CountedYears',mParRow.ParamByName('zam_zap_rok').AsString);
           mSMBO.SetFieldValueAsString('FirstAccessToCompany',mParRow.ParamByName('zam_nastup').AsString);

           if mParRow.ParamByName('zam_podep_prohl').AsString = 'PRAVDA' then
            mSMBO.SetFieldValueAsBoolean('TaxDeclaration',true);

           if not(nxisblank(mParRow.ParamByName('zam_bucet').AsString)) then begin
            mSMBO.SetFieldValueAsBoolean('ToAccount',true);
            mSMBO.SetFieldValueAsString('BankAccount',mParRow.ParamByName('zam_bucet').AsString);
            mSMBO.SetFieldValueAsString('VarSymbol',mParRow.ParamByName('zam_vs').AsString);
            if not(NxIsBlank(mParRow.ParamByName('zam_ks').AsString)) then
             mSMBO.SetFieldValueAsString('ConstSymbol_ID',GetSymbol_ID(mos,mParRow.ParamByName('zam_ks').AsString));
           End else
           begin
            mSMBO.SetFieldValueAsString('BankAccount',mParRow.ParamByName('zam_bucet').AsString);
            mSMBO.SetFieldValueAsString('VarSymbol',mParRow.ParamByName('zam_vs').AsString);
            if not(NxIsBlank(mParRow.ParamByName('zam_ks').AsString)) then
             mSMBO.SetFieldValueAsString('ConstSymbol_ID',GetSymbol_ID(mos,mParRow.ParamByName('zam_ks').AsString));
           end;

           mRows:= mSMBO.GetLoadedCollectionMonikerForFieldCode(mSMBO.GetFieldCode('CountOffDefinitions'));

           if mParRow.ParamByName('zam_poplatnik').AsString ='PRAVDA' then begin
              mRow:=mRows.AddNewObject;
              mrow.SetFieldValueAsString('countofftype_id','K000000000');
              mrow.SetFieldValueAsString('ValidFrom_ID','1300000101');
           end;

           if mParRow.ParamByName('zam_ztp').AsString ='PRAVDA' then begin
              mRow:=mRows.AddNewObject;
              mrow.SetFieldValueAsString('countofftype_id','P000000000');
              mrow.SetFieldValueAsString('ValidFrom_ID','1300000101');
           end;

           if mParRow.ParamByName('zam_invalida12').AsString ='PRAVDA' then begin
              mRow:=mRows.AddNewObject;
              mrow.SetFieldValueAsString('countofftype_id','N000000000');
              mrow.SetFieldValueAsString('ValidFrom_ID','1300000101');
           end;

           mRows2:= mSMBO.GetLoadedCollectionMonikerForFieldCode(mSMBO.GetFieldCode('FamilyMembers'));

           if not(NxIsBlank(mParRow.ParamByName('dite_jmeno').AsString))  then begin
              mRow2:=mRows2.AddNewObject;
              mrow2.SetFieldValueAsInteger('FamilyRelationType',0);
              mrow2.SetFieldValueAsString('firstname',mParRow.ParamByName('dite_jmeno').AsString);
              mrow2.SetFieldValueAsString('lastname',mParRow.ParamByName('dite_prijmeni').AsString);
              mrow2.SetFieldValueAsString('BirthNumber',mParRow.ParamByName('dite_rcislo').AsString);
              mrow2.SetFieldValueAsString('DateOfBirth$DATE',mParRow.ParamByName('dite_dat_nar').AsString);
              mrow2.SetFieldValueAsString('countofftype_id','G000000000');
              mrow2.SetFieldValueAsString('ValidFrom_ID','1300000101');
           end;

            if not(NxIsBlank(mParRow.ParamByName('dite2_jmeno').AsString))  then begin
              mRow2:=mRows2.AddNewObject;
              mrow2.SetFieldValueAsInteger('FamilyRelationType',0);
              mrow2.SetFieldValueAsString('firstname',mParRow.ParamByName('dite2_jmeno').AsString);
              mrow2.SetFieldValueAsString('lastname',mParRow.ParamByName('dite2_prijmeni').AsString);
              mrow2.SetFieldValueAsString('BirthNumber',mParRow.ParamByName('dite2_rcislo').AsString);
              mrow2.SetFieldValueAsString('DateOfBirth$DATE',mParRow.ParamByName('dite2_dat_nar').AsString);
              mrow2.SetFieldValueAsString('countofftype_id','X000000000');
              mrow2.SetFieldValueAsString('ValidFrom_ID','1300000101');
           end;

           if not(NxIsBlank(mParRow.ParamByName('dite3_jmeno').AsString))  then begin
              mRow2:=mRows2.AddNewObject;
              mrow2.SetFieldValueAsInteger('FamilyRelationType',0);
              mrow2.SetFieldValueAsString('firstname',mParRow.ParamByName('dite3_jmeno').AsString);
              mrow2.SetFieldValueAsString('lastname',mParRow.ParamByName('dite3_prijmeni').AsString);
              mrow2.SetFieldValueAsString('BirthNumber',mParRow.ParamByName('dite3_rcislo').AsString);
              mrow2.SetFieldValueAsString('DateOfBirth$DATE',mParRow.ParamByName('dite3_dat_nar').AsString);
              mrow2.SetFieldValueAsString('countofftype_id','Y000000000');
              mrow2.SetFieldValueAsString('ValidFrom_ID','1300000101');
           end;
           mSMBO.save;

           if not(nxisblank(mParRow.ParamByName('zam_duch_sporeni').AsString)) then begin
             check_CalcRetSaving(mos,mSMBO.OID,'1000041','A','CPP5AZU1CVF13JXS00KEZYD5AW');
           end;


           mSMBO.free;
           ProgressSetPos(i+1);
           end;



        finally
          ProgressDispose();

        end;
      finally
      end;
    end;
  finally
  end;
  end;

end;
begin
end.