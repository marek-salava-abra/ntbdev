procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mUser : TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;

    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := '## Vytvoření objednávky ##';
    mAction.Hint := 'Vytvoří objednávku';
    mAction.Category := 'tabList';
    mAction.OnExecute := @CreateIO;
end;

Procedure CreateIO(sender:tcomponent);
var
 mSite:TSiteForm;
 mList:TStringList;
 mBO, mRowBO, mOrdersGenerationBO:TNxCustomBusinessObject;
 i,j:integer;
 mRows:TNxCustomBusinessMonikerCollection;
 mOS:TNxCustomObjectSpace;
 mFirm_ID:string;
 mDifferentFirm:Boolean;
begin
 mSite:=TComponent(sender).DynSite;
 mList:=TStringList.Create;
 TDynSiteForm(msite).List.GetSelectedId(mList);
 if mlist.count>0 then begin
    mOS:=mSite.BaseObjectSpace;
    if NxMessageBox('Dotaz', 'Přejete si vygenerovat objednávku z označených záznamů?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
        WaitWin.StartProgress('Kontroluji, čekejte ...', '', mList.Count);
         mDifferentFirm:=False;
         for i:=0 to mList.count-1 do begin
           mOrdersGenerationBO:=mOS.CreateObject(Class_OrdersGeneration);
           mOrdersGenerationBO.Load(mList.strings[i],nil);
           if i=0 then mFirm_ID:=mOrdersGenerationBO.GetFieldValueAsString('Firm_ID');
           if i>0 then begin
            if not(mFirm_ID=mOrdersGenerationBO.GetFieldValueAsString('Firm_ID')) and not(mDifferentFirm) then mDifferentFirm:=True;
           end;
           WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(j));
           WaitWin.StepIt;
         end;
       WaitWin.Stop;
       if mDifferentFirm then begin
         NxShowSimpleMessage('Zaznamy nemají stejnou firmu, ukončuji.',mSite);
       end;
       WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
           for i:=0 to mList.count-1 do begin
             mOrdersGenerationBO:=mOS.CreateObject(Class_OrdersGeneration);
             mOrdersGenerationBO.Load(mList.strings[i],nil);
             if i=0 then begin
               mBO:=mOS.CreateObject(Class_IssuedOrder);
               mBO.new;
               mBO.Prefill;
               mBO.SetFieldValueAsString('Firm_ID',mFirm_ID);
               mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
             end;
               mRowBO:=mRows.AddNewObject;
               mRowBO.SetFieldValueAsInteger('RowType',3);
               mRowBO.SetFieldValueAsString('Store_ID',mOrdersGenerationBO.GetFieldValueAsString('Store_ID'));
               mRowBO.SetFieldValueAsString('StoreCard_ID',mOrdersGenerationBO.GetFieldValueAsString('StoreCard_ID'));
               mRowBO.SetFieldValueAsFloat('Quantity',mOrdersGenerationBO.GetFieldValueAsFloat('Quantity'));
               if AnsiLeftStr(mOrdersGenerationBO.GetFieldValueAsString('Store_ID.Code'),3)='205' then
               mRowBO.SetFieldValueAsString('Division_ID','3300000101') else mRowBO.SetFieldValueAsString('Division_ID','1000000102');
               mRowBO.SetFieldValueAsString('BusOrder_ID',mOrdersGenerationBO.GetFieldValueAsString('BusOrder_ID'));
               mRowBO.SetFieldValueAsString('BusProject_ID',mOrdersGenerationBO.GetFieldValueAsString('BusProject_ID'));
               mRowBO.SetFieldValueAsString('BusTransaction_ID',mOrdersGenerationBO.GetFieldValueAsString('BusTransaction_ID'));
               //mRowBO.SetFieldValueAsString('U_OrdersGeneration_ID',mOrdersGenerationBO.OID);
             WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(j));
             WaitWin.StepIt;
           end;
       WaitWin.Stop;
        for i:=0 to mList.count-1 do begin
             mOrdersGenerationBO:=mOS.CreateObject(Class_OrdersGeneration);
             mOrdersGenerationBO.Load(mList.strings[i],nil);
             mOrdersGenerationBO.Delete;
        end;
       TDynSiteForm.ShowDynFormWithNewDocument(Site_IssuedOrders,NxCreateContext_1(mBO),mBO,mSite);
    end;
 end;
end;

begin
end.