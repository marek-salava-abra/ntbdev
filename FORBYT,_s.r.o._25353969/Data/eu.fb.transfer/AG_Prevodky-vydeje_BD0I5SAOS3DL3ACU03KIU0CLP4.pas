procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
  i : integer;
begin


  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Převod dle DL';
  mAction.ShortCut := TextToShortCut('Ctrl+Q'); //16450;
  mAction.Hint := 'Naplní řádky dodacím listem';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @CreateRows;



end;


Procedure CreateRows(sender:Tcomponent);
var
 mSite:TSiteForm;
 mCurrentBO, mDLBO:TNxCustomBusinessObject;
 mList:TStringList;
 mOS:TNxCustomObjectSpace;
 mNewRowBO:TNxCustomBusinessObject;
 mDLRows, mRows:TNxCustomBusinessMonikerCollection;
 i:integer;
 mString, mString2, mDQCode, mOrdNumber, mPeriodCode, mDocument_ID:String;
 mGRows:TMultiGrid;
begin
     mSite:=TComponent(Sender).DynSite;
     mCurrentBO:=TDynSiteForm(mSite).CurrentObject;
     mList:=TStringList.Create;
     mOS:=mCurrentBO.ObjectSpace;
     mString:=InputBox('Převodka příjem','Zadejte číslo dokladu','');
     mString2:=mString;
    if (NxSearch(mString2,'-',[srAll],0)=0) or (NxSearch(mString2,'/',[srAll],0)=0) then begin
      NxShowSimpleMessage('Nepodařilo se dohledat doklad s číslem '+mString2+'.',mSite);
      exit;
    end;
    mDQCode:=NxToken(mString,'-');
    mOrdNumber:=NxToken(mString,'/');
    mPeriodCode:=mString;
    mList:=TStringList.Create;
    mOS.SQLSelect(format('Select sd.id from storedocuments sd left join periods p on p.id=sd.period_id left join docqueues dq on dq.id=sd.docqueue_id where sd.documenttype=''%s'' and dq.code=''%s'' and p.code=''%s'' and sd.ordnumber=%s',['21',UpperCase(mDQCode),mPeriodCode,mOrdNumber]),mList);
    if mList.count>0 then mDocument_ID:=mList.Strings[0];
      mDLBO:=mos.CreateObject(Class_BillOfDelivery);
      mDLBO.Load(mDocument_ID,nil);
      mDLRows:=mDLBO.GetLoadedCollectionMonikerForFieldCode(mDLBO.GetFieldCode('Rows'));
     if mDLRows.count>0 then begin
        mRows:=mCurrentBO.GetCollectionMonikerForFieldCode(mCurrentBO.GetFieldCode('Rows'));
        //mList.sort;
       for i:=0 to mDLRows.Count-1 do begin
         mNewRowBO:=mRows.AddNewObject;
         mNewRowBO.SetFieldValueAsInteger('RowType',mDLRows.BusinessObject[i].GetFieldValueAsInteger('RowType'));
         mNewRowBO.SetFieldValueAsString('Store_ID', mDLRows.BusinessObject[i].GetFieldValueAsString('Store_ID'));
         mNewRowBO.SetFieldValueAsString('StoreCard_ID',mDLRows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID'));
         mNewRowBO.SetFieldValueAsFloat('Quantity',mDLRows.BusinessObject[i].GetFieldValueAsFloat('Quantity'));
         mNewRowBO.SetFieldValueAsString('Division_ID',mDLRows.BusinessObject[i].GetFieldValueAsString('Division_ID'));
         mNewRowBO.SetFieldValueAsString('Qunit',mDLRows.BusinessObject[i].GetFieldValueAsString('Qunit'));

       end;
     end;


     mGRows :=  TMultiGrid(TWinControl(msite.FindChildControl('tabRows')).FindChildControl('grdRows'));
     if Assigned(mGRows) then mGRows.DataSource.DataSet.Refresh;
end;





begin
end.