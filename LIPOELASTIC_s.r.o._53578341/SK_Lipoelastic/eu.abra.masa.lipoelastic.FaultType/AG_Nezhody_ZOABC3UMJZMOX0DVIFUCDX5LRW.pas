procedure InitSite_Hook(Self: TSiteForm);
var
   pnDetail: TPanel;
   mMaterial: TCheckBox;
begin
    pnDetail:= TPanel(Self.FindChildControl('pnDetail'));
    CreateLabel('Material', 'Typ nezhody', 24, 100, -1, 10,[fsNormal],TLabel(Self.FindChildControl('lblCode')).Parent);
    mMaterial:= TCheckBox.Create(Self);
    With mMaterial do
    begin
      Parent := pnDetail;
      Top:= 123;
      Left:= 24;
      Name:= 'Material';
      Width:= 200;
      Height:= 18;
      Caption:= 'Materiálová nezhoda';
      Checked:= False;
      WordWrap:= True;
      OnClick:= @OnMaterialChange;
      OnExit:=@OnMaterialChange;
    end;
end;

function CreateLabel(AName, ACaption: String; ALeft, ATop, AWidth, AFontSize: Integer; AFontStyles: TFontStyles; AParent: TWinControl): TLabel;
var mLbl: TLabel;
  mFont: TFont;
begin
  mLbl:= TLabel.Create(AParent);
  mLbl.Name:= 'lbl_'+AName;
  mLbl.Parent:= AParent;
  mLbl.Top:= ATop;
  mLbl.Left:= ALeft;
  if AWidth <> -1 then
  begin
    mLbl.AutoSize:= False;
    mLbl.Width:= AWidth;
  end else
    mLbl.AutoSize:= True;
  mLbl.Caption:= ACaption;

  mFont := mLbl.Font;
  if AFontSize >= 0 then
    mFont.Size := AFontSize;
  mFont.Style := AFontStyles;

  Result:= mLbl;
end;

procedure OnMaterialChange(Sender: TCheckBox);
begin
   TBusRollSiteForm(Sender.Site).CurrentObject.SetFieldValueAsBoolean('X_Material',Sender.Checked);
end;

procedure _MainDatasetAfterScroll_Hook(Self: TBusRollSiteForm);
begin
  if Assigned( Self.FindChildControl('Material')) then begin
    TCheckBox(Self.FindChildControl('Material')).Checked:= Self.CurrentObject.GetFieldValueAsBoolean('X_Material');
  end;
end;


begin
end.