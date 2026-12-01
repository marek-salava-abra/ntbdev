


{
Vyvoláva sa po vykonaní inicializácie agendy/formulára. V tomto okamihu je už na formulári dostupný SiteContext.
}
procedure InitSite_Hook(Self: TSiteForm);
var
   mAction: TBasicAction;
begin
   mAction:= self.GetNewAction;
   mAction.Caption:= 'Importovat (CSV)';
   mAction.Name:= 'ImportWorkers';
   mAction.Category:= 'tablist';
   mAction.OnExecute:= @ImportWorkersCSV;
end;

procedure ImportWorkersCSV(Sender:TComponent);
var
   mPerson, mWorker: TNxCustomBusinessObject;
   mOS: TNxCustomObjectSpace;
   mSite: TSiteForm;
   mList: TStringList;
   mOpenDlg: TOpenDialog;
   mFileName,mTempStr, mPersonalNum, mFirstName, mLastName, mPerson_ID: string;
   i: Integer;
begin
  mSite:= TComponent(Sender).BusRollSite;
  mOS:= mSite.BaseObjectSpace;
  mList:= TStringList.Create;

  mOpenDlg := TOpenDialog.Create(Sender);
  mOpenDlg.Filter := 'Soubor importu (*.CSV,*.csv)|*.CSV;*.csv';
  if mOpenDlg.Execute then mFileName := mOpenDlg.FileName else Exit;

  try
    mList.LoadFromFile(mOpenDlg.FileName);
    OutputDebugString('file otevren');
    //if mList.Count>0 then begin

    //WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);

    for i:= 1 to mList.Count -1 do
    begin
      mTempStr:= mlist.Strings[i];
      mPersonalNum:= NxTrapStr(mTempStr, ';');
      mFirstName:= NxTrapStr(mTempStr, ';');
      mLastName:= NxTrapStr(mTempStr, ';');

      mPerson:= mOS.CreateObject(Class_Person);
      try
        mPerson.New;

        mPerson.SetFieldValueAsString('FirstName', mFirstName);
        mPerson.SetFieldValueAsString('LastName', mLastName);
        mPerson.SetFieldValueAsString('PersonalNumber', mPersonalNum);
        //mPerson.SetFieldValueAsBoolean('IsEmployee', True);
        mPerson.Save;
        mPerson_ID:= mPerson.OID;
      finally
        mPerson.Free;
      end;

      mWorker:= mOS.CreateObject(Class_PLMWorker);
      try
        mWorker.New;
        mWorker.SetFieldValueAsString('Person_ID', mPerson_ID);
        mWorker.SetFieldValueAsString('Division_ID', '5O10000101');
        mWorker.SetFieldValueAsString('SalaryClass_ID', '1000000101');
        mWorker.Save;
      finally
        mWorker.Free;
      end;
    end;
  finally
    mList.Free;
  end;
end;

begin
end.