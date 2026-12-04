procedure InitSite_Hook(Self: TSiteForm);
var
  mBut, mBut2: TBasicAction;

begin
  if not Assigned(Self.BaseObjectSpace) then
    exit;

mBut:= Self.GetNewAction;
mBut.ShowControl := True;
mBut.ShowMenuItem := True;
mBut.Caption := '+ Export skel RTF,G08';
mBut.Category := 'tabList';
mBut.OnExecute := @CopyGlass;

end;

Procedure CopyGlass(Sender:TComponent);
var
 mSite:TSiteForm;
 mOVList:TStringList;
 i,j:Integer;
 mOS:TNxCustomObjectSpace;
 mRows:TNxCustomBusinessMonikerCollection;
 mDirectory, Filename, Filename2:String;
 mOV, mBusBO, mRow:TNxCustomBusinessObject;
begin
 mSite:=TComponent(Sender).DynSite;
 mOS:=TDynSiteForm(mSite).BaseObjectSpace;
 mOVList:=TStringList.create;
 TDynSiteForm(mSite).List.GetSelectedId(mOVList);
 mDirectory:='\\Term00\klaes\vyroba\skla\objednat\';
  if mOVList.count>0 then begin
   if NxMessageBox('Dotaz','Přejete si nakopírovat podklady pro objednávku skel?' , mdConfirm, mdbYesNo, 0, 0, False, msite)= mrYes then begin
      for i:=0 to mOVList.Count-1 do begin
      mOV:=mos.CreateObject(Class_IssuedOrder);
      mOV.Load(mOVList.strings[i],nil);
      mrows:=mOV.GetLoadedCollectionMonikerForFieldCode(mOV.GetFieldCode('Rows'));
          for j:=0 to mrows.Count-1 do begin
              mRow:=mrows.BusinessObject[j];

                 if not(NxIsEmptyOID(mrow.GetFieldValueAsString('BusOrder_ID'))) then begin
                    mBusBO := mOS.CreateObject(Class_BusOrder);
                    mBusBO.Load(mrow.GetFieldValueAsString('BusOrder_ID'), nil);
                    //ShowMessage(mRow.OID);

                    Filename:= mBusBO.GetFieldValueAsString('Code')+'-OBJSKLO.G08_U';
                    Filename2:= mBusBO.GetFieldValueAsString('Code')+'-OBJSKLO.RTF';
                    //NxShowSimpleMessage(Filename+' '+Filename2,mSite);
                    if DirectoryExists(mdirectory) then
                    begin
                        //NxShowSimpleMessage('\\dom\vpo\A_zakazky\'+NxLeft(filename,2)+'\20'+NxRight(NxLeft(FileName,4),2)+'\'+NxLeft(FileName,7)+'\'+FileName,mSite);
                        NxCopyFile('\\dom\vpo\A_zakazky\'+NxLeft(filename,2)+'\20'+NxRight(NxLeft(FileName,4),2)+'\'+NxLeft(FileName,7)+'\'+FileName,mDirectory+FileName);
                    end;
                    if DirectoryExists(mdirectory) then NxCopyFile('\\dom\vpo\A_zakazky\'+NxLeft(filename2,2)+'\20'+NxRight(NxLeft(FileName2,4),2)+'\'+NxLeft(FileName2,7)+'\'+FileName2,mDirectory+FileName2);

                 end;


          end;
       end;
     NxShowSimpleMessage('Hotovo',mSite);
   end;
  end;
end;

begin
end.