uses 'eu.vpo.constants.const';

procedure CopyRTF (OS: TNxCustomObjectSpace; var ProcessContinue: Boolean;
  Directory: string; FileName: string);
Var
mBusOrder_id :string;
mBusOrder:TNxCustomBusinessObject;
mFile: TStringList;
datum:String;
atyp:boolean;
std: string;
code: string;
j,k,l:integer;
begin
   mBusOrder:=Os.CreateObject('K2WTYL304VD13ACL03KIU0CLP4');
  mBusOrder_id:=scrGetBusOrder_ID(OS,'Code', NxLeft(FileName,7));
  if not(NxIsEmptyOID(mBusOrder_id)) then begin
  NxCreateDir(Format('%s\%s\%s\%s', [cRootPath01+'vpo\A_zakazky\', NxLeft(filename,2),'20'+NxRight(NxLeft(FileName,4),2),NxLeft(FileName,7)]));
  ///g08


     code:=NxLeft(FileName,8);
     {mBusOrder_id:=scrGetBusOrder_ID(OS,'Code', code);
     mBusOrder.Load(mBusOrder_id,nil);
     if (mBusOrder.GetFieldValueAsString('X_Stav')='3Q10000101') or (mBusOrder.GetFieldValueAsString('X_Stav')='1B00000101') then begin
     if (NxRight(code,1)='A') or (NxRight(code,1)='B') or (NxRight(code,1)='C') then begin
     datum:=FormatDateTime('dd.mm.yyyy',mBusOrder.GetMonikerForFieldCode(mBusOrder.getfieldcode('X_plan_ID')).BusinessObject.GetFieldValueAsDateTime('X_datefrom')-2);
     end;
     if not((NxRight(code,1)='A') or (NxRight(code,1)='B') or (NxRight(code,1)='C')) then begin
     datum:=FormatDateTime('dd.mm.yyyy',mBusOrder.GetMonikerForFieldCode(mBusOrder.getfieldcode('X_planAtyp_ID')).BusinessObject.GetFieldValueAsDateTime('X_datefrom')-2);
     end;
     if NxSearch(FileName,'.OBJSKLO.G08',[srAll],0)>1 then begin
     mFile := TStringList.Create();
     mFile.LoadFromFile(Directory+'\'+FileName);
     mFile.strings[1]:=Copy(mfile.Strings[1],1,55)+datum+copy(mFile.strings[1],66,100);
     //mFile.SaveToFile(Directory+'\'+FileName);
     end;
     if NxSearch(FileName,'.OBJSKLO.RTF',[srAll],0)>1 then begin
     mFile := TStringList.Create();
     mFile.LoadFromFile(Directory+'\'+FileName);
         for j :=0 to mFile.Count-1 do begin
                         k:=NxSearch(mFile.Strings[j],'|[',[srAll],1);
                         l:=NxSearch(mFile.Strings[j],']|',[srAll],1);
                         if k>0 then
                         mFile.strings[j]:=copy(mFile.strings[j],1,k+1)+datum+copy(mFile.strings[j],l,100);
                      end;
       // mFile.SaveToFile(Directory+'\'+FileName);
     end;
    end;}
  ProcessContinue := NxCopyFile(Directory +'\'+ FileName,
  cRootPath01+'vpo\A_zakazky\'+NxLeft(filename,2)+'\20'+NxRight(NxLeft(FileName,4),2)+'\'+NxLeft(FileName,7)+'\'+FileName);
  end;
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