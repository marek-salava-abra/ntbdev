{GetName - použití jako QR funkce}
function GetName(AReportHelper:TNxQRScriptHelper;Code:String):String;
var mPicList, mPicListJPG:TStringList;

begin
  mPicList:=TStringList.Create;
  mPicListJPG:=TStringList.Create;
  mPicList.Sorted:=True;
  try
   if DirectoryExists('\\192.168.0.9\images\storecards\') then begin
    NxGetFileList('\\192.168.0.9\images\storecards\'+Code+'\',mPicListJPG,'*.jpg', false);
    NxGetFileList('\\192.168.0.9\images\storecards\'+Code+'\',mPicList,'*.png', false);
    mPicList.AddStrings(mPicListJPG);
    mPicList.Sort;

    if mPicList.Count>0 then begin
      result:=mPicList[0];
      result:=NxSearchReplace(result, ' ', '%20', [srAll]);
      mPicList.Sort;
    end
    else
      result:='';
   end;
  finally
    mPicList.Free;
    mPicListJPG.free;
  end;
end;

function GetFirstPictureName(ACode:String):String;
var mPicList, mPicListJPG:TStringList;

begin
  mPicList:=TStringList.Create;
  mPicListJPG:=TStringList.Create;
  mPicList.Sorted:=True;
  try
    NxGetFileList('\\192.168.0.9\images\storecards\'+ACode+'\',mPicListJPG,'*.jpg', false);
    NxGetFileList('\\192.168.0.9\images\storecards\'+ACode+'\',mPicList,'*.png', false);
    mPicList.AddStrings(mPicListJPG);
    mPicList.Sort;

    if mPicList.Count>0 then begin
      result:=mPicList[0];
      mPicList.Sort;
    end
    else
      result:='';
  finally
    mPicList.Free;
    mPicListJPG.free;
  end;
end;

function GetUrl(AReportHelper:TNxQRScriptHelper;Code:String; AxeZ:String):String;
var mPicList:TStringList;

begin
  mPicList:=TStringList.Create;
  mPicList.Sorted:=True;
  try
    NxGetFileList('\\192.168.0.9\images\storecards\'+Code+'\',mPicList,'*.*', false);
    if mPicList.Count>2 then begin
      result:='https://www.schafferova.cz/pictureprovider.aspx?z='+AxeZ+'&path='+Code+'/'+mPicList[2];
      result:=NxSearchReplace(result, ' ', '%20', [srAll]);
      mPicList.Sort;
    end
    else
      result:='';
  finally
    mPicList.Free;
  end;
end;

function GetUrlPos(AReportHelper:TNxQRScriptHelper;Code:String; AxeZ:String; Pos:Integer):String;
var mPicListJPG, mPicListTIF, mPicList:TStringList;

begin
  result := '';
  mPicList:=TStringList.Create;
  mPicListJPG:=TStringList.Create;
  mPicListTIF:=TStringList.Create;
  mPicList.Sorted:=True;
  try
    NxGetFileList('\\192.168.0.9\images\storecards\'+Code+'\',mPicListTIF,'*.tif', false);
    NxGetFileList('\\192.168.0.9\images\storecards\'+Code+'\',mPicListJPG,'*.jpg', false);
    NxGetFileList('\\192.168.0.9\images\storecards\'+Code+'\',mPicList,'*.png', false);
    mPicList.AddStrings(mPicListTIF);
    mPicList.AddStrings(mPicListJPG);
    mPicList.Sort;
    if mPicList.Count>=(Pos) then begin
      result:='https://www.schafferova.cz/pictureprovider.aspx?z='+AxeZ+'&path='+Code+'/'+mPicList[Pos-1];
      result:=NxSearchReplace(result, ' ', '%20', [srAll]);
    end
    else
      result:='';
  finally
    mPicList.Free;
  end;
end;

function GetProductURL(AReportHelper:TNxQRScriptHelper;Name:String): string;
var mNameTMP: String;
begin
  result := '';
  mNameTMP := AnsiLowerCase(Name);
  mNameTMP := NxRemoveDiacritics(mNameTMP);
  mNameTMP := NxCorrectText(mNameTMP, '0123456789abcdefghijklmnopqrstuvwxyzáěéčďíóřšťúůýž', '-');
  mNameTMP := NxSearchReplace(mNameTMP, '--', '-', [srAll]);
  result := 'https://www.schafferova.cz/'+mNameTMP + '/';
end;

begin
end.