procedure FormCreate_Hook(Self: TSiteForm);
var
  mAct: TBasicAction;
begin
  mAct := Self.GetNewAction;
  mAct.Caption := 'Import dat z XLS';
  mAct.Category := 'tabList';
  mAct.OnExecute := @ExecuteImportXLSData;
end;

procedure ExecuteImportXLSData(Sender: TBasicAction);
var
  mSite: TSiteForm;
  mListIDs: TStringList;
  mRes: String;
  mExcel: Variant;
  mOpenDialog: TOpenDialog;
  mExcelFileName: String;
begin
  mSite := TSiteForm(Sender.Owner);
  if Assigned(mSite) then begin
    mOpenDialog := TOpenDialog.Create(mSite);
    try
      mOpenDialog.Filter := 'Soubor s daty (*.xlsx)|*.XLSX';
      mOpenDialog.FileName := '';
      if mOpenDialog.Execute then
        mExcelFileName:= mOpenDialog.FileName
      else
        Exit;
      mExcel := CreateOleObject('Excel.Application');
      mExcel.WorkBooks.Open(mExcelFileName);
      mExcel.Visible := false; // pokud je nastaveno na true otevře EXCEL a můžeme doplňovat hodnoty
      mRes := RunImportXLSData(mSite, mExcel);
      if mRes <> '' then
        ShowMessage(mRes);
    finally
    end;
  end;
end;


Function RunImportXLSData(ASite: TSiteForm; aExcel: Variant): String;
var
  mIC, mCode, mFirmID: String;
  i,j,k: integer;
  mLog: TStringList;
  mBOPL, mBOPLRow: TNxCustomBusinessObject;
  mRows:TNxCustomBusinessMonikerCollection;
  DueTerm, mEndRow:Integer;
  mStoreCard_ID,mPL_ID :String;
begin
  mLog := TStringList.Create;

  i := 2;                            //import od druhého řádku kontrola karet podle kódu
  mCode :=  VarToStr(AExcel.WorkBooks[1].WorkSheets[1].Cells[i, 1]);
  for i:= 2 to 4000 do begin
           if mEndRow=0 then begin
            if VarToStr(AExcel.WorkBooks[1].WorkSheets[1].Cells[i, 1])='' then mEndRow:=i-1;
           end;
         end;
  ProgressInit(aSite, 'importuji postupy...', mEndRow);
 for j:=1 to mEndRow-1  do begin
    mStoreCard_ID:=GetStoreCard_ID(ASite.BaseObjectSpace,VarToStr(AExcel.WorkBooks[1].WorkSheets[1].Cells[j+1, 1]));
    if not(NxIsEmptyOID(mStoreCard_ID)) then begin
     mPL_ID:=GetPL_ID(asite.BaseObjectSpace,mStoreCard_ID);
      if NxIsEmptyOID(mPL_ID) then begin
        mBOPL := ASite.BaseObjectSpace.CreateObject(Class_PLMRoutine);
        mBOPL.new;
        mBOPL.Prefill;
        mBOPL.SetFieldValueAsString('StoreCard_ID',mStoreCard_ID);
        mRows:=mBOPL.GetLoadedCollectionMonikerForFieldCode(mBOPL.GetFieldCode('Rows'));
        mBOPLRow:=mrows.AddNewObject;
        mBOPLRow.prefill;
        mBOPLRow.SetFieldValueAsString('Title','Vyrob');
        mBOPLRow.SetFieldValueAsBoolean('Finished',true);
        mBOPLRow.SetFieldValueAsBoolean('Batch',true);
        mBOPLRow.SetFieldValueAsString('Workplace_ID',GetWP_ID(asite.BaseObjectSpace,VarToStr(AExcel.WorkBooks[1].WorkSheets[1].Cells[j+1, 5])));
        mBOPLRow.SetFieldValueAsString('SalaryClass_ID',GetTariff_ID(ASite.BaseObjectSpace,VarToStr(AExcel.WorkBooks[1].WorkSheets[1].Cells[j+1, 4])));
        mBOPL.save;
        mBOPL.free;
      end else begin
        mBOPL := ASite.BaseObjectSpace.CreateObject(Class_PLMRoutine);
        mBOPL.Load(mPL_ID,nil);
        mRows:=mBOPL.GetLoadedCollectionMonikerForFieldCode(mBOPL.GetFieldCode('Rows'));
        for k:=0 to mRows.count-1 do begin
          mRows.BusinessObject[k].MarkForDelete;
        end;
        mBOPLRow:=mrows.AddNewObject;
        mBOPLRow.prefill;
        mBOPLRow.SetFieldValueAsString('Title','Vyrob');
        mBOPLRow.SetFieldValueAsBoolean('Finished',true);
        mBOPLRow.SetFieldValueAsBoolean('Batch',true);
        mBOPLRow.SetFieldValueAsString('Workplace_ID',GetWP_ID(asite.BaseObjectSpace,VarToStr(AExcel.WorkBooks[1].WorkSheets[1].Cells[j+1, 5])));
        mBOPLRow.SetFieldValueAsString('SalaryClass_ID',GetTariff_ID(ASite.BaseObjectSpace,VarToStr(AExcel.WorkBooks[1].WorkSheets[1].Cells[j+1, 4])));
        mBOPL.save;
        mBOPL.Free;
      end;
    end;
    ProgressSetPos(j+1);
   end;

  ProgressDispose();
end;


Function GetFirmIDbyOrgIdentNumber(AOS: TNxCustomObjectSpace; AOrgIdentNumber: String): String;
var
  mRes, mOrgIdentNumber: String;
  mList: TStringList;
begin
  mRes := '0000000000';
  if mOrgIdentNumber <> '' then begin
    mList := TStringList.Create;
    try
      aos.SQLSelect('Select ID from Firms where OrgIdentNumber='+QuotedStr(AOrgIdentNumber)+' and firm_ID is null and Hidden=''N''', mList);
      if mList.Count > 0 then
        mRes := mlist.strings[0];
    finally
      mList.Free;
    end;
  end;
  Result := mRes;
end;

// dokhledá firmu dle kódu

Function GetFirmIDbyCode(AOS: TNxCustomObjectSpace; ACode: String): String;
var
  mRes, mCode: String;
  mSQLRes: TStringList;
begin
  mRes := '0000000000';
  if ACode <> '' then begin
    mSQLRes := TStringList.Create;
    try
      mCode := NxPadL(ACode, 5,'0');
      aos.SQLSelect('Select ID from Firms where code='+QuotedStr(mcode)+' and firm_ID is null and Hidden=''N''', mSQLRes);
      if mSQLRes.Count > 0 then
        mRes := mSQLRes[0];
    finally
      mSQLRes.Free;
    end;
  end;
  Result := mRes
end;

function GetStoreCard_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM StoreCards WHERE Code like ''%s'' and IsProduct=''A'' and hidden=''N''  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetPL_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM plmroutines WHERE StoreCard_ID=''%s''  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetWP_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM plmworkplaces WHERE Code=''%s''  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetTariff_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM PLMSALARYCLASSES WHERE Code=''%s''  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;


function GetStoreCardCategory(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM StoreCardCategories WHERE Code like ''%s'' and hidden=''N''  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetStoreMenu(AOS : TNxCustomObjectSpace; aText1, aText2 : string) : string;
const
  cSQL = 'SELECT ID from storemenu where text=''%s'' and parent_id in (select id from storemenu where text=''%s'') ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [atext1,aText2]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

function GetVatRate(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM VatRates WHERE tariff=%s and country_id=''00000CZ000'' and hidden=''N''  ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:=''
  finally
    mList.Free;
  end;
end;

var
  gProgressForm : TForm;


procedure ProgressInit(ASite : TSiteForm; ACaption : string; AMaxValue : Integer);
begin
  gProgressForm:= TForm.Create(ASite.GetSiteAppForm);
  gProgressForm.BorderStyle:= bsToolWindow;
  gProgressForm.Position:= poScreenCenter;
  gProgressForm.ClientWidth:= 220;
  gProgressForm.ClientHeight:= 25;
  gProgressForm.Caption := ACaption;

  with TProgressBar.Create(gProgressForm) do
  begin
    Parent:= gProgressForm;
    Left:= 2;
    Top:= gProgressForm.ClientHeight - Height - 2;
    Width:= gProgressForm.ClientWidth - 4;
    Name:= 'prgBar';
    Max := AMaxValue
  end;

  gProgressForm.Show();
  Application.ProcessMessages();
end;

procedure ProgressDispose;
begin
  gProgressForm.Close();
end;

procedure ProgressSetMax(aValue: Integer);
begin
  TProgressBar(gProgressForm.FindChildControl('prgBar')).Max:= aValue;
end;

procedure ProgressSetPos(aValue: Integer);
begin
  TProgressBar(gProgressForm.FindChildControl('prgBar')).Position:= aValue + 1;
  TProgressBar(gProgressForm.FindChildControl('prgBar')).Repaint;

  gProgressForm.Refresh();
  gProgressForm.BringToFront();

  Application.ProcessMessages();
end;

function FrmTeplomer(aParentForm: TForm): TForm;
var Frm: TForm;
begin
  Frm:= TForm.Create(aParentForm);
  Frm.BorderStyle:= bsDialog;
  Frm.Position:= poScreenCenter;
  Frm.ClientWidth:= 150;
  Frm.ClientHeight:= 30;
  with TProgressBar.Create(Frm) do
  begin
    Parent:= Frm;
    Left:= 2;
    Top:= Frm.ClientHeight - Height - 2;
    Width:= Frm.ClientWidth - 4;
    Name:= 'prgBar'
  end;
  Result:= Frm;
end;







begin
end.