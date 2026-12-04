uses 'eu.abra.eshop.const';

function InsertOrder(Self: TNxWebServicesHelper;XMLInput: String):String; 
begin
end;

function GetExport(var Self: TNxWebServicesHelper;var ExportType: Integer; var DayOffset: Integer):String;
var
  mObjectSpace: TNxCustomObjectSpace;
  mIDsList, mOutputList: TStringList;
  mSQL,mExportID, mDynSource, mFileName: String;
  mContext: TNxContext;
  mCreatedDate,mCorrectedDate:Extended;
  mString, mString2:String;


begin
  mString:='<?xml version="1.0" encoding="UTF-16"?><Error>Nebyl nalezen žádný záznam</Error>';
  //mString:='<?xml version="1.0" encoding="UTF-16"?><Error>Nebyl nalezen žádný záznam</Error>'
  Result:='';
  mSQL:='';
  mIDsList:=TStringList.Create;
  mOutputList:=TStringList.Create;
  mObjectSpace := Self.ObjectSpace;
  mContext := NxCreateContext(mObjectSpace);
  if ExportType=0 then begin
      msql:=conSQL0;
      mExportID:=conExportID0;
      mFileName:=conFileName0;
      mDynSource:=conDynSource0;

  end;
  if ExportType=1 then begin
      if DayOffset>0 then begin;
      mCorrectedDate:=Date-DayOffset;
      mCreatedDate:=Date-DayOffset;
      mSQL:= format(conSQL1d, [IntToStr(trunc(mCreatedDate)), IntToStr(trunc(mCorrectedDate))]);
      end;
      if DayOffset=0 then msql:=conSQL1;
      mExportID:=conExportID1;
      mFileName:=conFileName1;
      mDynSource:=conDynSource1;

  end;
  if ExportType=2 then begin
      msql:=conSQL2;
      mExportID:=conExportID2;
      mFileName:=conFileName2;
      mDynSource:=conDynSource2;

  end;
  if ExportType=3 then begin
      msql:=conSQL3;
      mExportID:=conExportID3;
      mFileName:=conFileName3;
      mDynSource:=conDynSource3;

  end;
  if not(NxIsBlank(mSQL)) then mObjectSpace.SQLSelect(mSQL, mIDsList);
  if mIDsList.count=0 then begin

    Result:=EncodeBase64(TEncoding.UTF8.GetBytes(mString));
  end;
  if mIDsList.count>0 then begin
  DeleteFile(mFileName);
       NxExportByIDs(mContext,mIDsList,mDynSource,mExportID,0,'',mFileName);
        if FileExists(mFileName) then begin
        mOutputList.Clear;
          mOutputList.LoadFromFile(mFileName);
          Result:=EncodeBase64(TEncoding.UTF8.GetBytes(mOutputList.text));
        end;
  end;

  mContext.Free;
  mIDsList.Free;
  mOutputList.Free;

end;

begin
end.