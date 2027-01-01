procedure PrintPlan(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mWorkPlaceList, mJOList, mLogs, mSClist, mNotSCList:TStringList;
 mFileName, mWorkPlaceName, mWorkPlaceCode:string;
 i:integer;
begin
  mWorkPlaceList:=TStringList.Create;
  mLogs:=TStringList.Create;
  OS.SQLSelect('Select id from plmworkplaces where hidden=''N'' ',mWorkPlaceList);
  mLogs.add('počet pracovišť '+IntToStr(mWorkPlaceList.Count));
  if mWorkPlaceList.count>0 then begin
   for i:=0 to mWorkPlaceList.count-1 do begin
    mJOList:=TStringList.Create;
    OS.SQLSelect('Select id from plmjoborders where X_Workplace_ID='+QuotedStr(mWorkPlaceList.Strings[i])+' and PlanedStartAt$Date >='+NxFloatToIBStr(date-1)+
                 ' and PlanedStartAt$Date <'+NxFloatToIBStr(date+6)+' order by PlanedStartAt$Date',mJOList);
    if mJOList.count>0 then begin
      mWorkPlaceCode:=OS.SQLSelectFirstAsString('Select code from plmworkplaces where id='+QuotedStr(mWorkPlaceList.strings[i]),'');
      mWorkPlaceName:=OS.SQLSelectFirstAsString('Select name from plmworkplaces where id='+QuotedStr(mWorkPlaceList.strings[i]),'');
      mfileName:='plan_'+mWorkPlaceCode+'_'+mWorkPlaceName+'.pdf';
      mLogs.add('počet VYP '+IntToStr(mJOList.Count)+' pro pracoviště '+mWorkPlaceName);
      CFxReportManager.PrintByIDs(NxCreateContext(OS), mJOList, GetDynSource(OS,'VIK0000101'), 'VIK0000101', rtoFile, pekPDF, 'C:\Print_Vyroba\', mFileName);
    end;
    mJOList.Clear;
   end;
  end;
  mJOList:=TStringList.Create;
  OS.SQLSelect('Select id from plmjoborders where PlanedStartAt$Date >='+NxFloatToIBStr(date-1)+
                 ' and PlanedStartAt$Date <'+NxFloatToIBStr(date+6)+' order by PlanedStartAt$Date',mJOList);
  CFxReportManager.PrintByIDs(NxCreateContext(OS), mJOList, GetDynSource(OS,'YIK0000101'), 'YIK0000101', rtoFile, pekPDF, 'C:\Print_sklad\', 'material.pdf');
  mJOList.Clear;
  mSClist:=TStringList.Create;
  mNotSCList:=TStringList.Create;
  OS.SQLSelect('Select id from storecards where hidden=''N'' and storemenuitem_id in (''7K00000101'',''8K00000101'')', mNotSCList);
  for i:=0 to mNotSCList.count-1 do msclist.Add(QuotedStr(mNotSCList.Strings[i]));
  OS.SQLSelect('Select a.id from plmjoborders a where a.PlanedStartAt$Date >='+NxFloatToIBStr(date-1)+
                 ' and a.PlanedStartAt$Date <'+NxFloatToIBStr(date+6)+' and (A.ID IN(SELECT N.Parent_ID FROM PLMJONodes N JOIN PLMJOOutputItems MI ON N.ID = MI.Owner_ID WHERE N.Parent_ID = A.ID AND '+
                 '((N.ID IN   (     SELECT SUBN.MASTER_ID FROM PLMJONODES SUBN      JOIN PLMJOINPUTITEMS MIPL ON MIPL.OWNER_ID = SUBN.ID '+
                 ' WHERE        SUBN.MASTER_ID = N.ID AND       SUBN.PARENT_ID = A.ID AND '+
                 ' SUBN.STORECARD_ID IN ('+mSClist.delimitedText+'))))))',mJOList);
  CFxReportManager.PrintByIDs(NxCreateContext(OS), mJOList, GetDynSource(OS,'ZIK0000101'), 'ZIK0000101', rtoFile, pekPDF, 'C:\Print_vyroba\', 'laminace.pdf');
  Success := True;
  LogInfoStr := ''+mLogs.text;
end;

procedure PrintPlanDaily(OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
var
 mWorkPlaceList, mJOList, mLogs, mSClist, mNotSCList:TStringList;
 mFileName, mWorkPlaceName,mWorkPlaceCode:string;
 i:integer;
begin
  mWorkPlaceList:=TStringList.Create;
  mLogs:=TStringList.Create;
  OS.SQLSelect('Select id from plmworkplaces where hidden=''N'' ',mWorkPlaceList);
  mLogs.add('počet pracovišť '+IntToStr(mWorkPlaceList.Count));
  if mWorkPlaceList.count>0 then begin
   for i:=0 to mWorkPlaceList.count-1 do begin
    mJOList:=TStringList.Create;
    OS.SQLSelect('Select id from plmjoborders where X_Workplace_ID='+QuotedStr(mWorkPlaceList.Strings[i])+' and PlanedStartAt$Date >='+NxFloatToIBStr(date-1)+
                 ' and PlanedStartAt$Date <'+NxFloatToIBStr(date+6)+' order by PlanedStartAt$Date',mJOList);
    if mJOList.count>0 then begin
      mWorkPlaceCode:=OS.SQLSelectFirstAsString('Select code from plmworkplaces where id='+QuotedStr(mWorkPlaceList.strings[i]),'');
      mWorkPlaceName:=OS.SQLSelectFirstAsString('Select Name from plmworkplaces where id='+QuotedStr(mWorkPlaceList.strings[i]),'');
       mfileName:='plan_'+mWorkPlaceCode+'_'+mWorkPlaceName+'_'+FormatDateTime('YYYYMMDDhhnnss',Now)+'.pdf';
      mLogs.add('počet VYP '+IntToStr(mJOList.Count)+' pro pracoviště '+mWorkPlaceName);
      CFxReportManager.PrintByIDs(NxCreateContext(OS), mJOList, GetDynSource(OS,'VIK0000101'), 'VIK0000101', rtoFile, pekPDF, 'C:\Print_Vyroba\Archiv\', mFileName);
    end;
    mJOList.Clear;
   end;
  end;
  mJOList:=TStringList.Create;
  OS.SQLSelect('Select id from plmjoborders where PlanedStartAt$Date >='+NxFloatToIBStr(date-1)+
                 ' and PlanedStartAt$Date <'+NxFloatToIBStr(date+6)+' order by PlanedStartAt$Date',mJOList);
  CFxReportManager.PrintByIDs(NxCreateContext(OS), mJOList, GetDynSource(OS,'YIK0000101'), 'YIK0000101', rtoFile, pekPDF, 'C:\Print_sklad\Archiv\', 'material_'+FormatDateTime('YYYYMMDDhhnnss',Now)+'.pdf');
  mJOList.Clear;
  mSClist:=TStringList.Create;
  mNotSCList:=TStringList.Create;
  OS.SQLSelect('Select id from storecards where hidden=''N'' and storemenuitem_id in (''7K00000101'',''8K00000101'')', mNotSCList);
  for i:=0 to mNotSCList.count-1 do msclist.Add(QuotedStr(mNotSCList.Strings[i]));
  OS.SQLSelect('Select a.id from plmjoborders a where a.PlanedStartAt$Date >='+NxFloatToIBStr(date-1)+
                 ' and a.PlanedStartAt$Date <'+NxFloatToIBStr(date+6)+' and (A.ID IN(SELECT N.Parent_ID FROM PLMJONodes N JOIN PLMJOOutputItems MI ON N.ID = MI.Owner_ID WHERE N.Parent_ID = A.ID AND '+
                 '((N.ID IN   (     SELECT SUBN.MASTER_ID FROM PLMJONODES SUBN      JOIN PLMJOINPUTITEMS MIPL ON MIPL.OWNER_ID = SUBN.ID '+
                 ' WHERE        SUBN.MASTER_ID = N.ID AND       SUBN.PARENT_ID = A.ID AND '+
                 ' SUBN.STORECARD_ID IN ('+mSClist.delimitedText+'))))))',mJOList);
  CFxReportManager.PrintByIDs(NxCreateContext(OS), mJOList, GetDynSource(OS,'ZIK0000101'), 'ZIK0000101', rtoFile, pekPDF, 'C:\Print_vyroba\Archiv\', 'laminace_'+FormatDateTime('YYYYMMDDhhnnss',Now)+'.pdf');
  Success := True;
  LogInfoStr := ''+mLogs.text;
end;

function GetDynSource (AOS : TNxCustomObjectSpace; AValue : string) : String;
const
  cSQL = 'SELECT DataSource FROM Reports WHERE ID=''%s'' ';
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