Const
 conSQL2='Select id from PriceLists where id=''1800000101'' and hidden= ''N'' ';
 conExportID2='4X00000101';
 conDynSource2='WBZSRQS0AZE1342Y01C0CX3FCC';
 conFileName2='c:\wamp\www\images\prices.xml';
 conSQL2f='Select id from firms where hidden= ''N'' ';
 conExportID2f='J200000001';
 conDynSource2f='W0DR1FTE3JD13ACL03KIU0CLP4';
 conFileName2f='c:\wamp\www\images\firms.xml';
 conSQL1='Select id from storecards where  hidden= ''N'' ';
 conExportID1='N200000001';
 conDynSource1='OGQQA2C25JDL342N01C0CX3FCC';
 conFileName1='c:\wamp\www\images\StoreCards.xml';
 conSQL22='Select id from ActionPriceLists where hidden= ''N'' ';
 conExportID22='6X00000101';
 conDynSource22='LFE4AI3GSCL4DHC4LQ04IMNRCG';
 conFileName22='c:\wamp\www\images\actionprices.xml';

procedure Exp4mForce (OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
var
 mIDsList:TStringList;
 mContext:TNxContext;
 mZIP:TZipFile;
begin
   mIDsList:=TStringList.Create;
   mContext:=NxCreateContext(OS);
   OS.SQLSelect(conSQL2, mIDsList);
   CFxReportManager.ExportByIDs(mContext,mIDsList,conDynSource2,conExportID2,0,'',conFileName2);
   mZIP:=TZipFile.Create;
   try
    mZIP.Open('c:\wamp\www\images\Prices.zip', zfomWrite);
    mZIP.AddFile(conFileName2);
    mZIP.Close;
   finally
     mZIP.Free;
   end;
   mIDsList.Clear;

  Success := True;
  LogInfoStr := '';
end;

procedure Exp4mForceAP (OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
var
 mIDsList:TStringList;
 mContext:TNxContext;
 mZIP:TZipFile;
begin
   mIDsList:=TStringList.Create;
   mContext:=NxCreateContext(OS);
   OS.SQLSelect(conSQL22, mIDsList);
   CFxReportManager.ExportByIDs(mContext,mIDsList,conDynSource22,conExportID22,0,'',conFileName22);
   mZIP:=TZipFile.Create;
   try
    mZIP.Open('c:\wamp\www\images\ActionPrices.zip', zfomWrite);
    mZIP.AddFile(conFileName22);
    mZIP.Close;
   finally
     mZIP.Free;
   end;
   mIDsList.Clear;

  Success := True;
  LogInfoStr := '';
end;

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
    mZIP.Open('c:\wamp\www\images\StoreCards.zip', zfomWrite);
    mZIP.AddFile(conFileName1);
    mZIP.Close;
   finally
     mZIP.Free;
   end;
   mIDsList.Clear;

  Success := True;
  LogInfoStr := '';
end;

procedure Exp4mForceFirm (OS: TNxCustomObjectSpace;  var Success: Boolean; var LogInfoStr: String);
var
 mIDsList:TStringList;
 mContext:TNxContext;
 mZIP:TZipFile;
begin
   mIDsList:=TStringList.Create;
   mContext:=NxCreateContext(OS);
   OS.SQLSelect(conSQL2f, mIDsList);
   CFxReportManager.ExportByIDs(mContext,mIDsList,conDynSource2f,conExportID2f,0,'',conFileName2f);
   mZIP:=TZipFile.Create;
   try
    mZIP.Open('c:\wamp\www\images\Firms.zip', zfomWrite);
    mZIP.AddFile(conFileName2f);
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