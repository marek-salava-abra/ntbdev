procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
  mUser_ID:string;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Sortimentní skupiny detailu';
  mAction.Items.Add('Sortimentní skupiny Odonto online');
  mAction.Items.Add('Sortimentní skupiny Odonto klinika 1');
  mAction.Items.Add('Sortimentní skupiny Odonto klinika 2');
  mAction.Items.Add('Sortimentní skupiny Odonto Max');
  mAction.Hint := 'není';
  mAction.Category := 'tabDetail';
  mAction.OnExecuteItem := @Import;
end;


procedure Import (sender:TComponent;Index:integer);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mCurrentBO, mDiscountBO:TNxCustomBusinessObject;
 mSQL:String;
 mList, mFirmList:TStringList;
 mCol:TNxCustomBusinessMonikerCollection;
 i,j, k:Integer;
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:= TBusRollSiteForm(mSite).CurrentObject.ObjectSpace;
 if (TBusRollSiteForm(mSite).Edit) then begin
       NxShowSimpleMessage('Jste ve stavu editace, sortimentní slevy nepůjdou vložit.',mSite);
       exit;
    end;
 mFirmList:=TStringList.create;
 TBusRollSiteForm(mSite).list.GetSelectedId(mFirmList);
 if mFirmList.Count>0 then begin
   if NxMessageBox('Dotaz', 'Přejete si opravit '+inttostr(mFirmList.count)+' firem?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
     for k:=0 to mFirmList.count-1 do begin
       mCurrentBO := mOS.CreateObject(Class_Firm);
       mCurrentBO.load(mFirmList.strings[k],nil);
       mSQL:='Select id from StoreAssortmentGroups where hidden=''N'' order by code';
       mList:=TStringList.Create;
       mos.SQLSelect(mSQL,mList);
       mCol:= mCurrentBO.GetLoadedCollectionMonikerForFieldCode(mCurrentBO.GetFieldCode('AssortmentDiscounts'));
       if mCol.count>0 then begin
         for i:=0 to mCol.count-1 do begin
           mCol.BusinessObject[i].MarkForDelete;
         end;
       end;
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
       mCurrentBO.free;
     end;
 end;
 end;
 TBusRollSiteForm(mSite).DataSet.RefreshCurrentItem;
end;

begin
end.