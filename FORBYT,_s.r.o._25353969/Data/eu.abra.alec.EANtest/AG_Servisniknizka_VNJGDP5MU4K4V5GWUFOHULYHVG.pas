uses 'eu.abra.alec.forbyt.SCImport.fce';
procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'Lastest EAN';
  mAction.Hint := 'Lastest EAN';
  mAction.Category := 'tabList';
  mAction.OnExecute := @exeGetLatestEAN;
end;

procedure exeGetLatestEAN(Sender: TObject);
var
  mSite: TSiteForm;
  mBO : TNxCustomBusinessObject;
  mMainUnitCode : string;
  mUnits : TNxCustomBusinessMonikerCollection;
  i,a : integer;
  mUnit : TNxCustomBusinessObject;
  mEAN : string;
  mIDs, mEANList: TStringList;
  mOS: TNxCustomObjectSpace;
begin
  try
    mSite := TComponent(Sender).Site;
    mOS := mSite.SiteContext.GetObjectSpace;
    mEANList:= TStringList.Create;
    GetLatestEAN (mOS, '8591034', 13);
    {

    mOS.SQLSelect('SELECT DISTINCT LEFT(RIGHT(SU.EAN,6), 5) FROM StoreUnits SU WHERE SU.EAN LIKE ''8591034______'' ORDER BY EAN', mEANList);
    for i:=0 to mEANList.Count-1 do begin
      if StrToInt(mEANList[i]) + 1 <> StrToInt(mEANList[i+1]) then begin
        NxShowSimpleMessage(mEANList[i], mSite);
        exit;
      end;
    end;}
  except
    NxShowSimpleMessage('Jejda chybka! '+ ExceptionMessage, mSite);
    mEANList.Free;
  end;
  mEANList.Free;
end;

begin
end.