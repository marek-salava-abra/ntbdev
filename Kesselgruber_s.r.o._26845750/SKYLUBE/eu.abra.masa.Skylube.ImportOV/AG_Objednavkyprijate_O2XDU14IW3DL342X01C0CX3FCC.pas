uses 'eu.abra.masa.Skylube.ImportOV.fce';

procedure InitSite_Hook(Self: TSiteForm);

var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.Name := 'ImportOV';
  mAction.Caption := 'Import OV Kesselgruber';
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Category := 'tablist';
  mAction.Hint := 'Naimportuje objednávku';
  mAction.OnExecute := @ImportOV;

end;

Procedure importOV(sender:TComponent);
var
 mSite:TSiteForm;
 mOpenDlg:TOpenDialog;
 mXMLHead:TNxScriptingXMLWrapper;
 i,j, k:integer;
 mOrderBO, mOrderRowBO, mStoreCardBO, mBusOrderBO, mUnitBO:TNxCustomBusinessObject;
 mRows, mUnits:TNxCustomBusinessMonikerCollection;
 mOS:TNxCustomObjectSpace;
 mFirm_ID, mStoreCard_ID, mBusOrder_ID, mOrder_ID, mStoreCardCategory_ID:String;
 mStoreCardList:TStringList;
 mPrice:Extended;
begin
 mSite:=TComponent(sender).DynSite;
 mOS:=mSite.BaseObjectSpace;
 mOpenDlg := TOpenDialog.Create(Sender);
 mOpenDlg.InitialDir:='d:\AbraGen\_dataexchange\OV_Skylube\';
 mOpenDlg.Filter:='XML objednávky|*.xml';
 mOpenDlg.Options :=[fdoFileMustExist];
 if mOpenDlg.Execute then begin
   try
     mXMLHead := TNxScriptingXMLWrapper.Create;
     mXMLHead.loadFromFile(mOpenDlg.FileName);
     for i:=0 to mXMLHead.getElementsCountInArray('order')-1 do begin
      mStoreCardList:=TStringList.create;
      mFirm_ID:=GetFirm_ID(mOS,mXMLHead.getElementAsString('order['+inttostr(i)+'].OwnOrgIdentNumber'));
      for j:=0 to  mXMLHead.getElementsCountInArray('order['+inttostr(i)+'].rows.row')-1 do begin
      if not(NxIsBlank(mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].StoreCard.Code'))) then begin
         mStoreCard_ID:=GetStoreCard_id(mOS,mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].StoreCard.Code'));
         if NxIsEmptyOID(mStoreCard_ID) then mStoreCardList.Add(mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].StoreCard.Code')+'  '+mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].StoreCard.name'));
       end;
      end;
      if mStoreCardList.count>0 then begin
       NxShowSimpleMessage('Nenalezené položky dle kódu:'+#13#10+#13#10+mStoreCardList.Text+#13#10+#13#10+'Ukončuji.',mSite);
       exit;
      end;
      mOrderBO:=mOS.CreateObject(Class_ReceivedOrder);
      mOrderBO.New;
      mOrderBO.Prefill;
      mOrderBO.SetFieldValueAsString('DocQueue_ID','3200000101');
      mOrderBO.SetFieldValueAsString('Firm_ID',mFirm_ID);
      mOrderBo.SetFieldValueAsString('ExternalNumber',mXMLHead.getElementAsString('order['+inttostr(i)+'].AbraName'));
      mOrderBO.SetFieldValueAsDateTime('X_ExpDate', NxIBStrToFloat(mXMLHead.getElementAsString('order['+inttostr(i)+'].CreatedAt')));
      mRows:=mOrderBO.GetLoadedCollectionMonikerForFieldCode(mOrderBO.GetFieldCode('Rows'));
        for j:=0 to  mXMLHead.getElementsCountInArray('order['+inttostr(i)+'].rows.row')-1 do begin
          mOrderRowBO:=mRows.AddNewObject;
          mOrderRowBO.Prefill;
          mOrderRowBO.SetFieldValueAsInteger('RowType',StrToInt(mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].RowType')));
          mOrderRowBO.SetFieldValueAsString('X_ExtRow_ID',mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].AbraIORow_ID'));
          if mOrderRowBO.GetFieldValueAsInteger('RowType')=0 then begin
           mOrderRowBO.SetFieldValueAsString('Text',mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].text'));
          end;
          if mOrderRowBO.GetFieldValueAsInteger('RowType')=1 then begin
           mOrderRowBO.SetFieldValueAsString('Text',mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].text'));
           mOrderRowBO.SetFieldValueAsString('VatRate_ID','02100X0000');
          end;
          if mOrderRowBO.GetFieldValueAsInteger('RowType')=2 then begin
           mOrderRowBO.SetFieldValueAsString('Text',mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].text'));
           mOrderRowBo.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].Quantity')));
           mOrderRowBo.SetFieldValueAsString('QUnit',mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].QUnit'));
           mOrderRowBO.SetFieldValueAsString('VatRate_ID','02100X0000');
          end;
          if mOrderRowBO.GetFieldValueAsInteger('RowType')=3 then begin
           mOrderRowBO.SetFieldValueAsString('Store_ID','1000000101');
           mStoreCard_ID:=GetStoreCard_id(mOS,mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].StoreCard.Code'));

           mOrderRowBO.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
           mOrderRowBo.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mXMLHead.getElementAsString('order['+inttostr(i)+'].rows.row['+IntToStr(j)+'].Quantity')));
          end;
          mOrderRowBO.SetFieldValueAsString('Division_ID','1000000101');
        end;
      mOrderBO.Save;
      mOrder_ID:=mOrderBO.OID;
      mOrderBO.free;
     end;
   finally
     TDynSiteForm(mSite).RefreshData;
     TDynSiteForm(mSite).ActiveDataSet.SeekID(mOrder_ID);
   end;
   NxCopyFile(mOpenDlg.FileName,NxSearchReplace(mOpenDlg.FileName,'d:\AbraGen\_dataexchange\OV_Skylube','d:\AbraGen\_dataexchange\OV_Skylube\Processed',[srAll]));
   DeleteFile(mOpenDlg.FileName);
 end;
end;

begin
end.