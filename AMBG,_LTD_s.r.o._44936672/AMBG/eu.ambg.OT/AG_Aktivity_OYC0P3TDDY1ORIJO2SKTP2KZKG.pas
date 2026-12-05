procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
  mUser : TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;
    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Převod reklamace';
    mAction.Hint := 'Provede převod na reklamační sklad';
    mAction.Category := 'tabDetail';
    mAction.OnExecute := @CreateOT;
  //end;
end;

Procedure CreateOT(Sender:Tcomponent);
var
 mSite:TSiteForm;
 mCurrentBO, mOTBO, mOTRowBO,mRelation:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mImportMan: TNxDocumentImportManager;
 mOS: TNxCustomObjectSpace;
 mInputParams: TNxParameters;
 mParam: TNxParameter;
 mOutgoingTransfer_ID, mOTName:String;
 mList:TStringList;
 mRelBO:TNxCustomBusinessObject;
 i:integer;
begin
   mSite:=TComponent(Sender).DynSite;
   if assigned(msite) then mCurrentBO:=TDynSiteForm(msite).CurrentObject;
   if Assigned(mCurrentBO) then mOS:=mCurrentBO.ObjectSpace;
    if NxMessageBox('Dotaz', 'Přejete si automaticky vytvořit převodku výdej?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
         mList:=TStringList.Create;
         mOS.SQLSelect(Format('Select id from defrolldata where clsid=''IFZ1DE0NGHG4TJYD0ERXD3OBG0'' and X_Activity_ID=''%s'' ',[mCurrentBO.OID]),mList);
         if mList.Count>0 then begin

         mOTBO:=mOS.CreateObject(Class_OutgoingTransfer);
         mOTBO.New;
         mOTBO.Prefill;
         mOTBO.SetFieldValueAsString('DocQueue_ID','L000000101');
         mOTBO.SetFieldValueAsString('Firm_ID',mCurrentBO.GetFieldValueAsString('Firm_ID'));
         mOTBO.SetFieldValueAsBoolean('U_reclamation',True);
         mOTBO.SetFieldValueAsString('Description',AnsiLeftStr(mCurrentBO.GetFieldValueAsString('Subject'),40));

         mRows:=mOTBO.GetCollectionMonikerForFieldCode(mOTBO.GetFieldCode('Rows'));
         for i:=0 to mList.count-1 do begin
            mRelBO:=mOS.CreateObject('IFZ1DE0NGHG4TJYD0ERXD3OBG0');
            mRelBO.Load(mList.strings[i],nil);
            if not(NxIsEmptyOID(mRelBO.GetFieldValueAsString('X_StoreCard_ID'))) and not(NxIsEmptyOID(mRelBO.GetFieldValueAsString('X_Store_ID'))) then begin
             mOTRowBO:=mrows.AddNewObject;
             mOTRowBO.SetFieldValueAsInteger('RowType',3);
             mOTRowBO.SetFieldValueAsString('Store_ID',mRelBO.GetFieldValueAsString('X_Store_ID'));
             mOTRowBO.SetFieldValueAsString('StoreCard_ID',mRelBO.GetFieldValueAsString('X_StoreCard_ID'));
             mOTRowBO.SetFieldValueAsString('Division_ID',mCurrentBO.GetFieldValueAsString('Division_ID'));
             mOTRowBO.SetFieldValueAsFloat('Quantity', mRelBO.GetFieldValueAsFloat('X_Quantity'));
            // mOTRowBO.SetFieldValueAsFloat('quantity',1);
            end;
            mRelBO.free;
         end;

         mOTBO.save;

         mRelation := mOS.CreateObject(Class_Relation);
         mRelation.New;
         mRelation.SetFieldValueAsString('LEFTSIDE_ID', mCurrentBO.OID);
         mRelation.SetFieldValueAsString('RIGHTSIDE_ID', mOTBO.OID);
         mRelation.SetFieldValueAsInteger('REL_DEF', 1243);
         mRelation.SetFieldValueAsFloat('NumValue', 1243);
         mRelation.Save;
         mRelation.Free;
         mOutgoingTransfer_ID:=mOTBO.OID;
         mOTName:=mOTBO.DisplayName;
         mOTBO.free;
         end;
      {if not(NxIsEmptyOID(mCurrentBO.GetFieldValueAsString('U_Store_ID_1'))) and not(NxIsEmptyOID(mCurrentBO.GetFieldValueAsString('U_StoreCard1_ID'))) then begin
         mOTBO:=mOS.CreateObject(Class_OutgoingTransfer);
         mOTBO.New;
         mOTBO.Prefill;
         mOTBO.SetFieldValueAsString('Firm_ID',mCurrentBO.GetFieldValueAsString('Firm_ID'));
         mOTBO.SetFieldValueAsBoolean('U_reclamation',True);

         mRows:=mOTBO.GetCollectionMonikerForFieldCode(mOTBO.GetFieldCode('Rows'));
         mOTRowBO:=mrows.AddNewObject;
         mOTRowBO.SetFieldValueAsInteger('RowType',3);
         mOTRowBO.SetFieldValueAsString('Store_ID',mCurrentBO.GetFieldValueAsString('U_Store_ID_1'));
         mOTRowBO.SetFieldValueAsString('StoreCard_ID',mCurrentBO.GetFieldValueAsString('U_StoreCard1_ID'));
         mOTRowBO.SetFieldValueAsString('Division_ID',mCurrentBO.GetFieldValueAsString('Division_ID'));
         mOTRowBO.SetFieldValueAsFloat('quantity',1);
         mOTBO.save;

         mRelation := mOS.CreateObject(Class_Relation);
         mRelation.New;
         mRelation.SetFieldValueAsString('LEFTSIDE_ID', mCurrentBO.OID);
         mRelation.SetFieldValueAsString('RIGHTSIDE_ID', mOTBO.OID);
         mRelation.SetFieldValueAsInteger('REL_DEF', 1243);
         mRelation.Save;
         mRelation.Free;
         mOutgoingTransfer_ID:=mOTBO.OID;
         mOTName:=mOTBO.DisplayName;
         mOTBO.free;
      end;
      if not(NxIsEmptyOID(mCurrentBO.GetFieldValueAsString('U_Store_ID_2'))) and not(NxIsEmptyOID(mCurrentBO.GetFieldValueAsString('U_StoreCard2_ID'))) then begin
         mOTBO:=mOS.CreateObject(Class_OutgoingTransfer);
         mOTBO.load(mOutgoingTransfer_ID,nil);

         mRows:=mOTBO.GetLoadedCollectionMonikerForFieldCode(mOTBO.GetFieldCode('Rows'));
         mOTRowBO:=mrows.AddNewObject;
         mOTRowBO.SetFieldValueAsInteger('RowType',3);
         mOTRowBO.SetFieldValueAsString('Store_ID',mCurrentBO.GetFieldValueAsString('U_Store_ID_2'));
         mOTRowBO.SetFieldValueAsString('StoreCard_ID',mCurrentBO.GetFieldValueAsString('U_StoreCard2_ID'));
         mOTRowBO.SetFieldValueAsString('Division_ID',mCurrentBO.GetFieldValueAsString('Division_ID'));
         mOTRowBO.SetFieldValueAsFloat('quantity',1);
         mOTBO.save;
         mOTBO.Free;

      end;
      if not(NxIsEmptyOID(mCurrentBO.GetFieldValueAsString('U_Store_ID_3'))) and not(NxIsEmptyOID(mCurrentBO.GetFieldValueAsString('U_StoreCard3_ID'))) then begin
         mOTBO:=mOS.CreateObject(Class_OutgoingTransfer);
         mOTBO.load(mOutgoingTransfer_ID,nil);

         mRows:=mOTBO.GetLoadedCollectionMonikerForFieldCode(mOTBO.GetFieldCode('Rows'));
         mOTRowBO:=mrows.AddNewObject;
         mOTRowBO.SetFieldValueAsInteger('RowType',3);
         mOTRowBO.SetFieldValueAsString('Store_ID',mCurrentBO.GetFieldValueAsString('U_Store_ID_3'));
         mOTRowBO.SetFieldValueAsString('StoreCard_ID',mCurrentBO.GetFieldValueAsString('U_StoreCard3_ID'));
         mOTRowBO.SetFieldValueAsString('Division_ID',mCurrentBO.GetFieldValueAsString('Division_ID'));
         mOTRowBO.SetFieldValueAsFloat('quantity',1);
         mOTBO.save;
         mOTBO.Free;
      end;}
       mInputParams := TNxParameters.Create;
       try

      //ShowMessage(mReceiptCard.DisplayName);
      mParam := mInputParams.GetOrCreateParam(dtString, 'DocQueue_ID');
      mParam.AsString := '2L10000101';
      mParam := mInputParams.GetOrCreateParam(dtString, 'Firm_ID');
      mParam.AsString := mCurrentBO.GetFieldValueAsString('Firm_ID');

      mImportMan := NxCreateDocumentImportManager(mOS, Class_OutgoingTransfer,Class_IncomingTransfer);
      try
        mImportMan.AddInputDocument(mOutgoingTransfer_ID);
        mImportMan.LoadParams(mInputParams);
       if mImportMan.ExecuteWizard(mSite) then begin
        mImportMan.Execute;
        mImportMan.CheckOutputDocument;
        if Assigned(mImportMan.OutputDocument) then begin
          mImportMan.OutputDocument.SetFieldValueAsString('Firm_ID', mCurrentBO.GetFieldValueAsString('Firm_ID'));
         mImportMan.OutputDocument.save;
          mRelation := mOS.CreateObject(Class_Relation);
         mRelation.New;
         mRelation.SetFieldValueAsString('LEFTSIDE_ID', mCurrentBO.OID);
         mRelation.SetFieldValueAsString('RIGHTSIDE_ID',mImportMan.OutputDocument.OID);
         mRelation.SetFieldValueAsInteger('REL_DEF', 1239);
         mRelation.SetFieldValueAsFloat('NumValue', 1239);
         mRelation.Save;
         mRelation.Free;
        end;
       end;
      finally
        mImportMan.Free;
      end;
    finally
      mInputParams.Free;
    end;



    NxShowSimpleMessage('Dokončeno',mSite);
   end;

end;

begin
end.