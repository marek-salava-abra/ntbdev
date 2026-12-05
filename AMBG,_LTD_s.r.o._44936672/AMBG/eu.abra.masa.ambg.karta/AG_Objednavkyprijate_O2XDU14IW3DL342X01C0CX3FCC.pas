procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
  i : integer;
begin
    mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Karta';
  mAction.Hint := 'Zobrazí kartu z řádku';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @ShowCard;

end;

Procedure ShowCard(sender:Tcomponent);
var
 mSite:TSiteForm;
 mGRows:TMultiGrid;
 mList,mSelectedList:TStringList;
 mBO, mBO2, mUnit,mEAN:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 i,j:integer;
begin
     msite:=TComponent(sender).DynSite;
     mBO:=TDynSiteForm(msite).CurrentObject;
     mRows:=mbo.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));


     mList:=TStringList.create;
     mSelectedList:=tstringlist.create;
     mGRows :=  TMultiGrid(TWinControl(msite.FindChildControl('tabRows')).FindChildControl('grdRows'));
     if Assigned(mGRows) then mGRows.FillListFromSelectedRows_1(mList,false);
       for i:=0 to mRows.count-1 do begin
          if mList.count=0 then begin
            NxShowSimpleMessage('Není označen žádný řádek.',msite);
            exit;
          end;
          if  true then begin
             for j:=0 to mList.count-1 do begin
              if mRows.BusinessObject[i].OID=mList.Strings[j] then begin
               mSelectedList.add(QuotedStr(mrows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID')));
              end;
             end;
             //NxShowSimpleMessage(mSelectedList.delimitedText,mSite);

          end;
       end;
     if mSelectedList.count>0 then mSite.ShowSite('W31KWYTC5FDL342M01C0CX3FCC',True,'FilterByUserDynSQLCondition;A.ID in ('+mSelectedList.delimitedText+');Omezení za karty');
end;



begin
end.