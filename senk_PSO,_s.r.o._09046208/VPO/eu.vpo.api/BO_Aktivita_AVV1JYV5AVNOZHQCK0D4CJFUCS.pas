procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
 mList:TStringList;
 mBO, mSCBO:TNxCustomBusinessObject;
 i:integer;
 mStoreCard_ID:string;
 mPrice:extended;
begin
  if NxGetActualUserID_1(self)='14C0000101' then begin
        mList:=TStringList.Create;
        self.ObjectSpace.SQLSelect(format('Select id from defrolldata where clsid=''PQQWVZ0ZBST455PE3KQYYZRDCG'' and X_Activity_ID=''%s'' ',[self.OID]),mlist);
        if mlist.Count>0 then begin
        for i:=0 to mlist.Count-1 do begin
         mbo:=self.ObjectSpace.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
         mBO.Load(mlist.strings[i],nil);
         mStoreCard_ID:=GetStoreCard_ID(mbo.ObjectSpace,mbo.GetFieldValueAsString('X_MOPR_ID.X_KodKlaes'));
         mbo.SetFieldValueAsFloat('U_Price',NxRoundByValue(mbo.GetFieldValueAsFloat('U_Quantity')*mbo.GetFieldValueAsFloat('X_MOPR_ID.X_Cena1'),ctArithmetic,1));
         if IntToStr(self.GetFieldValueAsInteger('SolverRole_ID.X_Cena'))='1' then mbo.SetFieldValueAsFloat('U_Price',Nxroundbyvalue(mbo.GetFieldValueAsFloat('U_Quantity')*mbo.GetFieldValueAsFloat('X_MOPR_ID.X_Cena1'),ctArithmetic,1));
         if IntToStr(self.GetFieldValueAsInteger('SolverRole_ID.X_Cena'))='2' then mbo.SetFieldValueAsFloat('U_Price',Nxroundbyvalue(mbo.GetFieldValueAsFloat('U_Quantity')*mbo.GetFieldValueAsFloat('X_MOPR_ID.X_Cena2'),ctArithmetic,1));
         if IntToStr(self.GetFieldValueAsInteger('SolverRole_ID.X_Cena'))='3' then mbo.SetFieldValueAsFloat('U_Price',Nxroundbyvalue(mbo.GetFieldValueAsFloat('U_Quantity')*mbo.GetFieldValueAsFloat('X_MOPR_ID.X_Cena3'),ctArithmetic,1));
         if not(NxIsEmptyOID(Self.GetFieldValueAsString('SolverRole_ID.X_PriceDefinition_ID'))) then begin
          if not(NxIsEmptyOID(mStoreCard_ID)) then begin
           mSCBO:=mbo.ObjectSpace.CreateObject(Class_StoreCard);
           mSCBO.Load(mStoreCard_ID,nil);
           mPrice:=NxEvalObjectExprAsFloatDef(mBO,'NxGetStoreCardUnitPriceDef('+Quotedstr(self.GetFieldValueAsString('X_PriceFirm_ID'))+', '+Quotedstr('')+', ' + QuotedStr(mStoreCard_ID) + ','+Quotedstr(self.GetFieldValueAsString('SolverRole_ID.X_PriceDefinition_ID'))+', '+Quotedstr(mSCBO.Getfieldvalueasstring('MainUnitCode'))+',false,'+QuotedStr('0000CZK000')+','+inttostr(trunc(Date))+')',0);
           mbo.SetFieldValueAsFloat('U_Price',Nxroundbyvalue(mbo.GetFieldValueAsFloat('U_Quantity')*mPrice,ctArithmetic,1));
          end;
         end;
         mbo.SetFieldValueAsFloat('U_Price',Round(mBO.GetFieldValueAsFloat('U_Price')));
         NxScriptingLog.WriteEvent(logInfo,inttostr(i)+' MOPR: '+mbo.GetFieldValueAsString('X_MOPR_ID.X_KodKlaes')+' cena: '+FloatToStr(mbo.GetFieldValueAsFloat('U_Price'))+' OID: '+mbo.oid+' skupina: '+self.GetFieldValueAsString('SolverRole_ID.ShortName')+' definice ceny: '+IntToStr(self.GetFieldValueAsInteger('SolverRole_ID.X_Cena')));
         mbo.SetFieldValueAsDateTime('X_Date_Change',Now);
         mbo.SetFieldValueAsString('U_SolverName',self.GetFieldValueAsString('SolverRole_ID.Name'));
         mbo.save;
         mbo.free;
       end;
      end;
     end;
 {if  not(NxIsBlank(self.GetFieldValueAsString('BusOrder_ID'))) then begin
   mBO:=Self.ObjectSpace.CreateObject(Class_BusOrder);
   mBO.Load(self.GetFieldValueAsString('BusOrder_ID'),nil);
   mbo.SetFieldValueAsString('X_InternalIdentification',self.GetFieldValueAsString('X_InternalIdentification'));
   mbo.SetFieldValueAsString('X_ExternalIdentification',self.GetFieldValueAsString('X_ExternalIdentification'));
   mbo.save;
   mbo.free;
 end; }
end;

function GetStoreCard_ID(AOS : TNxCustomObjectSpace; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM StoreCards WHERE Code like ''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

begin
end.