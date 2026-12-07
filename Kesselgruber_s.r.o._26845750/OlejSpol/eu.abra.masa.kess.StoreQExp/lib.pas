procedure ExportStores (OS: TNxCustomObjectSpace; var Success: Boolean; var LogInfoStr: String);
const
  cSQL = 'select sc.code, sc.name, sum(ssc.quantity), sc.ean from storesubcards ssc '+
         'left join storecards sc on sc.id=ssc.storecard_id '+
         'where sc.X_ExternalWarehouseKess=''A''  and ((ssc.store_id=''1200000101'') or (ssc.store_id=''1000000101'')) group by sc.code,sc.name,sc.ean having sum(ssc.quantity)>=0';
var
  mList, mList2 : TStringList;
  mFileName:String;
  mFTP:TFTP;
  i,j:integer;
begin
  mList := TStringList.create;
  mList2 :=TStringList.create;
  mFileName:=NxGetTempDir+'kess_stav.csv';
  try
    OS.SQLSelect(cSQL, mList);
    mlist.SaveToFile(mFileName);
    j:=mList.Count;
  finally
    mList.Free;
  end;
         mFTP:= TFTP.Create;
         mFTP.Host:='ftpstorage.nextis.cz';
         mftp.UserName:='lubtrans_exportwms';
         mFTP.Password:='qD8l56Q6';
         mftp.Connect;
         mFTP.Passive:=true;
         mFTP.TransferType:=ftBinary;
         mftp.Put(mFileName, 'kess_stav.csv');
         mFTP.Free;

  Success := True;
  LogInfoStr := ''+NxGetTempDir+'  '+IntToStr(j);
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