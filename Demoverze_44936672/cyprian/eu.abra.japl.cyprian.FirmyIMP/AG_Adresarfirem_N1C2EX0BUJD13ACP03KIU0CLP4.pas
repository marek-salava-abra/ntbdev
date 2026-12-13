uses 'eu.abra.japl.cyprian.FirmyIMP.Progress', 'eu.abra.japl.cyprian.FirmyIMP.ParseData';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import FiremII';
  mAction.Items.Add('Nový import');
  //mAction.Items.Add('Revize');
  mAction.Hint := 'Provede import z csv';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @ImportData;

end;

function addleadingzeros(OS_number : string) : string;
Var
mLen: Byte;
i: Byte;
begin
Result:=OS_number;
mLen := 8 - Length(OS_number);
for i:=1 to mLen do
  Result:= '0' + Result;

end;

procedure ImportData(sender:Tcomponent; index:integer);
var
 mSite:TsiteForm;
 mOS:TNxCustomObjectSpace;
 mBOFirm, mBoPr,mBOFirm1:TNxCustomBusinessObject;
 mList, mErrors:TStringList;
 mopenDLG:TOpenDialog;
 mParams, mParRow : TNxParameters;
 i, j, k:integer;
 mNew:Boolean;
 mGRows : TMultiGrid;
 mRows, mRows2:TNxCustomBusinessMonikerCollection;
 mRow, mRow2:TNxCustomBusinessObject;
 mName:string;
 isLe, isNp:Boolean;
 mFirm_ID,mCurr_ID:string;
 mIco,mFirm_Name:string;
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:=msite.BaseObjectSpace;
 isLe:=false;
 isNp:=false;
  if index=0 then begin
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      try
        mList := TStringList.Create;
        mErrors:= TstringList.create;
        mList.LoadFromFile(mOpenDlg.FileName);
        mParams := ParseData(mlist);
        j:=TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Count;
        try
           ProgressInit(mSite, 'Import Firem...', j);
           for i := 1 to j - 1 do begin
              mParRow := TNxParameters(TNxParameters(mParams.GetOrCreateParam(dtList, 'rows', pkInput)).Params(i));

              Case mParRow.ParamByName('sidlo_typ').AsString of
                 'F' : isNp:=true;
                 'P' : isLe:=true;
              end;

              if mParRow.ParamByName('sidlo_mena').AsString = 'Kč' then
                 mCurr_ID:=GetCurr_ID(mos,'CZK')
              else
                 mCurr_ID:=GetCurr_ID(mos,mParRow.ParamByName('sidlo_mena').AsString);
              if not(NxIsBlank(mParRow.ParamByName('sidlo_ico').AsString)) then begin
                if (mParRow.ParamByName('sidlo_stat').AsString = 'CZ') then
                  mFirm_ID:=GetFirm_ID(mos,addleadingzeros(mParRow.ParamByName('sidlo_ico').AsString))
                else
                  mFirm_ID:=GetFirm_ID(mos,mParRow.ParamByName('sidlo_ico').AsString);
              end else begin
                  mFirm_ID:='0000000000';
              end;

              mFirm_Name:=GetFirm_name(mos,trim(mParRow.ParamByName('sidlo_nazjm').AsString));
              if mParRow.ParamByName('sidlo_stat').AsString = 'CZ' then begin
                 mIco:=addleadingzeros(mParRow.ParamByName('sidlo_ico').AsString);
              end;


              if NxIsEmptyOID(mFirm_ID) then begin

              if not(ReplaceText(mFirm_Name,'"','')=mParRow.ParamByName('sidlo_nazjm').AsString) then begin
                mBOFirm:=mos.CreateObject(Class_Firm);
                mBOFirm.new;
                mBOFirm.Prefill;

                if isLe=true then begin
                   mBoFirm.SetFieldValueAsString('name',mParRow.ParamByName('sidlo_nazjm').AsString);
                end;

                if isNp=true then begin

                   if not(NxIsBlank(mParRow.ParamByName('os_prijmeni').AsString)) then begin
                     if not(NxIsBlank(mParRow.ParamByName('os_titul').AsString)) then
                       mBoFirm.SetFieldValueAsString('name',mParRow.ParamByName('os_titul').AsString + '. ' + mParRow.ParamByName('os_jmeno').AsString + ' ' + mParRow.ParamByName('os_prijmeni').AsString)
                     else
                       mBoFirm.SetFieldValueAsString('name',mParRow.ParamByName('os_jmeno').AsString + ' ' + mParRow.ParamByName('os_prijmeni').AsString);
                   end
                   else begin
                     mBoFirm.SetFieldValueAsString('name',mParRow.ParamByName('sidlo_nazjm').AsString);
                   end;
                end;

                mBoFirm.SetFieldValueAsString('VATIdentNumber',mParRow.ParamByName('sidlo_dic').AsString);
                if not(NxIsBlank(mParRow.ParamByName('sidlo_ico').AsString)) and (mParRow.ParamByName('sidlo_stat').AsString = 'CZ') then
                  mBoFirm.SetFieldValueAsString('OrgIdentNumber',mIco)
                else
                  mBoFirm.SetFieldValueAsString('OrgIdentNumber',mParRow.ParamByName('sidlo_ico').AsString);
                if not(NxIsBlank(mParRow.ParamByName('sidlo_cpopis').AsString)) and not(NxIsBlank(mParRow.ParamByName('sidlo_sidlo_corient').AsString)) then
                  mBoFIrm.SetFieldValueAsString('ResidenceAddress_ID.street',mParRow.ParamByName('sidlo_ulice').AsString+' '+mParRow.ParamByName('sidlo_cpopis').AsString+'/'+mParRow.ParamByName('sidlo_corient').AsString);
                if not(NxIsBlank(mParRow.ParamByName('sidlo_cpopis').AsString)) then
                  mBoFIrm.SetFieldValueAsString('ResidenceAddress_ID.street',mParRow.ParamByName('sidlo_ulice').AsString+' '  +mParRow.ParamByName('sidlo_cpopis').AsString);
                if not(NxIsBlank(mParRow.ParamByName('sidlo_corient').AsString)) then
                  mBoFIrm.SetFieldValueAsString('ResidenceAddress_ID.street',mParRow.ParamByName('sidlo_ulice').AsString+' '  +mParRow.ParamByName('sidlo_corient').AsString);
                mBoFIrm.SetFieldValueAsString('ResidenceAddress_ID.City',mParRow.ParamByName('sidlo_mesto').AsString);
                mBoFIrm.SetFieldValueAsString('ResidenceAddress_ID.PostCode',mParRow.ParamByName('sidlo_psc').AsString);
                mBoFIrm.SetFieldValueAsString('ResidenceAddress_ID.CountryCode',mParRow.ParamByName('sidlo_stat').AsString);
                mBoFIrm.SetFieldValueAsString('ResidenceAddress_ID.PhoneNumber1',mParRow.ParamByName('sidlo_mob_pred').AsString+' '+mParRow.ParamByName('sidlo_Mobil').AsString);
                mBoFIrm.SetFieldValueAsString('ResidenceAddress_ID.PhoneNumber2',mParRow.ParamByName('sidlo_tel_pred').AsString+' '+mParRow.ParamByName('sidlo_tel').AsString);
                mBoFIrm.SetFieldValueAsString('ResidenceAddress_ID.FaxNumber',mParRow.ParamByName('sidlo_fax_pred').AsString+' '+mParRow.ParamByName('sidlo_fax').AsString);
                mBoFIrm.SetFieldValueAsString('ResidenceAddress_ID.EMail',mParRow.ParamByName('sidlo_email').AsString);
                mBoFIrm.SetFieldValueAsString('ElectronicAddress_ID.Databox',mParRow.ParamByName('sidlo_dat_sch').AsString);
                mBOFirm.SetFieldValueAsString('X_DUEL_ID',mParRow.ParamByName('sidlo_id').AsString);

                mBoFIrm.SetFieldValueAsFloat('Credit',mParRow.ParamByName('sidlo_kredit').AsFloat);
                mBoFIrm.SetFieldValueAsString('DueTerm',mParRow.ParamByName('sidlo_spl').AsString);
                mBoFIrm.SetFieldValueAsString('WWWAddress',mParRow.ParamByName('sidlo_wwww').AsString);
                if not(NxIsEmptyOID(mCurr_ID)) then begin
                  mBoFIrm.SetFieldValueAsString('Currency_ID',mCurr_ID);
                end;
                  mBoFIrm.SetFieldValueAsString('Comment',mParRow.ParamByName('sidlo_popis').AsString +#13#10+ mParRow.ParamByName('sidlo_popisII').AsString);


                if (isLe=true) and not(NxIsBlank(mParRow.ParamByName('os_prijmeni').AsString)) then begin

                   mBoPr:=mos.CreateObject(Class_Person);
                   mBoPr.new;
                   mBoPr.Prefill;
                   mBoPr.SetFieldValueAsString('FirstName',mParRow.ParamByName('os_jmeno').AsString);
                   mBoPr.SetFieldValueAsString('LastName',mParRow.ParamByName('os_prijmeni').AsString);
                   mBoPr.SetFieldValueAsString('Title',mParRow.ParamByName('os_titul').AsString);
                   mBoPr.save;
                   mRows:=mBOFirm.GetCollectionMonikerForFieldCode(mBOFirm.GetFieldCode('FirmPersons'));
                   mRow:=mRows.AddNewObject;
                   mRow.SetFieldValueAsString('Person_ID',mBoPr.OID);

                   Mbopr.free;
                end;


                if not(NxIsBlank(mParRow.ParamByName('pr_mesto').AsString)) then begin
                   mRows2:=mBOFirm.GetCollectionMonikerForFieldCode(mBOFirm.GetFieldCode('FirmOffices'));
                   mRow2:=mRows2.AddNewObject;
                   mRow2.SetFieldValueAsString('Name','Dodací adresa - '+mParRow.ParamByName('pr_popis').AsString);
                   mRow2.SetFieldValueAsString('ElectronicAddress_ID.Email',mParRow.ParamByName('pr_email').AsString);
                   mRow2.SetFieldValueAsString('Address_ID.city',mParRow.ParamByName('pr_mesto').AsString);
                   mRow2.SetFieldValueAsString('Address_ID.Postcode',mParRow.ParamByName('pr_psc').AsString);
                   mRow2.SetFieldValueAsString('Address_ID.Country',mParRow.ParamByName('pr_stat').AsString);
                   mRow2.SetFieldValueAsString('Address_ID.PhoneNumber1',mParRow.ParamByName('pr_mob_cislo').AsString);
                   mRow2.SetFieldValueAsString('Address_ID.PhoneNumber2',mParRow.ParamByName('pr_tel').AsString);

                   if not(NxIsBlank(mParRow.ParamByName('pr_cpopis').AsString)) and not(NxIsBlank(mParRow.ParamByName('pr_corient').AsString)) then
                     mRow2.SetFieldValueAsString('Address_ID.street',mParRow.ParamByName('pr_adresa').AsString+' '+mParRow.ParamByName('pr_cpopis').AsString+'/'+mParRow.ParamByName('pr_corient').AsString);
                   if not(NxIsBlank(mParRow.ParamByName('sidlo_cpopis').AsString)) then
                     mRow2.SetFieldValueAsString('Address_ID.street',mParRow.ParamByName('pr_adresa').AsString+' '  +mParRow.ParamByName('pr_cpopis').AsString);
                   if not(NxIsBlank(mParRow.ParamByName('sidlo_corient').AsString)) then
                     mRow2.SetFieldValueAsString('Address_ID.street',mParRow.ParamByName('pr_adresa').AsString+' '  +mParRow.ParamByName('pr_corient').AsString);
                end;
                mBoFirm.Save;
                mBOFirm.free;


                end;
              end;
               if not(NxIsEmptyOID(mFirm_ID)) then begin
                 mBOFirm1:=mos.CreateObject(Class_Firm);
                 mBOFirm1.load(mFirm_ID,nil);
                 mBOFirm1.SetFieldValueAsString('X_DUEL_ID',mParRow.ParamByName('sidlo_id').AsString);
                 mBoFIrm1.save;
                 mBoFIrm1.free;
                 mErrors.Add('ř. ' + IntToStr(i)+' - Firma nebyla přidána, je aktualizována pole Duel ID '+mParRow.ParamByName('sidlo_nazjm').AsString+#13#10+ExceptionMessage);
               end;

               if (ReplaceText(mFirm_Name,'"','')=mParRow.ParamByName('sidlo_nazjm').AsString) and NxIsEmptyOID(mFirm_ID) then begin
                  mErrors.Add('ř. ' + IntToStr(i)+' - Firma nebyla přidána, je nutné aktualizovat pole Duel ID '+mParRow.ParamByName('sidlo_nazjm').AsString+#13#10+ExceptionMessage);
               end;

               isLe:=false;
               isNp:=false;
              ProgressSetPos(i+1);
           end;

           if (mErrors.Count > 0) then begin
                 NxMessageBox('Upozornění', 'Import Firem byl dokončen.'+#13#10+'Během importu bylo aktualizováno několik firem', mdWarning, mdbOk, 0, 0, false, nil);
                 NxShowEditorSite(mSite.SiteContext, mErrors.Text, True);
                 end else begin
                 NxMessageBox('Informace', 'Import byl dokončen bez chyb.', mdInformation, mdbOk, 0, 0, false, nil);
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