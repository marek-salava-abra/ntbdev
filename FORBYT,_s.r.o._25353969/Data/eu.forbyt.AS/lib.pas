const
 conSQL1='Select id from storecards where  hidden= ''N'' ';
 conExportID1='2E00000101';
 conDynSource1='OGQQA2C25JDL342N01C0CX3FCC';
 conFileName1='c:\Program Files (x86)\Apache Software Foundation\Apache2.2\htdocs\StoreCards.xml';
procedure Exp4mForceSC (OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
var
 mIDsList:TStringList;
 mContext:TNxContext;
 mZIP:TZipFile;
begin
   mIDsList:=TStringList.Create;
   mContext:=NxCreateContext(OS);
   OS.SQLSelect(conSQL1, mIDsList);
   CFxReportManager.ExportByIDs(mContext,mIDsList,conDynSource1,conExportID1,0,'',conFileName1);
   mZIP:=TZipFile.Create;
   try
    mZIP.Open('c:\Program Files (x86)\Apache Software Foundation\Apache2.2\htdocs\StoreCards.zip', zfomWrite);
    mZIP.AddFile(conFileName1);
    mZIP.Close;
   finally
     mZIP.Free;
   end;
   mIDsList.Clear;

  Success := True;
  LogInfoStr := '';
end;


begin
end.