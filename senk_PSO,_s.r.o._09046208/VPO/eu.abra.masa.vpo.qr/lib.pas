
{GetCode}

function GetZCode(AReportHelper:TNxQRScriptHelper;ZavadaIDs:String):String;
var
 mList, mResultList:TStringList;
 i:integer;
 mMessage:string;
 mBO:TNxCustomBusinessObject;
 mRecord_ID:string;
begin
 Result:='';
 mMessage:='';
 mList:=TStringList.create;
 mResultList:=TStringList.Create;
 mList.Delimiter:=';';
 mList.Text:=ZavadaIDs;
 for i:=0 to mlist.Count-1 do begin
    mRecord_ID:=AReportHelper.ObjectSpace.SQLSelectFirstAsString('Select id from defrolldata where clsid='+QuotedStr(Class_BO_reclamation_states)+' and id='+QuotedStr(mList.strings[i]),'');
    if not(NxIsEmptyOID(mRecord_ID)) then begin
      mBO:=AReportHelper.ObjectSpace.CreateObject(Class_BO_reclamation_states);
      mBO.load(mRecord_ID,nil);
      mResultList.Add(mbo.GetFieldValueAsString('Code'));
      mbo.free;
    end;
 end;
 Result:=mResultList.DelimitedText;
end;

function GetZName(AReportHelper:TNxQRScriptHelper;ZavadaIDs:String):String;
var
 mList, mResultList:TStringList;
 i:integer;
 mMessage, mRecord_ID:string;
 mBO:TNxCustomBusinessObject;
begin
 Result:='';
 mMessage:='';
 mList:=TStringList.create;
 mResultList:=TStringList.Create;
 mList.Delimiter:=';';
 mList.Text:=ZavadaIDs;
 for i:=0 to mlist.Count-1 do begin
    mRecord_ID:=AReportHelper.ObjectSpace.SQLSelectFirstAsString('Select id from defrolldata where clsid='+QuotedStr(Class_BO_reclamation_states)+' and id='+QuotedStr(mList.strings[i]),'');
    if not(NxIsEmptyOID(mRecord_ID)) then begin
      mBO:=AReportHelper.ObjectSpace.CreateObject(Class_BO_reclamation_states);
      mBO.load(mRecord_ID,nil);
      mResultList.Add(mbo.GetFieldValueAsString('Name'));
      mbo.free;
    end;
 end;
 Result:=mResultList.DelimitedText;
end;

function GetDCode(AReportHelper:TNxQRScriptHelper;ZavadaIDs:String):String;
var
 mList, mResultList:TStringList;
 i:integer;
 mMessage, mRecord_ID:string;
 mBO:TNxCustomBusinessObject;
begin
 Result:='';
 mMessage:='';
 mList:=TStringList.create;
 mResultList:=TStringList.Create;
 mList.Delimiter:=';';
 mList.Text:=ZavadaIDs;
 for i:=0 to mlist.Count-1 do begin
    mRecord_ID:=AReportHelper.ObjectSpace.SQLSelectFirstAsString('Select id from defrolldata where clsid='+QuotedStr(Class_BO_fault_types)+' and id='+QuotedStr(mList.strings[i]),'');
    if not(NxIsEmptyOID(mRecord_ID)) then begin
      mBO:=AReportHelper.ObjectSpace.CreateObject(Class_BO_fault_types);
      mBO.load(mRecord_ID,nil);
      mResultList.Add(mbo.GetFieldValueAsString('Code'));
      mbo.free;
    end;
 end;
 Result:=mResultList.DelimitedText;
end;

function GetDName(AReportHelper:TNxQRScriptHelper;ZavadaIDs:String):String;
var
 mList, mResultList:TStringList;
 i:integer;
 mMessage, mRecord_ID:string;
 mBO:TNxCustomBusinessObject;
begin
 Result:='';
 mMessage:='';
 mList:=TStringList.create;
 mResultList:=TStringList.Create;
 mList.Delimiter:=';';
 mList.Text:=ZavadaIDs;
 for i:=0 to mlist.Count-1 do begin
    mRecord_ID:=AReportHelper.ObjectSpace.SQLSelectFirstAsString('Select id from defrolldata where clsid='+QuotedStr(Class_BO_fault_types)+' and id='+QuotedStr(mList.strings[i]),'');
    if not(NxIsEmptyOID(mRecord_ID)) then begin
      mBO:=AReportHelper.ObjectSpace.CreateObject(Class_BO_fault_types);
      mBO.load(mRecord_ID,nil);
      mResultList.Add(mbo.GetFieldValueAsString('Name'));
      mbo.free;
    end;
 end;
 Result:=mResultList.DelimitedText;
end;

function GetMCode(AReportHelper:TNxQRScriptHelper;ZavadaIDs:String):String;
var
 mList, mResultList:TStringList;
 i:integer;
 mMessage, mRecord_ID:string;
 mBO:TNxCustomBusinessObject;
begin
 Result:='';
 mMessage:='';
 mList:=TStringList.create;
 mResultList:=TStringList.Create;
 mList.Delimiter:=';';
 mList.Text:=ZavadaIDs;
 for i:=0 to mlist.Count-1 do begin
    mRecord_ID:=AReportHelper.ObjectSpace.SQLSelectFirstAsString('Select id from defrolldata where clsid='+QuotedStr(Class_BO_MatProd)+' and id='+QuotedStr(mList.strings[i]),'');
    if not(NxIsEmptyOID(mRecord_ID)) then begin
      mBO:=AReportHelper.ObjectSpace.CreateObject(Class_BO_MatProd);
      mBO.load(mRecord_ID,nil);
      mResultList.Add(mbo.GetFieldValueAsString('Code'));
      mbo.free;
    end;
 end;
 Result:=mResultList.DelimitedText;
end;
function GetMName(AReportHelper:TNxQRScriptHelper;ZavadaIDs:String):String;
var
 mList, mResultList:TStringList;
 i:integer;
 mMessage, mRecord_ID:string;
 mBO:TNxCustomBusinessObject;
begin
 Result:='';
 mMessage:='';
 mList:=TStringList.create;
 mResultList:=TStringList.Create;
 mList.Delimiter:=';';
 mList.Text:=ZavadaIDs;
 for i:=0 to mlist.Count-1 do begin
    mRecord_ID:=AReportHelper.ObjectSpace.SQLSelectFirstAsString('Select id from defrolldata where clsid='+QuotedStr(Class_BO_MatProd)+' and id='+QuotedStr(mList.strings[i]),'');
    if not(NxIsEmptyOID(mRecord_ID)) then begin
      mBO:=AReportHelper.ObjectSpace.CreateObject(Class_BO_MatProd);
      mBO.load(mRecord_ID,nil);
      mResultList.Add(mbo.GetFieldValueAsString('Name'));
      mbo.free;
    end;
 end;
 Result:=mResultList.DelimitedText;
end;

begin
end.