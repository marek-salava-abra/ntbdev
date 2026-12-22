procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Category := 'tabList';
  mAction.Caption := 'AKCE';
  mAction.OnExecute := @Akce;
end;

Procedure Akce(Sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mBO:TNxCustomBusinessObject;
 mDivision_ID, mBusOrder_ID, mBusTransaction_ID, mBusProject_ID, mAccPreset_ID:string;
 mBugList:TStringList;
 mNewList:TObjectList;
begin
  mSite:=TComponent(Sender).DynSite;
  mOS:=TDynSiteForm(mSite).BaseObjectSpace;
  mAccPreset_ID:='1000000000';
  mBO:=mOS.CreateObject(Class_IssuedInvoice);
  mBO.Load('70YZ200101',nil);
  mDivision_ID:=mOS.SQLSelectFirstAsString('Select max(division_ID) from issuedinvoices2 where parent_id='+QuotedStr(mbo.OID),'');
  mBusOrder_ID:=mOS.SQLSelectFirstAsString('Select max(BusOrder_ID) from issuedinvoices2 where parent_id='+QuotedStr(mbo.OID),'');
  mBusTransaction_ID:=mOS.SQLSelectFirstAsString('Select max(BusTransaction_ID) from issuedinvoices2 where parent_id='+QuotedStr(mbo.OID),'');
  mBusProject_ID:=mOS.SQLSelectFirstAsString('Select max(BusProject_ID) from issuedinvoices2 where parent_id='+QuotedStr(mbo.OID),'');
  mNewList:=TObjectList.Create;
  mBugList:=TStringList.Create;
  CFxExchangeDifferences.CreateDiff(mbo,Date,'E000000101',mDivision_ID,
             mBusOrder_ID, mBusTransaction_ID, mBusProject_ID, mAccPreset_ID, True,False,False, mBugList, mNewList);
  NxShowSimpleMessage(TNxCustomBusinessObject(mNewList.Items[0]).DisplayName,msite)
end;

begin
end.