uses 'eu.kovo.acc.ParseData', 'eu.kovo.acc.Progress';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Import majetku';
  mAction.Items.Add('Nový import');
  //mAction.Items.Add('Revize');
  mAction.Hint := 'Provede import z csv';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @ImportData;

end;

procedure ImportData(sender:Tcomponent; index:integer);
var
 mSite:TsiteForm;
 mOS:TNxCustomObjectSpace;
 mSMBO, mBlobData:TNxCustomBusinessObject;
 mPLRows:TNxCustomBusinessMonikerCollection;
 mPLRow:TNxCustomBusinessObject;
 mList, mKeyList:TStringList;
 mopenDLG:TOpenDialog;
 mParams, mParRow : TNxParameters;
 i, j, k, z:integer;
 mFirm_ID:String;
 mNew:Boolean;
 mGRows : TMultiGrid;
 mString, mTmpStr:String;
 mCislo, mKategorie, mDruh, mName, mLongName, mCount,mVyrCis, mDatum, mOdOs, mStredisko,mZak, mCena, mDoklad:string;
begin
mSite:=TComponent(sender).DynSite;
 mOS:=msite.BaseObjectSpace;
 if index=0 then begin
  mOpenDlg := TOpenDialog.Create(Sender);
  try
    if mOpenDlg.Execute then begin
      try
        mList := TStringList.Create;
        mList.LoadFromFile(mOpenDlg.FileName);
        j:=mList.count;
        try
           ProgressInit(mSite, 'Import karet..', j);
           for i := 0 to j - 1 do begin
                     //mCislo:=NxTrapStrTrim(mlist.Strings[i],';');
                     mKategorie:=NxTrapStrTrim(mlist.Strings[i],';');
                     mDruh:=NxTrapStrTrim(mlist.Strings[i],';');
                     mName:=NxTrapStrTrim(mlist.Strings[i],';');
                     mLongName:=NxTrapStrTrim(mlist.Strings[i],';');
                     mCount:=NxTrapStrTrim(mlist.Strings[i],';');
                     mVyrCis:=NxTrapStrTrim(mlist.Strings[i],';');
                     mDatum:=NxTrapStrTrim(mlist.Strings[i],';');
                     mOdOs:=NxTrapStrTrim(mlist.Strings[i],';');
                     mStredisko:=NxTrapStrTrim(mlist.Strings[i],';');
                     mZak:=NxTrapStrTrim(mlist.Strings[i],';');
                     mCena:=NxTrapStrTrim(mlist.Strings[i],';');
                     mDoklad:=NxTrapStrTrim(mlist.Strings[i],';');

                     mSMBO:=mos.CreateObject(Class_SmallAssetCard);
                     mSMBO.new;
                     mSMBO.prefill;
                     //mSMBO.SetFieldValueAsString('InventoryNr', mCislo);
                     mSmbo.SetFieldValueAsString('X_DruhStroje_ID',GetDruh_ID(mOS,mDruh));
                     mSMBO.SetFieldValueAsString('X_Kategorie_ID',GetKategorie_ID(mOS,mKategorie));
                     mSMBO.SetFieldValueAsString('Name',AnsiLeftStr(mName,50));
                     mSMBO.SetFieldValueAsString('Note',mName+#13#10+#13#10+mVyrCis);
                     mSMBO.SetFieldValueAsString('AssetLocation_ID','2000000101');
                     mSMBO.SetFieldValueAsString('Responsible_ID',GetResponsible_ID(mOS, mOdOs));
                     mSMBo.SetFieldValueAsString('ExpensesDivision_ID',GetDivision_ID(mOS, mStredisko));
                     mSMBo.SetFieldValueAsString('EvidenceDivision_ID',GetDivision_ID(mOS, mStredisko));
                     msmbo.SetFieldValueAsString('ProductNr',AnsiLeftStr(mVyrCis,20));
                     msmbo.SetFieldValueAsDateTime('PurchaseDate$date',StrToDate(mDatum));
                     mSMBO.SetFieldValueAsFloat('PurchasePrice',NxIBStrToFloat(NxSearchReplace(mCena,' ','',[srAll])));
                     msmbo.SetFieldValueAsFloat('Quantity',NxIBStrToFloat(mCount));
                     mSMBO.SetFieldValueAsString('BusOrder_ID',GetBusOrder_ID(mOS,mZak));
                     msmbo.SetFieldValueAsString('Code',mDoklad);
                     mSMBO.save;
                     mSMBO.free;
           ProgressSetPos(i+1);
           end;



        finally
          ProgressDispose();

        end;
      finally
      end;
    end;
  finally
  end;
 end;

end;

function GetDivision_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM Divisions WHERE Code=''%s'' and hidden=''N'' ';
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

function GetBusOrder_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM BusOrders WHERE Code=''%s''  and hidden=''N'' ';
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


function GetResponsible_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM assetresponsibles WHERE Person_ID=''%s''  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:='1120000101'
  finally
    mList.Free;
  end;
end;

function GetDruh_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM defrolldata WHERE clsid=''GQQJW5ASQSO43E1IMRQ2YEZY2C'' and  Name=''%s''  ';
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

function GetKategorie_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM defrolldata WHERE clsid=''QSFLI2HEZPA4VISIBYN4SBZXHS'' and  CODE=''%s''  ';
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


begin
end.