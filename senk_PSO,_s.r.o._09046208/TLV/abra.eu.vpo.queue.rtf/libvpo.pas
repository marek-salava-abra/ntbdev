procedure Copy (OS: TNxCustomObjectSpace; var ProcessContinue: Boolean;
  Directory: string; FileName: string);
Var
mBusOrder_id :string;
mBusOrder:TNxCustomBusinessObject;


begin
  //nepřepsqat pokud uvolněno do výroby
  mBusOrder_ID:=scrGetBusOrder_ID(OS,'Code',NxLeft(FileName,7));
  if NxIsEmptyOID(mBusOrder_id) then begin
        ProcessContinue := False;
        RaiseException('neni zakázka');
        exit;
      end;
  mBusOrder:=OS.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
  mBusOrder.Load(mBusOrder_id,nil);
  if mBusOrder.GetFieldValueAsBoolean('X_uvolneno') then begin
          //NxCopyFile(Directory +'\'+ FileName, '\\term00\klaes\vyroba\exporty\plast_o\zpracovano\'+Filename);
          DeleteFile(Directory +'\'+ FileName);
        exit;
        end;
  
  NxCreateDir(Format('%s\%s\%s\%s', ['\\dom\vpo\A_zakazky\', NxLeft(filename,2),'20'+NxRight(NxLeft(FileName,4),2),NxLeft(FileName,7)]));
  ProcessContinue := NxCopyFile(Directory +'\'+ FileName,
  '\\dom\vpo\A_zakazky\'+NxLeft(filename,2)+'\20'+NxRight(NxLeft(FileName,4),2)+'\'+NxLeft(FileName,7)+'\'+FileName);
  
end;


function scrGetBusOrder_ID(AOS : TNxCustomObjectSpace; AFieldName : string; AValue : string) : string;
const
  cSQL = 'SELECT ID FROM BusOrders WHERE %s like ''%s'' and Hidden=''N''';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    AOS.SQLSelect(Format(cSQL, [AFieldName, AValue]), mList);
    Result:='';
    if mList.Count > 0 then
      Result := mList.Strings[0]
  finally
    mList.Free;
  end;
end;

begin
end.