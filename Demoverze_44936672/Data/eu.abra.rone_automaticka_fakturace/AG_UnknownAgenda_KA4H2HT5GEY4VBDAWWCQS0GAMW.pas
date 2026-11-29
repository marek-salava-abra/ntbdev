uses 'eu.abra.rone_automaticka_fakturace.Constants';

procedure cbeReportIDExit(Sender: TRollComboEdit);
begin
  Sender.Parameters.Clear;
  Sender.Parameters.add('_PROGPOINT=00000000000000000000000000');
end;

procedure cbeReportIDButtonClick(Sender: TRollComboEdit);
var mParam, mX: string;
    mSite: TBusRollSiteForm;
begin
  mSite:= TBusRollSiteForm(Sender.Site);
  mX:= mSite.CurrentObject.GetFieldValueAsString('U_DocumentType');
  Sender.Parameters.Clear;
  if mX = '03' then
    Sender.Parameters.add('_PROGPOINT=MASKJM5IU3D13ACP03KIU0CLP4') else
  if mX = '10' then
    Sender.Parameters.add('_PROGPOINT=SGSTXJVRM3DL35J301C0CX3F40') else
    Sender.Parameters.add('_PROGPOINT=FFFFFFFFFFFFFFFFFFFFFFFFFZ');
end;

procedure EdtClick(Sender: TButton);
var mStr, mParam: String;
    mSite: TSiteForm;
    mCombo: TRollComboEdit;
    mMemo: TMemo;
begin
  mCombo:= TRollComboEdit(Sender.Site.FindChildControl('cbeDocumentType'));
  if mCombo.DataText = '03' then
    mParam:= 'O3BDOKTWEFD13ACM03KIU0CLP4' else
  if mCombo.DataText = '10' then
    mParam:= 'WEN033MLM3DL35J301C0CX3F40' else
    Exit;
  mMemo:= TMemo(IntToObj(Sender.Tag));
  mStr:= mMemo.Lines.Text;
  NxEditObjectExpr(Sender.Site.SiteContext, mParam, '', mStr);
  mMemo.Lines.Text:= mStr;
end;

procedure ProcessingTypeChange(Sender: TComboBox);
var mExport: Boolean;
    mFrm: TForm;
begin
  if (Sender.Field = nil) then
    exit;
  mExport:= Sender.Field.AsInteger = 2;
  mFrm:= Sender.GetParentForm();
  mFrm.FindChildControl('cbeReportID').Visible:= not mExport;
  mFrm.FindChildControl('cbeReportIDLabel').Visible:= not mExport;
  mFrm.FindChildControl('cbeExportID').Visible:= mExport;
  mFrm.FindChildControl('cbeExportIDLabel').Visible:= mExport;
//'';
end;

procedure InitSite_Hook(Self: TSiteForm);
var mStrFieldDef: TFieldDef;
    mStrField: TField;
    mControl: TControl;
    mParent: TWinControl;
    mEdt: TEdit;
    mDataSource: TDataSource;
    mLbl1: TLabel;
    mExp: TMemo;
    mTop, mLeft: Integer;
begin
  mControl:= Self.FindChildControl('tabDetail');
  mControl:= Self.FindChildControl('pnDetail');
  mEdt:= TEdit(Self.FindChildControl('edCode'));
  mParent:= TWinControl(Self.FindChildControl('pnDetailTop'));
  mDataSource:= mEdt.DataSource;
  Self.FindChildControl('pnUserDefinedForm').Hide;
//  mEdt.Hide;
//  NxFindChildControl(TWinControl(mControl), 'edName').Hide;
//  NxFindChildControl(TWinControl(mControl), 'lblCode').Hide;
//  NxFindChildControl(TWinControl(mControl), 'lblName').Hide;
  mStrFieldDef:= TFieldDef.Create(mDataSource.DataSet.FieldDefs, 'U_ProcessingType', ftInteger, 00, False, 10001);
  mStrField:= mStrFieldDef.CreateField(mDataSource.DataSet, nil, 'UProcessingType', False);
  mStrField.ReadOnly:= False;
  mStrField.Size:= 0;
  mStrField.FieldName:= 'U_ProcessingType';
  mStrField.FieldKind:= fkData;
  mStrFieldDef:= TFieldDef.Create(mDataSource.DataSet.FieldDefs, 'U_DocumentType', ftWideString, 10, False, 10002);
  mStrField:= mStrFieldDef.CreateField(mDataSource.DataSet, nil, 'UDocumentType', False);
  mStrField.ReadOnly:= False;
  mStrField.Size:= 10;
  mStrField.FieldName:= 'U_DocumentType';
  mStrField.FieldKind:= fkData;
  mStrFieldDef:= TFieldDef.Create(mDataSource.DataSet.FieldDefs, 'U_OrdNumber', ftInteger, 0, False, 10003);
  mStrField:= mStrFieldDef.CreateField(mDataSource.DataSet, nil, 'UOrdNumber', False);
  mStrField.ReadOnly:= False;
  mStrField.Size:= 0;
  mStrField.FieldName:= 'U_OrdNumber';
  mStrField.FieldKind:= fkData;
  mStrFieldDef:= TFieldDef.Create(mDataSource.DataSet.FieldDefs, 'U_Expression', ftWideMemo, 0, False, 10004);
  mStrField:= mStrFieldDef.CreateField(mDataSource.DataSet, nil, 'UExpression', False);
  mStrField.ReadOnly:= False;
  mStrField.Size:= 0;
  mStrField.FieldName:= 'U_Expression';
  mStrField.FieldKind:= fkData;
  mStrFieldDef:= TFieldDef.Create(mDataSource.DataSet.FieldDefs, 'U_Report_ID', ftWideString, 10, False, 10005);
  mStrField:= mStrFieldDef.CreateField(mDataSource.DataSet, nil, 'UReport_ID', False);
  mStrField.ReadOnly:= False;
  mStrField.Size:= 10;
  mStrField.FieldName:= 'U_Report_ID';
  mStrField.FieldKind:= fkData;
  mStrFieldDef:= TFieldDef.Create(mDataSource.DataSet.FieldDefs, 'U_Export_ID', ftWideString, 10, False, 10005);
  mStrField:= mStrFieldDef.CreateField(mDataSource.DataSet, nil, 'UExport_ID', False);
  mStrField.ReadOnly:= False;
  mStrField.Size:= 10;
  mStrField.FieldName:= 'U_Export_ID';
  mStrField.FieldKind:= fkData;
  mTop:= mEdt.Top + 2* mEdt.Height +10; //je tam jeste nazev
  mLeft:= mEdt.Left + 10;
    
  with TLabel.Create(mParent) do
  begin
    Parent:= mParent;
    Left:= 5;
    Top:= mTop + 2;
    Caption:= resProcessingType;
  end;
  with TComboBox.Create(mParent) do
  begin
    Parent:= mParent;
    Top:= mTop;
    Left:= mLeft;
    Width:= 300;
    Style:= csDropDownList;
    Items.Clear;
    Items.add('Tisk na tiskárnu');
    Items.add('Tisk do PDF pri elektronickém zpracování');
    Items.add('Export do ISDOC');
    Items.add('Tisk pro vlastní potřebu');
    Values.Clear;
    Values.Add('0');
    Values.Add('1');
    Values.Add('2');
    Values.Add('3');
    DataSource:= mDataSource;
    DataField:= 'U_ProcessingType';
    OnValueChanged:= @ProcessingTypeChange;
  end;
  Inc(mTop, 23);
    
  mParent.Align:= alClient;
  mLbl1:= TLabel.Create(mParent);
  mLbl1.Parent:= mParent;
  mLbl1.Top:= mTop + 2;
  mLbl1.Left:=  mEdt.Left + 55;
  mLbl1.AutoSize:= False;
  mLbl1.Caption:= '';
  mLbl1.Width:= 250;
  mLbl1.Visible:= true;
  with TLabel.Create(mParent) do
  begin
    Parent:= mParent;
    Left:= 5;
    Top:= mTop + 2;
    Caption:= resDocType;
  end;
  with TRollComboEdit.Create(mParent) do
  begin
    Parent:= mParent;
    ClassID:= 'WBFHFPM0V3CL33N2010DELDFKK';
    Name:= 'cbeDocumentType';
    ForcedField:= True;
    Prefilling:= pmNone;
    TextField:= 'Code';
    DataField:= 'U_DocumentType';
    Parameters.Add('FilterDocumentType=03;10');
    DataSource:= mDataSource;
    Top:= mTop;
    Left:= mLeft;
    Width:= 50;
    ConnectedControlField:= 'Name';
    ConnectedControl:= mLbl1;
  end;
  Inc(mTop, 23);
  
  with TLabel.Create(mParent) do
  begin
    Parent:= mParent;
    Left:= 5;
    Top:= mTop  + 2;
    Caption:= resOrdNumber;
  end;
  with TEdit.Create(mParent) do
  begin
    Parent:= mParent;
    Left:= mLeft;
    Top:= mTop;
    Width:= 50;
    DataSource:= mDataSource;
    DataField:= 'U_OrdNumber';
  end;
  Inc(mTop, 23);
  
  with TLabel.Create(mParent) do
  begin
    Parent:= mParent;
    Left:= 5;
    Top:= mTop + 2;
    Caption:= resExpression;
  end;
  mExp:= TMemo.Create(mParent);
  with mExp do
  begin
    Parent:= mParent;
    Top:= mTop;
    Left:= mLeft;
    Width:= 300;
    Height:= 150;
    DataSource:= mDataSource;
    DataField:= 'U_Expression';
  end;
  with TButton.Create(mParent) do
  begin
    Parent:= mParent;
    Name:= 'btnEdit';
    Top:= mTop;
    Left:= mLeft + 310;
    Caption:= resBtnEdit;
    Tag:= ObjToInt(mExp);
    OnClick:= @EdtClick;
  end;
  Inc(mTop, 153);
  
  with TLabel.Create(mParent) do
  begin
    Parent:= mParent;
    Left:= 5;
    Top:= mTop + 2;
    Name:= 'cbeReportIDLabel';
    Caption:= 'Sestava:';
  end;
  with TLabel.Create(mParent) do
  begin
    Parent:= mParent;
    Left:= 5;
    Top:= mTop + 2;
    Name:= 'cbeExportIDLabel';
    Caption:= 'Export:';
    Visible:= False;
  end;
  with TRollComboEdit.Create(mParent) do
  begin
    Parent:= mParent;
    ClassID:= '4CQONRMN0ND13BYP02K2DBYMG4';
    Name:= 'cbeReportID';
    ForcedField:= True;
    Prefilling:= pmNone;
    TextField:= resCbeReportID;
    DataField:= 'U_Report_ID';
    DataSource:= mDataSource;
    Top:= mTop;
    Left:= mLeft;
    Width:= 300;
    Parameters.add('_PROGPOINT=00000000000000000000000000');
    OnButtonClick:= @cbeReportIDButtonClick;
  end;
  with TRollComboEdit.Create(mParent) do
  begin
    Parent:= mParent;
    ClassID:= 'TPQ5GTZKFXKOX33KRDF3WYYUBC';
    Name:= 'cbeExportID';
    ForcedField:= True;
    Prefilling:= pmNone;
    TextField:= resCbeReportID;
    DataField:= 'U_Export_ID';
    DataSource:= mDataSource;
    Top:= mTop;
    Left:= mLeft;
    Width:= 300;
    Parameters.add('_PROGPOINT=00000000000000000000000000');
    OnButtonClick:= @cbeReportIDButtonClick;
    Visible:= False;
  end;
end;


begin
end.