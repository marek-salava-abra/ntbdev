procedure FinishOperations(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
  mOperations: TStringList;
  i: Integer;
  mBO: TNxCustomBusinessObject;
  mDuration: Extended;
begin
  mOperations := TStringList.Create;
  try
    try
      OS.SQLSelect(
        'select id from plmoperations where FinishedAt$Date = 0',
        mOperations
      );

      for i := 0 to mOperations.Count - 1 do begin
        mBO := OS.CreateObject(Class_PLMOperation);
        try
          mBO.Load(mOperations[i], nil);
          mBO.SetFieldValueAsDateTime('finishedat$date', Now);
          mBO.SetFieldValueAsFloat('quantity', 0);

          mDuration :=
            (mBO.GetFieldValueAsDateTime('finishedat$date') -
             mBO.GetFieldValueAsDateTime('startedat$date')) / 24;

          mBO.SetFieldValueAsFloat('duration', mDuration);
          mBO.Save;
        finally
          mBO.Free;
        end;
      end;

      LogInfoStr := 'Ukončeno ' + IntToStr(mOperations.Count) + ' pracovních lístků.';
      Success := True;

    except
      LogInfoStr := 'Chyba:' + #13#10 + ExceptionMessage;
      Success := False;
    end;
  finally
    mOperations.Free;
  end;
end;

begin
end.