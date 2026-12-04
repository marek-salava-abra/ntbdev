procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
  i : integer;
begin

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '+ Reklamace dodavateli';
  mAction.Hint := 'Založí reklamační aktivitu z aktuálního řádku';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @CreateRD;
    //mAction.OnUpdate := @ImportOnUpdate;

end;

// složka sejně jako ve skriptu eu.vpo.createfolder

Procedure CreateRD(sender:tcomponent);
var
 mSite:TSiteForm;
 mBO, mRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mGRows:TMultiGrid;
 mList:TStringList;
 mParams2: TNxParameters;
 mTemplates: TNxParameters;
begin
     msite:=TComponent(sender).DynSite;
     mBO:=TDynSiteForm(msite).CurrentObject;
     mRows:=mbo.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
     mGRows :=  TMultiGrid(TWinControl(msite.FindChildControl('tabRows')).FindChildControl('grdRows'));
     mList:=TStringList.create;
     if Assigned(mGRows) then mGRows.FillListFromSelectedRows_1(mlist);
     //NxShowSimpleMessage(IntToStr(mlist.count),msite);
     if mlist.count=1 then begin
     mRowBO:=mbo.ObjectSpace.CreateObject(Class_IssuedOrderRow);
     mrowbo.Load(mlist.strings[0],nil);
       if NxMessageBox('Dotaz','Přejete vytvořit reklamaci pro '+mRowBO.GetFieldValueAsString('StoreCard_ID.Name')+'?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
           mParams2 := TNxParameters.Create;
           mTemplates := mParams2.NewFromDataType(dtList, 'TemplateParams').AsList;
           mTemplates.NewFromDataType(dtString, 'BusOrder_ID').AsString:=mRowBO.GetFieldValueAsString('BusOrder_ID');
           if not(NxIsEmptyOID(mRowBO.GetFieldValueAsString('BusOrder_ID.Division_ID'))) then
           mTemplates.NewFromDataType(dtString, 'Division_id').AsString:=mRowBO.GetFieldValueAsString('BusOrder_ID.Division_id') else
           mTemplates.NewFromDataType(dtString, 'Division_id').AsString:=('V000000101');
           mTemplates.NewFromDataType(dtString, 'Firm_ID').AsString:=mRowBO.GetFieldValueAsString('Parent_ID.Firm_ID');
           mTemplates.NewFromDataType(dtString, 'ActivityType_ID').AsString:='1100000101';
           mTemplates.NewFromDataType(dtString, 'ActQueue_ID').AsString:='1900000101';
           mTemplates.NewFromDataType(dtString, 'Subject').AsString:='Reklamace k '+mbo.DisplayName;
           mTemplates.NewFromDataType(dtString, 'Description').AsString:='Dobrý den, reklamujeme Vám tímto díl - materiál '+mRowBO.GetFieldValueAsString('StoreCard_ID.Code')+' '+mRowBO.GetFieldValueAsString('StoreCard_ID.Name')+ ' z naší objednávky '+Mbo.DisplayName;
           msite.ShowDynForm('OYC0P3TDDY1ORIJO2SKTP2KZKG', mParams2, Nil, False, 'DoNewOnly');
           mParams2.Free;
       end;
    end;
end;

begin
end.