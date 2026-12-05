procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '## opakovaně založí parametr ##';
  mAction.Items.Add('Opakovaně založí parametr');
  mAction.Hint := 'Import';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @CreateParam;
end;

Procedure CreateParam(sender:TComponent);
Var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mParam_ID:string;
 mParamBO:TNxCustomBusinessObject;
begin
 mSite:=TComponent(sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;

            mParam_ID:=mOS.SQLSelectFirstAsString('Select id from defrolldata where clsid=''1NPNI4M2JIVOFBV23CHPHFPN5W'' and code='+QuotedStr('E-Sun')+' and hidden=''N'' ','');
               OutputDebugString('sloupec 55 id param '+mParam_ID);
               if not(NxIsEmptyOID(mParam_ID)) then begin
                 mParamBO:=mOS.CreateObject(Class_StoreCardProperties);
                 mParamBO.new;
                 mParamBO.prefill;
                 mParamBO.SetFieldValueAsString('X_StoreCard_ID','~00000085R');
                 mParamBO.SetFieldValueAsString('X_Property_ID','~000000418');
                 mParamBO.SetFieldValueAsString('X_StoreCardType_ID','~000000419');
                 mParamBO.SetFieldValueAsString('X_RollValue',mParam_ID);
                 OutputDebugString(' id param '+mParamBO.GetFieldValueAsString('X_RollValue')+' '+mParamBO.GetFieldValueAsString('X_StoreCardType_ID'));
                 mParamBO.SetFieldValueAsString('X_PosIndex', IntToStr(GetPosIndexFromSCParams(mOS, '~00000085R') + 10));
                 mParamBO.save;
                 mParamBO.free;
               end;
end;

function GetPosIndexFromSCParams(AOS: TNxCustomObjectSpace; AStorecardID: string): integer;
var mSQL: String;
    mStr: TStrings;
    mStrPosIndex: String;
    mPosInt: Integer;
begin
  result := 0;
  mSQL := 'Select max(X_PosIndex) from DefRollData where CLSID=' + QuotedStr(Class_StoreCardProperties) + ' and X_Storecard_ID=' + QuotedStr(AStorecardID);
  mStr := TStringList.Create;
  AOS.SQLSelect(mSQL, mStr);
  try
    if mStr.Count >0 then begin
     mStrPosIndex := mStr.Strings[0];
     if TryStrToInt(mStrPosIndex, mPosInt) then begin
       result := mPosInt;
     end;
    end;
  finally
    mStr.Free;
  end;
end;

begin
end.