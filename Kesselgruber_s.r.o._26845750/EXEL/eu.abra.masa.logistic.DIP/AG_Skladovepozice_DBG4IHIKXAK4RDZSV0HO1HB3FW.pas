procedure InitSite_Hook(Self: TSiteForm);
var
  mAct, mAct2: TBasicAction;
  mAlist:TActionList;
  i:Integer;
begin
  mAlist:=self.GetMainActionList;
  mAct := Self.GetNewAction;
  mAct.Caption := 'Generuj DIP';
  mAct.Category := 'tabList';
  mAct.OnExecute := @GenerateDIP;
end;


Procedure GenerateDIP(Sender:TComponent);
var
 mSite:TSiteForm;
 mBO:TNxCustomBusinessObject;
 mDIPHeaderBO, mDIPRowBO, mMIPPBO,mDIPPosBO,mPositionBO, mMIPRowBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 mList, mPartialInvRows:TStringList;
 i,j,k:Integer;
 mOS:TNxCustomObjectSpace;
 mMainProtocol_ID:string;
begin
 mSite:=TComponent(Sender).BusRollSite;
 mList:=TStringList.Create;
 mOS:=TBusRollSiteForm(mSite).BaseObjectSpace;
 TBusRollSiteForm(mSite).List.GetSelectedId(mList);
 if not(1=mOS.SQLSelectFirstAsInteger('select count(a.id) from MainInvProtocols A WHERE ( ( (A.StartedAt$Date <> 0 AND A.Closed = ''N'') ) ) AND (A.Store_ID = ''2010000101'' )',0))
  then begin
    NxShowSimpleMessage('Musí být právě jeden zahájený hlavní inventární protokol. Ukončuji.', mSite);
    exit;
  end;
 mMainProtocol_ID:=mOS.SQLSelectFirstAsString('select (a.id) from MainInvProtocols A WHERE ( ( (A.StartedAt$Date <> 0 AND A.Closed = ''N'') ) ) AND (A.Store_ID = ''2010000101'' )','');
 if mList.count>0 then begin
  WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
   for i:=0 to mlist.Count-1 do begin
     mPositionBO:=mOS.CreateObject(Class_LogStorePosition);
     mPositionBO.Load(mList.Strings[i],nil);
     mRows:=mPositionBO.GetLoadedCollectionMonikerForFieldCode(mPositionBO.GetFieldCode('Rows'));
     mDIPHeaderBO:=mOS.CreateObject(Class_PartialInvProtocol);
     mDIPHeaderBO.New;
     mDIPHeaderBO.prefill;
     mDIPHeaderBO.SetFieldValueAsString('MainProtocol_ID',mMainProtocol_ID);
     mDIPHeaderBO.SetFieldValueAsBoolean('AddPositions',true);
     mDIPHeaderBO.SetFieldValueAsBoolean('AddRows',True);
     mDIPHeaderBO.SetFieldValueAsBoolean('PrefillRealQuantity',true);
     mDIPHeaderBO.SetFieldValueAsBoolean('PrefillPositionsRows',True);
     mDIPHeaderBO.SetFieldvalueAsString('Description', mPositionBO.GetFieldValueAsString('Name'));
     mDIPHeaderBO.save;
     mMIPPBO:=mOS.CreateObject(Class_MainInvProtocolPosition);
     mMIPPBO.New;
     mMIPPBO.Prefill;
     mMIPPBO.SetFieldValueAsString('Parent_ID',mMainProtocol_ID);
     mMIPPBO.SetFieldValueAsString('StorePosition_ID',mPositionBO.OID);
     mMIPPBO.save;
     mDIPPosBO:=mOS.CreateObject(Class_PartialInvProtocolPosition);
     mDIPPosBO.New;
     mDIPPosBO.prefill;
     mDIPPosBO.SetFieldValueAsString('Parent_ID',mDIPHeaderBO.OID);
     mDIPPosBO.SetFieldValueAsString('MIPPosition_ID',mMIPPBO.OID);
     mDIPPosBO.save;
     for j:=0 to mRows.count-1 do begin
       TNxPartialInvProtocolPosition(mDIPPosBO).StoreCards_Add(mrows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID'), mrows.BusinessObject[j].GetFieldValueAsString('Qunit'));
     end;
     {mPartialInvRows:=TStringList.create;
     mOS.SQLSelect('select id from partialinvprotocolrOWS where parent_id='+Quotedstr(mDIPHeaderBO.OID),mPartialInvRows);
     for k:=0 to mPartialInvRows.Count-1 do begin
       mDIPRowBO:=mOS.CreateObject(Class_PartialInvProtocolRow);
       mDIPRowBO.Load(mPartialInvRows.Strings[k],nil);
       for j:=0 to mRows.count-1 do begin
         if mDIPRowBO.GetFieldValueAsString('MIPRow_ID.StoreCard_ID')=mrows.BusinessObject[j].GetFieldValueAsString('StoreCard_ID') then begin
           mDIPRowBO.SetFieldValueAsFloat('UnitDocumentedQuantity',mrows.BusinessObject[j].GetFieldValueAsFloat('Quantity'));
           mDIPRowBO.SetFieldValueAsFloat('DocumentedQuantity',mrows.BusinessObject[j].GetFieldValueAsFloat('Quantity'));
           mDIPRowBO.SetFieldValueAsFloat('RealQuantity',mrows.BusinessObject[j].GetFieldValueAsFloat('Quantity'));
         end;
       end;
       mDIPRowBO.save;
       mDIPRowBO.free;
      end; }
     mPartialInvRows.free;
     mDIPPosBO.free;
     mDIPHeaderBO.free;
     mMIPPBO.free;
     WaitWin.ChangeText(IntToStr(1+i) + ' / ' + IntToStr(mList.Count));
     WaitWin.StepIt;
   end;
   WaitWin.Stop;
   NxShowSimpleMessage('Hotovo', mSite);
 end;
end;

begin
end.