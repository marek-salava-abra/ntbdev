Const
 conSQL2='Select id from firms where hidden= ''N'' ';
 conSQL2d='Select id from firms where hidden= ''N'' and (correctedat$date>=%s or createdat$date>=%s) ';
 conExportID2='1N00000101';
 conDynSource2='W0DR1FTE3JD13ACL03KIU0CLP4';
 conFileName2='C:\ABRAG3\htDocs\firm.xml';

 conSQL1='Select id from storecards where hidden= ''N'' ';
 conSQL1d='Select sc.id from storecards sc '+
          'where (sc.hidden= ''N'' and (sc.correctedat$date>=%s or sc.createdat$date>=%s)) ';
 conExportID1='1700000101';
 conDynSource1='OGQQA2C25JDL342N01C0CX3FCC';
 conFileName1='c:\eshop\StoreCards.xml';

procedure Exp4mForce (OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
var
 mIDsList:TStringList;
 mContext:TNxContext;
 mZIP:TZipFile;
begin
   mIDsList:=TStringList.Create;
   mContext:=NxCreateContext(OS);
  { OS.SQLSelect(conSQL2, mIDsList);
   CFxReportManager.ExportByIDs(mContext,mIDsList,conDynSource2,conExportID2,0,'',conFileName2);
   mZIP:=TZipFile.Create;
   try
    mZIP.Open('C:\ABRAG3\htDocs\firm.zip', zfomWrite);
    mZIP.AddFile(conFileName2);
    mZIP.Close;
   finally
     mZIP.Free;
   end;
   mIDsList.Clear;}
   OS.SQLSelect(conSQL1, mIDsList);
   CFxReportManager.ExportByIDs(mContext,mIDsList,conDynSource1,conExportID1,0,'',conFileName1);
   mIDsList.Clear;
   mZIP:=TZipFile.Create;
   try
    mZIP.Open('c:\Program Files (x86)\Apache Software Foundation\Apache2.2\htdocs\data\storecards.zip', zfomWrite);
    mZIP.AddFile(conFileName1);
    mZIP.Close;
   finally
     mZIP.Free;
   end;
  Success := True;
  LogInfoStr := '';
end;

begin
end.