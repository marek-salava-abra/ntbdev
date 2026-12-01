procedure InitSite_Hook(Self: TSiteForm);
var
  mUser: TNxCustomBusinessObject;
  mAction:TAction;
begin
  mUser:=self.BaseObjectSpace.CreateObject(Class_SecurityUser);
  mUser.Load(NxGetActualUserID(self.BaseObjectSpace),nil);
  if muser.GetFieldValueAsBoolean('U_Correct_RRC') then begin
    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Name := 'actCorrectIntra';
    mAction.Caption := '##Nastav INTRASTAT##';
    mAction.Hint := 'Opraví doklad na vývoz do CZ, opraví příslušné typy pro intrastat';
    mAction.Category := 'tabList';
    mAction.OnExecute := @CorrectDoc;
  end;
end;

Procedure CorrectDoc(Sender:TComponent);
var
 mSite:TSiteForm;
 mList:TStringList;
 i,j:Integer;
 mOS:TNxCustomObjectSpace;
 mBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 mList:=TStringList.Create;
 TDynSiteForm(mSite).List.GetSelectedId(mList);
 if mlist.count>0 then begin
   for i:=0 to mlist.count-1 do begin
     {mOS.SQLExecute('Update storedocuments set TradeType=2, Country_ID='+QuotedStr('00000CZ000')+', IntrastatDeliveryTerm_ID='+
                    QuotedStr('A000000000')+', IntrastatTransactionType_ID='+QuotedStr('6000000000')+', IntrastatTransportationType_ID='+
                    QuotedStr('2000000000')+' where id='+QuotedStr(mList.Strings[i]));}
     try
      mBO:=mOS.CreateObject(Class_ReceiptCard);
      mBO.Load(mlist.Strings[i],nil);
       mRows:=mBO.GetLoadedCollectionMonikerForFieldCode(mBO.GetFieldCode('Rows'));
       for j:=0 to mRows.count-1 do begin
        if mRows.BusinessObject[j].getFieldValueAsFloat('LocalIntrastatAmount')=0 then begin
         mRows.BusinessObject[j].SetFieldValueAsBoolean('ToIntrastat',true);
         mRows.BusinessObject[j].SetFieldValueAsBoolean('IntrastatTransport',true);
         //mRows.BusinessObject[j].SetFieldValueAsInteger('IntrastatStatus',1);
         mRows.BusinessObject[j].SetFieldValueAsFloat('LocalIntrastatAmount',mRows.BusinessObject[j].GetFieldValueAsFloat('LocalTAmount'));
        end;
       end;
      if mbo.needsave then mBO.save;
      mBO.free;
     except
      NxShowSimpleMessage(ExceptionMessage,mSite);
     end;
   end;
   TDynSiteForm(mSite).RefreshData;
   NxShowSimpleMessage('Hotovo',mSite);
 end;
end;

begin
end.