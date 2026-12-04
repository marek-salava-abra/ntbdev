{
Umožňuje ovlivnit validaci.
}
procedure Validate_Hook(Self: TNxCustomBusinessObject; var AResult: Boolean);
var
mRows: TNxCustomBusinessMonikerCollection;
mRow, mBusBO: TNxCustomBusinessObject;
FileName,FileName2, mDirectory:String;
j: integer;
begin
  mDirectory:='\\Term00\klaes\vyroba\skla\objednat\';
  if (osNew in self.state) and (self.GetFieldValueAsString('DocQueue_ID')='1440000101')then begin
     mrows:=self.GetLoadedCollectionMonikerForFieldCode(self.GetFieldCode('Rows'));
          for j:=0 to mrows.Count-1 do begin
              mRow:=mrows.BusinessObject[j];

                 if not(NxIsEmptyOID(mrow.GetFieldValueAsString('BusOrder_ID'))) then begin
                    mBusBO := self.ObjectSpace.CreateObject(Class_BusOrder);
                    mBusBO.Load(mrow.GetFieldValueAsString('BusOrder_ID'), nil);
                    //ShowMessage(mRow.OID);
          
                    Filename:= mBusBO.GetFieldValueAsString('Code')+'.OBJSKLO.G08';
                    Filename2:= mBusBO.GetFieldValueAsString('Code')+'.OBJSKLO.RTF';

                    if DirectoryExists(mdirectory) then
                    begin
                        //ShowMessage('\\dom\vpo\A_zakazky\'+NxLeft(filename,2)+'\20'+NxRight(NxLeft(FileName,4),2)+'\'+NxLeft(FileName,7)+'\'+FileName);
                        NxCopyFile('\\dom\vpo\A_zakazky\'+NxLeft(filename,2)+'\20'+NxRight(NxLeft(FileName,4),2)+'\'+NxLeft(FileName,7)+'\'+FileName,mDirectory+FileName);
                    end;
                    if DirectoryExists(mdirectory) then NxCopyFile('\\dom\vpo\A_zakazky\'+NxLeft(filename2,2)+'\20'+NxRight(NxLeft(FileName2,4),2)+'\'+NxLeft(FileName2,7)+'\'+FileName2,mDirectory+FileName2);
                        
                 end;

          
          end;
  
  end;
end;

begin
end.