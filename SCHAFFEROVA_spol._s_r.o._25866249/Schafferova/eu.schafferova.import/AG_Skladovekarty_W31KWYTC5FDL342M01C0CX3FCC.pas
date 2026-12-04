uses
 'eu.schafferova.import.progress';

procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TBasicAction;

begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;

mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := 'Nalít dodavatele';
mBut.Category := 'tabList';
mBut.OnExecute := @ImportData;

end;

procedure importdata(sender:TComponent);
var
  msite:TSiteForm;
  mlist:TstringList;
  mOpenDlg:TOpenDialog;
  i:Integer;
  mFirm_ID, mStoreCard_ID, mQunit, mCurrency_ID:STring;
  mSupplierBO, mBO:TNxCustomBusinessObject;
  mDate,mPrice,mRate:Extended;
begin
mSite := tcomponent(sender).BusRollSite;
mbo:=TBusRollSiteForm(msite).CurrentObject;
  mOpenDlg := TOpenDialog.Create(TComponent(Sender));
  try    //RH10000101;8TR0000101;ks;41921;75;0000CZK000;1

    if mOpenDlg.Execute then begin
      mList := TStringLIst.Create;
      try
        mList.LoadFromFile(mOpenDlg.FileName);
        ProgressInit(mSite, 'Nahrávám dodavatele ...', mList.count);
        for i:=0 to mlist.count-1 do begin
         mFirm_ID:= NxToken(mlist.Strings(i),';');
         mStoreCard_ID:= NxToken(mlist.Strings(i),';');
         mQunit:= NxToken(mlist.Strings(i),';');
         mDate:=StrToFloat(NxToken(mlist.Strings(i),';'));
         mPrice:=StrToFloat(NxToken(mlist.Strings(i),';'));
         mCurrency_ID:=(NxToken(mlist.Strings(i),';'));
         mRate:=StrToFloat(NxToken(mlist.Strings(i),';'));
                 mSupplierBO:= mbo.ObjectSpace.CreateObject(Class_Supplier);
                 mSupplierBO.New;
                 mSupplierBO.Prefill;
                 mSupplierBO.SetFieldValueAsString('Firm_ID',mFirm_ID);
                 mSupplierBO.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
                 mSupplierBO.SetFieldValueAsString('Qunit',mQunit);
                 if mDate>0 then begin
                   mSupplierBO.SetFieldValueAsString('PurchaseCurrency_ID',mCurrency_ID);
                   mSupplierBO.SetFieldValueAsDateTime('PurchaseDate$DATE',mDate);
                   mSupplierBO.SetFieldValueAsFloat('PurchasePrice',mPrice);
                   mSupplierBO.SetFieldValueAsFloat('PurchaseCurrRate',mRate);

                 end;
                 mSupplierBO.Save;
                 mSupplierBO.free;


         ProgressSetPos(i+1);
        end;
       finally
       End;
     ProgressDispose();
      NxShowMessage('info','Import dokončen.', mdInformation,false,msite);
    end;
   finally
   end;

end;
begin
end.