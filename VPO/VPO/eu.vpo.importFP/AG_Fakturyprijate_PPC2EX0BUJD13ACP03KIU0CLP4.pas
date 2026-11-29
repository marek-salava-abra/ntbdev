uses 'eu.vpo.importFP.fce';

procedure InitSite_Hook(Self: TSiteForm);

var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  //mAction.Name := 'Import dokladu';
  mAction.Caption := '+ Import FV REA';
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Category := 'tabDetail';
  mAction.Hint := 'Naimportuje XML výstup faktury prací z Realizace';
  mAction.OnExecute := @ImportFP;

end;

Procedure importFP(sender:TComponent);
var
 mSite:TSiteForm;
 mOpenDlg:TOpenDialog;
 mXMLHead:TNxScriptingXMLWrapper;
 i,j:integer;
 mOrderBO, mOrderRowBO, mStoreCardBO, mBusOrderBO, mUnitBO:TNxCustomBusinessObject;
 mRows, mUnits:TNxCustomBusinessMonikerCollection;
 mOS:TNxCustomObjectSpace;
 mFirm_ID, mStoreCard_ID, mBusOrder_ID, mOrder_ID, mStoreCardCategory_ID, mDivision_ID:String;
 mControl: TControl;
 mDataset: TNxRowsObjectDataSet;
begin
 mSite:=TComponent(sender).DynSite;
 mOS:=mSite.BaseObjectSpace;
 if not(TDynSiteForm(mSite).Edit) then begin
    NxShowSimpleMessage('Nejste ve stavu editace, řádky nepůjde vložit.',mSite);
    exit;
  end;
 mOpenDlg := TOpenDialog.Create(Sender);
 mOpenDlg.Filter:='XML faktury|*.xml';
 mOpenDlg.InitialDir:='\\sql02\AbraGen\DataExchange\REA\';
 //mOpenDlg.Options :=[fdoFileMustExist];
 if mOpenDlg.Execute then begin
   try
     mXMLHead := TNxScriptingXMLWrapper.Create;
     mXMLHead.loadFromFile(mOpenDlg.FileName);
     for i:=0 to mXMLHead.getElementsCountInArray('invoice')-1 do begin
      mFirm_ID:=GetFirm_ID(mOS,mXMLHead.getElementAsString('invoice['+inttostr(i)+'].OwnOrgIdentNumber'));
      TDynSiteForm(mSite).CurrentObject.SetFieldValueAsString('Firm_ID',mFirm_ID);
      TDynSiteForm(mSite).CurrentObject.SetFieldValueAsString('ExternalNumber',mXMLHead.getElementAsString('invoice['+inttostr(i)+'].AbraName'));
      TDynSiteForm(mSite).CurrentObject.SetFieldValueAsString('VarSymbol',mXMLHead.getElementAsString('invoice['+inttostr(i)+'].VarSymbol'));
      TDynSiteForm(mSite).CurrentObject.SetFieldValueAsString('DocQueue_ID','2800000101');
      TDynSiteForm(mSite).CurrentObject.SetFieldValueAsString('Description','Montážní práce');
      TDynSiteForm(mSite).CurrentObject.SetFieldValueAsString('AccPresetDef_ID','2000000000');
      TDynSiteForm(mSite).CurrentObject.SetFieldValueAsDateTime('DueDate$Date',mXMLHead.getElementAsDateTime('invoice['+inttostr(i)+'].DueDate'));
      TDynSiteForm(mSite).CurrentObject.SetFieldValueAsDateTime('VatDate$Date',mXMLHead.getElementAsDateTime('invoice['+inttostr(i)+'].VatDate'));
      TDynSiteForm(mSite).CurrentObject.SetFieldValueAsDateTime('VatAdmitDate$Date',mXMLHead.getElementAsDateTime('invoice['+inttostr(i)+'].VatDate'));
      mControl:= mSite.FindChildControl('tabRows.grdRows');
      mDataset := TNxRowsObjectDataSet(TMultiGrid(mControl).DataSource.DataSet);
      if Assigned(mDataset) then begin
        mDataSet.DisableControls;
      //mRows:=mOrderBO.GetLoadedCollectionMonikerForFieldCode(mOrderBO.GetFieldCode('Rows'));
        for j:=0 to  mXMLHead.getElementsCountInArray('Invoice['+inttostr(i)+'].rows.row')-1 do begin
          mOrderRowBO:=mDataset.CreateBusinessObject;
          mOrderRowBO.Prefill;
          if mXMLHead.getElementAsString('invoice['+inttostr(i)+'].rows.row['+IntToStr(j)+'].PDP')='1' then TDynSiteForm(mSite).CurrentObject.SetFieldValueAsBoolean('IsReverseChargeDeclared',True);
          if mXMLHead.getElementAsString('invoice['+inttostr(i)+'].rows.row['+IntToStr(j)+'].PDP')='1' then mOrderRowBO.SetFieldValueAsInteger('VATMode',1);
          mOrderRowBO.SetFieldValueAsString('VatRate_ID',GetVatRate_ID(mOS,mXMLHead.getElementAsString('invoice['+inttostr(i)+'].rows.row['+IntToStr(j)+'].VatRate')));
          mOrderRowBO.SetfieldvalueasFloat('TAmount',NxIBStrToFloat(mXMLHead.getElementAsString('invoice['+inttostr(i)+'].rows.row['+IntToStr(j)+'].TotalPrice')));
          mOrderRowBO.SetFieldValueAsString('BusOrder_ID',GetBusOrder_ID(mOS,AnsiLeftStr(mXMLHead.getElementAsString('invoice['+inttostr(i)+'].rows.row['+IntToStr(j)+'].Text'),7)));
          if not(NxIsEmptyOID(mOrderRowBO.GetFieldValueAsString('BusOrder_ID'))) then begin
            mDivision_ID:=mOS.SQLSelectFirstAsString('select d.stringfieldvalue from crmactivities c left join userdata d on d.id=c.id where c.busorder_id='+QuotedStr(mOrderRowBO.GetFieldValueAsString('BusOrder_ID'))+' and c.actQueue_ID=''1100000101'' and d.fieldcode=2000016','');
             mOrderRowBO.SetFieldValueAsString('Division_ID',mDivision_ID);
            end else begin
            if NxIsEmptyOID(mDivision_ID) then mOrderRowBO.SetFieldValueAsString('Division_ID','1Z20000101');
          end;
          mOrderRowBO.SetFieldValueAsString('Text',mXMLHead.getElementAsString('invoice['+inttostr(i)+'].rows.row['+IntToStr(j)+'].Text'));
          mOrderRowBO.SetFieldValueAsString('X_MOPRCode',mXMLHead.getElementAsString('invoice['+inttostr(i)+'].rows.row['+IntToStr(j)+'].MOPRCode'));
          mOrderRowBo.SetFieldValueAsString('ExpenseType_ID',GetExpenseType_ID(mOS,mXMLHead.getElementAsString('invoice['+inttostr(i)+'].rows.row['+IntToStr(j)+'].MOPRCode')));
          mOrderRowBO.SetFieldValueAsString('DRCArticle_ID','1100000000');
          //
        end;
       end;
       TDynSiteForm(mSite).ActiveDataSet.UpdateFields; //Aby se o změně dozvěděl hlavičkový dataset
       mDataset.RefreshAndRestoreLastSelectedItem;
       mDataSet.EnableControls;
       NxCopyFile(mOpenDlg.FileName,NxSearchReplace(mOpenDlg.FileName,'\\sql02\AbraGen\DataExchange\REA\','\\sql02\AbraGen\DataExchange\REA\Processed\',[srall]));
       DeleteFile(mOpenDlg.FileName);
     end;
   finally
     //TDynSiteForm(mSite).RefreshData;
     //TDynSiteForm(mSite).ActiveDataSet.SeekID(mOrder_ID);
   end;
 end;
end;

function GetVatRate_ID(AOS : TNxCustomObjectSpace; var aTariff:string;) : string;
const
  cSQL = 'SELECT ID FROM VatRates WHERE Tariff=%s ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aTariff]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

begin
end.