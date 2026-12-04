uses '.progress';



procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
  i : integer;
begin


  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Nahrej zásilkovnu';
  mAction.ShortCut := TextToShortCut('Ctrl+Q'); //16450;
  mAction.Hint := 'Nahraje zásilkovnu z CSV';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportData;
end;

Procedure ImportData(Sender:TComponent);
var
 mSite:TsiteForm;
 mList:TStringList;
 mOpenDlg:TOpenDialog;
 mOS:TNxCustomObjectSpace;
 mParams, mParRow : TNxParameters;
 i, j, k:integer;
 mCR,mII, mInvoice:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mCRRow:TNxCustomBusinessObject;
 mGRows : TMultiGrid;
 mInvoice_ID:String;
 mAmount:extended;
 mVas_eshop: string;
 mDatum_vlozeni,mDatum_podani: string;
 mVyzvednuti_ci_vraceni: string;
 mVase_obj_c: string;
 mJmeno: string;
 mPrijmeni: string;
 mCarovy_kod: string;
 mMena, mTempStr: string;
 mUctovane_sluzby: string;
 mDPH: string;
 mSluzby_s_DPH: string;
 mVybrana_dobirka: Extended;
 mNahrada_skody: string;
 mPoznamka: string;
 mSS: string;
 mMena_uctovanych_sluzeb: string;
 mTrasovaci_cislo_ext_dopravce: string;
begin
 mSite:=TComponent(sender).DynSite;
 mOS:=msite.BaseObjectSpace;
 mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      try
        mList := TStringList.Create;
        mList.LoadFromFile(mOpenDlg.FileName);
        j:=mList.Count;
        ProgressInit(mSite, 'Import dobírek...', j);
         for i:=1 to j-1 do begin
           mTempStr:=mList.Strings[i];
           mVas_eshop:=NxTrapStrTrim(mTempStr,';');      //1
           mDatum_vlozeni:=NxTrapStrTrim(mTempStr,';');  //2
           mDatum_podani:=NxTrapStrTrim(mTempStr,';');  //2
           mVyzvednuti_ci_vraceni:=NxTrapStrTrim(mTempStr,';'); //3
           mVase_obj_c:=NxTrim(NxTrapStrTrim(mTempStr,';'),'"'); //4
           mJmeno:=NxTrapStrTrim(mTempStr,';');
           mPrijmeni:=NxTrapStrTrim(mTempStr,';');
           mCarovy_kod:=NxTrapStrTrim(mTempStr,';');
           mUctovane_sluzby:=NxTrapStrTrim(mTempStr,';');
           mDPH:=NxTrapStrTrim(mTempStr,';');
           mSluzby_s_DPH:=NxTrapStrTrim(mTempStr,';');
           mMena:=NxTrapStrTrim(mTempStr,';');
           mVybrana_dobirka:=NxIbStrToFloat(NxTrim(NxTrapStrTrim(mTempStr,';'),'"'));
           mNahrada_skody:=NxTrapStrTrim(mTempStr,';');
           mPoznamka:=NxTrapStrTrim(mTempStr,';');
           mSS:=NxTrapStrTrim(mTempStr,';');
           mMena_uctovanych_sluzeb:=NxTrapStrTrim(mTempStr,';');
           mTrasovaci_cislo_ext_dopravce:=NxTrapStrTrim(mTempStr,';');
           if mVybrana_dobirka>0 then begin
            mInvoice_ID:=GetInvoice_ID(mOS,mVase_obj_c);
            if not(NxIsEmptyOID(mInvoice_ID)) then begin
            mII:= mOS.CreateObject(Class_IssuedInvoice);
            mII.Load(mInvoice_ID,nil);
            mAmount:=mii.GetFieldValueAsFloat('NotPaidAmount');
            //if true then begin
            if not(mAmount=0) then begin
            mCR:=mOS.CreateObject(Class_OtherIncome);
            mCr.New;
            mCr.Prefill;
            mCr.SetFieldValueAsBoolean('VATDocument',false);
            mCR.SetFieldValueAsString('Firm_ID',mII.GetFieldValueAsString('Firm_ID'));
            mCR.SetFieldValueAsString('Description', 'Zaplacení '+mII.DisplayName);
            mCR.SetFieldValueAsString('PDocumentType','03');
            mCR.SetFieldValueAsString('PDocument_ID',mII.OID);
            mCR.SetFieldValueAsDateTime('DocDate$DATE', iiCompileDate(mVyzvednuti_ci_vraceni));
            mRows:=mCR.GetCollectionMonikerForFieldCode(mCR.GetFieldCode('Rows'));
             mCRRow:=mRows.AddNewObject;
             mCRRow.SetFieldValueAsString('Text','Zaplacení '+mII.DisplayName);
             mCRRow.SetFieldValueAsFloat('TAmount',mVybrana_dobirka);
             mCRRow.SetFieldValueAsString('Division_ID',mII.GetLoadedCollectionMonikerForFieldCode(mII.GetFieldCode('Rows')).BusinessObject[0].GetFieldValueAsString('Division_ID'));
            mCR.Save;
            mCR.Free;
            end;
            mII.Free;
            end;
           end;
          ProgressSetPos(i+1);
          end;
          ProgressDispose();
         finally

         end;

      TDynSiteForm(mSite).RefreshData;
      NxShowSimpleMessage('Hotovo', msite);
    end;
  finally
  end;

end;

begin
end.