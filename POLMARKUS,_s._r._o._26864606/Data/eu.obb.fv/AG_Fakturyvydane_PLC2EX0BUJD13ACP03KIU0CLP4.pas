uses 'eu.obb.fv.ParseData', 'eu.obb.fv.Progress';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import faktur';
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
 mRows:TNxCustomBusinessMonikerCollection;
 mRow:TNxCustomBusinessObject;
 mList:TStringList;
 mopenDLG:TOpenDialog;
 mParams, mParRow : TNxParameters;
 i, j, k:integer;
 mFirm_ID:String;
 mNew:Boolean;
 mGRows : TMultiGrid;
 mXMLHead:TNxScriptingXMLWrapper;
 {doklad','var_symbol','datum','zbyva_uhradit','mena','mena_zbyva','splatnost','ic','stredisko}
begin
 mSite:=TComponent(sender).DynSite;
 mOS:=msite.BaseObjectSpace;
  if index=0 then begin
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      try
       mXMLHead:=TNxScriptingXMLWrapper.create;
       mXMLHead.loadFromFile(mOpenDlg.FileName);
       ProgressInit(mSite, 'Import faktur...', mXMLHead.getElementsCountInArray('Invoice')-1);
       for i:=0 to mXMLHead.getElementsCountInArray('Invoice')-1 do begin
         mSMBO:=mOS.CreateObject(Class_IssuedInvoice);
         mSMBO.New;
         mSMBO.Prefill;
         mSMBO.SetFieldValueAsString('DocQueue_ID',mXMLHead.getElementAsString('Invoice['+inttostr(i)+'].DocQueue_ID'));
         mSMBO.SetFieldValueAsString('BankAccount_ID',mXMLHead.getElementAsString('Invoice['+inttostr(i)+'].BankAccount_ID'));
         mSMBO.SetFieldValueAsString('TransportationType_ID',mXMLHead.getElementAsString('Invoice['+inttostr(i)+'].TransportationType_ID'));
         mSMBO.SetFieldValueAsString('PaymentType_ID',mXMLHead.getElementAsString('Invoice['+inttostr(i)+'].PaymentType_ID'));
         mSMBO.SetFieldValueAsString('StoreDocQueue_ID',mXMLHead.getElementAsString('Invoice['+inttostr(i)+'].StoreDocQueue_ID'));
         mSMBO.SetFieldValueAsString('Firm_ID',GetFirm_ID(mos,mXMLHead.getElementAsString('Invoice['+inttostr(i)+'].FirmOrgIdentNumber')));
         mSMBO.SetFieldValueAsDateTime('DocDate$Date',mXMLHead.getElementAsDateTime('Invoice['+inttostr(i)+'].DocDate'));
         mSMBO.SetFieldValueAsDateTime('DueDate$Date',mXMLHead.getElementAsDateTime('Invoice['+inttostr(i)+'].DueDate'));
         mSMBO.SetFieldValueAsDateTime('VatDate$Date',mXMLHead.getElementAsDateTime('Invoice['+inttostr(i)+'].VatDate'));
         mSMBO.SetFieldValueAsInteger('Ordnumber',mXMLHead.getElementAsInteger('Invoice['+inttostr(i)+'].Ordnumber'));
         mSMBO.SetFieldValueAsString('VarSymbol',mXMLHead.getElementAsString('Invoice['+inttostr(i)+'].VarSymbol'));
         if (mXMLHead.getElementAsString('Invoice['+inttostr(i)+'].RowDiscount')='Ano') then mSMBO.SetFieldValueAsBoolean('IsRowDiscount',True);
         mRows:=mSMBO.GetCollectionMonikerForFieldCode(mSMBO.GetFieldCode('Rows'));
         for j:=0 to  mXMLHead.getElementsCountInArray('Invoice['+inttostr(i)+'].Rows.Row')-1 do begin
           mRow:=mrows.AddNewObject;
           mRow.SetFieldValueAsInteger('RowType',mXMLHead.getElementAsInteger('Invoice['+inttostr(i)+'].Rows.Row['+inttostr(j)+'].RowType'));
           mRow.SetFieldValueAsString('Store_ID',mXMLHead.getElementAsString('Invoice['+inttostr(i)+'].Rows.Row['+inttostr(j)+'].Store_ID'));
           mRow.SetFieldValueAsString('StoreCard_ID',mXMLHead.getElementAsString('Invoice['+inttostr(i)+'].Rows.Row['+inttostr(j)+'].StoreCard_ID'));
           mRow.SetFieldValueAsFloat('Quantity',mXMLHead.getElementAsFloat('Invoice['+inttostr(i)+'].Rows.Row['+inttostr(j)+'].Quantity'));
           mRow.SetFieldValueAsString('Qunit',mXMLHead.getElementAsString('Invoice['+inttostr(i)+'].Rows.Row['+inttostr(j)+'].Qunit'));
           mRow.SetFieldValueAsFloat('RowDiscount',mXMLHead.getElementAsFloat('Invoice['+inttostr(i)+'].Rows.Row['+inttostr(j)+'].RowDiscount'));
           mRow.SetFieldValueAsString('Division_ID',mXMLHead.getElementAsString('Invoice['+inttostr(i)+'].Rows.Row['+inttostr(j)+'].Division_ID'));
           mRow.SetFieldValueAsString('BusTransaction_ID',mXMLHead.getElementAsString('Invoice['+inttostr(i)+'].Rows.Row['+inttostr(j)+'].BusTransaction_ID'));

         end;
         mSMBO.Save;
         mSMBO.Free;
         ProgressSetPos(i+1);
          end;
       ProgressDispose();
      finally
      end;
    end;
  finally
  end;
  end;

end;
begin
end.