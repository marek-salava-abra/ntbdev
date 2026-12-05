procedure InitSite_Hook(Self: TSiteForm);
  var
  mAction: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.Name := 'FloresUserGen';
  mAction.Category := 'tabList,tabDetail';
  mAction.Caption := 'Gen. kód uživ.';
  mAction.ShowMenuItem := True;
  mAction.ShowControl := True;
  mAction.OnExecute := @generateUserCode;
end;

procedure generateUserCode(Sender: TObject);
var
  mSite: TSiteForm;
  mIDs: TStringList;
  i: integer;
  mBO: TNxCustomBusinessObject;
begin
  if Sender is TSiteForm then
    mSite := TSiteForm(Sender)
  else
    mSite := NxFindSiteForm(TComponent(Sender));
  if Assigned(mSite) and (mSite is TRollSiteForm) then
    begin
      mIDs:= TStringList.Create;
      mBO:= TBusRollSiteForm(mSite).CurrentObject;
      Try
        TRollSiteForm(mSite).FillListWithSelectedRows(mIDs);
        for i:= 0 to mIDs.Count -1 do begin
          mBO.Load(mIDs.Strings[i], nil);
          if mBO.GetFieldValueAsString('X_Password') = '' then mBO.SetFieldValueAsString('X_Password', GenerateNum(8)); //GenerateNum - lze nastavit délku kódu
          mBO.Save;
        end;
      finally
        mIDs.Free;
        mBO.Free;
        TBusRollSiteForm(mSite).RefreshData;
      end;
    end;
end;

function GenerateNum(AChrCount: Integer): String;
Var
  i: integer;
  mResult, mSwitchResult: string;
  mSwitch: Array of string;

begin
  mResult:= '';
  SetLength(mSwitch,3);
  Randomize;
//Generuje pseudo-náhodný string o délce [AChrCount], složený z velkých a malých písmen a číslic
  for i := 0 to AChrCount -1 do begin
    mSwitch[0]:= (Chr(ord('a') + RandomRange(0, 26)));
    mSwitch[1]:= (Chr(ord('A') + RandomRange(0, 26)));
    mSwitch[2]:= (Chr(ord('0') + RandomRange(0, 10)));
    mResult:= mResult + mSwitch[RandomRange(0, 3)];
  end;
  Result := mResult;
end;


begin
end.