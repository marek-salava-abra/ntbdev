procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImportExRate';
  mAction.Caption := 'Import dat z CSV';
  mAction.Hint := 'Naimportuje data z CSV';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportER;
end;

Procedure ImportER (Sender:tcomponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mOpenDlg:TOpenDialog;
 i, k:integer;
 mList:TStringList;
 mTempStr, mOID, mBalast:string;
 mKurz: TNxCustomBusinessObject;
 mDate, mValue, mAnDate:Extended;
 mBool1, mBool2:string;
begin
 mSite:=TComponent(sender).BusRollSite;
 mOS:=mSite.BaseObjectSpace;
 mOpenDlg := TOpenDialog.Create(Sender);
 mOpenDlg.Title := 'Import dat z CSV';
 mOpenDlg.Filter := 'Soubory DAT (*.csv)| *.csv';
 if mOpenDlg.Execute then begin
   mList:=TStringList.Create;
   mList.LoadFromFile(mOpenDlg.FileName);
   k:=mList.count;
   mOID:='3050000101';
   WaitWin.StartProgress('Čekejte, prosím ...', '', k);
    for i:=0 to k-1 do begin
       mTempStr:=mList.strings[i];
       mBalast:=NxTrapStrTrim(mTempStr,';');
       mDate:=FloatToDateTime(NxIBStrToFloat(NxTrapStrTrim(mTempStr,';')));
       mValue:=NxIBStrToFloat(NxTrapStrTrim(mTempStr,';'));
       mBalast:=NxTrapStrTrim(mTempStr,';');
       mBalast:=NxTrapStrTrim(mTempStr,';');
       mAnDate:=FloatToDateTime(NxIBStrToFloat(NxTrapStrTrim(mTempStr,';')));
       mBool1:=NxTrapStrTrim(mTempStr,';');
       mBool2:=NxTrapStrTrim(mTempStr,';');
       //NxShowSimpleMessage(DateToStr(FloatToDateTime(mDate)),mSite);
              mKurz:=mOS.CreateObject('W3AWZR451FD133N2010DELDFKK');
              try
               if mKurz.Test(mOID) then begin
                 mKurz.Load(mOID,nil);

                   mKurz.SetFieldValueAsDateTime('Date$DATE',mDate);
                   mKurz.SetFieldValueAsDateTime('AnnouncementDate$DATE',mAnDate);
                   mKurz.SetFieldValueAsFloat('CurrRate',mValue);
                   if mBool1='A' then
                    mKurz.SetFieldValueAsBoolean('FixedRate',True);
                   if mBool2='A' then
                    mKurz.SetFieldValueAsBoolean('ActualRate',True);
                   if mKurz.NeedSave then mKurz.Save;

               end;
              finally
                mKurz.Free;
              end;
       WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(k));
       WaitWin.StepIt;
    end;
   WaitWin.Stop;
   NxShowSimpleMessage('Zpracováno '+IntToStr(k)+' záznamů',mSite);
 end;
end;

begin
end.