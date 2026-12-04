procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actChangeMenu';
  mAction.Caption := 'Změní hlavní menu';
  mAction.Hint := 'Zamění hlavní menu za vedlejší na označených kartách';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ChangeMenu;
end;

Procedure ChangeMenu(Sender:tcomponent);
var
 mSite:TSiteForm;
 mList, mSelectedList:TStringList;
 i,j:Integer;
 mBO, mSMLink:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mStoreCard_ID, mStoreMenu_ID, mSMLink_ID:string;
begin
 mSite:=TComponent(Sender).BusRollSite;
 mSelectedList:=TStringList.Create;
 mOS:=TBusRollSiteForm(mSite).BaseObjectSpace;
 TBusRollSiteForm(mSite).List.GetSelectedId(mSelectedList);
 if mSelectedList.count>0 then begin
   if NxMessageBox('Dotaz', 'Přejete si zaměnit menu na '+IntToStr(mSelectedList.Count)+' skladových kartách?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
      WaitWin.StartProgress('Čekejte, prosím ...', '', mSelectedList.Count);
      for i:=0 to mSelectedList.count-1 do begin
         mList:=TStringList.create;
         mOS.SQLSelect('Select StoreMenuItem_ID from storecardmenUITEMLINKS where StoreCard_ID='+QuotedStr(mSelectedList.Strings[i]),mList);
         if mList.Count>0 then begin
           mBO:=mOS.CreateObject(Class_StoreCard);
           mBO.Load(mSelectedList.strings[i],nil);
           mStoreMenu_ID:=mbo.GetFieldValueAsString('StoreMenuItem_ID');
           mStoreCard_ID:=mbo.OID;
           for j:=0 to mList.count-1 do begin
            //NxShowSimpleMessage(mlist.Strings[j],mSite);
            if not(mList.strings[j]=mbo.GetFieldValueAsString('StoreMenuItem_ID')) then mBO.SetFieldValueAsString('StoreMenuItem_ID',mList.strings[j]);
           end;
           mbo.save;
           mbo.free;
           mSMLink_ID:=mOS.SQLSelectFirstAsString('Select id from storecardmenUITEMLINKS where StoreCard_ID='+QuotedStr(mSelectedList.Strings[i])+' and StoreMenuItem_ID='+Quotedstr(mStoreMenu_ID),'');
           if NxIsEmptyOID(mSMLink_ID) then begin
             mSMLink:=mOs.CreateObject(Class_StoreCardMenuItemLink);
             mSMLink.new;
             mSMLink.prefill;
             mSMLink.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
             mSMLink.SetFieldValueAsString('StoreMenuItem_ID',mStoreMenu_ID);
             mSMLink.save;
             mSMLink.free;
           end;
         end;
         WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(mSelectedList.Count));
         WaitWin.StepIt;
         mList.free;
      end;
     WaitWin.Stop;
   end;
 end;
end;

begin
end.