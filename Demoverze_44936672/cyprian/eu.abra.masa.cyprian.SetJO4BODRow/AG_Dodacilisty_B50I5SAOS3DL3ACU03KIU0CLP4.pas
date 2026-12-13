uses '.fce';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.name := 'actNahovno';
  mAction.Caption := '## Výrobní příkaz ##';
  mAction.Hint := 'dle naskenovaného řetězce doplní data do DL';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @SetVYP;
  mAction.OnUpdate := @OnUpdate;
  mAction.ShortCut:= TextToShortCut('Ctrl+Q');
end;

procedure OnUpdate(Sender: TObject);
var
  mSite: TDynSiteForm;
begin
  mSite := TDynSiteForm(TComponent(Sender).Site);
  TBasicAction(Sender).Enabled := mSite.Edit;
end;

Procedure SetVYP(Sender:tcomponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mVYPString, mDQCode, mOrdNumber, mPeriodCode, mVyp_ID:string;
 mDataset: TNxCustomObjectDataSet;
 mControl:TControl;
 mRowBO, mJobOrderBO:TNxCustomBusinessObject;
 mMGrid:TMultiGrid;
 i, mColIndex, mRowIndex:integer;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 if GetVypString(mSite, mVYPString) then begin
   if (NxSearch(mVYPString,'-',[srall],0)>0) and (NxSearch(mVYPString,'/',[srall],0)>0) then begin
     mDQCode:=NxTrapStrTrim(mVYPString,'-');
     mOrdNumber:=NxTrapStrTrim(mVYPString,'/');
     mPeriodCode:=NxTrapStrTrim(mVYPString,'/');
     mVyp_ID:=mOS.SQLSelectFirstAsString('Select jo.id from plmjoborders jo left join periods p on p.id=jo.period_id '+
                                         'left join docqueues dq on dq.id=jo.docqueue_id where dq.code='+QuotedStr(mDQCode)+
                                         ' and p.code='+QuotedStr(mPeriodCode)+' and jo.ordnumber='+mOrdNumber,'');
   end else begin
     mVyp_ID:=mOS.SQLSelectFirstAsString('Select id from plmjoborders where id='+QuotedStr(mVYPString));
   end;
   if not(NxIsEmptyOID(mVyp_ID)) then begin
     mJobOrderBO:=mOS.CreateObject(Class_PLMJobOrder);
     mJobOrderBO.load(mVyp_ID,nil);
     mControl:= mSite.FindChildControl('tabRows.grdRows');
     mDataset := TNxRowsObjectDataSet(TMultiGrid(mControl).DataSource.DataSet);
     if Assigned(mDataset) then begin
       mDataSet.DisableControls;
           mRowBO:=mDataset.CreateBusinessObject;
           mRowBO.prefill;
           mRowBO.SetFieldValueAsInteger('RowType',3);
           mRowBO.SetFieldValueAsString('Store_ID', mJobOrderBO.GetFieldValueAsString('Store_ID'));
           mRowBO.SetFieldValueAsString('StoreCard_ID', mJobOrderBO.GetFieldValueAsString('StoreCard_ID'));
           mRowBo.SetFieldValueAsString('Division_ID', mJobOrderBO.GetFieldValueAsString('Division_ID'));
           mRowBo.SetFieldValueAsString('BusOrder_ID', mJobOrderBO.GetFieldValueAsString('BusOrder_ID'));
           mRowbo.SetFieldValueAsString('U_identifikator', mJobOrderBO.GetFieldValueAsString('U_identifikator'));
           mRowbo.SetFieldValueAsString('U_VYP_Number', mJobOrderBO.DisplayName);
           mRowbo.SetFieldValueAsString('U_VYP_ID', mJobOrderBO.OID);
       TDynSiteForm(mSite).ActiveDataSet.UpdateFields; //Aby se o změně dozvěděl hlavičkový dataset
       mDataset.RefreshAndRestoreLastSelectedItem;
       mDataSet.EnableControls;
       TDataSet(mDataset).Last;
       mDataset.FocusControl('Quantity');
     end;
     mJobOrderBO.free;
   end else begin
     NxShowSimpleMessage('Nepovedlo se dohledat výrobní příkaz dle zadaného řetězce '+mVYPString,mSite);
   end;
 end;
end;

begin
end.