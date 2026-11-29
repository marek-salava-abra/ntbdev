{
Vyvolává se po provedení inicializace agendy/formuláře. V tento okamžik je již na formuláři dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mMAction: TMultiAction;
  mUser_ID:string;
begin
  mUser_ID:=NxGetActualUserID(TDynSiteForm(self).BaseObjectSpace);
  if mUser_ID in ['1E00000101','1320000101','1F00000101'] then begin
    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := '###OPRAVA###';
    mAction.Hint := 'Opraví rozhozené částky';
    mAction.Category := 'tabList';
    mAction.OnExecute := @CorrectRO;
  end;
end;

Procedure CorrectRO(Sender:tcomponent);
var
 mSite:TSiteForm;
 mBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 mAmountWV, mAmount:string;
begin
 mSite:=TComponent(Sender).DynSite;
 mbo:=TDynSiteForm(mSite).CurrentObject;
 if Assigned(mBO) then begin
   mOS:=mbo.ObjectSpace;
   if NxMessageBox('Dotaz', 'Opravit v databázi objednávku '+mbo.DisplayName+'?', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
      //update receivedorders set AmountWithoutVat=68077.15, localAmountWithoutVat=68077.15, Amount=82373.35, localamount=82373.35, roundingamount=0, localroundingamount=0 where id='~000002X0L'
      mAmountWV:=NxFloatToIBStr(mos.SQLSelectFirstAsExtended('Select sum(tamountwithoutvat) from receivedorders2 where parent_id='+QuotedStr(mBO.OID),0));
      mAmount:=NxFloatToIBStr(mos.SQLSelectFirstAsExtended('Select sum(tamount) from receivedorders2 where parent_id='+QuotedStr(mBO.OID),0));
      mOS.SQLExecute('update receivedorders set AmountWithoutVat='+mAmountWV+', localAmountWithoutVat='
                     +mAmountWV+', Amount='+mAmount+', localamount='+mAmountWV+', roundingamount=0, localroundingamount=0 where id='+
                     QuotedStr(mBO.OID));
      TDynSiteForm(mSite).RefreshData;
      TDynSiteForm(mSite).ActiveDataSet.SeekID(mbo.OID);
      NxShowSimpleMessage('V databázi opraveno, nastavte zaokrouhlení na aritmeticky 0, uložit a pak aritmeticky 1',mSite);
   end;
 end;
end;

begin
end.