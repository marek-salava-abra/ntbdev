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
  mAction.Items.Add('Doplňkové');
  mAction.Items.Add('ReverseCharge');
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @VATIndexes;
end;

Procedure VATIndexes(sender:TComponent;index:integer;);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mList:TStringList;
 mBO:TNxCustomBusinessObject;
 i,j,k, l:integer;
 mOpenDlg:TOpenDialog;
 mTempStr:string;
 mID, mCode, mTariff, mIncome, mDescription, mVATRate_ID, mAllowanceVATIndex_ID, mReverseVATIndex_ID, mIsCommon, mIsAllowance, mIsReverse:string;
begin
  mSite:=TComponent(sender).BusRollSite;
  mOS:=mSite.BaseObjectSpace;
  mOpenDlg := TOpenDialog.Create(Sender);
  if mOpenDlg.Execute then begin
    mList:=TStringList.Create;
    mlist.LoadFromFile(mOpenDlg.FileName);
    if mlist.count>0 then begin
     for i:=1 to mlist.count-1 do begin
       mTempStr:=mlist.Strings[i];
        mID:=NxTrapStrTrim(mTempStr, ';');
        mCode:=NxTrapStrTrim(mTempStr, ';');
        mTariff:=NxTrapStrTrim(mTempStr, ';');
        mIncome:=NxTrapStrTrim(mTempStr, ';');
        mDescription:=NxTrapStrTrim(mTempStr, ';');
        mVATRate_ID:=NxTrapStrTrim(mTempStr, ';');
        mAllowanceVATIndex_ID:=NxTrapStrTrim(mTempStr, ';');
        mReverseVATIndex_ID:=NxTrapStrTrim(mTempStr, ';');
        mIsCommon:=NxTrapStrTrim(mTempStr, ';');
        mIsAllowance:=NxTrapStrTrim(mTempStr, ';');
        mIsReverse:=NxTrapStrTrim(mTempStr, ';');
        mVATRate_ID:=mOS.SQLSelectFirstAsString('Select id from vatrates where country_id=''00000SK000'' and tariff='+mTariff,'');
        if index=0 then begin
          if NxIsEmptyOID(mAllowanceVATIndex_ID) then begin
            mBO:=mOS.CreateObject(Class_VATIndex);
            mbo.new;
            mbo.prefill;
            mbo.SetFieldValueAsString('Code',mCode);
            mbo.SetFieldValueAsString('Description',mDescription);
            if mIncome='Áno' then mbo.SetFieldValueAsBoolean('Income',true) else mbo.SetFieldValueAsBoolean('Income',false);
            mbo.SetFieldValueAsString('VATRate_ID',mVATRate_ID);
            mbo.SetFieldValueAsString('X_SKID',Mid);
            if mIsAllowance='Áno' then mbo.SetFieldValueAsBoolean('IsAllowance',true) else mbo.SetFieldValueAsBoolean('IsAllowance',false);
            if mIsReverse='Áno' then mbo.SetFieldValueAsBoolean('IsReverse',true) else mbo.SetFieldValueAsBoolean('IsReverse',false);
            mbo.save;
            mbo.free;

          end;
        end;
        if index=1 then begin
          if not(NxIsEmptyOID(mAllowanceVATIndex_ID)) then begin
            mBO:=mOS.CreateObject(Class_VATIndex);
            mbo.new;
            mbo.prefill;
            mbo.SetFieldValueAsString('Code',mCode);
            mbo.SetFieldValueAsString('Description',mDescription);
            if mIncome='Áno' then mbo.SetFieldValueAsBoolean('Income',true) else mbo.SetFieldValueAsBoolean('Income',false);
            mbo.SetFieldValueAsString('VATRate_ID',mVATRate_ID);
            mbo.SetFieldValueAsString('X_SKID',Mid);
            mBO.SetFieldValueAsString('AllowanceVATIndex_ID',mos.SQLSelectFirstAsString('Select id from vatindexes where X_SKID='+QuotedStr(mAllowanceVATIndex_ID),''));
            if mIsAllowance='Áno' then mbo.SetFieldValueAsBoolean('IsAllowance',true) else mbo.SetFieldValueAsBoolean('IsAllowance',false);
            mbo.save;
            mbo.free;

          end;
        end;
         if index=2 then begin
          if not(NxIsEmptyOID(mReverseVATIndex_ID)) then begin
            mBO:=mOS.CreateObject(Class_VATIndex);
            mbo.new;
            mbo.prefill;
            mbo.SetFieldValueAsString('Code',mCode);
            mbo.SetFieldValueAsString('Description',mDescription);
            if mIncome='Áno' then mbo.SetFieldValueAsBoolean('Income',true) else mbo.SetFieldValueAsBoolean('Income',false);
            mbo.SetFieldValueAsString('VATRate_ID',mVATRate_ID);
            mbo.SetFieldValueAsString('X_SKID',Mid);
            mBO.SetFieldValueAsString('ReverseVATIndex_ID',mos.SQLSelectFirstAsString('Select id from vatindexes where X_SKID='+QuotedStr(mReverseVATIndex_ID),''));
            if mIsAllowance='Áno' then mbo.SetFieldValueAsBoolean('IsAllowance',true) else mbo.SetFieldValueAsBoolean('IsAllowance',false);
            if mIsReverse='Áno' then mbo.SetFieldValueAsBoolean('IsReverse',true) else mbo.SetFieldValueAsBoolean('IsReverse',false);
            mbo.save;
            mbo.free;

          end;
        end;
     end;
    end;
  end;
end;


begin
end.