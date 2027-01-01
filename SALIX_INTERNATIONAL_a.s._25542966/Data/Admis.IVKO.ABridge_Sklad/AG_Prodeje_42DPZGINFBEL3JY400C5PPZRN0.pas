
procedure _InitSelf_PostHook(Self: TSiteForm);
var
  mMAction: TNxMultiAction;
begin
  mMAction := Self.GetNewMultiAction;
  mMAction.ShowControl := True;
  mMAction.ShowMenuItem := True;
  mMAction.Hint := 'Change State 1';
  mMAction.Caption := 'Change State 1';
  // mMAction.Items.Add('Next');
  mMAction.Category := 'tabList';
  mMAction.OnExecuteItem := @ChangeState;
end;

procedure ChangeState(Sender: TObject; Index: integer);
var
  I, J, N: integer;
  bContinue: Boolean;
  sMSG: string;
  mSite: TSiteForm;
  osMain: TNxCustomObjectSpace;
  mIDs: TStringList;
  rKurz: Real;
begin
  if Sender is TComponent then begin
    mSite := NxFindSiteForm(TComponent(Sender));
    if Assigned(mSite) then begin
      if mSite is TDynSiteForm then begin
        if Not TDynSiteForm(mSite).Edit then begin
          try

            mIDs := TStringList.Create;
            TDynSiteForm(mSite).FillListWithSelectedRows(mIDs);
            osMain := TDynSiteForm(mSite).BaseObjectSpace;
            for I := 0 to mIDs.Count - 1 do begin
              osMain.SQLExecute('UPDATE POSSummaredDocuments SET X_ABridge_State=1 WHERE ID=' + QuotedStr(mIDs[I]));
            end;

          finally
            mIDs.Free;
          end;
        end
        else ShowMessage('Nesmí být rozeditována faktura!');
      end;
    end;
  end;
end;

begin
end.