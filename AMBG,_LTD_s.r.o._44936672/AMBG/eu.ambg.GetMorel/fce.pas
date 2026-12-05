
function GetParent_ID(AOS : TNxCustomObjectSpace; AValue : string) :String;
const
  cSQL = 'SELECT su.parent_id FROM storeeans se left join storeunits su on su.id=se.parent_id WHERE se.ean like ''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

function SelectBrandType(Asite: TSiteForm ;AOS: TNxCustomObjectSpace; var ACode: String): Integer;
var
  mForm: TForm;
  mButOK, mButCancel: TButton;
  mResult: Integer;
  mCombo: TComboBox;
  mEdit: TEdit;
begin
  if Asite <> nil then begin
    mForm := TForm.Create(ASite);
    mForm.Left := 300;
    mForm.Top := 300;
    mForm.Width := 370;
    mForm.Height := 200;
    mForm.Caption := 'Vyberte typ brandu nebo vložte kód skladové karty';

    mCombo:=TComboBox.Create(mForm);
    mCombo.Parent:=mForm;
    mCombo.Style:=csDropDownList;
    mCombo.Font.Size:=11;
    mCombo.Top:=8;
    mCombo.Left:=8;
    mCombo.Width:=300;
    mCombo.Items.Add('Thélios');
    mCombo.Items.Add('House brandy');
    mCombo.Items.Add('Marcolin');
    mCombo.Items.Add('Xavier Garcia');
    mCombo.Items.Add('Fisher Price');

    mEdit:=TEdit.Create(mForm);
    mEdit.Parent:=mForm;
    mEdit.Font.Size:=11;
    mEdit.Top:=58;
    mEdit.Left:=8;
    mEdit.Width:=300;

    mButOk := TButton.Create(mForm);
    mButOk.Parent := mForm;
    mButOk.Caption := 'Ok';
    mButOk.Top := 100;
    mButOk.Left := 100;
    mButOk.Height := 24;
    mButOk.Width := 62;
    mButOk.Default := True;
    mButOk.Cancel := False;
    mButOK.Enabled := True;
    mButOk.ModalResult := mrOk;

    mButCancel := TButton.Create(mForm);
    mButCancel.Parent := mForm;
    mButCancel.Caption := 'Cancel';
    mButCancel.Top := 100;
    mButCancel.Left := 180;
    mButCancel.Height := 24;
    mButCancel.Width := 62;
    mButCancel.Cancel := True;
    mButCancel.ModalResult := mrCancel;

    mResult:=mForm.ShowModal(ASite);

    if mResult = mrOk then begin
      ACode:=mEdit.Text;
      Result:=mCombo.ItemIndex;
    end
    else begin
      Result:=-1;
    end;
    mForm.Free;
  end;
end;


begin
end.