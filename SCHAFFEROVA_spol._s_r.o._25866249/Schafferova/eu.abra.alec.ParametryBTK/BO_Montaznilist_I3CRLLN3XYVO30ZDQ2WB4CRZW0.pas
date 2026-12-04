{
Vyvolává se po uložení vlastních dat objektu do databáze.
}
procedure BeforeSave_Hook(Self: TNxCustomBusinessObject);
var
  mBO: TNxCustomBusinessObject;
  mRows: TNxCustomBusinessMonikerCollection;
  mList, mElectricalTest, mExistingParams: TStringList;
  i, j, mCounter, mCategory: Integer;
  mExclude, mCardChanged: Boolean;
  mDataSet: TMemoryDataset;
begin
  //platí pro řady dokladů                                                                        SBTKp        SBTKv          SELE
  if (osNew in Self.State) and (Self.GetFieldValueAsString('ServiceDocument_ID.DocQueue_ID') in ['A510000101', 'CFQ0000101', 'A710000101']) then begin
    mRows:= Self.GetLoadedCollectionMonikerForFieldCode(Self.GetFieldCode('Rows'));
    mCounter:= 1;
    //projdeme řádky na ML a zkontrolujeme jestli má nějaká skladová karta na sobě uvedenou skupinu BTK
    for i:= 0 to mRows.Count -1 do begin
      if (not(NxIsEmptyOID(mRows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID.X_BTKGroup_ID')))) and (not(osMarkForDelete in mRows.BusinessObject[i].State)) then begin
        //mList:= TStringList.Create;
        try
          //dohledáme ke skupině jednotlivé parametry
          mDataSet := TMemoryDataSet.Create(nil);
          Self.ObjectSpace.SQLSelect2(
            ' SELECT X_Parameter_ID AS ParameterID, X_Exclude as Exclude, X_ParamCategory as Category FROM DefRollData '+
            ' WHERE CLSID=''2TIIQXNXIXK4B5CZUIZ20K2W10'' '+
            ' AND X_Value_ID ='+QuotedStr(mRows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID.X_BTKGroup_ID'))+
            ' AND X_Rel_Def = ''01'' '+
            ' ORDER BY X_PosIndex ', mDataSet);
          if mDataSet.Active then begin
            mDataSet.First;
            while not mDataSet.eof do begin
              {Self.ObjectSpace.SQLSelect(
              ' SELECT X_Parameter_ID FROM DefRollData '+
              ' WHERE CLSID=''2TIIQXNXIXK4B5CZUIZ20K2W10'' '+
              ' AND X_Value_ID ='+QuotedStr(mRows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID.X_BTKGroup_ID')), mList);  }
              //parametry založíme
              {for j:= 0 to mList.Count -1 do begin
                mCategory:= Self.ObjectSpace.SQLSelectFirstAsInteger(
                  ' SELECT X_ParamCategory FROM DefRollData '+
                  ' WHERE CLSID=''2TIIQXNXIXK4B5CZUIZ20K2W10'' '+
                  ' AND X_Value_ID ='+QuotedStr(mRows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID.X_BTKGroup_ID'))+
                  ' AND X_Rel_Def = ''01'' '+
                  ' AND X_Parameter_ID ='+QuotedStr(mList[j]));   }
              mBO:= Self.ObjectSpace.CreateObject('2TIIQXNXIXK4B5CZUIZ20K2W10');
              try
                mBO.New;
                mBO.SetFieldValueAsString('X_Rel_Def', '03');
                mBO.SetFieldValueAsString('X_PosIndex', NxPadL(IntToStr(mCounter),2,'0'));
                mBO.SetFieldValueAsString('X_Parameter_ID', mDataSet.FieldByName('ParameterID').AsString);                //mList[j]
                mBO.SetFieldValueAsString('X_Value_ID', Self.GetFieldValueAsString('ServiceDocument_ID'));
                mBO.SetFieldValueAsInteger('X_ParamCategory', mDataSet.FieldByName('Category').AsInteger);                //mCategory
                mBO.SetFieldValueAsBoolean('X_Exclude', NxStrToBool(mDataSet.FieldByName('Exclude').AsString));
                mBO.SetFieldValueAsBoolean('X_BTKTaskBoolean', true);
                try
                  mBO.Save;
                  mCounter:= mCounter + 1;
                except
                  NxShowSimpleMessage(ExceptionMessage, nil);
                end;
              finally
                mBO.Free;
              end;
              mDataSet.Next;
            end;
          end;
        finally
          //mList.Free;
          mDataSet.Free;
        end;
      end;
    end;
  end;
  if not(osNew in Self.State) and (Self.GetFieldValueAsString('ServiceDocument_ID.DocQueue_ID') in ['A510000101', 'CFQ0000101', 'A710000101']) then begin
    mCardChanged:= false;
    mRows:= Self.GetLoadedCollectionMonikerForFieldCode(Self.GetFieldCode('Rows'));
    mCounter:= 1;
    //projdeme řádky na ML a zkontrolujeme jestli má nějaká skladová karta na sobě uvedenou skupinu BTK
    for i:= 0 to mRows.Count -1 do begin
      if (mRows.BusinessObject[i].GetFieldValueAsInteger('ItemType') = 0) and
        ((mRows.BusinessObject[i].DifferentFromOriginal_1('StoreCard_ID')) or (osMarkForDelete in mRows.BusinessObject[i].State) or (osNew in mRows.BusinessObject[i].State)) then begin
        mCardChanged:= True;
      end;
    end;
    //NxShowSimpleMessage(NxBoolToLanguage(mCardChanged), nil);
    if CFxNxRuntime.NxGetEnvironmentType = reRuntimeExe then begin
      if (mCardChanged) and (NxMessageBox('Dotaz', 'Byla provedena změněna v řádcích montážního listu, přejete si přegenerovat kontrolní body BTK?', mdConfirm, mdbYesNo, mrNo, nil, false, nil)=mrYes) then begin
        mExistingParams:= TStringList.Create;
        try
          Self.ObjectSpace.SQLSelect(
            ' SELECT ID FROM DefRollData '+
            ' WHERE CLSID=''2TIIQXNXIXK4B5CZUIZ20K2W10'' '+
            ' AND X_Value_ID='+QuotedStr(Self.GetFieldValueAsString('ServiceDocument_ID')), mExistingParams);
          for j:= 0 to mExistingParams.Count -1 do begin
            mBO:= Self.ObjectSpace.CreateObject('2TIIQXNXIXK4B5CZUIZ20K2W10');
            try
              mBO.Load(mExistingParams[j], nil);
              mBO.Delete;
            finally
              mBO.Free;
            end;
          end;
        finally
          mExistingParams.Free;
        end;

        for i:= 0 to mRows.Count -1 do begin
          if (not(NxIsEmptyOID(mRows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID.X_BTKGroup_ID')))) and (not(osMarkForDelete in mRows.BusinessObject[i].State)) then begin
            try
              //dohledáme ke skupině jednotlivé parametry
              mDataSet := TMemoryDataSet.Create(nil);
              Self.ObjectSpace.SQLSelect2(
                ' SELECT X_Parameter_ID AS ParameterID, X_Exclude as Exclude, X_ParamCategory as Category FROM DefRollData '+
                ' WHERE CLSID=''2TIIQXNXIXK4B5CZUIZ20K2W10'' '+
                ' AND X_Value_ID ='+QuotedStr(mRows.BusinessObject[i].GetFieldValueAsString('StoreCard_ID.X_BTKGroup_ID'))+
                ' AND X_Rel_Def = ''01'' '+
                ' ORDER BY X_PosIndex ', mDataSet);
              if mDataSet.Active then begin
                mDataSet.First;
                while not mDataSet.eof do begin
                  mBO:= Self.ObjectSpace.CreateObject('2TIIQXNXIXK4B5CZUIZ20K2W10');
                  try
                    mBO.New;
                    mBO.SetFieldValueAsString('X_Rel_Def', '03');
                    mBO.SetFieldValueAsString('X_PosIndex', NxPadL(IntToStr(mCounter),2,'0'));
                    mBO.SetFieldValueAsString('X_Parameter_ID', mDataSet.FieldByName('ParameterID').AsString);                //mList[j]
                    mBO.SetFieldValueAsString('X_Value_ID', Self.GetFieldValueAsString('ServiceDocument_ID'));
                    mBO.SetFieldValueAsInteger('X_ParamCategory', mDataSet.FieldByName('Category').AsInteger);                //mCategory
                    mBO.SetFieldValueAsBoolean('X_Exclude', NxStrToBool(mDataSet.FieldByName('Exclude').AsString));
                    mBO.SetFieldValueAsBoolean('X_BTKTaskBoolean', true);
                    try
                      mBO.Save;
                      mCounter:= mCounter + 1;
                    except
                      NxShowSimpleMessage(ExceptionMessage, nil);
                    end;
                  finally
                    mBO.Free;
                  end;
                  mDataSet.Next;
                end;
              end;
            finally
              //mList.Free;
              mDataSet.Free;
            end;
          end;
        end;
      end;
    end;
  end;
end;



begin
end.