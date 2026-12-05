procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actSKVATIndexes';
  mAction.Caption := 'SK VAT';
  mAction.Hint := 'data ze slovenska';
  mAction.Items.Add('Výchozí');
  //mAction.Items.Add('Doplňkové');
  //mAction.Items.Add('ReverseCharge');
  mAction.Category := 'tabDetail';
  mAction.OnExecuteItem := @VATDefinitions;
end;

Procedure VATDefinitions(sender:TComponent;index:integer;);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mList:TStringList;
 mBO:TNxCustomBusinessObject;
 i,j,k, l:integer;
 mOpenDlg:TOpenDialog;
 mControl: TControl;
 mDataset: TNxRowsObjectDataSet;
 mRow: TNxCustomBusinessObject;
 mTempStr:string;
 mRows:TNxCustomBusinessMonikerCollection;
 mVATIndex_ID,mVATIndex_ID_Code,mBaseLineNumber,mTaxLineNumber,mVATReportMode,mAllowCorrection,mDescription,mLineNumber:string;
begin
  mSite:=TComponent(sender).BusRollSite;
  mOS:=mSite.BaseObjectSpace;
  mOpenDlg := TOpenDialog.Create(Sender);
  mBO:=TBusRollSiteForm(mSite).CurrentObject;
  mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
  if mOpenDlg.Execute then begin
    mList:=TStringList.Create;
    mlist.LoadFromFile(mOpenDlg.FileName);
     if mlist.count>0 then begin
     for i:=1 to mlist.count-1 do begin
       mTempStr:=mlist.Strings[i];
        mVATIndex_ID_Code:=NxTrapStrTrim(mTempStr, ';');
        mBaseLineNumber:=NxTrapStrTrim(mTempStr, ';');
        mTaxLineNumber:=NxTrapStrTrim(mTempStr, ';');
        mVATReportMode:=NxTrapStrTrim(mTempStr, ';');
        mAllowCorrection:=NxTrapStrTrim(mTempStr, ';');
        mDescription:=NxTrapStrTrim(mTempStr, ';');
        mLineNumber:=NxTrapStrTrim(mTempStr, ';');
        if not(nxisblank(mVATIndex_ID_Code)) then begin
        mVATIndex_ID:=mOS.SQLSelectFirstAsString('Select id from vatindexes where country_id=''00000SK000'' and code='+QuotedStr(mVATIndex_ID_Code),'');
        if (index=0) and not(NxIsEmptyOID(mVATIndex_ID)) then begin
         mRow := mrows.AddNewObject;
         mRow.Prefill;

          mRow.SetFieldValueAsString('VatIndex_ID',mVATIndex_ID);
         mRow.SetFieldValueAsString('BaseLineNumber',mBaseLineNumber);
         mRow.SetFieldValueAsString('TaxLineNumber',mTaxLineNumber);
         mrow.SetFieldValueAsString('VATReportMode',mVATReportMode);
         if mAllowCorrection='Áno' then mrow.SetFieldValueAsBoolean('AllowCorrection',true) else mrow.SetFieldValueAsBoolean('AllowCorrection',false);
         mRow.SetFieldValueAsString('Description',mDescription);
         mRow.SetFieldValueAsString('LineNumber',mLineNumber);
         mbo.save;
        end;
       end;
     end;
    end;
   mbo.save;
  end;
end;


begin
end.