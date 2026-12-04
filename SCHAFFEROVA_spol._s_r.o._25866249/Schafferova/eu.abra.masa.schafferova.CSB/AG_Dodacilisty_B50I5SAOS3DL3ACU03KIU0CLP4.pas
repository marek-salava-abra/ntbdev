procedure _CanSaveNow_Hook(Self: TDynSiteForm; var ACanSaveNow: Boolean);
var
 mCurrBO, mRowBO, mDRBBO:TNxCustomBusinessObject;
 mRows, mDRBRows:TNxCustomBusinessMonikerCollection;
 i,j:integer;
 mDate:Extended;
begin
  ACanSaveNow:=True;
  mDate:=180;
  mCurrBO:=self.CurrentObject;
  mRows:=mCurrBO.GetLoadedCollectionMonikerForFieldCode(mCurrBO.GetFieldCode('Rows'));
  for i:=0 to mRows.Count-1 do begin
    mRowBO:=mRows.BusinessObject[i];
    if mRowBO.GetFieldValueAsInteger('RowType')=3 then begin
      if mRowBO.GetFieldValueAsInteger('StoreCard_ID.Category')=2 then begin
        mDRBRows:=mRowBO.GetLoadedCollectionMonikerForFieldCode(mRowBO.GetFieldCode('DocRowBatches'));
        for j:=0 to mDRBRows.count-1 do begin
          mDRBBO:=mDRBRows.BusinessObject[j];
          if mDRBBO.GetFieldValueAsDateTime('StoreBatch_ID.ExpirationDate$DATE')-date<mDate then begin
            ACanSaveNow:=False;
            if NxMessageBox('Dotaz', 'KRÁTKÁ EXPIRACE:'+#13#10+
                                     mRowBO.GetFieldValueAsString('StoreCard_ID.code')+' '+mRowBO.GetFieldValueAsString('StoreCard_ID.Name')+
                                    ' šarže '+mDRBBO.GetFieldValueAsString('StoreBatch_ID.Name')+' datum expirace '+DateToStr(mDRBBO.GetFieldValueAsDateTime('Storebatch_ID.ExpirationDate$DATE'))+
                                    ' je kratší než '+inttostr(trunc(mdate))+' dní, přesto uložit?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then ACanSaveNow:=True;
          end;
        end;
      end;
    end;
  end;
end;

begin
end.