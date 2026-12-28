uses '.dlg';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
  mSingleAction:TBasicAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Převozní listy - nový';
  mAction.Items.Add('Převozní listy - nový');
  mAction.Items.Add('Převozní listy - přidat fakturu');
  mAction.Items.Add('Převozní listy - odebrat fakturu');
  mAction.Items.Add('Převozní listy - vytisknout');
  mAction.Hint := 'Akce s převozním listem';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @TransferListActions;

  mSingleAction := Self.GetNewAction;
  mSingleAction.ShowControl := True;
  mSingleAction.ShowMenuItem := True;
  mSingleAction.Caption := 'Převozní list - návrat';
  mSingleAction.ShortCut := TextToShortCut('Ctrl+B'); //16450;
  mSingleAction.Hint := 'Doplnění kilometrů při návratu';
  mSingleAction.Category := 'tabList';
  mSingleAction.OnExecute := @BarCodeOnExecute;
end;

Procedure BarCodeOnExecute(sender:TComponent);
var
 mSite:TSiteForm;
 mTLNumber,mTransportationList_ID, mDescription, mTrasa:string;
 mOS:TNxCustomObjectSpace;
 mTransportationBO:TNxCustomBusinessObject;
 mStart, mEnd, mOrigStart:Extended;
 mResult:integer;
begin
  mSite:=TComponent(sender).DynSite;
  mOS:=TDynSiteForm(mSite).BaseObjectSpace;
  if not BarCodeDialog(mTLNumber,mSite) then exit;
  mTransportationList_ID:=mOS.SQLSelectFirstAsString('Select id from defrolldata where clsid='+QuotedStr(Class_BOTransportationLists)+' and (id='+QuotedStr(mTLNumber)+' or code='+QuotedStr(mTLNumber)+')','');
  if NxIsEmptyOID(mTransportationList_ID) then begin
    NxShowSimpleMessage('Nepovedlo se dohledat převozní list. Ukončuji.',mSite);
  end;
  if not(NxIsEmptyOID(mTransportationList_ID)) then begin
    mTransportationBO:=mos.CreateObject(Class_BOTransportationLists);
    mTransportationBO.load(mTransportationList_ID,nil);
    mStart:=mOS.SQLSelectFirstAsExtended('Select max(X_TLKMstop) from defrolldata where X_TLDate<'+NxFloatToIBStr(mTransportationBO.GetFieldValueAsDateTime('X_TLDate')+1)+
                                         ' and X_TLCar_ID='+QuotedStr(mTransportationBO.GetFieldValueAsString('X_TLCar_ID')),0);
    mOrigStart:=mStart;
    mDescription:='Rozvoz č. '+mTransportationBO.GetFieldValueAsString('Code')+
                   ' ze dne '+DateTimeToStr(mTransportationBO.GetFieldValueAsDateTime('X_TLDate'))+
                   ' řídič '+mTransportationBO.GetFieldValueAsString('X_TLDriver_ID.name');


     if GetDataForReturn(mSite, mResult, mStart, mEnd, mDescription) then begin
       if mResult=1 then begin
         if mStart<mOrigStart then begin
          NxShowSimpleMessage('Nový počáteční stav nemůže být nižší než '+FloatToStr(mOrigStart)+'. Ukončuji.',mSite);
          exit;
         end;
         if mEnd<mStart then begin
           NxShowSimpleMessage('Nový počáteční stav nemůže být vyšší než koncový stav. Ukončuji.',mSite);
           exit;
         end;
         mTransportationBO.SetFieldValueAsFloat('X_TLKMstart',mStart);
         mTransportationBO.SetFieldValueAsFloat('X_TLKMstop',mEnd);
       end;
     end;
    if mTransportationBO.NeedSave then mTransportationBO.save;
    mTransportationBO.free;
  end;
end;

Procedure TransferListActions(Sender:TComponent;Index:Integer);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mList:TStringList;
 i, mResult:Integer;
 mDate:Extended;
 mCar_ID, mDriver_ID, mTransportationList_ID, mDescription, mCode, mUserXLink_ID, mJourney_ID:string;
 mInvoiceBO, mTransportationBO, mUserXLink:TNxCustomBusinessObject;
 mGrid:TDBGrid;
 mActiveDataSet:TNxDataDataSet;
 mTrasa:string;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 if Index=0 then begin
   mDate:=NextBusinessDay(mOS,Date);
   mList:=TStringList.create;
   TDynSiteForm(mSite).FillListWithSelectedRows(mList);
   if (mList.count) > 0 then begin
      for i:=0 to mList.Count-1 do begin
        mTransportationList_ID:=mOS.SQLSelectFirstAsString('Select X_TransportationList_ID from issuedinvoices where id='+QuotedStr(mList.Strings[i]),'');
        if not(NxIsEmptyOID(mTransportationList_ID)) then begin
          NxShowSimpleMessage('Aspoň jedna z označených faktur je již součástí převozního listu. Ukončuji.',mSite);
          exit;
        end;
      end;
      if NxMessageBox('Dotaz', 'Přejete si vytvořit nový převozní list pro '+IntToStr(mlist.count)+' faktur?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
        if GetDataForTransportation(mSite, mResult, mDriver_ID, mCar_ID, mTrasa, mDate, mJourney_ID) then begin
           if mResult=1 then begin
              if NxIsEmptyOID(mDriver_ID) then begin
                NxShowSimpleMessage('Řidič musí být vyplněn. Ukončuji.', mSite);
                Exit;
              end;
              if NxIsEmptyOID(mCar_ID) then begin
                NxShowSimpleMessage('Auto musí být vyplněno. Ukončuji.', mSite);
                Exit;
              end;
              if mDate=0 then begin
                NxShowSimpleMessage('Není vyplněno datum rozvozu. Ukončuji.', mSite);
                Exit;
              end;
              mTransportationBO:=mos.CreateObject(Class_BOTransportationLists);
              mTransportationBO.New;
              mTransportationBO.Prefill;
              mTransportationBO.SetFieldValueAsString('Name','Rozvoz '+mTransportationBO.GetFieldValueAsString('Code'));
              mTransportationBO.SetFieldValueAsString('X_TLDriver_ID',mDriver_ID);
              mTransportationBO.SetFieldValueAsString('X_TLCar_ID',mCar_ID);
              mTransportationBO.SetFieldValueAsDateTime('X_TLDate',mDate);
              mTransportationBO.SetFieldValueAsString('X_Trasa',mTrasa);
              mTransportationBO.SetFieldValueAsString('X_Journey_ID',mJourney_ID);
              mTransportationBO.save;
              mTransportationList_ID:=mTransportationBO.OID;
              mCode:=mTransportationBO.GetFieldValueAsString('Code');
              mDescription:=mTransportationBO.GetFieldValueAsString('Name')+' ze dne '+DateToStr(mDate);
              //mTransportationBO.free;
              for i:=0 to mList.Count-1 do begin
                try
                  mInvoiceBO:=mOS.CreateObject(Class_IssuedInvoice);
                  mInvoiceBO.load(mList.strings[i],nil);
                  mInvoiceBO.SetFieldValueAsString('X_TransportationList_ID',mTransportationList_ID);
                  mInvoiceBO.save;
                  mInvoiceBO.free;
                  mUserXLink := mOS.CreateObject(Class_UserXLink);
                  try
                    mUserXLink.New;
                    mUserXLink.Prefill;
                    mUserXLink.SetFieldValueAsString('SourceCLSID', Class_IssuedInvoice);
                    mUserXLink.SetFieldValueAsString('Source_ID', mlist.Strings[i]);
                    mUserXLink.SetFieldValueAsString('DestinationCLSID', Class_BOTransportationLists);
                    mUserXLink.SetFieldValueAsString('Destination_ID', mTransportationList_ID);
                    mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
                    mUserXLink.SetFieldValueAsString('Description',mDescription);
                    mUserXLink.Save;
                  finally
                    mUserXLink.Free;
                  end;
                except

                end;
              end;
              TDynSiteForm(mSite).RefreshData;
              mGrid := TDBGrid(NxFindChildControl(mSite.MainPanel, 'grdList'));
              mActiveDataSet := TNxDataDataSet(mGrid.DataSource.DataSet);
              mActiveDataSet.DisableControls;
              for i:=0 to mList.Count-1 do begin
                mGrid.SelectRows_1(mlist.Strings[i]);
              end;
              mActiveDataSet.EnableControls;
              //TDynSiteForm(mSite).ActiveDataSet.SeekID(mlist.Strings[i]);
              if NxMessageBox('Dotaz', 'Přejete si vytisknout převozní list '+mTransportationBO.GetFieldValueAsString('Code')+
                        ' pro datum rozvozu '+DateToStr(mTransportationBO.GetFieldValueAsDateTime('X_TLDate'))+
                        ' a řidiče '+mTransportationBO.GetFieldValueAsString('X_TLDriver_ID.Name')+
                        ' pro '+IntToStr(mList.Count)+' faktur?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
                CFxReportManager.PrintByIDs(NxCreateContext(mOS),mList,GetDynSource(mOS,'2F70000101'),'2F70000101',rtoPreview,pekPDF,'','');
              end;
           end;
        end;
      end;
   end;
 end;
 if index=1 then begin
   mInvoiceBO:=TDynSiteForm(mSite).CurrentObject;
   if Assigned(mInvoiceBO) then begin
     if not(NxIsEmptyOID(mInvoiceBO.GetFieldValueAsString('X_TransportationList_ID'))) then begin
         mTransportationBO:=mOS.CreateObject(Class_BOTransportationLists);
         mTransportationBO.load(mInvoiceBO.GetFieldValueAsString('X_TransportationList_ID'),nil);
         NxShowSimpleMessage('Faktura '+mInvoiceBO.DisplayName+' je součástí převozního listu '+mTransportationBO.GetFieldValueAsString('Code'),mSite);
         mTransportationBO.free;
         exit;
     end else begin
       if GetDataForAddTransportation(msite,mResult,mTransportationList_ID) then begin
         if mResult=1 then begin
           if NxIsEmptyOID(mTransportationList_ID) then begin
                NxShowSimpleMessage('Převozní list musí být vyplněn. Ukončuji.', mSite);
                Exit;
           end;
           mInvoiceBO.SetFieldValueAsString('X_TransportationList_ID',mTransportationList_ID);
           mInvoiceBO.save;
                  mUserXLink := mOS.CreateObject(Class_UserXLink);
                  try
                    mUserXLink.New;
                    mUserXLink.Prefill;
                    mUserXLink.SetFieldValueAsString('SourceCLSID', Class_IssuedInvoice);
                    mUserXLink.SetFieldValueAsString('Source_ID', mInvoiceBO.OID);
                    mUserXLink.SetFieldValueAsString('DestinationCLSID', Class_BOTransportationLists);
                    mUserXLink.SetFieldValueAsString('Destination_ID', mTransportationList_ID);
                    mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
                    mUserXLink.SetFieldValueAsString('Description',mDescription);
                    mUserXLink.Save;
                  finally
                    mUserXLink.Free;
                  end;
            mTransportationBO:=mOS.CreateObject(Class_BOTransportationLists);
            mTransportationBO.load(mInvoiceBO.GetFieldValueAsString('X_TransportationList_ID'),nil);
            mList:=TStringList.Create;
            mOS.SQLSelect('Select id from issuedinvoices where X_TransportationList_ID='+QuotedStr(mTransportationBO.OID),mList);
            TDynSiteForm(mSite).RefreshData;
            TDynSiteForm(mSite).ActiveDataSet.SeekID(mInvoiceBO.OID);
            if NxMessageBox('Dotaz', 'Přejete si vytisknout převozní list '+mTransportationBO.GetFieldValueAsString('Code')+
                            ' pro datum rozvozu '+DateToStr(mTransportationBO.GetFieldValueAsDateTime('X_TLDate'))+
                            ' a řidiče '+mTransportationBO.GetFieldValueAsString('X_TLDriver_ID.Name')+
                            ' pro '+IntToStr(mList.Count)+' faktur?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
              CFxReportManager.PrintByIDs(NxCreateContext(mOS),mList,GetDynSource(mOS,'2F70000101'),'2F70000101',rtoPreview,pekPDF,'','');
            end;
         end;
       end;
     end;
   end;
 end;
 if Index=2 then begin
   mInvoiceBO:=TDynSiteForm(mSite).CurrentObject;
   if Assigned(mInvoiceBO) then begin
     if NxIsEmptyOID(mInvoiceBO.GetFieldValueAsString('X_TransportationList_ID')) then begin
         NxShowSimpleMessage('Faktura '+mInvoiceBO.DisplayName+' neni součástí žádného převozního listu.',mSite);
         exit;
     end else begin
        mTransportationBO:=mOS.CreateObject(Class_BOTransportationLists);
        mTransportationBO.load(mInvoiceBO.GetFieldValueAsString('X_TransportationList_ID'),nil);
         if NxMessageBox('Dotaz', 'Přejete si odebrat fakturu '+mInvoiceBO.DisplayName+' z převozního listu '+mTransportationBO.GetFieldValueAsString('Code')+' pro datum rozvozu '+
             DateToStr(mTransportationBO.GetFieldValueAsDateTime('X_TLDate'))+'?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
           mInvoiceBO.SetFieldValueAsString('X_TransportationList_ID','');
           mInvoiceBO.save;
           TDynSiteForm(mSite).RefreshData;
           TDynSiteForm(mSite).ActiveDataSet.SeekID(mInvoiceBO.OID);
           mUserXLink_ID:=mOS.SQLSelectFirstAsString('Select id from userxlinks where SourceCLSID='+QuotedStr(Class_IssuedInvoice)+
                                                     ' and Source_ID='+QuotedStr(mInvoiceBO.OID)+
                                                     ' and DestinationCLSID='+QuotedStr(Class_BOTransportationLists)+
                                                     ' and Destination_ID='+QuotedStr(mTransportationBO.OID),'');
           if not(NxIsEmptyOID(mUserXLink_ID)) then begin
             mUserXLink:=mOS.CreateObject(Class_UserXLink);
             mUserXLink.Load(mUserXLink_ID,nil);
             mUserXLink.Delete;
           end;
         end;
     end;
   end;
 end;
 if Index=3 then begin
   mInvoiceBO:=TDynSiteForm(mSite).CurrentObject;
   if Assigned(mInvoiceBO) then begin
     if NxIsEmptyOID(mInvoiceBO.GetFieldValueAsString('X_TransportationList_ID')) then begin
         NxShowSimpleMessage('Faktura '+mInvoiceBO.DisplayName+' neni součástí žádného převozního listu.',mSite);
         exit;
     end else begin
        mTransportationBO:=mOS.CreateObject(Class_BOTransportationLists);
        mTransportationBO.load(mInvoiceBO.GetFieldValueAsString('X_TransportationList_ID'),nil);
        mList:=TStringList.Create;
        mOS.SQLSelect('Select id from issuedinvoices where X_TransportationList_ID='+QuotedStr(mTransportationBO.OID),mList);
        if NxMessageBox('Dotaz', 'Přejete si vytisknout převozní list '+mTransportationBO.GetFieldValueAsString('Code')+
                        ' pro datum rozvozu '+DateToStr(mTransportationBO.GetFieldValueAsDateTime('X_TLDate'))+
                        ' a řidiče '+mTransportationBO.GetFieldValueAsString('X_TLDriver_ID.Name')+
                        ' pro '+IntToStr(mList.Count)+' faktur?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
          CFxReportManager.PrintByIDs(NxCreateContext(mOS),mList,GetDynSource(mOS,'2F70000101'),'2F70000101',rtoPreview,pekPDF,'','');
        end;
     end;
   end;
 end;
end;


begin
end.