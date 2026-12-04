uses
 'eu.import.progress';

procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TBasicAction;

begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;

mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := 'Nalít provozovny';
mBut.Category := 'tabList';
mBut.OnExecute := @ImportData;

end;

procedure importdata(sender:TComponent);
var
  msite:TSiteForm;
  mlist:TstringList;
  mOpenDlg:TOpenDialog;
  i:Integer;
  mFirm_ID, mStoreCard_ID, mQunit:STring;
  mSupplierBO, mBO, mFirmofficeBO:TNxCustomBusinessObject;
begin
mSite := tcomponent(sender).BusRollSite;
mbo:=TBusRollSiteForm(msite).CurrentObject;
  mOpenDlg := TOpenDialog.Create(TComponent(Sender));
  try

    if mOpenDlg.Execute then begin
      mList := TStringLIst.Create;
      try
        mList.LoadFromFile(mOpenDlg.FileName);
        ProgressInit(mSite, 'Nahrávám provozovny ...', mList.count);
        for i:=0 to mlist.count-1 do begin
         mFirm_ID:= NxToken(mlist.Strings(i),';');
         mStoreCard_ID:= NxToken(mlist.Strings(i),';');
         mQunit:= NxToken(mlist.Strings(i),';');
                 mSupplierBO:= mbo.ObjectSpace.CreateObject(Class_Firm);
                 mSupplierBO.Load(mFirm_ID,nil);
                 mFirmofficeBO:=mSupplierBO.GetLoadedCollectionMonikerForFieldCode(mSupplierBO.GetFieldCode('FirmOffices')).AddNewObject;
                 mFirmofficeBO.SetFieldValueAsString('Name','Provozovna');
                 mFirmofficeBO.SetFieldValueAsBoolean('SynchronizeAddress',true);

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