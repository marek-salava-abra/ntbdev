uses 'eu.obb.users.ParseData', 'eu.obb.users.Progress';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import firem';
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
 mSMBO, mFirmBO, mbankBO:TNxCustomBusinessObject;
 mPLRows:TNxCustomBusinessMonikerCollection;
 mPLRow:TNxCustomBusinessObject;
 mList:TStringList;
 mopenDLG:TOpenDialog;
 mParams, mParRow : TNxParameters;
 i, j, k:integer;
 mFirm_ID:String;
 mNew:Boolean;
 mGRows : TMultiGrid;
 mNazev,mNIP,mValuta,mPSC,mObec,mUlica,mCislo_domu,mCislo_bytu,mProvoz:string;
 mCbytu,mPSC2,mProObec,mTel,mEmail,mUhrada,mSplatnost,mKredit,mOZ:string;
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
        //mParams := ParseData(mlist);
        j:=mList.count;
        try
           ProgressInit(mSite, 'Import firem...', j);
           for i := 1 to j - 1 do begin
            mNazev:=NxTrapStr(mlist.strings[i],';');
            mNIP:=NxTrapStr(mlist.strings[i],';');
            mValuta:=NxTrapStr(mlist.strings[i],';');
            mPSC:=NxTrapStr(mlist.strings[i],';');
            mObec:=NxTrapStr(mlist.strings[i],';');
            mUlica:=NxTrapStr(mlist.strings[i],';');
            mCislo_domu:=NxTrapStr(mlist.strings[i],';');
            mCislo_bytu:=NxTrapStr(mlist.strings[i],';');
            mProvoz:=NxTrapStr(mlist.strings[i],';');
            mCbytu:=NxTrapStr(mlist.strings[i],';');
            mPSC2:=NxTrapStr(mlist.strings[i],';');
            mProObec:=NxTrapStr(mlist.strings[i],';');
            mTel:=NxTrapStr(mlist.strings[i],';');
            mEmail:=NxTrapStr(mlist.strings[i],';');
            mUhrada:=NxTrapStr(mlist.strings[i],';');
            mSplatnost:=NxTrapStr(mlist.strings[i],';');
            mKredit:=NxTrapStr(mlist.strings[i],';');
            mOZ:=NxTrapStr(mlist.strings[i],';');
            if not(nxisblank(mNIP)) then mFirm_ID:=GetFirmDic_ID(mOS,mNIP);
            //if not(nxisblank(mParRow.ParamByName('IC').AsString)) then mFirm_ID:=GetFirm_ID(mOS,mParRow.ParamByName('IC').AsString);
            if NxIsEmptyOID(mFirm_ID) then begin
            mSMBO:=mos.CreateObject(class_firm);
            msmbo.New;
            mSMBO.prefill;
            msmbo.SetFieldValueAsString('Name',mNazev);
            mSMBO.SetFieldValueAsString('VatIdentNumber',mNIP);
            mSMBO.SetFieldValueAsString('Currency_ID',GetCurrency_ID(mOS,mValuta));
            mSMBO.SetFieldValueAsString('ResidenceAddress_ID.Street',mUlica+' '+mCislo_domu+' '+mCislo_bytu);
            mSMBO.SetFieldValueAsString('ResidenceAddress_ID.City',mObec);
            mSMBO.SetFieldValueAsString('ResidenceAddress_ID.PostCode',mPSC);
            mSMBO.SetFieldValueAsString('ResidenceAddress_ID.PhoneNumber1',mTel);
            mSMBO.SetFieldValueAsString('ResidenceAddress_ID.Email',mEmail);
            if mUhrada='Hotovosť' then msmbo.SetFieldValueAsString('PaymentType_ID','2000000101');
            if mUhrada='Bankový prevod' then msmbo.SetFieldValueAsString('PaymentType_ID','1000000101');
            if mOZ='SŁAWOMIR MILEWSKI' then mSMBO.SetFieldValueAsString('X_BusTransaction_ID','1A00000101');
            if mOZ='RADOSLAV KISIK' then mSMBO.SetFieldValueAsString('X_BusTransaction_ID','3A00000101');
            if NxIsEmptyOID(mSMBO.GetFieldValueAsString('X_BusTransaction_ID')) then mSMBO.SetFieldValueAsString('X_BusTransaction_ID','1A00000101');
            if NxIBStrToFloat(mSplatnost)>0 then mSMBO.SetFieldValueAsInteger('DueTerm', Trunc(NxIBStrToFloat(mSplatnost)));
            if NxIBStrToFloat(mKredit)>0 then mSMBO.SetFieldValueAsFloat('Credit',NxIBStrToFloat(mKredit));
            if not(NxIsBlank(mProvoz)) then begin
               mPLRows:=msmbo.GetLoadedCollectionMonikerForFieldCode(mSMBO.GetFieldCode('FirmOffices'));
               mPLRow:=mPLRows.AddNewObject;
               mPLRow.SetFieldValueAsBoolean('SynchronizeAddress',false);
               mplrow.SetFieldValueAsString('Name', 'Provozovna '+mProvoz);
               mplrow.SetFieldValueAsString('Address_ID.Street', mProvoz+' '+mCbytu);
               mPlRow.SetFieldValueAsString('Address_ID.City',mProObec);
               mPLRow.SetFieldValueAsString('Address_ID.PostCode',mPSC2);
            end;
            mSMBO.save;
            msmbo.Free;
            end;


          ProgressSetPos(i+1);
          end;
          ProgressDispose();
        finally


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