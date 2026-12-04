procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actExportOP';
  mAction.Caption := '+ XML pro fakturaci';
  mAction.Hint := 'Vyexportuje servisní objednávku do Realizace a nastaví OP na vyřízeno';
  mAction.Category := 'tabDetail';
  mAction.OnExecute := @ExportXML;
end;

Procedure ExportXML(sender:tcomponent);
var
 mSite:TSiteForm;
 mSelList:tstringList;
 mExportList:tstringlist;
 i:Integer;
 mBO:TNxCustomBusinessObject;
 mFileName, mDir:string;
begin
 mDir:='\\sql02\AbraGen\DataExchange\REA\';
 mSite:=TComponent(sender).DynSite;
 mSelList:=TStringList.Create;
 TDynSiteForm(mSite).List.GetSelectedId(mSelList);
 if mSelList.count>0 then begin
  if NxMessageBox('Dotaz','Přejete si exportovat '+inttostr(mSelList.count)+' objednávek?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
    WaitWin.StartProgress('Čekejte, prosím ...', '', mSelList.Count);
     for i:=0 to mSelList.count-1 do begin
       mBO:=msite.BaseObjectSpace.CreateObject(Class_ReceivedOrder);
       mBO.Load(mSelList.strings[i],nil);
       mFileName:=NxSearchReplace(mbo.DisplayName,'/','-',[srAll])+'.xml';
       mExportList:=TStringList.create;
       mExportList.add(mbo.OID);
       CFxReportManager.ExportByIDs(NxCreateContext_1(mBO),mExportList ,GetDynSourceE(mbo.ObjectSpace,'1R70000101'),'1R70000101',0,'',mdir+mFileName);
       mBO.SetFieldValueAsBoolean('Closed',True);
       mbo.save;
       mbo.free;
       WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(mSelList.Count));
       WaitWin.StepIt;
      end;
     WaitWin.Stop;
    NxShowSimpleMessage('Provedeno',msite);
  end;
 end;
end;

function GetDynSourceE (AOS : TNxCustomObjectSpace; AValue : string) : String;

const
  cSQL = 'SELECT DataSource FROM Exports WHERE ID=''%s'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [ AValue]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;


begin
end.