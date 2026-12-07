procedure InitSite_Hook(Self: TSiteForm);
var
  mAct, mAct2: TBasicAction;
  mAlist:TActionList;
  i:Integer;
begin
  mAlist:=self.GetMainActionList;
  mAct := Self.GetNewAction;
  mAct.Caption := 'Import SC';
  mAct.Category := 'tabList';
  mAct.OnExecute := @ImportEAN;
end;

Procedure ImportEAN(sender:TComponent);
var
 mSite:TSiteForm;
 i,j:integer;
 mList, mNotFoundList:TStringList;
 mOpenDlg:TOpenDialog;
 mOS:TNxCustomObjectSpace;
 mTempStr, mStoreCard_ID, mUnit_ID:String;
 mSCBO, mUnitBO:TNxCustomBusinessObject;
 mUnits:TNxCustomBusinessMonikerCollection;
 mProduct_Code, mProduct_Name, mCodeSO, mEan, mVolume, mWeight:string;
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:=mSite.BaseObjectSpace;
 mList:=tstringlist.create;
 mNotFoundList:=TStringList.create;
 mOpenDlg := TOpenDialog.Create(Sender);
  if mOpenDlg.Execute then begin
    mList.LoadFromFile(mOpenDlg.FileName);
    if mList.Count>0 then begin
       WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
            for i:=1 to mlist.count-1 do begin
             mTempStr:=mlist.Strings[i];
             mProduct_Code:=NxTrapStrTrim(mTempStr,';');
             mProduct_Name:=NxTrapStrTrim(mTempStr,';');
             mCodeSO:=NxTrapStrTrim(mTempStr,';');
             mEan:=NxTrapStrTrim(mTempStr,';');
             mVolume:=NxTrapStrTrim(mTempStr,';');
             mWeight:=NxTrapStrTrim(mTempStr,';');
               mSCBO:=mOS.CreateObject(Class_StoreCard);
               mSCBO.new;
               mscbo.Prefill;
               mSCBO.SetFieldValueAsString('Code',mProduct_Code);
               mscbo.SetFieldValueAsString('Name',mProduct_Name);
               mscbo.SetFieldValueAsString('Specification', mCodeSO);
               mscbo.SetFieldValueAsString('VatRate_ID','02100X0000');
               mscbo.SetFieldValueAsString('StoreCardCategory_ID','1000000101');
               mUnits:=mSCBO.GetLoadedCollectionMonikerForFieldCode(mSCBO.GetFieldCode('StoreUnits'));
               mUnitBO:=mUnits.BusinessObject[0];
               mUnitBO.SetFieldValueAsString('EAN',mEan);
               mUnitBO.SetFieldValueAsFloat('Weight',NxIBStrToFloat(mWeight));
               mUnitBO.SetFieldValueAsFloat('Capacity',NxIBStrToFloat(mVolume));
               mscbo.save;
               mscbo.free;
            WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(mList.Count));
            WaitWin.StepIt;
        end;
           WaitWin.Stop;
           NxShowSimpleMessage(mNotFoundList.DelimitedText,mSite);
    end;
  end;
end;

begin
end.

begin
end.