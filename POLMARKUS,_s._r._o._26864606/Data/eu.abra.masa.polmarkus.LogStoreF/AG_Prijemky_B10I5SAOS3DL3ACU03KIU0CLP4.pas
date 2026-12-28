

Procedure ChangeStore(sender:TComponent);
var
 mList:TStringList;
 i,j:integer;
 mBO, mRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mSite:TSiteForm;
begin
  mList:=TStringList.Create;
  mSite:=TComponent(sender).DynSite;
  TDynSiteForm(mSite).List.GetSelectedId(mList);
  if mList.count>0 then begin
    for i:=0 to mList.count-1 do begin
      mBO:=TDynSiteForm(mSite).BaseObjectSpace.CreateObject(Class_ReceiptCard);
      mBO.Load(mList.Strings[i],nil);
      mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
      for j:=0 to mRows.count-1 do begin
        mRows.BusinessObject[j].SetFieldValueAsFloat('UnitPrice', TDynSiteForm(mSite).BaseObjectSpace.SQLSelectFirstAsExtended(
          'select averagestoreprice from storesubcards where storecard_id='+QuotedStr(mRows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID'))+
          ' and store_id='+QuotedStr('2000000101'),0));

      end;
      //mbo.SetFieldValueAsString('Store_ID','1410000101');
      mBO.save;
      mBO.free;
    end;
  end;
end;

begin
end.