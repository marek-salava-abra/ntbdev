
{
'Select A.ID, DQ.Code|| ' + QuotedStr('-') + ' ||cast(A.OrdNumber as varchar(10))|| ' + QUotedStr('-') + ' ||P.Code as DisplayName,' + NxCrLf +
                'A.Division_ID, A.BusOrder_ID, A.BusTransaction_ID, A.BusProject_ID, A.Firm_ID, A.PayerFirm_ID, 0.00 as InvoicedAmount, ServiceDocState_ID' + NxCrLf +
                'from ServiceDocuments A' + nxCrLf +
                'JOIN DocQueues DQ ON DQ.ID=A.DocQueue_ID' + NxCrLf +
                'JOIN Periods P ON P.ID=A.Period_ID' + NxCrLf +
                'JOIN SELDAT SD ON A.ID = SD.OBJ_ID AND SD.SEL_ID = :ASEL_ID' + NxCrLf +
                'order by DQ.Code||cast(A.OrdNumber as varchar(10))||P.Code';
}
procedure CreateGroupedMemoryDataset(AOS: TNxCustomObjectSpace; ASelected: TStrings; var ADts: TMemoryDataset; ASQL: String);
var
  mSelMan: TSelectionManager;
  mInputParams: TNxParameters;
  mSelDefID: TNxOID;
begin
  ADts.Active := false;
  mSelMan := TSelectionManager.Create(AOS);
  mSelDefID := mSelMan.CreateSelection;
  mInputParams := TNxParameters.Create;
  try
    mSelMan.AddToSelection(mSelDefID, ASelected);
    mInputParams.NewFromDataType(dtString, 'ASEL_ID').AsString := mSelDefID;
    AOS.SQLSelect2(ASQL, ADts, mInputParams);
  finally
    mSelMan.Free;
    mInputParams.Free;
  end;
end;


function GetPeriodID(AOS: TNxCustomObjectSpace; ADate: TDate): string;
var
  mSQL: string;
  mStr: TStrings;
begin
  result := '0000000000';
  mSQL:= Format('SELECT id as Hodnota '+
                      ' FROM Periods '+
                      ' WHERE %s BETWEEN DateFrom$DATE and (DateTo$DATE-1)',
                      [CFxFloat.FloatToStr(ADate,'.')]);
  mStr := TStringList.Create;
  try
    AOS.SQLSelect(mSQL, mStr);
    if mStr.Count > 0 then
      result := mStr.Strings[0];
  finally
    mStr.Free;
  end;
end;


procedure ShowFormWithSelected(ASiteForm: TSiteForm; AFormCLSID: string; ASelected: TStrings; ACaption: string = 'Vytvořené doklady');
var
  mParams: TNxParameters;
  mPar: TNxParameter;
  i: Integer;
begin
  mParams := TNxParameters.Create;
  try
    mParams.NewFromDataType(dtString, '_SelectionCaption', pkUnknown).AsString := ACaption;
    mPar := mParams.NewFromDataType(dtList, '_DefaultSelection', pkUnknown);
    mPar := mPar.AsList.NewFromDataType(dtList, 'CONDITIONS', pkUnknown);
    mPar := mPar.AsList.NewFromDataType(dtList, 'ID', pkUnknown);
    mPar.AsList.NewFromDataType(dtInteger, 'USEDKIND', pkUnknown).AsInteger := 3; //3 = ckList
    mPar.AsList.NewFromDataType(dtString, 'VALUELIST', pkUnknown).AsString := NxStringsToCkListStr(ASelected);
    ASiteForm.ShowDynForm(AFormCLSID, mParams, nil, true, '');
  finally
    mParams.free;
  end;
end;


begin
end.