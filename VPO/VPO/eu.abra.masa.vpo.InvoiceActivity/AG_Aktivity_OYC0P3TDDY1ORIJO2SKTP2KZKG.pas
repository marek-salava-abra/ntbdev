procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mMAction: TMultiAction;
  mUser_ID:string;
  mUserBO:TNxCustomBusinessObject;
begin
  mUser_ID:=NxGetActualUserID(TDynSiteForm(self).BaseObjectSpace);
  mUserBO:=self.BaseObjectSpace.CreateObject(Class_SecurityUser);
  mUserBO.Load(mUser_ID,nil);
  if mUserBO.GetFieldValueAsBoolean('U_FP_mont_aktivity') then begin
    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := '##Vytvoř fakturu přijatou##';
    mAction.Hint := 'Vytvoří novou fakturu přijatou na montážní práce';
    mAction.Category := 'tabList';
    mAction.OnExecute := @CreateRI;
  end;
end;

Procedure CreateRI(Sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 i,j,k:integer;
 mActivityBO, mRIBO, mRIRowBO, mRelMOPRBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mList, mActList:TStringList;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 mActList:=TStringList.Create;
 TDynSiteForm(mSite).List.GetSelectedId(mActList);
 if mActList.count>0 then begin
  for j:=0 to mActList.count-1 do begin
   mList:=TStringList.Create;
   mActivityBO:=mOS.CreateObject(Class_CRMActivity);
   mActivityBO.Load(mActList.Strings[j],nil);
   mOS.SQLSelect('Select id from defrolldata where X_Activity_ID='+QuotedStr(mActivityBO.OID)+' and clsid='+QuotedStr(Class_BOCrmToMOPR),mList);
   if mList.Count>0 then begin
     if j=0 then begin
       mRIBO:=mOS.CreateObject(Class_ReceivedInvoice);
       mRIBO.New;
       mRIBO.Prefill;
       mRIBO.SetFieldValueAsString('Description', 'Montáže');
       mRIBO.SetFieldValueAsBoolean('IsReverseChargeDeclared',true);
       mRows:=mRIBO.GetLoadedCollectionMonikerForFieldCode(mRIBO.GetFieldCode('Rows'));
     end;
     for i:=0 to mlist.Count-1 do begin
       mRelMOPRBO:=MOs.CreateObject(Class_BOCrmToMOPR);
       mRelMOPRBO.Load(mList.Strings[i],nil);
       if not(mRelMOPRBO.GetFieldValueAsFloat('U_Price')+mRelMOPRBO.GetFieldValueAsFloat('U_CorrPrice')=0) then begin
         mRIRowBO:=mRows.AddNewObject;
         mRIRowBO.prefill;
         mRIRowBO.SetFieldValueAsString('Division_ID', mActivityBO.GetFieldValueAsString('Division_ID'));
         mRIRowBO.SetFieldValueAsString('BusOrder_ID', mActivityBO.GetFieldValueAsString('BusOrder_ID'));
         mRiRowBO.SetFieldValueAsFloat('TAmountWithoutVAT',mRelMOPRBO.GetFieldValueAsFloat('U_Price')+mRelMOPRBO.GetFieldValueAsFloat('U_CorrPrice'));
         mRIRowBO.SetFieldValueAsString('ExpenseType_ID', mRelMOPRBO.GetFieldValueAsString('X_MOPR_ID.X_ExpenseType'));
         mRIRowBO.SetFieldValueAsString('Text', mRelMOPRBO.GetFieldValueAsString('X_MOPR_ID.Name'));
       end;
     end;
   end;
   mActivityBO.free;
   mlist.free;
  end;
  if mRows.Count>0 then
   TDynSiteForm(mSite).ShowDynFormWithNewDocument(Site_ReceivedInvoices,NxCreateContext(mOS),mRIBO,mSite);
 end;
end;

begin
end.