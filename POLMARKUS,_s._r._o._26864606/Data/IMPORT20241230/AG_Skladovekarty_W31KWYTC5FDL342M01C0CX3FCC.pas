procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := '## IMPORT ##';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportData;
end;

procedure ImportData(Sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mList:TStringList;
 mOpenDlg:TOpenDialog;
 i:integer;
 mMenuLinkBO, mBO:TNxCustomBusinessObject;
 mTempStr, mStoreCard_ID, mMenu1_ID, mMenu2_ID, mMenu3_ID, mMenu4_ID, mSMIL_ID:string;
 mID, mCODE, mNAME, mCODE_POLMARKUS_PL, mNAME_POLMARKUS_PL, mEAN, mNTWR, mNAZW, mGRUPA_1_POZIOM, mGRUPA_2_POZIOM, mGRUPA_3_POZIOM, mGRUPA_4_POZIOM, mPOLMARKUS_PRODUCENT_ID, mGRUPA_KOSZYKOWA, mKOSZYK, mPRODUCENT, mTEMP, mM_C_S:string;
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:=mSite.BaseObjectSpace;
 mList:=tstringlist.create;
 mOpenDlg := TOpenDialog.Create(Sender);
  if mOpenDlg.Execute then begin
    mList.LoadFromFile(mOpenDlg.FileName);
    if mList.Count>0 then begin
     WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
      for i:=0 to mlist.count-1 do begin
          mTempStr:=mList.strings[i];
          mID:=NxTrapStrTrim(mTempStr,';');
          mCODE:=NxTrapStrTrim(mTempStr,';');
          mNAME:=NxTrapStrTrim(mTempStr,';');
          mCODE_POLMARKUS_PL:=NxTrapStrTrim(mTempStr,';');
          mNAME_POLMARKUS_PL:=NxTrapStrTrim(mTempStr,';');
          mEAN:=NxTrapStrTrim(mTempStr,';');
          mNTWR:=NxTrapStrTrim(mTempStr,';');
          mNAZW:=NxTrapStrTrim(mTempStr,';');
          mGRUPA_1_POZIOM:=NxTrapStrTrim(mTempStr,';');
          mGRUPA_2_POZIOM:=NxTrapStrTrim(mTempStr,';');
          mGRUPA_3_POZIOM:=NxTrapStrTrim(mTempStr,';');
          mGRUPA_4_POZIOM:=NxTrapStrTrim(mTempStr,';');
          mPOLMARKUS_PRODUCENT_ID:=NxTrapStrTrim(mTempStr,';');
          mGRUPA_KOSZYKOWA:=NxTrapStrTrim(mTempStr,';');
          mKOSZYK:=NxTrapStrTrim(mTempStr,';');
          mPRODUCENT:=NxTrapStrTrim(mTempStr,';');
          mTEMP:=NxTrapStrTrim(mTempStr,';');
          mM_C_S:=NxTrapStrTrim(mTempStr,';');
          mStoreCard_ID:=mOS.SQLSelectFirstAsString('Select id from storecards where hidden=''N'' and id='+QuotedStr(mID),'');
          if not(NxIsEmptyOID(mStoreCard_ID)) then begin
            if not(NxIsBlank(mGRUPA_1_POZIOM)) then mMenu1_ID:=GetOrCreateMenu1(mOS,mGRUPA_1_POZIOM);
            if not(NxIsBlank(mGRUPA_2_POZIOM)) then mMenu2_ID:=GetOrCreateMenu23(mOS,mGRUPA_2_POZIOM, mMenu1_ID);
            if not(NxIsBlank(mGRUPA_3_POZIOM)) then mMenu3_ID:=GetOrCreateMenu23(mOS,mGRUPA_3_POZIOM, mMenu2_ID);
            if not(NxIsBlank(mGRUPA_4_POZIOM)) then mMenu4_ID:=GetOrCreateMenu23(mOS,mGRUPA_4_POZIOM, mMenu3_ID);
                 mSMIL_ID:=GetSMIL_ID(mOS, mStoreCard_ID,mMenu4_ID);
                  if NxIsEmptyOID(mSMIL_ID) then begin
                    mMenuLinkBO:=mOS.CreateObject(Class_StoreCardMenuItemLink);
                    mMenuLinkBO.New;
                    mMenuLinkBO.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
                    mMenuLinkBO.SetFieldValueAsString('StoreMenuItem_ID',mMenu4_ID);
                    mMenuLinkBO.SetFieldValueAsBoolean('IsBasicLink',false);
                    mMenuLinkBO.save;
                    mMenuLinkBO.free;
                  end;
            mBO:=mOS.CreateObject(Class_StoreCard);
            mBO.Load(mStoreCard_ID,nil);
            mBO.SetFieldValueAsString('X_PLProducer_ID',GetOrCreatePLProducer(mOS,mPOLMARKUS_PRODUCENT_ID,mPRODUCENT));
            mBO.SetFieldValueAsString('X_PL_Category_ID', GetOrCreatePLCategory(mOS,mGRUPA_KOSZYKOWA));
            mBO.SetFieldValueAsString('X_PL_SubCategory_ID',GetOrCreatePLCategory(mOS,mKOSZYK));
            mBO.SetFieldValueAsString('X_Temp',mTEMP);
            mBO.SetFieldValueAsString('X_M_C_S',mM_C_S);
            mbo.save;
          end;
         WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(mList.Count));
         WaitWin.StepIt;
      end;
     WaitWin.Stop;
     NxShowSimpleMessage('Nahráno '+IntToStr(mlist.count)+' karet.',mSite);
    end;
  end;
end;

function GetOrCreateMenu1(AOS:TNxCustomObjectSpace; aText:string):string;
var
 mBO:TNxCustomBusinessObject;
 mMenu_ID:string;
begin
   Result:='';
   mMenu_ID:=GetMenu_ID(AOS,aText);
   if (NxIsEmptyOID(mMenu_ID)) then begin
       mBO:=AOS.CreateObject(Class_StoreMenuItem);
       mbo.New;
       mBO.SetFieldValueAsString('Text',aText);
       mBo.save;
       Result:=mbo.OID;
       mbo.Free;
   end else begin
     Result:=mMenu_ID
   end;
end;

function GetOrCreatePLCategory(AOS:TNxCustomObjectSpace; aText:string):string;
var
 mBO:TNxCustomBusinessObject;
 mMaxCode, mPlCategory_ID:string;
begin
 mPlCategory_ID:=AOS.SQLSelectFirstAsString('Select id from defrolldata where name='+QuotedStr(aText)+
                                            ' and clsid='+QuotedStr(Class_PLCategories)+' and hidden=''N'' ','');
 if NxIsEmptyOID(mPlCategory_ID) then begin
   mBO:=aos.CreateObject(Class_PLCategories);
   mMaxCode:=aos.SQLSelectFirstAsString('Select max(code) from defrolldata where clsid='+QuotedStr(Class_PLCategories)+' and hidden=''N'' ','0');
   mMaxCode:= AnsiRightStr('000'+IntToStr(StrToInt(mMaxCode)+1),4);
   mbo.New;
   mBO.SetFieldValueAsString('Code',mMaxCode);
   mBO.SetFieldValueAsString('Name',aText);
   mbo.save;
   Result:=mbo.OID;
   mbo.free;

 end else
  Result:=mPlCategory_ID;

end;

Function GetOrCreatePLProducer(AOS:TNxCustomObjectSpace; aCode, aName:string):string;
var
 mBO:TNxCustomBusinessObject;
 mPLProducer_ID:string;
begin
 mPLProducer_ID:=AOS.SQLSelectFirstAsString('Select id from defrolldata where code='+QuotedStr(aCode)+' and name='+QuotedStr(aName)+
                                            ' and clsid='+QuotedStr(Class_PLProducers)+' and hidden=''N'' ','');
 if NxIsEmptyOID(mPLProducer_ID) then begin
   mBO:=aos.CreateObject(Class_PLProducers);
   mBO.new;
   mBO.SetFieldValueAsString('Code',aCode);
   mBO.SetFieldValueAsString('Name',aName);
   mbo.save;
   Result:=mBO.OID;
   mbo.free;
 end else
  Result:=mPLProducer_ID;
end;

function GetOrCreateMenu23(AOS:TNxCustomObjectSpace; aText,aParent_ID:string):string;
var
 mBO:TNxCustomBusinessObject;
 mMenu_ID:string;
begin
   Result:='';
   mMenu_ID:=GetMenu2_ID(AOS,aText,aParent_ID);
   if (NxIsEmptyOID(mMenu_ID)) then begin
       mBO:=AOS.CreateObject(Class_StoreMenuItem);
       mbo.New;
       mBO.SetFieldValueAsString('Text',aText);
       mBO.SetFieldValueAsString('Parent_ID',aParent_ID);
       mBo.save;
       Result:=mbo.OID;
       mbo.Free;
   end else begin
     Result:=mMenu_ID
   end;
end;

function GetMenu_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM StoreMenu WHERE Text=''%s''  and parent_id is null ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetMenu2_ID(AOS : TNxCustomObjectSpace; aCode, aParent_ID : string) : string;
const
  cSQL = 'SELECT ID FROM StoreMenu WHERE Text=''%s''  and parent_id=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode, aParent_ID]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetSMIL_ID(AOS : TNxCustomObjectSpace; aStoreCard_ID, aMenuItem_ID : string) : string;
const
  cSQL = 'SELECT ID FROM storecardmENUITEMLINKS WHERE StoreCard_ID=''%s'' and StoreMenuItem_ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aStoreCard_ID, aMenuItem_ID]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

begin
end.