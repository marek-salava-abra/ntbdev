
procedure RowOperationOnExecute(Sender: TAction);
var
  mSite : TSiteForm;
  mForm : TForm;
  mBtn : TButton;
  mLbl : TLabel;
  cbStores : TComboBox;
  mRg : TRadioGroup;
  mRbS, mRbA : TRadioButton;
  mBookmark : TNxBookmarkList;
  mDBGrid : TMultiGrid;
  mActualRow : TBookmark;
  i : integer;
  mBO : TNxCustomBusinessObject;
  mMon : TNxCustomBusinessMonikerCollection;
begin
                        mDBGrid := TMultiGrid(NxFindChildControl(TDynSiteForm(NxFindSiteForm(Sender)).MainPanel, 'grdRows'));
                        mBookmark := mDBGrid.SelectedRows;
                        if Assigned(mBookmark) and (mBookMark.Count > 0) then begin
                          mActualRow := mDBGrid.DataSource.DataSet.GetBookmark;
                          for i := 0 to mBookMark.Count - 1 do begin
                            mDBGrid.DataSource.DataSet.GotoBookmark(mBookMark.items(i));
                            mDBGrid.DataSource.DataSet.Edit;
                            mDBGrid.DataSource.DataSet.FieldByName('Store_ID').AsString := iGetIDByCode(TDynSiteForm(NxFindSiteForm(Sender)).CurrentObject.ObjectSpace, 'Stores', cbStores.Text);
                //            mStore

                            mDBGrid.DataSource.DataSet.Cancel;
                            //mDBGrid.DataSource.DataSet.Refresh;
                          end;
                          if Assigned(mDBGrid) then mDBGrid.DataSource.DataSet.Refresh;
                          //mDBGrid.DataSource.DataSet.GotoBookmark(mActualRow);
                        end;



end;






{
Vyvolává se po vytvoření instance formuláře.
}
procedure FormCreate_Hook(Self: TSiteForm);
var

  mAction: TBasicAction;
  i: integer;
  mAct: TBasicAction;
begin


end;




function iGetIDByCode(AOS : TNxCustomObjectSpace; const ATableName : string; ACode : string) : TNxOID;
const
  cSQL = 'SELECT ID FROM %s WHERE Code=''%s'' AND Hidden=''N''';
var
  mR : TStrings;
begin
  Result := '';
  mR := TStringlist.Create;
  try
    AOS.SQLSelect(Format(cSQL, [ATableName, ACode]), mR);
    if mR.Count > 0 then
      Result := mR.strings[0];
  finally
    mR.Free;
  end;
end;

  {
Vyvoláva sa po vykonaní inicializácie agendy/formulára. V tomto okamihu je už na formulári dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
  mAction: TBasicAction;
  mMAction: TMultiAction;
  mCAction: TBasicAction;
  mAList: TActionList;
  i : integer;
  mUserFilter: Boolean;
  mUser: TNxCustomBusinessObject;
begin
  mUser := Self.BaseObjectSpace.CreateObject('22AHIVDVAVE13C5S00CA141B44');            // přihlášený uživatel
  try
      mUser.Load(Self.CompanyCache.GetUserID, nil);

    if copy(muser.GetFieldValueAsString('X_Button_parametr'),99,1)='1' then begin    // hromadná změna stavu
  //  NxShowSimpleMessage(copy(muser.GetFieldValueAsString('X_Button_parametr'),7,1),nil);
        mAction := Self.GetNewAction;
        mAction.ShowControl := True;
        mAction.ShowMenuItem := True;
        mAction.Caption := 'Oprava skladu';
        mAction.Hint := 'Oprava skladu';
        mAction.Category := 'tabDetail';
        mAction.OnExecute := @RowOperationOnExecute;

   end;
finally
    muser.free;
end;


end;



begin
end.