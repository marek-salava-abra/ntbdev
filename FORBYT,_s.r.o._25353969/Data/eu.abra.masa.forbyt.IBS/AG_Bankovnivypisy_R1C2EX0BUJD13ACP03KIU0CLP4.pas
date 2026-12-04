procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
  i : integer;
  mUser:TNxCustomBusinessObject;
begin
  mUser:=Self.BaseObjectSpace.CreateObject(Class_SecurityUser);
  mUser.load(NxGetActualUserID(self.BaseObjectSpace),nil);

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import GoPay';
  mAction.Hint := 'Naimportuje data z GoPay';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @ImportGoPay;
end;

Procedure ImportGoPay(Sender:TComponent);
var
 mSite:TSiteForm;
 mFileName, mStoreCard_ID:string;
 mOpenDlg:TOpenDialog;
 mOS:TNxCustomObjectSpace;
 mXMLHead:TNxScriptingXMLWrapper;
 i,j:integer;
 mControl: TControl;
 mDataset: TNxRowsObjectDataSet;
 mRowBO, mBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mNotFoundList:TStringList;
 mMessage:string;
 mStore_ID, mDocQueue_id, mCurrency_ID:string;
begin
 mSite:=TComponent(sender).DynSite;
 mNotFoundList:=TStringList.create;
 mOS:=mSite.BaseObjectSpace;
 if not(TDynSiteForm(mSite).Edit) then begin
        NxShowSimpleMessage('Nejste ve stavu editace, soubor nepůjde naimportovat.',mSite);
        exit;
 end;
 mOpenDlg := TOpenDialog.Create(Sender);
 mOpenDlg.Title := 'Import dat z GoPay';
 mOpenDlg.Filter := 'Soubory XML (*.xml)| *.xml';
 if mOpenDlg.Execute then begin
    mXMLHead:=TNxScriptingXMLWrapper.Create;
    mXMLHead.loadFromFile(mOpenDlg.FileName);
    mBO:=TDynSiteForm(mSite).CurrentObject;
    mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
    for j:=0 to mRows.count-1 do begin
      mrows.BusinessObject[j].MarkForDelete;
    end;
    mControl:= mSite.FindChildControl('tabRows.grdRows');
    mDataset := TNxRowsObjectDataSet(TMultiGrid(mControl).DataSource.DataSet);
    if Assigned(mDataset) then begin
          mDataSet.DisableControls;
          mbo.SetFieldValueAsString('ExternalNumber',mXMLHead.getAttributeValue('','variableSymbol'));
          if mXMLHead.getElementsCountInArray('paymentChannel')>0 then begin
            for i:=0 to mXMLHead.getElementsCountInArray('paymentChannel')-1 do begin
              for j:=0 to mXMLHead.getElementsCountInArray('paymentChannel['+IntToStr(i)+'].movements.movement')-1 do begin
                 if j=0 then begin
                   mRowBO:=mDataset.CreateBusinessObject;
                   mRowBO.Prefill;
                   mRowBO.SetFieldValueAsBoolean('Credit',false);
                   mRowBO.SetFieldValueAsFloat('Amount',NxIBStrToFloat(mXMLHead.getAttributeValue('paymentChannel['+IntToStr(i)+']','totalFee')));
                   mRowBO.SetFieldValueAsString('Text', mXMLHead.getAttributeValue('paymentChannel['+IntToStr(i)+']','type'));
                   mRowBO.SetFieldValueAsString('Division_ID','7200000101');
                   mRowBO.SetFieldValueAsString('Firm_ID','T210000102');
                   mRowBO.SetFieldValueAsDateTime('DocDate$DATE',CFxDate.StrToDateEx(mXMLHead.getAttributeValue('paymentChannel['+IntToStr(i)+'].movements.movement['+IntToStr(j)+']','datePerformed'),'dd.mm.yyyy','.'));
                   mRowBO.SetFieldValueAsString('AccPresetDef_ID','W101000000');
                 end;
                 mRowBO:=mDataset.CreateBusinessObject;
                 mRowBO.Prefill;
                 mRowBO.SetFieldValueAsBoolean('Credit',True);
                 mRowBO.SetFieldValueAsString('VarSymbol',mXMLHead.getAttributeValue('paymentChannel['+IntToStr(i)+'].movements.movement['+IntToStr(j)+']','orderId'));
                 mRowBO.SetFieldValueAsFloat('Amount',NxIBStrToFloat(mXMLHead.getAttributeValue('paymentChannel['+IntToStr(i)+'].movements.movement['+IntToStr(j)+']','amount')));
                 if NxIsEmptyOID(mRowBO.GetFieldValueAsString('Division_ID')) then
                  mRowBO.SetFieldValueAsString('Division_ID',mbo.GetFieldValueAsString('BankAccount_ID.Division_ID')); //AAA1000000
                 if NxIsEmptyOID(mRowBO.GetFieldValueAsString('Firm_ID')) then
                  mRowBO.SetFieldValueAsString('Firm_ID','T210000102');
                 mRowBO.SetFieldValueAsDateTime('DocDate$DATE',CFxDate.StrToDateEx(mXMLHead.getAttributeValue('paymentChannel['+IntToStr(i)+'].movements.movement['+IntToStr(j)+']','datePerformed'),'dd.mm.yyyy','.'));
              end;
            end;
          end;
          if mXMLHead.getElementsCountInArray('storno')>0 then begin
             for i:=0 to mXMLHead.getElementsCountInArray('storno')-1 do begin
               for j:=0 to mXMLHead.getElementsCountInArray('storno['+IntToStr(i)+'].stornoMovement')-1 do begin
                 mRowBO:=mDataset.CreateBusinessObject;
                 mRowBO.Prefill;
                 mRowBO.SetFieldValueAsBoolean('Credit',True);
                 mRowBO.SetFieldValueAsString('VarSymbol',mXMLHead.getAttributeValue('storno['+IntToStr(i)+'].stornoMovement['+IntToStr(j)+']','orderId'));
                 mRowBO.SetFieldValueAsFloat('Amount',NxIBStrToFloat(mXMLHead.getAttributeValue('storno['+IntToStr(i)+'].stornoMovement['+IntToStr(j)+']','amount')));
                 if NxIsEmptyOID(mRowBO.GetFieldValueAsString('Division_ID')) then
                  mRowBO.SetFieldValueAsString('Division_ID',mbo.GetFieldValueAsString('BankAccount_ID.Division_ID')); //AAA1000000
                 if NxIsEmptyOID(mRowBO.GetFieldValueAsString('Firm_ID')) then
                  mRowBO.SetFieldValueAsString('Firm_ID','T210000102');
                 mRowBO.SetFieldValueAsDateTime('DocDate$DATE',CFxDate.StrToDateEx(mXMLHead.getAttributeValue('storno['+IntToStr(i)+'].stornoMovement['+IntToStr(j)+']','datePerformed'),'dd.mm.yyyy','.'));
               end;
             end;
          end;
    end;
    TDynSiteForm(mSite).ActiveDataSet.UpdateFields; //Aby se o změně dozvěděl hlavičkový dataset
    mDataset.RefreshAndRestoreLastSelectedItem;
    mDataSet.EnableControls;
 end;
 //mNotFoundList.free;
end;




begin
end.