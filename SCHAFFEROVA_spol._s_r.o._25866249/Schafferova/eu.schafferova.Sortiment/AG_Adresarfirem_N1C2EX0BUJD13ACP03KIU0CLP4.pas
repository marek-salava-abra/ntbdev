procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
  mUser_ID:string;
begin
  mUser_ID:=NxGetActualUserID(self.BaseObjectSpace);
  if mUser_ID in ['4W00000101','SUPER00000'] then begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Sortimentní skupiny';
  mAction.Items.Add('Sortimentní skupiny Odonto Online');
  mAction.Items.Add('Sortimentní skupiny Odonto Klinika');
  mAction.Items.Add('Sortimentní skupiny Odonto KOL');
  mAction.Items.Add('Sortimentní skupiny Odonto CICERO');
  mAction.Hint := 'Změní se typ na neskladovou položku';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @Import;
  end;
end;


procedure Import (sender:TComponent;Index:integer);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mCurrentBO, mDiscountBO:TNxCustomBusinessObject;
 mSQL:String;
 mList, mList2:TStringList;
 mCol:TNxCustomBusinessMonikerCollection;
 i,j:Integer;
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:= TBusRollSiteForm(mSite).CurrentObject.ObjectSpace;
 mList2:=TStringList.Create;
 TBusRollSiteForm(mSite).List.GetSelectedId(mList2);
  if NxMessageBox('Dotaz', 'Přejete si opravit '+inttostr(mlist2.count)+' firem?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
     for j:=0 to mList2.count-1 do begin
       WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
       mCurrentBO := mOS.CreateObject(class_firm);
       mCurrentbo.Load(mlist2.Strings[j],nil);
       mSQL:='Select id from StoreAssortmentGroups where hidden=''N'' order by code';
       mList:=TStringList.Create;
       mos.SQLSelect(mSQL,mList);
       mCol:= mCurrentBO.GetLoadedCollectionMonikerForFieldCode(mCurrentBO.GetFieldCode('AssortmentDiscounts'));
       if mCol.count>0 then begin
         for i:=0 to mCol.count-1 do begin
           mCol.BusinessObject[i].MarkForDelete;
         end;
       end;
       //NxShowSimpleMessage(IntToStr(mlist.Count),mSite);
       if mCol.CountOfNotDeleted=0 then begin
          for i:=0 to mlist.Count-1 do begin
              mDiscountBO:=mCol.AddNewObject;
              mDiscountBO.Prefill;
              mDiscountBO.SetFieldValueAsString('StoreAssortmentGroup_ID', mList.Strings[i]);
              if Index=0 then mDiscountBO.SetFieldValueAsFloat('Discount',mDiscountBO.GetFieldValueAsFloat('StoreAssortmentGroup_ID.X_Sch_Online'));
              if Index=1 then mDiscountBO.SetFieldValueAsFloat('Discount',mDiscountBO.GetFieldValueAsFloat('StoreAssortmentGroup_ID.X_Klinika1'));
              if Index=2 then mDiscountBO.SetFieldValueAsFloat('Discount',mDiscountBO.GetFieldValueAsFloat('StoreAssortmentGroup_ID.X_Klinika2'));
              if Index=3 then mDiscountBO.SetFieldValueAsFloat('Discount',mDiscountBO.GetFieldValueAsFloat('StoreAssortmentGroup_ID.X_Odonto_Max'));
          end;
       end;
       mCurrentBO.save;
       WaitWin.ChangeText(IntToStr(i) + ' / ' + IntToStr(mList.Count));
       WaitWin.StepIt;
       end;
     WaitWin.Stop;
     TBusRollSiteForm(mSite).RefreshData;
     NxShowSimpleMessage('Provedeno',msite);
   end;
end;

begin
end.