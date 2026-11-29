procedure InitSite_Hook(Self: TSiteForm);
var
  mMAction: TMultiAction;
  mUser : TNxCustomBusinessObject;
begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;

  mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Hint := 'Vypočítá aktuální cenu montáže a přefakturace z Realizace dle ceníku';
  mMAction.Caption := '+ Kalkulace cen MS a FA';
  mMAction.Items.Add('+ Kalkulace cen MS a FA');
  mMAction.Category := 'tabDetail';
  mMAction.OnExecuteItem := @CalcMOPR;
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

Procedure CalcMOPR(Sender:TComponent;Index:integer);
var
 mSite:TSiteForm;
 mList:TStringList;
 mBO, mCurrBO, mSCBO, mOrderBO,mOrderRowBO, mGlobDataBO:TNxCustomBusinessObject;
 mRows:TNxCustomBusinessMonikerCollection;
 i,j,k:integer;
 mPrice:Extended;
 mPriceMOPR:Boolean;
 mStoreCard_ID, mOrder_ID, mID:string;
 mKoef1 :Extended;
begin

        mList:=TStringList.Create;
        mSite:=TComponent(Sender).DynSite;
        mCurrBO:=TDynSiteForm(mSite).CurrentObject;
        mID:=mCurrBO.OID;
        mGlobDataBO:=mCurrBO.ObjectSpace.CreateObject('54UQK50OEKGOJBINOV1U5OYSGK');
        mGlobDataBO.load('1W10000101',nil);
        mKoef1:=mGlobDataBO.GetFieldValueAsFloat('U_koef_prefakturace_rea');
        mGlobDataBO.free;
        mCurrBO.ObjectSpace.SQLSelect(format('Select id from defrolldata where clsid=''PQQWVZ0ZBST455PE3KQYYZRDCG'' and X_Activity_ID=''%s'' ',[mCurrBO.OID]),mlist);
        if mlist.Count>0 then begin
        for i:=0 to mlist.Count-1 do begin
         mbo:=mCurrBO.ObjectSpace.CreateObject('PQQWVZ0ZBST455PE3KQYYZRDCG');
         mBO.Load(mlist.strings[i],nil);
         mPriceMOPR:=False;
         mStoreCard_ID:=GetStoreCard_ID(mbo.ObjectSpace,mbo.GetFieldValueAsString('X_MOPR_ID.X_KodKlaes'));
         mbo.SetFieldValueAsFloat('U_Price',NxRoundByValue(mbo.GetFieldValueAsFloat('U_Quantity')*mbo.GetFieldValueAsFloat('X_MOPR_ID.X_Cena1'),ctArithmetic,1));
         if IntToStr(mCurrBO.GetFieldValueAsInteger('SolverRole_ID.X_Cena'))='1' then mbo.SetFieldValueAsFloat('U_Price',Nxroundbyvalue(mbo.GetFieldValueAsFloat('U_Quantity')*mbo.GetFieldValueAsFloat('X_MOPR_ID.X_Cena1'),ctArithmetic,1));
         if IntToStr(mCurrBO.GetFieldValueAsInteger('SolverRole_ID.X_Cena'))='2' then mbo.SetFieldValueAsFloat('U_Price',Nxroundbyvalue(mbo.GetFieldValueAsFloat('U_Quantity')*mbo.GetFieldValueAsFloat('X_MOPR_ID.X_Cena2'),ctArithmetic,1));
         if IntToStr(mCurrBO.GetFieldValueAsInteger('SolverRole_ID.X_Cena'))='3' then mbo.SetFieldValueAsFloat('U_Price',Nxroundbyvalue(mbo.GetFieldValueAsFloat('U_Quantity')*mbo.GetFieldValueAsFloat('X_MOPR_ID.X_Cena3'),ctArithmetic,1));
         if not(NxIsEmptyOID(mCurrBO.GetFieldValueAsString('SolverRole_ID.X_PriceDefinition_ID'))) then begin
          if not(NxIsEmptyOID(mStoreCard_ID)) then begin
           mSCBO:=mbo.ObjectSpace.CreateObject(Class_StoreCard);
           mSCBO.Load(mStoreCard_ID,nil);
           mPrice:=NxEvalObjectExprAsFloatDef(mBO,'NxGetStoreCardUnitPriceDef('+Quotedstr(mCurrBO.GetFieldValueAsString('X_PriceFirm_ID'))+', '+Quotedstr('')+', ' + QuotedStr(mStoreCard_ID) + ','+Quotedstr(mCurrBO.GetFieldValueAsString('SolverRole_ID.X_PriceDefinition_ID'))+', '+Quotedstr(mSCBO.Getfieldvalueasstring('MainUnitCode'))+',false,'+QuotedStr('0000CZK000')+','+inttostr(trunc(Date))+')',0);
           mbo.SetFieldValueAsFloat('U_Price',Nxroundbyvalue(mbo.GetFieldValueAsFloat('U_Quantity')*mPrice,ctArithmetic,1));
          end;
         end;
         mbo.SetFieldValueAsFloat('U_Price',Round(mBO.GetFieldValueAsFloat('U_Price')));
         NxScriptingLog.WriteEvent(logInfo,inttostr(i)+' MOPR: '+mbo.GetFieldValueAsString('X_MOPR_ID.X_KodKlaes')+' cena: '+FloatToStr(mbo.GetFieldValueAsFloat('U_Price'))+' OID: '+mbo.oid+' skupina: '+mCurrBO.GetFieldValueAsString('SolverRole_ID.ShortName')+' definice ceny: '+IntToStr(mCurrBO.GetFieldValueAsInteger('SolverRole_ID.X_Cena')));
         mbo.SetFieldValueAsDateTime('X_Date_Change',Now);
         if not(NxIsEmptyOID(mStoreCard_ID)) then begin
           mSCBO:=mbo.ObjectSpace.CreateObject(Class_StoreCard);
           mSCBO.Load(mStoreCard_ID,nil);
           mPrice:=NxEvalObjectExprAsFloatDef(mBO,'NxGetStoreCardUnitPriceDef('+Quotedstr(mCurrBO.GetFieldValueAsString('X_PriceFirm_ID'))+', '+Quotedstr('')+', ' + QuotedStr(mStoreCard_ID) + ','+Quotedstr('1100000101')+', '+Quotedstr(mSCBO.Getfieldvalueasstring('MainUnitCode'))+',false,'+QuotedStr('0000CZK000')+','+inttostr(trunc(Date))+')',0);
           if mPrice=0 then begin
              mOrder_ID:=mbo.ObjectSpace.SQLSelectFirstAsString('Select id from receivedorders where X_Zakazka='+QuotedStr(mCurrBO.GetFieldValueAsString('BusOrder_ID.Code')));
              if not(NxIsEmptyOID(mOrder_ID)) then begin
                mOrderBO:=mbo.ObjectSpace.CreateObject(Class_ReceivedOrder);
                mOrderBO.Load(mOrder_ID,nil);
                mRows:=mOrderBO.GetLoadedCollectionMonikerForFieldCode(mOrderBO.GetFieldCode('Rows'));
                for k:=0 to mrows.CountOfNotDeleted-1 do begin
                  mOrderRowBO:=mRows.BusinessObject[k];
                  if mOrderRowBO.GetFieldValueAsInteger('RowType')=2 then begin
                     if (mOrderRowBO.GetFieldValueAsString('U_Position')=mbo.GetFieldValueAsString('U_Position')) and
                      (mOrderRowBO.GetFieldValueAsString('X_kod_MOPR')=mbo.GetFieldValueAsString('X_MOPR_ID.X_KodKlaes')) then begin
                        mPrice:=mKoef1*mOrderRowBO.GetFieldValueAsFloat('TamountWithoutVAT');
                        mPriceMOPR:=True;
                      end;
                  end;
                end;
                mOrderBO.free;
              end;
           end;
           if mPriceMOPR then mBo.SetFieldValueAsFloat('U_FAPrice',NxRoundByValue(mPrice,ctArithmetic,1)) else
            mBo.SetFieldValueAsFloat('U_FAPrice',NxRoundByValue(mbo.GetFieldValueAsFloat('U_Quantity')*mPrice,ctArithmetic,1));
           mbo.SetFieldValueAsFloat('U_FAPrice',Round(mbo.GetFieldValueAsFloat('U_FAPrice')));
           mscbo.free;
         end;
         //mbo.SetFieldValueAsString('U_SolverName',self.GetFieldValueAsString('SolverRole_ID.Name'));
         mbo.save;

         mbo.free;
        end;
       end;
       TDynSiteForm(mSite).ActiveDataSet.RefreshCurrentItem;
       TDynSiteForm(mSite).ActiveDataSet.SeekID(mID);
end;

begin
end.