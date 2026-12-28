procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
  i : integer;
begin


  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Naplnit';
  mAction.ShortCut := TextToShortCut('Ctrl+Q'); //16450;
  mAction.Hint := 'Naplní řádky';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @FillRows;

  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Smazat';
  mAction.ShortCut := TextToShortCut('Ctrl+W'); //16450;
  mAction.Hint := 'Smaže nulové řádky';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @DeleteRows;
    //mAction.OnUpdate := @ImportOnUpdate;

end;

procedure FillRows(Sender:TComponent);
var
 mSite:TSiteForm;
 mCurrentBO, mNewRowBO:TNxCustomBusinessObject;
 mList:TStringList;
 mGRows:TMultiGrid;
 mSQL:String;
 mOS:TNxCustomObjectSpace;
 i:Integer;
 mRows:TNxCustomBusinessMonikerCollection;
 mO: TNxHeaderBusinessObject;
  mORow: TNxRowBusinessObject;
  mOSC: TNxCustomBusinessObject;
  mPOSIndex: integer;
  ss, ss2: TStringList;
  s, mSCName: String;
begin
  mSite:=TComponent(Sender).DynSite;
  mCurrentBO:=TDynSiteForm(mSite).CurrentObject;
  if osNew in mCurrentBO.State then begin
     mSQL:='select max(sd2.storecard_id) from StoreDocuments2 sd2 left join storedocuments sd on sd.id=sd2.parent_ID left join storecards sc on sc.id=sd2.storecard_id left join firms f on f.id=sd.firm_id where '+
                       'sd.documenttype='+Quotedstr('21')+' and (f.firm_id='+QuotedStr(mCurrentBO.GetFieldValueAsString('Firm_ID'))+' or f.id='+quotedstr(mCurrentBO.GetFieldValueAsString('Firm_ID'))+') and sd.docdate$date>'+IntToStr(Trunc(Now-299))+' group by sc.name order by sc.name';
     if NxGetActualUserID_1(mCurrentBO)='4000000101' then
     mSQL:='select max(sd2.storecard_id) from StoreDocuments2 sd2 left join storedocuments sd on sd.id=sd2.parent_ID left join storecards sc on sc.id=sd2.storecard_id left join firms f on f.id=sd.firm_id where '+
                       'sd.documenttype='+Quotedstr('21')+' and (f.firm_id='+QuotedStr(mCurrentBO.GetFieldValueAsString('Firm_ID'))+' or f.id='+quotedstr(mCurrentBO.GetFieldValueAsString('Firm_ID'))+') and sd.docdate$date>'+IntToStr(Trunc(Now-299))+' group by sc.code order by sc.code';
     if NxGetActualUserID_1(mCurrentBO)='2000000101' then
     mSQL:='select max(sd2.storecard_id) from StoreDocuments2 sd2 left join storedocuments sd on sd.id=sd2.parent_ID left join storecards sc on sc.id=sd2.storecard_id left join firms f on f.id=sd.firm_id where '+
                       'sd.documenttype='+Quotedstr('21')+' and (f.firm_id='+QuotedStr(mCurrentBO.GetFieldValueAsString('Firm_ID'))+' or f.id='+quotedstr(mCurrentBO.GetFieldValueAsString('Firm_ID'))+') and sd.docdate$date>'+IntToStr(Trunc(Now-299))+' group by sc.code order by sc.code';

     mList:=TStringList.Create;
     mOS:=mCurrentBO.ObjectSpace;
     mOS.SQLSelect(mSQL,mList);
     if mList.count>0 then begin
        mRows:=mCurrentBO.GetCollectionMonikerForFieldCode(mCurrentBO.GetFieldCode('Rows'));
        //mList.sort;
       for i:=0 to mList.Count-1 do begin
         mNewRowBO:=mRows.AddNewObject;
         mNewRowBO.SetFieldValueAsInteger('RowType',3);
         mNewRowBO.SetFieldValueAsString('Store_ID', '1410000101');
         mNewRowBO.SetFieldValueAsString('StoreCard_ID',mList.Strings[i]);
         mNewRowBO.SetFieldValueAsString('Division_ID','1000000101');

       end;
     end;


     mGRows :=  TMultiGrid(TWinControl(msite.FindChildControl('tabRows')).FindChildControl('grdRows'));
     if Assigned(mGRows) then mGRows.DataSource.DataSet.Refresh;
  end;
end;

Procedure DeleteRows(Sender:TComponent);
var
 mSite:TSiteForm;
 mCurrentBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mGRows:TMultiGrid;
 i:Integer;
begin
   mSite:=TComponent(Sender).DynSite;
   mCurrentBO:=TDynSiteForm(mSite).CurrentObject;
    if osNew in mCurrentBO.State then begin
      mRows:=mCurrentBO.GetLoadedCollectionMonikerForFieldCode(mCurrentBO.GetFieldCode('Rows'));
      for i:=0 to mrows.Count-1 do begin
         if mRows.BusinessObject[i].GetFieldValueAsFloat('Quantity')=0 then mRows.BusinessObject[i].MarkForDelete;
      end;
    end;
    mGRows :=  TMultiGrid(TWinControl(msite.FindChildControl('tabRows')).FindChildControl('grdRows'));
     if Assigned(mGRows) then mGRows.DataSource.DataSet.Refresh;
end;

begin
end.