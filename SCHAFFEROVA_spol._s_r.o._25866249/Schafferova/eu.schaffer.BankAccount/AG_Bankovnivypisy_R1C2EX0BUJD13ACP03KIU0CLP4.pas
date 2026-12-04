procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
  i : integer;
begin

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Založí účet';
  mAction.ShortCut := TextToShortCut('Ctrl+D'); //16450;
  mAction.Hint := 'Založí k firmě účet';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @ChangeDiscount;
    //mAction.OnUpdate := @ImportOnUpdate;

end;


Procedure ChangeDiscount(sender:Tcomponent);
var
 msite:TSiteForm;
 mGRows:TMultiGrid;
 mList:TStringList;
 mBO, mFirmBO:TNxCustomBusinessObject;
 mRowBO, mBankAccount:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 i, j, k:integer;
 mDiscount:Extended;
 mAccount:String;
 mDataSet:TNxRowsObjectDataSet;
begin
     msite:=TComponent(sender).DynSite;
     mBO:=TDynSiteForm(msite).CurrentObject;
     if Assigned(mbo) then begin
     mGRows :=  TMultiGrid(TWinControl(msite.FindChildControl('tabRows')).FindChildControl('grdRows'));
     if Assigned(mGRows) then mDataSet := TNxRowsObjectDataSet(mGRows.DataSource.DataSet);
             mRowBO:=mDataSet.CurrentObject;

             mAccount:=Copy(mRowBO.GetFieldValueAsString('BankAccount'),0,Length(mRowBO.GetFieldValueAsString('BankAccount'))-4)+'/'+AnsiRightStr(mRowBO.GetFieldValueAsString('BankAccount'),4);
             mAccount:=InputBox('Zadejte číslo','Učet k firmě '+mrowbo.GetFieldValueAsString('Firm_ID.Name'),mAccount,msite);
             if not(NxIsBlank(mAccount)) then begin
                 mList:=tstringlist.Create;
                 msite.BaseObjectSpace.SQLSelect(format('select b.id from FirmBankAccounts b left join firms f on f.id=b.parent_id where b.BankAccount=''%s'' and f.id=''%s'' ',[mAccount,mRowBO.GetFieldValueAsString('Firm_ID')]),mList);
                 if mlist.count=0 then begin
                 mFirmBO:=msite.BaseObjectSpace.CreateObject(Class_Firm);
                 mFirmBO.Load(mRowBO.GetFieldValueAsString('Firm_ID'),nil);
                 mRows:=mFirmBO.GetLoadedCollectionMonikerForFieldCode(mFirmBO.GetFieldCode('Rows'));
                 for k:=0 to mRows.count-1 do begin
                   mRows.BusinessObject[k].SetFieldValueAsInteger('PosIndex',mRows.BusinessObject[k].GetFieldValueAsInteger('Posindex')+1)
                 end;
                 mBankAccount:=mRows.AddNewObject;
                 mBankAccount.prefill;
                 mBankAccount.SetFieldValueAsString('BankAccount',mAccount);
                 mBankAccount.SetFieldValueAsInteger('PosIndex',0);
                 // seřadit kolekci a nově vložený účet dát na první pozici
                 mFirmBO.SAve;
                 mFirmBO.free;
                 end;
             end;


     end;
     if Assigned(mGRows) then mGRows.DataSource.DataSet.Refresh;
end;


begin
end.