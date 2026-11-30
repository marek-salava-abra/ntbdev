 procedure FormCreate_Hook(Self: TSiteForm);
//třída TSiteForm - pro všechny agendy
var
  mAction1: TBasicAction;
  //třída TBasicAction vygeneruje tlačítko a položku menu
begin
  // Vytvořime novou akci v agendě
  mAction1 :=  Self.GetNewAction;
  mAction1.ShowControl := True;
  mAction1.ShowMenuItem := True;
  mAction1.Caption := 'Import';
  mAction1.Hint := 'import číselníku z CSV (kod;nazev;typ)';
  mAction1.Category := 'tabList,tabDetail';
  mAction1.OnExecute := @ImportKross;
end;

procedure ImportKross(sender:TComponent);
var mList, mListSQL, mListRow : TStringList;
     i : integer;
     mBO : TNxCustombusinessobject;
     mfileName : String;
begin

  try
    mBO := Sender.Site.BaseObjectSpace.CreateObject(Class_KrossCategories);
    mList := TStringList.Create();
    mListSQL := tStringList.Create();
    mListRow := tStringList.Create();
    if  PromptForFileName(mFileName,'*.csv','*.csv','Výběr souboru pro import','', false, Sender.Site ) then
    begin
      mList.LoadFromFile(mFileName,TEncoding.NewEncoding(1250));
      for i := 0 to mList.Count -1 do
      begin
        mListSQL.Clear;
        mListRow.Clear;
        NxtrapStrToStrings(mList[i],';', mListRow);
        if mListRow[0] <> '' then
        begin
          Sender.Site.BaseObjectSpace.SQLSelect('select id from defrolldata where hidden = ''N'' and clsid = '''+Class_KrossCategories+ ''' and code = ''' + mListrow[0]+'''',mListSQL);
          if mListSQL.Count > 0 then
            mBO.Load(mListSQL[0], nil)
          else
          begin
            mBO.New;
            mBO.Prefill;
          end;
          mBO.SetFieldValueAsString('Code',mListRow[0]);
          mBO.SetFieldValueAsString('Name',NxLeft(mListRow[1],50));
          if mListRow.Count > 2 then
            mBO.SetFieldValueAsString('X_GroupCode',NxLeft(mListRow[2],20));
          mBO.Save;
        end;
      end;
    end;
  finally
    mBo.Free;
    mList.Free;
    mListSQL.Free;
    mListRow.Free;
  end;
end;

begin
end.