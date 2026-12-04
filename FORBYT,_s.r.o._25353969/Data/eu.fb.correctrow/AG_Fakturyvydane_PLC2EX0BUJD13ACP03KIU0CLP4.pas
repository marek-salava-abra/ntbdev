procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
  i : integer;
begin


  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Procento slevy';
  mAction.ShortCut := TextToShortCut('Ctrl+Q'); //16450;
  mAction.Hint := 'Změní procento slevy';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @ChangeDiscount;



end;

Procedure ChangeDiscount(sender:Tcomponent);
var
 msite:TSiteForm;
 mGRows:TMultiGrid;
 mList:TStringList;
 mBO:TNxCustomBusinessObject;
 mRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 i, j:integer;
 mDiscount:Extended;
begin
     msite:=TComponent(sender).DynSite;
     mBO:=TDynSiteForm(msite).CurrentObject;
     mRows:=mbo.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
     mDiscount:=StrToFloat(InputBox('Údaje','Procento?','',msite));
     mList:=TStringList.create;
     mGRows :=  TMultiGrid(TWinControl(msite.FindChildControl('tabRows')).FindChildControl('grdRows'));
     if Assigned(mGRows) then mGRows.FillListFromSelectedRows_1(mList,True);
       for i:=0 to mRows.count-1 do begin
          for j:=0 to mList.count-1 do begin
            if mRows.BusinessObject[i].OID=mList.Strings[j] then mrows.BusinessObject[i].SetFieldValueAsFloat('RowDiscount',mDiscount);
          end;
       end;
     if Assigned(mGRows) then mGRows.DataSource.DataSet.Refresh;
end;



begin
end.