//uses 'eu.elvin.StorePlaces.fce';
procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actImport2';
  mAction.Caption := 'Import pozic';
  mAction.Hint := 'Naimportuje data z CSV';
  mAction.Category := 'tabList';
  mAction.OnExecute := @ImportData;
end;

Procedure ImportData(sender:TComponent);
var
 mSite:TSiteForm;
 mOS:TNxCustomObjectSpace;
 mList:TStringList;
 mBO, mFirmOfficeBO:TNxCustomBusinessObject;
 mFirmOffices:TNxCustomBusinessMonikerCollection;
 i:integer;
 mOpenDlg:TOpenDialog;
 mTempStr, mCode:String;
 mCisSklad, mName, mString1, mString2, mString3, mStore_ID, mPos_ID, mName2, mRegal: String;
 mTyp,msloupec, mpatro,	mpozice,mSirka,	mhloubka,	mvyska:string;
begin
  mSite:=TComponent(sender).BusRollSite;
  mOS:=mSite.BaseObjectSpace;
  mList:=tstringlist.create;
  mOpenDlg := TOpenDialog.Create(Sender);
  mOpenDlg.Filter:= 'Import z CSV|*.csv';
  mOpenDlg.FilterIndex:= 0;
  if mOpenDlg.Execute then begin
   mList.LoadFromFile(mOpenDlg.FileName);
    if mList.Count>0 then begin
     WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
      for i:=1 to mlist.count-1 do begin
         mTempStr:=mlist.Strings[i];
         mTyp:= NxTrapStr(mTempStr, ';');
         mName2:= NxTrapStr(mTempStr, ';');
         {mRegal:= NxTrapStr(mTempStr, ';');
         msloupec:= NxTrapStr(mTempStr, ';');
         mpatro:= NxTrapStr(mTempStr, ';');
         mpozice:= NxTrapStr(mTempStr, ';');
         mName:= NxTrapStr(mTempStr, ';'); }
         mSirka:= NxTrapStr(mTempStr, ';');
         mhloubka:= NxTrapStr(mTempStr, ';');
         mvyska:= NxTrapStr(mTempStr, ';');

         mStore_ID:= '2010000101';
         if not(NxIsEmptyOID(mStore_ID)) then begin
          mcode:= mName2;
          mPos_ID:=mOS.SQLSelectFirstAsString('Select id from logstorepositions where code='+Quotedstr(mName2)+' and store_id='+Quotedstr(mStore_ID),'');
          if NxIsEmptyOID(mPos_ID) then begin
          mBO:=mOS.CreateObject(Class_LogStorePosition);
          mBO.New;
          mBO.Prefill;
          mBO.SetFieldValueAsString('Store_ID', mStore_ID);
          mBO.SetFieldValueAsString('Name','Pozice '+mName2);
          mBo.SetFieldValueAsString('Code',mCode);
          mBO.SetFieldValueAsFloat('Depth',NxIBStrToFloat(mhloubka));
          mBO.SetFieldValueAsFloat('Height',NxIBStrToFloat(mvyska));
          mBO.SetFieldValueAsFloat('Width',NxIBStrToFloat(mSirka));
          mBO.SetFieldValueAsFloat('MaxWeight',1000);
          mBO.SetFieldValueAsInteger('X_Type',StrToInt(mTyp));
          mBO.SetFieldValueAsString('BarCode',mCode);
          mbo.save;
          mBO.Free;
          end;
         end;
         WaitWin.ChangeText(IntToStr(i) + ' / ' + IntToStr(mList.Count));
         WaitWin.StepIt;
      end;
     WaitWin.Stop;
     NxShowSimpleMessage('Nahráno '+IntToStr(mlist.count)+' pozic.',mSite);
    end;
   end;
end;




begin
end.