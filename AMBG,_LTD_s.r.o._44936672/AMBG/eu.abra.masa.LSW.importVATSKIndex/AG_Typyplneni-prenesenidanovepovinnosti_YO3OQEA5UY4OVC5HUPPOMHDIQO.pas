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
 mCode, mName, mQunit, mLimitAmount,mLimitGroup,mVATCheckReportKind:string;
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
        mCode:=NxTrapStrTrim(mTempStr, ';');
        mName:=NxTrapStrTrim(mTempStr, ';');
        mQunit:=NxTrapStrTrim(mTempStr, ';');
        mLimitAmount:=NxTrapStrTrim(mTempStr, ';');
        mLimitGroup:=NxTrapStrTrim(mTempStr, ';');
        mVATCheckReportKind:=NxTrapStrTrim(mTempStr, ';');
        if index=0 then begin

            mBO:=mOS.CreateObject(Class_DRCArticle);
            mbo.new;
            mbo.prefill;
            mbo.SetFieldValueAsString('Code',mCode);
            mbo.SetFieldValueAsString('name',mName);
            mBO.SetFieldValueAsString('Country_ID','00000SK000');
            mBO.SetFieldValueAsString('QUnit',mQunit);
            mBO.SetFieldValueAsInteger('VATCheckReportKind',StrToInt(mVATCheckReportKind));
            mbo.SetFieldValueAsFloat('LimitAmount',NxIBStrToFloat(mLimitAmount));
            mBO.SetFieldValueAsString('LimitGroup',mLimitGroup);
            mbo.save;
            mbo.free;

        end;

     end;
    end;
  end;
end;


begin
end.