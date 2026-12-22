Procedure ShowDetail(sender:TComponent; Index : integer);
var
 mVypList, mOrderList:TStringList;
 mSite:TSiteForm;
 i, j: integer;
 mString:string;
 aOS:TNxCustomObjectSpace;
 mBO:TNxCustomBusinessObject;
begin
 mSite:=TComponent(sender).BusRollSite;
 aOS:=msite.BaseObjectSpace;
 mbo:=TBusRollSiteForm(msite).CurrentObject;
 mVypList:=TStringList.Create;
 mOrderList:=TStringList.Create;
 if Assigned(mBO) then begin
  aOS.SqlSelect(format('Select id from receivedorders2 where X_davka_id=''%s'' ',[mBO.OID]),mOrderList);
  aOS.SqlSelect(format('Select id from plmjoborders where X_davka_id=''%s'' ',[mBO.OID]),mVypList);
  if (mVYPList.count>0) and (mOrderlist.count>0) and (index=0) then begin
      for j:=0 to mVYPList.count-1 do begin
        if j=0 then mString:=QuotedStr(mVYPList.strings[j]) else mString:=mstring+','+QuotedStr(mVYPList.strings[j]);

      end;
      if NxMessageBox('Dotaz', 'Dávka obsahuje '+IntToStr(mVYPList.count)+' výrobních příkazů. Přejete si je zobrazit?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
       mSite.ShowSite('Q4EISOIDDKMOLF12IC3WFS0GDS', True, 'QueryByUserDynSQLCondition;A.ID in ('+mString+');Omezení generovaný doklad')
      end;
  end;
  if ((mVYPList.count=0) and (mOrderlist.count>0)) or (Index=1) then begin
      for j:=0 to mOrderList.count-1 do begin
        if j=0 then mString:=QuotedStr(mOrderList.strings[j]) else mString:=mstring+','+QuotedStr(mOrderList.strings[j]);

      end;
      if NxMessageBox('Dotaz', 'Dávka obsahuje '+IntToStr(mOrderList.count)+' řádků objednávek. Přejete si je zobrazit?', mdConfirm, mdbYesNo, 0, 0, False, mSite)=mrYes then begin
       mSite.ShowSite('T2FWDKF0NSSOBC2KLELLUBPBXW', True, 'QueryByUserDynSQLCondition;A.ID in ('+mString+');Omezení generovaný doklad')
      end;
  end;
 end;
end;

begin
end.