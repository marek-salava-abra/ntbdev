uses 'eu.vpo.constants.const';

procedure  SavePDF(OS: TNxCustomObjectSpace; var ProcessContinue: Boolean; Directory: string; FileName: string);
var
 mBusOrderCode, mbusOrder_ID, mDir:string;
 mBusOrderBO:TNxCustomBusinessObject;
begin
  {soubor nakopírovat do zakázky \\dom.vpo.local\vpo\A_zakazky\ZZ\2021\ZZ21666 např
   a založit dokument}
  mBusOrderCode:=AnsiLeftStr(FileName,7);
  mBusOrder_ID:=GetBusOrder_ID(OS,mBusOrderCode);
  if not(NxIsEmptyOID(mbusorder_id)) then begin
    mBusOrderBO:=OS.CreateObject(Class_BusOrder);
    mBusOrderBO.Load(mbusOrder_ID,nil);
    mDir:=cRootPath01;
    mdir:=mDir+'vpo\A_zakazky\'+AnsiLeftStr(mBusOrderCode,2)+'\20'+AnsiRightStr(AnsiLeftStr(mBusOrderCode,4),2)+'\'+mBusOrderCode+'\';
    NxCopyFile(directory+'\'+FileName,mdir+FileName);
    CreateDocument(OS,mBusOrderBO,mDIr+FileName,'Přehled zakázky');
    mBusOrderBO.free;
  end;
  ProcessContinue := True;
  
end;

Procedure CreateDocument(var OS:TNxCustomObjectSpace;var aBusOrderBO:TNxCustomBusinessObject; var AFileName, aDescription:string);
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



function GetBusOrder_ID(AOS : TNxCustomObjectSpace; aCode : string) : String;
const
  cSQL = 'SELECT id FROM BusOrders WHERE Code=''%s'' and hidden=''N'' ';
var
  mList : TStringList;
begin
  mList := TStringList.Create;
  try
    Result:='';
    AOS.SQLSelect(Format(cSQL, [aCode]), mList);
    if mList.Count > 0 then
      Result := (mList.Strings[0]);
  finally
    mList.Free;
  end;
end;

begin
end.