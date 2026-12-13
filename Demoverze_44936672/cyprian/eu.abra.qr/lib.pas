
{GetName}

function GetName(AReportHelper:TNxQRScriptHelper;JobOrder_ID:String;TreePath:String):String;
var
 mBO, mJoNode, moutputitem:TNxCustomBusinessObject;
 mJoNodes, mOperations:TNxCustomBusinessMonikerCollection;
 i,j:integer;
begin
  mBO:=AReportHelper.ObjectSpace.CreateObject(Class_PLMJobOrder);
  mbo.Load(JobOrder_ID,nil);
  mJoNodes:=mbo.GetLoadedCollectionMonikerForFieldCode(mbo.GetFieldCode('Nodes'));
  for i:=0 to mJoNodes.count-1 do begin
    if mJoNodes.BusinessObject[i].GetFieldValueAsString('TreePath')=AnsiLeftStr(TreePath,Length(TreePath)-10) then begin
       mJoNode:= mJoNodes.BusinessObject[i];
       if not(NxIsEmptyOID(mJoNode.GetFieldValueAsString('OutputItem_ID'))) then begin
          moutputitem:=AReportHelper.ObjectSpace.CreateObject(Class_PLMJOOutputItem);
          moutputitem.load(mJoNode.GetFieldValueAsString('OutputItem_ID'),nil);
          mOperations:=moutputitem.GetLoadedCollectionMonikerForFieldCode(moutputitem.GetFieldCode('PLMJobOrdersRoutines'));
          for j:=0 to mOperations.Count-1 do begin
             if mOperations.BusinessObject[j].GetFieldValueAsInteger('Posindex')=1 then
              Result:=mOperations.BusinessObject[j].GetFieldValueAsString('WorkPlace_ID.Name');
          end;
       end;
    end;
  end;
end;

begin
end.