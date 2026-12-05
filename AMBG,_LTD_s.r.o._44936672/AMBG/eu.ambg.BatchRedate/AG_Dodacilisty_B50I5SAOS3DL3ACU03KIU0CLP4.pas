uses '.fce';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Předatovat označené';
  mAction.Category := 'tablist';
  mAction.OnExecute := @Redate;
end;

procedure Redate(sender: TComponent);
var
  msite:TDynSiteForm;
  mOS:TNxCustomObjectSpace;
  mList, mErrors, mSuccess, mSuccesText: TStringList;
  i:Integer;
  mBO: TNxCustomBusinessObject;
  mDate:TDateTime;
begin
  msite:=sender.DynSite;
  mOS:=msite.BaseObjectSpace;
  mList:=TStringList.Create;

  mSite.List.GetSelectedId(mList);

  if GetDate(msite, mDate) then begin
    if mList.Count <> 0 then begin
      for i:=0 to mList.Count - 1 do begin
        mBO:=mOS.CreateObject(Class_BillOfDelivery);
        mBO.Load(mList[i],nil);
        mBO.SetFieldValueAsDateTime('Docdate$date', mDate);
        try
          mBO.Save;
        except
          NxShowSimpleMessage('Předatování '+mBO.DisplayName+' se nezdařilo.',msite);
        end;
        mBO.Free;
      end;
    end;
  end;
  NxShowSimpleMessage('Provedeno', msite);
  msite.RefreshData;
end;

begin
end.