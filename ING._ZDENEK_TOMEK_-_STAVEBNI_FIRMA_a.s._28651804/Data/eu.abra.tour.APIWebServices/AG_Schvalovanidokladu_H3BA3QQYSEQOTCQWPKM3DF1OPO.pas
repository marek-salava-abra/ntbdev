
uses
  'eu.abra.tour.APIWebServices.Lib';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
begin
  maction := Self.GetNewAction;
  mAction.Category := 'tabList,tabDocConfirmation';
  mAction.Name := 'actZobrazitPrilohu';
  mAction.ShowMenuItem := True;
  mAction.ShowControl := True;
  mAction.Caption := 'Zobrazit přílohu';
  mAction.Hint := 'Zobrazí přílohu vybraného dokladu';
  mAction.OnExecute := @actZobrazitPrilohuExecute;

end;


procedure actZobrazitPrilohuExecute(Sender: TObject);
var
  mSite: TSiteForm;
  mRow, mBO, mDocument, mContent, mData: TNxCustomBusinessObject;
  mCol: TNxCustomBusinessMonikerCollection;
  mMoniker: TNxBusinessMoniker;
  mOS: TNxCustomObjectSpace;
  mRelDef: Integer;
  mIDs: TStringList;
  mFieldValue: TNxParameters;
  mFieldName: TStringList;
  mStream: TMemoryStream;
  mDocDescription, mContentDescription, mFileName, mPath: string;
  mMemData: TMemoryDataset;
  mDialog: TForm;
  i, j: Integer;
begin
  mSite := TComponent(Sender).Site;
  if Assigned(mSite) and (mSite is TDynSiteForm) then
  begin
    try
      if Assigned(TDynSiteForm(mSite).CurrentObject) then
        mRow := TDynSiteForm(mSite).CurrentObject;
    except
    end;

    if Assigned(mRow) then
    begin
      mBO := TNxRowBusinessObject(mRow).Header.BusinessObject;

      // Nacteme si objekt a z nej zjistime typ schvalovaneho dokladu
      if mBO.GetFieldValueAsString('DocType') = '03' then
        mRelDef := 600
      else if mBO.GetFieldValueAsString('DocType') = '04' then
        mRelDef := 601
      else if mBO.GetFieldValueAsString('DocType') = 'IF' then
        mRelDef := 675
      else if mBO.GetFieldValueAsString('DocType') = 'DO' then
        mRelDef := 999
      else
        mRelDef := 0;

      if mRelDef > 0 then
      begin
        mOS := mBO.ObjectSpace;

        mIDs := TStringList.Create;
        try
          if mRelDef <> 999 then
            SQLMultiSelect(mOS, Format(cRelatedDocs, [mRelDef, mBO.GetFieldValueAsString('Document_ID')]), mIDs)
          else
            mIDs.Add(mBO.GetFieldValueAsString('Document_ID'));

          if mIDs.Count > 0 then
          begin
            mDialog := TForm.Create(mSite);
            try
              mDialog.Caption := 'Výběr souboru';

              mMemData := CreateMemData(mDialog);
              if mMemData.Active then
                mMemData.Close;
              mMemData.Open;

              PrepareDialog(mDialog, mMemData);

              for i := 0 to mIDs.Count - 1 do
              begin
                // Zatim budeme podporovat zobrazeni pouze prvniho dokladu
                mDocument := mOS.CreateObject(Class_Document);
                try
                  if mDocument.Test(mIDs[i]) then
                  begin
                    mDocument.Load(mIDs[i], nil);
                    mDocDescription := mDocument.GetFieldValueAsString('Description');
                    mCol := mDocument.GetLoadedCollectionMonikerForFieldCode(mDocument.GetFieldCode('Contents'));
                    if mCol.Count > 0 then
                    begin
                      for j := 0 to mCol.Count - 1 do
                      begin
                        mContent := mCol.BusinessObject[j];
                        mContentDescription := mContent.GetFieldValueAsString('Description');
                        mFileName := mContent.GetFieldValueAsString('FileName');
                        mMoniker := mContent.GetMonikerForFieldCode(mContent.GetFieldCode('Data_ID'));
                        if not mMoniker.IsNull then
                        begin
                          mData := mMoniker.BusinessObject;

                          mFieldValue:= TNxParameters.Create;
                          try
                            mFieldName:= TStringList.Create;
                            try
                              mFieldName.Text:= 'BlobData';

                              mData.GetFields(mFieldName, mFieldValue);
                              mData.GetFieldValues(mFieldValue);
                              if mFieldValue.Params[0] is TNxRawParameter then
                              begin
                                mStream := TMemoryStream.Create;
                                try
                                  TNxRawParameter(mFieldValue.Params[0]).SaveDataToStream(mStream);
                                  mPath := NxAddPathDelimiter(NxGetTempDir) + mFileName;
                                  mStream.SaveToFile(mPath);
                                  if FileExists(mPath) then
                                  begin
                                    mMemData.Append;
                                    mMemData.FieldByName('fldDocDescription').AsString := mDocDescription;
                                    mMemData.FieldByName('fldContentDescription').AsString := mContentDescription;
                                    mMemData.FieldByName('fldContentFileName').AsString := mFileName;
                                    mMemData.FieldByName('fldContentPath').AsString := mPath;
                                    mMemData.Post;
                                  end;
                                finally
                                  mStream.Free;
                                end;
                              end;

                            finally
                              mFieldName.Free;
                            end;
                          finally
                            mFieldValue.Free;
                          end;
                        end;
                      end;
                    end;
                  end;
                finally
                  mDocument.Free;
                end;
              end;

              if (mMemData.RecordCount = 1) or ((mMemData.RecordCount > 0) and (mDialog.ShowModal(mSite) = mrOk)) then
                ShellApi.OpenFile(mMemData.FieldByName('fldContentPath').AsString);
            finally
              mDialog.Free;
            end;
          end;
        finally
          mIDs.Free;
        end;
      end;
    end;
  end;
end;

begin
end.
