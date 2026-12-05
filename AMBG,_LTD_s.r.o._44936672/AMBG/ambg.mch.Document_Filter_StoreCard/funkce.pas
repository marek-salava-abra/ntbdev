procedure Open_StoreCard_Filtered(mSiteForm: TSiteForm; mDocumentBO: TNxCustomBusinessObject);
  var
    i: Integer;
    cnt: Integer;
    mDocumentRowList: TNxCustomBusinessMonikerCollection;
    mDocumentRowBO: TNxCustomBusinessObject;
    mFilter: String;
  begin
    mDocumentRowList:= mDocumentBO.GetLoadedCollectionMonikerForFieldCode(mDocumentBO.GetFieldCode('ROWS'));
    cnt:= 0;
    for i:= 0 to mDocumentRowList.Count - 1 do
      begin

        mDocumentRowBO:= mDocumentRowList.BusinessObject(i);
        if(mDocumentRowBO.GetFieldValueAsInteger('RowType') = 3) then
          begin

            if(i = 0) then
              begin
                cnt:= cnt + 1;
                mFilter:= 'FilterByUserDynSQLCondition;A.ID IN (';
                mFilter:= mFilter + QuotedStr(mDocumentRowBO.GetFieldValueAsString('StoreCard_ID'));
              end
            else
              begin
                cnt:= cnt + 1;
                mFilter:= mFilter + ',' + QuotedStr(mDocumentRowBO.GetFieldValueAsString('StoreCard_ID'));
              end;

          end;
      end;

    mFilter:= mFilter + ')';

    if(cnt > 0) then
      begin
        NxShowSite(Site_StoreCards, mSiteForm.SiteContext, nil, nil, 0, True, mFilter);
      end
    else
      begin
        ShowMessage('Tento doklad neobsahuje žádné skladové karty');
      end;

  end;

begin
end.