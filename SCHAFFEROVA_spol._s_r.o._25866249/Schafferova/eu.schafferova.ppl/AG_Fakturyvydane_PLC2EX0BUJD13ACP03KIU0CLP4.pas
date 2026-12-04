uses 'eu.schafferova.ppl.mail';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
  mUser : TNxCustomBusinessObject;
  mCAction: TBasicAction;
  mAList: TActionList;
  i : integer;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;
   mUser := Self.BaseObjectSpace.CreateObject(Class_SecurityUser);
   mUser.Load(Self.CompanyCache.GetUserID, nil);
   if (mUser.GetFieldCode('U_PPL')>0) and mUser.GetFieldValueAsBoolean('U_PPL') then begin

    mAction := Self.GetNewAction;
    mAction.ShowControl := True;
    mAction.ShowMenuItem := True;
    mAction.Caption := 'Odeslat PPL';
    mAction.Hint := 'Odešle označené PPL zakázky';
    mAction.Category := 'tabList';
    mAction.OnExecute := @ExecutePPL;
     mAList := Self.GetMainActionList;
    //mAction.OnUpdate := @ImportOnUpdate;
  end;
end;



procedure ExecutePPL(Sender:TComponent);
var
 mSite:TsiteForm;
 mList:TStringList;
 i:Integer;
 mBO:TNxCustomBusinessObject;
 mOS:TNxCustomObjectSpace;
 aTo, ACC, ABCC, ASubject, ABody, AAtachement, AFirm_ID, ADivision_ID, ABusTransaction_ID:String;
begin
 msite:=TComponent(Sender).DynSite;
 mOS:=TDynSiteForm(mSite).CurrentObject.ObjectSpace;
 mList:=Tstringlist.Create;
 TDynSiteForm(mSite).FillListWithSelectedRows(mList);
 if NxMessageBox('Dotaz', 'Přejete si automaticky vygenerovat maily pro '+IntToStr(mlist.Count)+' označených záznamů??', mdConfirm, mdbYesNo, 0, 0, False, Nil)=mrYes then begin
 for i:=0 to mlist.Count-1 do begin
     mBO:=mOS.CreateObject(Class_IssuedInvoice);
     mbo.Load(mList.Strings[i],nil);
     //mbo.SetFieldValueAsDateTime('U_expeditionPPL',Now);
     //mbo.SetFieldValueAsBoolean('U_pplsent',True);
     if mbo.GetFieldValueAsString('TransportationType_ID.Code')='P' then begin
      ASubject:='Zakázka byla předána přepravci PPL';
      aBody:='<br><br>Vážený zákazníku,<br><br>'+
             'Vaše zásilka číslo: '+
             '<a href="http://www.ppl.cz/main2.aspx?cls=Package&amp;idSearch='+mbo.GetFieldValueAsString('X_PPLNumber')+'" target="_blank">'+mbo.GetFieldValueAsString('X_PPLNumber')+'</a> byla předána dopravní společnosti<br>'+
             '<br>'+
             'Celková částka zásilky činí: <br>'+
             FormatFloat('0.00,',mbo.GetFieldValueAsFloat('Amount'))+' CZK<br>'+
             '<br>Děkujeme za Váš nákup.<br><br>Tým Simon FM</div><br></div>';
      AAtachement:='';
      AFirm_ID:=mbo.GetFieldValueAsString('Firm_ID');
      ADivision_ID:='1000000102';
      ABusTransaction_ID:='9000000102';
      ato:=mbo.GetFieldValueAsString('Firm_ID.ResidenceAddress_id.email');
     if NxIsValidEMail(ato,false) then SendInternalMail(mos,aTo, ACC, ABCC, ASubject, ABody, AAtachement, AFirm_ID, ADivision_ID, ABusTransaction_ID);
     end;
     mbo.Free;
   end;
 end;
end;



begin
end.