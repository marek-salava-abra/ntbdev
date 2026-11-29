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


begin
end.