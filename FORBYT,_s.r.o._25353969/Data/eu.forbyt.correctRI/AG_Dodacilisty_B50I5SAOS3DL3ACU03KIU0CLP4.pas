uses 'eu.forbyt.correctRI.fce';

procedure FormCreate_Hook(Self: TSiteForm);

var
  mAction: TAction;
begin

    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Oprava skladu';
    mAction.Hint := 'Opraví sklad a středisko na dokladu';
    mAction.Category := 'tabList';
    mAction.OnExecute := @ChangeStore;

  //end;
end;

Procedure ChangeStore (Sender:TComponent);
var
 mSite:TSiteForm;
 mStore_ID, mDivision_ID:STring;
 mOS:TNxCustomObjectSpace;
 mCurrentObject, mRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 i:integer;
begin
 mDivision_ID:='';
 mStore_ID:='';
 mSite:=TComponent(Sender).DynSite;
 mCurrentObject:=TDynSiteForm(mSite).CurrentObject;
 mOS:=TDynSiteForm(mSite).CurrentObject.ObjectSpace;
 if GetDataDialog(msite, mStore_ID, mDivision_ID) then begin
    mRows:=mCurrentObject.GetLoadedCollectionMonikerForFieldCode(mCurrentObject.GetFieldCode('Rows'));
    for i:=0 to mrows.Count-1 do begin
       mRowBO:=mrows.BusinessObject[i];
       if not(NxIsEmptyOID(mStore_ID)) and (mRowBO.GetFieldValueAsInteger('RowType')=3) then mRowBO.SetFieldValueAsString('Store_ID',mStore_ID);
       if not(NxIsEmptyOID(mDivision_ID)) then mRowBO.SetFieldValueAsString('Division_ID',mDivision_ID);

    end;
    mCurrentObject.save;
    TDynSiteForm(mSite).CurrentObject.Refresh;
 end;

end;
begin
end.