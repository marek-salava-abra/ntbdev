procedure InitSite_Hook(Self: TBusRollSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Zneplatnění rezervací';
  mAction.Hint := 'Zneplatní rezervace';
  mAction.Category := 'tabList';
  mAction.OnExecute := @Reservations;
end;


Procedure Reservations(Sender:TObject);
var
 mSite:TSiteForm;
 mList:TStringList;
 i:Integer;
 mReservation:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
begin
  mSite:=TComponent(sender).DynSite;
  mOS:=msite.BaseObjectSpace;
  if NxMessageBox('Dotaz', 'Přejete si zneplatnit rezervace?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
   mList:=TStringList.Create;
   TDynSiteForm(mSite).List.GetSelectedId(mList);
   for i:=0 to mList.count-1 do begin
       mReservation:=mOS.CreateObject(Class_Reservation);
       mReservation.Load(mList.strings[i],nil);
       mReservation.SetFieldValueAsFloat('Reserved',mReservation.GetFieldValueAsFloat('Supplied'));
       mReservation.SetFieldValueAsDateTime('DateTo$Date',Date);
       mReservation.save;
       mReservation.Free;
   end;
   TDynSiteForm(msite).RefreshData;
   NxShowSimpleMessage('Zneplatnil jsem '+IntToStr(mlist.Count)+' rezervací.',msite);
  end;
end;

begin
end.