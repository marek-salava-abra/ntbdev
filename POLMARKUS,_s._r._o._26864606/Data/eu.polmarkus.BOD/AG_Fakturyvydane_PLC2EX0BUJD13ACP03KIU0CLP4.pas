procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TBasicAction;

  mUser : TNxCustomBusinessObject;
begin
mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := 'Platba hotově';
mBut.Category := 'tabList';
mBut.OnExecute := @CreatePayment;
end;

Procedure CreatePayment(Sender:Tobject);
var
 mSite:TsiteForm;
 mList, mListCR:TstringList;
 mFV, mCR, mCRRow:TNxCustomBusinessObject;
 mRowsCol:TNxCustomBusinessMonikerCollection;
 mOS:TNxCustomObjectSpace;
 i: integer;
  mSelPar, mPars: TNxParameters;

begin
mList := TStringList.Create;
mListCR := TStringList.Create;
  try
    mSite := NxFindSiteForm(TComponent(Sender));
    mOS:=TDynSiteForm(msite).CurrentObject.ObjectSpace;
      if Assigned(mSite) then begin
        TDynSiteForm(mSite).FillListWithSelectedRows(mList);
          if (mList.count) > 0 then begin
             if NxMessageBox('Dotaz', 'Přejete si automaticky vytvořit pokladní příjmy pro '+IntToStr(mlist.count)+' záznamů? (provede se kontrola nezaplacenosti)', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
                for i:=0 to mList.count-1 do begin
                mFV:= mos.CreateObject(Class_IssuedInvoice);
                mfv.Load(mlist.Strings[i],nil);
                 if (mfv.GetFieldValueAsString('PaymentType_ID')='2000000101') and (mfv.GetFieldValueAsFloat('PaidAmount')=0) then begin
                    mCR:=mos.CreateObject(Class_CashReceived);
                    mcr.New;
                    mcr.Prefill;
                    mCR.SetFieldValueAsString('CashDesk_ID','1000000101');
                    mcr.SetFieldValueAsString('Description', 'Zaplacení: '+mfv.DisplayName);
                    mCR.SetFieldValueAsString('Firm_ID',mfv.GetFieldValueAsString('Firm_ID'));
                    mcr.SetFieldValueAsDateTime('DocDate$date',mfv.GetFieldValueAsDateTime('DocDate$date'));
                    mCr.SetFieldValueAsBoolean('VatDocument',False);
                    mRowsCol:=mcr.GetLoadedCollectionMonikerForFieldCode(mCR.GetFieldCode('Rows'));
                    mCRRow:=mRowsCol.AddNewObject;
                    mCRRow.Prefill;
                    mcrrow.SetFieldValueAsInteger('RowType',1);
                    mCRRow.SetFieldValueAsFloat('TotalPrice',mfv.GetFieldValueAsFloat('Amount'));
                    mCR.SetFieldValueAsString('PDocumentType','03');
                    mCR.SetFieldValueAsString('PDocument_ID',mfv.OID);
                    mcr.Save;
                    mListCR.Add(mcr.oid);
                    mcr.free;

                 end;
                end;
             end;

          end;
          if NxMessageBox('Dotaz', 'Založil jsem '+IntToStr(mListCR.count)+' pokladních příjmů, zobrazit?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
                  mSelPar := TNxParameters.Create;
                  mPars := TNxParameters.Create;
                  for i:=0 to mListCR.Count-1 do mSelPar.NewFromDataType(dtString, mListCR[i], pkInput).AsString := mListCR[i];
                  mPars.NewFromDataType(dtString, '_SelectionCaption', pkUnknown).AsString := 'Moje Pokladny';
                  ShowDynForm('S5C2EX0BUJD13ACP03KIU0CLP4',NxCreateContext_1(TDynSiteForm(msite).CurrentObject),mpars,mSelPar,False,'');

                end;

      end;
  finally
  mlist.Free;
  mListCR.free;
  end;

end;


begin
end.