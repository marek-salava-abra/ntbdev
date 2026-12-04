uses 'eu.vpo.constants.const';

procedure InitSite_Hook(Self: TSiteForm);
var
  mAction, mAction2: TBasicAction;
begin
  mAction := Self.GetNewAction;
  mAction.ShowControl := True;
  mAction.ShowMenuItem := True;
  mAction.Name := 'actRegenerateDocs';
  mAction.Caption := '+ Přegeneruje DOK';
  mAction.Hint := 'Pro označené řádky přegeneruje dokumenty z úložiště';
  mAction.Category := 'tabList';
  mAction.OnExecute := @RegenerateDocs;
end;

{
dohledat všechny DOK k zakázce, smazat, následně projít složku \\dom.vpo.local\vpo\A_zakazky\HR\2023\HR23005
a založit dokument pro tyto soubory
HR23005-SMLOUVA-KLAES-OBCHOD.pdf
HR23005-SMLOUVA-KLAES-TPV.pdf
HR23005-PREHLED.pdf
HR23005.SMLOUVA-KLAES.rtf
HR23005.SMLOUVA-KLAES-V.rtf
}

Procedure RegenerateDocs(Sender:tcomponent);
var
 mSite:TSiteForm;
 mList, mDocList:TStringList;
 mOS:TNxCustomObjectSpace;
 mDocBO, mBO:TNxCustomBusinessObject;
 i,j:integer;
 mAdresar:string;
begin
  mSite:=TComponent(sender).BusRollSite;
  mOS:=mSite.BaseObjectSpace;
  mList:=tstringlist.create;
  TBusRollSiteForm(mSite).list.GetSelectedId(mList);
   if mList.Count>0 then begin
    if NxMessageBox('Dotaz','Přejete přegenerovat dokumenty pro '+IntToStr(mlist.Count)+' zakázek?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
         WaitWin.StartProgress('Čekejte, prosím ...', '', mList.Count);
          for i:=0 to mlist.count-1 do begin
             mBO:=mOS.CreateObject(Class_BusOrder);
             mBO.Load(mlist.Strings[i],nil);
             mDocList:=TStringList.Create;
             mos.SQLSelect(format('select id from documents where docqueue_id=''1RJ0000101'' and busorder_id=''%s'' ',[mBO.OID]),mDocList);
                 for j:=0 to mDocList.count-1 do begin
                    mDocBO:=mOS.CreateObject(Class_Document);
                    mDocBO.Load(mDocList.strings[j],nil);
                    //NxShowSimpleMessage(mDocBO.DisplayName,mSite);
                    mDocBO.Delete;
                 end;
             mAdresar:=Format('%s\%s\%s\%s', [cRootPath01+'vpo\A_zakazky', NxLeft(mbo.GetFieldValueAsString('Code'),2),'20'+NxRight(NxLeft(mbo.GetFieldValueAsString('Code'),4),2),NxLeft(mbo.GetFieldValueAsString('Code'),7)]);
             if FileExists(mAdresar+'\'+mbo.GetFieldValueAsString('Code')+'-SMLOUVA-KLAES-OBCHOD.pdf') then
              CreateDocument(mOS, mBO,mAdresar+'\'+mbo.GetFieldValueAsString('Code')+'-SMLOUVA-KLAES-OBCHOD.pdf', 'Smlouva obchod', mbo.GetFieldValueAsDateTime('Date$Date'));
             if FileExists(mAdresar+'\'+mbo.GetFieldValueAsString('Code')+'-SMLOUVA-KLAES-TPV.pdf') then
              CreateDocument(mOS, mBO,mAdresar+'\'+mbo.GetFieldValueAsString('Code')+'-SMLOUVA-KLAES-TPV.pdf', 'Smlouva TPV', mbo.GetFieldValueAsDateTime('Date$Date'));
             if FileExists(mAdresar+'\'+mbo.GetFieldValueAsString('Code')+'-PREHLED.pdf') then
              CreateDocument(mOS, mBO,mAdresar+'\'+mbo.GetFieldValueAsString('Code')+'-PREHLED.pdf', 'Přehled', mbo.GetFieldValueAsDateTime('Date$Date'));
             if FileExists(mAdresar+'\'+mbo.GetFieldValueAsString('Code')+'.SMLOUVA-KLAES.rtf') then
              CreateDocument(mOS, mBO,mAdresar+'\'+mbo.GetFieldValueAsString('Code')+'.SMLOUVA-KLAES.rtf', 'Smlouva RTF', mbo.GetFieldValueAsDateTime('Date$Date'));
             if FileExists(mAdresar+'\'+mbo.GetFieldValueAsString('Code')+'.SMLOUVA-KLAES-V.rtf') then
              CreateDocument(mOS, mBO,mAdresar+'\'+mbo.GetFieldValueAsString('Code')+'.SMLOUVA-KLAES-V.rtf', 'Smlouva V RTF', mbo.GetFieldValueAsDateTime('Date$Date'));
             mBO.free;
             WaitWin.ChangeText(IntToStr(i+1) + ' / ' + IntToStr(mList.Count));
             WaitWin.StepIt;
          end;
         WaitWin.Stop;
         NxShowSimpleMessage('Přegenerováno '+IntToStr(mlist.count)+' zakázek.',mSite);
    end;
   end;
end;


Procedure CreateDocument(var OS:TNxCustomObjectSpace;var aBusOrderBO:TNxCustomBusinessObject; var AFileName, aDescription:string; var aDate:Extended);
var
 mDocBO, mRelBO, mDocContent:TNxCustomBusinessObject;
 mDocContents:TNxCustomBusinessMonikerCollection;
 mList:TStringList;
 i:integer;
begin
   try
     NxScriptingLog.WriteEvent(logInfo,'začátek dokladu');
       mList:=TStringList.create;
       OS.SQLSelect(format('select parent_id from documentcontents where pathandfilename=''%s'' ',[AFileName]),mList);
       NxScriptingLog.WriteEvent(logInfo,'začátek dokladu');
       if mList.Count>0 then begin
         for i:=0 to mlist.count-1 do begin
           try
            mDocBO:=OS.CreateObject(Class_Document);
            mDocBo.Load(mlist.strings[i],nil);
            mDocBo.Delete;
           except

           end;
         end;
         mlist.Clear;
       end;
       if mList.count=0 then begin
          mDocBO:=OS.CreateObject(Class_Document);
          mDocBO.new;
          mDocBO.Prefill;
          mDocBo.SetFieldValueAsDateTime('DocDate$Date',aDate);
          mDocBO.SetFieldValueAsString('Period_ID',GetPeriod_ID(OS,aDate));
          mDocBO.SetFieldValueAsString('DocQueue_ID','1RJ0000101');
          mDocBo.SetFieldValueAsString('Category_ID','5000000000');
          //mDocBO.SetFieldValueAsString('Description',aDescription+' '+aBusOrderBO.DisplayName);
          mdocBo.SetFieldValueAsString('Firm_ID', aBusOrderBO.GetFieldValueAsString('Firm_ID'));
          if NxIsEmptyOID(aBusOrderBO.GetFieldValueAsString('Parent_ID')) then mDocBO.SetFieldValueAsString('BusOrder_ID',aBusOrderBO.OID) else mDocBO.SetFieldValueAsString('BusOrder_ID',aBusOrderBO.GetFieldValueAsString('Parent_ID'));
          mDocBO.SetFieldValueAsString('Division_ID',aBusOrderBO.GetFieldValueAsString('Division_ID'));
          mDocBO.SetFieldValueAsString('FirmOffice_ID',aBusOrderBO.GetFieldValueAsString('X_FirmOffice_ID'));
          mDocContents:= mDocBO.GetLoadedCollectionMonikerForFieldCode(mDocBO.GetFieldCode('Contents'));
          mDocContent:= mDocContents.AddNewObject;
          mDocContent.SetFieldValueAsString('FileName',AFileName);
          mDocContent.SetFieldValueAsString('PathAndFileName',AFileName);
          mDocContent.SetFieldValueAsBoolean('ExternalFile',true);
          mDocBO.SetFieldValueAsString('Description',AnsiLeftStr(mDocContent.GetFieldValueAsString('FileName'),40));
          mDocBO.save;
              mRelBO:=OS.CreateObject(Class_Relation);
              mRelBO.New;
              mrelbo.Prefill;
              if NxIsEmptyOID(aBusOrderBO.GetFieldValueAsString('Parent_ID')) then
              mRelBO.SetFieldValueAsString('LeftSide_ID',aBusOrderBO.OID) else mRelBO.SetFieldValueAsString('LeftSide_ID',aBusOrderBO.GetFieldValueAsString('Parent_ID'));
              mrelbo.SetFieldValueAsString('RightSide_ID',mDocBO.OID);
              mrelbo.SetFieldValueAsInteger('Rel_Def',679);
              mrelbo.save;
              mrelbo.free;
          mDocBO.free;
        end;
      mlist.free;
   except
    NxScriptingLog.WriteEvent(logInfo,ExceptionMessage);
   end;
end;

function GetPeriod_ID(AOS: TNxCustomObjectSpace; ADate: TDate): string;
var
  laPeriods: TStrings;
begin
  Result:='';
  laPeriods:=TStringList.Create;
  AOS.SQLSelect('Select P.ID from Periods P '+
                        'where P.code='+QuotedStr(IntToStr(NxExtractYear(aDate))), laPeriods);
  if laPeriods.Count>0 then begin
    Result:=laPeriods.Strings(0);
  end;;
end;

begin
end.