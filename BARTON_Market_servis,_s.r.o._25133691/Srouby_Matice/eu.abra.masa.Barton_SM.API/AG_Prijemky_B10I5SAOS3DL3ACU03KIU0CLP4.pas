uses '.lib';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
 if NxGetActualUserID(self.BaseObjectSpace)='1000000101' then begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actGetPrice';
  mAction.Caption := '##Ceny##';
  mAction.Hint := 'Dohledá kartu na BMS a založí';
  mAction.Category := 'tabList';
  mAction.OnExecute := @GetPrice;
 end;
end;

Procedure GetPrice(sender:TComponent);
var
 mOS:TNxCustomObjectSpace;
 mSite:TSiteForm;
 mList:TStringList;
 i,j:integer;
 mBO, mRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mJSON,mResultJSON:TJSONSuperObject;
begin
  mSite:=TComponent(Sender).DynSite;
  mOS:=TDynSiteForm(mSite).BaseObjectSpace;
  mList:=TStringList.Create;
  TDynSiteForm(mSite).List.GetSelectedId(mList);
  for i:=0 to mlist.count-1 do begin
    mBO:=mOS.CreateObject(Class_ReceiptCard);
    mbo.Load(mList.strings[i],nil);
    mRows:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Rows'));
    for j:=0 to mrows.count-1 do begin
      mRowBO:=mRows.BusinessObject[j];
          mJSON:=TJSONSuperObject.Create;
          mJSON.S['DocNumber']:=mbo.GetFieldValueAsString('Description');
          mJSON.S['Code']:=mRowBO.GetFieldValueAsString('StoreCard_ID.Code');
          mResultJSON:= TJSONSuperObject.Create;
          mResultJSON:= API_POST(mJSON, 'RC');
          //if j=0 then NxShowSimpleMessage(mJSON.AsString+NxCrLf+mResultJSON.AsString,mSite);
          if mResultJSON.B['found'] then begin
            mRowBO.SetFieldValueAsFloat('TotalPrice', mResultJSON.D['price']);
          end;
          mJSON.free;
          mResultJSON.free;
    end;
    if mbo.NeedSave then mbo.save;
    mbo.free;
  end;
end;

begin
end.