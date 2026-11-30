uses 'eu.tomek.vykony.Progress';

procedure FormCreate_Hook(Self: TSiteForm);
var
  mAction: TMultiAction;
begin
  mAction := Self.GetNewMultiAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Caption := 'import list 2';
  mAction.Items.Add('import list 2');
  mAction.Items.Add('import list 3');
  mAction.Items.Add('import list 4');
  //mAction.Items.Add('Revize');
  mAction.Hint := 'Naimpoprtuje výkony z příslušného listu';
  mAction.Category := 'tabList';
  mAction.OnExecuteItem := @ExecuteImportXLSData;

end;

procedure ExecuteImportXLSData(Sender: TComponent; mIndex:integer;);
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
      mExcel.Visible := true; // pokud je nastaveno na true otevře EXCEL a můžeme doplňovat hodnoty aa
      mRes := RunImportXLSData(mSite, mExcel, mIndex);
      if mRes <> '' then
        ShowMessage(mRes);
    finally
    end;
  end;
end;


Function RunImportXLSData(ASite: TSiteForm; aExcel: Variant; PosIndex:integer): String;
var
  mIC, mCode, mFirmID: String;
  i,j,k: integer;
  mLog: TStringList;
  mBOPerson, mBOCountOff, mBOWorkingRelation: TNxCustomBusinessObject;
  mCountOffs:TNxCustomBusinessMonikerCollection;
  DueTerm:Integer;
  mHours, mDovolenaHours, mLekHours, mSvatHours, mSONE:extended;
  mBusOrderCode, mFirstName, mTitle, mName, mPerson_ID, mPerson2_ID, mWagePeriod_ID, mPersonalCode, mBusOrder_ID:string;
begin
  mLog := TStringList.Create;
  k:=PosIndex+2;
  i := 3;
  mCode :=  VarToStr(AExcel.WorkBooks[1].WorkSheets[k].Cells[i, 1]);

  while mCode <>'' do begin
    mWagePeriod_ID:= GetActivePeriod_ID(asite.BaseObjectSpace);
    mPersonalCode:=mCode;
    if NxIsEmptyOID(mWagePeriod_ID) then begin
      NxShowSimpleMessage('Nemám aktivní mzdové období',ASite);
      ProgressDispose();
      exit;
    end;
    if not(NxIsEmptyOID(mWagePeriod_ID)) then begin
      mDovolenaHours:=NxIBStrToFloat(VarToStr(AExcel.WorkBooks[1].WorkSheets[k].Cells[i, 9]));
      if (mDovolenaHours>0) then InsertDovolena(asite.BaseObjectSpace,'S_Holiday', mPersonalCode, mDovolenaHours, mWagePeriod_ID,ASite);
      mLekHours:=NxIBStrToFloat(VarToStr(AExcel.WorkBooks[1].WorkSheets[k].Cells[i, 10]));
      if (mLekHours>0) then InsertDovolena(asite.BaseObjectSpace,'S_PaidFree', mPersonalCode, mLekHours, mWagePeriod_ID,ASite);
      mSvatHours:=NxIBStrToFloat(VarToStr(AExcel.WorkBooks[1].WorkSheets[k].Cells[i, 13]));
      if (mSvatHours>0) then InsertDovolena(asite.BaseObjectSpace,'S_PaidFeast', mPersonalCode, mSvatHours, mWagePeriod_ID,ASite);
      mSONE:=NxIBStrToFloat(VarToStr(AExcel.WorkBooks[1].WorkSheets[k].Cells[i, 21]));
      if (mSONE>0) then InsertDovolena(asite.BaseObjectSpace,'S_WEndHours', mPersonalCode, mSONE, mWagePeriod_ID,ASite);
      ProgressInit(aSite, 'importuji výkony '+mcode+'...', 50);
      for j:=0 to 50 do begin

         mBusOrderCode:=VarToStr(AExcel.WorkBooks[1].WorkSheets[k].Cells[2, 30+(j)]);
         mHours:=NxIBStrToFloat(VarToStr(AExcel.WorkBooks[1].WorkSheets[k].Cells[i, 30+(j)]));
         mBusOrder_ID:=GetBusOrder_ID(asite.BaseObjectSpace, mBusOrderCode);
         if (mHours>0) and not(NxIsEmptyOID(mBusOrder_ID)) then InsertWageOperation(asite.BaseObjectSpace,mBusOrderCode, mPersonalCode, mHours,mWagePeriod_ID,ASite);
      ProgressSetPos(j+1);
    end;

    ProgressDispose();
    end;
    inc(i);
    mCode :=  VarToStr(AExcel.WorkBooks[1].WorkSheets[k].Cells[i, 1]);
    end;
end;


function InsertWageOperation(var aOS:TNxCustomObjectSpace; var aBusOrderCode, aPersonalCode:string; var ahours:extended; var mWGPeriod_ID:string; var aSite:TSiteForm):string;

var
 mWL_ID, mBusOrder_ID:string;
 mWageListPartial, mWageOperation:TNxCustomBusinessObject;
 mWOperations:TNxCustomBusinessMonikerCollection;

begin
  mWL_ID:=GetWL_ID(aos,mWGPeriod_ID,aPersonalCode);
  if not(NxIsEmptyOID(mWL_ID)) then begin
    Try
      mWageListPartial:=aos.CreateObject(Class_WageListPartial);
      mWageListPartial.load(mWL_ID,nil);
       mWOperations:=mWageListPartial.GetLoadedCollectionMonikerForFieldCode(mWageListPartial.GetFieldCode('WageOperations'));
        mWageOperation:=mWOperations.AddNewObject;
        mWageOperation.prefill;
        mWageOperation.SetFieldValueAsString('OperType_ID','3000000000');
        //mWageOperation.SetFieldValueAsString('Division_ID','1000000101');
        mBusOrder_ID:= GetBusOrder_ID(aos, aBusOrderCode);
        if not(NxIsEmptyOID(mBusOrder_ID)) then mWageOperation.SetFieldValueAsString('BusOrder_ID',mBusOrder_ID);
        mWageOperation.SetFieldValueAsFloat('CountOfUnit',ahours);

      mWageListPartial.save;
      mWageListPartial.free;
    except
      NxShowSimpleMessage(ExceptionMessage, aSite);

    end;



  end;
end;

function InsertDovolena(var aOS:TNxCustomObjectSpace; var mFieldName, aPersonalCode:string; var ahours:extended; var mWGPeriod_ID:string; var aSite:TSiteForm):string;

var
 mWL_ID, mBusOrder_ID:string;
 mWageListPartial:TNxCustomBusinessObject;
 mWOperations:TNxCustomBusinessMonikerCollection;
 mWPL:TNxWageListPartial;
begin
  mWL_ID:=GetWL_ID(aos,mWGPeriod_ID,aPersonalCode);
  if not(NxIsEmptyOID(mWL_ID)) then begin
    Try
      mWageListPartial:=aos.CreateObject(Class_WageListPartial);
      mWageListPartial.load(mWL_ID,nil);

      mWageListPartial.SetFieldValueAsFloat(mFieldName,ahours);
      if mFieldName='S_Holiday' then  mWageListPartial.SetFieldValueAsFloat(mFieldName,ahours/(mWageListPartial.GetFieldValueAsFloat('CalendarDuty')/5));
      if mFieldName='S_PaidFeast' then  mWageListPartial.SetFieldValueAsFloat(mFieldName,ahours/(mWageListPartial.GetFieldValueAsFloat('CalendarDuty')/5));
      mWageListPartial.save;
     // NxShowSimpleMessage(FloatToStr(mWageListPartial.GetFieldValueAsFloat(mFieldName))+' '+mWageListPartial.DisplayName,asite);
      mWageListPartial.free;
    except
      NxShowSimpleMessage(ExceptionMessage, aSite);

    end;



  end;
end;

function GetWL_ID(AOS : TNxCustomObjectSpace; aPeriod_ID,aPersonalNumber : string) : string;
const
  cSQL = 'select wl.id from wagelistpartial wl join workingrelations wr on wr.id=wl.workingrelation_id join employees e on e.id=wr.employee_id '+
         'join persons p on p.id=e.person_id where wl.wageperiod_id=''%s'' and p.personalnumber=''%s'' and wr.employpattern_id=''1000000000'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aPeriod_ID,aPersonalNumber]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:='';
  finally
    mList.Free;
  end;
end;

function GetBusOrder_ID(AOS : TNxCustomObjectSpace; aCode : string) : string;
const
  cSQL = 'SELECT ID FROM BusOrders WHERE Code=''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := mList.Strings[0]
      else Result:='';
  finally
    mList.Free;
  end;
end;




Function GetPerson_ID(AOS: TNxCustomObjectSpace; aPersonalNumber: String): String;
var
  mRes, mOrgIdentNumber: String;
  mList: TStringList;
begin
  mRes := '0000000000';
  if aPersonalNumber <> '' then begin
    mList := TStringList.Create;
    try
      aos.SQLSelect('Select e.ID from plmworkers e left join persons p on p.id=e.person_id where p.PersonalNumber='+QuotedStr(aPersonalNumber)+' and p.Hidden=''N''', mList);
      if mList.Count > 0 then
        mRes := mlist.strings[0];
    finally
      mList.Free;
    end;
  end;
  Result := mRes;
end;

Function GetPerson2_ID(AOS: TNxCustomObjectSpace; aPersonalNumber: String): String;
var
  mRes, mOrgIdentNumber: String;
  mList: TStringList;
begin
  mRes := '0000000000';
  if aPersonalNumber <> '' then begin
    mList := TStringList.Create;
    try
      aos.SQLSelect('Select p.ID from Employees e left join persons p on p.id=e.person_id where p.PersonalNumber='+QuotedStr(aPersonalNumber)+' and p.Hidden=''N''', mList);
      if mList.Count > 0 then
        mRes := mlist.strings[0];
    finally
      mList.Free;
    end;
  end;
  Result := mRes;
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

Function GetInsuranceComp_ID(AOS: TNxCustomObjectSpace; ACode: String): String;
var
  mRes, mCode: String;
  mSQLRes: TStringList;
begin
  mRes := '0000000000';
  if ACode <> '' then begin
    mSQLRes := TStringList.Create;
    try
      //mCode := NxPadL(ACode, 5,'0');
      aos.SQLSelect('Select ID from insuraNCECOMPANIES where code='+QuotedStr(acode)+' ', mSQLRes);
      if mSQLRes.Count > 0 then
        mRes := mSQLRes[0];
    finally
      mSQLRes.Free;
    end;
  end;
  Result := mRes
end;

Function GetWorkingRelation_ID(AOS: TNxCustomObjectSpace; ACode: String): String;
var
  mRes, mCode: String;
  mSQLRes: TStringList;
begin
  mRes := '1000000101';
  if ACode <> '' then begin
    mSQLRes := TStringList.Create;
    try
      //mCode := NxPadL(ACode, 5,'0');
      aos.SQLSelect('Select ID from WorkingRelations where employee_id='+QuotedStr(acode)+' ', mSQLRes);
      if mSQLRes.Count > 0 then
        mRes := mSQLRes[0];
    finally
      mSQLRes.Free;
    end;
  end;
  Result := mRes
end;

Function GetActivePeriod_ID(AOS: TNxCustomObjectSpace;): String;
var
  mRes, mCode: String;
  mSQLRes: TStringList;
begin
  mRes := '0000000000';

    mSQLRes := TStringList.Create;
    try
      //mCode := NxPadL(ACode, 5,'0');
      aos.SQLSelect('Select ID from wageperiods where wperiodinitialized=''A'' and wperiodclosed=''N'' ', mSQLRes);
      if mSQLRes.Count > 0 then
        mRes := mSQLRes[0];
    finally
      mSQLRes.Free;
    end;

  Result := mRes
end;





begin
end.