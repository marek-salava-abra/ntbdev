{
Vyvolá se, když se nezdaří hledání firmy. Na gastro kasách nelze použít)
}
procedure AfterSearchFirmError_Hook(AContext: TNxContext; aDocument: TNxCustomBusinessObject; var aHookFirm_OID: TNxOID; aInput: string);
var
  mQ, mObrat, mObratPP : TStringList;
  mStoreCardList, mPosDocList: TStringList;
  mParam:TNxParameters;
  mFirm_ID, mStoreCard_ID: string;
  mFirm, mPosDocBO:TNxCustomBusinessObject;
  i,j:Integer;
  mList:TStringList;
  mMessage, mDateText, mdateValidity:String;
  mObratValue, mLimit, mDate, mFirmLimit:Extended;
  mCountLimit:Boolean;
begin
  mFirm_ID:='';
  mDateText:='';
  mdateValidity:='';
  try
    if (Copy(aInput, 1, 7) = '2900000') then begin
      //NxShowSimpleMessage('jsem tu',nil);
      mObratValue:=0;
      mQ := TStringList.Create;
      mParam:=TNxParameters.Create;
      try
       if NxIsEmptyOID(mFirm_ID) then begin
           mq.Clear;
           aDocument.ObjectSpace.SQLSelect(Format('Select D1.X_Firm_ID from defrolldata D2 left join defrolldata d1 on D2.ID=D1.X_VIP_CARD_ID where D2.X_CardNumber=''%s'' ',[aInput]),mq);
           if mQ.Count > 0 then mFirm_id := mQ.Strings[0];
        end;

        aHookFirm_OID:=mFirm_ID;
        aDocument.SetFieldValueAsString('Firm_ID',mFirm_ID);
      finally
        mQ.Free;
      end;
    end;
  except
  end;
end;


begin
end.