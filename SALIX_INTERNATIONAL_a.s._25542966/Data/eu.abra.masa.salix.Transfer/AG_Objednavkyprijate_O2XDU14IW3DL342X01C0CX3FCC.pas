procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '##Převod na sklad##';
  mAction.Hint := 'Převede označené na sklad';
  mAction.Category := 'tabList';
  mAction.OnExecute := @CreateTransfer;
end;

Procedure CreateTransfer(Sender:TComponent);
var
 mSite:TSiteForm;
 mList, mPrintList, mPrintList2:TStringList;
 i, mResult:integer;
 mLocation_ID, mDestinationStore_ID, mSourceStore_ID, mPRPDQ_ID, mPRVDQ_ID:string;
 mOTBO, mOTRowBO, mITBO, mCurrBO:TNxCustomBusinessObject;
 mRows,mOrderRows:TNxCustomBusinessMonikerCollection;
 mOS:TNxCustomObjectSpace;
 mInputParams:TNxParameters;
 mParam:TNxParameter;
 mImportMan:TNxDocumentImportManager;
 mUserXLink:TNxCustomBusinessObject;
begin
 mSite:=TComponent(Sender).DynSite;
 mCurrBO:=TDynSiteForm(mSite).CurrentObject;
 mOS:=msite.BaseObjectSpace;
 if Assigned(mCurrBO) then begin
  mResult:=0;
  if GetDataForTransfer(msite, mDestinationStore_ID, mPRPDQ_ID, mPRVDQ_ID, mResult) then begin
         if NxIsEmptyOID(mPRPDQ_ID) then begin
           NxShowSimpleMessage('Řada PRP musí být vyplněna.',msite);
           exit;
         end;
         if NxIsEmptyOID(mPRVDQ_ID) then begin
           NxShowSimpleMessage('Řada PRV musí být vyplněna.',msite);
           exit;
         end;
         if NxIsEmptyOID(mDestinationStore_ID) then begin
           NxShowSimpleMessage('Sklad musí být vyplněn.',msite);
           exit;
         end;
         if mResult=1 then begin
          if NxMessageBox('Dotaz', 'Provést přesun na cilový sklad z dokladu '+mCurrBO.DisplayName+'?', mdConfirm, mdbYesNo, 2, 0, False, nil) = mrYes then begin
           try
             mOrderRows:=mCurrBO.GetLoadedCollectionMonikerForFieldCode(mCurrBO.GetFieldCode('Rows'));
             mOTBO:=mOS.CreateObject(Class_OutgoingTransfer);
             mOTBO.New;
             mOTBO.Prefill;
             mOTBO.SetFieldValueAsString('Firm_ID',mCurrBO.GetFieldValueAsString('Firm_ID'));
             mOTBO.SetFieldValueAsString('DocQueue_ID',mPRVDQ_ID);
             mRows:=mOTBO.GetLoadedCollectionMonikerForFieldCode(mOTBO.GetFieldCode('Rows'));
             for i:=0 to mOrderRows.count-1 do begin
               if mOrderRows.BusinessObject[i].GetFieldValueAsInteger('RowType')=3 then begin
                   mOTRowBO:=mRows.AddNewObject;
                   mOTRowBO.prefill;
                   mOTRowBO.SetFieldValueAsString('Store_ID',mOrderRows.BusinessObject[i].GetFieldValueAsString('Store_ID'));
                   mOTRowBO.SetFieldValueAsString('StoreCard_ID',mOrderRows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID'));
                   mOTRowBO.SetFieldValueAsFloat('Quantity',mOrderRows.BusinessObject[i].GetFieldValueAsFloat('Quantity'));
                   mOTRowBO.SetFieldValueAsString('Division_ID',mOrderRows.BusinessObject[i].GetFieldValueAsString('Division_ID'));
               end;
             end;
             motbo.Save;
                   try
                      mInputParams := TNxParameters.Create;
                      mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
                      mParam.AsString := mPRPDQ_ID;
                      mParam := mInputParams.GetOrCreateParam(dtString, 'Store_ID');
                      mParam.AsString := mDestinationStore_ID;
                      mParam := mInputParams.GetOrCreateParam(dtString, 'SelectedHeader');
                      mParam.AsString := mOTBO.OID;
                      mImportMan:=NxCreateDocumentImportManager(mOS,Class_OutgoingTransfer,Class_IncomingTransfer);
                      mImportMan.AddInputDocument(mOTBO.OID);
                      mImportMan.LoadParams(mInputParams);
                      mImportMan.Execute;
                      mImportMan.OutputDocument.SetFieldValueAsString('DocQueue_ID', mPRPDQ_ID);
                      mImportMan.OutputDocument.save;

                              mUserXLink := mOS.CreateObject(Class_UserXLink);
                              mUserXLink.New;
                              mUserXLink.Prefill;
                              mUserXLink.SetFieldValueAsString('SourceCLSID', Class_ReceivedOrder);
                              mUserXLink.SetFieldValueAsString('Source_ID', mCurrBO.oid);
                              mUserXLink.SetFieldValueAsString('DestinationCLSID', Class_OutgoingTransfer);
                              mUserXLink.SetFieldValueAsString('Destination_ID', mOTBO.OID);
                              mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
                              mUserXLink.Save;
                              mUserXLink.free;

                              mUserXLink := mOS.CreateObject(Class_UserXLink);
                              mUserXLink.New;
                              mUserXLink.Prefill;
                              mUserXLink.SetFieldValueAsString('SourceCLSID', Class_ReceivedOrder);
                              mUserXLink.SetFieldValueAsString('Source_ID', mCurrBO.oid);
                              mUserXLink.SetFieldValueAsString('DestinationCLSID', Class_IncomingTransfer);
                              mUserXLink.SetFieldValueAsString('Destination_ID', mImportMan.OutputDocument.OID);
                              mUserXLink.SetFieldValueAsBoolean('DisplayAsSystem', True);
                              mUserXLink.Save;
                              mUserXLink.free;
                    except
                       NxShowSimpleMessage(ExceptionMessage,mSite);
                    end;

            except
             NxShowSimpleMessage('Něco se nepovedlo doklad převodu není uložen '+#13#10+ExceptionMessage,mSite);
            end;
          end;
         end;
  end;
 end;
end;


Function GetDataForTransfer(var ASite : TSiteform; var aDestinationStore_ID, aPRPDQ_ID, aPRVDQ_ID: string; var aResult:integer;):Boolean;
var
    mLabel1,mCbCCSourceStore,mCbCCDestStore, mCbCCPRP, mCbCCPRV: TLabel;
    mEd1, mEd2, mEd3, mEd4, mEd5, mEd6:TEdit;
    mNumEd:TNumEdit;
    mButOk, mButCancel : TButton;
    mResult : integer;
    mForm : TForm;
    mDed, mDed1:TDateEdit;
    mCbSourceStore, mCBDestStore, mCBPRP, mCBPRV: TRollComboEdit;
    mParBOD, mParVR:String;
    {mAllowed:=TStringList.create;
    mSQL3 := 'select id from StoreCards where hidden=''N'' ';
    dSite.BaseObjectSpace.SQLSelect(mSQL3,mAllowed);
    mParam3:=mAllowed.DelimitedText;
    mCbMaterial.Parameters.Clear;
    mCbMaterial.Parameters.Add('_Allowed='+mParam3);}
    mAllowedPRP, mAllowedPRV:TStringList;
begin
 if ASite <> nil then begin
    Result:=False;
    mForm:= TForm.Create(ASite);  //Form mus=i být vytvářen na Site , kvuli přebráni Contextu
    mForm.Left:= 300;
    mForm.Top:= 300;
    mForm.Width:= 510;
    mForm.Height:= 200;
    mForm.Position:=poScreenCenter;
    mForm.Caption := 'Data pro PRV:';

    mAllowedPRV:=TStringList.create;
    aSite.BaseObjectSpace.SQLSelect('select id from docqueues where hidden=''N'' and documenttype=''22'' ',mAllowedPRV);
    mAllowedPRP:=TStringList.create;
    aSite.BaseObjectSpace.SQLSelect('select id from docqueues where hidden=''N'' and documenttype=''24'' ',mAllowedPRP);

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Řada PRV:';
    mLabel1.Top := 12;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCbCCPRV:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCCPRV.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;              FIRMA
    mCbCCPRV.Left:= 236;
    mCbCCPRV.Top:= 12;
    mCbCCPRV.Width:= 255;

    mCBPRV:= TRollComboEdit.Create(mForm);
    mCBPRV.Parent:= mForm;

    mCBPRV.ClassID:= Roll_DocQueues;
    mCBPRV.Complete:= True;
    mCBPRV.Prefilling:= pmNone;
    mCBPRV.TextField:= 'Code';  // položka podle které se bude vyhledávat středisko
    mCBPRV.Top:= 10;
    mCBPRV.Left:= 110;
    mCBPRV.Width:= 108;
    mCBPRV.DataText:=aPRVDQ_ID;
    mCBPRV.ConnectedControl:= mCbCCPRV;
    mCBPRV.ConnectedControlField:= 'Name';
    mCBPRV.Parameters.Clear;
    mCBPRV.Parameters.Add('_Allowed='+mAllowedPRV.DelimitedText);


    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Cíl. sklad:';
    mLabel1.Top := 37;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCbCCDestStore:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCCDestStore.Parent:= mForm;
    //mCbCc.BevelOuter:= bvLowered;              FIRMA
    mCbCCDestStore.Left:= 236;
    mCbCCDestStore.Top:= 37;
    mCbCCDestStore.Width:= 255;

    mCBDestStore:= TRollComboEdit.Create(mForm);
    mCBDestStore.Parent:= mForm;

    mCBDestStore.ClassID:= Roll_Stores;
    mCBDestStore.Complete:= True;
    mCBDestStore.Prefilling:= pmNone;
    mCBDestStore.TextField:= 'Code';  // položka podle které se bude vyhledávat středisko
    mCBDestStore.Top:= 35;
    mCBDestStore.Left:= 110;
    mCBDestStore.Width:= 108;
    mCBDestStore.DataText:=aDestinationStore_ID;
    mCBDestStore.ConnectedControl:= mCbCCDestStore;
    mCBDestStore.ConnectedControlField:= 'Name';

    mLabel1 := TLabel.Create(mForm);
    mLabel1.Parent := mForm;
    mLabel1.Caption := 'Řada PRP:';
    mLabel1.Top := 62;
    mLabel1.Left := 17;
    mLabel1.Height := 13;
    mLabel1.Width := 100;
    mLabel1.Font.Size := 10;

    mCbCCPRP:= TLabel.Create(mForm);  //Vytvoŕení containeru pro zobrazení výběru
    mCbCCPRP.Parent:= mForm;
    mCbCCPRP.Left:= 236;
    mCbCCPRP.Top:= 62;
    mCbCCPRP.Width:= 255;

    mCbPRP:= TRollComboEdit.Create(mForm);
    mCbPRP.Parent:= mForm;

    mCbPRP.ClassID:= Roll_DocQueues;
    mCbPRP.Complete:= True;
    mCbPRP.Prefilling:= pmNone;
    mCbPRP.TextField:= 'Code';  // položka podle které se bude vyhledávat středisko
    mCbPRP.Top:= 60;
    mCbPRP.Left:= 110;
    mCbPRP.Width:= 108;
    mCbPRP.DataText:=aPRPDQ_ID;
    mCbPRP.ConnectedControl:= mCbCCPRP;
    mCbPRP.ConnectedControlField:= 'Name';
    mCbPRP.Parameters.Clear;
    mCbPRP.Parameters.Add('_Allowed='+mAllowedPRP.DelimitedText);

    mButOk:= TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'OK';
    mButOk.Top := 100;
    mButOk.Left := 252;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.ModalResult := 1;
    mButOk.Default := True;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Zrušit';
    mButCancel.Top := 100;
    mButCancel.Left := 320;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.ModalResult := 2;


    mResult := mForm.ShowModal(ASite);
    //aresult:=mresult;
   // if mButCancel.OnC
    if mResult = 1 then
         aResult:=1;
         aDestinationStore_ID:=mCBDestStore.DataText;
         aPRPDQ_ID:=mCBPRP.DataText;
         aPRVDQ_ID:=mCBPRV.DataText;
         Result:=true;
    //ShowMessage(mCb.DataText);
    //Result := mCb.DataText;
    mForm.free;
  end;
end;

function GetDynSource (AOS : TNxCustomObjectSpace; AValue : string) : String;
const
  cSQL = 'SELECT DataSource FROM Reports WHERE ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [ AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;


begin
end.