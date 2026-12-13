uses '.fce';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mAList: TActionList;
  i : integer;
begin
  mAList := Self.GetMainActionList;
  for i := 0 to mAList.ActionCount-1 do begin
   if mAList.Actions[i].Name='actSCM' then
       TBasicAction(mAList.Actions[i]).ShortCut :=  TextToShortCut ('Ctrl+W');
  end;
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.name := 'actNahovno';
  mAction.Caption := '## Výrobní příkaz ##';
  mAction.Hint := 'dle naskenovaného řetězce dohledá VYP';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ShowVYP;
  mAction.ShortCut:= TextToShortCut('Ctrl+Q');
end;

Procedure ShowVYP(Sender:tcomponent);
var
mSite:TSiteForm;
mOS:TNxCustomObjectSpace;
mVYPString, mDQCode, mOrdNumber, mPeriodCode, mVyp_ID:string;
begin
mSite:=TComponent(Sender).DynSite;
mOS:=TDynSiteForm(mSite).BaseObjectSpace;
if GetVypString(mSite, mVYPString) then begin
   if (NxSearch(mVYPString,'-',[srall],0)>0) and (NxSearch(mVYPString,'/',[srall],0)>0) then begin
     mDQCode:=NxTrapStrTrim(mVYPString,'-');
     mOrdNumber:=NxTrapStrTrim(mVYPString,'/');
     mPeriodCode:=NxTrapStrTrim(mVYPString,'/');
     mVyp_ID:=mOS.SQLSelectFirstAsString('Select jo.id from plmjoborders jo left join periods p on p.id=jo.period_id '+
                                         'left join docqueues dq on dq.id=jo.docqueue_id where dq.code='+QuotedStr(mDQCode)+
                                         ' and p.code='+QuotedStr(mPeriodCode)+' and jo.ordnumber='+mOrdNumber,'');
   end else begin
     mVyp_ID:=mOS.SQLSelectFirstAsString('Select id from plmjoborders where id='+QuotedStr(mVYPString));
   end;
   if not(NxIsEmptyOID(mVyp_ID)) then begin
    TDynSiteForm(mSite).ShowSite(Site_PLMJobOrders,true,'QueryByUserDynSQLCondition;A.ID='+QuotedStr(mVyp_ID)+';Dohledaný doklad');
   end else begin
    NxShowSimpleMessage('Nepovedlo se dohledat výrobní příkaz dle zadaného řetězce '+mVYPString,mSite);
   end;
end;
end;

begin
end.
